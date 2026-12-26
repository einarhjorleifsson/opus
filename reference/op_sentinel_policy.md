# Resolve, per column, whether a sentinel means absence

Applies the registry's documented resolution order to every column of a
table: an explicit \`keep\` entry wins; otherwise an \`enum\` whose
\`values:\` map documents the sentinel is kept unless its label means
absence; otherwise the sentinel is stripped.

## Usage

``` r
op_sentinel_policy(table, sentinel = NULL)
```

## Arguments

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`.

- sentinel:

  The sentinel value, as a string. Defaults to the registry's global
  value.

## Value

Data frame, one row per column: \`table\`, \`field\`, \`type\`,
\`action\` (\`"strip"\` or \`"keep"\`), \`label\` (the documented label,
or \`NA\`), \`why\`.

## Details

ICES overloads \`-9\`: of the 29 Tier 1 enum fields that document it, 24
label it as absence ("Not known", "Not available", ...) and 5 as a real
answer ("No ticklers are allowed", "No plus group", "Invalid hauls"). So
presence in the vocabulary decides nothing and the label decides
everything. An unrecognised label resolves to \`keep\`, never to
\`strip\` – silently destroying a documented code is the one failure
this whole mechanism exists to prevent.

This policy covers the \`-9\` route to \`NA\`, which is not the only
one. LT also returns an \*\*empty XML element\*\* for an absent value,
where HH, CA and HL always send \`-9\` (known-issues registry:
\`absent_value_encoding_inconsistency\`). An empty element becomes
\`NA\` during parsing, before any of this runs, so for LT's \`EEZ\`,
\`LTREF\`, \`MSFDArea\`, \`NMArea\`, \`OSPARArea\` and \`PARAM\` the
\`strip\` action declared here never fires – there is no \`-9\` left to
strip. \`GearEx\` uses both encodings in LT, so only part of its absence
is handled here. The published archive is unaffected either way: both
routes end at \`NA\`, and LT's null counts equal empty + \`-9\` exactly.
Reading this table as the complete account of how a column acquires
\`NA\` would be wrong for LT.

## See also

\[op_strip_sentinels()\] applies this; \[op_sentinel_audit()\] measures
it against real data.

## Examples

``` r
p <- op_sentinel_policy("HH")
p[p$action == "keep", c("field", "label")]
#>       field                   label
#> 29 DataType           Invalid hauls
#> 32  Tickler No ticklers are allowed
```
