# Demographic effective population size

Vectorised formulas for the effective size of an idealised population,
for use inside
[`dplyr::mutate()`](https://dplyr.tidyverse.org/reference/mutate.html)
and
[`dplyr::summarise()`](https://dplyr.tidyverse.org/reference/summarise.html):

- `pop_ne_sex_ratio()`: unequal sex ratio, \\N_e = 4 N_m N_f / (N_m +
  N_f)\\ (Wright, 1931);

- `pop_ne_harmonic()`: fluctuating population size, the harmonic mean of
  the census sizes over generations;

- `pop_ne_variance()`: variance in lifetime family size \\V_k\\ in a
  population of constant size \\N\\, \\N_e = (4N - 2)/(V_k + 2)\\ (Crow
  and Kimura, 1970).

## Usage

``` r
pop_ne_sex_ratio(males, females)

pop_ne_harmonic(n)

pop_ne_variance(n, vk)
```

## Arguments

- males, females:

  Numbers of breeding males and females.

- n:

  Census sizes (one per generation for `pop_ne_harmonic()`).

- vk:

  Variance in lifetime number of offspring.

## Value

A numeric vector (a single number for `pop_ne_harmonic()`).

## References

Wright, S. (1931). Evolution in Mendelian populations. *Genetics*, 16,
97-159.
[doi:10.1093/genetics/16.2.97](https://doi.org/10.1093/genetics/16.2.97)

Crow, J. F. and Kimura, M. (1970). *An Introduction to Population
Genetics Theory*. Harper and Row, New York.

## See also

Other effective population size:
[`pop_ne_ld()`](https://tidypopr.in4metrix.dev/reference/pop_ne_ld.md),
[`pop_ne_temporal()`](https://tidypopr.in4metrix.dev/reference/pop_ne_temporal.md)

## Examples

``` r
pop_ne_sex_ratio(males = c(5, 50), females = c(95, 50))
#> [1]  19 100
pop_ne_harmonic(c(1000, 20, 1000, 1000))
#> [1] 75.4717
pop_ne_variance(n = 100, vk = c(2, 6))
#> [1] 99.50 49.75
```
