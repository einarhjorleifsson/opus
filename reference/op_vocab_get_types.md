# Get ICES Vocabulary Types with Prefix Metadata

Fetches the complete code-type list from the ICES Vocabulary service and
enriches it with prefix classification. ICES Vocabulary keys may be
prefixed with domain codes (e.g., "TS\_" for Trawl Survey, "AC\_" for
Acoustic) or bare (unprefixed).

## Usage

``` r
op_vocab_get_types()
```

## Value

A data frame with columns:

- Key:

  The full ICES Vocabulary key (e.g., "TS_Sex", "Gear")

- stripped:

  The key with any domain prefix removed

- prefix:

  Classification: "TS", "AC", or "bare" (unprefixed)

- Description:

  The key's description from ICES Vocabulary

- Guid:

  The code-type's ICES-assigned GUID. Unlike name-matching (always a
  guess – see \[op_vocab_resolve_key()\]), a GUID match is exact:
  confirmed 2026-08-17 against the DATRAS field-description
  spreadsheet's one Vocab-column entry (\`PreservationMethod\`), which
  cites this exact GUID and resolves to this exact key, unambiguously.
  Use \[op_vocab_resolve_guid()\] whenever an external source hands you
  one.

- Modified:

  Last-modified timestamp for the code-type, as reported by the service.

## Details

This function and its companions (\[op_vocab_resolve_key()\],
\[op_vocab_get_codes()\], \[op_vocab_first_usable()\]) provide a
foundation for working with ICES Vocabulary in DATRAS contexts. They
handle common pitfalls of vocabulary matching (prefix ambiguity, domain
mismatches, empty code-types) and enable both data-dict seeding and
downstream validation workflows (e.g., QC checks that submitted values
match their field's valid codes).

## Examples

``` r
if (FALSE) { # \dontrun{
  types <- op_vocab_get_types()
  head(types)

  # DATRAS example: HL (length) table uses Sex, Gear, and many other fields
  # with vocabularies. Get the full type list to examine all available
  # prefixes, domains, and which fields have code lists:
  str(types)  # Key, stripped, prefix, Description
} # }
```
