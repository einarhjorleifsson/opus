# Realise the semantic types the wire format cannot express

Phase C of the conversion. The data dictionary's types are \*measurement
scales\*, deliberately coarser than storage – \`number\` covers
"integers or floating-point", so the dictionary neither can nor should
decide int-vs-double or storage width. Those come from the WSDL in
\[op_cast_wsdl_types()\].

## Usage

``` r
op_cast_to_spec(df, table)
```

## Arguments

- df:

  Data frame, already through \[op_cast_wsdl_types()\],
  \[op_rename_to_new()\] and \[op_strip_sentinels()\].

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`.

## Value

\`df\` with \`date\`/\`datetime\` columns converted.

## Details

This function therefore converts \*\*only\*\* the types where the
dictionary says something the wire genuinely cannot: \`date\` and
\`datetime\`. Widening it to act on \`number(\*)\` would re-introduce
exactly the parquet-vs-XML type divergence this pipeline exists to
remove.

DATRAS dates arrive as \`YYYYMMDD\`. \*\*Any value that fails to parse
is an error, not an \`NA\`\*\* – that guard is the whole point:
converting a date column while sentinels are still present is how the
previously-published archive silently lost 1,050,496 \`-9\` values. Run
\[op_strip_sentinels()\] first.

## See also

\[op_cast_wsdl_types()\] (Phase A), \[op_strip_sentinels()\] (Phase B).

## Examples

``` r
if (FALSE) { # \dontrun{
  df <- op_cast_to_spec(df, "HL")
} # }
```
