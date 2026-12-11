# ConditionCodes

## Overview

**ConditionCodes** is an R package for measuring multimorbidity outcomes
in electronic health record data. It provides two main functions:

- **[`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)**
  — downloads diagnostic codelists from the [HDRUK Phenotype
  Library](https://phenotypes.healthdatagateway.org) and prepares them
  for use with
  [`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
- **[`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)**
  — identifies multimorbid patients in longitudinal health data and
  returns the date at which each patient first met the multimorbidity
  definition

The package supports three multimorbidity definitions:

| Definition | Description |
|----|----|
| `"simple"` | Patient has ≥ *n* conditions (default: 2) |
| `"physical_mental"` | Patient has ≥ 1 physical AND ≥ 1 mental health condition |
| `"complex"` | Patient has ≥ 3 conditions from ≥ 3 different body systems |

The package is designed for use with UK Biobank data but is compatible
with any long-format electronic health record dataset.

## Installation

Install the development version from GitHub:

``` r

# install.packages("remotes")
remotes::install_github("AlistairCarr/ConditionCodes")
```

## Quick start

### Step 1: Build a codelist

``` r

library(ConditionCodes)

# Download diagnostic codes for the Cambridge Multimorbidity Score (CMS)
# conditions from the HDRUK Phenotype Library
CMS_with_codes <- fetch_codes(ConditionCodes::CMS, three_char_ICD10 = TRUE)

# Save locally to avoid re-downloading each session
saveRDS(CMS_with_codes, "CMS_with_codes.rds")
```

A pre-built version is included in the package for UK Biobank users:

``` r

CMS_with_codes <- ConditionCodes::CMS_with_codes
```

### Step 2: Measure multimorbidity

#### Simple multimorbidity

``` r

data <- ConditionCodes::ukb_synthetic

# Simple multimorbidity — 2+ conditions
outcome <- measure_outcome(
  data                = data,
  condition_list      = CMS_with_codes,
  mm_outcome_name     = "CMS",
  mm_type             = "simple",
  condition_threshold = 2,
  coding_systems      = "three_char_ICD10",
  patient_ID          = "eid"
)
```

The output is a wide-format data frame with one row per patient,
containing:

- `mm.CMS` — multimorbidity status (1 = multimorbid, 0 = not)
- `inci.mm.CMS` — date of first multimorbidity diagnosis
- `inci.*` columns — first diagnosis date per condition
- Contributing condition columns showing which conditions defined MM

#### Physical-mental multimorbidity

``` r

outcome_pm <- measure_outcome(
  data            = data,
  condition_list  = CMS_with_codes,
  mm_outcome_name = "physical_mental",
  mm_type         = "physical_mental",
  coding_systems  = "three_char_ICD10",
  patient_ID      = "eid"
)
```

#### Complex multimorbidity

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

#### Combining multiple outcomes

``` r

outcomes <- dplyr::left_join(outcome,   outcome_pm,      by = "eid") |>
            dplyr::left_join(outcome_complex,             by = "eid")
```

## Built-in codelists

| Dataset           | Description                                          |
|-------------------|------------------------------------------------------|
| `CMS`             | 20-condition Cambridge Multimorbidity Score codelist |
| `CMS_with_codes`  | CMS codelist with pre-downloaded diagnostic codes    |
| `cardiometabolic` | Cardiometabolic conditions codelist                  |
| `mental_health`   | Mental health conditions codelist                    |

## Synthetic UK Biobank data

The package includes a synthetic dataset (`ukb_synthetic`) for testing
and demonstration, modelled on the long-format diagnostic code data
available in UK Biobank. It contains synthetic patient records with
three-character ICD-10 codes, diagnosis dates and data sources.

``` r

data <- ConditionCodes::ukb_synthetic
head(data)
```

The dataset has the following columns:

| Column | Description |
|----|----|
| `eid` | Unique patient identifier |
| `diagnostic_code` | Three-character ICD-10 code (e.g. `"I50"`) |
| `code_type` | Coding system (`"three_char_ICD10"`) |
| `first.dx.date` | Date of first diagnosis with this code |
| `first.dx.source` | Data source (e.g. `"40"` = hospital inpatient, `"30"` = primary care) |

This dataset is in the long format required by
[`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
and can be used to test the package functions before applying them to
real data. It is modelled on the [UK Biobank Synthetic
Dataset](https://biobank.ndph.ox.ac.uk/synthetic_dataset/).

## Documentation

Full documentation including a detailed vignette is available at:
**<https://alistaircarr.github.io/ConditionCodes/>**

## Notes

- [`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
  requires an internet connection. The HDRUK server can be slow — save
  your codelist locally after downloading.
- For UK Biobank data, use `three_char_ICD10 = TRUE` in
  [`fetch_codes()`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
  and `coding_systems = "three_char_ICD10"` in
  [`measure_outcome()`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md).
- If downloads time out, increase the timeout: `options(timeout = 1200)`

## Citation

If you use this package in your research, please cite:

> Carr A (2024). *ConditionCodes: Measure Multimorbidity Outcomes Using
> Diagnostic Code Lists*. R package version 0.1.0.
> <https://github.com/AlistairCarr/ConditionCodes>

## References

Payne RA, Mendonca SC, Elliott MN, Saunders CL, Edwards DA, Marshall M,
Roland M (2020). Development and validation of the Cambridge
Multimorbidity Score. *CMAJ*, 192(5), E107–E114.
<https://doi.org/10.1503/cmaj.190757>

Head A, Fleming K, Kypridemos C, Schofield P, Pearson-Stuttard J,
O’Flaherty M (2021). Inequalities in incident and prevalent
multimorbidity in England, 2004–19: a population-based, descriptive
study. *The Lancet Healthy Longevity*, 2(8), e489–e497.
<https://doi.org/10.1016/S2666-7568(21)00146-X>

UK Biobank (2023). UK Biobank Synthetic Dataset.
<https://biobank.ndph.ox.ac.uk/synthetic_dataset/>
