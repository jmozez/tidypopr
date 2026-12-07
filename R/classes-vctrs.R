# Tibble subclasses for matrix models, genotypes, capture histories and
# analysis results.
#
# Each class stores its metadata in two attributes: `pop_meta` (a list) and
# `pop_required` (the columns that must survive for the class to stay
# meaningful). The vctrs and dplyr methods below keep the class and its
# metadata through subsetting, binding and dplyr verbs, and quietly fall
# back to a plain tibble once a required column is dropped.

pop_classes <- c("pop_mpm", "pop_genotypes", "pop_capture", "pop_result")

new_pop_vctr <- function(x, meta, required, class) {
  x <- tibble::as_tibble(strip_pop(x))
  tibble::new_tibble(x, pop_meta = meta, pop_required = required, class = class)
}

strip_pop <- function(x) {
  if (!is.data.frame(x)) {
    return(x)
  }
  attr(x, "pop_meta") <- NULL
  attr(x, "pop_required") <- NULL
  class(x) <- setdiff(class(x), pop_classes)
  x
}

pop_restore <- function(x, to, class) {
  required <- attr(to, "pop_required")
  if (!is.data.frame(x) || !all(required %in% names(x))) {
    return(tibble::as_tibble(strip_pop(x)))
  }
  new_pop_vctr(x, attr(to, "pop_meta"), required, class)
}

same_meta <- function(x, y) {
  identical(attr(x, "pop_meta"), attr(y, "pop_meta")) &&
    identical(attr(x, "pop_required"), attr(y, "pop_required"))
}

pop_ptype2_self <- function(x, y, class, ...) {
  if (same_meta(x, y)) {
    return(new_pop_vctr(vctrs::df_ptype2(x, y, ...), attr(x, "pop_meta"),
                       attr(x, "pop_required"), class))
  }
  vctrs::tib_ptype2(strip_pop(x), strip_pop(y), ...)
}

pop_cast_self <- function(x, to, class, ...) {
  new_pop_vctr(vctrs::df_cast(strip_pop(x), strip_pop(to), ...), attr(to, "pop_meta"),
              attr(to, "pop_required"), class)
}

pop_meta <- function(x) {
  attr(x, "pop_meta")
}

# ---- pop_mpm ----------------------------------------------------------------

#' Matrix population model tibbles
#'
#' `pop_mpm()` marks a list column of square projection matrices as a
#' matrix population model (MPM) database, in the same spirit as the
#' COMPADRE and COMADRE databases: one row per matrix, with any metadata
#' (species, site, year, treatment) in ordinary columns. Optional list
#' columns of survival-growth (`U`) and reproduction (`F`) submatrices,
#' where `A = U + F`, unlock life history traits in [pop_life_history()].
#' The class survives `dplyr` verbs that keep the matrix column, so
#' functions such as [pop_ltre()] and [pop_life_history()] do not need the
#' column named again.
#'
#' @param .data A data frame or tibble.
#' @param matrix <[`tidy-select`][dplyr::dplyr_tidy_select]> A list column
#'   of square, non-negative projection matrices (`A`).
#' @param mat_u,mat_f <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional
#'   list columns of survival-growth and reproduction submatrices.
#' @param x For `new_pop_mpm()`, a data frame. For `is_pop_mpm()`, any
#'   object.
#' @param matrix_col,u_col,f_col For `new_pop_mpm()`, the column names.
#'
#' @return `pop_mpm()` and `new_pop_mpm()` return a `<pop_mpm>`, a tibble
#'   subclass. `is_pop_mpm()` returns a single logical.
#' @seealso [pop_leslie()] to build age-structured matrices.
#' @export
#' @examples
#' mpm_classics
#' is_pop_mpm(mpm_classics)
#'
#' # Build one from a plain list of matrices
#' mats <- tibble::tibble(
#'   site = c("a", "b"),
#'   A = list(matrix(c(0, 0.5, 2, 0.8), 2), matrix(c(0, 0.4, 1.5, 0.7), 2))
#' )
#' pop_mpm(mats, A)
pop_mpm <- function(.data, matrix, mat_u = NULL, mat_f = NULL) {
  check_data_frame(.data)
  col <- select_one(.data, {{ matrix }}, arg = "matrix")
  u_col <- select_optional(.data, {{ mat_u }}, arg = "mat_u")
  f_col <- select_optional(.data, {{ mat_f }}, arg = "mat_f")
  new_pop_mpm(.data, matrix_col = col, u_col = u_col, f_col = f_col)
}

