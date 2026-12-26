# Resolve an ICES Vocabulary GUID to Its Key – an Exact Match, Not a Guess

Companion to \[op_vocab_resolve_key()\], for the rarer case where an
external source (e.g. the DATRAS field-description spreadsheet's
\`Vocab\` column, when populated) hands you a code-type GUID directly
instead of a name to guess from. Unlike every other
vocabulary-resolution path in this package, a GUID match is exact and
ICES-declared – confirmed 2026-08-17: the spreadsheet's one such entry
(\`PreservationMethod\`) resolves to exactly one code-type, with a
matching key.

## Usage

``` r
op_vocab_resolve_guid(guid, types)
```

## Arguments

- guid:

  Character scalar: the GUID to resolve (with or without a surrounding
  \`codetypeguid=\` URL – extracted automatically).

- types:

  Data frame: output of \[op_vocab_get_types()\], with at minimum a
  \`Guid\` column.

## Value

Character scalar: the matching \`Key\`, or \`NA_character\_\` if the
GUID doesn't match any registered code-type.

## Examples

``` r
if (FALSE) { # \dontrun{
  types <- op_vocab_get_types()
  op_vocab_resolve_guid("2f5a5876-c572-42bc-9348-3526ce413c59", types)
  # "PreservationMethod" -- an exact match, not a name-based guess
} # }
```
