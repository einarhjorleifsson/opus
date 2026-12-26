# Build a rename-ready legacy -\> new name crosswalk for one or more tables

Thin wrapper around \[op_datras_field_list()\] for callers that need a
clean, collision-free 1:1 \`old_name\` -\> \`new_name\` map to actually
rename columns with (\`data-raw/spec/spec_03_translate_new_names.R\`,
\`data-raw/archive_06_split_legacy_new.R\`) – as opposed to
\[op_datras_field_list()\]'s own broader, diagnostic purpose (reporting
every candidate rename along with its confidence tier, for auditing).

## Usage

``` r
op_datras_rename_crosswalk(tables = c("HH", "HL", "CA", "LT"))
```

## Arguments

- tables:

  Character vector: which RecordHeaders to resolve (default opus's Tier
  1 scope).

## Value

Data frame: RecordHeader, old_name, new_name – exactly one row per real
column, safe to use directly as a rename map (no table's new_name values
collide with each other).

## Details

Applies one documented, opus-side correction on top of
\[op_datras_field_list()\]'s raw output: LT's real \`Depth\` column is
cross-table-inferred to rename to \`BottomDepth\` (HH's own confirmed
rename for the same old name), but LT genuinely has its own separate,
real \`BottomDepth\` column too – byte-for-byte duplicate values, but
two distinct fields (ICES-side redundancy, not a naming variant; see
\`data-raw/ICES_ISSUE_REPORT.md\`, Issue 6). Renaming \`Depth\` -\>
\`BottomDepth\` here would collide two real LT columns into one name.
Left unrenamed (\`old_name == new_name == "Depth"\`) instead.
