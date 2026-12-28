# Simulated robust design capture histories (simulated)

**Simulated data.** Capture histories from five primary periods of four
secondary occasions each.

## Usage

``` r
robust_sim
```

## Format

A tibble with 1 column, `ch`, of 20-occasion capture histories.

## Source

Simulated (`data-raw/extra-datasets.R`).

## Details

True values: 200 animals at the first primary period, survival 0.8
between primary periods, 50 new recruits entering at each later period
(so true abundances are about 200, 210, 218, 224 and 229) and capture
probability 0.3 on every secondary occasion.

## Examples

``` r
pop_robust_design(pop_capture(robust_sim, ch), primary = rep(1:5, each = 4))
#> # A pop_result: robust_design: 5 x 8
#>   primary     N N_low N_high    phi phi_low phi_high recruits
#>     <int> <dbl> <dbl>  <dbl>  <dbl>   <dbl>    <dbl>    <dbl>
#> 1       1  208.  188.   240.  0.851   0.760    0.911     37.6
#> 2       2  215.  197.   243.  0.809   0.715    0.878     31.6
#> 3       3  205.  191.   229.  0.711   0.620    0.787     79.0
#> 4       4  225.  203.   260. NA      NA       NA         NA  
#> 5       5  228.  204.   264. NA      NA       NA         NA  
```
