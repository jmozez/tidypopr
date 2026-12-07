# Build the datasets shipped with tidypopr.
#
# Real data are taken from the original publications as redistributed in
# base R and in the CRAN packages popbio, marked, Rcapture and adegenet
# (needed only to rebuild the data). Simulated data use fixed seeds and
# their true parameter values are documented in R/data.R.

library(tibble)

# ---- real data --------------------------------------------------------------

lynx_hudson <- tibble(year = 1821:1934, trappings = as.numeric(datasets::lynx))

utils::data("grizzly", package = "popbio", envir = environment())
grizzly_yellowstone <- tibble(year = as.integer(grizzly$year), females = as.integer(grizzly$N))

split_uf <- function(a, f_cells) {
  f <- a * 0
  f[f_cells] <- a[f_cells]
  list(A = a, U = a - f, F = f)
}

utils::data("teasel", package = "popbio", envir = environment())
utils::data("whale", package = "popbio", envir = environment())
teasel_m <- unclass(as.matrix(teasel))
whale_m <- unclass(as.matrix(whale))
# Loggerhead sea turtle: the five-stage matrix of Crowder et al. (1994),
# lambda 0.952 (values as reproduced by Donovan and Welden 2002, exercise
# 12). Not the seven-stage Crouse et al. (1987) model, whose fecundities
# are 127, 4 and 80 and whose lambda is 0.945.
turtle <- matrix(c(
  0, 0, 0, 4.665, 61.896,
  0.675, 0.703, 0, 0, 0,
  0, 0.047, 0.657, 0, 0,
  0, 0, 0.019, 0.682, 0,
  0, 0, 0, 0.061, 0.8091
), 5, byrow = TRUE)
st <- c("egg_hatchling", "small_juvenile", "large_juvenile", "subadult", "adult")
dimnames(turtle) <- list(st, st)

tea <- split_uf(teasel_m, cbind(c(1, 3, 4, 5), 6))
wha <- split_uf(whale_m, cbind(1, 2:3))
tur <- split_uf(turtle, cbind(1, 4:5))
mpm_classics <- tibble(
  species = c("Dipsacus sylvestris", "Orcinus orca", "Caretta caretta"),
  common_name = c("Teasel", "Killer whale", "Loggerhead sea turtle"),
  kingdom = c("Plantae", "Animalia", "Animalia"),
  source = c("Werner and Caswell (1977), as given by Caswell (2001)",
             "Brault and Caswell (1993)", "Crowder et al. (1994)"),
  A = list(tea$A, wha$A, tur$A), U = list(tea$U, wha$U, tur$U), F = list(tea$F, wha$F, tur$F)
)

utils::data("hudsonia", package = "popbio", envir = environment())
hud <- lapply(hudsonia, function(a) split_uf(unclass(a), as.matrix(expand.grid(1:2, 3:6))))
mpm_hudsonia <- tibble(
  species = "Hudsonia montana", year = 1985:1988,
  A = lapply(hud, `[[`, "A"), U = lapply(hud, `[[`, "U"), F = lapply(hud, `[[`, "F")
)
mpm_hudsonia$A <- unname(mpm_hudsonia$A)
mpm_hudsonia$U <- unname(mpm_hudsonia$U)
mpm_hudsonia$F <- unname(mpm_hudsonia$F)

utils::data("dipper", package = "marked", envir = environment())
dipper <- tibble(ch = as.character(dipper$ch), sex = as.character(dipper$sex))

utils::data("hare", package = "Rcapture", envir = environment())
snowshoe_hares <- tibble(ch = apply(hare, 1, paste, collapse = ""))

