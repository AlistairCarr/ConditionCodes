#' Synthetic UK Biobank data
#'
#' A synthetic dataset mimicking the long-format diagnostic code data available
#' in UK Biobank. Each row represents a single diagnostic code recorded for a
#' patient, including the date of first diagnosis and the data source. This
#' dataset is provided for testing and demonstration purposes only.
#'
#' @format A data frame with the following columns:
#' \describe{
#'   \item{eid}{Integer. Unique patient identifier.}
#'   \item{diagnostic_code}{Character. Three-character ICD-10 diagnostic code
#'     (e.g. \code{"I50"} for heart failure).}
#'   \item{code_type}{Character. The coding system the diagnostic code belongs to
#'     (e.g. \code{"three_char_ICD10"}).}
#'   \item{first.dx.date}{Date. Date of first recorded diagnosis with this code.}
#'   \item{first.dx.source}{Character. Data source of the diagnosis. Numeric
#'     codes correspond to UK Biobank data fields (e.g. \code{"40"} = hospital
#'     inpatient records, \code{"30"} = primary care records).}
#' }
#'
#' @details
#' This dataset is in the long format required by \code{\link{measure_outcome}},
#' with one row per diagnostic code per patient. Only three-character ICD-10
#' codes are included, consistent with UK Biobank's coding scheme. Use
#' \code{coding_systems = "three_char_ICD10"} in \code{\link{measure_outcome}}
#' when working with this dataset or real UK Biobank data.
#'
#' @source Synthetic dataset generated for demonstration purposes, created from the
#'   UK Biobank synthetic datasets \url{https://biobank.ndph.ox.ac.uk/synthetic_dataset/}
"ukb_synthetic"
