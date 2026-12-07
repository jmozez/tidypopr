# Documentation for the datasets shipped with tidypopr.

#' Hudson's Bay Company lynx trappings
#'
#' Annual numbers of Canadian lynx (*Lynx canadensis*) trapped in the
#' Mackenzie River district of north-west Canada, 1821 to 1934, the classic
#' example of cyclic population dynamics. A tidy copy of
#' [datasets::lynx].
#'
#' @format A tibble with 114 rows and 2 columns:
#' \describe{
#'   \item{year}{Year.}
#'   \item{trappings}{Number of lynx trapped.}
#' }
#' @source Distributed with R in the `datasets` package (Brockwell and Davis,
#'   1991), from Elton and Nicholson (1942).
#' @references Elton, C. and Nicholson, M. (1942). The ten-year cycle in
#'   numbers of the lynx in Canada. *Journal of Animal Ecology*, 11, 215-244.
#'   \doi{10.2307/1358}
#' @examples
#' lynx_hudson
"lynx_hudson"

#' Classic matrix population models
#'
#' Three widely used stage-structured projection matrices, as a
#' [pop_mpm()] with survival-growth (`U`) and reproduction (`F`)
#' submatrices.
#'
#' @format A `<pop_mpm>` with 3 rows and 7 columns:
#' \describe{
#'   \item{species}{Scientific name.}
#'   \item{common_name}{Common name.}
#'   \item{kingdom}{`"Plantae"` or `"Animalia"`.}
#'   \item{source}{Original publication of the matrix.}
#'   \item{A}{Projection matrix (list column).}
#'   \item{U}{Survival and growth submatrix.}
#'   \item{F}{Reproduction submatrix.}
#' }
#' @details Teasel (*Dipsacus sylvestris*) has six stages from dormant seeds
#'   to flowering plants (\eqn{\lambda \approx 2.33}); the killer whale
#'   (*Orcinus orca*) matrix has four female stages
#'   (\eqn{\lambda \approx 1.025}); the loggerhead sea turtle
#'   (*Caretta caretta*) matrix has five stages, from eggs and hatchlings to
#'   adults (\eqn{\lambda \approx 0.952})
#'   and motivated the use of turtle excluder devices in shrimp trawls.
#'   This is the five-stage matrix of Crowder et al. (1994), which pools the
#'   novice, remigrant and mature breeders of the seven-stage model of
#'   Crouse et al. (1987) into one adult stage, so its fecundities are
#'   4.665 (subadults) and 61.896 (adults); the seven-stage model, with
#'   fecundities 127, 4 and 80, has \eqn{\lambda \approx 0.945}. The
#'   values agree with the copy of the Crowder et al. matrix in Donovan and
#'   Welden (2002, exercise 12).
#'   Matrix values are taken from the original publications (the teasel and
#'   killer whale matrices as redistributed in the CRAN package popbio).
#'   COMPADRE and COMADRE versions of these matrices are released under CC
#'   BY-SA 4.0 and are not bundled; use [pop_mpm()] to analyse them.
#' @source Werner, P. A. and Caswell, H. (1977). Population growth rates and
#'   age versus stage-distribution models for teasel (*Dipsacus sylvestris*
#'   Huds.). *Ecology*, 58, 1103-1111. \doi{10.2307/1936930}
#'
#'   Brault, S. and Caswell, H. (1993). Pod-specific demography of killer
#'   whales (*Orcinus orca*). *Ecology*, 74, 1444-1454. \doi{10.2307/1940073}
#'
#'   Crowder, L. B., Crouse, D. T., Heppell, S. S. and Martin, T. H. (1994).
#'   Predicting the impact of turtle excluder devices on loggerhead sea
#'   turtle populations. *Ecological Applications*, 4, 437-445.
#'   \doi{10.2307/1941948}
#' @references Crouse, D. T., Crowder, L. B. and Caswell, H. (1987). A
#'   stage-based population model for loggerhead sea turtles and
#'   implications for conservation. *Ecology*, 68, 1412-1423.
#'   \doi{10.2307/1939225}
#'
#'   Donovan, T. M. and Welden, C. W. (2002). *Spreadsheet Exercises in
#'   Ecology and Evolution*. Sinauer, Sunderland.
#' @examples
#' mpm_classics
#' pop_life_history(mpm_classics)
"mpm_classics"

