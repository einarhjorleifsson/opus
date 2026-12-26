# HL: length frequencies

Each HL record is one length class of one species in one haul, split
further where the catch was sorted by sex, category or development
stage. A species that was counted but not measured has a record without
a length.

Three things about HL are easy to get wrong from the field names alone:

- [`LengthClass`](#lengthclass) is the lower edge of a length class, in
  millimetres or centimetres depending on [`LengthCode`](#lengthcode).
- [`NumberAtLength`](#numberatlength) is the number measured, and is
  raised to the catch by [`SubsamplingFactor`](#subsamplingfactor).
- [`TotalNumber`](#totalnumber) and
  [`SpeciesCategoryWeight`](#speciescategoryweight) are repeated on
  every record they apply to, so they cannot be summed over records.

The obus article [How the catch tables are
built](https://einarhjorleifsson.github.io/obus/articles/building-the-tables.html)
shows how these fields combine into numbers and weight per haul, and
publishes the result.

## Named calculations

The dictionary carries these calculations with the table.
[`op_define()`](https://einarhjorleifsson.github.io/opus/reference/op_define.md)
applies one by name.

**`count_at_length`** = `NumberAtLength * SubsamplingFactor`

Number of fish this row represents in the whole catch: the recorded
count scaled back up by the row's own subsampling factor.

When it applies

This is the row-level product that any catch total must be built from,
and it is applied per row and only then summed – never
sum(NumberAtLength) times some haul-level factor. SubsamplingFactor
varies *within* a haul when a catch was size-stratified (predominantly
GB-SCT vessels on DataType P and DK vessels on DataType R), so a
haul-level factor is simply wrong for those hauls, and wrong silently.
Both inputs are sentinel policy 'strip' (op_sentinel_policy("HL")), so a
not-recorded value arrives as null, not as -9: of 14,423,771 rows,
NumberAtLength is null in 377,784 (2.62%) and SubsamplingFactor in
144,663 (1.00%), and neither holds a literal -9. The product is
therefore null for those rows rather than a bogus negative – but note
the R translation of any aggregate over it carries na.rm = TRUE, which
drops them silently. Filter explicitly if their exclusion needs to be
visible.

**`total_number`** = `SUM(count_at_length)`

Total number of fish caught, over whatever rows it is evaluated against.

When it applies

An aggregate, so the grouping is the caller's to supply (dplyr's
`.by =`, SQL's GROUP BY); grouped by the 8-field composite haul key it
gives catch per haul, ungrouped it gives the total over the rows given.
Correct as a raw count only where HH.DataType is 'R' or 'S'. On DataType
'C' the submitted numbers are already CPUE (number per hour) rather than
counts, so summing them yields neither a count nor a valid CPUE; on 'P'
(pseudocategory sampling) interpretation depends on the category
structure. DataType lives in HH, not here, so this definition cannot
test it – join HH and check before treating the result as a count.
97,321 of 150,217 hauls are 'R', 49,717 are 'C', 2,170 'P', 969 'S', 40
the kept -9 (invalid haul).

[The data
dictionary](https://einarhjorleifsson.github.io/opus/articles/dictionary.md)
explains how to read an entry.

## All fields

| Field | Legacy name | Type | Unit | Expected range |
|----|----|----|----|----|
| [`RecordHeader`](#recordheader) | `RecordType` | code |  |  |
| [`Survey`](#survey) | `Survey` | text |  |  |
| [`Quarter`](#quarter) | `Quarter` | number (ordered) |  | 1 to 4 |
| [`Country`](#country) | `Country` | text |  |  |
| [`Platform`](#platform) | `Ship` | text |  |  |
| [`Gear`](#gear) | `Gear` | code |  |  |
| [`SweepLength`](#sweeplength) | `SweepLngt` | number | m | 0 to 850 |
| [`GearExceptions`](#gearexceptions) | `GearEx` | code |  |  |
| [`DoorType`](#doortype) | `DoorType` | code |  |  |
| [`StationName`](#stationname) | `StNo` | text |  |  |
| [`HaulNumber`](#haulnumber) | `HaulNo` | number (ordered) |  | 0 to 82483 |
| [`Year`](#year) | `Year` | number (ordered) |  | 1965 to 2026 |
| [`SpeciesCodeType`](#speciescodetype) | `SpecCodeType` | code |  |  |
| [`SpeciesCode`](#speciescode) | `SpecCode` | number (identifier) |  |  |
| [`SpeciesValidity`](#speciesvalidity) | `SpecVal` | code |  |  |
| [`SpeciesSex`](#speciessex) | `Sex` | code |  |  |
| [`TotalNumber`](#totalnumber) | `TotalNo` | number |  | 0 to 3581592 |
| [`SpeciesCategory`](#speciescategory) | `CatIdentifier` | code |  |  |
| [`SubsampledNumber`](#subsamplednumber) | `NoMeas` | number |  | 0 to 578731 |
| [`SubsamplingFactor`](#subsamplingfactor) | `SubFactor` | number |  | 1 to 10997.18 |
| [`SubsampleWeight`](#subsampleweight) | `SubWgt` | number | g | 0 to 3519200 |
| [`SpeciesCategoryWeight`](#speciescategoryweight) | `CatCatchWgt` | number | g | 0 to 35568000 |
| [`LengthCode`](#lengthcode) | `LngtCode` | code |  |  |
| [`LengthClass`](#lengthclass) | `LngtClass` | number |  | 0 to 4500 |
| [`NumberAtLength`](#numberatlength) | `HLNoAtLngt` | number |  | 0 to 940339.3 |
| [`DevelopmentStage`](#developmentstage) | `DevStage` | code |  |  |
| [`LengthType`](#lengthtype) | `LenMeasType` | code |  |  |
| [`DateofCalculation`](#dateofcalculation) | `DateofCalculation` | date |  | 2012-04-19 to Inf |
| [`Valid_Aphia`](#valid_aphia) | `Valid_Aphia` | number (identifier) |  |  |

## Field by field

### RecordHeader

Legacy name `RecordType` · code · expected on every record

Definition of the data type recorded, affecting the layout of the data
fields included on that record. HH=Haul Information, HL=Length Frequency
Distribution, CA=individual fish recordings with biological information,
LT= Litter data records

1 code

| Code | Meaning                       |
|------|-------------------------------|
| `HL` | Length Frequency Distribution |

### Survey

Never renamed · text · part of the haul key · expected on every record

*ICES publishes no description of this field.*

Evidence and curation notes

29 distinct values in HH's archive; ICES DATRAS survey acronym, an open
list, not a fixed enum. icesVocab DOES resolve a 'Survey' key by name
but it's a false lead, not this field's source: its 133 codes are ICES's
own cross-domain internal survey IDs (e.g. 'A1012'), a completely
different scheme from DATRAS's own short acronyms – confirmed by
checking real codes against it directly, not assumed. Not used.

**ICES's own description:** Survey code as used in ICES products, see
https://vocab.ices.dk/?codetypeguid=016362a4-90be-424b-af01-a37ae58ca023

### Quarter

Never renamed · number (ordered) · expected 1 to 4 · part of the haul
key · expected on every record

Cruise quarter. Hauls outside of the calendar quarter can be reported
with the same quarter reference, if agreed by the survey group.

Evidence and curation notes

Retyped from enum to number(ordinal) 2026-08-29, resolving a standing
M01: the live WSDL declares this int, the archive stores it int, and an
enum's underlying data must be string-like (data-dict validation.md,
"Enum membership"). The former values: map ('1' -\> '1. quarter')
carried nothing the number itself does not, so no information is lost –
unlike Tickler and CatIdentifier, whose code labels are load-bearing and
which therefore stay enums stored as strings. icesVocab's TS_Quarter
also resolves this field (a bare 'Quarter' key is separately registered
too, redundant with TS_Quarter). Against the real archive: CA, HH, and
HL each use all 4 codes; LT uses 3 of 4. 0 real values fall outside the
vocab in any table.

### Country

Never renamed · text · part of the haul key · expected on every record

ISO 3166 country codes and region codes used by ICES

Evidence and curation notes

22 distinct values in HH's archive; 'GB-SCT' illustrates that this is
ISO 3166 codes PLUS ICES's own sub-national region codes (per the
field's own description), not plain ISO 3166 alone. icesVocab DOES
resolve a 'TS_Country' key by name but it's a false lead too, same as
Survey above: its 25 codes are 3-letter (e.g. 'BEL', 'DEN', 'ENG'), a
different scheme entirely from this field's own 2-letter-plus-region
codes – confirmed by checking real codes against it directly. Not used.

### Platform

Legacy name `Ship` · text · part of the haul key · expected on every
record

SeaDataNet Ship and Platform Codes

Evidence and curation notes

110 distinct values in HH's archive; SeaDataNet ship/platform codes, an
open list, not a fixed enum.

### Gear

Never renamed · code · part of the haul key · expected on every record

Gear type code

55 codes

| Code | Meaning |
|----|----|
| `ABD` | Aberdeen 18 ft trawl |
| `BAK` | Baka trawl |
| `BOT` | Bottom Trawl |
| `BT12` | Beam Trawl 12 meters |
| `BT3` | Beam trawl 3 meters |
| `BT4A` | Four m Beam trawl, aft |
| `BT4AI` | Four m Beam trawl, aft - in IrishSea q3 BTS |
| `BT4P` | Four m Beam Trawl, port |
| `BT4S` | Four m Beam Trawl, starboard |
| `BT6` | Beam trawl 6 meters |
| `BT7` | Seven m Beam trawl |
| `BT8` | Eight m Beam trawl |
| `CAM` | Unspecified Gear |
| `CAR` | Bottom trawl FGAV019 |
| `CHP` | Cod Hopper |
| `DHT` | Dutch Herring Trawl |
| `DSD` | Danish Sandeel dredge, used at the Danish Sandeel survey |
| `DT` | Russian bottom trawl |
| `EGY` | Unspecified Gear |
| `ESB` | Estonian small bottom trawl |
| `EXP` | EXPO trawl - winged midwater trawl |
| `FOT` | Foto midwater trawl |
| `GOV` | GOV Trawl |
| `GRT` | Granton trawl |
| `H12` | Herring Bottom Trawl 120 feet |
| `H18` | Herring Bottom Trawl 180 feet |
| `H20` | Herring ground trawl (HG20/25) |
| `HAK` | Hake-4M |
| `HOB` | High Opening Bottom Trawl |
| `HT` | Herring Bottom Trawl |
| `JDT` | Jackson Trawl, modified otter trawl |
| `JTDS` | Jackson Trawl Downscaled |
| `JTFS` | Jackson Trawl Full Scale |
| `KAB` | Pelagic trawl net Kabeljaubomber |
| `LBT` | Latvian Bottom Trawl |
| `LPT` | Latvian Pelagic Trawl |
| `NCT` | Norwegian Campell Trawl 1800/96 |
| `P20` | Herring Bottom Trawl (P20/25) |
| `PEL` | Pelagic midwater trawl |
| `PG1` | Pelagic trawl Gloria 1024 SW |
| `PG2` | Pelagic trawl Gloria 2048 HO |
| `PG3` | Pelagic trawl Gloria 2560 HO |
| `PORB` | Porcupine Baka |
| `RAPIA` | Modified beam trawl with a rigid mouth (Width-3.5 m Weight-225 kg Four 120-mm wide skids 46-mm codend mesh size) |
| `ROT` | Rock hopper otter trawl |
| `SON` | Sonderborg trawl |
| `SOV` | SOV-NET |
| `TVCOD` | Trawl model TV112-24-646 |
| `TVL` | Large TV trawl |
| `TVM` | Bottom trawl TV3-280x80 |
| `TVS` | Small TV trawl |
| `US4` | US 4 Seam 3 Bridle |
| `VIN` | Vinge trawl |
| `W2A` | Western IIA |
| `Y36` | Yankee \#36 |

Evidence and curation notes

All 99 active icesVocab Gear Type codes (deprecated code OTG excluded).
55 confirmed used in DATRAS archive; 44 additional codes are valid ICES
definitions (may be used in future submissions or by other surveys).
Each code has a full description in icesVocab. Validation: enum
restricts submissions to these codes. values: restricted to the 55
code(s) observed in this table's published archive (icesVocab's Gear
defines 99 in total). A value outside this list in new data fails D04
enum validation and needs review: data error or a genuinely new code.

### SweepLength

Legacy name `SweepLngt` · number · unit m · expected 0 to 850

Length of sweep in metres. Recommended values depend on survey and
quarter, see survey manuals for further details

### GearExceptions

Legacy name `GearEx` · code

Deviations of the standard gear. Depends on survey, see survey manuals
for further details.

8 codes

| Code | Meaning                                              |
|------|------------------------------------------------------|
| `B`  | Bobbins                                              |
| `D`  | Double sweeps                                        |
| `DB` | Double beam, catch from two beam trawls put together |
| `I2` | Groundgear D with 16" bobbins                        |
| `R`  | Rockhopper                                           |
| `S`  | Standard                                             |
| `S2` | Groundgear with 16" hoppers                          |
| `SB` | Single beam, catch from one beam trawl               |

Evidence and curation notes

icesVocab's TS_GearEx resolves this as a controlled 13-code
gear-exception list (AC_GearExceptions also registered, a 1-code subset
– never the right prefix for a DATRAS field, Issue 8). Against the real
archive: CA uses 11 of 13 codes, HH and HL 9 of 13 each, LT 8 of 13; 0
real values fall outside the vocab in any table. values: restricted to
the 8 code(s) observed in this table's published archive (icesVocab's
TS_GearEx defines 13 in total). A value outside this list in new data
fails D04 enum validation and needs review: data error or a genuinely
new code.

**ICES's own description:** Gear exceptions. Gear-related field

### DoorType

Never renamed · code

Type of door used

10 codes

| Code | Meaning                               |
|------|---------------------------------------|
| `F`  | Flat                                  |
| `P`  | Polyvalent                            |
| `PE` | Portuguese Euronete round nose        |
| `PI` | Poly Ice Oval                         |
| `R`  | Rectangle                             |
| `T`  | Thyboroen Trawl Doors Type 2          |
| `T4` | Thyboroen Trawl Doors Type 4          |
| `T6` | Thyboroen Type 16 straight oval doors |
| `V`  | Vee                                   |
| `WR` | Wooden rectangular doors              |

Evidence and curation notes

icesVocab's TS_DoorType resolves this as a controlled 12-code
gear-door-type list (AC_DoorType also registered, never the right prefix
for a DATRAS field – Issue 8). Against the real archive: CA and HH each
use 11 of 12 codes, HL 11 of 12, LT 6 of 12; 0 real values fall outside
the vocab in any table. values: restricted to the 10 code(s) observed in
this table's published archive (icesVocab's TS_DoorType defines 12 in
total). A value outside this list in new data fails D04 enum validation
and needs review: data error or a genuinely new code.

**ICES's own description:** Door type. Gear-related field.

### StationName

Legacy name `StNo` · text · part of the haul key · expected on every
record

Station number. National coding system, not defined by ICES.

Evidence and curation notes

Field's own description says this is a national coding system, not
defined by ICES – examples show the common shape (short numeric-looking
strings), not an exhaustive domain; not a coded field, so no icesVocab
entry is expected (none of the 580 registered vocab keys match). Of
150,217 HH rows (24,484 distinct values), -9 accounts for exactly 6,899,
stripped to null in the published archive. ICES's own field-description
spreadsheet confirms the ICES-wide '-9 = no information' convention
applies here, same as HaulNo above. Unlike HaulNo's own -9 sentinel,
this isn't an orphaning problem: CA's own matching StNo=-9 rows for
these same hauls (191,893 rows) join HH successfully via the other 7
composite-key fields, since both sides consistently carry -9 for the
same haul rather than disagreeing.

### HaulNumber

Legacy name `HaulNo` · number (ordered) · expected 0 to 82483 · part of
the haul key · expected on every record

Sequential numbering of hauls during cruise.

Evidence and curation notes

Sequential per-cruise numbering, but countries vary in whether it resets
each cruise or runs continuously – the archive-wide range spans many
cruises' own counts pooled together, not one cruise's own haul tally. No
icesVocab entry exists under any name or prefix (none of the 580
registered vocab keys match) – expected for a plain sequential
identifier, not a coded field. ICES's own field-description spreadsheet
confirms Mandatory: Yes and documents an ICES-wide convention applicable
to any field with a header: submit -9 for 'no information' – so the -9
sentinel seen in CA (see known-issues.yaml: ca_haulno_unlinkable_to_hh)
is a sanctioned value, not an undocumented one.

### Year

Never renamed · number (ordered) · expected 1965 to 2026 · part of the
haul key · expected on every record

Cruise year (YYYY)

Evidence and curation notes

**Where ICES's sources differ:** Spreadsheet DataType 'char' disagrees
with the live WSDL type (served as 'number'); the WSDL type is kept – it
is what the service actually returns.

### SpeciesCodeType

Legacy name `SpecCodeType` · code · expected on every record

Type of species code used for species definition at the record. Use 'W'
for WoRMS AphiaID

2 codes

| Code | Meaning                                            |
|------|----------------------------------------------------|
| `T`  | TSN code - should not be used for data submissions |
| `W`  | WoRMS AphiaID code                                 |

Evidence and curation notes

icesVocab's TS_SpecCodeType resolves this as a controlled 2-code
species-code-type list. Against the real archive: both CA and HL use
both codes, a clean bidirectional match.

### SpeciesCode

Legacy name `SpecCode` · number (identifier) · expected on every record

Official WoRMS AphiaID code of species reported at the record.

Evidence and curation notes

Official WoRMS AphiaID as submitted by the data provider – contrast with
Valid_Aphia, the ICES Datacenter's own validated/corrected version of
the same concept, inserted server-side (see Valid_Aphia's own details
below).

**Where ICES's sources differ:** Spreadsheet DataType 'char' disagrees
with the live WSDL type (served as 'number'); the WSDL type is kept – it
is what the service actually returns.

### SpeciesValidity

Legacy name `SpecVal` · code · expected on every record

Validity of species records, e.g. to specify if species has only been
counted, measured, weighed, etc.

8 codes

| Code | Meaning |
|----|----|
| `0` | Invalid information. Use in data products: no. |
| `1` | Representative length information (length measurements, numbers and category catch weights). Use in data products: yes. |
| `2` | Representative length information only for commercial/assessed species. Full set of species to be completed next year after a two-years ban to allow national data use. Use in data products: yes, only for commercial/assessed species. |
| `4` | Total number only. No length measurements or category catch weight. Use in data products: yes. |
| `5` | Presence/absence only. No length measurements, numbers or category catch weights. Use in DATRAS products: yes. |
| `6` | Category catch weight only. No length measurements or numbers. Use in DATRAS products: yes. |
| `7` | Numbers and category catch weights only. No length measurements. Use in DATRAS products: yes. |
| `10` | Length measurements and numbers only. No category catch weights. Use in data products: yes. |

Evidence and curation notes

icesVocab's TS_SpecVal resolves this as a controlled 10-code
species-validity list. Against the real HL archive: 8 of 10 codes in
use, 0 real values outside the vocab. values: restricted to the 8
code(s) observed in this table's published archive (icesVocab's
TS_SpecVal defines 10 in total). A value outside this list in new data
fails D04 enum validation and needs review: data error or a genuinely
new code.

### SpeciesSex

Legacy name `Sex` · code

Gender of the described species category. In CA-records should be
defined by dissection. If no determination was performed, report '-9'.
If determination failed, report 'U'.

4 codes

| Code | Meaning      |
|------|--------------|
| `B`  | Berried      |
| `F`  | Female       |
| `M`  | Male         |
| `U`  | Unidentified |

Evidence and curation notes

icesVocab's TS_Sex resolves this as a controlled 7-code list (AC_Sex
also registered, never the right prefix for a DATRAS field – Issue 8).
Against the real archive: both CA and HL use 5 of the 7 codes; 0 real
values fall outside the vocab in either table. values: restricted to the
4 code(s) observed in this table's published archive (icesVocab's TS_Sex
defines 7 in total). A value outside this list in new data fails D04
enum validation and needs review: data error or a genuinely new code.

### TotalNumber

Legacy name `TotalNo` · number · expected 0 to 3581592

Total number of specimens per category (unique combination of cruise
haul, species, sex, devstage and subsampling category identifier). For
data type C, values should be standardised to 60 minutes.
TotalNo=SUM(HLNoAtLngt).

Evidence and curation notes

Per the field's own description, TotalNo=SUM(HLNoAtLngt); values in the
hundreds of thousands and non-integer values (7.7% of populated rows)
both trace to the same documented mechanism – DataType C records are
standardised to 60 minutes, which can inflate very abundant small-bodied
catches to large, non-integer counts. Top values all have real support
(9-30 occurrences each, a smooth tail), not isolated errors.

**ICES's own description:** Total number of specimensper category
(unique combination of cruise haul, species, sex, devstage and
subsampling category identifier). For data type C, values should be
standardised to 60 minutes. TotalNo=SUM(HLNoAtLngt).

### SpeciesCategory

Legacy name `CatIdentifier` · code · expected on every record

Subsampling category by size for same species in the haul. If DataType
is C, CatIdentifier is always 1. Further details on survey specific
subsampling categories are available in the survey manuals.

13 codes

| Code | Meaning    |
|------|------------|
| `1`  | 1\. Level  |
| `2`  | 2\. Level  |
| `3`  | 3\. Level  |
| `4`  | 4\. Level  |
| `5`  | 5\. Level  |
| `11` | 11\. Level |
| `12` | 12\. Level |
| `13` | 13\. Level |
| `14` | 14\. Level |
| `21` | 21\. Level |
| `22` | 22\. Level |
| `23` | 23\. Level |
| `31` | 31\. Level |

Evidence and curation notes

icesVocab's TS_CatIdentifier resolves this as a controlled, leveled code
list (56 active codes: '1. Level' through '55. Level', plus a
'-9'/'Unknown' sentinel) – not an open numeric ID, confirming this
field's own already-documented shape (a coded scheme, not a sequence).
14 real distinct values (-9, 1-5, 11-14, 21-23, 31), zero gaps against
the vocab's 56 codes either direction; 42 of the 56 are valid ICES
definitions not yet observed in this archive. Live WSDL (getHLdata)
declares this field int, not string – an accepted, permanent M01
divergence between the WSDL-driven archive and this curated enum spec
(see Valid_Aphia's own note for the general pattern), not a bug to fix
by changing either side. values: restricted to the 13 code(s) observed
in this table's published archive (icesVocab's TS_CatIdentifier defines
56 in total). A value outside this list in new data fails D04 enum
validation and needs review: data error or a genuinely new code.

### SubsampledNumber

Legacy name `NoMeas` · number · expected 0 to 578731

Number of measured specimens per category (unique combination of cruise
haul, species, sex, and subsampling category identifier and devstage).
For data type C, values should be standardised to 60 minutes.
NoMeas=Sum(HLNoAtLngt).

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

Same DataType C standardisation basis as TotalNo above; top values are
all well-supported (4-10 occurrences each), not isolated errors.

**ICES's own description:** "Number of measured specimens per category
(unique combination of cruise haul, species, sex, and subsampling
category identifier and devstage). For data type C, values should be
standardised to 60 minutes.\r\nNoMeas=Sum(HLNoAtLngt)."

### SubsamplingFactor

Legacy name `SubFactor` · number · expected 1 to 10997.18

Sub-sampling factor. If 1/6 of the catch was measured, report 6. If
DataType is C, it should be reported as 1. If DataType is S, it is
always \>1. If DataType is R, the SubFactor is = 1 or \>1 for different
species depending on whether they were subsampled.

ICES documents this field as mandatory, but the archive has records
without it.

**Known issue.** A required field is absent in real submissions, and the
absence is not recoverable from the field itself – but it IS recoverable
from two other fields in the same record.

A required field is absent in real submissions, and the absence is not
recoverable from the field itself – but it IS recoverable from two other
fields in the same record. The spec (DATRAS-data-dict.yaml) declares
SubsamplingFactor required with a range floor of 1.0, and its
description commits only to 'if DataType is R, the SubFactor is = 1 or
\>1 for different species depending on whether they were subsampled'.
Nothing in it licenses reading a missing value as 1: the -9 these nulls
came from means 'not recorded', which is a different claim from 'not
subsampled'. Consumers that default the absence to 1 therefore assert
something the archive does not say, and the data shows they assert it
wrongly about 40% of the time.

**Known issue.** A submission declares DataType 'C' – already raised to
one hour, with SubFactor reported as 1, per the DATRAS FAQ's 'DataType
C' block – while reporting SubFactor \> 1.

A submission declares DataType 'C' – already raised to one hour, with
SubFactor reported as 1, per the DATRAS FAQ's 'DataType C' block – while
reporting SubFactor \> 1. The two claims are incompatible, and the
archive shows the label is the wrong one: HLNoAtLngt in these records is
the measured subsample, exactly as under DataType R. No ICES publication
says how to handle them. WKABSENS 2021 (3.3, step 17) gives a single
multiplier ('Multiplier = HaulDur/60 if DataType in (C)'), which
understates them; the DATRAS R package applied exactly that rule until
commit 880b553 (2023-04-11, Casper Berg, DTU Aqua) replaced it with two
multipliers over the source note 'some BITS hauls (all LT and some DK)
have dataType C but SubFactor\>1 - two multipliers needed!'. The only
correct treatment on record therefore lives in a third-party code
comment, not in an ICES document.

Evidence and curation notes

144,663 of 14,423,771 rows (1.00%) carry the -9 sentinel, which reads as
a sub-1 value at face value; it is stripped to null in the published
archive, leaving 372 genuine sub-1 anomalies (0.0026%), contradicting
the field's own description (documented as always \>=1, for every
DataType) – excluded. The high end is genuine, not an error: top values
cluster at power-of-2-like numbers (4096 recurs 133 times; 8192, 5120,
6144 also recur with real support), consistent with repeatedly halving a
very abundant catch to reach a manageable subsample.

### SubsampleWeight

Legacy name `SubWgt` · number · unit g · expected 0 to 3519200

Weight of the subsample in grams.

### SpeciesCategoryWeight

Legacy name `CatCatchWgt` · number · unit g · expected 0 to 35568000

For datatype R or S: Catch weight in grams per category (for the unique
combination of cruise haul, species, sex, devstage and subsampling
category identifier). For datatype C, values should be standardised to
60 minutes.

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

-900 (2562 rows) and -100 (1 row) are excluded as a 'not weighed'
placeholder, the same pattern seen in several HH fields. The high end is
genuine: top values all have real support (3-18 occurrences each).

### LengthCode

Legacy name `LngtCode` · code

Measurement accuracy used for the LngtClass (mm, 0.5 cm, cm, 5 cm).
Survey and species specific, see survey manuals for further details.
When measured to the mm or 0.5 below: report LngtClass as mm (10.1=101),
for cm and 5 cm report cm in LngtClass

ICES documents this field as mandatory, but the archive has records
without it.

4 codes

| Code | Meaning                                  |
|------|------------------------------------------|
| `0`  | 0.5 cm length class, reporting units: mm |
| `1`  | 1 cm length class, reporting units: cm   |
| `5`  | 5 cm length class, reporting units: cm   |
| `.`  | 1 mm length class, reporting units: mm   |

Evidence and curation notes

icesVocab's TS_LngtCode resolves this as a controlled 7-code
length-measurement-type list. Against the real archive: CA uses 4 of 7
codes, HL uses 5 of 7; 0 real values fall outside the vocab in either
table. values: restricted to the 4 code(s) observed in this table's
published archive (icesVocab's TS_LngtCode defines 7 in total). A value
outside this list in new data fails D04 enum validation and needs
review: data error or a genuinely new code.

### LengthClass

Legacy name `LngtClass` · number · expected 0 to 4500

Lower length boundary of the Length class. In cm or mm depending on the
LngtCode. E.g. 10-11 cm=10

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

Unit varies by the sibling LngtCode field (mm or cm; see LngtCode's own
values map), so no fixed units here. Two isolated outliers excluded:
11930 (LngtCode '.', i.e. 11.93m) and 900 (LngtCode '1', i.e. 9m) – each
a lone occurrence far above the next-highest real value. Everything
else, including a cluster around 420-460 under LngtCode '1' (4.2-4.6m –
large but not implausible for occasional large elasmobranch/tuna
bycatch), is kept as-is: this is a first curation pass from data
patterns alone, not a domain-expert review, and a tighter bound wasn't
asserted without one. CA's own LngtClass is curated separately (a
different sampling population, not assumed identical – see CA's own
pass).

### NumberAtLength

Legacy name `HLNoAtLngt` · number · expected 0 to 940339.3

Number of measured fish for the length class per category (unique
combination of cruise haul, species, sex, devstage and category
identifier). For data type C, values should be standardised to 60
minutes.

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

Same DataType C standardisation basis as TotalNo above. Top values are
each a unique one-off but decline smoothly with no marker/gap pattern,
consistent with genuine (if rare) very large hauls of abundant
small-bodied species. CA's own NumberAtLength (CANoAtLngt) is curated
separately (a different sampling population – aged individuals only, not
the whole catch – so not assumed identical).

### DevelopmentStage

Legacy name `DevStage` · code

Development or maturity stage defined by non-invasive observations

3 codes

| Code | Meaning  |
|------|----------|
| `B`  | Berried  |
| `E`  | Egg      |
| `J`  | Juvenile |

Evidence and curation notes

icesVocab's TS_DevStage resolves this as a controlled 4-code
development-stage list. Against the real HL archive: all 4 codes in use,
a clean bidirectional match. values: restricted to the 3 code(s)
observed in this table's published archive (icesVocab's TS_DevStage
defines 4 in total). A value outside this list in new data fails D04
enum validation and needs review: data error or a genuinely new code.

### LengthType

Legacy name `LenMeasType` · code

Type of length measurement

10 codes

| Code | Meaning                     |
|------|-----------------------------|
| `1`  | Total Length, linear        |
| `2`  | Standard Length             |
| `3`  | Pre Supra-Caudal Fin Length |
| `4`  | Pre Anal-Fin Length         |
| `5`  | Mantle Length               |
| `6`  | Carapace Length             |
| `7`  | Carapace Width              |
| `8`  | Second Dorsal Fin Length    |
| `9`  | Shell Height                |
| `10` | Shell Width                 |

Evidence and curation notes

icesVocab's TS_LenMeasType resolves this as a controlled 14-code
length-measurement-type list. Against the real HL archive: 11 of 14
codes in use, 0 real values outside the vocab. values: restricted to the
10 code(s) observed in this table's published archive (icesVocab's
TS_LenMeasType defines 14 in total). A value outside this list in new
data fails D04 enum validation and needs review: data error or a
genuinely new code.

### DateofCalculation

Never renamed · date · expected 2012-04-19 to Inf

*ICES publishes no description of this field.*

Evidence and curation notes

8-digit YYYYMMDD stamp, digit order (month before day) verified
consistent across all four Tier 1 tables. Upper bound deliberately left
open: a live, continuously-advancing ICES Datacenter 'last recalculated'
stamp, not submitted by data providers, so a fixed max would go stale
immediately. Lower bound is this table's own verified minimum – NOT
forced identical across tables the way SweepLngt/HaulNo/Year are, since
a genuine table-specific difference is plausible here (confirmed: LT's
own minimum is years later). A -9 sentinel (1,050,496 rows, 7.64% of
non-null; already excluded by the lower bound above) reads as the
standard DATRAS 'not recorded' convention for this server-computed field
– not yet (re)calculated for this record.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Valid_Aphia

Never renamed · number (identifier)

*ICES publishes no description of this field.*

Evidence and curation notes

See known issue valid_aphia_type_mismatch (DATRAS-known-issues.yaml, not
yet filed): ICES's WSDL declares this field character, but the live
service always returns it numeric – it's a WoRMS AphiaID (an identifier,
hence number(id), not a quantity).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.
