### ConditionCodes Package — Demonstration Script
### This script demonstrates the main functions in the ConditionCodes package:
###   1. fetch_codes()    — downloads diagnostic codelists from the HDRUK Phenotype Library
###   2. measure_outcome() — measures multimorbidity outcomes from longitudinal health data
###
### Requirements:
###   - An internet connection (for fetch_codes() to download codelists from HDRUK)
###   - The ConditionCodes package installed from GitHub


# ── Setup ─────────────────────────────────────────────────────────────────────

# Install / reinstall the latest version from GitHub
remove.packages("ConditionCodes")
remotes::install_github("AlistairCarr/ConditionCodes", force = TRUE)

library(ConditionCodes)

# View help pages for the main functions
?fetch_codes
?measure_outcome


# ── 1. Load condition codelists ───────────────────────────────────────────────
# The package includes several built-in codelists.
# Each codelist contains phenotype names and their HDRUK Phenotype Library URLs.
# fetch_codes() uses these URLs to download the actual diagnostic codes.

# Comprehensive Multimorbidity Score (CMS) — 20 conditions
CMS_codelist <- ConditionCodes::CMS

# Cardiometabolic conditions only
cardiometabolic_codelist <- ConditionCodes::cardiometabolic

# Mental health conditions
mental_health_codelist <- ConditionCodes::mental_health


# ── 2. Fetch diagnostic codes with fetch_codes() ──────────────────────────────
# fetch_codes() downloads codelists from the HDRUK Phenotype Library for each
# phenotype and joins them to your condition list.
#
# Note: the HDRUK server can be slow or temporarily overloaded.
# If downloads time out, increase the timeout option:
#   options(timeout = 1200)  # 20 minutes
# This is handled automatically inside fetch_codes() but can be increased if needed.
#
# Key arguments:
#   x                  — your condition codelist (from the package or your own)
#   wide_format        — TRUE (default): one row per phenotype, codes as list columns
#                        FALSE: long format with one row per code (useful for data dictionaries)
#   three_char_ICD10   — TRUE: adds a column of three-character ICD-10 codes
#                        (e.g. "I50.1" becomes "I50") — required for UK Biobank data
#                        Default is FALSE
#   collapse_phenotypes — TRUE: collapses multiple phenotypes per condition into one row
#                         Default is FALSE (one row per phenotype)


# 2a. Basic usage — wide format, one row per phenotype (default)
CMS_codelist_with_codes <- fetch_codes(CMS_codelist)


# 2b. With three-character ICD-10 codes — needed for UK Biobank diagnostic data
CMS_codelist_with_codes <- fetch_codes(CMS_codelist, three_char_ICD10 = TRUE)

cardiometabolic_codelist_with_codes <- fetch_codes(cardiometabolic_codelist,
                                                   three_char_ICD10 = TRUE)


# 2c. Collapsed — one row per condition category (combining all phenotypes)
#     Useful when you want one record per condition rather than per phenotype
CMS_codelist_collapsed <- fetch_codes(CMS_codelist,
                                      collapse_phenotypes = TRUE,
                                      three_char_ICD10    = TRUE)


# 2d. Long format — one row per diagnostic code
#     Useful for creating data dictionaries or inspecting individual codes
mental_health_codelist_long <- fetch_codes(mental_health_codelist,
                                           wide_format = FALSE)


# 2e. Selecting only specific coding systems from the output
#     e.g. keep only three-character ICD-10 codes
cardiometabolic_ICD10_only <- cardiometabolic_codelist_with_codes |>
  dplyr::select(Condition_category, Dx, phenotype_name, Code_list_source, three_char_ICD10)


# Tip: once you've fetched codes, save them locally so you don't need to
# re-download every time (the HDRUK server can be slow)
# saveRDS(CMS_codelist_with_codes, "CMS_codelist_with_codes.rds")
# CMS_codelist_with_codes <- readRDS("CMS_codelist_with_codes.rds")


# ── 3. Load synthetic health data ─────────────────────────────────────────────
# The package includes a synthetic UK Biobank-style dataset for testing.
# Format: long form with one row per diagnostic code per patient.
# Required columns:
#   - eid            — unique patient identifier
#   - diagnostic_code — the diagnostic code (ICD-10, Read code, etc.)
#   - first.dx.date  — date of first diagnosis with this code
#   - first.dx.source — data source (e.g. hospital records, primary care)

data <- ConditionCodes::ukb_synthetic


