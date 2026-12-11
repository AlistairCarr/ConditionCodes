# Cardiometabolic condition codelist

A codelist of cardiometabolic conditions with phenotype names and HDRUK
Phenotype Library URLs. Use with
[`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
to download the associated diagnostic codes.

## Usage

``` r
cardiometabolic
```

## Format

A data frame with one row per phenotype containing:

- Condition_category:

  Character. The condition category name (e.g. `"Hypertension"`,
  `"Diabetes"`, `"Heart failure"`).

- Dx:

  Character. Short condition abbreviation used as a variable name suffix
  in
  [`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
  output (e.g. `"HTN"`, `"DM"`).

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

Phenotypes are sourced from a mixture of CALIBER and non-CALIBER
phenotypes. The CALIBER phenotypes included are a subset of the CMS
codelist
([`CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md)).
It can be used independently with
[`measure_outcome`](https://alistaircarr.github.io/ConditionCodes/reference/measure_outcome.md)
to define cardiometabolic multimorbidity outcomes.
