#' Cambridge Multimorbidity Score (CMS) condition codelist
#'
#' A codelist of 20 long-term conditions included in the Cambridge Multimorbidity
#' Score (CMS), with phenotype names and HDRUK Phenotype Library URLs for each
#' condition. Use with \code{\link{fetch_codes}} to download the associated
#' diagnostic codes.
#'
#' @format A data frame with one row per phenotype containing:
#' \describe{
#'   \item{Condition_category}{Character. The condition category name
#'     (e.g. \code{"Hypertension"}, \code{"Heart failure"}).}
#'   \item{Dx}{Character. Short condition abbreviation used as a variable name
#'     suffix in \code{\link{measure_outcome}} output (e.g. \code{"HTN"}, \code{"hf"}).}
#'   \item{Physical_mental}{Character. Whether the condition is a physical
#'     (\code{"physical"}) or mental health (\code{"mental"}) condition.
#'     Used by \code{mm_type = "physical_mental"} in \code{\link{measure_outcome}}.}
#'   \item{Body_system}{Character. The body system the condition belongs to
#'     (e.g. \code{"circulatory"}, \code{"respiratory"}).
#'     Used by \code{mm_type = "complex"} in \code{\link{measure_outcome}}.}
#'  \item{Phenotype_collection}{Character. The phenotype collection
#'     (e.g. \code{"CALIBER"}).}
#'   \item{phenotype_name}{Character. The phenotype name as listed in the
#'     HDRUK Phenotype Library.}
#'   \item{Code_list_source}{Character. URL of the phenotype page on the HDRUK
#'     Phenotype Library. Used by \code{\link{fetch_codes}} to download codes.}
#' }
#'
#' @details
#' Phenotypes are sourced only using CALIBER phenotypes. The codelist can be
#' edited to include alternative phenotypes from the HDRUK Phenotype Library.
#' No CALIBER phenotypes were available for painful conditions or chronic
#' constipation. Body system categorisations follow Head et al. (2021).
#'
#' The following classification decisions were made:
#' \itemize{
#'   \item Dementia is classified as a \strong{mental} health condition, though it
#'     could alternatively be considered neurological.
#'   \item Alcohol problems is classified as a \strong{mental} health condition.
#'   \item Painful conditions is classified under the \strong{neurological} body
#'     system, though a musculoskeletal classification could also be justified.
#' }
#'
#' @references
#' Payne RA, Mendonca SC, Elliott MN, Saunders CL, Edwards DA, Marshall M,
#' Roland M (2020). Development and validation of the Cambridge Multimorbidity
#' Score. \emph{CMAJ}, 192(5), E107--E114.
#' \doi{10.1503/cmaj.190757}
#'
#' Denaxas S, Gonzalez-Izquierdo A, Direk K, et al. (2019). UK phenomics
#' platform for developing and validating electronic health record phenotypes:
#' CALIBER. \emph{Journal of the American Medical Informatics Association},
#' 26, 1545--1559. \doi{10.1093/jamia/ocz105}
#'
#' Head A, Fleming K, Kypridemos C, Schofield P, Pearson-Stuttard J,
#' O'Flaherty M (2021). Inequalities in incident and prevalent multimorbidity
#' in England, 2004--19: a population-based, descriptive study.
#' \emph{The Lancet Healthy Longevity}, 2(8), e489--e497.
#' \doi{10.1016/S2666-7568(21)00146-X}
#'
#' @source HDRUK Phenotype Library \url{https://phenotypes.healthdatagateway.org}
"CMS"
