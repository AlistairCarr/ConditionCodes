#' Cardiometabolic condition codelist
#'
#' A codelist of cardiometabolic conditions with phenotype names and HDRUK Phenotype
#' Library URLs. Use with \code{\link{fetch_codes}} to download the
#' associated diagnostic codes.
#'
#' @format A data frame with one row per phenotype containing:
#' \describe{
#'   \item{Condition_category}{Character. The condition category name
#'     (e.g. \code{"Hypertension"}, \code{"Diabetes"}, \code{"Heart failure"}).}
#'   \item{Dx}{Character. Short condition abbreviation used as a variable name
#'     suffix in \code{\link{measure_outcome}} output (e.g. \code{"HTN"}, \code{"DM"}).}
#'   \item{phenotype_name}{Character. The phenotype name as listed in the
#'     HDRUK Phenotype Library.}
#'   \item{Code_list_source}{Character. URL of the phenotype page on the HDRUK
#'     Phenotype Library. Used by \code{\link{fetch_codes}} to download codes.}
#' }
#'
#' @details
#' Phenotypes are sourced from a mixture of CALIBER and non-CALIBER phenotypes.
#' The CALIBER phenotypes included are a subset of the CMS codelist (\code{\link{CMS}}).
#' It can be used independently with \code{\link{measure_outcome}} to define
#' cardiometabolic multimorbidity outcomes.
#'
#' @source HDRUK Phenotype Library \url{https://phenotypes.healthdatagateway.org}
"cardiometabolic"