#' Mountain golden heather matrices
#'
#' Annual projection matrices for *Hudsonia montana*, a threatened shrub of
#' North Carolina, for 1985 to 1988, as a [pop_mpm()]. Six stages: seeds,
#' seedlings and tiny, small, medium and large plants. The year-to-year
#' variation makes this the standard example of stochastic demography.
#'
#' @format A `<pop_mpm>` with 4 rows and 5 columns:
#' \describe{
#'   \item{species}{Scientific name.}
#'   \item{year}{Starting year of the transition.}
#'   \item{A}{Projection matrix (list column).}
#'   \item{U}{Survival and growth submatrix.}
#'   \item{F}{Reproduction submatrix (seed production and same-year
#'     seedling recruitment).}
#' }
#' @source Frost (1990), as given by Morris and Doak (2002, chapter 7) and
#'   redistributed in the CRAN package popbio.
#' @references Frost, E. H. (1990). *The demography of Hudsonia montana, a
#'   rare shrub of North Carolina*. MSc thesis, University of North
#'   Carolina, Chapel Hill.
#'
#'   Morris, W. F. and Doak, D. F. (2002). *Quantitative Conservation
#'   Biology*. Sinauer, Sunderland.
#' @examples
#' pop_ltre(mpm_hudsonia)
"mpm_hudsonia"

#' Snowshoe hare capture histories
#'
#' Capture histories of 68 snowshoe hares (*Lepus americanus*) live-trapped
#' on six consecutive days, a classic closed population dataset.
#'
#' @format A tibble with 68 rows and 1 column:
#' \describe{
#'   \item{ch}{Capture history over six occasions.}
#' }
#' @source Burnham and Cushwa, as published by Otis et al. (1978);
#'   redistributed in the CRAN package Rcapture.
#' @references Otis, D. L., Burnham, K. P., White, G. C. and Anderson, D. R.
#'   (1978). Statistical inference from capture data on closed animal
#'   populations. *Wildlife Monographs*, 62, 3-135.
#' @examples
#' pop_closed(pop_capture(snowshoe_hares, ch), model = "M0")
"snowshoe_hares"

#' Microsatellite genotypes of urban cats in Nancy
#'
#' Genotypes of 237 cats (*Felis catus*) from 17 colonies in Nancy, France,
#' at nine microsatellite loci, in long format.
#'
#' @format A tibble with 2133 rows and 5 columns:
#' \describe{
#'   \item{ind}{Individual identifier.}
#'   \item{colony}{Colony (P01 to P17).}
#'   \item{locus}{Microsatellite locus.}
#'   \item{allele1,allele2}{Allele sizes (base pairs); `NA` when missing.}
#' }
#' @source Collected by D. Pontier (UMR CNRS 5558, Lyon) and redistributed
#'   in the CRAN package adegenet (dataset `nancycats`).
#' @seealso [nancy_coords] for colony locations.
#' @examples
#' pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
"nancy_cats"

#' Locations of the Nancy cat colonies
#'
#' Relative coordinates of the 17 colonies in [nancy_cats].
#'
#' @format A tibble with 17 rows and 3 columns:
#' \describe{
#'   \item{colony}{Colony.}
#'   \item{x,y}{Coordinates (arbitrary planar units).}
#' }
#' @source The CRAN package adegenet (`nancycats@other$xy`).
#' @examples
#' nancy_coords
"nancy_coords"

#' Simulated plant size and fate data for an IPM (simulated)
#'
#' **Simulated data.** Individual size (log scale), survival, growth and
#' seed production of a perennial plant over one transition, with new
#' recruits (rows with missing `size`), laid out for [pop_ipm()].
#'
#' @format A tibble with one row per individual and 5 columns:
#' \describe{
#'   \item{id}{Individual.}
#'   \item{size}{Size at time t (`NA` for recruits).}
#'   \item{size_next}{Size at time t + 1 (`NA` if dead).}
#'   \item{surv}{Survival (0 or 1).}
#'   \item{fec}{Seeds produced at time t.}
#' }
#' @details True values: survival \eqn{\mathrm{logit}\, s(z) = -1 + 0.8z};
#'   growth \eqn{z' \sim N(0.9 + 0.75z, 0.5^2)}; seeds
#'   \eqn{\log f(z) = -2 + 0.9z}; recruit size \eqn{N(1.5, 0.5^2)};
#'   establishment probability 0.02. 600 adults with
#'   \eqn{z \sim N(3.5, 1.2^2)}. Built by `data-raw/extra-datasets.R`.
#' @source Simulated.
#' @examples
#' ipm_plants
"ipm_plants"

#' Simulated robust design capture histories (simulated)
#'
#' **Simulated data.** Capture histories from five primary periods of four
#' secondary occasions each.
#'
#' @format A tibble with 1 column, `ch`, of 20-occasion capture histories.
#' @details True values: 200 animals at the first primary period, survival
#'   0.8 between primary periods, 50 new recruits entering at each later
#'   period (so true abundances are about 200, 210, 218, 224 and 229) and
#'   capture probability 0.3 on every secondary occasion.
#' @source Simulated (`data-raw/extra-datasets.R`).
#' @examples
#' pop_robust_design(pop_capture(robust_sim, ch), primary = rep(1:5, each = 4))
"robust_sim"

