#' Measure multimorbidity and single condition outcomes
#'
#' Calculates multimorbidity outcomes from longitudinal diagnostic code data.
#' Supports three multimorbidity definitions: simple (threshold number of conditions),
#' physical-mental (at least one physical and one mental health condition), and
#' complex (three or more conditions from three or more different body systems).
#'
#' @importFrom stats na.omit setNames
#' @importFrom dplyr mutate filter select left_join group_by arrange slice distinct
#'   summarise across any_of contains starts_with c_across everything if_else
#'   relocate all_of rename_with case_when n_distinct ungroup slice_min where
#' @importFrom stringr str_replace str_trim str_detect str_split str_replace_all
#'   str_ends str_remove
#' @importFrom tidyr pivot_longer pivot_wider replace_na
#' @importFrom purrr map reduce discard compact
#' @importFrom rlang :=
#'
#' @param data A data frame in long format, with one row per diagnostic code
#'   per patient. Must contain columns for the patient identifier, a diagnostic
#'   code column, a date column (\code{first.dx.date}), and a data source column
#'   (\code{first.dx.source}).
#' @param condition_list A data frame codelist with one row per phenotype.
#'   Must contain columns: \code{Condition_category}, \code{Dx} (condition abbreviation),
#'   \code{phenotype_name}, and one or more columns containing diagnostic codes
#'   (e.g. \code{three_char_ICD10}, \code{Read codes v2}). For \code{mm_type = "physical_mental"},
#'   must also contain a \code{Physical_mental} column with values \code{"physical"} or
#'   \code{"mental"}. For \code{mm_type = "complex"}, must also contain a \code{Body_system}
#'   column.
#' @param mm_outcome_name A character string used as the suffix for output column names.
#'   For example, \code{"CMS"} produces columns \code{mm.CMS} and \code{inci.mm.CMS}.
#'   Defaults to the value of \code{mm_type} if not supplied.
#' @param mm_type The multimorbidity definition to use. One of:
#'   \itemize{
#'     \item \code{"simple"} (default) — patient has at least \code{condition_threshold} conditions diagnosed.
#'     \item \code{"physical_mental"} — patient has at least one physical AND one mental health condition.
#'     \item \code{"complex"} — patient has at least three conditions from at least three different body systems.
#'   }
#' @param condition_threshold Integer. The number of conditions required to define
#'   multimorbidity. Only used when \code{mm_type = "simple"}. Defaults to \code{2}
#'   with a warning if not supplied. Ignored for \code{"physical_mental"} (fixed at 2)
#'   and \code{"complex"} (fixed at 3).
#' @param coding_systems Character vector of coding system column names to use when
#'   matching diagnostic codes. For example, \code{c("three_char_ICD10", "Read codes v2")}.
#'   Set to \code{NULL} (default) or \code{"all"} to use all available coding system columns.
#' @param patient_ID Character string. The name of the column in \code{data} that
#'   uniquely identifies each patient. Default is \code{"eid"}.
#' @param by_phenotype Logical. If \code{FALSE} (default), multiple phenotypes belonging
#'   to the same condition category (\code{Dx}) are collapsed into a single condition,
#'   and the earliest diagnosis date across all phenotypes is used. If \code{TRUE},
#'   each phenotype is treated as a separate condition.
#' @param contributing_conditions Logical. If \code{TRUE} (default), the output includes
#'   columns showing which conditions contributed to the multimorbidity diagnosis and when.
#'   Set to \code{FALSE} for a more compact output, useful when combining multiple MM outcomes.
#' @param condition_diagnoses Logical. If \code{TRUE} (default), the output includes
#'   \code{inci.*} and \code{dx.source.*} columns showing the first diagnosis date and
#'   data source for every condition in the codelist. Set to \code{FALSE} to remove these.
#' @param condition_count Logical. If \code{TRUE} (default), the output includes a
#'   \code{condition_count} column showing the total number of conditions each patient
#'   has been diagnosed with. Set to \code{FALSE} to remove this column.
#'
#' @return A data frame with one row per patient containing:
#'   \itemize{
#'     \item Patient identifier column.
#'     \item \code{inci.*} columns — first diagnosis date per condition (if \code{condition_diagnoses = TRUE}).
#'     \item \code{dx.source.*} columns — data source of first diagnosis per condition (if \code{condition_diagnoses = TRUE}).
#'     \item \code{condition_count} — total number of conditions diagnosed (if \code{condition_count = TRUE}).
#'     \item \code{mm.*} — multimorbidity status (1 = meets definition, 0 = does not).
#'     \item \code{inci.mm.*} — date at which the patient first met the MM definition.
#'     \item Contributing condition columns (if \code{contributing_conditions = TRUE}):
#'       for \code{"simple"}, ranked columns (\code{inci.first_con}, \code{first_con.dx}, etc.);
#'       for \code{"physical_mental"}, first physical and first mental condition columns;
#'       for \code{"complex"}, list-variable columns (\code{body_systems_diagnosed},
#'       \code{complex_dx}, \code{complex_dx_dates}, \code{complex_dx_sources},
#'       \code{n_body_systems_diagnosed}).
#'   }
#'
#' @examples
#' \dontrun{
#' # Load synthetic data and codelist included with the package
#' data           <- ConditionCodes::ukb_synthetic
#' CMS_with_codes <- ConditionCodes::CMS_with_codes
#'
#' # ── Simple multimorbidity (2+ conditions) ────────────────────────────────
#' outcome_CMS <- measure_outcome(
#'   data                = data,
#'   condition_list      = CMS_with_codes,
#'   mm_outcome_name     = "CMS",
#'   mm_type             = "simple",
#'   condition_threshold = 2,
#'   coding_systems      = "three_char_ICD10",
#'   patient_ID          = "eid"
#' )
#'
#' # ── Compact output — hide individual condition columns ────────────────────
#' # Useful when combining multiple MM outcomes into one dataset
#' outcome_compact <- measure_outcome(
#'   data                    = data,
#'   condition_list          = CMS_with_codes,
#'   mm_outcome_name         = "CMS",
#'   mm_type                 = "simple",
#'   condition_threshold     = 2,
#'   coding_systems          = "three_char_ICD10",
#'   patient_ID              = "eid",
#'   contributing_conditions = TRUE,   # keep contributing condition columns
#'   condition_diagnoses     = FALSE,  # hide inci.* columns for every condition
#'   condition_count         = FALSE   # hide total condition count
#' )
#'
#' # ── Higher threshold — 4+ conditions ─────────────────────────────────────
#' outcome_4plus <- measure_outcome(
#'   data                    = data,
#'   condition_list          = CMS_with_codes,
#'   mm_outcome_name         = "CMS4plus",
#'   mm_type                 = "simple",
#'   condition_threshold     = 4,
#'   coding_systems          = "three_char_ICD10",
#'   patient_ID              = "eid",
#'   contributing_conditions = TRUE,
#'   condition_diagnoses     = FALSE,
#'   condition_count         = FALSE
#' )
#'
#' # ── By phenotype — one column per phenotype rather than condition ─────────
#' outcome_phenotype <- measure_outcome(
#'   data                = data,
#'   condition_list      = CMS_with_codes,
#'   mm_outcome_name     = "CMS",
#'   mm_type             = "simple",
#'   condition_threshold = 2,
#'   coding_systems      = "three_char_ICD10",
#'   patient_ID          = "eid",
#'   by_phenotype        = TRUE
#' )
#'
#' # ── Physical-mental multimorbidity ────────────────────────────────────────
#' # Requires Physical_mental column in condition_list
#' outcome_phys_ment <- measure_outcome(
#'   data            = data,
#'   condition_list  = CMS_with_codes,
#'   mm_outcome_name = "physical_mental",
#'   mm_type         = "physical_mental",
#'   coding_systems  = "three_char_ICD10",
#'   patient_ID      = "eid"
#' )
#'
#' # ── Complex multimorbidity (3+ conditions, 3+ body systems) ──────────────
#' # Requires Body_system column in condition_list
#' outcome_complex <- measure_outcome(
#'   data            = data,
#'   condition_list  = CMS_with_codes,
#'   mm_outcome_name = "complex",
#'   mm_type         = "complex",
#'   coding_systems  = "three_char_ICD10",
#'   patient_ID      = "eid"
#' )
#'
#' # ── Combining multiple MM outcomes ────────────────────────────────────────
#' outcomes_combined <- dplyr::left_join(outcome_CMS, outcome_phys_ment, by = "eid")
#' }
#'
#' @export

