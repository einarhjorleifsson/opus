# Fetch and parse a JSON array from the ICES Vocabulary service

Fetch and parse a JSON array from the ICES Vocabulary service

## Usage

``` r
.ices_vocab_get(path)
```

## Arguments

- path:

  Character scalar: path appended to the base URL (e.g. "CodeType" or
  "Code/TS_Sex").

## Value

A data frame (one row per JSON array element), or a zero-row data frame
if the service returns an empty array or the request fails.
