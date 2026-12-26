# Resolve a Field Name to Candidate Vocabulary Keys

Given a field name, finds all matching ICES Vocabulary keys across all
registered prefixes, ordered by preference: "TS" (Trawl Survey) \>
"bare" (unprefixed) \> "AC" (Acoustic). This ordering is
context-specific to DATRAS (trawl-survey data); callers in other domains
should build their own preference logic.

## Usage

``` r
op_vocab_resolve_key(field_name, types)
```

## Arguments

- field_name:

  Character scalar: the field name to resolve (e.g., "Sex", "Gear").

- types:

  Data frame: output of \[op_vocab_get_types()\], with at minimum
  columns \`stripped\`, \`prefix\`, and \`Key\`.

## Value

A list with elements:

- candidates:

  Character vector of matching ICES Vocabulary keys, in preference
  order. Empty if no matches.

- ambiguous:

  Logical: TRUE if the field matched under more than one prefix,
  indicating potential ambiguity in vocabulary interpretation.

## Details

Returns all candidates, not just the top preference, because some
registered code-types have zero usable codes in practice. Callers should
iterate through candidates to find one yielding actual codes.

The \`ambiguous\` flag is critical for QC and validation: it signals
when a field name matches multiple domains, highlighting where domain
knowledge is required to choose the correct vocabulary (or determine
that no vocabulary applies). Naive prefix-blind matching would lose this
signal and silently pool incompatible code lists.

## Examples

``` r
if (FALSE) { # \dontrun{
  types <- op_vocab_get_types()

  # PITFALL: DATRAS HL table Sex field matches under BOTH TS_ (trawl: 7 codes
  # including Berried/Neutral) and AC_ (acoustic: 4 simpler codes). Naive
  # prefix-blind matching would pool both, creating false codes. The ambiguous
  # flag alerts you to inspect further.
  op_vocab_resolve_key("Sex", types)
  # $candidates = c("TS_Sex", "AC_Sex")  [ordered by preference: TS first]
  # $ambiguous = TRUE  [field appears under multiple prefixes — CHECK THIS]

  # DATRAS: fields with unique prefixes are safer
  op_vocab_resolve_key("Gear", types)
  # $candidates = c("Gear")  [bare/unprefixed key only]
  # $ambiguous = FALSE

  # PITFALL: DATRAS HH Survey field (open list of acronyms) shares a name
  # with icesVocab Survey (ICES internal 3-digit codes like A1012). These
  # are completely unrelated vocabularies, but naive name-matching returns
  # the wrong codes. op_vocab_resolve_key returns both candidates; the caller
  # must use domain knowledge to pick the right one (or neither).
  op_vocab_resolve_key("Survey", types)
  # $candidates = c("TS_Survey", "AC_Survey")
  # $ambiguous = TRUE  [both exist but may not apply to this field]
} # }
```