# ── 4. Measure multimorbidity outcomes with measure_outcome() ─────────────────
# measure_outcome() identifies which patients meet a multimorbidity definition
# and returns the date at which they first met it.
#
# Key arguments:
#   data                    — long-format health data (one row per code per patient)
#   condition_list          — codelist from fetch_codes() with diagnostic codes
#   mm_outcome_name         — suffix for output columns (e.g. "CMS" → mm.CMS, inci.mm.CMS)
#   mm_type                 — multimorbidity definition:
#                               "simple" (default): >= condition_threshold conditions
#                               "physical_mental": >= 1 physical AND >= 1 mental condition
#                               "complex": >= 3 conditions from >= 3 body systems
#   condition_threshold     — number of conditions to define MM (simple only, default 2)
#   coding_systems          — which coding systems to use (NULL = all; or e.g. "three_char_ICD10")
#   patient_ID              — name of patient identifier column (default "eid")
#   by_phenotype            — FALSE (default): group by condition category
#                             TRUE: treat each phenotype separately
#   contributing_conditions — TRUE (default): include columns showing which conditions
#                             contributed to MM and when. Set FALSE for compact output.
#   condition_diagnoses     — TRUE (default): include inci.* columns for every condition.
#                             Set FALSE to remove these (useful when combining MM outcomes).
#   condition_count         — TRUE (default): include total condition count column.
#                             Set FALSE to remove.


# 4a. Simple multimorbidity — 2+ conditions (CMS definition)
outcome_CMS <- measure_outcome(
  data            = data,
  condition_list  = CMS_codelist_with_codes,
  mm_outcome_name = "CMS",
  mm_type         = "simple",
  condition_threshold = 2,
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)


# 4b. Simple multimorbidity — cardiometabolic conditions only, compact output
#     contributing_conditions = TRUE  shows which conditions contributed
#     condition_diagnoses = FALSE      hides individual condition columns (cleaner output)
#     condition_count = FALSE          hides total condition count
outcome_cardiometabolic <- measure_outcome(
  data            = data,
  condition_list  = cardiometabolic_codelist_with_codes,
  mm_outcome_name = "cardiometabolic",
  mm_type         = "simple",
  condition_threshold = 2,
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid",
  contributing_conditions = TRUE,
  condition_diagnoses     = FALSE,
  condition_count         = FALSE
)


# 4c. Combining multiple MM outcomes into one dataset
outcomes_combined <- dplyr::left_join(outcome_CMS, outcome_cardiometabolic, by = "eid")


# 4d. By phenotype — report first occurrence of each individual phenotype
#     rather than grouping phenotypes into condition categories
outcome_cardiometabolic_phenotypes <- measure_outcome(
  data            = data,
  condition_list  = cardiometabolic_codelist_with_codes,
  mm_outcome_name = "cardiometabolic",
  mm_type         = "simple",
  condition_threshold = 2,
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid",
  by_phenotype    = TRUE,
  contributing_conditions = TRUE,
  condition_diagnoses     = TRUE,
  condition_count         = TRUE
)


# 4e. Higher threshold — 4+ conditions
outcome_cardiometabolic_4plus <- measure_outcome(
  data            = data,
  condition_list  = cardiometabolic_codelist_with_codes,
  mm_outcome_name = "cardiometabolic4plus",
  mm_type         = "simple",
  condition_threshold = 4,
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid",
  contributing_conditions = TRUE,
  condition_diagnoses     = FALSE,
  condition_count         = FALSE
)


# 4f. Physical-mental multimorbidity
#     Requires Physical_mental column in condition_list (values: "physical" or "mental")
#     Defined as >= 1 physical AND >= 1 mental health condition
outcome_physical_mental <- measure_outcome(
  data            = data,
  condition_list  = CMS_codelist_with_codes,
  mm_outcome_name = "physical_mental",
  mm_type         = "physical_mental",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)


# 4g. Complex multimorbidity
#     Requires Body_system column in condition_list
#     Defined as >= 3 conditions from >= 3 different body systems
outcome_complex <- measure_outcome(
  data            = data,
  condition_list  = CMS_codelist_with_codes,
  mm_outcome_name = "complex",
  mm_type         = "complex",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)


# ── 5. Notes ──────────────────────────────────────────────────────────────────
#
# - The HDRUK Phenotype Library server can be slow or temporarily unavailable.
#   If fetch_codes() times out, try at a different time or increase the timeout:
#   options(timeout = 1200)
#
# - When multiple conditions are diagnosed on the same date, the function
#   includes all of them as contributing conditions (tie-handling is built in).
#
# - For large datasets, set condition_diagnoses = FALSE and condition_count = FALSE
#   when combining multiple MM outcomes to keep the output manageable.
#
# - You can use any codelist with the package — it doesn't have to come from
#   the built-in codelists. Any data frame with the required columns will work.