#' @rdname pop_mpm
#' @export
new_pop_mpm <- function(x = tibble::tibble(A = list()), matrix_col = "A", u_col = NULL,
                        f_col = NULL) {
  check_data_frame(x)
  for (col in c(matrix_col, u_col, f_col)) {
    if (!rlang::is_string(col) || !col %in% names(x)) {
      cli::cli_abort("{.val {col}} must name a column of {.arg x}.")
    }
    if (!is.list(x[[col]])) {
      cli::cli_abort("Column {.field {col}} must be a list column of matrices.")
    }
    lapply(x[[col]], check_square_matrix, arg = col)
  }
  dims <- vapply(x[[matrix_col]], nrow, integer(1))
  if (!is.null(u_col) && !is.null(f_col)) {
    a_sum <- Map(`+`, x[[u_col]], x[[f_col]])
    ok <- vapply(seq_along(a_sum), function(i) {
      isTRUE(all.equal(unname(a_sum[[i]]), unname(x[[matrix_col]][[i]]), tolerance = 1e-6))
    }, logical(1))
    if (!all(ok)) {
      cli::cli_abort("{.field {u_col}} + {.field {f_col}} must equal {.field {matrix_col}}.")
    }
  }
  meta <- list(matrix_col = matrix_col, u_col = u_col, f_col = f_col)
  new_pop_vctr(x, meta, c(matrix_col, u_col, f_col), "pop_mpm")
}

#' @rdname pop_mpm
#' @export
is_pop_mpm <- function(x) {
  inherits(x, "pop_mpm")
}

# Resolve the matrix column, defaulting to the one stored by pop_mpm().
resolve_matrix_col <- function(.data, matrix, call = rlang::caller_env()) {
  quo <- rlang::enquo(matrix)
  if ((rlang::quo_is_missing(quo) || rlang::quo_is_null(quo)) && is_pop_mpm(.data)) {
    return(pop_meta(.data)$matrix_col)
  }
  col <- select_one(.data, !!quo, arg = "matrix", call = call)
  if (!is.list(.data[[col]])) {
    cli::cli_abort("Column {.field {col}} must be a list column of matrices.", call = call)
  }
  lapply(.data[[col]], check_square_matrix, call = call)
  col
}

# ---- pop_genotypes ----------------------------------------------------------

#' Diploid genotype tibbles
#'
#' `pop_genotypes()` marks a long data frame of diploid genotypes (one row
#' per individual and locus, with the two alleles in separate columns) for
#' the population genetics functions. Alleles can be numbers (such as
#' microsatellite sizes) or strings (such as SNP bases); missing genotypes
#' are `NA`. The columns are recorded, so later functions such as
#' [pop_diversity()] and [pop_differentiation()] do not need them named again.
#' To use [pop_hwe()] or [pop_fst()], which take a single genotype string such as
#' `"104/112"`, paste the two allele columns with `sep = "/"`.
#'
#' @param .data A data frame or tibble in long format.
#' @param ind,locus,allele1,allele2 <[`tidy-select`][dplyr::dplyr_tidy_select]>
#'   Columns holding the individual, the locus and the two alleles.
#' @param pop <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional column
#'   holding the population or sample. `NULL` treats all individuals as one
#'   population.
#' @param x For `new_pop_genotypes()`, a data frame. For
#'   `is_pop_genotypes()`, any object.
#' @param cols For `new_pop_genotypes()`, a named character vector with
#'   elements `ind`, `locus`, `allele1`, `allele2` and optionally `pop`.
#'
#' @return `pop_genotypes()` and `new_pop_genotypes()` return a
#'   `<pop_genotypes>`, a tibble subclass. `is_pop_genotypes()` returns a
#'   single logical.
#' @export
#' @examples
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' g
#' g |> dplyr::filter(locus == "fca8") |> is_pop_genotypes()
pop_genotypes <- function(.data, ind, locus, allele1, allele2, pop = NULL) {
  check_data_frame(.data)
  cols <- c(
    ind = select_one(.data, {{ ind }}, arg = "ind"),
    locus = select_one(.data, {{ locus }}, arg = "locus"),
    allele1 = select_one(.data, {{ allele1 }}, arg = "allele1"),
    allele2 = select_one(.data, {{ allele2 }}, arg = "allele2")
  )
  pop_col <- select_optional(.data, {{ pop }}, arg = "pop")
  if (!is.null(pop_col)) {
    cols <- c(cols, pop = pop_col)
  }
  new_pop_genotypes(.data, cols)
}

