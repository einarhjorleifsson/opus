# Validate opus specs against real DATRAS data

Thin R wrappers around the data-dict CLI for building and validating
opus YAML dictionaries. Use these in the development loop: (1) curate
YAML, (2) inspect real data, (3) validate, (4) refine YAML.

## Usage

``` r
op_validate_spec(
  dict_path = "inst/DATRAS-imbus.yaml",
  json = FALSE,
  cli_bin = .op_cli()
)
```

## Arguments

- dict_path:

  Path to YAML dictionary (default: inst/DATRAS-imbus.yaml)

- json:

  Logical: also request the structured JSON report (steps + problems +
  run info), parsed into \`\$report\`? (default: FALSE, plain-text
  \`\$output\` only, for backward compatibility). \`validate-spec
  –json\` is a newer CLI capability (not available when this function
  was first written); \`op_validate_meta()\`/\`op_validate_data()\` have
  exposed the equivalent structured report via their own \`\$result\`
  all along.

- cli_bin:

  Path to the data-dict CLI binary. Defaults to the first of
  `$OPUS_DATA_DICT`, `data-dict` on `$PATH`, or a local release build;
  an explicit value is never overridden.

## Value

List: (valid = TRUE/FALSE, exit_status, output = plain-text lines,
report = parsed JSON report when json=TRUE (NULL otherwise), command)

## Details

\*\*Note\*\*: \`op_describe_parquet()\` and \`op_draft_from_parquet()\`
require the \`describe-command\` and \`draft-command\` branches of
data-dict to be merged and built. They will error gracefully if
unavailable.

These are development tools, not shipped API. Check YAML dictionary
conformance to data-dict.yaml spec
