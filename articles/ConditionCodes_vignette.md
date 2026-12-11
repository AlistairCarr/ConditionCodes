# Introduction to ConditionCodes

## Overview

The `ConditionCodes` package provides two main functions for measuring
multimorbidity in electronic health record data:

- **[`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)**
  — downloads diagnostic codelists from the [HDRUK Phenotype
  Library](https://phenotypes.healthdatagateway.org) and prepares them
  for use with
  [`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
- **[`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)**
  — identifies multimorbid patients in longitudinal health data and
  returns the date at which each patient first met the multimorbidity
  definition

The package supports three multimorbidity definitions out of the box,
and is designed to work with UK Biobank-style long-format data, though
it can be adapted for other electronic health record datasets.

``` r

library(ConditionCodes)
```

------------------------------------------------------------------------

## Part 1: Building a codelist with `fetch_codes()`

### What you need

Each condition you want to include must have a corresponding phenotype
in the [HDRUK Phenotype
Library](https://phenotypes.healthdatagateway.org). The package includes
several built-in codelists that are already formatted correctly:

| Codelist | Description |
|----|----|
| [`ConditionCodes::CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md) | 20-condition Cambridge Multimorbidity Score |
| [`ConditionCodes::cardiometabolic`](https://alistaircarr.github.io/ConditionCodes/reference/cardiometabolic.md) | Cardiometabolic conditions only |
| [`ConditionCodes::mental_health`](https://alistaircarr.github.io/ConditionCodes/reference/mental_health.md) | Mental health conditions |

Each codelist is a data frame with one row per phenotype, containing the
phenotype name and its HDRUK Library URL.
[`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
uses these URLs to download the actual diagnostic codes.

### Basic usage

``` r

CMS_codelist <- ConditionCodes::CMS

# Download codes — wide format, one row per phenotype (default)
CMS_with_codes <- fetch_codes(CMS_codelist)
```

### Three-character ICD-10 codes for UK Biobank

UK Biobank diagnostic data uses three-character ICD-10 codes (e.g. `I50`
rather than `I50.1`). Set `three_char_ICD10 = TRUE` to add a compatible
column:

``` r

CMS_with_codes <- fetch_codes(CMS_codelist, three_char_ICD10 = TRUE)
```

### Collapsing phenotypes into condition categories

By default,
[`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
returns one row per phenotype. Some conditions (e.g. “Coronary heart
disease”) may have multiple phenotypes (stable angina, unstable angina,
myocardial infarction). Use `collapse_phenotypes = TRUE` to combine
these into a single deduplicated row per condition:

``` r

CMS_collapsed <- fetch_codes(CMS_codelist,
                             collapse_phenotypes = TRUE,
                             three_char_ICD10    = TRUE)
```

### Long format for data dictionaries

Set `wide_format = FALSE` to get one row per diagnostic code — useful
for inspecting the full codelist or creating data dictionaries:

``` r

mental_health_long <- fetch_codes(ConditionCodes::mental_health,
                                  wide_format = FALSE)
```

### Saving your codelist

The HDRUK server can be slow or temporarily unavailable. It is
recommended to download your codelist once and save it locally:

``` r

# Save
saveRDS(CMS_with_codes, "CMS_with_codes.rds")

# Reload in future sessions
CMS_with_codes <- readRDS("CMS_with_codes.rds")
```

If downloads time out, increase the timeout before calling the function:

``` r

options(timeout = 1200)  # 20 minutes
CMS_with_codes <- fetch_codes(CMS_codelist, three_char_ICD10 = TRUE)
```

------------------------------------------------------------------------

## Part 2: Measuring multimorbidity with `measure_outcome()`

### Input data format

[`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
expects health data in **long format** — one row per diagnostic code per
patient. The required columns are:

| Column | Description |
|----|----|
| `eid` (or your `patient_ID`) | Unique patient identifier |
| `diagnostic_code` | The diagnostic code (ICD-10, Read code, SNOMED, etc.) |
| `first.dx.date` | Date of first diagnosis with this code |
| `first.dx.source` | Source of the diagnosis (e.g. hospital records, primary care) |

The package includes a synthetic dataset in this format for testing:

``` r

data <- ConditionCodes::ukb_synthetic
```

------------------------------------------------------------------------

## Part 3: Multimorbidity definitions (`mm_type`)

[`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
supports three multimorbidity definitions, controlled by the `mm_type`
argument. Each produces the same core output columns (`mm.*`,
`inci.mm.*`) but defines multimorbidity differently and adds different
contributing condition columns.

### `mm_type = "simple"` (default)

A patient is defined as multimorbid if they have been diagnosed with at
least `condition_threshold` conditions. The default threshold is 2.

``` r

outcome_CMS <- measure_outcome(
  data                = data,
  condition_list      = CMS_with_codes,
  mm_outcome_name     = "CMS",
  mm_type             = "simple",
  condition_threshold = 2,          # 2+ conditions = multimorbid
  coding_systems      = "three_char_ICD10",
  patient_ID          = "eid"
)
```

The threshold can be changed — for example, to identify people with 4 or
more conditions:

``` r

outcome_4plus <- measure_outcome(
  data                = data,
  condition_list      = CMS_with_codes,
  mm_outcome_name     = "CMS4plus",
  mm_type             = "simple",
  condition_threshold = 4,
  coding_systems      = "three_char_ICD10",
  patient_ID          = "eid"
)
```

**Contributing condition columns** (when
`contributing_conditions = TRUE`): Ranked columns showing each condition
in order of diagnosis date — `inci.first_con`, `first_con.dx`,
`first_con.source`, `inci.second_con`, `second_con.dx`, etc.

**Incidence date** (`inci.mm.*`): date of the `condition_threshold`-th
condition (e.g. the 2nd condition for a threshold of 2).

------------------------------------------------------------------------

### `mm_type = "physical_mental"`

A patient is defined as multimorbid if they have at least **one physical
health condition** AND at least **one mental health condition**.

This requires a `Physical_mental` column in your condition list with
values `"physical"` or `"mental"` for each condition.

``` r

outcome_phys_ment <- measure_outcome(
  data            = data,
  condition_list  = CMS_with_codes,
  mm_outcome_name = "physical_mental",
  mm_type         = "physical_mental",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)
```

**Contributing condition columns** (when
`contributing_conditions = TRUE`): - `inci.first_physical_con`,
`first_physical_con.dx`, `first_physical_con.source` — first physical
condition diagnosed - `inci.first_mental_con`, `first_mental_con.dx`,
`first_mental_con.source` — first mental health condition diagnosed

**Incidence date** (`inci.mm.*`): the **later** of the first physical
and first mental diagnosis — i.e. the point at which both criteria are
simultaneously met.

------------------------------------------------------------------------

### `mm_type = "complex"`

A patient is defined as having complex multimorbidity if they have at
least **three conditions** from at least **three different body
systems**.

This requires a `Body_system` column in your condition list
(e.g. `"circulatory"`, `"respiratory"`, `"mental"`).

``` r

outcome_complex <- measure_outcome(
  data            = data,
  condition_list  = CMS_with_codes,
  mm_outcome_name = "complex",
  mm_type         = "complex",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)
```

**Contributing condition columns** (when
`contributing_conditions = TRUE`): List-variable columns summarising all
diagnosed conditions — more flexible than per-body-system columns since
the number of body systems varies by patient: -
`n_body_systems_diagnosed` — number of distinct body systems with a
diagnosis - `body_systems_diagnosed` — list of body system names -
`complex_dx` — list of condition names (ordered by diagnosis date) -
`complex_dx_dates` — list of diagnosis dates - `complex_dx_sources` —
list of data sources

**Incidence date** (`inci.mm.*`): the date of the **third chronological
diagnosis** — i.e. when the patient first had conditions in three or
more body systems.

------------------------------------------------------------------------

## Part 4: Output options

### Compact output

When combining multiple MM outcomes, use `condition_diagnoses = FALSE`
and `condition_count = FALSE` to keep the output manageable:

``` r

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
```

### Combining multiple outcomes

Left-join multiple MM outcome data frames together by patient ID:

``` r

outcomes_combined <- dplyr::left_join(outcome_CMS, outcome_phys_ment, by = "eid") |>
  dplyr::left_join(outcome_complex, by = "eid")
```

### By phenotype

Set `by_phenotype = TRUE` to treat each phenotype as a separate
condition, rather than grouping phenotypes into condition categories:

``` r

outcome_phenotypes <- measure_outcome(
  data                = data,
  condition_list      = CMS_with_codes,
  mm_outcome_name     = "CMS",
  mm_type             = "simple",
  condition_threshold = 2,
  coding_systems      = "three_char_ICD10",
  patient_ID          = "eid",
  by_phenotype        = TRUE
)
```

------------------------------------------------------------------------

## Summary of `mm_type` options

| `mm_type` | Definition | Required columns | Incidence date |
|----|----|----|----|
| `"simple"` | ≥ `condition_threshold` conditions | None extra | Date of *n*th condition |
| `"physical_mental"` | ≥ 1 physical AND ≥ 1 mental | `Physical_mental` | Later of first physical / first mental |
| `"complex"` | ≥ 3 conditions from ≥ 3 body systems | `Body_system` | Date of 3rd condition |

------------------------------------------------------------------------

## Notes

- The HDRUK Phenotype Library server can be slow. If
  [`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
  times out, try at a different time or increase
  `options(timeout = 1200)`.
- When multiple conditions are diagnosed on the same date, all are
  included as contributing conditions (the function handles ties
  correctly).
- For UK Biobank data, always use `three_char_ICD10 = TRUE` in
  [`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
  and `coding_systems = "three_char_ICD10"` in
  [`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md).
- You can use any codelist — it doesn’t have to come from the built-in
  codelists. Any data frame with the required columns will work.

## References

Payne RA, Mendonca SC, Elliott MN, Saunders CL, Edwards DA, Marshall M,
Roland M (2020). Development and validation of the Cambridge
Multimorbidity Score. *CMAJ*, 192(5), E107–E114.
<https://doi.org/10.1503/cmaj.190757>

Denaxas S, Gonzalez-Izquierdo A, Direk K, et al. (2019). UK phenomics
platform for developing and validating electronic health record
phenotypes: CALIBER. *Journal of the American Medical Informatics
Association*, 26, 1545–1559. <https://doi.org/10.1093/jamia/ocz105>

Thayer DS, Mumtaz S, Elmessary MA, et al. (2024). Creating a
next-generation phenotype library: the health data research UK Phenotype
Library. *JAMIA Open*, 7. <https://doi.org/10.1093/jamiaopen/ooae049>
