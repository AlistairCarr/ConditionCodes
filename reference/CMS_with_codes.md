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

Payne RA, Mendonca SC, Elliott MN, Saunders CL, Edwards DA, Marshall M,
Roland M (2020). Development and validation of the Cambridge
Multimorbidity Score. *CMAJ*, 192(5), E107–E114.
[doi:10.1503/cmaj.190757](https://doi.org/10.1503/cmaj.190757)

\#' Denaxas S, Gonzalez-Izquierdo A, Direk K, et al. (2019). UK
phenomics platform for developing and validating electronic health
record phenotypes: CALIBER. *Journal of the American Medical Informatics
Association*, 26, 1545–1559.
[doi:10.1093/jamia/ocz105](https://doi.org/10.1093/jamia/ocz105)

Head A, Fleming K, Kypridemos C, Schofield P, Pearson-Stuttard J,
O'Flaherty M (2021). Inequalities in incident and prevalent
multimorbidity in England, 2004–19: a population-based, descriptive
study. *The Lancet Healthy Longevity*, 2(8), e489–e497.
[doi:10.1016/S2666-7568(21)00146-X](https://doi.org/10.1016/S2666-7568%2821%2900146-X)
