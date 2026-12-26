# Extract legacy field name from column details

Parses the "Legacy field name:" prefix from a column's details field to
extract the old ICES field name. Used for backward compatibility and
cross-referencing with ICES's own field-list metadata (fetched directly
via \[op_datras_field_list()\], not the icesDatras package).

## Usage

``` r
op_legacy_field_name(details)
```

## Arguments

- details:

  Character string from a column's \`details\` field in data-dict.yaml

## Value

Character: legacy field name, or \`NA_character\_\` if not found

## Details

Format: The legacy name is stored as a fixed-prefix line in the details
field: \`Legacy field name: {OldName} (verified via
op_datras_field_list()).\`

This approach: - Complies with data-dict v0.1.0 spec (details is
free-text) - Is human-readable AND machine-readable (regex extraction) -
Survives YAML round-trips (write_yaml → read_yaml) - Requires no
non-standard YAML keys

The published vocabularies article explains why the legacy name matters.

## Examples

``` r
if (FALSE) { # \dontrun{
  # Typical usage: extract from parsed YAML
  details <- "Legacy field name: SweepLngt (verified via op_datras_field_list())..."
  op_legacy_field_name(details)
  # Returns "SweepLngt"
} # }
```
