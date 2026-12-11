#' Fetch diagnostic codelists from the HDRUK Phenotype Library
#'
#' Downloads diagnostic codes for each phenotype in your condition list from the
#' HDRUK Phenotype Library (\url{https://phenotypes.healthdatagateway.org}) and
#' joins them to your codelist. Requires an internet connection.
#'
#' The HDRUK server can be slow or temporarily unavailable. If downloads time out,
#' try at a different time or increase the timeout before calling the function:
#' \code{options(timeout = 1200)}. The function automatically sets a 10-minute
#' timeout internally, restoring your original setting afterwards.
#'
#' @param x A data frame with one row per phenotype. Must contain at minimum:
#'   \itemize{
#'     \item \code{phenotype_name} — the phenotype name as listed in the HDRUK Library
#'     \item \code{Code_list_source} — the URL of the phenotype page on the HDRUK Library.
#'       Rows with \code{NA} in this column are skipped.
#'   }
#'   Built-in codelists (\code{ConditionCodes::CMS}, \code{ConditionCodes::cardiometabolic},
#'   \code{ConditionCodes::mental_health}) are already in the correct format.
#' @param wide_format Logical. If \code{TRUE} (default), returns one row per phenotype
#'   with codes from each coding system in separate list columns (e.g. \code{ICD10 codes},
#'   \code{Read codes v2}). If \code{FALSE}, returns a long-format table with one row
#'   per diagnostic code — useful for inspecting individual codes or creating data dictionaries.
#' @param three_char_ICD10 Logical. If \code{TRUE}, adds a \code{three_char_ICD10} column
#'   containing the first three characters of each ICD-10 code (e.g. \code{"I50.1"} becomes
#'   \code{"I50"}). Required for compatibility with UK Biobank diagnostic data, which uses
#'   three-character ICD-10 codes. Default is \code{FALSE}.
#' @param collapse_phenotypes Logical. If \code{TRUE}, collapses all phenotypes belonging
#'   to the same condition category (\code{Dx}) into a single row, with codes combined and
#'   deduplicated. If \code{FALSE} (default), one row per phenotype is returned. Only
#'   applies when \code{wide_format = TRUE}.
#'
#' @return A data frame joining the original codelist with the downloaded diagnostic codes.
#'   When \code{wide_format = TRUE}, each coding system appears as a separate list column.
#'   When \code{wide_format = FALSE}, the table is in long format with one row per code.
#'   If \code{three_char_ICD10 = TRUE}, a \code{three_char_ICD10} column is added.
#'
#' @examples
#' \dontrun{
#' # Load a built-in codelist
#' CMS_codelist <- ConditionCodes::CMS
#'
#' # ── Basic usage — wide format, one row per phenotype ─────────────────────
#' CMS_with_codes <- fetch_codes(CMS_codelist)
#'
#' # ── With three-character ICD-10 codes (required for UK Biobank data) ─────
#' CMS_with_codes <- fetch_codes(CMS_codelist, three_char_ICD10 = TRUE)
#'
#' # ── Collapsed — one row per condition category ────────────────────────────
#' # Combines all phenotypes per condition into a single deduplicated code list
#' CMS_collapsed <- fetch_codes(CMS_codelist,
#'                              collapse_phenotypes = TRUE,
#'                              three_char_ICD10    = TRUE)
#'
#' # ── Long format — one row per diagnostic code ─────────────────────────────
#' # Useful for creating data dictionaries or inspecting individual codes
#' mental_health_long <- fetch_codes(ConditionCodes::mental_health,
#'                                   wide_format = FALSE)
#'
#' # ── Save locally to avoid re-downloading ─────────────────────────────────
#' # The HDRUK server can be slow — save once and reload as needed
#' saveRDS(CMS_with_codes, "CMS_with_codes.rds")
#' CMS_with_codes <- readRDS("CMS_with_codes.rds")
#' }
#'
#' @importFrom purrr map_dfr
#' @importFrom readr read_csv
#' @importFrom dplyr mutate filter left_join across relocate if_else bind_rows select
#' @importFrom tidyr pivot_wider
#' @importFrom stringr str_replace str_replace_all
#' @references
#' Thayer DS, Mumtaz S, Elmessary MA, et al. (2024). Creating a next-generation
#' phenotype library: the health data research UK Phenotype Library.
#' \emph{JAMIA Open}, 7. \doi{10.1093/jamiaopen/ooae049}
#'
#' Denaxas S, Gonzalez-Izquierdo A, Direk K, et al. (2019). UK phenomics
#' platform for developing and validating electronic health record phenotypes:
#' CALIBER. \emph{Journal of the American Medical Informatics Association},
#' 26, 1545--1559. \doi{10.1093/jamia/ocz105}
#' @export

