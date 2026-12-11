#' Constipation condition codelist
#'
#' A codelist of constipation phenotypes with phenotype names and HDRUK Phenotype
#' Library URLs. Use with \code{\link{fetch_codes}} to download the associated
#' diagnostic codes.
#'
#' @format A data frame with one row per phenotype containing:
#' \describe{
#'   \item{Condition_category}{Character. The condition category name.}
#'   \item{Dx}{Character. Short condition abbreviation used as a variable name
#'     suffix in \code{\link{measure_outcome}} output.}
#'   \item{phenotype_name}{Character. The phenotype name as listed in the
#'     HDRUK Phenotype Library.}
#'   \item{Code_list_source}{Character. URL of the phenotype page on the HDRUK
#'     Phenotype Library. Used by \code{\link{fetch_codes}} to download codes.}
#' }
#'
#' @details
#' No CALIBER phenotype exists for constipation, so alternative phenotypes from
#' the HDRUK Phenotype Library have been used instead. This codelist could be included as part of a CMS condition codelist (\code{\link{CMS}}).
#'
#' @source HDRUK Phenotype Library \url{https://phenotypes.healthdatagateway.org}
"constipation"