#' @rdname pop_genotypes
#' @export
new_pop_genotypes <- function(x = tibble::tibble(ind = character(), locus = character(),
                                                 allele1 = character(),
                                                 allele2 = character()),
                              cols = c(ind = "ind", locus = "locus", allele1 = "allele1",
                                       allele2 = "allele2")) {
  check_data_frame(x)
  need <- c("ind", "locus", "allele1", "allele2")
  if (!all(need %in% names(cols)) || !all(cols %in% names(x))) {
    cli::cli_abort("{.arg cols} must map {.val {need}} to columns of {.arg x}.")
  }
  a1 <- x[[cols[["allele1"]]]]
  a2 <- x[[cols[["allele2"]]]]
  if (!identical(is.na(a1), is.na(a2))) {
    cli::cli_abort("Each genotype must have both alleles or neither (half-missing found).")
  }
  key <- tibble::as_tibble(x)[c(cols[["ind"]], cols[["locus"]])]
  if (vctrs::vec_duplicate_any(key)) {
    cli::cli_abort("Each individual must appear at most once per locus.")
  }
  new_pop_vctr(x, list(cols = cols), unname(cols), "pop_genotypes")
}

#' @rdname pop_genotypes
#' @export
is_pop_genotypes <- function(x) {
  inherits(x, "pop_genotypes")
}

check_genotypes <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!is_pop_genotypes(x)) {
    cli::cli_abort(
      c("{.arg {arg}} must be a {.cls pop_genotypes} object.",
        "i" = "Create one with {.fn pop_genotypes}."),
      call = call
    )
  }
  invisible(x)
}

# Standardised internal long table: pop, ind, locus, a1, a2 (character).
geno_long <- function(g) {
  cols <- pop_meta(g)$cols
  pop <- if ("pop" %in% names(cols)) as.character(g[[cols[["pop"]]]]) else rep("all", nrow(g))
  out <- data.frame(
    pop = pop,
    ind = as.character(g[[cols[["ind"]]]]),
    locus = as.character(g[[cols[["locus"]]]]),
    a1 = as.character(g[[cols[["allele1"]]]]),
    a2 = as.character(g[[cols[["allele2"]]]]),
    stringsAsFactors = FALSE
  )
  out[!is.na(out$a1), , drop = FALSE]
}

# ---- pop_capture ------------------------------------------------------------

#' Capture history tibbles
#'
#' `pop_capture()` marks a column of capture histories, such as `"0110"`,
#' for the capture-mark-recapture functions. Each character is one sampling
#' occasion: `1` for captured and `0` for not captured. An optional
#' frequency column gives the number of individuals that share each
#' history.
#'
#' @param .data A data frame or tibble.
#' @param ch <[`tidy-select`][dplyr::dplyr_tidy_select]> The column of
#'   capture histories (strings of 0 and 1, all the same length).
#' @param freq <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional column
#'   of non-negative whole-number frequencies.
#' @param x For `new_pop_capture()`, a data frame. For `is_pop_capture()`,
#'   any object.
#' @param ch_col,freq_col For `new_pop_capture()`, the column names.
#'
#' @return `pop_capture()` and `new_pop_capture()` return a
#'   `<pop_capture>`, a tibble subclass. `is_pop_capture()` returns a
#'   single logical.
#' @export
#' @examples
#' caps <- pop_capture(dipper, ch)
#' caps
#' caps |> dplyr::filter(sex == "Female") |> is_pop_capture()
pop_capture <- function(.data, ch, freq = NULL) {
  check_data_frame(.data)
  col <- select_one(.data, {{ ch }}, arg = "ch")
  freq_col <- select_optional(.data, {{ freq }}, arg = "freq")
  new_pop_capture(.data, ch_col = col, freq_col = freq_col)
}

