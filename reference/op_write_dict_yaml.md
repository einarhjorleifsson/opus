# Write a parsed dictionary to YAML with opus's canonical post-processing

Wraps \[yaml::write_yaml()\] with the two text-level post-processors
opus's spec pipeline applies to every dictionary it writes:

## Usage

``` r
op_write_dict_yaml(dict, path)
```

## Arguments

- dict:

  List: parsed data-dict dictionary (as from \[yaml::read_yaml()\] or
  built in R).

- path:

  Character scalar: file path to write.

## Value

\`path\`, invisibly.

## Details

1\. \`description:\`/\`details:\` scalars are converted to folded
(\`\>-\`) block style, matching data-dict's own canonical examples.
\`write_yaml()\` has no option for this – it emits plain or
single-quoted style depending on content, never \`\>\` – so this
rewrites the already-written file's raw text. Safe because a line break
inside a folded scalar collapses to one space when parsed, exactly as it
does in the plain/quoted styles it replaces: only delimiters and \`”\`
un-escaping change, never the parsed value (verified via a full
parsed-value round-trip comparison, 2026-08-18). \`\>-\` (strip
chomping), not bare \`\>\`, because bare \`\>\` keeps one trailing
newline the original value never had. 2. Number-looking \`examples\` on
\`string\` columns are single-quoted (\`'74E9'\`), which the data-dict
spec requires (S12: a string example that reads as a number counts only
if quoted) but \`write_yaml()\` does not preserve. Only \`string\`
columns are touched – \`number(id)\` examples stay unquoted numbers.

Both are verbatim extractions of what
\`data-raw/spec/spec_02_curate_dict.R\` and
\`spec_03_translate_new_names.R\` used to each carry inline; they exist
here once so every dictionary the pipeline writes gets identical
treatment (Working Principle 7b).

## Examples

``` r
if (FALSE) { # \dontrun{
  op_write_dict_yaml(dict, "inst/DATRAS-imbus.yaml")
} # }
```