fetch_codes <- function(x,
                        wide_format         = TRUE,
                        collapse_phenotypes = FALSE,
                        three_char_ICD10    = FALSE) {

  # ── 1. Extend timeout to avoid download failures ──────────────────────────
  # The HDRUK server can be slow. Set timeout to 10 minutes and restore
  # the user's original setting afterwards using on.exit().
  old_timeout <- getOption("timeout")
  options(timeout = 600)
  on.exit(options(timeout = old_timeout), add = TRUE)


  # ── 2. Clean import URLs ──────────────────────────────────────────────────
  # The HDRUK phenotype page URLs need to be converted to direct CSV download
  # links by stripping trailing fragments and appending "export/codes/"

  x <- x |>
    dplyr::mutate(
      Code_list_source = dplyr::if_else(
        !is.na(Code_list_source),
        Code_list_source |>
          stringr::str_replace("detail/", "") |>
          stringr::str_replace("#home", "") |>
          stringr::str_replace_all("\\s", "") |>    # remove any whitespace
          paste0("export/codes/"),
        NA_character_
      )
    )


  # ── 3. Download codelists from HDRUK ─────────────────────────────────────
  # Skip phenotypes with no URL (NA in Code_list_source).
  # Use map_dfr() to download and bind all codelists in one step —
  # faster and cleaner than map() + bind_rows().

  codelist_out <- x |>
    dplyr::filter(!is.na(Code_list_source))

  phenotype_code_out <- purrr::map_dfr(codelist_out$Code_list_source, function(url) {
    readr::read_csv(url, show_col_types = FALSE) |>    # suppress column type messages
      dplyr::select(code, description, coding_system, phenotype_name) |>
      dplyr::mutate(dplyr::across(dplyr::everything(), as.character))  # ensure all cols are character
  })


  # ── 4. Reshape output ─────────────────────────────────────────────────────
  # Wide format (default): one row per phenotype, one column per coding system
  # Long format: one row per diagnostic code

  if (wide_format == TRUE) {
    phenotype_code_out <- phenotype_code_out |>
      tidyr::pivot_wider(
        id_cols     = phenotype_name,
        names_from  = coding_system,
        values_from = code,
        values_fn   = list
      )
  } else {
    phenotype_code_out <- phenotype_code_out |>
      dplyr::relocate(coding_system)
  }


  # ── 5. Add three-character ICD-10 column (optional) ──────────────────────
  # Extracts the first three characters of each ICD-10 code for compatibility
  # with UK Biobank data (e.g. "I50.1" → "I50").
  # Duplicate three-character codes within the same phenotype are removed.

  if (three_char_ICD10 == TRUE) {

    if (wide_format == TRUE) {
      phenotype_code_out <- phenotype_code_out |>
        dplyr::mutate(
          three_char_ICD10 = sapply(lapply(`ICD10 codes`, substr, 1, 3), unique)
        ) |>
        dplyr::relocate(three_char_ICD10, .after = `ICD10 codes`)

    } else {
      phenotype_code_out <- phenotype_code_out |>
        dplyr::mutate(
          three_char_ICD10 = dplyr::if_else(
            coding_system == "ICD10 codes",
            sapply(lapply(code, substr, 1, 3), unique),
            NA
          )
        ) |>
        dplyr::relocate(three_char_ICD10, .after = code)
    }
  }


  # ── 6. Join codes back to original condition list ─────────────────────────
  # Left join preserves all rows in x (including those with no URL)

  x <- dplyr::left_join(x, phenotype_code_out, by = "phenotype_name")


  # ── 7. Unlist code columns to comma-separated strings ─────────────────────
  # Converts list columns to character strings for easier reading and downstream use

  x <- x |>
    dplyr::mutate(dplyr::across(
      dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
      ~ sapply(.x, paste, collapse = ", ")
    ))


  # ── 8. Collapse phenotypes to one row per condition (optional) ────────────
  # When collapse_phenotypes = TRUE, combines all phenotypes belonging to the
  # same condition category (Dx) into a single deduplicated row.
  # Only applies in wide format — long format is already one row per code.

  if (collapse_phenotypes == TRUE && wide_format == TRUE) {

    x <- x |>
      dplyr::group_by(Condition_category, Dx) |>
      dplyr::summarise(
        dplyr::across(
          phenotype_name | Code_list_source | dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ paste0(.x, collapse = ", ")
        ),
        .groups = "drop"
      ) |>
      # Split back into lists for deduplication
      dplyr::mutate(
        dplyr::across(
          dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ stringr::str_split(.x, ", ")
        )
      ) |>
      # Remove empty strings, NA, and duplicate codes
      dplyr::mutate(
        dplyr::across(
          dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ purrr::map(.x, ~ unique(trimws(.x[.x != "" & !is.na(.x)])))
        )
      ) |>
      # Re-collapse to comma-separated strings
      dplyr::mutate(
        dplyr::across(
          dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ sapply(.x, paste, collapse = ", ")
        )
      )
  }

  return(x)

}
