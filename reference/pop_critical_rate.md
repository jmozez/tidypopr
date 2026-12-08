# Critical rate of environmental change

`pop_critical_rate()` gives the fastest steady rate of change in the
optimum phenotype that a population can track without declining, from
the quantitative genetic model of Lynch and Lande (1993) and Buerger and
Lynch (1995). With Gaussian stabilising selection of width \\\omega^2\\,
phenotypic variance \\\sigma^2\\, heritability \\h^2\\ and intrinsic
growth rate \\r_0\\, \$\$k_c = h^2 \sigma^2 \sqrt{\frac{2 r_0 +
\log\[\omega^2 / (\omega^2 + \sigma^2)\]} {\omega^2 + \sigma^2}}\$\$
Faster change makes the lag behind the optimum, and the resulting
fitness load, too large for the population to replace itself.

## Usage

``` r
pop_critical_rate(r0, h2, var_p, omega2)
```

## Arguments

- r0:

  Intrinsic (maximum) log growth rate per generation.

- h2:

  Heritability.

- var_p:

  Phenotypic variance \\\sigma^2\\.

- omega2:

  Width of stabilising selection \\\omega^2\\.

## Value

A numeric vector of critical rates (phenotypic units per generation);
`0` where the standing load alone prevents growth.

## References

Lynch, M. and Lande, R. (1993). Evolution and extinction in response to
environmental change. In *Biotic Interactions and Global Change* (eds P.
Kareiva, J. Kingsolver and R. Huey), pp. 234-250. Sinauer, Sunderland.

Buerger, R. and Lynch, M. (1995). Evolution and extinction in a changing
environment: a quantitative-genetic analysis. *Evolution*, 49, 151-163.
[doi:10.1111/j.1558-5646.1995.tb05967.x](https://doi.org/10.1111/j.1558-5646.1995.tb05967.x)

## See also

Other eco-evolutionary dynamics:
[`pop_eco_evo_sim()`](https://tidypopr.in4metrix.dev/reference/pop_eco_evo_sim.md)

## Examples

``` r
pop_critical_rate(r0 = 0.5, h2 = c(0.1, 0.3, 0.6), var_p = 1, omega2 = 10)
#> [1] 0.02867831 0.08603492 0.17206984
```
