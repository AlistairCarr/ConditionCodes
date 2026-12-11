# Measure multimorbidity and single condition outcomes

Calculates multimorbidity outcomes from longitudinal diagnostic code
data. Supports three multimorbidity definitions: simple (threshold
number of conditions), physical-mental (at least one physical and one
mental health condition), and complex (three or more conditions from
three or more different body systems).

## Usage

``` r
measure_outcome(
  data,
  condition_list,
  mm_outcome_name,
  mm_type = "simple",
  condition_threshold = NULL,
  coding_systems = NULL,
  patient_ID = "eid",
  by_phenotype = FALSE,
  contributing_conditions = TRUE,
  condition_diagnoses = TRUE,
  condition_count = TRUE
)
```

## Arguments

- data:

  A data frame in long format, with one row per diagnostic code per
  patient. Must contain columns for the patient identifier, a diagnostic
  code column, a date column (`first.dx.date`), and a data source column
  (`first.dx.source`).

- condition_list:

  A data frame codelist with one row per phenotype. Must contain
  columns: `Condition_category`, `Dx` (condition abbreviation),
  `phenotype_name`, and one or more columns containing diagnostic codes
  (e.g. `three_char_ICD10`, `Read codes v2`). For
  `mm_type = "physical_mental"`, must also contain a `Physical_mental`
  column with values `"physical"` or `"mental"`. For
  `mm_type = "complex"`, must also contain a `Body_system` column.

- mm_outcome_name:

  A character string used as the suffix for output column names. For
  example, `"CMS"` produces columns `mm.CMS` and `inci.mm.CMS`. Defaults
  to the value of `mm_type` if not supplied.

- mm_type:

  The multimorbidity definition to use. One of:

  - `"simple"` (default) — patient has at least `condition_threshold`
    conditions diagnosed.

  - `"physical_mental"` — patient has at least one physical AND one
    mental health condition.

  - `"complex"` — patient has at least three conditions from at least
    three different body systems.

- condition_threshold:

  Integer. The number of conditions required to define multimorbidity.
  Only used when `mm_type = "simple"`. Defaults to `2` with a warning if
  not supplied. Ignored for `"physical_mental"` (fixed at 2) and
  `"complex"` (fixed at 3).

- coding_systems:

  Character vector of coding system column names to use when matching
  diagnostic codes. For example,
  `c("three_char_ICD10", "Read codes v2")`. Set to `NULL` (default) or
  `"all"` to use all available coding system columns.

- patient_ID:

  Character string. The name of the column in `data` that uniquely
  identifies each patient. Default is `"eid"`.

- by_phenotype:

  Logical. If `FALSE` (default), multiple phenotypes belonging to the
  same condition category (`Dx`) are collapsed into a single condition,
  and the earliest diagnosis date across all phenotypes is used. If
  `TRUE`, each phenotype is treated as a separate condition.

- contributing_conditions:

  Logical. If `TRUE` (default), the output includes columns showing
  which conditions contributed to the multimorbidity diagnosis and when.
  Set to `FALSE` for a more compact output, useful when combining
  multiple MM outcomes.

- condition_diagnoses:

  Logical. If `TRUE` (default), the output includes `inci.*` and
  `dx.source.*` columns showing the first diagnosis date and data source
  for every condition in the codelist. Set to `FALSE` to remove these.

- condition_count:

  Logical. If `TRUE` (default), the output includes a `condition_count`
  column showing the total number of conditions each patient has been
  diagnosed with. Set to `FALSE` to remove this column.

## Value

A data frame with one row per patient containing:

- Patient identifier column.

- `inci.*` columns — first diagnosis date per condition (if
  `condition_diagnoses = TRUE`).

- `dx.source.*` columns — data source of first diagnosis per condition
  (if `condition_diagnoses = TRUE`).

- `condition_count` — total number of conditions diagnosed (if
  `condition_count = TRUE`).

- `mm.*` — multimorbidity status (1 = meets definition, 0 = does not).

- `inci.mm.*` — date at which the patient first met the MM definition.

- Contributing condition columns (if `contributing_conditions = TRUE`):
  for `"simple"`, ranked columns (`inci.first_con`, `first_con.dx`,
  etc.); for `"physical_mental"`, first physical and first mental
  condition columns; for `"complex"`, list-variable columns
  (`body_systems_diagnosed`, `complex_dx`, `complex_dx_dates`,
  `complex_dx_sources`, `n_body_systems_diagnosed`).

## Examples

``` r
if (FALSE) { # \dontrun{
# Load synthetic data and codelist included with the package
data           <- ConditionCodes::ukb_synthetic
CMS_with_codes <- ConditionCodes::CMS_with_codes

# ── Simple multimorbidity (2+ conditions) ────────────────────────────────
outcome_CMS <- measure_outcome(
  data                = data,
  condition_list      = CMS_with_codes,
  mm_outcome_name     = "CMS",
  mm_type             = "simple",
  condition_threshold = 2,
  coding_systems      = "three_char_ICD10",
  patient_ID          = "eid"
)

# ── Compact output — hide individual condition columns ────────────────────
# Useful when combining multiple MM outcomes into one dataset
outcome_compact <- measure_outcome(
  data                    = data,
  condition_list          = CMS_with_codes,
  mm_outcome_name         = "CMS",
  mm_type                 = "simple",
  condition_threshold     = 2,
  coding_systems          = "three_char_ICD10",
  patient_ID              = "eid",
  contributing_conditions = TRUE,   # keep contributing condition columns
  condition_diagnoses     = FALSE,  # hide inci.* columns for every condition
  condition_count         = FALSE   # hide total condition count
)

# ── Higher threshold — 4+ conditions ─────────────────────────────────────
outcome_4plus <- measure_outcome(
  data                    = data,
  condition_list          = CMS_with_codes,
  mm_outcome_name         = "CMS4plus",
  mm_type                 = "simple",
  condition_threshold     = 4,
  coding_systems          = "three_char_ICD10",
  patient_ID              = "eid",
  contributing_conditions = TRUE,
  condition_diagnoses     = FALSE,
  condition_count         = FALSE
)

# ── By phenotype — one column per phenotype rather than condition ─────────
outcome_phenotype <- measure_outcome(
  data                = data,
  condition_list      = CMS_with_codes,
  mm_outcome_name     = "CMS",
  mm_type             = "simple",
  condition_threshold = 2,
  coding_systems      = "three_char_ICD10",
  patient_ID          = "eid",
  by_phenotype        = TRUE
)

# ── Physical-mental multimorbidity ────────────────────────────────────────
# Requires Physical_mental column in condition_list
outcome_phys_ment <- measure_outcome(
  data            = data,
  condition_list  = CMS_with_codes,
  mm_outcome_name = "physical_mental",
  mm_type         = "physical_mental",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)

# ── Complex multimorbidity (3+ conditions, 3+ body systems) ──────────────
# Requires Body_system column in condition_list
outcome_complex <- measure_outcome(
  data            = data,
  condition_list  = CMS_with_codes,
  mm_outcome_name = "complex",
  mm_type         = "complex",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)

# ── Combining multiple MM outcomes ────────────────────────────────────────
outcomes_combined <- dplyr::left_join(outcome_CMS, outcome_phys_ment, by = "eid")
} # }
```
