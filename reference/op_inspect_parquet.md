# Inspect parquet file schema

See what data-dict CLI sees in a parquet file. Uses \`describe –json\`
to profile the file and extract schema information.

## Usage

``` r
op_inspect_parquet(parquet_path, cli_bin = .op_cli())
```

## Arguments

- parquet_path:

  Path to parquet file

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (valid = T/F, columns = data.frame with name/type/parquet_type,
raw_output = JSON text, command)

## Details

\*\*Note\*\*: Prior to data-dict v0.0.3 (2026-08-04), this used \`types
parquet\`. It now uses \`describe –json\` since \`types parquet\` was
removed.
