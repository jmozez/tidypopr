# Wright-Fisher simulation of drift, selection, mutation and migration

`pop_wright_fisher()` simulates the frequency of allele \\A\\ at a
biallelic locus in a Wright-Fisher population of \\N_e\\ diploid
individuals. Each generation applies, in order, viability selection with
genotype fitnesses \\w\_{AA} = 1 + s\\, \\w\_{Aa} = 1 + hs\\, \\w\_{aa}
= 1\\; mutation (\\A \to a\\ at rate `mu` and \\a \to A\\ at rate `nu`);
island-model migration (a fraction `m` of genes replaced from a source
with frequency `p_migrant`); and binomial sampling of \\2N_e\\ genes.

## Usage

``` r
pop_wright_fisher(
  ne = 100,
  generations = 100,
  p0 = 0.5,
  s = 0,
  h = 0.5,
  mu = 0,
  nu = 0,
  m = 0,
  p_migrant = 0.5,
  nsim = 10
)
```

## Arguments

- ne:

  Effective population size (diploid individuals).

- generations:

  Number of generations.

- p0:

  Starting frequency of allele \\A\\.

- s, h:

  Selection coefficient and dominance.

- mu, nu:

  Forward and backward mutation rates.

- m, p_migrant:

  Migration rate and allele frequency of migrants.

- nsim:

  Number of replicate populations.

## Value

A `<pop_result>` with columns `sim`, `generation`, `p` and `het`
(expected heterozygosity \\2p(1-p)\\).
[glance()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
summarises fixation and loss, and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws the trajectories.

## References

Fisher, R. A. (1930). *The Genetical Theory of Natural Selection*.
Clarendon Press, Oxford.

Wright, S. (1931). Evolution in Mendelian populations. *Genetics*, 16,
97-159.
[doi:10.1093/genetics/16.2.97](https://doi.org/10.1093/genetics/16.2.97)

## See also

Other drift and selection:
[`pop_fixation_prob()`](https://tidypopr.in4metrix.dev/reference/pop_fixation_prob.md)

## Examples

``` r
set.seed(1)
wf <- pop_wright_fisher(ne = 50, generations = 100, p0 = 0.5, s = 0.05, nsim = 20)
glance(wf)
#> # A tibble: 1 × 8
#>    nsim    ne generations p_fixed p_lost mean_final_p het_ratio_observed
#>   <dbl> <dbl>       <dbl>   <dbl>  <dbl>        <dbl>              <dbl>
#> 1    20    50         100     0.6    0.1        0.806              0.169
#> # ℹ 1 more variable: het_ratio_expected <dbl>
autoplot(wf)
```