measure_outcome <- function(data,
                            condition_list,
                            mm_outcome_name,
                            mm_type              = "simple",
                            condition_threshold  = NULL,
                            coding_systems       = NULL,
                            patient_ID           = "eid",
                            by_phenotype         = FALSE,
                            contributing_conditions = TRUE,
                            condition_diagnoses  = TRUE,
                            condition_count      = TRUE) {


  # ── 1. Deduplicate data ───────────────────────────────────────────────────────
  # Remove exact duplicate rows (same patient, same diagnostic code, same date).
  # This can occur when data is merged from multiple sources and prevents the
  # same diagnosis being counted twice.

  data <- data |>
    dplyr::distinct(dplyr::all_of(patient_ID), diagnostic_code, first.dx.date,
                    .keep_all = TRUE)


  # ── 2. Set defaults and clean inputs ─────────────────────────────────────────
  # Whitespace in Dx/Body_system values causes join failures and padded list
  # columns. Trim all character columns in condition_list immediately so all
  # downstream steps inherit clean data.

  condition_list <- condition_list |>
    dplyr::mutate(dplyr::across(where(is.character), stringr::str_trim))

  # Default mm_outcome_name to mm_type if not supplied by user
  if (missing(mm_outcome_name)) {
    warning(paste0("mm_outcome_name argument missing. Defaulting to '", mm_type, "'."))
    mm_outcome_name <- mm_type
  }

  # Set condition_threshold based on mm_type.
  # For physical_mental and complex this is fixed by definition;
  # for simple the user supplies it (or gets a warning and default of 2).
  if (mm_type == "physical_mental") {
    condition_threshold <- 2        # always 1 physical + 1 mental = 2
  } else if (mm_type == "complex") {
    condition_threshold <- 3        # always 3+ conditions from 3+ body systems
  } else if (mm_type == "simple" && is.null(condition_threshold)) {
    warning("condition_threshold missing. Defaulting to 2.")
    condition_threshold <- 2
  }


  # ── 2b. Pre-compute lookups ───────────────────────────────────────────────────
  # Created once here rather than repeatedly inside Steps 7 and 10.
  # Only built for the relevant mm_type to avoid unnecessary computation.

  # Maps condition Dx to body system — used in Steps 7 and 10 for complex MM
  if (mm_type == "complex") {
    body_system_lookup <- condition_list |>
      dplyr::select(Dx, Body_system) |>
      dplyr::distinct()
  }

  # Lists of physical and mental condition Dx values — used in Steps 7 and 10
  if (mm_type == "physical_mental") {
    physical_dx <- condition_list |>
      dplyr::filter(Physical_mental == "physical") |>
      dplyr::pull(Dx) |>
      unique()

    mental_dx <- condition_list |>
      dplyr::filter(Physical_mental == "mental") |>
      dplyr::pull(Dx) |>
      unique()
  }


  # ── 3. Collapse condition_list to one row per condition category ──────────────
  # When by_phenotype = FALSE, multiple phenotypes belonging to the same condition
  # (e.g. "Hypertension" may have phenotypes in CALIBER, Read codes, SNOMED)
  # are collapsed into a single row with a combined, deduplicated code list.
  # When by_phenotype = TRUE, each phenotype is treated as a separate condition.

  if (by_phenotype == FALSE) {

    temp <- condition_list |>
      dplyr::group_by(Condition_category, Dx) |>
      dplyr::summarise(
        dplyr::across(
          phenotype_name | Code_list_source | dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ paste0(.x, collapse = ", ")   # combine all codes into one string
        ),
        .groups = "drop"
      ) |>
      # Split combined strings back into lists so we can deduplicate
      dplyr::mutate(
        dplyr::across(
          dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ stringr::str_split(.x, ", ")
        )
      ) |>
      # Remove empty strings, NA, and duplicate codes within each list
      dplyr::mutate(
        dplyr::across(
          dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ purrr::map(.x, ~ unique(trimws(.x[.x != "" & !is.na(.x)])))
        )
      ) |>
      # Re-collapse deduplicated lists back to comma-separated strings for regex step
      dplyr::mutate(
        dplyr::across(
          dplyr::contains("codes") | dplyr::contains("three_char_ICD10"),
          ~ sapply(.x, paste, collapse = ", ")
        )
      )

  } else {
    # Keep one row per phenotype — no collapsing needed
    temp <- condition_list
  }

  # Trim temp after collapsing — fixed-width padding in source data can survive
  # the summarise step and would otherwise create padded column names in Step 5
  temp <- temp |>
    dplyr::mutate(dplyr::across(where(is.character), stringr::str_trim))


  # ── 4. Replace commas with | for regex compatibility ─────────────────────────
  # str_detect() uses regex syntax, so codes must be separated by | (OR operator)
  # rather than commas. E.g. "E11, E12, I20" becomes "E11|E12|I20"

  temp <- temp |>
    dplyr::mutate(
      dplyr::across(
        c(dplyr::contains("codes"), dplyr::any_of("three_char_ICD10")),
        ~ stringr::str_replace_all(.x, ", ", "|")
      )
    )


  # ── 5. Create one-row-per-patient output skeleton ────────────────────────────
  # Start with a unique list of all patients from the data.
  # Condition diagnosis columns will be left-joined onto this in Step 5.

  out <- data |>
    dplyr::select(dplyr::all_of(patient_ID)) |>
    dplyr::distinct()


  # ── 6. Loop over conditions and find first diagnosis date per patient ─────────
  # For each condition in the codelist, finds the earliest date each patient
  # was diagnosed with any code belonging to that condition.
  #
  # Performance note: results are collected in a list and joined all at once
  # at the end of the loop. Joining inside the loop onto a growing data frame
  # is O(n²) — this approach is O(n) and much faster on large datasets.

  temp2_list <- vector("list", nrow(temp))

  for (i in seq_len(nrow(temp))) {

    dx_name <- temp$Dx[i]

    # Select which coding system columns to search
    if (is.null(coding_systems) || coding_systems == "all") {
      cols <- temp[i, ] |>
        dplyr::select(dplyr::contains("codes"), dplyr::any_of("three_char_ICD10"))
    } else {
      cols <- temp[i, ] |>
        dplyr::select(dplyr::any_of(coding_systems))
    }

    # Build a single regex pattern from all codes across all selected coding systems
    # e.g. "14A6.00|G58..00|I50" — str_detect will return TRUE if any code matches
    pattern <- cols |>
      unlist() |>
      na.omit() |>
      stringr::str_split(",\\s*") |>
      unlist() |>
      stringr::str_trim() |>
      purrr::discard(~ .x == "") |>    # remove empty strings to prevent trailing |
      paste(collapse = "|")

    # Skip this condition if no codes are available in the codelist
    if (pattern == "") {
      warning(paste("No codes found for condition:", dx_name))
      next
    }

    # Find the earliest diagnosis date per patient for this condition
    temp2 <- data |>
      dplyr::filter(!is.na(first.dx.date)) |>                              # skip rows with no date
      dplyr::filter(stringr::str_detect(diagnostic_code, pattern)) |>      # match any condition code
      dplyr::slice_min(order_by = first.dx.date,                           # keep only earliest date
                       by = dplyr::all_of(patient_ID),
                       with_ties = FALSE) |>
      dplyr::select(dplyr::all_of(patient_ID), inci = first.dx.date, first.dx.source)

    # Name columns with condition-specific prefix so they can be identified later
    # e.g. inci.HTN, dx.source.HTN
    col_name <- if (by_phenotype == FALSE) temp$Dx[i] else temp$phenotype_name[i]
    names(temp2)[2] <- paste0("inci.", col_name)
    names(temp2)[3] <- paste0("dx.source.", col_name)

    temp2_list[[i]] <- temp2
  }

  # Remove NULL entries (conditions that were skipped) and join all results at once
  temp2_list <- purrr::compact(temp2_list)
  out <- purrr::reduce(temp2_list, ~ dplyr::left_join(.x, .y, by = patient_ID), .init = out)


  # ── 6b. Convert date columns and calculate condition_count ───────────────────
  # Convert all inci.* columns to Date type (they may be IDate or character).
  # Calculate condition_count using rowSums() — this is vectorised C code and
  # much faster than rowwise() + c_across() which loops in R one row at a time.

  out <- out |>
    dplyr::mutate(dplyr::across(dplyr::starts_with("inci."), ~ as.Date(as.character(.x))))

  inci_cols <- names(out)[startsWith(names(out), "inci.")]
  out$condition_count <- rowSums(!is.na(dplyr::select(out, dplyr::all_of(inci_cols))))


  # ── 7. Create multimorbidity status variable ──────────────────────────────────
  # Defines whether each patient meets the multimorbidity definition.
  # For complex MM, the status is deferred to Step 9 because it depends on
  # the body system count which is calculated there.

  if (mm_type == "simple") {

    # Simple MM: patient meets the threshold number of conditions
    out <- out |>
      dplyr::mutate(
        !!paste0("mm.", mm_outcome_name) := dplyr::if_else(
          condition_count >= condition_threshold, 1, 0
        )
      )

  } else if (mm_type == "physical_mental") {

    # Physical-mental MM: at least 1 physical AND at least 1 mental condition.
    # Uses rowSums() on pre-selected column subsets — faster than rowwise().
    # physical_dx and mental_dx were defined in Step 2b.
    phys_cols   <- intersect(paste0("inci.", physical_dx), names(out))
    mental_cols <- intersect(paste0("inci.", mental_dx),   names(out))

    out <- out |>
      dplyr::mutate(
        physical_count = rowSums(!is.na(dplyr::select(out, dplyr::all_of(phys_cols)))),
        mental_count   = rowSums(!is.na(dplyr::select(out, dplyr::all_of(mental_cols)))),
        !!paste0("mm.", mm_outcome_name) := dplyr::if_else(
          physical_count >= 1 & mental_count >= 1, 1, 0
        )
      ) |>
      dplyr::select(-physical_count, -mental_count)   # remove temporary columns

  } else if (mm_type == "complex") {

    # Complex MM status is calculated in Step 10 after the body system summary
    # is available. Add a placeholder NA column so Step 8's pivot works correctly.
    out <- out |>
      dplyr::mutate(!!paste0("mm.", mm_outcome_name) := NA_real_)

  }


  # ── 8. Check at least one condition was matched ───────────────────────────────
  # Early return if no inci.* columns exist — nothing to pivot or rank.

  if (!any(startsWith(names(out), "inci."))) {
    warning("No conditions were matched in the data. Returning empty result.")
    return(out)
  }


  # ── 9. Pivot to long format ───────────────────────────────────────────────────
  # Reshapes from wide (one column per condition) to long (one row per condition
  # per patient). This makes it easy to rank conditions by date in Step 10.
  #
  # The dx column is derived from column names (e.g. "inci.HTN" -> dx = "HTN").
  # Even after trimming condition_list and temp, some data sources pad strings
  # to fixed width (e.g. "HTN   "), which survives into column names.
  # Trimming dx here cleans this for all mm_types in one place.

  temp_out <- out |>
    dplyr::mutate(
      !!paste0("mm_status.", mm_outcome_name) := .data[[paste0("mm.", mm_outcome_name)]]
    ) |>
    tidyr::pivot_longer(
      cols          = c(dplyr::starts_with("inci."), dplyr::starts_with("dx.source.")),
      names_to      = c(".value", "dx"),
      names_pattern = "^(inci|dx\\.source)\\.(.*)"
    ) |>
    dplyr::filter(!is.na(inci)) |>                      # drop undiagnosed conditions
    dplyr::mutate(dx = stringr::str_trim(dx)) |>        # trim padding from column-name-derived dx values
    dplyr::select(
      dplyr::all_of(patient_ID), condition_count,
      dplyr::any_of(paste0("mm_status.", mm_outcome_name)),
      dx, inci, dx.source
    ) |>
    dplyr::rename(date = inci)


  # ── 10. Create contributing condition columns ──────────────────────────────────
  # Shows which conditions contributed to the MM diagnosis and when.
  # The approach differs by mm_type:
  #   simple          — ranked columns for all conditions up to and including MM date
  #   physical_mental — one column set each for first physical and first mental condition
  #   complex         — list-variable columns summarising all diagnosed conditions and body systems

  if (mm_type == "simple") {

    # Find the date each patient reached the threshold (e.g. their 2nd condition)
    mm_dates <- temp_out |>
      dplyr::group_by(.data[[patient_ID]]) |>
      dplyr::arrange(date) |>
      dplyr::mutate(rank = dplyr::row_number()) |>
      dplyr::filter(rank == condition_threshold) |>
      dplyr::select(dplyr::all_of(patient_ID), mm_date = date) |>
      dplyr::ungroup()

    # Get ALL conditions diagnosed on or before the mm threshold date.
    # This handles ties — if 3 conditions are diagnosed on the same date as the
    # threshold condition, all 3 are shown as contributing (not just the threshold-th).
    conditions_at_mm <- temp_out |>
      dplyr::left_join(mm_dates, by = patient_ID) |>
      dplyr::filter(!is.na(mm_date), date <= mm_date) |>
      dplyr::group_by(.data[[patient_ID]]) |>
      dplyr::arrange(date) |>
      dplyr::mutate(con_rank = dplyr::row_number()) |>
      dplyr::ungroup()

    # Determine how many contributing condition columns to create.
    # This varies by patient — determined by the max across all patients.
    max_cons <- max(conditions_at_mm$con_rank, na.rm = TRUE)
    message(paste("Max contributing conditions across patients:", max_cons))

    # Generate rank labels: first, second, ..., tenth, con_11, con_12, ...
    rank_labels_all <- c("first", "second", "third", "fourth", "fifth",
                         "sixth", "seventh", "eighth", "ninth", "tenth",
                         paste0("con_", 11:max(max_cons, 11)))[1:max_cons]

    # Pivot wide in a single step — faster than creating separate data frames
    # and joining them one by one with map + reduce
    con_wide <- conditions_at_mm |>
      dplyr::mutate(rank_label = rank_labels_all[con_rank]) |>
      dplyr::select(dplyr::all_of(patient_ID), rank_label, date, dx, dx.source) |>
      tidyr::pivot_wider(
        names_from  = rank_label,
        values_from = c(date, dx, dx.source),
        names_glue  = "{.value}.{rank_label}_con"
      ) |>
      # Rename to match expected output format:
      # date.first_con      -> inci.first_con
      # dx.first_con        -> first_con.dx
      # dx.source.first_con -> first_con.source
      dplyr::rename_with(~ stringr::str_replace(.x, "^date\\.", "inci."),
                         dplyr::starts_with("date.")) |>
      dplyr::rename_with(~ stringr::str_replace(.x, "^dx\\.source\\.", "") |>
                           stringr::str_replace("_con$", "_con.source"),
                         dplyr::starts_with("dx.source.")) |>
      dplyr::rename_with(~ stringr::str_replace(.x, "^dx\\.", "") |>
                           stringr::str_replace("_con$", "_con.dx"),
                         dplyr::starts_with("dx."))

    out <- dplyr::left_join(out, con_wide, by = patient_ID)

  } else if (mm_type == "physical_mental") {

    # Find the earliest physical condition diagnosed per patient.
    # physical_dx was defined in Step 2b.
    first_physical <- temp_out |>
      dplyr::filter(dx %in% physical_dx, !is.na(date)) |>
      dplyr::group_by(.data[[patient_ID]]) |>
      dplyr::arrange(date) |>
      dplyr::slice(1) |>    # keep only the earliest
      dplyr::mutate(
        !!("inci.first_physical_con")   := date,
        !!("first_physical_con.dx")     := dx,
        !!("first_physical_con.source") := dx.source
      ) |>
      dplyr::select(dplyr::all_of(patient_ID),
                    inci.first_physical_con, first_physical_con.dx, first_physical_con.source)

    # Find the earliest mental health condition diagnosed per patient.
    # mental_dx was defined in Step 2b.
    first_mental <- temp_out |>
      dplyr::filter(dx %in% mental_dx, !is.na(date)) |>
      dplyr::group_by(.data[[patient_ID]]) |>
      dplyr::arrange(date) |>
      dplyr::slice(1) |>    # keep only the earliest
      dplyr::mutate(
        !!("inci.first_mental_con")   := date,
        !!("first_mental_con.dx")     := dx,
        !!("first_mental_con.source") := dx.source
      ) |>
      dplyr::select(dplyr::all_of(patient_ID),
                    inci.first_mental_con, first_mental_con.dx, first_mental_con.source)

    out <- out |>
      dplyr::left_join(first_physical, by = patient_ID) |>
      dplyr::left_join(first_mental,   by = patient_ID)

  } else if (mm_type == "complex") {

    # For complex MM, instead of one column per body system, we create list-variable
    # columns that summarise all body systems, conditions, dates and sources per patient.
    # This is more flexible than wide columns since the number of body systems varies.
    # body_system_lookup was defined in Step 2b.

    temp_out_bs <- temp_out |>
      dplyr::left_join(body_system_lookup, by = c("dx" = "Dx")) |>
      dplyr::filter(!is.na(date))

    complex_summary <- temp_out_bs |>
      dplyr::group_by(.data[[patient_ID]]) |>
      dplyr::arrange(date) |>
      dplyr::summarise(
        n_body_systems_diagnosed = dplyr::n_distinct(Body_system, na.rm = TRUE),  # count of distinct body systems
        body_systems_diagnosed   = list(unique(Body_system)),                      # list of body system names
        complex_dx               = list(dx),                                       # list of condition names, ordered by date
        complex_dx_dates         = list(date),                                     # list of diagnosis dates
        complex_dx_sources       = list(dx.source),                               # list of data sources
        .groups = "drop"
      )

    out <- out |> dplyr::left_join(complex_summary, by = patient_ID)

    # Now calculate complex MM status using the pre-computed body system count.
    # Patients with no diagnoses get 0 for both counts via replace_na.
    out <- out |>
      dplyr::mutate(
        n_body_systems_diagnosed = tidyr::replace_na(n_body_systems_diagnosed, 0),
        condition_count          = tidyr::replace_na(condition_count, 0),
        !!paste0("mm.", mm_outcome_name) := dplyr::if_else(
          condition_count >= 3 & n_body_systems_diagnosed >= 3, 1, 0
        )
      )
  }


  # ── 11. Add multimorbidity incidence date ─────────────────────────────────────
  # The date at which each patient first met the MM definition.
  # This varies by mm_type:
  #   simple          — date of the threshold-ranked condition (e.g. 2nd condition)
  #   physical_mental — later of first physical and first mental diagnosis
  #   complex         — date of the 3rd diagnosis (when 3rd body system is reached)

  if (mm_type == "simple") {

    # mm_dates was calculated in Step 10 — join it directly
    out <- out |>
      dplyr::left_join(
        mm_dates |> dplyr::rename(!!paste0("inci.mm.", mm_outcome_name) := mm_date),
        by = patient_ID
      ) |>
      dplyr::relocate(!!paste0("inci.mm.", mm_outcome_name),
                      .after = !!paste0("mm.", mm_outcome_name))

  } else if (mm_type == "physical_mental") {

    # mm date = the LATER of first physical and first mental diagnosis.
    # This is the point at which both criteria are simultaneously met.
    # Returns NA when either physical or mental condition is absent.
    out <- out |>
      dplyr::mutate(
        !!paste0("inci.mm.", mm_outcome_name) := dplyr::case_when(
          !is.na(.data[["inci.first_physical_con"]]) & !is.na(.data[["inci.first_mental_con"]]) ~
            pmax(.data[["inci.first_physical_con"]], .data[["inci.first_mental_con"]]),
          TRUE ~ as.Date(NA)
        )
      ) |>
      dplyr::relocate(!!paste0("inci.mm.", mm_outcome_name),
                      .after = !!paste0("mm.", mm_outcome_name))

  } else if (mm_type == "complex") {

    # mm date = date of the 3rd chronological diagnosis.
    # Uses vapply() — vectorised and faster than rowwise() on large data.
    # Returns NA for patients who don't meet the complex MM definition.
    out <- out |>
      dplyr::mutate(
        !!paste0("inci.mm.", mm_outcome_name) := as.Date(vapply(
          complex_dx_dates,
          function(vals) {
            vals <- sort(vals, na.last = TRUE)
            if (length(vals) >= 3) as.character(vals[3]) else NA_character_
          },
          character(1)
        )),
        # Set to NA if patient doesn't meet complex MM definition
        !!paste0("inci.mm.", mm_outcome_name) := dplyr::if_else(
          .data[[paste0("mm.", mm_outcome_name)]] == 1,
          .data[[paste0("inci.mm.", mm_outcome_name)]],
          as.Date(NA)
        )
      ) |>
      dplyr::relocate(!!paste0("inci.mm.", mm_outcome_name),
                      .after = !!paste0("mm.", mm_outcome_name))
  }


  # ── 12. Optional: drop contributing condition columns ─────────────────────────
  # Set contributing_conditions = FALSE for a cleaner output without the
  # ranked/first condition columns. The mm status and date columns are kept.

  if (contributing_conditions == FALSE) {

    if (mm_type == "simple") {
      cols_to_drop <- names(out)[
        stringr::str_ends(names(out), "_con") |
          stringr::str_ends(names(out), "_con.dx") |
          stringr::str_ends(names(out), "_con.source")
      ]
    } else if (mm_type == "physical_mental") {
      cols_to_drop <- c(
        "inci.first_physical_con", "first_physical_con.dx", "first_physical_con.source",
        "inci.first_mental_con",   "first_mental_con.dx",   "first_mental_con.source"
      )
    } else if (mm_type == "complex") {
      cols_to_drop <- c("n_body_systems_diagnosed", "body_systems_diagnosed",
                        "complex_dx", "complex_dx_dates", "complex_dx_sources")
    }

    out <- out |> dplyr::select(-dplyr::any_of(cols_to_drop))
  }


  # ── 13. Optional: drop individual condition diagnosis columns ─────────────────
  # Set condition_diagnoses = FALSE to remove all inci.* and dx.source.* columns
  # (everything between column 2 and condition_count).
  # Useful when combining multiple MM outcomes and wanting a compact output.

  if (condition_diagnoses == FALSE) {
    cols_to_drop <- names(out)[2:(which(names(out) == "condition_count") - 1)]
    out <- out |> dplyr::select(-dplyr::any_of(cols_to_drop))
  }


  # ── 14. Optional: drop condition count column ─────────────────────────────────
  # Set condition_count = FALSE to remove the total condition count column.

  if (condition_count == FALSE) {
    out <- out |> dplyr::select(-condition_count)
  }

  return(out)

}
