#' Cambridge Multimorbidity Score (CMS) condition codelist with diagnostic codes
#'
#' The CMS condition codelist (\code{\link{CMS}}) with diagnostic codes downloaded
#' from the HDRUK Phenotype Library using \code{\link{fetch_codes}}. Contains one
#' row per phenotype with diagnostic codes from multiple coding systems. Provided
#' as a pre-built dataset to avoid the need to call \code{\link{fetch_codes}}
#' during package demonstrations and testing.
#'
#' @format A data frame with one row per phenotype containing all columns from
#'   \code{\link{CMS}} plus:
#' \describe{
#'   \item{Condition_category}{Character. The condition category name
#'     (e.g. \code{"Hypertension"}, \code{"Heart failure"}).}
#'   \item{Dx}{Character. Short condition abbreviation used as a variable name
#'     suffix in \code{\link{measure_outcome}} output (e.g. \code{"HTN"}, \code{"hf"}).}
#'   \item{Physical_mental}{Character. Whether the condition is physical or mental health.}
#'   \item{Body_system}{Character. The body system the condition belongs to.}
#'   \item{Phenotype_collection}{Character. The phenotype collection (e.g. \code{"CALIBER"}).}
#'   \item{phenotype_name}{Character. The phenotype name as listed in the HDRUK Phenotype Library.}
#'   \item{Code_list_source}{Character. HDRUK Phenotype Library URL.}
#'   \item{ICD10 codes}{Character. Comma-separated ICD-10 diagnostic codes.}
#'   \item{Read codes v2}{Character. Comma-separated Read v2 diagnostic codes.}
#'   \item{Med codes}{Character. Comma-separated medication codes (where available).}
#'   \item{OPCS4 codes}{Character. Comma-separated OPCS-4 procedure codes (where available).}
#'   \item{three_char_ICD10}{Character. Comma-separated three-character ICD-10 codes
#'     (e.g. \code{"I50"} for heart failure). Compatible with UK Biobank diagnostic data.}
#' }
#'
#' @details
#' This dataset is the recommended starting point for users working with UK Biobank
#' data, as it includes pre-downloaded codes and avoids the need to connect to the
#' HDRUK server. Pass it directly to \code{\link{measure_outcome}} with
#' \code{coding_systems = "three_char_ICD10"}.
#'
#' No CALIBER phenotypes were available for painful conditions or chronic
#' constipation, so these conditions have no associated diagnostic codes.
#' Body system categorisations follow Head et al. (2021) — see \code{\link{CMS}}
#' for full details of classification decisions.
#'
#' @references
#' Head A, Clegg A, Reeves D, et al. (2021). Stratification of patients with
#' multimorbidity by immune function: development and validation of a Cambridge
#' Multimorbidity Score. \emph{The Lancet Regional Health - Europe}, 8.
#' \doi{10.1016/j.lanepe.2021.100146}
#'
#' @source HDRUK Phenotype Library \url{https://phenotypes.healthdatagateway.org}
"CMS_with_codes"