#' @rdname pop_capture
#' @export
new_pop_capture <- function(x = tibble::tibble(ch = character()), ch_col = "ch",
                            freq_col = NULL) {
  check_data_frame(x)
  if (!rlang::is_string(ch_col) || !ch_col %in% names(x)) {
    cli::cli_abort("{.arg ch_col} must name a column of {.arg x}.")
  }
  ch <- as.character(x[[ch_col]])
  if (anyNA(ch) || !all(grepl("^[01]+$", ch))) {
    cli::cli_abort("Capture histories in {.field {ch_col}} must be strings of 0 and 1.")
  }
  if (length(unique(nchar(ch))) > 1L) {
    cli::cli_abort("All capture histories must have the same number of occasions.")
  }
  if (!is.null(freq_col)) {
    fr <- x[[freq_col]]
    if (!is.numeric(fr) || anyNA(fr) || any(fr < 0) || any(fr != round(fr))) {
      cli::cli_abort("{.field {freq_col}} must hold non-negative whole numbers.")
    }
  }
  meta <- list(ch_col = ch_col, freq_col = freq_col)
  new_pop_vctr(x, meta, c(ch_col, freq_col), "pop_capture")
}

#' @rdname pop_capture
#' @export
is_pop_capture <- function(x) {
  inherits(x, "pop_capture")
}

check_capture <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!is_pop_capture(x)) {
    cli::cli_abort(
      c("{.arg {arg}} must be a {.cls pop_capture} object.",
        "i" = "Create one with {.fn pop_capture}."),
      call = call
    )
  }
  invisible(x)
}

# Capture histories as a 0/1 matrix with frequencies.
capture_matrix <- function(x) {
  meta <- pop_meta(x)
  ch <- as.character(x[[meta$ch_col]])
  m <- do.call(rbind, lapply(strsplit(ch, "", fixed = TRUE), as.integer))
  if (is.null(dim(m))) {
    m <- matrix(m, nrow = length(ch))
  }
  freq <- if (is.null(meta$freq_col)) rep(1, length(ch)) else as.numeric(x[[meta$freq_col]])
  keep <- rowSums(m) > 0 & freq > 0
  list(m = m[keep, , drop = FALSE], freq = freq[keep])
}

# ---- pop_result -------------------------------------------------------------

#' Analysis result tibbles
#'
#' Most tidypopr analyses return a `<pop_result>`: a tibble subclass that
#' also carries the fitted models, parameter tables and anything else that
#' [tidy()][tidy.pop_result], [glance()][glance.pop_result],
#' [augment()][augment.pop_result] and [autoplot()][autoplot.pop_result]
#' need. The metadata is kept through `dplyr` verbs while the required
#' columns are present.
#'
#' @param x A data frame (constructor) or any object (predicate).
#' @param analysis A string naming the kind of result, for example
#'   `"growth"` or `"cjs"`.
#' @param meta A list of metadata.
#' @param required Columns that must be present for the class to be kept.
#'
#' @return `new_pop_result()` returns a `<pop_result>` tibble.
#'   `is_pop_result()` returns a single logical.
#' @export
#' @examples
#' fit <- pop_growth_fit(lynx_hudson, year, trappings, model = "ricker")
#' is_pop_result(fit)
#'
#' x <- new_pop_result(tibble::tibble(id = 1:2), "custom", required = "id")
#' x
new_pop_result <- function(x, analysis, meta = list(), required = character()) {
  check_data_frame(x)
  if (!rlang::is_string(analysis)) {
    cli::cli_abort("{.arg analysis} must be a single string.")
  }
  meta$analysis <- analysis
  new_pop_vctr(x, meta, required, "pop_result")
}

