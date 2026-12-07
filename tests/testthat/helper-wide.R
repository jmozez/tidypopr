# Genotypes in hierfstat's format: one row per fish, alleles as two-digit
# codes joined (e.g. 104/112 -> 104112), population number first.
tidyr_wide <- function(d) {
  fish <- unique(d$fish)
  loci <- unique(d$locus)
  m <- matrix(NA_real_, length(fish), length(loci))
  code <- vapply(strsplit(d$genotype, "/"), function(z) {
    if (length(z) == 2) as.numeric(paste0(z[1], z[2])) else NA_real_
  }, 1)
  m[cbind(match(d$fish, fish), match(d$locus, loci))] <- code
  pop <- as.integer(factor(d$reef[match(fish, d$fish)]))
  data.frame(pop = pop, m)
}
