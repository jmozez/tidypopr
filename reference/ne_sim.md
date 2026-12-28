# Simulated temporal genetic samples (simulated)

**Simulated data.** Genotypes at 20 unlinked microsatellite-like loci of
two samples of 60 individuals taken 10 generations apart from an ideal
Wright-Fisher population.

## Usage

``` r
ne_sim
```

## Format

A tibble with 2400 rows and 5 columns:

- sample:

  `"gen00"` or `"gen10"`.

- ind:

  Individual.

- locus:

  Locus.

- allele1,allele2:

  Alleles.

## Source

Simulated (`data-raw/extra-datasets.R`).

## Details

True values: \\N = N_e = 200\\ diploid individuals with random union of
gametes and free recombination, eight starting alleles per locus, 30
generations of burn-in before the first sample.

## Examples

``` r
pop_ne_temporal(pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample),
                generations = 10)
#> # A pop_result: ne_temporal: 1 x 10
#>   method           f    ne conf.low conf.high    s0    st n_loci n_alleles    df
#>   <chr>        <dbl> <dbl>    <dbl>     <dbl> <dbl> <dbl>  <int>     <dbl> <dbl>
#> 1 jorde_ryman 0.0277  455.     253.      995.    60    60     20       135   115
```
