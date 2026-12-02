
<!-- README.md is generated from README.Rmd. Please edit that file -->

# tidypopr <a href="https://tidypopr.in4metrix.dev/"><img src="man/figures/logo.png" align="right" height="139" alt="tidypopr website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/jmozez/tidypopr/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jmozez/tidypopr/actions/workflows/R-CMD-check.yaml)
[![lint](https://github.com/jmozez/tidypopr/actions/workflows/lint.yaml/badge.svg)](https://github.com/jmozez/tidypopr/actions/workflows/lint.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License:
MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jmozez/tidypopr/blob/main/LICENSE.md)
<!-- badges: end -->

tidypopr brings population ecology and population genetics into the
tidyverse: data frames in, tibbles out, with `tidy()`, `glance()`,
`augment()` and `autoplot()` methods.

| Topic               | Functions                                            | Method                                                                                                                                                    |
|---------------------|------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------|
| Population growth   | `pop_growth()`                                       | Exponential, logistic and Gompertz curves by maximum likelihood, compared by AIC                                                                          |
| Matrix models       | `pop_matrix()`, `pop_sensitivity()`, `pop_project()` | Growth rate, stable stages, reproductive values, sensitivities, elasticities, R0, generation time; deterministic and stochastic projection (Caswell 2001) |
| Viability           | `pop_pva()`                                          | Risk of quasi-extinction from counts, diffusion approximation with bootstrap limits (Dennis et al. 1991)                                                  |
| Mark-recapture      | `pop_lincoln()`, `pop_cjs()`                         | Chapman’s abundance estimator; Cormack-Jolly-Seber survival models (Lebreton et al. 1992)                                                                 |
| Population genetics | `pop_hwe()`, `pop_fst()`                             | Exact and Monte Carlo Hardy-Weinberg tests, heterozygosity; Weir and Cockerham’s F-statistics, with bootstrap and pairwise values                         |
| Advice              | `pop_advise()`, `pop_interpret()`                    | Which method, what to check, and plain-language results, also through [tidyvisor](https://tidyvisor.in4metrix.dev/)                                       |

Every method is written in base R and checked in the tests against an
established package: popbio for matrix models and viability, marked for
Cormack-Jolly-Seber models, FSA for mark-recapture, HardyWeinberg for
exact tests and hierfstat for F-statistics.

## Installation

``` r
# install.packages("remotes")
remotes::install_github("jmozez/tidypopr")
```

## Population growth

``` r
library(tidypopr)
fits <- pop_growth(cultures, day, count, .by = culture)
glance(fits)
#> # A tibble: 3 x 7
#>   culture best_model     n     r     K   aic dispersion
#>   <chr>   <chr>      <int> <dbl> <dbl> <dbl>      <dbl>
#> 1 A       logistic      21 0.633  386.  275.       6.79
#> 2 B       gompertz      21 0.174  720.  298.       8.57
#> 3 C       logistic      21 0.771  305.  219.       3.88
autoplot(fits)
```

<img src="man/figures/README-growth-1.png" alt="" width="100%" />

## Matrix population models

Teasel is a monocarpic perennial: flowering plants die after setting
seed, so the fertilities are the last column of its matrix.

``` r
fert <- teasel * 0
fert[, "flowering"] <- teasel[, "flowering"]
fit <- pop_matrix(teasel, fertility = fert)
glance(fit)
#> # A tibble: 1 x 6
#>   lambda log_lambda damping_ratio    R0 generation_time stages
#>    <dbl>      <dbl>         <dbl> <dbl>           <dbl>  <int>
#> 1   2.33      0.848          1.32  14.4            3.15      6
autoplot(fit)
```

<img src="man/figures/README-matrix-1.png" alt="" width="100%" />

## Population viability

The risk that the Yellowstone grizzly bear population falls to 20 adult
females:

``` r
risk <- pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1)
glance(risk)
#> # A tibble: 1 x 13
#>       mu  mu_low mu_high sigma2 sigma2_low sigma2_high lambda_geometric counts
#>    <dbl>   <dbl>   <dbl>  <dbl>      <dbl>       <dbl>            <dbl>  <int>
#> 1 0.0213 -0.0162  0.0589 0.0131    0.00867      0.0218             1.02     39
#> # i 5 more variables: start <int>, threshold <dbl>, horizon <dbl>,
#> #   prob_horizon <dbl>, prob_ultimate <dbl>
autoplot(risk)
```

<img src="man/figures/README-pva-1.png" alt="" width="100%" />

## Survival from capture histories

``` r
cjs <- pop_cjs(dipper, history = ch, model = c("constant", "phi_time", "p_time", "time"))
glance(cjs)
#> # A tibble: 4 x 9
#>   model    loglik n_par   aic  aicc animals occasions converged delta_aicc
#>   <chr>     <dbl> <dbl> <dbl> <dbl>   <int>     <int> <lgl>          <dbl>
#> 1 constant  -333.     2  671.  671.     255         7 TRUE            0   
#> 2 phi_time  -330.     7  674.  674.     255         7 TRUE            3.30
#> 3 p_time    -332.     7  678.  679.     255         7 TRUE            8.05
#> 4 time      -328.    11  679.  680.     255         7 TRUE            9.15
```

## Population genetics

``` r
pop_fst(reef_fish, genotype, locus, reef, nboot = 1000, seed = 1) |> tail(3)
#> # A tibble: 3 x 6
#>   locus    Fst   Fit    Fis Fst_low Fst_high
#>   <chr>  <dbl> <dbl>  <dbl>   <dbl>    <dbl>
#> 1 L11   0.0258 0.157 0.135  NA       NA     
#> 2 L12   0.0454 0.106 0.0639 NA       NA     
#> 3 all   0.0641 0.107 0.0463  0.0475   0.0831
pop_fst(reef_fish, genotype, locus, reef, pairwise = TRUE)
#> # A tibble: 6 x 3
#>   pop1      pop2            Fst
#>   <chr>     <chr>         <dbl>
#> 1 Kimbe     Madang       0.0536
#> 2 Kimbe     Milne Bay    0.0683
#> 3 Kimbe     Port Moresby 0.0672
#> 4 Madang    Milne Bay    0.0520
#> 5 Madang    Port Moresby 0.0705
#> 6 Milne Bay Port Moresby 0.0709
```

## Plain-language results

``` r
pop_interpret(fit)
#> 
#> -- tidyvisor: what the results show --------------------------------------------
#> 
#> -- Matrix model --
#> 
#> * The population grows by a factor lambda = 2.33 per time step (133% per step)
#>   once the stage structure is stable.
#> * The transition with the highest elasticity is large to flowering (0.293): a
#>   1% change in it changes lambda by 0.293%.
#> * The damping ratio is 1.32: the population converges quickly to the stable
#>   structure.
#> * Net reproductive rate R0 = 14.4; generation time 3.15 time steps.
#> 
#> -- What to do next --
#> 
#> * Elasticities assume proportional changes; check that the most elastic rate
#>   can realistically be changed by management.
#> * Add uncertainty: bootstrap the vital rates or project with matrices from good
#>   and bad years (pop_project).
#> 
#> -- For the paper --
#> 
#> * Results: give the matrix, lambda with a confidence interval, and the
#>   elasticities.
#> * Methods: the life cycle, census timing and how each vital rate was estimated,
#>   and the software (R 4.3.3, tidypopr 0.1.0; citation("tidypopr")).
```

## Citation

``` r
citation("tidypopr")
```

tidypopr is part of a family of packages with
[tidydiversity](https://tidydiversity.in4metrix.dev/),
[tidymapr](https://tidymapr.in4metrix.dev/),
[tidyvisor](https://tidyvisor.in4metrix.dev/),
[tidyepidemio](https://tidyepidemio.in4metrix.dev/),
[tidymetr](https://tidymetr.in4metrix.dev/),
[tidyinvasion](https://tidyinvasion.in4metrix.dev/),
[tidybiotek](https://tidybiotek.in4metrix.dev/) and
[tidysoilr](https://tidysoilr.in4metrix.dev/).
