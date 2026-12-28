# Project a matrix population model

Projects a population forward in time. With one matrix the projection is
deterministic; with a list of matrices one is drawn at random each year
(environmental stochasticity), and the stochastic growth rate is
estimated as the mean of the yearly log growth (Tuljapurkar 1990).

## Usage

``` r
pop_project(
  x,
  n0,
  time = 50,
  prob = NULL,
  nsim = if (is.list(x) && !is.data.frame(x)) 100 else 1,
  seed = NULL
)
```

## Arguments

- x:

  A projection matrix (see
  [`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md))
  or a list of them.

- n0:

  Initial numbers in each stage.

- time:

  Number of time steps.

- prob:

  For a list of matrices, the probability of each (default equal).

- nsim:

  Number of stochastic runs.

- seed:

  Optional random seed.

## Value

A `pop_projection` tibble with `sim`, `time`, `stage` and `n`.
[`glance()`](https://generics.r-lib.org/reference/glance.html) gives the
final total and, for stochastic runs, the stochastic growth rate
`log_lambda_s` with a 95% interval.

## References

Tuljapurkar S (1990). *Population Dynamics in Variable Environments*.
Springer, Berlin.

## Examples

``` r
proj <- pop_project(teasel, n0 = c(100, 0, 0, 0, 0, 0), time = 20)
autoplot(proj)
#> Warning: log-10 transformation introduced infinite values.
```
