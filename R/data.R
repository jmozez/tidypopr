#' Teasel projection matrix
#'
#' A stage-classified projection matrix for teasel (*Dipsacus sylvestris*),
#' a monocarpic perennial: dormant seeds (first and second year), small,
#' medium and large rosettes, and flowering plants. Flowering plants die
#' after setting seed, so the last column holds the fertilities.
#'
#' @format A 6 x 6 numeric matrix with stage names.
#' @source Example 5.2 in Caswell H (2001). *Matrix Population Models*,
#'   2nd edition. Sinauer, Sunderland. Original data from Werner PA,
#'   Caswell H (1977). Population growth rates and age versus
#'   stage-distribution models for teasel (*Dipsacus sylvestris* Huds.).
#'   *Ecology* 58, 1103-1111. \doi{10.2307/1936930}
"teasel"

#' Yellowstone grizzly bears, 1959-1997
#'
#' The estimated number of adult female grizzly bears (*Ursus arctos*) in
#' the Greater Yellowstone Ecosystem each year, the classic example of a
#' count-based population viability analysis.
#'
#' @format A tibble with 39 rows: `year` and `count`.
#' @source Table 3.1 in Morris WF, Doak DF (2002). *Quantitative
#'   Conservation Biology*. Sinauer, Sunderland; from Eberhardt LL,
#'   Knight RR, Blanchard BM (1986) and Haroldson MA (1999).
"grizzly"

#' European dipper capture histories
#'
#' Capture histories of 294 European dippers (*Cinclus cinclus*) marked as
#' adults in eastern France over seven annual occasions, 1981-1987; the
#' standard example for Cormack-Jolly-Seber models. A flood in 1983
#' lowered survival over 1982-1983 and 1983-1984.
#'
#' @format A tibble with 294 rows: `ch`, the capture history ("1" seen,
#'   "0" not seen at each occasion), and `sex`.
#' @source Collected by Marzolin G; analysed by Lebreton J-D, Burnham KP,
#'   Clobert J, Anderson DR (1992). *Ecological Monographs* 62, 67-118.
#'   \doi{10.2307/2937171}. Taken from the 'marked' package.
"dipper"

#' Simulated laboratory cultures
#'
#' Daily counts from three simulated laboratory cultures growing
#' logistically from 5 individuals, with intrinsic rates of increase 0.6,
#' 0.45 and 0.8 per day and carrying capacities 400, 550 and 300, and
#' negative binomial noise. Simulated (see `data-raw/datasets.R`), so the
#' true values are known.
#'
#' @format A tibble with 63 rows: `culture`, `day` and `count`.
"cultures"

#' Simulated reef fish genotypes
#'
#' Microsatellite genotypes of 40 fish from each of four reefs in Papua New
#' Guinea at 12 loci, simulated from an island model with `Fst = 0.05`
#' (Balding-Nichols allele frequencies). Fish at Milne Bay are slightly
#' inbred (`F = 0.15`), and 25 genotypes are missing. Simulated (see
#' `data-raw/datasets.R`), so the true values are known.
#'
#' @format A tibble with 1,920 rows: `fish`, `reef`, `locus` and
#'   `genotype` (allele sizes such as `"104/112"`).
"reef_fish"
