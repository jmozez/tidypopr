# Statistical advice and interpretation for population analyses

`pop_advise()` advises before the analysis: which method answers the
question, what to check first and the code to run. `pop_interpret()`
explains a result in plain sentences, says what to do next, and how to
report it in a paper.

## Usage

``` r
pop_advise(
  x,
  question = c("population_growth", "matrix_model", "viability", "abundance",
    "mark_recapture", "population_genetics"),
  ...
)

pop_interpret(x, ...)
```

## Arguments

- x:

  A data frame (to be advised) or a tidypopr result (to be interpreted).

- question:

  What is asked (see above).

- ...:

  Not used.

## Value

A `pop_advice` or a `pop_interpretation` object, printed as sentences.

## Details

With the tidyvisor package installed, `tidyvisor::tidyvisor()` hands
population data and results to these functions, so the same statistical
advisor covers every package of the family. tidypopr does not need
tidyvisor.

Questions:

- `"population_growth"`: how fast is the population growing, and is it
  levelling off?

- `"matrix_model"`: growth rate and which life stages matter most
  (matrix models)

- `"viability"`: the risk of decline below a threshold

- `"abundance"`: how many animals (mark-recapture)

- `"mark_recapture"`: survival from capture histories

- `"population_genetics"`: Hardy-Weinberg, diversity and population
  structure

## Examples

``` r
pop_advise(grizzly, "viability")
#> 
#> ── tidyvisor: viability ────────────────────────────────────────────────────────
#> 
#> ── What the data show ──
#> 
#> • Rows: 39
#> • Counts in the last numeric column: 39
#> 
#> ── Recommended ──
#> 
#> Estimate: Mean and variance of the yearly log growth rate
#> The diffusion approximation (Dennis et al. 1991) needs at least 10 to 15 counts
#> of the same part of the population.
#> risk <- pop_pva(data, year, count, threshold = 20, horizon = 100)
#> Report: The risk of quasi-extinction with its confidence band
#> The band is wide with short series: report it, not just the best estimate.
#> autoplot(risk)
#> Check: Density dependence and observation error
#> Both bias the variance: compare with a state-space model when counts are survey
#> estimates.
pop_interpret(pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1))
#> 
#> ── tidyvisor: what the results show ────────────────────────────────────────────
#> 
#> ── Viability ──
#> 
#> • The log population size changes by mu = 0.0213 per year (95% CI -0.0162 to
#>   0.0589), with variance sigma2 = 0.0131.
#> • The probability of falling to 20 individuals within 100 years is 0.00418 (95%
#>   CI < 0.0001 to 0.698).
#> • The interval for mu includes zero: the data cannot tell whether the
#>   population is growing or declining.
#> 
#> ── What to do next ──
#> 
#> • Report the whole risk curve with its band, not one number: autoplot(risk).
#> • Check for density dependence and for observation error in the counts, which
#>   inflates sigma2.
#> 
#> ── For the paper ──
#> 
#> • Results: mu, sigma2 with CIs, and the risk of quasi-extinction at stated
#>   horizons.
#> • Methods: the counts used, the quasi-extinction threshold and the diffusion
#>   approximation (Dennis et al. 1991), and the software (R 4.6.2, tidypopr
#>   0.1.0; citation("tidypopr")).
```