suppressMessages(library(adegenet))
utils::data("nancycats", package = "adegenet", envir = environment())
wide <- genind2df(nancycats, sep = "/")
loci <- setdiff(names(wide), "pop")
nancy_cats <- do.call(rbind, lapply(loci, function(l) {
  g <- wide[[l]]
  parts <- strsplit(ifelse(is.na(g), NA, g), "/", fixed = TRUE)
  tibble(
    ind = rownames(wide), colony = as.character(wide$pop), locus = l,
    allele1 = as.integer(vapply(parts, function(p) p[1], character(1))),
    allele2 = as.integer(vapply(parts, function(p) if (length(p) > 1) p[2] else NA_character_, character(1)))
  )
}))
nancy_cats <- nancy_cats[order(nancy_cats$colony, nancy_cats$ind, nancy_cats$locus), ]
xy <- nancycats@other$xy
nancy_coords <- tibble(colony = rownames(xy), x = xy[, "x"], y = xy[, "y"])

# ---- simulated data ---------------------------------------------------------

# IPM: true survival logit = -1 + 0.8 z, growth z' = 0.9 + 0.75 z (sd 0.5),
# fecundity log = -2 + 0.9 z, recruit size N(1.5, 0.5), establishment 0.02.
set.seed(20261127)
n_ad <- 600
z <- rnorm(n_ad, 3.5, 1.2)
surv <- rbinom(n_ad, 1, plogis(-1 + 0.8 * z))
z1 <- ifelse(surv == 1, 0.9 + 0.75 * z + rnorm(n_ad, 0, 0.5), NA)
fec <- rpois(n_ad, exp(-2 + 0.9 * z))
n_rec <- rbinom(1, sum(fec), 0.02)
ipm_plants <- tibble(
  id = seq_len(n_ad + n_rec),
  size = c(z, rep(NA, n_rec)),
  size_next = c(z1, rnorm(n_rec, 1.5, 0.5)),
  surv = c(surv, rep(NA, n_rec)),
  fec = c(fec, rep(NA, n_rec))
)

# Robust design: 5 primary periods x 4 secondary occasions, N1 = 200,
# phi = 0.8 between primaries, 50 recruits per period, p = 0.3 per occasion.
set.seed(42)
k_prim <- 5
k_sec <- 4
alive <- rep(TRUE, 200)
entry <- rep(1L, 200)
hist <- matrix(0L, 200, k_prim * k_sec)
for (j in seq_len(k_prim)) {
  if (j > 1) {
    alive <- alive & runif(length(alive)) < 0.8
    alive <- c(alive, rep(TRUE, 50))
    hist <- rbind(hist, matrix(0L, 50, k_prim * k_sec))
  }
  cols <- (j - 1) * k_sec + seq_len(k_sec)
  hist[, cols] <- matrix(rbinom(length(alive) * k_sec, 1, 0.3), ncol = k_sec) * alive
}
hist <- hist[rowSums(hist) > 0, ]
robust_sim <- tibble(ch = apply(hist, 1, paste, collapse = ""))

# Line transects: half-normal sigma = 15 m, 5000 m of line, density 0.002 per m2.
set.seed(7)
n_animals <- rpois(1, 0.002 * 5000 * 2 * 60)
x_perp <- runif(n_animals, 0, 60)
seen <- runif(n_animals) < exp(-x_perp^2 / (2 * 15^2))
line_transects <- tibble(id = seq_len(sum(seen)), distance = round(x_perp[seen], 1))

# Metapopulation: 60 patches, IFM with alpha = 1, x = 1, b = 0.5, e = 0.3
# (so A0 = 0.3), y2 = 10, rescue effect, 10 years.
set.seed(99)
np <- 60
px <- runif(np, 0, 10)
py <- runif(np, 0, 10)
area <- round(rlnorm(np, 0, 0.8), 3)
dmat <- as.matrix(dist(cbind(px, py)))
kern <- exp(-1 * dmat)
diag(kern) <- 0
occ <- rbinom(np, 1, 0.6)
ext <- pmin(1, 0.3 / area^1)
out <- vector("list", 10)
for (t in 1:10) {
  s <- as.vector(kern %*% (occ * area^0.5))
  ci <- s^2 / (s^2 + 10)
  ei <- (1 - ci) * ext
  u <- runif(np)
  occ <- ifelse(occ == 1, as.numeric(u > ei), as.numeric(u < ci))
  out[[t]] <- tibble(patch = sprintf("p%02d", 1:np), x = round(px, 3), y = round(py, 3),
                     area = area, year = t, occupied = as.integer(occ))
}
metapop_sim <- do.call(rbind, out)

