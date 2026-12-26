# Fetch Code:Meaning Pairs from an ICES Vocabulary Key

Retrieves the actual codes and descriptions for a single ICES Vocabulary
key. Deprecated codes are excluded. If the key has zero codes (e.g.,
some registered code-types exist but contain no codes), returns an empty
data frame.

## Usage

``` r
op_vocab_get_codes(key)
```

## Arguments

- key:

  Character scalar: a full ICES Vocabulary key (e.g., "TS_Sex").

## Value

A data frame with columns:

- Key:

  The code (e.g., "M", "F")

- Description:

  The code's meaning (e.g., "Male", "Female")

Empty if the key has no usable codes.

## Details

Beyond data-dict seeding, this function supports validation and QC
workflows: you can fetch the valid codes for a field and check submitted
values against them. Returns deprecated codes excluded (only current,
valid codes), making it safe for validation use.

## Examples

``` r
if (FALSE) { # \dontrun{
  # DATRAS HL table: fetch sex codes from trawl-survey domain
  codes <- op_vocab_get_codes("TS_Sex")
  nrow(codes)  # 7 codes
  codes
  # Key Description
  # -9  Not recorded
  # B   Berried female
  # F   Female
  # M   Male
  # N   Neutral
  # T   Transitional
  # U   Unsexed

  # PITFALL: TS_Survey is a registered code-type, but returns zero codes.
  # Some ICES Vocabulary keys exist on paper but are empty in practice.
  empty <- op_vocab_get_codes("TS_Survey")
  nrow(empty)  # 0 codes — not an error, just empty

  # PITFALL: DATRAS StatRec field has hundreds of valid ICES stat rectangles.
  # op_vocab_get_codes returns all of them, but for practical enums (seed's
  # VOCAB_CODE_LIMIT=20), you'd typically filter these out as unusable.
  statrecs <- op_vocab_get_codes("StatRec")
  nrow(statrecs)  # 200+; too large for an inline enum

  # DATRAS HH: fetch gear codes (note: Gear key is bare, not prefixed)
  gears <- op_vocab_get_codes("Gear")
  nrow(gears)  # 55+ codes in the official list
  head(gears)
  # Key Description
  # BT3 Beam trawl 3 meters
  # BT6 Beam trawl 6 meters
  # GOV GOV Trawl
  # ...
} # }
```
