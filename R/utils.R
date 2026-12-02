# Internal helpers.

# The column named by a tidy-select argument, as a string.
pop_col <- function(data, arg, what) {
  pos <- tidyselect::eval_select(arg, data)
  if (length(pos) != 1) {
    cli::cli_abort("Choose exactly one column for {.arg {what}}.", call = NULL)
  }
  names(pos)
}

# Group columns from a tidy-select `.by`.
pop_by <- function(data, by) {
  if (rlang::quo_is_null(by)) return(character())
  names(tidyselect::eval_select(by, data))
}

# Split a data frame by grouping columns, keeping the keys.
pop_split <- function(data, by) {
  if (!length(by)) return(list(list(key = tibble::tibble(), data = data)))
  key <- interaction(data[by], drop = TRUE, lex.order = TRUE)
  lapply(split(seq_len(nrow(data)), key), function(i) {
    list(key = tibble::as_tibble(data[i[1], by, drop = FALSE]), data = data[i, , drop = FALSE])
  })
}

check_df <- function(x, arg = "data") {
  if (!is.data.frame(x)) cli::cli_abort("{.arg {arg}} must be a data frame.", call = NULL)
}

check_prob <- function(x, arg) {
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || x <= 0 || x >= 1) {
    cli::cli_abort("{.arg {arg}} must be a single number between 0 and 1.", call = NULL)
  }
}

new_pop_tbl <- function(x, class, ...) {
  x <- tibble::as_tibble(x)
  attrs <- list(...)
  for (a in names(attrs)) attr(x, a) <- attrs[[a]]
  class(x) <- unique(c(class, "pop_tbl", class(x)))
  x
}

#' @export
tidy.pop_tbl <- function(x, ...) {
  out <- x
  class(out) <- setdiff(class(out), c(class(x)[1], "pop_tbl"))
  attributes(out) <- attributes(out)[c("names", "row.names", "class")]
  out
}

z_level <- function(level) stats::qnorm(1 - (1 - level) / 2)

# Prefix a result with its group key (if any).
with_key <- function(key, x) {
  if (!ncol(key)) return(x)
  dplyr::bind_cols(key[rep(1, nrow(x)), , drop = FALSE], x)
}
