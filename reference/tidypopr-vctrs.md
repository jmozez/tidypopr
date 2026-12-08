# vctrs methods for tidypopr classes

These methods let `<pop_mpm>`, `<pop_genotypes>`, `<pop_capture>` and
`<pop_result>` objects work with
[`vctrs::vec_rbind()`](https://vctrs.r-lib.org/reference/vec_bind.html),
[`dplyr::bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html)
and other vctrs-based tools. Two objects with the same metadata combine
into the same class; anything else combines into a plain tibble.

## Usage

``` r
# S3 method for class 'pop_mpm'
vec_restore(x, to, ...)

# S3 method for class 'pop_mpm.pop_mpm'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_mpm.tbl_df'
vec_ptype2(x, y, ...)

# S3 method for class 'tbl_df.pop_mpm'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_mpm.data.frame'
vec_ptype2(x, y, ...)

# S3 method for class 'data.frame.pop_mpm'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_mpm.pop_mpm'
vec_cast(x, to, ...)

# S3 method for class 'pop_mpm.tbl_df'
vec_cast(x, to, ...)

# S3 method for class 'tbl_df.pop_mpm'
vec_cast(x, to, ...)

# S3 method for class 'pop_mpm.data.frame'
vec_cast(x, to, ...)

# S3 method for class 'data.frame.pop_mpm'
vec_cast(x, to, ...)

# S3 method for class 'pop_genotypes'
vec_restore(x, to, ...)

# S3 method for class 'pop_genotypes.pop_genotypes'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_genotypes.tbl_df'
vec_ptype2(x, y, ...)

# S3 method for class 'tbl_df.pop_genotypes'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_genotypes.data.frame'
vec_ptype2(x, y, ...)

# S3 method for class 'data.frame.pop_genotypes'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_genotypes.pop_genotypes'
vec_cast(x, to, ...)

# S3 method for class 'pop_genotypes.tbl_df'
vec_cast(x, to, ...)

# S3 method for class 'tbl_df.pop_genotypes'
vec_cast(x, to, ...)

# S3 method for class 'pop_genotypes.data.frame'
vec_cast(x, to, ...)

# S3 method for class 'data.frame.pop_genotypes'
vec_cast(x, to, ...)

# S3 method for class 'pop_capture'
vec_restore(x, to, ...)

# S3 method for class 'pop_capture.pop_capture'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_capture.tbl_df'
vec_ptype2(x, y, ...)

# S3 method for class 'tbl_df.pop_capture'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_capture.data.frame'
vec_ptype2(x, y, ...)

# S3 method for class 'data.frame.pop_capture'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_capture.pop_capture'
vec_cast(x, to, ...)

# S3 method for class 'pop_capture.tbl_df'
vec_cast(x, to, ...)

# S3 method for class 'tbl_df.pop_capture'
vec_cast(x, to, ...)

# S3 method for class 'pop_capture.data.frame'
vec_cast(x, to, ...)

# S3 method for class 'data.frame.pop_capture'
vec_cast(x, to, ...)

# S3 method for class 'pop_result'
vec_restore(x, to, ...)

# S3 method for class 'pop_result.pop_result'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_result.tbl_df'
vec_ptype2(x, y, ...)

# S3 method for class 'tbl_df.pop_result'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_result.data.frame'
vec_ptype2(x, y, ...)

# S3 method for class 'data.frame.pop_result'
vec_ptype2(x, y, ...)

# S3 method for class 'pop_result.pop_result'
vec_cast(x, to, ...)

# S3 method for class 'pop_result.tbl_df'
vec_cast(x, to, ...)

# S3 method for class 'tbl_df.pop_result'
vec_cast(x, to, ...)

# S3 method for class 'pop_result.data.frame'
vec_cast(x, to, ...)

# S3 method for class 'data.frame.pop_result'
vec_cast(x, to, ...)
```

## Arguments

- x, y, to:

  Objects to restore, combine or cast.

- ...:

  Passed on to the vctrs data frame methods.

## Value

A tibble subclass or a plain tibble.
