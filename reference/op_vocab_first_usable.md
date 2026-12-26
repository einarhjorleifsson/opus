# Find the First Vocabulary Key with Usable Codes

Combines \[op_vocab_resolve_key()\], \[op_vocab_get_codes()\], and
fallthrough logic to locate the first candidate key that yields at least
one usable code. Tries candidates in preference order until finding one
with codes; returns an NA key with empty codes if none do.

## Usage

``` r
op_vocab_first_usable(field_name, types)
```

## Arguments

- field_name:

  Character scalar: the field name to look up.

- types:

  Data frame: output of \[op_vocab_get_types()\].

## Value

A list with elements:

- key:

  The ICES Vocabulary key that succeeded, or NA_character\_ if none had
  usable codes.

- codes:

  A data frame with columns \`Key\` and \`Description\`, containing the
  actual codes. Empty if no key succeeded.

- ambiguous:

  Logical: TRUE if the field name matched under more than one prefix.

## Details

This is the primary entry point for vocabulary lookup: call this when
you need codes for a field without already knowing the exact ICES
Vocabulary key. It automates the fallthrough logic (e.g., TS_Sex →
AC_Sex if TS has no codes), but still surfaces ambiguity flags for QC.
Use in seeding workflows (to populate data-dict enums) and validation
workflows (to build field-level code validators).

## Examples

``` r
if (FALSE) { # \dontrun{
  types <- op_vocab_get_types()

  # DATRAS seeding workflow: for HL table, find usable codes for Sex field.
  # Tries TS_Sex first (trawl survey context); returns it because it has codes
  sex_vocab <- op_vocab_first_usable("Sex", types)
  sex_vocab$key        # "TS_Sex"
  sex_vocab$ambiguous  # TRUE (also has AC_Sex) — check for domain conflicts
  nrow(sex_vocab$codes)  # 7 codes total

  # PITFALL: DATRAS LT (litter) PARAM field has codes like A2, A3, A5 in
  # real data, but they DON'T appear in icesVocab's PARAM list (which has
  # 1,938 official codes like 'LT-TOT'). This returns a valid vocabulary
  # match, but it's incomplete/wrong for real submissions. The function
  # can't detect this mismatch; it's a known discrepancy for DATRAS QC.
  param_vocab <- op_vocab_first_usable("PARAM", types)
  "A2" %in% param_vocab$codes$Key  # FALSE — real value missing from vocab

  # DATRAS: field with many codes (StatRec has 200+); first_usable still finds
  # it, but callers typically exclude fields with >20 codes from enum lists
  statrec_vocab <- op_vocab_first_usable("StatRec", types)
  statrec_vocab$key   # a valid key with >20 codes
  nrow(statrec_vocab$codes)  # 200+; filtered out for practical enums

  # PITFALL: DATRAS HH Survey field (open list of survey acronyms) has a name
  # collision with icesVocab Survey (internal ICES codes). This returns codes,
  # but they're completely wrong for the field. Prefix ordering (TS_ preferred)
  # doesn't help here—the problem is semantic, not syntactic.
  survey_vocab <- op_vocab_first_usable("Survey", types)
  survey_vocab$key  # TS_Survey or AC_Survey, but neither is what HH needs
  # The real Survey codes in HH are short acronyms like "NS-IBTS" (open list,
  # not enumerable), so this vocabulary match is a red herring.

  # DATRAS: field with no matching vocabulary (e.g., custom local fields)
  # returns NA key with empty code frame
  unknown <- op_vocab_first_usable("CustomField", types)
  is.na(unknown$key)   # TRUE
  nrow(unknown$codes)  # 0
} # }
```
