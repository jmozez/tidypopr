# Datasets for tidypopr. Run from the package root: Rscript data-raw/datasets.R

# teasel: stage-classified matrix for teasel (Dipsacus sylvestris),
# Example 5.2 in Caswell (2001); fertilities in the last column.
teasel <- unclass(popbio::teasel)
teasel <- matrix(as.numeric(teasel), 6, 6, dimnames = list(
  c("seed1", "seed2", "small", "medium", "large", "flowering"),
  c("seed1", "seed2", "small", "medium", "large", "flowering")
))

# grizzly: estimated adult female grizzly bears in Greater Yellowstone,
# 1959-1997: Table 3.1 in Morris and Doak (2002), from Eberhardt et al. (1986)
# and Haroldson (1999).
grizzly <- tibble::tibble(year = popbio::grizzly$year, count = as.integer(popbio::grizzly$N))

# dipper: capture histories of European dippers (Cinclus cinclus) in eastern
# France, 1981-1987 (Marzolin; Lebreton et al. 1992).
data("dipper", package = "marked", envir = environment())
dipper <- tibble::tibble(ch = dipper$ch, sex = dipper$sex)

# cultures: simulated counts from three laboratory cultures growing
# logistically (r = 0.6, 0.45, 0.8 per day; K = 400, 550, 300), with
# negative binomial noise.
set.seed(20261202)
cultures <- do.call(rbind, lapply(1:3, function(i) {
  r <- c(0.6, 0.45, 0.8)[i]
  k <- c(400, 550, 300)[i]
  day <- 0:20
  mu <- k / (1 + (k / 5 - 1) * exp(-r * day))
  data.frame(culture = LETTERS[i], day = day, count = stats::rnbinom(length(day), mu = mu, size = 60))
}))
cultures <- tibble::as_tibble(cultures)

# reef_fish: simulated microsatellite genotypes of a reef fish at 12 loci in
# four reefs (40 fish each), drawn from an island model with Fst = 0.05
# (Balding-Nichols allele frequencies), with one reef slightly inbred.
set.seed(19841358)
reefs <- c("Kimbe", "Madang", "Milne Bay", "Port Moresby")
reef_fish <- do.call(rbind, lapply(sprintf("L%02d", 1:12), function(locus) {
  na <- sample(4:10, 1)
  anc <- stats::rgamma(na, 1)
  anc <- anc / sum(anc)
  sizes <- seq(100, by = 4, length.out = na)
  do.call(rbind, lapply(reefs, function(reef) {
    a <- stats::rgamma(na, anc * (1 - 0.05) / 0.05)
    p <- a / sum(a)
    f <- if (reef == "Milne Bay") 0.15 else 0
    g <- t(vapply(1:40, function(i) {
      x <- sample(sizes, 1, prob = p)
      y <- if (stats::runif(1) < f) x else sample(sizes, 1, prob = p)
      sort(c(x, y))
    }, numeric(2)))
    data.frame(fish = sprintf("%s-%02d", substr(reef, 1, 3), 1:40), reef = reef, locus = locus,
      genotype = paste(g[, 1], g[, 2], sep = "/"))
  }))
}))
reef_fish$genotype[sample(nrow(reef_fish), 25)] <- NA
reef_fish <- tibble::as_tibble(reef_fish)

usethis::use_data(teasel, grizzly, dipper, cultures, reef_fish, overwrite = TRUE)