# Effective size: Wright-Fisher population of N = 200 diploids, random union
# of gametes, 20 unlinked loci, sampled (60 individuals) at generations 0 and 10
# after 30 generations of burn-in. True Ne = 200.
set.seed(2024)
n_pop <- 200
n_loc <- 20
pop <- array(0L, c(n_pop, n_loc, 2))
for (l in seq_len(n_loc)) {
  fr <- rgamma(8, 1)
  fr <- fr / sum(fr)
  pop[, l, ] <- sample(seq(100, 114, by = 2), n_pop * 2, TRUE, prob = fr)
}
step_gen <- function(pop) {
  new <- pop
  for (i in seq_len(n_pop)) {
    par <- sample.int(n_pop, 2, replace = TRUE)
    for (h in 1:2) {
      pick <- sample.int(2, n_loc, replace = TRUE)
      new[i, , h] <- pop[par[h], , ][cbind(seq_len(n_loc), pick)]
    }
  }
  new
}
for (g in 1:30) pop <- step_gen(pop)
sample_pop <- function(pop, label) {
  ids <- sample.int(n_pop, 60)
  do.call(rbind, lapply(seq_len(n_loc), function(l) {
    tibble(sample = label, ind = paste0(label, "_", ids), locus = sprintf("L%02d", l),
           allele1 = pop[ids, l, 1], allele2 = pop[ids, l, 2])
  }))
}
s0 <- sample_pop(pop, "gen00")
for (g in 1:10) pop <- step_gen(pop)
s10 <- sample_pop(pop, "gen10")
ne_sim <- rbind(s0, s10)

# Fishery: Schaefer model r = 0.4, K = 10000, q = 5e-04, B1 = K, CPUE log-normal
# observation error with sd 0.1.
set.seed(11)
yrs <- 1991:2025
catch <- round(c(seq(200, 1300, length.out = 15), seq(1300, 600, length.out = 20)))
b <- numeric(length(yrs))
b[1] <- 10000
for (t in seq_along(yrs)[-1]) {
  b[t] <- max(b[t - 1] + 0.4 * b[t - 1] * (1 - b[t - 1] / 10000) - catch[t - 1], 1)
}
fishery_sim <- tibble(year = yrs, catch = catch,
                      cpue = round(5e-04 * b * exp(rnorm(length(yrs), 0, 0.1)), 4))

# Stock-recruitment: Ricker a = 4, b = 0.001, log-normal error sd 0.4.
set.seed(5)
spawners <- round(runif(40, 100, 2000))
salmon_sim <- tibble(year = 1985:2024, spawners = spawners,
                     recruits = round(4 * spawners * exp(-0.001 * spawners) *
                                        exp(rnorm(40, 0, 0.4))))

# Pedigree with known inbreeding.
pedigree_sim <- tibble(
  id = c("A", "B", "C", "D", "E", "F", "G", "H", "I", "J"),
  sire = c(NA, NA, NA, NA, "A", "A", "E", "C", "G", "G"),
  dam = c(NA, NA, NA, NA, "B", "B", "F", "D", "H", "E"),
  true_F = c(0, 0, 0, 0, 0, 0, 0.25, 0, 0, 0.375)
)

usethis::use_data(
  lynx_hudson, grizzly_yellowstone, mpm_classics, mpm_hudsonia, dipper, snowshoe_hares,
  nancy_cats, nancy_coords, ipm_plants, robust_sim, line_transects, metapop_sim, ne_sim,
  fishery_sim, salmon_sim, pedigree_sim,
  overwrite = TRUE, compress = "xz"
)

# Store the matrix collections as pop_mpm objects.
pkgload::load_all(".", quiet = TRUE)
mpm_classics <- pop_mpm(mpm_classics, A, U, F)
mpm_hudsonia <- pop_mpm(mpm_hudsonia, A, U, F)
usethis::use_data(mpm_classics, mpm_hudsonia, overwrite = TRUE, compress = "xz")
