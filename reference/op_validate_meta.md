# Validate dataset metadata against dictionary

Check that column names and types in the parquet file match the
dictionary.

## Usage

``` r
op_validate_meta(
  data_path,
  table,
  dict_path = "inst/DATRAS-imbus.yaml",
  cli_bin = .op_cli()
)
```

## Arguments

- data_path:

  Path to parquet file

- table:

  Table name to validate

- dict_path:

  Path to dictionary YAML

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (valid = T/F, exit_status, result = JSON, raw_output, stderr)