#' Simulated line transect distances (simulated)
#'
#' **Simulated data.** Perpendicular distances (metres) of animals detected
#' from 5000 m of transect line.
#'
#' @format A tibble with 2 columns, `id` and `distance`.
#' @details True values: density 0.002 animals per square metre (20 per
#'   hectare), half-normal detection with \eqn{\sigma = 15} m, animals
#'   distributed uniformly to 60 m from the line.
#' @source Simulated (`data-raw/extra-datasets.R`).
#' @examples
#' pop_distance(line_transects, distance, effort = 5000, truncation = 40)
"line_transects"

#' Simulated metapopulation occupancy (simulated)
#'
#' **Simulated data.** Ten annual occupancy surveys of 60 habitat patches
#' generated by the incidence function model.
#'
#' @format A tibble with 600 rows and 6 columns:
#' \describe{
#'   \item{patch}{Patch identifier.}
#'   \item{x,y}{Patch coordinates (km).}
#'   \item{area}{Patch area (ha).}
#'   \item{year}{Survey year (1 to 10).}
#'   \item{occupied}{Occupancy (0 or 1).}
#' }
#' @details True values: \eqn{\alpha = 1} per km, area exponent
#'   \eqn{x = 1}, emigration scaling \eqn{b = 0.5}, \eqn{e = 0.3}
#'   (\eqn{A_0 = 0.3} ha), \eqn{y^2 = 10}, with the rescue effect.
#' @source Simulated (`data-raw/extra-datasets.R`).
#' @examples
#' metapop_sim
"metapop_sim"

#' Simulated temporal genetic samples (simulated)
#'
#' **Simulated data.** Genotypes at 20 unlinked microsatellite-like loci of
#' two samples of 60 individuals taken 10 generations apart from an ideal
#' Wright-Fisher population.
#'
#' @format A tibble with 2400 rows and 5 columns:
#' \describe{
#'   \item{sample}{`"gen00"` or `"gen10"`.}
#'   \item{ind}{Individual.}
#'   \item{locus}{Locus.}
#'   \item{allele1,allele2}{Alleles.}
#' }
#' @details True values: \eqn{N = N_e = 200} diploid individuals with
#'   random union of gametes and free recombination, eight starting alleles
#'   per locus, 30 generations of burn-in before the first sample.
#' @source Simulated (`data-raw/extra-datasets.R`).
#' @examples
#' pop_ne_temporal(pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample),
#'                 generations = 10)
"ne_sim"

#' Simulated fishery catch and CPUE (simulated)
#'
#' **Simulated data.** Annual catch and catch per unit effort (CPUE) from a
#' stock following the Schaefer surplus production model.
#'
#' @format A tibble with 35 rows and 3 columns, `year`, `catch` (tonnes)
#'   and `cpue`.
#' @details True values: \eqn{r = 0.4}, \eqn{K = 10000} t, catchability
#'   \eqn{q = 0.0005}, starting biomass \eqn{K}, log-normal CPUE error with
#'   standard deviation 0.1. So MSY = 1000 t and \eqn{B_{MSY}} = 5000 t.
#' @source Simulated (`data-raw/extra-datasets.R`).
#' @examples
#' fishery_sim
"fishery_sim"

#' Simulated salmon stock and recruitment (simulated)
#'
#' **Simulated data.** Spawners and resulting recruits over 40 brood years.
#'
#' @format A tibble with 40 rows and 3 columns, `year`, `spawners` and
#'   `recruits`.
#' @details True values: Ricker \eqn{R = 4 S e^{-0.001 S}} with log-normal
#'   error (standard deviation 0.4).
#' @source Simulated (`data-raw/extra-datasets.R`).
#' @examples
#' salmon_sim
"salmon_sim"

#' Example pedigree with known inbreeding (simulated)
#'
#' **Constructed example.** A ten-individual pedigree with full-sib and
#' parent-offspring matings.
#'
#' @format A tibble with 10 rows and 4 columns:
#' \describe{
#'   \item{id,sire,dam}{Individual and parents (`NA` for founders).}
#'   \item{true_F}{The known inbreeding coefficient: 0.25 for G (offspring
#'     of full sibs E and F) and 0.375 for J (offspring of G and its
#'     parent E).}
#' }
#' @source Constructed for tidypopr.
#' @examples
#' pop_inbreeding(pedigree_sim, id, sire, dam)
"pedigree_sim"
