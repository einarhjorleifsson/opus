# Export dictionary with per-column data profiles

Renders a data-dict.yaml as JSON with per-column profiles: statistics,
distinct counts, value distributions, and example values for each
column.

## Usage

``` r
op_export_data(
  dict_path = "inst/DATRAS-imbus.yaml",
  pretty = FALSE,
  cli_bin = .op_cli()
)
```

## Arguments

- dict_path:

  Path to data-dict.yaml or directory containing one (default:
  \`"inst/DATRAS-imbus.yaml"\`)

- pretty:

  Logical: pretty-print JSON? (default: FALSE for compact output)

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (valid = T/F, data = parsed JSON, raw_output = JSON text,
exit_status, command)
