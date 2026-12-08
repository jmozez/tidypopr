# Fixation probability of a new or existing allele

`pop_fixation_prob()` gives Kimura's (1962) diffusion approximation for
the probability that an allele at frequency `p0` eventually fixes under
additive selection (genotype fitnesses \\1\\, \\1 + s\\, \\1 + 2s\\) in
a population of effective size \\N_e\\ and census size \\N\\: \$\$u(p) =
\frac{1 - e^{-4 N_e s p}}{1 - e^{-4 N_e s}}\$\$ For a new mutation, `p0`
is \\1/(2N)\\. With \\s = 0\\ the probability is `p0`.

## Usage

``` r
pop_fixation_prob(ne, s, p0 = 1/(2 * ne))
```

## Arguments

- ne:

  Effective population size.

- s:

  Selection coefficient (per allele copy).

- p0:

  Starting allele frequency. Defaults to a single new mutation.

## Value

A numeric vector of probabilities.

## References

Kimura, M. (1962). On the probability of fixation of mutant genes in a
population. *Genetics*, 47, 713-719.
[doi:10.1093/genetics/47.6.713](https://doi.org/10.1093/genetics/47.6.713)

## See also

Other drift and selection:
[`pop_wright_fisher()`](https://tidypopr.in4metrix.dev/reference/pop_wright_fisher.md)

## Examples

``` r
pop_fixation_prob(ne = 1000, s = c(-0.001, 0, 0.001, 0.01))
#> [1] 3.735206e-05 5.000000e-04 2.035279e-03 1.980133e-02
```
