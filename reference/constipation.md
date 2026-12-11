# Constipation condition codelist

A codelist of constipation phenotypes with phenotype names and HDRUK
Phenotype Library URLs. Use with
[`fetch_codes`](https://alistaircarr.github.io/ConditionCodes/reference/fetch_codes.md)
to download the associated diagnostic codes.

## Usage

``` r
constipation
```

## Format

A data frame with one row per phenotype containing:

- Condition_category:

  Character. The condition category name.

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

No CALIBER phenotype exists for constipation, so alternative phenotypes
from the HDRUK Phenotype Library have been used instead. This codelist
could be included as part of a CMS condition codelist
([`CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md)).
