# Cambridge Multimorbidity Score (CMS) condition codelist with diagnostic codes

The CMS condition codelist
([`CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md))
with diagnostic codes downloaded from the HDRUK Phenotype Library using
[`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md).
Contains one row per phenotype with diagnostic codes from multiple
coding systems. Provided as a pre-built dataset to avoid the need to
call
[`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
during package demonstrations and testing.

## Usage

``` r
CMS_with_codes
```

## Format

A data frame with one row per phenotype containing all columns from
[`CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md)
plus:

- Condition_category:

  Character. The condition category name (e.g. `"Hypertension"`,
  `"Heart failure"`).

- Dx:

  Character. Short condition abbreviation used as a variable name suffix
  in
  [`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
  output (e.g. `"HTN"`, `"hf"`).

- Physical_mental:

  Character. Whether the condition is physical or mental health.

- Body_system:

  Character. The body system the condition belongs to.

- Phenotype_collection:

  Character. The phenotype collection (e.g. `"CALIBER"`).

- phenotype_name:

  Character. The phenotype name as listed in the HDRUK Phenotype
  Library.

- Code_list_source:

  Character. HDRUK Phenotype Library URL.

- ICD10 codes:

  Character. Comma-separated ICD-10 diagnostic codes.

- Read codes v2:

  Character. Comma-separated Read v2 diagnostic codes.

- Med codes:

  Character. Comma-separated medication codes (where available).

- OPCS4 codes:

  Character. Comma-separated OPCS-4 procedure codes (where available).

- three_char_ICD10:

  Character. Comma-separated three-character ICD-10 codes (e.g. `"I50"`
  for heart failure). Compatible with UK Biobank diagnostic data.

## Source

HDRUK Phenotype Library <https://phenotypes.healthdatagateway.org>

## Details

This dataset is the recommended starting point for users working with UK
Biobank data, as it includes pre-downloaded codes and avoids the need to
connect to the HDRUK server. Pass it directly to
[`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
with `coding_systems = "three_char_ICD10"`.

No CALIBER phenotypes were available for painful conditions or chronic
constipation, so these conditions have no associated diagnostic codes.
Body system categorisations follow Head et al. (2021) — see
[`CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md)
for full details of classification decisions.

## References

Head A, Clegg A, Reeves D, et al. (2021). Stratification of patients
with multimorbidity by immune function: development and validation of a
Cambridge Multimorbidity Score. *The Lancet Regional Health - Europe*,
8.
[doi:10.1016/j.lanepe.2021.100146](https://doi.org/10.1016/j.lanepe.2021.100146)
