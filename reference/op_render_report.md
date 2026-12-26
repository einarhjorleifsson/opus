# Validate a table and render the report as a self-contained HTML page

Runs exactly the checks
[`op_validate_data`](https://einarhjorleifsson.github.io/opus/reference/op_validate_data.md)
runs, and writes the run's report as one HTML file that works opened
straight from disk. Wrapper around data-dict CLI's \`render-report\`,
which arrived 2026-09-08 (tidyverse/data-dict#245) when \`render\` was
split into \`render-spec\` and this.

## Usage

``` r
op_render_report(
  data_path,
  table,
  dict_path = "inst/DATRAS-imbus.yaml",
  output = NULL,
  cli_bin = .op_cli()
)
```

## Arguments

- data_path:

  Path to the parquet file to validate.

- table:

  Table name as declared in the dictionary, e.g. \`"HH"\`.

- dict_path:

  Path to data-dict.yaml or a directory containing one.

- output:

  Where to write the page. \`NULL\` (default) writes to a temporary file
  and opens it in a browser.

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

A list with \`data_valid\` (did the data pass), \`rendered\` (was a page
written), \`exit_status\`, \`output_path\`, \`raw_output\` and the
\`command\` actually run.

## Details

**Why this is more than a rendering of
[`op_validate_data()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_data.md).**
The report names the rows that failed, and it names them by the
dictionary's declared primary key rather than by row offset. For HH that
key is \`Survey\`, \`Year\`, \`Quarter\`, \`Country\`, \`Platform\`,
\`Gear\`, \`StationName\`, \`HaulNumber\` – the same eight fields, in
the same order, that obus pastes into its \`.id\`. So a failing row can
be joined straight onto obus's published tables with no adapter:

“\` \# keys the report emitted for HH's ThermoCline failures ids \<-
c("BITS:2022:4:PL:67BC:TVL:25010:7", "BITS:2022:4:PL:67BC:TVL:25011:8")
obus::dr_con("HH") \|\> dplyr::filter(.id “\`

Verified 2026-09-09: both resolve, and both carry the lower-case
\`ThermoCline\` value the dictionary's own \`details\` records as a
submitter case slip – on hauls HH marks \`HaulValidity == "V"\`, so a
validity filter does not remove them. The dictionary says how many such
rows exist; this says which.

**Exit status 1 is the normal case, not a failure.** It means the data
has problems, which is why one usually runs this at all, and the page is
still written. A run that could not be started writes nothing. That is
why the return value has no \`valid\` field: \`data_valid\` is the
data's verdict and \`rendered\` is this function's, and collapsing the
two into one \`valid\` is exactly the conflation that made these
wrappers hard to read.

The CLI's \`–live\` mode is deliberately not exposed. It serves the page
and blocks until interrupted, which does not fit a function that returns
a value; run it from a shell when you want it.

## See also

[`op_validate_data`](https://einarhjorleifsson.github.io/opus/reference/op_validate_data.md)
for the same checks as data,
[`op_validation_problems`](https://einarhjorleifsson.github.io/opus/reference/op_validation_problems.md)
to flatten them, and
[`op_render_spec`](https://einarhjorleifsson.github.io/opus/reference/op_render_spec.md)
to render the dictionary instead.

## Examples

``` r
if (FALSE) { # \dontrun{
  op_render_report(".datras/to_https/raw/HH.parquet", "HH")
} # }
```
