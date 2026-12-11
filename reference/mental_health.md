# Mental health condition codelist

A codelist of mental health conditions with phenotype names and HDRUK
Phenotype Library URLs. Includes both CALIBER and non-CALIBER
phenotypes. Use with
[`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
to download the associated diagnostic codes.

## Usage

``` r
mental_health
```

## Format

A data frame with one row per phenotype containing:

- Condition_category:

  Character. The condition category name (e.g. `"Depression"`,
  `"Anxiety disorders"`).

- Dx:

  Character. Short condition abbreviation used as a variable name suffix
  in
  [`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
  output.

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

Phenotypes are sourced from the CALIBER phenotype library where
available. Some conditions (e.g. those based on prescription data) use
non-CALIBER phenotypes from the HDRUK Phenotype Library. This codelist
can be used independently or combined with other codelists such as
[`CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md)
to define multimorbidity outcomes with
[`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md).
