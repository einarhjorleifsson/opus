# CA: age and biology

CA holds the fish taken for biological sampling: a sub-sample chosen for
ageing, not the catch. [`NumberAtLength`](#numberatlength) is there
because a record can stand for more than one fish.

Some CA records have no `HaulNumber`. They belong to an area rather than
a haul. They are real observations, and joining CA to HH drops them
without a message.

## Named calculations

The dictionary carries this filter with the table.
[`op_define()`](https://einarhjorleifsson.github.io/opus/reference/op_define.md)
applies it by name.

**`linkable_to_hh`** = `HaulNumber IS NOT NULL`

Rows carrying a haul number, and so joinable to a single HH haul via the
8-field composite key. Names which rows a haul-level join reaches; it is
NOT a data-quality filter, and the rows it excludes must not be
discarded.

When it applies

What the excluded rows actually are: 305,276 of 5,968,027 CA rows
(5.12%) have no HaulNumber, and they are real observations, not damaged
records. 305,146 of them carry an Age, all 305,276 carry a
NumberAtLength, and together they hold 599,407 aged fish across 6
surveys and the years 1965-2021. Every one of them has a non-null
AreaType – they are attributed to an area rather than to a haul, which
is a coarser grain, not a defect. Filtering them away to make a join
work silently deletes those fish from any total computed afterwards.
Account for them at area grain; do not drop them. Tests IS NOT NULL, not
!= -9, because this describes the *published archive* rather than the
submitted exchange file. HaulNumber is sentinel policy 'strip'
(op_sentinel_policy("CA")), so the -9s are already null by the time
anything reads this, and zero rows hold a literal -9. The former
`HaulNumber != -9` matched nothing it was written to match; it still
filtered correctly only by accident, because null propagates through !=
and both dplyr and SQL then drop the row – and it would have started
silently keeping those rows the moment the policy changed to 'keep'.
Corrected 2026-08-29, found by cross-checking this definition against
the sentinel policy now embedded in the same parquet footer.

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
| [`AreaType`](#areatype) | `AreaType` | text |  |  |
| [`AreaCode`](#areacode) | `AreaCode` | text |  |  |
| [`LengthCode`](#lengthcode) | `LngtCode` | code |  |  |
| [`LengthClass`](#lengthclass) | `LngtClass` | number |  | 0 to 5630 |
| [`IndividualSex`](#individualsex) | `Sex` | code |  |  |
| [`IndividualMaturity`](#individualmaturity) | `Maturity` | text |  |  |
| [`AgePlusGroup`](#ageplusgroup) | `PlusGr` | code |  |  |
| [`Age`](#age) | `Age` | number | years | 0 to 99 |
| [`NumberAtLength`](#numberatlength) | `CANoAtLngt` | number |  | 1 to 218 |
| [`IndividualWeight`](#individualweight) | `IndWgt` | number | g | 0 to 97000 |
| [`FishID`](#fishid) | `FishID` | text |  |  |
| [`GeneticSamplingFlag`](#geneticsamplingflag) | `GenSamp` | code |  |  |
| [`StomachSamplingFlag`](#stomachsamplingflag) | `StomSamp` | code |  |  |
| [`AgeSource`](#agesource) | `AgeSource` | code |  |  |
| [`AgePreparationMethod`](#agepreparationmethod) | `AgePrepMet` | code |  |  |
| [`OtolithGrading`](#otolithgrading) | `OtGrading` | code |  |  |
| [`ParasiteSamplingFlag`](#parasitesamplingflag) | `ParSamp` | code |  |  |
| [`MaturityScale`](#maturityscale) | `MaturityScale` | code |  |  |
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

| Code | Meaning                                                |
|------|--------------------------------------------------------|
| `CA` | individual fish recordings with biological information |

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

52 codes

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
| `CAR` | Bottom trawl FGAV019 |
| `CHP` | Cod Hopper |
| `DHT` | Dutch Herring Trawl |
| `DSD` | Danish Sandeel dredge, used at the Danish Sandeel survey |
| `DT` | Russian bottom trawl |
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
restricts submissions to these codes. values: restricted to the 52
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

10 codes

| Code | Meaning                                              |
|------|------------------------------------------------------|
| `B`  | Bobbins                                              |
| `D`  | Double sweeps                                        |
| `DB` | Double beam, catch from two beam trawls put together |
| `I2` | Groundgear D with 16" bobbins                        |
| `MN` | Without multisampler                                 |
| `MY` | With multisampler                                    |
| `R`  | Rockhopper                                           |
| `S`  | Standard                                             |
| `S2` | Groundgear with 16" hoppers                          |
| `SB` | Single beam, catch from one beam trawl               |

Evidence and curation notes

Mostly a copy of HH's own GearExceptions for the same haul (92.27% of
5,563,036 matched non-null rows identical), but in 430,289 rows (7.73%)
CA carries a real code (S, SB, B, D, MY, R, or MN) where HH has only the
generic '-9' placeholder for the same haul – CA never contradicts a real
HH code, only supplements HH's own '-9' with something more specific.
Not forced identical to HH's spec as a result (contrast SwellHeight
above, a genuine byte-for-byte copy): this field carries real
information HH's own copy doesn't have. icesVocab's TS_GearEx resolves
this as a controlled 13-code gear-exception list (AC_GearExceptions also
registered, a 1-code subset – never the right prefix for a DATRAS field,
Issue 8). Against the real archive: CA uses 11 of 13 codes, HH and HL 9
of 13 each, LT 8 of 13; 0 real values fall outside the vocab in any
table. values: restricted to the 10 code(s) observed in this table's
published archive (icesVocab's TS_GearEx defines 13 in total). A value
outside this list in new data fails D04 enum validation and needs
review: data error or a genuinely new code.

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

**Known issue.** -9 sentinel (not null); affected rows unlinkable to HH
via any key

**Known issue.** Small residual of non-sentinel HaulNo values that still
fail to match HH on the composite key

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

### AreaType

Never renamed · text

Age sampling aggregation level

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

Field's own description ('Age sampling aggregation level') doesn't
explain what the codes themselves mean, but icesVocab's TS_AreaType
resolves them: '0'=ICES Statistical Rectangles, '2'=Standard NS
Roundfish Areas, '6'=EVHOE areas, '12'=Spanish North Areas, '13'=ICES
Divisions. Not retyped enum because TS_AreaType has 27 official codes
total, over the seed's own VOCAB_CODE_LIMIT (20,
data-raw/spec/spec_01_seed_dict.R) for a usable `values` map – and the
true domain genuinely is wider than what's observed here (17 of 27 codes
appear in this archive). Of 5,968,027 rows, the -9 sentinel is
substantial (1,978,894 rows, 33.16%), 0 true nulls as submitted; null in
the published archive.

### AreaCode

Never renamed · text

Area coding according to AreaType

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

Field's own description says coding is 'according to AreaType' (its
sibling field) – meaning depends on that field's own value, same pattern
as LngtClass/LngtCode. Codes mix ICES-area style (VIIg) and
rectangle-like style (38G3). Of 5,968,027 rows, the -9 sentinel is
dominant (1,894,960 rows, 31.75%); null in the published archive. No
icesVocab entry exists for this field under any name.

### LengthCode

Legacy name `LngtCode` · code · expected on every record

Measurement accuracy used for the LngtClass (mm, 0.5 cm, cm, 5 cm).
Survey and species specific, see survey manuals for further details.
When measured to the mm or 0.5 below: report LngtClass as mm (10.1=101),
for cm and 5 cm report cm in LngtClass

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

Legacy name `LngtClass` · number · expected 0 to 5630 · expected on
every record

Lower length boundary of the Length class. In cm or mm depending on the
LngtCode. E.g. 10-11 cm=10

Evidence and curation notes

Unit varies by the sibling LngtCode field (mm or cm; see LngtCode's own
values map), so no fixed units here. One isolated outlier excluded: 932
(LngtCode '1', i.e. 9.32m) – a lone occurrence with a 2.3x gap to the
next-highest value (405). Curated separately from HL's own LngtClass:
CA's population is aged individuals only, a different (and differently
distributed) subset from HL's whole-catch length-frequency tally, so the
two are not assumed identical.

### IndividualSex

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

### IndividualMaturity

Legacy name `Maturity` · text

Sexual maturation of the individual(s) measured. Often needs dissection,
but not for e.g. male elasmobranchs. MaturityScale should be filled in
when filling in Maturity.

Evidence and curation notes

Field's own description says the scheme depends on the sibling
MaturityScale field ('MaturityScale should be filled in when...') –
explains the observed mix of numeric (61, 62, 1, 2) and letter (B, A)
codes, different maturity scales using different code sets, not an
inconsistency. Of 5,968,027 rows: the -9 sentinel is dominant (3,174,127
rows, 53.19%) – 0 true nulls as submitted; null in the published
archive.

### AgePlusGroup

Legacy name `PlusGr` · code

Records with high age categories can be grouped into the Plus group. If
the plus group age is specified, no higher ages can be reported for the
species in the haul.

**`-9` is an answer here**, not a missing value: No plus group.

2 codes

| Code | Meaning        |
|------|----------------|
| `-9` | No plus group  |
| `+`  | Age plus group |

Evidence and curation notes

icesVocab's TS_PlusGr resolves this as a controlled 2-code list. Against
the real CA archive: both codes in use, 0 real values outside the vocab.

### Age

Never renamed · number · unit years · expected 0 to 99

*ICES publishes no description of this field.*

Evidence and curation notes

-9 (2,049,182 rows, 34.34% of all 5,968,027 CA rows) reads as the
standard DATRAS 'not recorded' convention and is excluded on the same
basis as the -1/-5/-95 cluster below, just far larger. -1 (1757 rows)
reads as a systematic, undocumented 'not determined' sentinel; -5 and
-95 (1 row each) are isolated anomalies – all three excluded. 99 (54
rows) is kept: real, repeated support, not a fluke – reads like a
plus-group/max-age reporting convention, though that mechanism isn't
confirmed here, just noted as an observation. ICES's getDatrasFieldList
documents a field 'IndividualAge' for CA, paired with old-name
'AgeRings' – but 'AgeRings' is not a real CA field (the real field is
'Age', used here). Since that row's old-name half is already wrong, its
proposed new name isn't trusted either.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### NumberAtLength

Legacy name `CANoAtLngt` · number · expected 1 to 218 · expected on
every record

Amount of fish at the given category (per haul, species, length class,
sex, maturity, age).

Evidence and curation notes

Distinct population from HL's own NumberAtLength (HLNoAtLngt): this
counts aged individuals only, not the whole catch, hence the much
smaller scale – not assumed identical.

### IndividualWeight

Legacy name `IndWgt` · number · unit g · expected 0 to 97000

Measured individual weight of the fish (grams)

### FishID

Never renamed · text

Fish identification number - running sampling number of the specimen

Evidence and curation notes

Field's own description ('Fish identification number - running sampling
number of the specimen') confirms a real per-specimen sequence,
open-ended and illustrative only, not an exhaustive domain. Of 5,968,027
rows, the -9 sentinel is dominant (4,849,351 rows, 81.26%), null in the
published archive; real per-specimen IDs make up the remaining ~19%. No
icesVocab entry exists for this field under any name – expected for a
plain sequential identifier, not a coded field.

### GeneticSamplingFlag

Legacy name `GenSamp` · code

Flag whether genetic sample was taken

2 codes

| Code | Meaning                |
|------|------------------------|
| `N`  | (no meaning published) |
| `Y`  | (no meaning published) |

Evidence and curation notes

Field's own description ('Flag whether genetic sample was taken')
confirms boolean intent. Of 5,968,027 rows: the -9 sentinel is dominant
(5,124,687 rows, 85.87%, null in the published archive); N: 829,547
(13.90%); Y: 13,793 (0.23%); zero other values. No icesVocab entry
exists for this field under either name – -9 reads as the standard
generic-missing sentinel, the only meaning a simple boolean flag has
room for. values: restricted to the 2 code(s) observed in this table's
published archive. A value outside this list in new data fails D04 enum
validation and needs review: data error or a genuinely new code.

### StomachSamplingFlag

Legacy name `StomSamp` · code

Flag whether stomach sampling was performed

2 codes

| Code | Meaning                |
|------|------------------------|
| `N`  | (no meaning published) |
| `Y`  | (no meaning published) |

Evidence and curation notes

Field's own description ('Flag whether stomach sampling was performed')
confirms boolean intent. Of the full CA archive: -9 is present and
dominant (4,910,588 rows, 82.28%); N: 964,090 (16.4%); Y: 39,403
(0.67%); zero other values. Same 'no vocab exists' / generic-missing
reasoning as GenSamp above. values: restricted to the 2 code(s) observed
in this table's published archive. A value outside this list in new data
fails D04 enum validation and needs review: data error or a genuinely
new code.

### AgeSource

Never renamed · code

Biological sample type

1 code

| Code      | Meaning |
|-----------|---------|
| `otolith` | Otolith |

Evidence and curation notes

Seeded from TS_AgeSource (name-match to the field), but that key's OWN
icesVocab description is a redirect: 'see SampleType', not an
authoritative code list in its own right. Real CA archive data: only -9
(4,757,200 rows) and the literal word 'otolith' (1,107,876 rows,
lowercase) appear – zero overlap with TS_AgeSource's own LB/OT/SC/VR
codes. SampleType (bare prefix, the redirect target) resolves the
discrepancy exactly: its own code list includes 'otolith' verbatim,
lowercase, as the code itself (not just the description) – an exact
match, not a coincidence. Not an ICES-reportable gap in the vocab's
actual coverage, since icesVocab does have the right codes once the
redirect is followed. values: restricted to the 1 code(s) observed in
this table's published archive (icesVocab's SampleType defines 21 in
total). A value outside this list in new data fails D04 enum validation
and needs review: data error or a genuinely new code.

### AgePreparationMethod

Legacy name `AgePrepMet` · code

Preparation method of the sampled tissue

7 codes

| Code   | Meaning               |
|--------|-----------------------|
| `AL`   | Whole untreated       |
| `ALEt` | Whole in Ethanol      |
| `ALR`  | Whole in resin        |
| `BB`   | Broken and burnt      |
| `Br`   | Broken                |
| `Se`   | Sectioned             |
| `SS`   | Sectioned and stained |

Evidence and curation notes

Same redirect pattern as AgeSource above: seeded from TS_AgePrepMet
(name-match), but that key's own icesVocab description says 'see
PreparationMethod', not an authoritative list itself. Real CA archive
data: -9, AL, ALEt, ALR, BB, Br, SS, Se – zero overlap with
TS_AgePrepMet's own codes. PreparationMethod (bare prefix, the redirect
target, 48 codes) contains every one of these real values exactly – an
opus-side vocab-key resolution fix, not an ICES-reportable gap. values:
restricted to the 7 code(s) observed in this table's published archive
(icesVocab's PreparationMethod defines 47 in total). A value outside
this list in new data fails D04 enum validation and needs review: data
error or a genuinely new code.

### OtolithGrading

Legacy name `OtGrading` · code

Grading of the otolith reading

4 codes

| Code | Meaning |
|----|----|
| `1` | Rings can be counted with certainty |
| `2` | Rings can be counted, but with difficulty and some doubt |
| `3` | Rings can not be counted, the calcified structure is considered unreadable (no age assigned). |
| `4` | Rings can not be counted, the calcified structure is considered unreadable, age assigned for QA purposes only. |

Evidence and curation notes

icesVocab's TS_OtGrading resolves this as a controlled 5-code
otolith-grading list. Against the real CA archive: all 5 codes in use, a
clean bidirectional match. values: restricted to the 4 code(s) observed
in this table's published archive (icesVocab's TS_OtGrading defines 5 in
total). A value outside this list in new data fails D04 enum validation
and needs review: data error or a genuinely new code.

### ParasiteSamplingFlag

Legacy name `ParSamp` · code

Flag whether parasites sampling was performed

2 codes

| Code | Meaning                |
|------|------------------------|
| `N`  | (no meaning published) |
| `Y`  | (no meaning published) |

Evidence and curation notes

Field's own description ('Flag whether parasites sampling was
performed') confirms boolean intent. Of the full CA archive: -9 is
present and dominant (4,997,617 rows, 83.74%); N: 839,844 (14.3%); Y:
76,620 (1.31%); zero other values. Same 'no vocab exists' /
generic-missing reasoning as GenSamp above. values: restricted to the 2
code(s) observed in this table's published archive. A value outside this
list in new data fails D04 enum validation and needs review: data error
or a genuinely new code.

### MaturityScale

Never renamed · code

Maturity scale type used in the Maturity field. From 2021 only M6 and
SMSF will be accepted for new submissions.

ICES documents this field as mandatory, but the archive has records
without it.

4 codes

| Code   | Meaning                                |
|--------|----------------------------------------|
| `M6`   | Six-stage international maturity scale |
| `R1`   | RIVO 4-stage scale - OLD               |
| `R2`   | RIVO 4-stage scale - NEW               |
| `SMSF` | WKASMSF 2018 scale                     |

Evidence and curation notes

icesVocab's TS_MaturityScale resolves this as a controlled 11-code
maturity-scale-identifier list. Against the real CA archive: 5 of 11
codes in use, 0 real values outside the vocab. values: restricted to the
4 code(s) observed in this table's published archive (icesVocab's
TS_MaturityScale defines 11 in total). A value outside this list in new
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
own minimum is years later). A -9 sentinel (337,562 rows, 5.76% of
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
hence number(id), not a quantity). Same concept as HL's Valid_Aphia
(ICES Datacenter's validated AphiaID) but a different sampling
population (aged individuals only), so queried independently rather than
assumed identical to HL's own. 667 distinct values, 0 unpopulated
(always present).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.