#' @rdname new_pop_result
#' @export
is_pop_result <- function(x) {
  inherits(x, "pop_result")
}

# ---- printing ---------------------------------------------------------------

#' @exportS3Method pillar::tbl_sum
tbl_sum.pop_mpm <- function(x, ...) {
  meta <- pop_meta(x)
  dims <- unique(vapply(x[[meta$matrix_col]], nrow, integer(1)))
  dims <- if (length(dims) == 0L) "-" else paste(dims, collapse = ", ")
  c("A pop_mpm" = paste0(nrow(x), " matrices (", dims, " stages) in `", meta$matrix_col, "`"))
}

#' @exportS3Method pillar::tbl_sum
tbl_sum.pop_genotypes <- function(x, ...) {
  cols <- pop_meta(x)$cols
  n_ind <- length(unique(x[[cols[["ind"]]]]))
  n_loc <- length(unique(x[[cols[["locus"]]]]))
  n_pop <- if ("pop" %in% names(cols)) length(unique(x[[cols[["pop"]]]])) else 1L
  c("A pop_genotypes" = paste0(n_ind, " individuals, ", n_loc, " loci, ", n_pop,
                               " population", if (n_pop == 1L) "" else "s"))
}

#' @exportS3Method pillar::tbl_sum
tbl_sum.pop_capture <- function(x, ...) {
  meta <- pop_meta(x)
  k <- if (nrow(x) == 0L) 0L else nchar(as.character(x[[meta$ch_col]][1]))
  c("A pop_capture" = paste0(nrow(x), " capture histories over ", k, " occasions"))
}

#' @exportS3Method pillar::tbl_sum
tbl_sum.pop_result <- function(x, ...) {
  meta <- pop_meta(x)
  c("A pop_result" = paste0(meta$analysis, ": ", nrow(x), " x ", ncol(x)))
}

# ---- subsetting and dplyr ---------------------------------------------------

#' @export
`[.pop_mpm` <- function(x, i, j, drop = FALSE, ...) {
  pop_restore(NextMethod(), x, "pop_mpm")
}

#' @export
`[.pop_genotypes` <- function(x, i, j, drop = FALSE, ...) {
  pop_restore(NextMethod(), x, "pop_genotypes")
}

#' @export
`[.pop_capture` <- function(x, i, j, drop = FALSE, ...) {
  pop_restore(NextMethod(), x, "pop_capture")
}

#' @export
`[.pop_result` <- function(x, i, j, drop = FALSE, ...) {
  pop_restore(NextMethod(), x, "pop_result")
}

#' @exportS3Method dplyr::dplyr_reconstruct
dplyr_reconstruct.pop_mpm <- function(data, template) {
  pop_restore(data, template, "pop_mpm")
}

#' @exportS3Method dplyr::dplyr_reconstruct
dplyr_reconstruct.pop_genotypes <- function(data, template) {
  pop_restore(data, template, "pop_genotypes")
}

#' @exportS3Method dplyr::dplyr_reconstruct
dplyr_reconstruct.pop_capture <- function(data, template) {
  pop_restore(data, template, "pop_capture")
}

#' @exportS3Method dplyr::dplyr_reconstruct
dplyr_reconstruct.pop_result <- function(data, template) {
  pop_restore(data, template, "pop_result")
}

# ---- vctrs methods ----------------------------------------------------------

