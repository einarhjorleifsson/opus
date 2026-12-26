# Build a combined old-name / new-name / type spec from opus's shipped dictionary

Reads \`inst/DATRAS-imbus.yaml\` (opus's curated, archive-grounded
dictionary, keyed by current field names) and pairs each column with its
legacy (ICES on-the-wire) name, which \[op_translate_dict_names()\]
stamps into the column's \`details\` as \`Legacy field name: old.\` at
build time. Reads only the one YAML file opus ships – no live ICES
web-service calls, no second dictionary file – so it's cheap enough to
call on every use.

## Usage

``` r
op_field_spec(table_name = NULL)
```

## Arguments

- table_name:

  Character scalar: restrict to one RecordHeader (\`"HH"\`, \`"HL"\`,
  \`"CA"\`, \`"LT"\`). \`NULL\` (default) returns all four.

## Value

Data frame: \`RecordHeader\`, \`old_name\` (ICES's legacy, on-the-wire
name), \`new_name\` (opus's current curated name), \`type\` (the raw
data-dict spec vocabulary string – \`"string"\`, \`"enum"\`,
\`"number(id)"\`, \`"number(ordinal)"\`, \`"number(quantity)"\`, ... –
unmodified; mapping this to an R storage type is left to the caller,
consistent with opus shipping metadata rather than performing data
transformation itself).

## Examples

``` r
if (FALSE) { # \dontrun{
  opus::op_field_spec("CA")
} # }
```
