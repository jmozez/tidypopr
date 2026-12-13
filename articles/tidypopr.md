# Get started with tidypopr

tidypopr answers the classic questions of population ecology and
population genetics with tidy data frames in and tibbles out. This
article walks through each with the data that come with the package.

``` r

library(tidypopr)
```

## How fast is a population growing?

[`pop_growth()`](https://tidypopr.in4metrix.dev/reference/pop_growth.md)
fits exponential, logistic and Gompertz curves by maximum likelihood.
Counts are usually noisier than a Poisson model allows, so the standard
errors are widened by the estimated dispersion. The `cultures` data are
simulated, so the true values are known: r = 0.6, 0.45 and 0.8 per day,
K = 400, 550 and 300.

``` r

fits <- pop_growth(cultures, day, count, .by = culture)
fits[c("culture", "model", "r", "r_low", "r_high", "K", "delta_aic")]
#> # A tibble: 9 × 7
#>   culture model            r  r_low r_high     K delta_aic
#>   <chr>   <chr>        <dbl>  <dbl>  <dbl> <dbl>     <dbl>
#> 1 A       exponential 0.0962 0.0589  0.134   NA     1057. 
#> 2 A       logistic    0.633  0.500   0.766  386.       0  
#> 3 A       gompertz    0.299  0.219   0.379  412.      82.7
#> 4 B       exponential 0.150  0.119   0.182   NA      543. 
#> 5 B       logistic    0.415  0.326   0.504  563.      11.7
#> 6 B       gompertz    0.174  0.126   0.221  720.       0  
#> 7 C       exponential 0.0763 0.0452  0.107   NA      760. 
#> 8 C       logistic    0.771  0.610   0.932  305.       0  
#> 9 C       gompertz    0.399  0.313   0.485  316.      19.6
autoplot(fits)
```

![](tidypopr_files/figure-html/unnamed-chunk-3-1.png)

Logistic and Gompertz curves differ mainly in where the growth is
fastest. When they are within 2 AIC units, the data cannot tell them
apart.

## Which life stages matter? Matrix models

A projection matrix holds the probability of moving from each stage
(column) to each stage (row) in a year, and the fertilities. For teasel,
flowering plants die after setting seed, so the fertilities are the last
column.

``` r

fert <- teasel * 0
fert[, "flowering"] <- teasel[, "flowering"]
fit <- pop_matrix(teasel, fertility = fert)
glance(fit)
#> # A tibble: 1 × 6
#>   lambda log_lambda damping_ratio    R0 generation_time stages
#>    <dbl>      <dbl>         <dbl> <dbl>           <dbl>  <int>
#> 1   2.33      0.848          1.32  14.4            3.15      6
fit
#> # A tibble: 6 × 3
#>   stage      stable reproductive
#>   <fct>       <dbl>        <dbl>
#> 1 seed1     0.638         1     
#> 2 seed2     0.264         0.0270
#> 3 small     0.0122        6.31  
#> 4 medium    0.0693       36.6   
#> 5 large     0.0122      246.    
#> 6 flowering 0.00462     711.
```

Elasticities give the proportional change in the growth rate for a
proportional change in each transition; they sum to one.

``` r

pop_sensitivity(fit) |> head(5)
#> # A tibble: 5 × 5
#>   from      to          value sensitivity elasticity
#>   <fct>     <fct>       <dbl>       <dbl>      <dbl>
#> 1 large     flowering   0.75     0.911        0.293 
#> 2 flowering medium     30.2      0.0177       0.228 
#> 3 medium    large       0.245    1.79         0.187 
#> 4 flowering seed1     322.       0.000483     0.0667
#> 5 seed1     large       0.008   16.4          0.0563
autoplot(fit)
```

![](tidypopr_files/figure-html/unnamed-chunk-5-1.png)

Environmental variation lowers long-run growth. Projecting with matrices
drawn at random from good and bad years estimates the stochastic growth
rate:

``` r

proj <- pop_project(list(teasel, teasel * 0.6), n0 = c(100, 0, 0, 0, 0, 0), time = 100, nsim = 200, seed = 1)
glance(proj)
#> # A tibble: 1 × 6
#>    time  nsim final_total log_lambda_s conf.low conf.high
#>   <dbl> <dbl>       <dbl>        <dbl>    <dbl>     <dbl>
#> 1   100   200     5.46e26        0.591    0.587     0.595
```

## What is the risk of decline? Viability from counts

[`pop_pva()`](https://tidypopr.in4metrix.dev/reference/pop_pva.md)
estimates the mean and variance of the yearly log growth rate from
counts and turns them into the probability of falling to a threshold
(the diffusion approximation of Dennis et al. 1991). For the Yellowstone
grizzly bears, the risk of falling to 20 adult females:

``` r

risk <- pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1)
glance(risk)[c("mu", "mu_low", "mu_high", "sigma2", "prob_horizon")]
#> # A tibble: 1 × 5
#>       mu  mu_low mu_high sigma2 prob_horizon
#>    <dbl>   <dbl>   <dbl>  <dbl>        <dbl>
#> 1 0.0213 -0.0162  0.0589 0.0131      0.00418
autoplot(risk)
```

![](tidypopr_files/figure-html/unnamed-chunk-7-1.png)

The best estimate of the risk is small, but the band is wide: 39 counts
cannot tell whether the population is growing or declining.

## How many animals, and how many survive?

Chapman’s estimator from one mark-recapture study:

``` r

pop_lincoln(marked = 200, caught = 150, recaptured = 30)
#> # A tibble: 1 × 7
#>   marked caught recaptured     N std.error conf.low conf.high
#>    <dbl>  <dbl>      <dbl> <dbl>     <dbl>    <dbl>     <dbl>
#> 1    200    150         30  978.      142.     700.     1256.
```

Cormack-Jolly-Seber models estimate apparent survival and recapture from
capture histories. A flood in 1983 is thought to have lowered the
survival of European dippers:

``` r

cjs <- pop_cjs(dipper, history = ch, model = c("constant", "phi_time"))
glance(cjs)
#> # A tibble: 2 × 9
#>   model    loglik n_par   aic  aicc animals occasions converged delta_aicc
#>   <chr>     <dbl> <dbl> <dbl> <dbl>   <int>     <int> <lgl>          <dbl>
#> 1 constant  -333.     2  671.  671.     255         7 TRUE            0   
#> 2 phi_time  -330.     7  674.  674.     255         7 TRUE            3.30
cjs[cjs$model == "phi_time", ]
#> # A tibble: 7 × 7
#>   model    parameter interval estimate std.error conf.low conf.high
#>   <chr>    <chr>     <chr>       <dbl>     <dbl>    <dbl>     <dbl>
#> 1 phi_time phi       1-2         0.626    0.112     0.396     0.810
#> 2 phi_time phi       2-3         0.454    0.0666    0.329     0.585
#> 3 phi_time phi       3-4         0.478    0.0585    0.367     0.592
#> 4 phi_time phi       4-5         0.624    0.0570    0.508     0.728
#> 5 phi_time phi       5-6         0.608    0.0548    0.497     0.709
#> 6 phi_time phi       6-7         0.583    0.0572    0.469     0.689
#> 7 phi_time p         all         0.902    0.0291    0.829     0.946
autoplot(cjs)
```

![](tidypopr_files/figure-html/unnamed-chunk-9-1.png)

## Is a population in Hardy-Weinberg equilibrium, and how structured is it?

``` r

hwe <- pop_hwe(reef_fish, genotype, locus, .by = reef, seed = 1)
head(hwe)
#> # A tibble: 6 × 9
#>   reef  locus     n alleles    Ho    He      Fis p.value method     
#>   <chr> <chr> <int>   <int> <dbl> <dbl>    <dbl>   <dbl> <chr>      
#> 1 Kimbe L01      40       6 0.7   0.798  0.123    0.0870 monte carlo
#> 2 Kimbe L02      40       5 0.725 0.720 -0.00703  0.0685 monte carlo
#> 3 Kimbe L03      40       8 0.825 0.840  0.0177   0.995  monte carlo
#> 4 Kimbe L04      39       8 0.744 0.731 -0.0173   0.356  monte carlo
#> 5 Kimbe L05      39       6 0.795 0.816  0.0253   0.403  monte carlo
#> 6 Kimbe L06      40       5 0.725 0.694 -0.0452   0.418  monte carlo
```

Weir and Cockerham’s F-statistics, with a bootstrap over loci, and
pairwise between reefs:

``` r

pop_fst(reef_fish, genotype, locus, reef, nboot = 1000, seed = 1) |> tail(1)
#> # A tibble: 1 × 6
#>   locus    Fst   Fit    Fis Fst_low Fst_high
#>   <chr>  <dbl> <dbl>  <dbl>   <dbl>    <dbl>
#> 1 all   0.0641 0.107 0.0463  0.0475   0.0831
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

## Advice and plain-language results

``` r

pop_advise(dipper, "mark_recapture")
pop_interpret(cjs)
```

With the tidyvisor package installed, `tidyvisor::tidyvisor()` gives the
same advice for any package of the family.

## References

Caswell H (2001). *Matrix Population Models*, 2nd edition. Sinauer.

Dennis B, Munholland PL, Scott JM (1991). Estimation of growth and
extinction parameters for endangered species. *Ecological Monographs*
61, 115-143.

Lebreton J-D, Burnham KP, Clobert J, Anderson DR (1992). Modeling
survival and testing biological hypotheses using marked animals.
*Ecological Monographs* 62, 67-118.

Morris WF, Doak DF (2002). *Quantitative Conservation Biology*. Sinauer.

Weir BS, Cockerham CC (1984). Estimating F-statistics for the analysis
of population structure. *Evolution* 38, 1358-1370.