#' vctrs methods for tidypopr classes
#'
#' These methods let `<pop_mpm>`, `<pop_genotypes>`, `<pop_capture>` and
#' `<pop_result>` objects work with `vctrs::vec_rbind()`,
#' `dplyr::bind_rows()` and other vctrs-based tools. Two objects with the
#' same metadata combine into the same class; anything else combines into a
#' plain tibble.
#'
#' @param x,y,to Objects to restore, combine or cast.
#' @param ... Passed on to the vctrs data frame methods.
#' @return A tibble subclass or a plain tibble.
#' @keywords internal
#' @name tidypopr-vctrs
NULL

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_restore
vec_restore.pop_mpm <- function(x, to, ...) pop_restore(x, to, "pop_mpm")

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_mpm.pop_mpm <- function(x, y, ...) {
  pop_ptype2_self(x, y, "pop_mpm", ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_mpm.tbl_df <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.tbl_df.pop_mpm <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_mpm.data.frame <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.data.frame.pop_mpm <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_mpm.pop_mpm <- function(x, to, ...) pop_cast_self(x, to, "pop_mpm", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_mpm.tbl_df <- function(x, to, ...) pop_cast_self(x, to, "pop_mpm", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.tbl_df.pop_mpm <- function(x, to, ...) {
  vctrs::tib_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_mpm.data.frame <- function(x, to, ...) pop_cast_self(x, to, "pop_mpm", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.data.frame.pop_mpm <- function(x, to, ...) {
  vctrs::df_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_restore
vec_restore.pop_genotypes <- function(x, to, ...) pop_restore(x, to, "pop_genotypes")

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_genotypes.pop_genotypes <- function(x, y, ...) {
  pop_ptype2_self(x, y, "pop_genotypes", ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_genotypes.tbl_df <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.tbl_df.pop_genotypes <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_genotypes.data.frame <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.data.frame.pop_genotypes <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_genotypes.pop_genotypes <- function(x, to, ...) pop_cast_self(x, to, "pop_genotypes", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_genotypes.tbl_df <- function(x, to, ...) pop_cast_self(x, to, "pop_genotypes", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.tbl_df.pop_genotypes <- function(x, to, ...) {
  vctrs::tib_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_genotypes.data.frame <- function(x, to, ...) pop_cast_self(x, to, "pop_genotypes", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.data.frame.pop_genotypes <- function(x, to, ...) {
  vctrs::df_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_restore
vec_restore.pop_capture <- function(x, to, ...) pop_restore(x, to, "pop_capture")

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_capture.pop_capture <- function(x, y, ...) {
  pop_ptype2_self(x, y, "pop_capture", ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_capture.tbl_df <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.tbl_df.pop_capture <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_capture.data.frame <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.data.frame.pop_capture <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_capture.pop_capture <- function(x, to, ...) pop_cast_self(x, to, "pop_capture", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_capture.tbl_df <- function(x, to, ...) pop_cast_self(x, to, "pop_capture", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.tbl_df.pop_capture <- function(x, to, ...) {
  vctrs::tib_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_capture.data.frame <- function(x, to, ...) pop_cast_self(x, to, "pop_capture", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.data.frame.pop_capture <- function(x, to, ...) {
  vctrs::df_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_restore
vec_restore.pop_result <- function(x, to, ...) pop_restore(x, to, "pop_result")

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_result.pop_result <- function(x, y, ...) {
  pop_ptype2_self(x, y, "pop_result", ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_result.tbl_df <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.tbl_df.pop_result <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.pop_result.data.frame <- function(x, y, ...) vctrs::tib_ptype2(strip_pop(x), y, ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.data.frame.pop_result <- function(x, y, ...) vctrs::tib_ptype2(x, strip_pop(y), ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_result.pop_result <- function(x, to, ...) pop_cast_self(x, to, "pop_result", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_result.tbl_df <- function(x, to, ...) pop_cast_self(x, to, "pop_result", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.tbl_df.pop_result <- function(x, to, ...) {
  vctrs::tib_cast(strip_pop(x), to, ...)
}

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.pop_result.data.frame <- function(x, to, ...) pop_cast_self(x, to, "pop_result", ...)

#' @rdname tidypopr-vctrs
#' @exportS3Method vctrs::vec_cast
vec_cast.data.frame.pop_result <- function(x, to, ...) {
  vctrs::df_cast(strip_pop(x), to, ...)
}
