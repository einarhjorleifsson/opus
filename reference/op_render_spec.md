# Render a data dictionary as a self-contained HTML page

Thin wrapper around data-dict CLI's \`render-spec\` command: one HTML
file with a relationship diagram, a searchable index of tables and
columns, and the glossary. Profiles each table's \`source\` data (row
counts, histograms, missing values) when present.

## Usage

``` r
op_render_spec(
  dict_path = "inst/DATRAS-imbus.yaml",
  output = NULL,
  data_dir = NULL,
  diagram = TRUE,
  cli_bin = .op_cli()
)
```

## Arguments

- dict_path:

  Path to data-dict.yaml or directory containing one (default:
  \`"inst/DATRAS-imbus.yaml"\`)

- output:

  Path to write the HTML page. Default \`NULL\` writes to a tempfile and
  opens it in the browser; pass a path to keep a copy instead.

- data_dir:

  Optional directory holding \`TABLE.parquet\` files (e.g. \`.datras/\`)
  to profile against instead of \`dict_path\`'s own declared
  \`source:\`. A table whose name has no matching file in \`data_dir\`
  keeps its original declared source unchanged. Implemented as a text
  substitution on a temp copy of the YAML (not a \`yaml::read_yaml()\` /
  \`write_yaml()\` round-trip), deliberately – see
  \`data-raw/spec/spec_03_translate_new_names.R\`'s own comment on
  \`rewrap_singleton_arrays()\` for the round-trip bug that mechanism
  would otherwise risk reintroducing.

- diagram:

  Draw the relationship diagram at the top of the page (default
  \`TRUE\`); \`FALSE\` passes the CLI's \`–no-diagram\`. The joins the
  diagram draws still show in the index – each column keeps its join
  markers and each table its related-table chips – so only the picture
  goes. \`–no-diagram\` is not in data-dict's own releases (0.0.3): with
  a binary that lacks it, \`FALSE\` fails and the default works.

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (valid = T/F, exit_status, output_path, raw_output, command)

## Details

Nothing rendered by this function is shipped or committed – opus's own
documentation-architecture decision (2026-08-16) is to keep \`render\`
an on-demand tool, not a checked-in artifact, matching the same "ship
the YAML, not a rendered copy" philosophy the hand-rolled Quarto
generator it replaced already had. \`dict_path\`'s own declared
\`source:\` fields point at the small, shippable \`inst/\*.parquet\`
samples; pass \`data_dir\` (e.g. \`"~/R/Pakkar/opus/.datras"\`) to
profile against the full real archive instead – that archive is local
and gitignored, so a page built from it can only ever be a point-in-time
export you generate and share yourself, never something the repo keeps
in sync.
