# LT: litter

Each LT record is one type of litter in one haul. The litter itself is
in a handful of fields, among them [`PARAM`](#param), [`LTREF`](#ltref)
and [`LTSRC`](#ltsrc). Most of the others repeat the haul’s own HH
record.

[The data
dictionary](https://einarhjorleifsson.github.io/opus/articles/dictionary.md)
explains how to read an entry.

## All fields

| Field | Legacy name | Type | Unit | Expected range |
|----|----|----|----|----|
| [`Survey`](#survey) | `Survey` | text |  |  |
| [`Quarter`](#quarter) | `Quarter` | number (ordered) |  | 1 to 4 |
| [`Year`](#year) | `Year` | number (ordered) |  | 1965 to 2026 |
| [`Platform`](#platform) | `Ship` | text |  |  |
| [`Gear`](#gear) | `Gear` | code |  |  |
| [`Country`](#country) | `Country` | text |  |  |
| [`StationName`](#stationname) | `StNo` | text |  |  |
| [`HaulNumber`](#haulnumber) | `HaulNo` | number (ordered) |  | 0 to 82483 |
| [`ShootLatitude`](#shootlatitude) | `ShootLat` | number | decimal degrees | 36.0013 to 76.2117 |
| [`ShootLongitude`](#shootlongitude) | `ShootLong` | number | decimal degrees | -67.7115 to 24.4333 |
| [`HaulLatitude`](#haullatitude) | `HaulLat` | number | decimal degrees | 36.0013 to 65 |
| [`HaulLongitude`](#haullongitude) | `HaulLong` | number | decimal degrees | -67.6762 to 45.8753 |
| [`OSPARArea`](#ospararea) | `OSPARArea` | text |  |  |
| [`MSFDArea`](#msfdarea) | `MSFDArea` | text |  |  |
| [`BottomDepth`](#bottomdepth) | `BottomDepth` | number | m | 1 to 3098 |
| [`Distance`](#distance) | `Distance` | number | m | 0 to 59995 |
| [`DoorSpread`](#doorspread) | `DoorSpread` | number | m | 1 to 250 |
| [`WingSpread`](#wingspread) | `WingSpread` | number | m | 4 to 50 |
| [`LTREF`](#ltref) | `LTREF` | code |  |  |
| [`PARAM`](#param) | `PARAM` | text |  |  |
| [`LTSZC`](#ltszc) | `LTSZC` | text |  |  |
| [`UnitWeight`](#unitweight) | `UnitWgt` | text |  |  |
| [`LT_Weight`](#lt_weight) | `LT_Weight` | number |  | 0 to 1600000 |
| [`UnitItem`](#unititem) | `UnitItem` | text |  |  |
| [`LT_Items`](#lt_items) | `LT_Items` | number |  | 0 to 2323 |
| [`LTSRC`](#ltsrc) | `LTSRC` | code |  |  |
| [`TYPPL`](#typpl) | `TYPPL` | text |  |  |
| [`LTPRP`](#ltprp) | `LTPRP` | text |  |  |
| [`SweepLength`](#sweeplength) | `SweepLngt` | number | m | 0 to 850 |
| [`GearExceptions`](#gearexceptions) | `GearEx` | code |  |  |
| [`DoorType`](#doortype) | `DoorType` | code |  |  |
| [`Month`](#month) | `Month` | number (ordered) |  | 1 to 12 |
| [`Day`](#day) | `Day` | number (ordered) |  | 1 to 31 |
| [`StartTime`](#starttime) | `TimeShot` | text |  |  |
| [`HaulDuration`](#haulduration) | `HaulDur` | number | min | 1 to 120 |
| [`StatisticalRectangle`](#statisticalrectangle) | `StatRec` | text |  |  |
| [`Depth`](#depth) | `Depth` | number | m | 1 to 3098 |
| [`HaulValidity`](#haulvalidity) | `HaulVal` | code |  |  |
| [`DataType`](#datatype) | `DataType` | code |  |  |
| [`NetOpening`](#netopening) | `Netopening` | number | m | 0 to 76 |
| [`Rigging`](#rigging) | `Rigging` | code |  |  |
| [`Tickler`](#tickler) | `Tickler` | code |  |  |
| [`WarpLength`](#warplength) | `Warplngt` | number | m | 0 to 4065 |
| [`WarpDiameter`](#warpdiameter) | `Warpdia` | number | mm | 16 to 30 |
| [`WarpDensity`](#warpdensity) | `WarpDen` | number | kg/m | 0 to 26 |
| [`DoorSurface`](#doorsurface) | `DoorSurface` | number | m2 | 0 to 20.2 |
| [`DoorWeight`](#doorweight) | `DoorWgt` | number | kg | 0 to 1720 |
| [`TowDirection`](#towdirection) | `TowDir` | number | degrees | 0 to 360 |
| [`SpeedGround`](#speedground) | `GroundSpeed` | number | knots | 0 to 10 |
| [`SpeedWater`](#speedwater) | `SpeedWater` | number | knots | 0 to 22 |
| [`WindDirection`](#winddirection) | `WindDir` | number | degrees | -1 to 360 |
| [`WindSpeed`](#windspeed) | `WindSpeed` | number | m/s | 0 to 28 |
| [`SwellDirection`](#swelldirection) | `SwellDir` | number | degrees | 0 to 360 |
| [`SwellHeight`](#swellheight) | `SwellHeight` | number | m | 0 to 13 |
| [`CodendMesh`](#codendmesh) | `CodendMesh` | number | mm | 9 to 100 |
| [`EEZ`](#eez) | `EEZ` | text |  |  |
| [`NMArea`](#nmarea) | `NMArea` | text |  |  |
| [`DateofCalculation`](#dateofcalculation) | `DateofCalculation` | date |  | 2015-11-27 to Inf |

## Field by field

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

**Known issue.** 2,026 of 75,310 LT rows (2.7%) do not match any HH haul
on the composite key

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

### Year

Never renamed · number (ordered) · expected 1965 to 2026 · part of the
haul key · expected on every record

Cruise year (YYYY)

**Known issue.** 2,026 of 75,310 LT rows (2.7%) do not match any HH haul
on the composite key

Evidence and curation notes

**Where ICES's sources differ:** Spreadsheet DataType 'char' disagrees
with the live WSDL type (served as 'number'); the WSDL type is kept – it
is what the service actually returns.

### Platform

Legacy name `Ship` · text · part of the haul key · expected on every
record

SeaDataNet Ship and Platform Codes

**Known issue.** 2,026 of 75,310 LT rows (2.7%) do not match any HH haul
on the composite key

Evidence and curation notes

110 distinct values in HH's archive; SeaDataNet ship/platform codes, an
open list, not a fixed enum.

### Gear

Never renamed · code · part of the haul key · expected on every record

Gear type code

**Known issue.** 2,026 of 75,310 LT rows (2.7%) do not match any HH haul
on the composite key

14 codes

| Code    | Meaning                                     |
|---------|---------------------------------------------|
| `BAK`   | Baka trawl                                  |
| `BT4A`  | Four m Beam trawl, aft                      |
| `BT4AI` | Four m Beam trawl, aft - in IrishSea q3 BTS |
| `BT4P`  | Four m Beam Trawl, port                     |
| `BT4S`  | Four m Beam Trawl, starboard                |
| `BT6`   | Beam trawl 6 meters                         |
| `BT7`   | Seven m Beam trawl                          |
| `BT8`   | Eight m Beam trawl                          |
| `GOV`   | GOV Trawl                                   |
| `JTDS`  | Jackson Trawl Downscaled                    |
| `NCT`   | Norwegian Campell Trawl 1800/96             |
| `PORB`  | Porcupine Baka                              |
| `TVL`   | Large TV trawl                              |
| `TVS`   | Small TV trawl                              |

Evidence and curation notes

All 99 active icesVocab Gear Type codes (deprecated code OTG excluded).
55 confirmed used in DATRAS archive; 44 additional codes are valid ICES
definitions (may be used in future submissions or by other surveys).
Each code has a full description in icesVocab. Validation: enum
restricts submissions to these codes. values: restricted to the 14
code(s) observed in this table's published archive (icesVocab's Gear
defines 99 in total). A value outside this list in new data fails D04
enum validation and needs review: data error or a genuinely new code.

### Country

Never renamed · text · part of the haul key · expected on every record

ISO 3166 country codes and region codes used by ICES

**Known issue.** 2,026 of 75,310 LT rows (2.7%) do not match any HH haul
on the composite key

Evidence and curation notes

22 distinct values in HH's archive; 'GB-SCT' illustrates that this is
ISO 3166 codes PLUS ICES's own sub-national region codes (per the
field's own description), not plain ISO 3166 alone. icesVocab DOES
resolve a 'TS_Country' key by name but it's a false lead too, same as
Survey above: its 25 codes are 3-letter (e.g. 'BEL', 'DEN', 'ENG'), a
different scheme entirely from this field's own 2-letter-plus-region
codes – confirmed by checking real codes against it directly. Not used.

### StationName

Legacy name `StNo` · text · part of the haul key · expected on every
record

Station number. National coding system, not defined by ICES.

**Known issue.** 2,026 of 75,310 LT rows (2.7%) do not match any HH haul
on the composite key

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

### ShootLatitude

Legacy name `ShootLat` · number · unit decimal degrees · expected
36.0013 to 76.2117

Decimal latitude position on the shooting location

Evidence and curation notes

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### ShootLongitude

Legacy name `ShootLong` · number · unit decimal degrees · expected
-67.7115 to 24.4333

Decimal longitude position on the shooting location

Evidence and curation notes

A genuine value of exactly -9.0000 degrees (9 deg W, an ordinary DATRAS
longitude off Ireland/Iberia) would be indistinguishable from missing
here: icesDatras's fetch pipeline scrubs literal -9 to NA for every
numeric column, not just where -9 is a documented sentinel.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### HaulLatitude

Legacy name `HaulLat` · number · unit decimal degrees · expected 36.0013
to 65

Decimal latitude position on the hauling location

Evidence and curation notes

3 rows record exactly 0 degrees (the equator), categorically outside any
DATRAS survey area – excluded; the lower bound instead matches
ShootLat's own clean minimum for the same archive.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### HaulLongitude

Legacy name `HaulLong` · number · unit decimal degrees · expected
-67.6762 to 45.8753

Decimal longitude position on the hauling location

Evidence and curation notes

Same -9-as-missing caveat as ShootLong above (0 degrees, the Prime
Meridian, is a genuine North Sea value here and is kept).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### OSPARArea

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

OSPAR maritime area code (Roman-numeral regions); 4 distinct values
observed, 14,498 of 79,451 rows unpopulated. No description present to
confirm whether this is the complete official OSPAR region set.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### MSFDArea

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

Marine Strategy Framework Directive region name; only 2 distinct values
observed, 4,295 of 79,451 rows unpopulated. The EU MSFD framework has
more than two regions overall – DATRAS's own survey coverage may simply
never reach the others, so not treated as a closed/exhaustive set.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### BottomDepth

Never renamed · number · unit m · expected 1 to 3098

Sampling depth in metres, measured from the water surface.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): 163 of 79,451 rows
(0.21%), 0 true nulls as submitted; null in the published archive. Not a
rename – BottomDepth is already the raw ICES field name in LT's archive.
It sits alongside this table's own separate Depth field, byte-for-byte
identical to it (see Depth's own details): a known ICES-side redundancy,
not a rename relationship (see Issue 6 in the issues report).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Distance

Never renamed · number · unit m · expected 0 to 59995

Distance in metres between haul start and haul end point.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 25,874/150,217
rows (17.22%), LT 2,707/79,451 rows (3.41%), 0 true nulls as submitted,
so these counts are the -9s, stripped to null in the published archive.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### DoorSpread

Never renamed · number · unit m · expected 1 to 250

Mean value in metres of door spread measurements.

Evidence and curation notes

0m (9 rows) is excluded as a placeholder – a rigged, towing trawl cannot
have zero door spread. Three single-occurrence values (762, 767, 778m)
sit far above everything else in the archive (next highest is 250m) and
are treated as data-entry errors, excluded; a real, well-populated value
at 3.6m (1128 rows, likely a fixed beam-trawl spread) is kept. -9 is the
ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 85,063/150,217
rows (56.63%), LT 34,982/79,451 rows (44.03%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – already excluded by the range above.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### WingSpread

Never renamed · number · unit m · expected 4 to 50

Mean value in metres of wing spread measurements. For more details see
the manual.

Evidence and curation notes

0m (9 rows), 1.8m and 2m (1 row each) are excluded as below any value
with real support – a well-populated cluster starts at 4m (1074 rows,
likely a fixed beam-trawl spread). 142m (1 row) sits far above the
next-highest real value (50m) and is treated as a data-entry error,
excluded. -9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 104,295/150,217
rows (69.43%), LT 46,821/79,451 rows (58.93%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – already excluded by the range above.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### LTREF

Never renamed · code · expected on every record

Reference code of the list used for categorizing litter. See LTREF in
ICES vocabulary for options

3 codes

| Code        | Meaning                                             |
|-------------|-----------------------------------------------------|
| `C-TS-REV`  | Revised CEFAS Trawl Litter Survey parameters (2013) |
| `C-TS-REV2` | Revised CEFAS Trawl Litter Survey parameters (2023) |
| `RECO-LT`   | ICES RECO litter list                               |

Evidence and curation notes

icesVocab's own 'LTREF' key (no TS\_/AC\_ prefix – a DATRAS-local
scheme, not the general TS\_ domain) resolves this as a controlled
12-code litter-reference list. Against the real LT archive: only 3 of 12
codes in use, 0 real values outside the vocab. values: restricted to the
3 code(s) observed in this table's published archive (icesVocab's LTREF
defines 12 in total). A value outside this list in new data fails D04
enum validation and needs review: data error or a genuinely new code.

**ICES's own description:** Litter reference list.

### PARAM

Never renamed · text · expected on every record

*ICES publishes no description of this field.*

**Known issue.** 6 real codes (A2, A3, A5, A6, A7, A14) do not appear in
icesVocab's own PARAM code list under any description, despite being
common real values.

Evidence and curation notes

Litter parameter/category code, no description present. icesVocab
resolves a PARAM list – 'LT-TOT'='Litter - total' confirmed there among
1,938 total codes – but 'A2'/'A3'/'A5'/'A6'/'A7'/'A14' do NOT appear in
it under any description, despite being common real values here. A real
discrepancy between this archive's own PARAM usage and icesVocab's
published list. Not retyped enum regardless: 1,938 codes is far past the
seed's VOCAB_CODE_LIMIT of 20. 49 distinct values, 2 of 79,451 rows
unpopulated.

**ICES's own description:** Refer to http://vocab.ices.dk/ for the
complete list of codes for the given LTREF

### LTSZC

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

Litter size class code (mix of letter and numeric codes), no description
present. icesVocab's LTSZC list confirms all five: 'A'='squared
centimetre \<5\*5cm=25cm2' through 'D'='\<50\*50cm=2500cm2' (area-based
classes), '13'='centimetre 15-49.99cm' (a length-based class) – two
different measurement bases coexisting under one code list. 23 of 41
official codes observed here; not retyped enum since 41 exceeds the
seed's VOCAB_CODE_LIMIT of 20. Of 79,451 rows: the -9 sentinel accounts
for 16,508 rows (20.78%) – 0 true nulls as submitted; null in the
published archive.

**ICES's own description:** Litter size category

### UnitWeight

Legacy name `UnitWgt` · text

*ICES publishes no description of this field.*

Evidence and curation notes

Unit of the sibling LT_Weight field (see LT_Weight's own details below);
exactly 2 real values observed (kg/haul, g/haul). No description present
to confirm this is the complete valid unit set. Of 79,451 rows: the -9
sentinel accounts for 4,256 rows (5.36%) – 0 true nulls as submitted;
null in the published archive.

**ICES's own description:** Units used for reporting the next field

### LT_Weight

Never renamed · number · expected 0 to 1600000

Weight of the litter category in units specified by the previous field

Evidence and curation notes

Unit varies by the sibling UnitWgt field (kg/haul for 46,673 rows,
g/haul for 24,383, unspecified for 276), so no fixed units here. Two
exclusions: -99 (3 rows, kg/haul) as an isolated sentinel-like anomaly,
and 46,318,000 (1 row, g/haul) as a lone outlier roughly 29x the
next-highest real value (1,600,000) – an implausible ~46 tonnes of
litter in one haul, almost certainly a data-entry error. The rest of the
g/haul group's own large values (up to 1,600,000g = 1.6 tonnes) are
kept: rare, but large litter catches (e.g. old fishing gear, major
debris items) are plausible.

**ICES's own description:** Litter weight, see prev. field for units

### UnitItem

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

Unit of the sibling LT_Items field (see LT_Items's own details below);
only one real value ever observed – a single example, not five, because
no second real value exists in the archive to show. Of 79,451 rows, -9
accounts for exactly 36 rows – 0 true nulls as submitted; null in the
published archive.

**ICES's own description:** Units used for reporting the next field

### LT_Items

Never renamed · number · expected 0 to 2323

"Number of items within the given litter category (by type, size, and
additional parameters) in units specified by the previous field"

Evidence and curation notes

UnitItem is 'items/haul' for all but 36 of 79,451 rows (those 36 its own
-9s, now null); LT_Items itself is populated in 76,882 of 79,451 rows,
2,569 null – effectively a fixed count, no exclusions needed: no
isolated outlier or repeating marker pattern, just a smooth decline from
the max.

**ICES's own description:** Number of litter items, see prev. field for
units

### LTSRC

Never renamed · code

If the source of litter origin is posible to identify, the appropriate
option should be reported here.

15 codes

| Code   | Meaning                                              |
|--------|------------------------------------------------------|
| `LB`   | Land based                                           |
| `LBF`  | Land based - landfill                                |
| `LBI`  | Land based - industry                                |
| `LBM`  | Land based - medical                                 |
| `LBS`  | Land based - sewage related waste                    |
| `LBT`  | Land based - tourism                                 |
| `OB`   | Ocean based                                          |
| `sba`  | Observed in the archive; not documented in icesVocab |
| `SBF`  | Sea based - fisheries                                |
| `SBG`  | Sea based - offshore gas and oil                     |
| `SBMR` | Sea based - military/research                        |
| `SBR`  | Sea based - recreational                             |
| `SBS`  | Sea based - shipping                                 |
| `SBT`  | Sea based - transport                                |
| `UNK`  | Unknown                                              |

Evidence and curation notes

79,451 rows: -9 (35,946, null in the published archive), UNK (31,122),
SBF (11,320), and 12 other codes populate the rest. 1 row carries
lowercase 'sba' instead of the declared 'SBA' code – a real submitter
case slip, not a separate value. icesVocab's own 'LTSRC' key (no
TS\_/AC\_ prefix, same local-scheme pattern as LTREF) resolves this as a
controlled 17-code litter-source list. Against the real LT archive: 16
of 17 codes have an exact match; the 17th (SBA, aquaculture) is exactly
the case-slip already noted above (1 row, lowercase 'sba') –
functionally represented, just not exact-case. values: restricted to the
15 code(s) observed in this table's published archive (icesVocab's LTSRC
defines 17 in total); observed but not documented in icesVocab: sba. A
value outside this list in new data fails D04 enum validation and needs
review: data error or a genuinely new code.

**ICES's own description:** Litter source

### TYPPL

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

Litter (plastic) type code, no description present. icesVocab's TYPPL
list confirms all five: PE=Polyethylene, PET=Polyethylene terephthalate,
PP=Polypropylene, PS=Polystyrene, UPL=Undefined plastic. 6 of 30
official codes observed here; not retyped enum since 30 exceeds the
seed's VOCAB_CODE_LIMIT of 20. Of 79,451 rows: the -9 sentinel is
overwhelmingly dominant (79,289 rows, 99.80%), 0 true nulls as submitted
– the 162 real plastic-type codes are the rare case, not the norm.

**ICES's own description:** Type of polymer

### LTPRP

Never renamed · text

Litter properties that may be deemed important for reporting. Reporting
of multiple codes in this field is allowed.

Evidence and curation notes

Litter property code, no description present. icesVocab's LTPRP list
confirms all five as BASE codes: AO=Attached organisms,
CL1=Colour-None(clear), CL2=Colour-Black, CL4=Colour-Blue,
CL5=Colour-White – only 22 official base codes, but composite codes like
'CL1~AO' also appear in real data (a colour code plus an
attached-organisms flag, tilde-joined), which is why 79 distinct values
are observed here despite only 22 base codes existing – a
combinable/multi-value scheme, not a flat single-select list. Not
retyped enum: even the 22-code base list is past the seed's
VOCAB_CODE_LIMIT of 20, and the combinable form isn't a plain enum shape
regardless. Of 79,451 rows: the -9 sentinel is dominant (58,349 rows,
73.44%) – 0 true nulls as submitted; null in the published archive.

**ICES's own description:** Additional litter properties

### SweepLength

Legacy name `SweepLngt` · number · unit m · expected 0 to 850

Length of sweep in metres. Recommended values depend on survey and
quarter, see survey manuals for further details

Evidence and curation notes

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### GearExceptions

Legacy name `GearEx` · code

Deviations of the standard gear. Depends on survey, see survey manuals
for further details.

7 codes

| Code | Meaning                                              |
|------|------------------------------------------------------|
| `B`  | Bobbins                                              |
| `D`  | Double sweeps                                        |
| `DB` | Double beam, catch from two beam trawls put together |
| `I2` | Groundgear D with 16" bobbins                        |
| `R`  | Rockhopper                                           |
| `S`  | Standard                                             |
| `SB` | Single beam, catch from one beam trawl               |

Evidence and curation notes

icesVocab's TS_GearEx resolves this as a controlled 13-code
gear-exception list (AC_GearExceptions also registered, a 1-code subset
– never the right prefix for a DATRAS field, Issue 8). Against the real
archive: CA uses 11 of 13 codes, HH and HL 9 of 13 each, LT 8 of 13; 0
real values fall outside the vocab in any table. values: restricted to
the 7 code(s) observed in this table's published archive (icesVocab's
TS_GearEx defines 13 in total). A value outside this list in new data
fails D04 enum validation and needs review: data error or a genuinely
new code.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### DoorType

Never renamed · code

Type of door used

5 codes

| Code | Meaning                      |
|------|------------------------------|
| `P`  | Polyvalent                   |
| `T`  | Thyboroen Trawl Doors Type 2 |
| `T4` | Thyboroen Trawl Doors Type 4 |
| `V`  | Vee                          |
| `WR` | Wooden rectangular doors     |

Evidence and curation notes

icesVocab's TS_DoorType resolves this as a controlled 12-code
gear-door-type list (AC_DoorType also registered, never the right prefix
for a DATRAS field – Issue 8). Against the real archive: CA and HH each
use 11 of 12 codes, HL 11 of 12, LT 6 of 12; 0 real values fall outside
the vocab in any table. values: restricted to the 5 code(s) observed in
this table's published archive (icesVocab's TS_DoorType defines 12 in
total). A value outside this list in new data fails D04 enum validation
and needs review: data error or a genuinely new code.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Month

Never renamed · number (ordered) · expected 1 to 12

Sampling month, as part of the calendar date.

Evidence and curation notes

Retyped from enum to number(ordinal) 2026-08-29, for the same reason as
Quarter above: the live WSDL declares this int, the archive stores it
int, and an enum's underlying data must be string-like. The former
values: map ('1' -\> January) is a calendar convention, not
DATRAS-specific knowledge, so dropping it loses nothing. icesVocab's
TS_Month also resolves this field (a bare 'Month' key is separately
registered too, redundant with TS_Month). Against the real archive: HH
uses all 12 codes, LT 11 of 12; 0 real values fall outside the vocab in
either table.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Day

Never renamed · number (ordered) · expected 1 to 31 · expected on every
record

Sampling day, as part of the calendar date

Evidence and curation notes

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### StartTime

Legacy name `TimeShot` · text

Start time (GMT) of haul (HHMM), 4 digits. E.g. 10:15=1015

Evidence and curation notes

1,440 distinct values, always populated (HH 150,217/150,217, LT
79,451/79,451). Field's own description implies a fixed 4-digit HHMM
('E.g. 10:15=1015'); real values are zero-padded to 4 digits (e.g.
'0730', not '730'), confirmed against the full archive: 100% 4-char, 0
true nulls as submitted, so these counts are the -9s, stripped to null
in the published archive. Only present in HH and LT, same as
{StatisticalRectangle or StatRec} below.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### HaulDuration

Legacy name `HaulDur` · number · unit min · expected 1 to 120

Haul duration in minutes. Start time is the moment when the gear settles
at the bottom at the stated towing speed. Stop is defined as the start
of hauling of the gear.

Evidence and curation notes

A haul cannot take zero or negative time; 217 rows recorded as exactly 0
and 2 as negative (-514, -238) are excluded, most likely
unrecorded/placeholder rather than a genuine instantaneous haul. Upper
bound set at 2 hours: DATRAS carries no passive/soak gear, so a longer
tow is highly suspect – observed values run as high as 1470 min with no
repeating marker pattern (i.e. not a clean sentinel, just unreliable).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### StatisticalRectangle

Legacy name `StatRec` · text

Intended ICES statistical area rectangle (0.5 degrees latitude, 1 degree
longitude)

Evidence and curation notes

Real ICES statistical rectangle codes (0.5 deg lat x 1 deg lon grid),
not a fixed enum given the size of the grid – independently corroborated
by ICES's own field-description spreadsheet, which describes this field
via the same geometric grid rule rather than a code list. Only present
in HH and LT – consistent with LT's assessment output joining in a set
of HH-style columns. Of 150,217 HH rows (700 distinct values), -9
accounts for exactly 12,235, stripped to null in the published archive.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Depth

Never renamed · number · unit m · expected 1 to 3098

*ICES publishes no description of this field.*

Evidence and curation notes

Byte-for-byte identical to this table's own BottomDepth across all
79,451 rows (100% populated in both, 0 differences, 0 one-sided nulls) –
a known ICES-side redundancy, not an opus/obus naming quirk (see Issue 6
in the issues report). Given the same type/units/range as BottomDepth
here rather than re-derived independently, since it is BottomDepth.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### HaulValidity

Legacy name `HaulVal` · code

Haul validity code

4 codes

| Code | Meaning                                                   |
|------|-----------------------------------------------------------|
| `A`  | Additional valid stations not used for index calculations |
| `I`  | Invalid haul                                              |
| `N`  | No oxygen (BITS only)                                     |
| `V`  | Valid haul                                                |

Evidence and curation notes

Near-total copy of HH's own HaulVal for the same haul: only 21 of 72,483
matched non-null rows differ (0.03%), a small A\<-\>I swap, negligible.
icesVocab's TS_HaulVal resolves this as a controlled 7-code
haul-validity list. Against the real archive: HH uses 6 of 7 codes, LT 4
of 7; 0 real values fall outside the vocab in either table. values:
restricted to the 4 code(s) observed in this table's published archive
(icesVocab's TS_HaulVal defines 7 in total). A value outside this list
in new data fails D04 enum validation and needs review: data error or a
genuinely new code.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### DataType

Never renamed · code

Specification of the data aggregation in the HL record. C: CPUE (per
hour) data; TotalNo and CatCatchWgt are adjusted per hour trawling. R
(raw), S (subsample of the entire catch): data as recorded during the
cruise, and P (pseudocategory sampling, only used by Scotland).

**`-9` is an answer here**, not a missing value: Invalid hauls.

4 codes

| Code | Meaning                                   |
|------|-------------------------------------------|
| `-9` | Invalid hauls                             |
| `C`  | Data calculated as CPUE (number per hour) |
| `P`  | Pseudocategory sampling                   |
| `R`  | Data by haul                              |

Evidence and curation notes

icesVocab's TS_DataType gives -9 its own specific meaning: 'Invalid
hauls' – not a generic missing-value placeholder like most of this
field's sibling enums (part of a full sweep of every enum field with -9
as a declared code; see articles/technical-notes.qmd). Low prevalence in
both tables that carry it (HH: 40/150,217 rows, 0.03%; LT: 21/79,451,
0.03%) – DataType is sentinel policy 'keep', so these remain literal
-9s. values: restricted to the 4 code(s) observed in this table's
published archive (icesVocab's TS_DataType defines 5 in total). A value
outside this list in new data fails D04 enum validation and needs
review: data error or a genuinely new code.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### NetOpening

Legacy name `Netopening` · number · unit m · expected 0 to 76

Mean value in metres of vertical net opening measurements. For details
see the survey manual.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 76,448/150,217
rows (50.89%), LT 32,465/79,451 rows (40.86%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, not the exception.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Rigging

Never renamed · code

The way the gear is rigged. Rigging depends on survey, see survey
manuals for further details.

8 codes

| Code | Meaning                                                   |
|------|-----------------------------------------------------------|
| `BM` | Bobbin, mixed metal-nylon groundrope                      |
| `F`  | Flip-up rope                                              |
| `FB` | Flip-up rope and chain mat, poly prop net with blinder    |
| `FM` | Flip-up rope and chain mat, standard net with blinder     |
| `FT` | Flip-up rope and tickler chains                           |
| `FW` | Flip-up rope and chain mat, poly prop net without blinder |
| `M`  | Chain mat                                                 |
| `T`  | Tickler chains                                            |

Evidence and curation notes

Mostly a copy of HH's own Rigging for the same haul, but 3,419 of 72,483
matched non-null rows (4.72%) diverge – almost entirely a near-symmetric
swap between just two codes (FB\<-\>FW: 1,978 and 1,441 rows
respectively), consistent with independent recording variance between
HH's haul-time entry and LT's own litter-assessment-time entry, not a
one-directional error. icesVocab's TS_Rigging resolves this as a
controlled 15-code list. Against the real archive: HH uses 13 of 15
codes, LT 9 of 15; 0 real values fall outside the vocab in either table.
values: restricted to the 8 code(s) observed in this table's published
archive (icesVocab's TS_Rigging defines 15 in total). A value outside
this list in new data fails D04 enum validation and needs review: data
error or a genuinely new code.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### Tickler

Never renamed · code

Amount of ticklers connected to the gear.

**`-9` is an answer here**, not a missing value: No ticklers are
allowed.

4 codes

| Code | Meaning                 |
|------|-------------------------|
| `-9` | No ticklers are allowed |
| `0`  | Zero ticklers           |
| `5`  | Five ticklers           |
| `8`  | Eight ticklers          |

Evidence and curation notes

icesVocab's TS_Tickler resolves this as a controlled tickler-chain count
code list (32 active codes: 0-30, plus a '-9'/'no ticklers allowed'
sentinel) – not an open numeric quantity. Against the real archive: HH
shows 10 distinct values (-9, 0, 1, 4, 5, 8, 10, 20, 21, 27) and LT 4
(-9, 0, 5, 8, a subset of HH's own); -9 is the dominant value in both
(78% of HH, 41% of LT), not absent – zero gaps against the vocab's 32
codes, either direction. Live WSDL (getHHdata) declares this field int,
not string – an accepted, permanent M01 divergence between the
WSDL-driven archive and this curated enum spec (see Valid_Aphia's own
note for the general pattern), not a bug to fix by changing either side.
values: restricted to the 4 code(s) observed in this table's published
archive (icesVocab's TS_Tickler defines 32 in total). A value outside
this list in new data fails D04 enum validation and needs review: data
error or a genuinely new code.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### WarpLength

Legacy name `Warplngt` · number · unit m · expected 0 to 4065

Length of warp in metres. Defined by fishing depth. Warp/depth ratio is
depends on survey, for further details see survey manuals.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 54,969/150,217
rows (36.59%), LT 4,149/79,451 rows (5.22%), 0 true nulls as submitted,
so these counts are the -9s, stripped to null in the published archive.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### WarpDiameter

Legacy name `Warpdia` · number · unit mm · expected 16 to 30

Warp diametre in millimetres.

Evidence and curation notes

A dense, well-populated cluster runs 16-21mm and 27-30mm; isolated
single-occurrence values below (1mm x2, 5mm x10, 12mm) and above (39,
56, 85, 88mm) sit apart from it with no comparable support and are
treated as data-entry errors, excluded here. -9 is the ICES-wide
sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 85,694/150,217
rows (57.05%), LT 42,328/79,451 rows (53.28%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, not the exception
(already excluded by the range above, \[16,30\]).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### WarpDensity

Legacy name `WarpDen` · number · unit kg/m · expected 0 to 26

Warp weight in kg per linear meter of warp. See survey manuals for more
information.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 144,217/150,217
rows (96.01%), LT 73,539/79,451 rows (92.56%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, not the exception.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### DoorSurface

Never renamed · number · unit m2 · expected 0 to 20.2

Door surface area in square metres.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 80,860/150,217
rows (53.83%), LT 37,944/79,451 rows (47.76%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### DoorWeight

Legacy name `DoorWgt` · number · unit kg · expected 0 to 1720

Door weight in kilograms.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 78,068/150,217
rows (51.97%), LT 37,471/79,451 rows (47.16%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### TowDirection

Legacy name `TowDir` · number · unit degrees · expected 0 to 360

Direction of towing in degrees. 360=direction from south to north.

Evidence and curation notes

999 (3 rows) reads as an undocumented out-of-domain 'not recorded'
marker, the same pattern confirmed for WindDir below. A further cluster
– 450 deg (62 rows), 520(5), 460(5), 540(3), 510, 564, 702 (1 each) –
divided by 10 becomes ordinary bearings (45.0, 52.0, 46.0, 54.0, 51.0,
56.4, 70.2 deg). Both groups are outside the documented 0-360 domain and
excluded here. -9 is the ICES-wide sanctioned 'no information'
convention (data-raw/audit/build_field_description_snapshot.R): HH
51,855/150,217 rows (34.52%), LT 6,851/79,451 rows (8.62%), 0 true nulls
as submitted, so these counts are the -9s, stripped to null in the
published archive – already excluded by the range above.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### SpeedGround

Legacy name `GroundSpeed` · number · unit knots · expected 0 to 10

Ground speed of towing in knots. Recommended speed depends on survey,
see survey manuals for more details

Evidence and curation notes

Ceiling is a domain judgment (real trawling ground speed), not an
observed cluster boundary – observed values run 10.8 up to a 99.9 marker
with no clean gap, all excluded. -9 is the ICES-wide sanctioned 'no
information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 58,306/150,217
rows (38.81%), LT 14,867/79,451 rows (18.71%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – already excluded by the range above.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### SpeedWater

Never renamed · number · unit knots · expected 0 to 22

Trawl speed on water in knots.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 134,829/150,217
rows (89.76%), LT 67,354/79,451 rows (84.77%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, not the exception.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### WindDirection

Legacy name `WindDir` · number · unit degrees · expected -1 to 360

Direction of wind in degrees. Calm = 0, direction from north to south =
360, varying direction = -1

Evidence and curation notes

-1 is documented ('varying direction'). 999 (57 rows) reads as an
undocumented out-of-domain 'not recorded' marker; a handful of further
single-occurrence values just above 360 (711, 504, 420, 365, 361) are
also excluded. -9 is ALSO present and is the ICES-wide sanctioned 'no
information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 41,830/150,217
rows (27.85%), LT 12,326/79,451 rows (15.51%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – already excluded by the range above (unlike -1,
which the range explicitly keeps).

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### WindSpeed

Never renamed · number · unit m/s · expected 0 to 28

Speed of wind in metres/sec.

Evidence and curation notes

Ceiling follows the Beaufort 10 upper bound (28.4 m/s, storm force) – no
vessel would be actively trawling above this. Excluding the -9 sentinel:
HH 1,407 of 106,109 real measurements (1.33%) exceed it, up to a max of
342 m/s; LT 1,149 of 64,985 (1.77%), up to 77 m/s. Both tail off
smoothly, consistent with a real distribution below and noise above.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### SwellDirection

Legacy name `SwellDir` · number · unit degrees · expected 0 to 360

Direction of swell in degrees. No movement=0, direction from south to
north = 360, varying direction = -1

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 123,921/150,217
rows (82.49%), LT 52,150/79,451 rows (65.64%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, not the exception.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### SwellHeight

Never renamed · number · unit m · expected 0 to 13

Height of (swell) waves, in metres

**Known issue.** icesVocab declares this field an enum (codes
H/L/M/N/NR/VH, an unprefixed 'SwellHeight' key); real archive data in
both tables is continuous numeric, not categorical codes.

Evidence and curation notes

See known issue swell_height_type_mismatch (DATRAS-known-issues.yaml,
not yet filed): Same known issue as HH's own SwellHeight above
(icesVocab declares a single unprefixed 'SwellHeight' key, an enum of
H/L/M/N/NR/VH height classes – the seed stage applies it here too since
the key resolves the same way for LT). This field is not independently
observed by LT: it is HH's own SwellHeight, recorded again on the LT
record for the same haul – joining LT to HH on the full 8-field
composite key, 38,100 of 38,100 rows where both are non-null carry an
identical value, zero exceptions. Range, exclusion boundary, and
evidence (including the WindSpeed co-parameter check) are therefore
HH's, not independently re-derived here – see HH's own SwellHeight entry
above for the full reasoning.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### CodendMesh

Never renamed · number · unit mm · expected 9 to 100

Codend mesh size in mm

Evidence and curation notes

0mm (202 rows) excluded as a placeholder – a codend by definition has
some mesh size. 250mm (1 row) sits far above the next-highest real value
(100mm, 644 rows) and is treated as a data-entry error, excluded. -9 is
the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 107,827/150,217
rows (71.78%), LT 55,200/79,451 rows (69.48%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, already excluded by
the range above.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### EEZ

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

Exclusive Economic Zone name, no description present. 19 distinct
values, 162 of 79,451 rows unpopulated. Not treated as a closed set –
EEZ coverage in a wider archive could plausibly include zones absent
from this one.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### NMArea

Never renamed · text

*ICES publishes no description of this field.*

Evidence and curation notes

National 12-nautical-mile zone name (sibling concept to EEZ above), no
description present. 17 distinct values, 53,303 of 79,451 rows
unpopulated. Not treated as a closed set, same reasoning as EEZ.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.

### DateofCalculation

Never renamed · date · expected 2015-11-27 to Inf

*ICES publishes no description of this field.*

Evidence and curation notes

See known issue dateofcalculation_type_mismatch
(DATRAS-known-issues.yaml, not yet filed): ICES's WSDL declares this
field character for LT's own retrieval operation
(getLitterAssessmentOutput), while HH/HL/CA's own operations all declare
it int/decimal – but real LT data is the identical 8-digit YYYYMMDD
stamp (e.g. "20260625"), just returned as a string by that one
operation. Digit order (month before day) is consistent with HH/HL/CA.
Same open-upper-bound, ICES-Datacenter-inserted basis as HH/HL/CA's
DateofCalculation, but this table's OWN verified minimum (2015-11-27) is
genuinely years later than theirs (2012-04-19) – consistent with
LT/litter reporting being a newer addition to DATRAS than the main
haul/length/age exchange.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.
