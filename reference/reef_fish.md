# Simulated reef fish genotypes

Microsatellite genotypes of 40 fish from each of four reefs in Papua New
Guinea at 12 loci, simulated from an island model with `Fst = 0.05`
(Balding-Nichols allele frequencies). Fish at Milne Bay are slightly
inbred (`F = 0.15`), and 25 genotypes are missing. Simulated (see
`data-raw/datasets.R`), so the true values are known.

## Usage

``` r
reef_fish
```

## Format

A tibble with 1,920 rows: `fish`, `reef`, `locus` and `genotype` (allele
sizes such as `"104/112"`).
