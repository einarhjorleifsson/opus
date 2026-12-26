# Flag rows with violations against dictionary constraints

Adds a \`.flag\` column to parquet data, marking EVERY row that violates
\`required\`/\`enum\`/\`range\` constraints for a given table.

## Usage

``` r
op_flag_violations(data_path, table, dict_path = "inst/DATRAS-imbus.yaml")
```

## Arguments

- data_path:

  Path to parquet file

- table:

  Table name to check

- dict_path:

  Path to dictionary YAML

## Value

Data frame with \`.flag\` column. Value is NA for valid rows, or
violation codes in format "ColumnName:ViolationCode" for violations. For
example: "HaulNumber:D01_required", "Year:D04_range", or
"HaulNumber:D01_required;Year:D04_range" for multiple violations.
Violations are separated by semicolons.

## Details

The data-dict CLI's own JSON report (see \`op_validate_data()\`'s
\`\$result\`, or \`op_validate_spec(json = TRUE)\`'s \`\$report\`) now
covers this ground too – and more check kinds (D01/D02/D04/D05/D07) –
but each report \`problem\` caps its listed \`rows\`/\`values\` at the
first 5 (see \`site/report.md#counting-and-capping\` in the data-dict
repo; there is no CLI flag to raise this), by design, so a production
pipeline's report doesn't balloon on a wholly-broken column. This
function exists specifically for the case the capped report can't serve:
marking every single violating row (not just a sample) so they can all
be filtered or inspected downstream. Prefer the CLI's own report for
anything that only needs a count and a sample; keep using this for
exhaustive, uncapped row-level marking.
