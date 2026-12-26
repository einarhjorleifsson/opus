# Fetch ICES's getDatrasFieldList metadata, as ICES publishes it

The raw, \*\*unverified\*\* metadata table ICES maintains alongside the
DATRAS service: one row per field it documents, with the legacy name it
claims each was renamed from.

## Usage

``` r
op_datras_field_metadata()
```

## Value

Data frame: \`RecordHeader\`, \`FieldName\`, \`FieldNameOld\`,
\`DataFormat\`, \`Description\`. A \`FieldNameOld\` of \`"-"\` is ICES's
placeholder for "never renamed"; callers should read it as equal to
\`FieldName\`.

## Details

Not to be confused with \[op_datras_field_list()\], despite the similar
name. This is what ICES \*says\*; that function is what survives
cross-checking against each operation's real response. The difference is
not cosmetic – this table is separately maintained rather than generated
from the live operations, and has confirmed errors and gaps (it
documents only 22 of LT's 58 fields, claims a RecordHeader field LT does
not have, and pairs CA's age field with a legacy name that is not real).
Prefer \[op_datras_field_list()\] unless you specifically want ICES's
own claims.

## See also

\[op_datras_field_list()\] for the cross-verified crosswalk.

## Examples

``` r
if (FALSE) { # \dontrun{
  fl <- op_datras_field_metadata()
  table(fl$RecordHeader)
} # }
```
