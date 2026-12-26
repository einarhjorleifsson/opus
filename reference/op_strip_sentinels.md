# Replace sentinels with NA, where they mean absence

Phase B of the conversion. Runs \*\*after\*\* \[op_rename_to_new()\] –
the registry and the dictionary are both keyed by current field names –
and \*\*before\*\* \[op_cast_to_spec()\], because a \`Date\` column
cannot hold \`-9\`.

## Usage

``` r
op_strip_sentinels(df, table, sentinel = NULL, quiet = TRUE)
```

## Arguments

- df:

  Data frame carrying current field names.

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`.

- sentinel:

  The sentinel value, as a string. Defaults to the registry's global
  value.

- quiet:

  Logical; if \`FALSE\`, report what was stripped and kept.

## Value

\`df\` with absence-meaning sentinels replaced by \`NA\`. Columns
resolved to \`keep\` are untouched.

## See also

\[op_sentinel_policy()\] for why each column is treated as it is.

## Examples

``` r
if (FALSE) { # \dontrun{
  df <- op_strip_sentinels(df, "HH")
} # }
```
