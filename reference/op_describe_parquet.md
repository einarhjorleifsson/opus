# Describe columns of a parquet file

Profiles a parquet file and summarizes each column: type, distinct/null
counts, histograms (numeric/temporal), or most common values
(string/boolean).

## Usage

``` r
op_describe_parquet(
  parquet_path,
  column = NULL,
  json = FALSE,
  cli_bin = .op_cli()
)
```

## Arguments

- parquet_path:

  Path to parquet file

- column:

  Optional: summarize only this column (default: all)

- json:

  Logical: return JSON output? (default: FALSE returns formatted text)

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (available = T/F, output = text/JSON, raw_output = lines,
exit_status)

## Details

Requires \`describe-command\` branch of data-dict to be built. Call
\`op_describe_parquet()\` to check availability.
