# Fetch (and cache) the legacy -\> current crosswalk for one table

\[op_datras_rename_crosswalk()\] performs several live ICES requests, so
the per-file conversion loop must not call it directly.

## Usage

``` r
.rename_crosswalk(table)
```

## Arguments

- table:

  Character scalar: \`"HH"\`, \`"HL"\`, \`"CA"\` or \`"LT"\`.

## Value

Data frame: \`RecordHeader\`, \`old_name\`, \`new_name\`.

## Details

\*\*The crosswalk is always built over all four Tier 1 tables and then
subset\*\*, never requested for one table alone. This is not an
optimisation – it is required for correctness.
\[op_datras_field_list()\]'s tier-2 rule resolves a rename by borrowing
a \`confirmed\` mapping for the same legacy name from \*another\* table,
and LT depends on it heavily: ICES's metadata service does not document
\`Ship\`/\`StNo\`/\`HaulNo\` (and 34 more) as renamed for LT, even
though it documents them correctly for HH/HL/CA. Asking for \`"LT"\` on
its own leaves nothing to borrow from, so those 37 fields silently fall
to \`no_evidence\` and keep their legacy names – a rename that quietly
does almost nothing.
