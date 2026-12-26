# Translate a parsed DATRAS dictionary from legacy to current field names

A pure rename of a parsed data-dict dictionary (an R list, as from
\[yaml::read_yaml()\]): every
type/units/range/examples/constraints/label value carries over
unchanged; only column \`name\`s differ. Also:

## Usage

``` r
op_translate_dict_names(dict, crosswalk = op_datras_rename_crosswalk())
```

## Arguments

- dict:

  List: parsed dictionary keyed by legacy (ICES on-the-wire) field
  names.

- crosswalk:

  Data frame from \[op_datras_rename_crosswalk()\]; injectable so a
  caller translating several dictionaries resolves it once.

## Value

The same dictionary, keyed by current names.

## Details

\* translates column references inside \`relationships\` joins and
\`conflicts\`, table \`definitions\` expressions, and any \`assert\`
constraint expressions (column- and table-level); \* stamps each
column's \`details\` with \`Legacy field name: old.\`, so the renamed
dictionary stays self-contained for both naming schemes –
\[op_legacy_field_name()\] reads the stamp back, and \[op_field_spec()\]
depends on it.

The rename map is \[op_datras_rename_crosswalk()\], ground-truthed
against the dictionary's real columns first: every column must resolve
to exactly one new name, and the crosswalk must not carry names the
dictionary lacks – a mismatch fails loudly rather than silently renaming
only some columns. This is the ONLY step in opus's spec pipeline that
introduces new names; seeding and curation are keyed by legacy names
throughout.

## Examples

``` r
if (FALSE) { # \dontrun{
  legacy <- yaml::read_yaml("data-raw/seed/DATRAS-curated-legacy.yaml")
  current <- op_translate_dict_names(legacy)
} # }
```
