# Count sentinel values per column in a parquet file

The evidence sweep behind every strip/keep decision, and the regression
check after a rebuild: a column must either lose all its sentinels (and
gain exactly that many nulls) or keep every one of them. Anything in
between is a bug.

## Usage

``` r
op_sentinel_audit(path, table, sentinel = NULL)
```

## Arguments

- path:

  Path or URL to a parquet file.

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`; used to
  attach each column's resolved policy.

- sentinel:

  The sentinel value, as a string. Defaults to the registry's global
  value.

## Value

Data frame, one row per column that contains the sentinel: \`field\`,
\`n\` (sentinel count), \`n_rows\`, \`pct\`, \`n_null\`, \`action\`,
\`label\`. Sorted by \`pct\` descending.

## Examples

``` r
if (FALSE) { # \dontrun{
  op_sentinel_audit(".datras/to_https/HH.parquet", "HH")
} # }
```
