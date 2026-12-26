# Draft a data-dict.yaml from parquet files

Generates a skeleton \`data-dict.yaml\` by profiling one or more parquet
files. Creates one table per input file, with inferred types, observed
ranges/examples, and \`# TODO:\` markers for human decisions.

## Usage

``` r
op_draft_from_parquet(
  parquet_paths,
  output = "./data-dict.yaml",
  cli_bin = .op_cli()
)
```

## Arguments

- parquet_paths:

  Character vector: paths to parquet files to describe

- output:

  Path to write output YAML (default: \`"./data-dict.yaml"\`) Use
  \`"-"\` for stdout.

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (available = T/F, exit_status, output_path, skipped = files
already in dict, created = new tables, raw_output, stderr)

## Details

Requires \`draft-command\` branch of data-dict to be built. The output
file always passes \`validate-spec\`, so you can refine it
incrementally.
