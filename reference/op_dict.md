# The data dictionary, one row per column

Carries three type views per column, deliberately: \`type\` is opus's
curated semantic type, \`parquet_type\`/\`logical_type\` are what is
physically stored, and \`r_type\` is what a reader gets back. They are
allowed to disagree – making that divergence visible is the point.

## Usage

``` r
op_dict(table, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- path:

  Archive root; see \[op_archive()\].

## Value

A data frame with one row per column of the table.

## Examples

``` r
if (FALSE) { # \dontrun{
op_dict("HH")[, c("name", "legacy_name", "type", "r_type")]
} # }
```
