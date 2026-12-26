# Derive verified Tier 1 legacy field-name mappings, without icesDatras

Replaces opus's former use of \`icesDatras::getDatrasFieldList()\` for
building the old-name -\> new-name mapping used by the data-raw curation
pipeline. Traced 2026-08-06: ICES's own getDatrasFieldList metadata
service has confirmed errors and gaps (it's a separately-maintained
table, not generated from the live operations themselves), so this
function cross-verifies every claim against each operation's own live
response before trusting it, rather than taking getDatrasFieldList's
word for it the way icesDatras itself does.

## Usage

``` r
op_datras_field_list(tables = c("HH", "HL", "CA", "LT"))
```

## Arguments

- tables:

  Character vector: which RecordHeaders to \*return\* (default opus's
  Tier 1 scope). Resolution always runs over the full Tier 1 set
  regardless, because tier 2 borrows evidence across tables; narrowing
  this only narrows the output.

## Value

Data frame: RecordHeader, old_name, new_name, source_tier, note.

## Details

Algorithm, per table: 1. \*\*confirmed\*\*: getDatrasFieldList documents
old name X -\> new name Y for this table, and X is confirmed present in
this table's own live operation response. 2.
\*\*cross_table_confirmed\*\*: X isn't confirmed for \*this\* table, but
some other Tier 1 table has a \`confirmed\` mapping for the same old
name X -\> Y, and this table's real field list also contains X (e.g.
LT's real \`Ship\`/\`StNo\`/\`HaulNo\` columns, which getDatrasFieldList
incorrectly claims are never renamed for LT specifically, even though it
correctly documents Ship-\>Platform etc. for HH/HL/CA). 3.
\*\*no_evidence\*\*: neither of the above; the field is left unrenamed
(old = new). If getDatrasFieldList has a "dangling" row for this table –
a claimed rename whose old name isn't in this table's real field list,
and that isn't itself explained by tiers 1-2 – that's recorded in
\`note\` rather than used to guess a rename, since the dangling row's
\*new\*-name half is unverified once its \*old\*-name half is already
shown not to correspond to anything real (see CA's
\`IndividualAge\`/\`AgeRings\`, which triggered this exact case: no
other Tier 1 table's data explains it, so it stays \`no_evidence\`).

Confirmed discrepancies as of 2026-08-06 (candidates for an ICES issue –
checked directly against the official \`ices-tools-prod/icesDatras\` on
GitHub, 2026-08-09: its \`getDatrasFieldList()\` has no patch of any
kind, so none of these are things "icesDatras already handles"; they're
genuine gaps in ICES's own live service that any consumer would hit): 1.
LT: getDatrasFieldList documents only 22 of LT's 58 real fields. 2. LT:
3 of those 22 (Platform/StationName/HaulNumber) claim no rename; real
data has Ship/StNo/HaulNo (resolved here via tier 2). 3. LT: documents a
RecordHeader/RecordType field that doesn't exist in LT's real data at
all (neither the live response nor the archive) – the reverse problem
from \#1. 4. CA: IndividualAge's documented old name ("AgeRings") isn't
a real field; real name is "Age" (resolved here as \`no_evidence\`,
since the \*new\*-name half of that same row is consequently
unverified). 5. HH: DateofCalculation is a real field, undocumented
under any name. 6. HL: DateofCalculation and Valid_Aphia, same as \#5.
