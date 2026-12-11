#' Mental health condition codelist
#'
#' A codelist of mental health conditions with phenotype names and HDRUK Phenotype
#' Library URLs. Includes both CALIBER and non-CALIBER phenotypes. Use with
#' \code{\link{fetch_codes}} to download the associated diagnostic codes.
#'
#' @format A data frame with one row per phenotype containing:
#' \describe{
#'   \item{Condition_category}{Character. The condition category name
#'     (e.g. \code{"Depression"}, \code{"Anxiety disorders"}).}
#'   \item{Dx}{Character. Short condition abbreviation used as a variable name
#'     suffix in \code{\link{measure_outcome}} output.}
#'   \item{phenotype_name}{Character. The phenotype name as listed in the
#'     HDRUK Phenotype Library.}
#'   \item{Code_list_source}{Character. URL of the phenotype page on the HDRUK
#'     Phenotype Library. Used by \code{\link{fetch_codes}} to download codes.}
#' }
#'
#' @details
#' Phenotypes are sourced from the CALIBER phenotype library where available.
#' Some conditions (e.g. those based on prescription data) use non-CALIBER
#' phenotypes from the HDRUK Phenotype Library. This codelist can be used
#' independently or combined with other codelists such as \code{\link{CMS}}
#' to define multimorbidity outcomes with \code{\link{measure_outcome}}.
#'
#' @source HDRUK Phenotype Library \url{https://phenotypes.healthdatagateway.org}
"mental_health"
