# Export dictionary as fully-resolved JSON

Renders a data-dict.yaml as JSON with all references resolved: enum keys
expanded to their full definitions, descriptions populated, types
normalized.

## Usage

``` r
op_export_spec(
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

List: (valid = T/F, spec = parsed JSON, raw_output = JSON text,
exit_status, command)
