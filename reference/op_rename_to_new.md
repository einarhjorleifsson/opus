# Rename a DATRAS table from ICES's legacy names to opus's current names

Applies the ICES-derived, cross-verified crosswalk from
\[op_datras_rename_crosswalk()\]. Run \*\*after\*\*
\[op_cast_wsdl_types()\]: the WSDL type map is keyed by each operation's
own field names, which are the legacy ones for HH, CA and LT, so
renaming first would break the type lookup.

## Usage

``` r
op_rename_to_new(df, table, strict = TRUE)
```

## Arguments

- df:

  Data frame carrying ICES's legacy (on-the-wire) column names.

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`.

- strict:

  Logical. If \`TRUE\` (default), every crosswalk column must be present
  in \`df\` and vice versa. Set \`FALSE\` to allow \`df\` to be missing
  some crosswalk columns (an unknown column in \`df\` is always an
  error, since that means the crosswalk is stale).

## Value

\`df\` with current column names.

## Details

Before renaming, the incoming columns are checked against the crosswalk.
That check is not decoration – it is the ground-truth assertion that
used to live in \`data-raw/archive_06_split_legacy_new.R\`, and it is
what would catch a crosswalk that has drifted from what ICES actually
serves.

## See also

\[op_datras_rename_crosswalk()\], \[op_datras_operations()\] to check
whether ICES has retired the need for this step.

## Examples

``` r
if (FALSE) { # \dontrun{
  df <- op_cast_wsdl_types(df, "HL")
  df <- op_rename_to_new(df, "HL")
} # }
```
