# tidypopr

tidypopr brings population ecology and population genetics into the
tidyverse: data frames in, tibbles out, with
[`tidy()`](https://generics.r-lib.org/reference/tidy.html),
[`glance()`](https://generics.r-lib.org/reference/glance.html),
[`augment()`](https://generics.r-lib.org/reference/augment.html) and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
methods.

| Topic | Functions | Method |
|----|----|----|
| Population growth | [`pop_growth()`](https://tidypopr.in4metrix.dev/reference/pop_growth.md) | Exponential, logistic and Gompertz curves by maximum likelihood, compared by AIC |
| Growth models | [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md), [`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md), [`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md), [`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md) | Theta-logistic, Ricker and Beverton-Holt models; parametric bootstrap tests for density dependence; Gompertz state-space model with process and observation error |
| Matrix models | [`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md), [`pop_sensitivity()`](https://tidypopr.in4metrix.dev/reference/pop_sensitivity.md), [`pop_project()`](https://tidypopr.in4metrix.dev/reference/pop_project.md) | Growth rate, stable stages, reproductive values, sensitivities, elasticities, R0, generation time; deterministic and stochastic projection (Caswell 2001) |
| Matrix and IPM | [`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md), [`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md), [`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md), [`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md), [`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md), [`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md) | Collections of matrices with survival and reproduction submatrices, Leslie matrices, life history traits, life table response experiments, stochastic growth rate, integral projection models |
| Viability | [`pop_pva()`](https://tidypopr.in4metrix.dev/reference/pop_pva.md), [`pop_pva_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_pva_matrix.md), [`pop_critical_rate()`](https://tidypopr.in4metrix.dev/reference/pop_critical_rate.md) | Risk of quasi-extinction from counts, diffusion approximation with bootstrap limits (Dennis et al. 1991); from sequences of matrices; critical rate of environmental change |
| Mark-recapture | [`pop_lincoln()`](https://tidypopr.in4metrix.dev/reference/pop_lincoln.md), [`pop_cjs()`](https://tidypopr.in4metrix.dev/reference/pop_cjs.md) | Chapman’s abundance estimator; Cormack-Jolly-Seber survival models (Lebreton et al. 1992) |
| Capture-recapture | [`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md), [`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md), [`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md), [`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md), [`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md) | Schnabel census, closed population models (M0, Mt, Mb, Mh), Jolly-Seber abundance and recruitment, Pollock’s robust design |
| Distance sampling | [`pop_distance()`](https://tidypopr.in4metrix.dev/reference/pop_distance.md) | Half-normal and hazard-rate detection functions for line transects |
| Metapopulations | [`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md), [`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md), [`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md), [`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md) | Levins model, incidence function model (Hanski 1994), metapopulation capacity |
| Harvest | [`pop_msy()`](https://tidypopr.in4metrix.dev/reference/pop_msy.md), [`pop_surplus_production()`](https://tidypopr.in4metrix.dev/reference/pop_surplus_production.md), [`pop_stock_recruit()`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit.md), [`pop_harvest_sim()`](https://tidypopr.in4metrix.dev/reference/pop_harvest_sim.md) | Maximum sustainable yield, surplus production, Ricker and Beverton-Holt stock-recruitment, harvest strategy simulation |
| Population genetics | [`pop_hwe()`](https://tidypopr.in4metrix.dev/reference/pop_hwe.md), [`pop_fst()`](https://tidypopr.in4metrix.dev/reference/pop_fst.md) | Exact and Monte Carlo Hardy-Weinberg tests, heterozygosity; Weir and Cockerham’s F-statistics, with bootstrap and pairwise values |
| Genotypes and differentiation | [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md), [`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md), [`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md), [`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md), [`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md), [`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md), [`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md), [`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md) | Allele frequencies, diversity, F-statistics and Jost’s D, isolation by distance, pedigree inbreeding, heterozygosity-excess bottleneck tests |
| Ne and drift | [`pop_ne_ld()`](https://tidypopr.in4metrix.dev/reference/pop_ne_ld.md), [`pop_ne_temporal()`](https://tidypopr.in4metrix.dev/reference/pop_ne_temporal.md), [`pop_ne_sex_ratio()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md), [`pop_wright_fisher()`](https://tidypopr.in4metrix.dev/reference/pop_wright_fisher.md), [`pop_fixation_prob()`](https://tidypopr.in4metrix.dev/reference/pop_fixation_prob.md) | Linkage disequilibrium (Waples and Do 2008), temporal and demographic effective size; Wright-Fisher simulation and fixation probabilities |
| Eco-evolutionary | [`pop_eco_evo_sim()`](https://tidypopr.in4metrix.dev/reference/pop_eco_evo_sim.md) | Population persistence under a moving phenotypic optimum |
| Tidymodels | [`step_pop_growth_rate()`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md), [`step_pop_density_lags()`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md), [`step_pop_connectivity()`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md), [`pop_time_block_cv()`](https://tidypopr.in4metrix.dev/reference/pop_time_block_cv.md), [`pop_leave_pop_out()`](https://tidypopr.in4metrix.dev/reference/pop_leave_pop_out.md), [`median_sym_accuracy()`](https://tidypopr.in4metrix.dev/reference/median_sym_accuracy.md), [`sym_signed_bias()`](https://tidypopr.in4metrix.dev/reference/sym_signed_bias.md) | Recipe steps, blocked and leave-one-population-out resampling, accuracy metrics for counts, and a parsnip stock-recruitment model |
| Advice | [`pop_advise()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md), [`pop_interpret()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md) | Which method, what to check, and plain-language results, also through [tidyvisor](https://tidyvisor.in4metrix.dev/) |

Every method is written in base R and checked in the tests against an
established package: popbio for matrix models and viability, marked for
Cormack-Jolly-Seber models, FSA for mark-recapture, HardyWeinberg for
exact tests and hierfstat for F-statistics. The further modules are
checked against published values, closed-form results and simulated data
with known true values.

## Installation

The quickest and most reliable way to install `tidypopr` is from
r-universe, which serves ready-made binaries for Windows and macOS. You
do not need Rtools, Xcode or a compiler:

``` r

install.packages(
  "tidypopr",
  repos = c("https://jmozez.r-universe.dev", "https://cloud.r-project.org")
)
```

Listing both repositories means every dependency also arrives as a
binary. Binaries are built for the current R release and the one before
it, so update R first if you are more than a release behind (the minimum
is R 4.1.0). `tidypopr` is pure R, so even a source install needs no
compiler. If anything goes wrong, see [Installation and
troubleshooting](https://tidypopr.in4metrix.dev/articles/installation.html).

**For developers only:** installing from GitHub with
`pak::pak("jmozez/tidypopr")` or
`remotes::install_github("jmozez/tidypopr")` builds from source. On
Windows that needs
[Rtools](https://cran.r-project.org/bin/windows/Rtools/), and on macOS
it needs the Xcode command-line tools (and gfortran for some packages).
Most users should use the r-universe line above instead.

## Population growth

``` r

library(tidypopr)
fits <- pop_growth(cultures, day, count, .by = culture)
glance(fits)
#> # A tibble: 3 × 7
#>   culture best_model     n     r     K   aic dispersion
#>   <chr>   <chr>      <int> <dbl> <dbl> <dbl>      <dbl>
#> 1 A       logistic      21 0.633  386.  275.       6.79
#> 2 B       gompertz      21 0.174  720.  298.       8.57
#> 3 C       logistic      21 0.771  305.  219.       3.88
autoplot(fits)
```

![](reference/figures/README-growth-1.png)

Density-dependent models for the Hudson’s Bay lynx trappings, compared
by AIC:

``` r

pop_growth_fit(lynx_hudson, year, trappings, model = c("exponential", "ricker", "gompertz"))
#> # A pop_result: growth: 3 x 10
#>   model            r     K theta sigma n_obs loglik  aicc delta_aicc  weight
#>   <chr>        <dbl> <dbl> <dbl> <dbl> <int>  <dbl> <dbl>      <dbl>   <dbl>
#> 1 exponential 0.0224   NA     NA 0.825   113  -139.  281.     10.0   0.00406
#> 2 ricker      0.268  1661.    NA 0.785   113  -133.  272.      0.880 0.390  
#> 3 gompertz    0.230   882.    NA 0.782   113  -133.  271.      0     0.606
```

## Matrix population models

Teasel is a monocarpic perennial: flowering plants die after setting
seed, so the fertilities are the last column of its matrix.

``` r

fert <- teasel * 0
fert[, "flowering"] <- teasel[, "flowering"]
fit <- pop_matrix(teasel, fertility = fert)
glance(fit)
#> # A tibble: 1 × 6
#>   lambda log_lambda damping_ratio    R0 generation_time stages
#>    <dbl>      <dbl>         <dbl> <dbl>           <dbl>  <int>
#> 1   2.33      0.848          1.32  14.4            3.15      6
autoplot(fit)
```

![](reference/figures/README-matrix-1.png)

Life history traits for a collection of classic matrices, and the
stochastic growth rate of mountain golden heather:

``` r

pop_life_history(mpm_classics)
#> # A pop_mpm: 3 matrices (6, 4, 5 stages) in `A`
#>   species    common_name kingdom source A        U        F        lambda     r0
#>   <chr>      <chr>       <chr>   <chr>  <list>   <list>   <list>    <dbl>  <dbl>
#> 1 Dipsacus … Teasel      Plantae Werne… <dbl[…]> <dbl[…]> <dbl[…]>  2.33  14.4  
#> 2 Orcinus o… Killer wha… Animal… Braul… <dbl[…]> <dbl[…]> <dbl[…]>  1.03   2.01 
#> 3 Caretta c… Loggerhead… Animal… Crowd… <dbl[…]> <dbl[…]> <dbl[…]>  0.952  0.455
#> # ℹ 3 more variables: generation_time <dbl>, life_expectancy <dbl>,
#> #   p_reproduce <dbl>
set.seed(1)
pop_stoch_lambda(mpm_hudsonia, years = 2000)
#> # A pop_result: stoch_lambda: 1 x 7
#>   n_matrices lambda_mean_matrix log_lambda_s conf.low conf.high
#>        <int>              <dbl>        <dbl>    <dbl>     <dbl>
#> 1          4              0.966      -0.0386  -0.0415   -0.0356
#> # ℹ 2 more variables: log_lambda_s_tuljapurkar <dbl>, lambda_s <dbl>
```

An integral projection model built from individual size and fate data:

``` r

pop_ipm(ipm_plants, size, size_next, surv, fec, n_mesh = 80) |> glance()
#> # A tibble: 1 × 10
#>   lambda damping_ratio establishment n_mesh  lower upper matrix   mat_u   
#>    <dbl>         <dbl>         <dbl>  <int>  <dbl> <dbl> <list>   <list>  
#> 1  0.908          1.49        0.0205     80 -0.552  8.03 <dbl[…]> <dbl[…]>
#> # ℹ 2 more variables: mat_f <list>, mesh <list>
```

## Population viability

The risk that the Yellowstone grizzly bear population falls to 20 adult
females:

``` r

risk <- pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1)
glance(risk)
#> # A tibble: 1 × 13
#>       mu  mu_low mu_high sigma2 sigma2_low sigma2_high lambda_geometric counts
#>    <dbl>   <dbl>   <dbl>  <dbl>      <dbl>       <dbl>            <dbl>  <int>
#> 1 0.0213 -0.0162  0.0589 0.0131    0.00867      0.0218             1.02     39
#> # ℹ 5 more variables: start <int>, threshold <dbl>, horizon <dbl>,
#> #   prob_horizon <dbl>, prob_ultimate <dbl>
autoplot(risk)
```

![](reference/figures/README-pva-1.png)

## Survival from capture histories

``` r

cjs <- pop_cjs(dipper, history = ch, model = c("constant", "phi_time", "p_time", "time"))
glance(cjs)
#> # A tibble: 4 × 9
#>   model    loglik n_par   aic  aicc animals occasions converged delta_aicc
#>   <chr>     <dbl> <dbl> <dbl> <dbl>   <int>     <int> <lgl>          <dbl>
#> 1 constant  -333.     2  671.  671.     255         7 TRUE            0   
#> 2 phi_time  -330.     7  674.  674.     255         7 TRUE            3.30
#> 3 p_time    -332.     7  678.  679.     255         7 TRUE            8.05
#> 4 time      -328.    11  679.  680.     255         7 TRUE            9.15
```

## Closed populations and distance sampling

``` r

hares <- pop_capture(snowshoe_hares, ch)
pop_closed(hares, model = c("M0", "Mt", "Mb", "Mh2"))
#> # A pop_result: closed: 4 x 10
#>   model     N std.error conf.low conf.high n_seen n_par loglik  aicc delta_aicc
#>   <chr> <dbl>     <dbl>    <dbl>     <dbl>  <dbl> <int>  <dbl> <dbl>      <dbl>
#> 1 M0     74.7      3.39     70.6      85.1     68     2  -39.5  83.1       5.34
#> 2 Mt     74.3      3.29     70.4      84.5     68     7  -34.3  84.6       6.78
#> 3 Mb     79.1      7.31     71.4     104.      68     3  -39.0  84.3       6.50
#> 4 Mh2    76.7      4.13     71.6      89.0     68     4  -34.6  77.8       0
pop_distance(line_transects, distance, effort = 50, truncation = 40,
             key = c("half_normal", "hazard_rate"))
#> # A pop_result: distance: 2 x 11
#>   key            n   esw p_detect density std.error conf.low conf.high abundance
#>   <chr>      <int> <dbl>    <dbl>   <dbl>     <dbl>    <dbl>     <dbl>     <dbl>
#> 1 half_norm…   403  20.2    0.504   0.200    0.0127    0.177     0.226        NA
#> 2 hazard_ra…   403  22.0    0.550   0.183    0.0131    0.159     0.211        NA
#> # ℹ 2 more variables: aic <dbl>, delta_aic <dbl>
```

## Metapopulations and harvest

``` r

pop_levins(metapop_sim, patch, year, occupied)
#> # A pop_result: levins: 1 x 7
#>   extinction colonisation p_star p_star_levins p_mean n_transitions loglik
#>        <dbl>        <dbl>  <dbl>         <dbl>  <dbl>         <int>  <dbl>
#> 1      0.221        0.477  0.482         0.537  0.415           540  -267.
pop_msy(model = "logistic", r = 0.4, K = 1000)
#> # A tibble: 1 × 7
#>   model        r     K theta b_msy   msy u_msy
#>   <chr>    <dbl> <dbl> <lgl> <dbl> <dbl> <dbl>
#> 1 logistic   0.4  1000 NA     500.   100 0.167
```

## Population genetics

``` r

pop_fst(reef_fish, genotype, locus, reef, nboot = 1000, seed = 1) |> tail(3)
#> # A tibble: 3 × 6
#>   locus    Fst   Fit    Fis Fst_low Fst_high
#>   <chr>  <dbl> <dbl>  <dbl>   <dbl>    <dbl>
#> 1 L11   0.0258 0.157 0.135  NA       NA     
#> 2 L12   0.0454 0.106 0.0639 NA       NA     
#> 3 all   0.0641 0.107 0.0463  0.0475   0.0831
pop_fst(reef_fish, genotype, locus, reef, pairwise = TRUE)
#> # A tibble: 6 × 3
#>   pop1      pop2            Fst
#>   <chr>     <chr>         <dbl>
#> 1 Kimbe     Madang       0.0536
#> 2 Kimbe     Milne Bay    0.0683
#> 3 Kimbe     Port Moresby 0.0672
#> 4 Madang    Milne Bay    0.0520
#> 5 Madang    Port Moresby 0.0705
#> 6 Milne Bay Port Moresby 0.0709
```

Microsatellite differentiation among the cat colonies of Nancy, and the
effective size of a simulated population from two temporal samples:

``` r

cats <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
pop_differentiation(cats)
#> # A pop_result: fstats: 10 x 9
#>    locus      fst    fit      fis    gst gst_hedrick jost_d    hs    ht
#>    <chr>    <dbl>  <dbl>    <dbl>  <dbl>       <dbl>  <dbl> <dbl> <dbl>
#>  1 fca23   0.0675 0.165   0.104   0.0694       0.287 0.230  0.744 0.799
#>  2 fca37   0.0699 0.260   0.205   0.0591       0.145 0.0874 0.567 0.603
#>  3 fca43   0.0689 0.151   0.0886  0.0623       0.258 0.205  0.744 0.794
#>  4 fca45   0.0765 0.0752 -0.00145 0.0729       0.266 0.204  0.708 0.764
#>  5 fca77   0.100  0.279   0.199   0.0960       0.467 0.407  0.783 0.866
#>  6 fca78   0.0703 0.184   0.123   0.0641       0.185 0.126  0.634 0.677
#>  7 fca90   0.0917 0.210   0.130   0.0904       0.368 0.302  0.741 0.814
#>  8 fca96   0.110  0.194   0.0949  0.119        0.385 0.297  0.675 0.766
#>  9 fca8    0.102  0.235   0.149   0.0962       0.460 0.399  0.779 0.862
#> 10 overall 0.0849 0.195   0.121   0.0821       0.298 0.199  0.708 0.772
ne <- pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample)
pop_ne_temporal(ne, generations = 10)
#> # A pop_result: ne_temporal: 1 x 10
#>   method           f    ne conf.low conf.high    s0    st n_loci n_alleles    df
#>   <chr>        <dbl> <dbl>    <dbl>     <dbl> <dbl> <dbl>  <int>     <dbl> <dbl>
#> 1 jorde_ryman 0.0277  455.     253.      995.    60    60     20       135   115
```

## Tidymodels

Blocked cross-validation keeps whole runs of years together, so a model
is never assessed on years that sit between its training years:

``` r

folds <- pop_time_block_cv(lynx_hudson, year, v = 5, gap = 2)
folds
#> # A tibble: 5 × 2
#>   splits          id     
#>   <list>          <chr>  
#> 1 <split [89/23]> Block01
#> 2 <split [87/23]> Block02
#> 3 <split [88/22]> Block03
#> 4 <split [87/23]> Block04
#> 5 <split [89/23]> Block05
```

## Plain-language results

``` r

pop_interpret(fit)
#> 
#> ── tidyvisor: what the results show ────────────────────────────────────────────
#> 
#> ── Matrix model ──
#> 
#> • The population grows by a factor lambda = 2.33 per time step (133% per step)
#>   once the stage structure is stable.
#> • The transition with the highest elasticity is large to flowering (0.293): a
#>   1% change in it changes lambda by 0.293%.
#> • The damping ratio is 1.32: the population converges quickly to the stable
#>   structure.
#> • Net reproductive rate R0 = 14.4; generation time 3.15 time steps.
#> 
#> ── What to do next ──
#> 
#> • Elasticities assume proportional changes; check that the most elastic rate
#>   can realistically be changed by management.
#> • Add uncertainty: bootstrap the vital rates or project with matrices from good
#>   and bad years (pop_project).
#> 
#> ── For the paper ──
#> 
#> • Results: give the matrix, lambda with a confidence interval, and the
#>   elasticities.
#> • Methods: the life cycle, census timing and how each vital rate was estimated,
#>   and the software (R 4.5.3, tidypopr 0.1.0; citation("tidypopr")).
```

## Data

| Dataset | Contents | Source | Simulated |
|----|----|----|----|
| `teasel` | Stage-classified matrix for teasel (*Dipsacus sylvestris*) | Werner and Caswell (1977), Example 5.2 in Caswell (2001) | No |
| `grizzly` | Adult female grizzly bears in Yellowstone, 1959-1997 | Eberhardt et al. (1986) and Haroldson (1999), Table 3.1 in Morris and Doak (2002) | No |
| `dipper` | Capture histories of 294 European dippers | Marzolin; Lebreton et al. (1992), via marked | No |
| `cultures` | Daily counts from three logistic cultures | Simulated with known growth rates and carrying capacities | Yes |
| `reef_fish` | Microsatellite genotypes of reef fish | Simulated with known differentiation | Yes |
| `lynx_hudson` | Hudson’s Bay Company lynx trappings, 1821-1934 | Elton and Nicholson (1942), via R’s [`datasets::lynx`](https://rdrr.io/r/datasets/lynx.html) | No |
| `mpm_classics` | Teasel, killer whale and loggerhead sea turtle matrices | Werner and Caswell (1977); Brault and Caswell (1993); Crowder et al. (1994) | No |
| `mpm_hudsonia` | Annual matrices for *Hudsonia montana*, 1985-1988 | Frost (1990), via Morris and Doak (2002) and popbio | No |
| `snowshoe_hares` | Capture histories of 68 snowshoe hares over six days | Otis et al. (1978), via Rcapture | No |
| `nancy_cats` | Microsatellite genotypes of urban cats in Nancy | Pontier, via adegenet | No |
| `nancy_coords` | Locations of the Nancy cat colonies | adegenet | No |
| `ipm_plants` | Plant size, survival and fecundity for an IPM | Simulated | Yes |
| `line_transects` | Perpendicular detection distances | Simulated | Yes |
| `metapop_sim` | Patch occupancy over time | Simulated | Yes |
| `fishery_sim` | Catch and catch per unit effort | Simulated | Yes |
| `salmon_sim` | Spawners and recruits | Simulated | Yes |
| `ne_sim` | Temporal genetic samples with known Ne | Simulated | Yes |
| `pedigree_sim` | Pedigree with known inbreeding coefficients | Constructed | Yes |
| `robust_sim` | Robust design capture histories | Simulated | Yes |

The true parameter values of every simulated dataset are given on its
help page, and the scripts that build the data are in `data-raw/`.

## Companion packages

tidypopr works alongside the author’s other tidy packages, all optional:

- [tidymapr](https://tidymapr.in4metrix.dev) is the spatial and remote
  sensing companion. Use it to map tidypopr results, such as patch
  occupancy, connectivity and isolation by distance, and to bring in the
  habitat layers that metapopulation and distance sampling analyses
  need.
- [tidyvisor](https://tidyvisor.in4metrix.dev) is the advisor that
  suggests which analysis fits a question and data set, and explains the
  results. With tidyvisor installed, `tidyvisor::tidyvisor()` hands
  population data and results to
  [`pop_advise()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  and
  [`pop_interpret()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md);
  tidypopr does not need it.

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
[tidyinvadr](https://tidyinvadr.in4metrix.dev/),
[tidybiotek](https://tidybiotek.in4metrix.dev/) and
[tidysoilr](https://tidysoilr.in4metrix.dev/).
