# Build field name mapping from data-dict YAML

Extracts legacy → new field name mappings for all columns in a parsed
data-dict YAML. Useful for building equivalence tables, validating
coverage, or generating documentation.

## Usage

``` r
op_field_name_map(dict, table_name = NULL)
```

## Arguments

- dict:

  List: parsed DATRAS-imbus.yaml (from \`yaml::read_yaml()\`)

- table_name:

  Character: optional filter to one table (HH, HL, CA, LT)

## Value

Data frame with columns:

- RecordHeader:

  Table name (HH, HL, CA, LT)

- new_name:

  Current field name (from YAML column \`name\`)

- old_name:

  Legacy field name (extracted from \`details\`), or NA

- has_legacy:

  Logical: TRUE if a legacy name was found

## Details

Iterates over all tables and columns, extracts legacy names via
\`op_legacy_field_name()\`, and returns as a flat data frame for easier
analysis/reporting.

## Examples

``` r
if (FALSE) { # \dontrun{
  dict <- yaml::read_yaml("inst/DATRAS-imbus.yaml")
  mapping <- op_field_name_map(dict)

  # All HH table field renames
  hh_map <- op_field_name_map(dict, table_name = "HH")

  # Count coverage
  sum(hh_map$has_legacy)  # How many HH fields have legacy name documented?
} # }
```
