# Cast a parsed DATRAS table to its WSDL-declared physical types

Phase A of the conversion. Every column with a WSDL type is explicitly
cast – including string columns, whose absence from the old
implementation is what allowed per-file type drift (a column could be
int32 in files where every row happened to be \`"-9"\` and string in
files with a real value).

## Usage

``` r
op_cast_wsdl_types(df, table)
```

## Arguments

- df:

  Data frame: one parsed DATRAS table, columns still character.

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`.

## Value

\`df\` with every WSDL-typed column cast. Columns with no WSDL entry are
left untouched rather than guessed at.

## Details

\*\*Sentinel values are preserved exactly.\*\* \`"-9"\` in an int column
becomes the integer \`-9\`, never \`NA\`. Deciding which sentinels mean
"missing" is \[op_strip_sentinels()\]'s job, per field and on recorded
evidence.

The WSDL is authoritative except for the small documented override list
returned by \[op_wsdl_type_overrides()\].

## See also

\[op_strip_sentinels()\] (Phase B), \[op_cast_to_spec()\] (Phase C).

## Examples

``` r
if (FALSE) { # \dontrun{
  df <- op_cast_wsdl_types(df, "HL")
} # }
```
