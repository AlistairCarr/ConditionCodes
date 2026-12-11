# Synthetic UK Biobank data

A synthetic dataset mimicking the long-format diagnostic code data
available in UK Biobank. Each row represents a single diagnostic code
recorded for a patient, including the date of first diagnosis and the
data source. This dataset is provided for testing and demonstration
purposes only.

## Usage

``` r
ukb_synthetic
```

## Format

A data frame with the following columns:

- eid:

  Integer. Unique patient identifier.

- diagnostic_code:

  Character. Three-character ICD-10 diagnostic code (e.g. `"I50"` for
  heart failure).

- code_type:

  Character. The coding system the diagnostic code belongs to (e.g.
  `"three_char_ICD10"`).

- first.dx.date:

  Date. Date of first recorded diagnosis with this code.

- first.dx.source:

  Character. Data source of the diagnosis. Numeric codes correspond to
  UK Biobank data fields (e.g. `"40"` = hospital inpatient records,
  `"30"` = primary care records).

## Source

Synthetic dataset generated for demonstration purposes, created from the
UK Biobank synthetic datasets
<https://biobank.ndph.ox.ac.uk/synthetic_dataset/>

## Details

This dataset is in the long format required by
[`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md),
with one row per diagnostic code per patient. Only three-character
ICD-10 codes are included, consistent with UK Biobank's coding scheme.
Use `coding_systems = "three_char_ICD10"` in
[`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
when working with this dataset or real UK Biobank data.
