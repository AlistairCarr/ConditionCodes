# Cambridge Multimorbidity Score (CMS) condition codelist

A codelist of 20 long-term conditions included in the Cambridge
Multimorbidity Score (CMS), with phenotype names and HDRUK Phenotype
Library URLs for each condition. Use with
[`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
to download the associated diagnostic codes.

## Usage

``` r
CMS
```

## Format

A data frame with one row per phenotype containing:

- Condition_category:

  Character. The condition category name (e.g. `"Hypertension"`,
  `"Heart failure"`).

- Dx:

  Character. Short condition abbreviation used as a variable name suffix
  in
  [`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
  output (e.g. `"HTN"`, `"hf"`).

- Physical_mental:

  Character. Whether the condition is a physical (`"physical"`) or
  mental health (`"mental"`) condition. Used by
  `mm_type = "physical_mental"` in
  [`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md).

- Body_system:

  Character. The body system the condition belongs to (e.g.
  `"circulatory"`, `"respiratory"`). Used by `mm_type = "complex"` in
  [`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md).

- Phenotype_collection:

  Character. The phenotype collection (e.g. `"CALIBER"`).

- phenotype_name:

  Character. The phenotype name as listed in the HDRUK Phenotype
  Library.

- Code_list_source:

  Character. URL of the phenotype page on the HDRUK Phenotype Library.
  Used by
  [`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
  to download codes.

## Source

HDRUK Phenotype Library <https://phenotypes.healthdatagateway.org>

## Details

Phenotypes are sourced only using CALIBER phenotypes. The codelist can
be edited to include alternative phenotypes from the HDRUK Phenotype
Library. No CALIBER phenotypes were available for painful conditions or
chronic constipation. Body system categorisations follow Head et al.
(2021).

The following classification decisions were made:

- Dementia is classified as a **mental** health condition, though it
  could alternatively be considered neurological.

- Alcohol problems is classified as a **mental** health condition.

- Painful conditions is classified under the **neurological** body
  system, though a musculoskeletal classification could also be
  justified.

## References

Payne RA, Mendonca SC, Elliott MN, Saunders CL, Edwards DA, Marshall M,
Roland M (2020). Development and validation of the Cambridge
Multimorbidity Score. *CMAJ*, 192(5), E107–E114.
[doi:10.1503/cmaj.190757](https://doi.org/10.1503/cmaj.190757)

Denaxas S, Gonzalez-Izquierdo A, Direk K, et al. (2019). UK phenomics
platform for developing and validating electronic health record
phenotypes: CALIBER. *Journal of the American Medical Informatics
Association*, 26, 1545–1559.
[doi:10.1093/jamia/ocz105](https://doi.org/10.1093/jamia/ocz105)

Head A, Fleming K, Kypridemos C, Schofield P, Pearson-Stuttard J,
O'Flaherty M (2021). Inequalities in incident and prevalent
multimorbidity in England, 2004–19: a population-based, descriptive
study. *The Lancet Healthy Longevity*, 2(8), e489–e497.
[doi:10.1016/S2666-7568(21)00146-X](https://doi.org/10.1016/S2666-7568%2821%2900146-X)
