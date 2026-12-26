# Run full validation suite

Convenience wrapper: run spec check + meta + data validation in
sequence.

## Usage

``` r
op_validate_full(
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

List: (spec_valid, meta_valid, data_valid, spec_output, meta_result,
data_result)
