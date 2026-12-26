# HH: haul information

Each HH record is one haul. The other three tables refer to it through
eight fields: `Survey`, `Year`, `Quarter`, `Country`, `Platform`,
`Gear`, `StationName` and `HaulNumber`.

`DataType` belongs to the haul but decides how the numbers in HL are to
be read, so HL can rarely be used without HH.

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
| [`Month`](#month) | `Month` | number (ordered) |  | 1 to 12 |
| [`Day`](#day) | `Day` | number (ordered) |  | 1 to 31 |
| [`StartTime`](#starttime) | `TimeShot` | text |  |  |
| [`DepthStratum`](#depthstratum) | `DepthStratum` | text |  |  |
| [`HaulDuration`](#haulduration) | `HaulDur` | number | min | 1 to 120 |
| [`DayNight`](#daynight) | `DayNight` | code |  |  |
| [`ShootLatitude`](#shootlatitude) | `ShootLat` | number | decimal degrees | 36.0013 to 76.2117 |
| [`ShootLongitude`](#shootlongitude) | `ShootLong` | number | decimal degrees | -67.7115 to 24.4333 |
| [`HaulLatitude`](#haullatitude) | `HaulLat` | number | decimal degrees | 36.0013 to 65 |
| [`HaulLongitude`](#haullongitude) | `HaulLong` | number | decimal degrees | -67.6762 to 45.8753 |
| [`StatisticalRectangle`](#statisticalrectangle) | `StatRec` | text |  |  |
| [`BottomDepth`](#bottomdepth) | `Depth` | number | m | 1 to 3098 |
| [`HaulValidity`](#haulvalidity) | `HaulVal` | code |  |  |
| [`HydrographicStationID`](#hydrographicstationid) | `HydroStNo` | text |  |  |
| [`StandardSpeciesCode`](#standardspeciescode) | `StdSpecRecCode` | code |  |  |
| [`BycatchSpeciesCode`](#bycatchspeciescode) | `BySpecRecCode` | code |  |  |
| [`DataType`](#datatype) | `DataType` | code |  |  |
| [`NetOpening`](#netopening) | `Netopening` | number | m | 0 to 76 |
| [`Rigging`](#rigging) | `Rigging` | code |  |  |
| [`Tickler`](#tickler) | `Tickler` | code |  |  |
| [`Distance`](#distance) | `Distance` | number | m | 0 to 59995 |
| [`WarpLength`](#warplength) | `Warplngt` | number | m | 0 to 4065 |
| [`WarpDiameter`](#warpdiameter) | `Warpdia` | number | mm | 16 to 30 |
| [`WarpDensity`](#warpdensity) | `WarpDen` | number | kg/m | 0 to 26 |
| [`DoorSurface`](#doorsurface) | `DoorSurface` | number | m2 | 0 to 20.2 |
| [`DoorWeight`](#doorweight) | `DoorWgt` | number | kg | 0 to 1720 |
| [`DoorSpread`](#doorspread) | `DoorSpread` | number | m | 1 to 250 |
| [`WingSpread`](#wingspread) | `WingSpread` | number | m | 4 to 50 |
| [`Buoyancy`](#buoyancy) | `Buoyancy` | number | kg | 0 to 398 |
| [`KiteArea`](#kitearea) | `KiteDim` | number | m2 | 0 to 1 |
| [`GroundRopeWeight`](#groundropeweight) | `WgtGroundRope` | number | kg | 0 to 2212 |
| [`TowDirection`](#towdirection) | `TowDir` | number | degrees | 0 to 360 |
| [`SpeedGround`](#speedground) | `GroundSpeed` | number | knots | 0 to 10 |
| [`SpeedWater`](#speedwater) | `SpeedWater` | number | knots | 0 to 22 |
| [`SurfaceCurrentDirection`](#surfacecurrentdirection) | `SurCurDir` | number | degrees | 0 to 360 |
| [`SurfaceCurrentSpeed`](#surfacecurrentspeed) | `SurCurSpeed` | number | m/s | 0 to 9.3 |
| [`BottomCurrentDirection`](#bottomcurrentdirection) | `BotCurDir` | number | degrees | 0 to 359 |
| [`BottomCurrentSpeed`](#bottomcurrentspeed) | `BotCurSpeed` | number | m/s | 0 to 9.9 |
| [`WindDirection`](#winddirection) | `WindDir` | number | degrees | -1 to 360 |
| [`WindSpeed`](#windspeed) | `WindSpeed` | number | m/s | 0 to 28 |
| [`SwellDirection`](#swelldirection) | `SwellDir` | number | degrees | 0 to 360 |
| [`SwellHeight`](#swellheight) | `SwellHeight` | number | m | 0 to 13 |
| [`SurfaceTemperature`](#surfacetemperature) | `SurTemp` | number | degC | -1.5 to 36 |
| [`BottomTemperature`](#bottomtemperature) | `BotTemp` | number | degC | -1 to 35.4 |
| [`SurfaceSalinity`](#surfacesalinity) | `SurSal` | number | PSU | 0 to 38.52 |
| [`BottomSalinity`](#bottomsalinity) | `BotSal` | number | PSU | 3.13 to 39.93 |
| [`ThermoCline`](#thermocline) | `ThermoCline` | code |  |  |
| [`ThermoClineDepth`](#thermoclinedepth) | `ThClineDepth` | number | m | 0 to 90 |
| [`CodendMesh`](#codendmesh) | `CodendMesh` | number | mm | 9 to 100 |
| [`SecchiDepth`](#secchidepth) | `SecchiDepth` | number | m | 0 to 9 |
| [`Turbidity`](#turbidity) | `Turbidity` | number | NTU | 0 to 0 |
| [`TidePhase`](#tidephase) | `TidePhase` | number | min | -540 to 780 |
| [`TideSpeed`](#tidespeed) | `TideSpeed` | number | m/s | 0 to 7 |
| [`PelagicSamplingType`](#pelagicsamplingtype) | `PelSampType` | code |  |  |
| [`MinTrawlDepth`](#mintrawldepth) | `MinTrawlDepth` | number | m | 0 to 699 |
| [`MaxTrawlDepth`](#maxtrawldepth) | `MaxTrawlDepth` | number | m | 0 to 712 |
| [`DateofCalculation`](#dateofcalculation) | `DateofCalculation` | date |  | 2012-04-19 to Inf |

## Field by field

### RecordHeader

Legacy name `RecordType` · code · expected on every record

Definition of the data type recorded, affecting the layout of the data
fields included on that record. HH=Haul Information, HL=Length Frequency
Distribution, CA=individual fish recordings with biological information,
LT= Litter data records

1 code

| Code | Meaning          |
|------|------------------|
| `HH` | Haul Information |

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

### Month

Never renamed · number (ordered) · expected 1 to 12 · expected on every
record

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

### Day

Never renamed · number (ordered) · expected 1 to 31 · expected on every
record

Sampling day, as part of the calendar date

### StartTime

Legacy name `TimeShot` · text · expected on every record

Start time (GMT) of haul (HHMM), 4 digits. E.g. 10:15=1015

Evidence and curation notes

1,440 distinct values, always populated (HH 150,217/150,217, LT
79,451/79,451). Field's own description implies a fixed 4-digit HHMM
('E.g. 10:15=1015'); real values are zero-padded to 4 digits (e.g.
'0730', not '730'), confirmed against the full archive: 100% 4-char, 0
true nulls as submitted, so these counts are the -9s, stripped to null
in the published archive. Only present in HH and LT, same as
{StatisticalRectangle or StatRec} below.

### DepthStratum

Never renamed · text

Depth stratum in classes. Depth strata are survey specific, see survey
manuals for details.

Evidence and curation notes

Field's own description says depth strata are survey-specific, not an
ICES-wide vocabulary – examples illustrate the shape seen in practice
(mix of letter-prefixed and bare-number codes), not an exhaustive
domain. Of 150,217 rows: the -9 sentinel is dominant (74,465 rows,
49.57%) – 0 true nulls as submitted, so this count is the -9s, stripped
to null in the published archive.

### HaulDuration

Legacy name `HaulDur` · number · unit min · expected 1 to 120 · expected
on every record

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

### DayNight

Never renamed · code · expected on every record

Timing of sampling: at daytime or at night. See survey manuals for
further details

2 codes

| Code | Meaning |
|------|---------|
| `D`  | Day     |
| `N`  | Night   |

Evidence and curation notes

icesVocab's TS_DayNight resolves this as a controlled 2-code list.
Against the real HH archive: both codes in use, a clean bidirectional
match.

### ShootLatitude

Legacy name `ShootLat` · number · unit decimal degrees · expected
36.0013 to 76.2117 · expected on every record

Decimal latitude position on the shooting location

### ShootLongitude

Legacy name `ShootLong` · number · unit decimal degrees · expected
-67.7115 to 24.4333 · expected on every record

Decimal longitude position on the shooting location

Evidence and curation notes

A genuine value of exactly -9.0000 degrees (9 deg W, an ordinary DATRAS
longitude off Ireland/Iberia) would be indistinguishable from missing
here: icesDatras's fetch pipeline scrubs literal -9 to NA for every
numeric column, not just where -9 is a documented sentinel.

### HaulLatitude

Legacy name `HaulLat` · number · unit decimal degrees · expected 36.0013
to 65

Decimal latitude position on the hauling location

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

3 rows record exactly 0 degrees (the equator), categorically outside any
DATRAS survey area – excluded; the lower bound instead matches
ShootLat's own clean minimum for the same archive.

### HaulLongitude

Legacy name `HaulLong` · number · unit decimal degrees · expected
-67.6762 to 45.8753

Decimal longitude position on the hauling location

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

Same -9-as-missing caveat as ShootLong above (0 degrees, the Prime
Meridian, is a genuine North Sea value here and is kept).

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

### BottomDepth

Legacy name `Depth` · number · unit m · expected 1 to 3098

Sampling depth in metres, measured from the water surface.

ICES documents this field as mandatory, but the archive has records
without it.

### HaulValidity

Legacy name `HaulVal` · code · expected on every record

Haul validity code

6 codes

| Code | Meaning                                                   |
|------|-----------------------------------------------------------|
| `A`  | Additional valid stations not used for index calculations |
| `C`  | Calibrated (BITS only)                                    |
| `I`  | Invalid haul                                              |
| `M`  | Pelagic Midwater Trawl (BITS only)                        |
| `N`  | No oxygen (BITS only)                                     |
| `V`  | Valid haul                                                |

Evidence and curation notes

icesVocab's TS_HaulVal resolves this as a controlled 7-code
haul-validity list. Against the real archive: HH uses 6 of 7 codes, LT 4
of 7; 0 real values fall outside the vocab in either table. values:
restricted to the 6 code(s) observed in this table's published archive
(icesVocab's TS_HaulVal defines 7 in total). A value outside this list
in new data fails D04 enum validation and needs review: data error or a
genuinely new code.

### HydrographicStationID

Legacy name `HydroStNo` · text

The national hydrographic station number. If possible, align with
information submitted to ocean.ices.dk

Evidence and curation notes

National station numbering (field's own description), so examples are
illustrative only, not an exhaustive domain. '88888888' recurs and reads
like an undocumented all-8s placeholder/sentinel (the same kind of
pattern seen elsewhere in HH, e.g. HaulDuration's zeros) rather than a
real station ID, but is kept in `examples` (unlike a `range` exclusion,
`examples` isn't a validity gate) since a reader should know it's a real
recurring value. Of 150,217 rows: 0 true nulls as submitted – 72,526
(48.28%) carry either the -9 sentinel (70,891, stripped to null in the
published archive) or the 88888888 placeholder (1,635, retained as a
real code), the rest a real station ID.

### StandardSpeciesCode

Legacy name `StdSpecRecCode` · code · expected on every record

Information on the whether standard species have been recorded. Standard
species depend on survey, see survey manuals for details.

4 codes

| Code | Meaning                              |
|------|--------------------------------------|
| `0`  | No standard species recorded         |
| `1`  | All standard species recorded        |
| `3`  | Roundfish standard species recorded  |
| `4`  | Individual standard species recorded |

Evidence and curation notes

icesVocab's TS_StdSpecRecCode resolves this as a controlled 5-code list
(0=No standard species recorded, 1=All, 2=Pelagic, 3=Roundfish,
4=Individual standard species recorded). Against the real HH archive: 4
of 5 codes in use, 0 real values outside the vocab. values: restricted
to the 4 code(s) observed in this table's published archive (icesVocab's
TS_StdSpecRecCode defines 5 in total). A value outside this list in new
data fails D04 enum validation and needs review: data error or a
genuinely new code.

### BycatchSpeciesCode

Legacy name `BySpecRecCode` · code · expected on every record

Information on which bycatch species have been recorded.

7 codes

| Code | Meaning                                                        |
|------|----------------------------------------------------------------|
| `0`  | No by-catch species recorded                                   |
| `1`  | Open ended by-catch list - all species, even species complexes |
| `2`  | Closed by-catch list - All species recorded                    |
| `3`  | Closed by-catch list - Gadoid species recorded                 |
| `4`  | Closed by-catch list - Flatfish species recorded               |
| `5`  | Closed by-catch list - Various species recorded                |
| `6`  | Open ended fish species list and limited benthos list          |

Evidence and curation notes

icesVocab's TS_BySpecRecCode resolves this as a controlled 7-code list.
Against the real HH archive: all 7 codes in use, a clean bidirectional
match.

### DataType

Never renamed · code · expected on every record

Specification of the data aggregation in the HL record. C: CPUE (per
hour) data; TotalNo and CatCatchWgt are adjusted per hour trawling. R
(raw), S (subsample of the entire catch): data as recorded during the
cruise, and P (pseudocategory sampling, only used by Scotland).

**`-9` is an answer here**, not a missing value: Invalid hauls.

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

5 codes

| Code | Meaning                                   |
|------|-------------------------------------------|
| `-9` | Invalid hauls                             |
| `C`  | Data calculated as CPUE (number per hour) |
| `P`  | Pseudocategory sampling                   |
| `R`  | Data by haul                              |
| `S`  | Sub sampled data                          |

Evidence and curation notes

icesVocab's TS_DataType gives -9 its own specific meaning: 'Invalid
hauls' – not a generic missing-value placeholder like most of this
field's sibling enums (part of a full sweep of every enum field with -9
as a declared code; see articles/technical-notes.qmd). Low prevalence in
both tables that carry it (HH: 40/150,217 rows, 0.03%; LT: 21/79,451,
0.03%) – DataType is sentinel policy 'keep', so these remain literal
-9s.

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

### Rigging

Never renamed · code

The way the gear is rigged. Rigging depends on survey, see survey
manuals for further details.

12 codes

| Code | Meaning                                                   |
|------|-----------------------------------------------------------|
| `BC` | Bobbin, tickler, chain groundrope                         |
| `BM` | Bobbin, mixed metal-nylon groundrope                      |
| `BN` | Bobbin, nylon groundrope                                  |
| `D`  | Tooth tickler                                             |
| `F`  | Flip-up rope                                              |
| `FB` | Flip-up rope and chain mat, poly prop net with blinder    |
| `FM` | Flip-up rope and chain mat, standard net with blinder     |
| `FT` | Flip-up rope and tickler chains                           |
| `FW` | Flip-up rope and chain mat, poly prop net without blinder |
| `M`  | Chain mat                                                 |
| `T`  | Tickler chains                                            |
| `TS` | Tickler and sumwing                                       |

Evidence and curation notes

icesVocab's TS_Rigging resolves this as a controlled 15-code list.
Against the real archive: HH uses 13 of 15 codes, LT 9 of 15; 0 real
values fall outside the vocab in either table. values: restricted to the
12 code(s) observed in this table's published archive (icesVocab's
TS_Rigging defines 15 in total). A value outside this list in new data
fails D04 enum validation and needs review: data error or a genuinely
new code.

### Tickler

Never renamed · code

Amount of ticklers connected to the gear.

**`-9` is an answer here**, not a missing value: No ticklers are
allowed.

10 codes

| Code | Meaning                 |
|------|-------------------------|
| `-9` | No ticklers are allowed |
| `0`  | Zero ticklers           |
| `1`  | One tickler             |
| `4`  | Four ticklers           |
| `5`  | Five ticklers           |
| `8`  | Eight ticklers          |
| `10` | Ten ticklers            |
| `20` | Twenty ticklers         |
| `21` | Twenty one ticklers     |
| `27` | Twenty seven ticklers   |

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
values: restricted to the 10 code(s) observed in this table's published
archive (icesVocab's TS_Tickler defines 32 in total). A value outside
this list in new data fails D04 enum validation and needs review: data
error or a genuinely new code.

### Distance

Never renamed · number · unit m · expected 0 to 59995

Distance in metres between haul start and haul end point.

ICES documents this field as mandatory, but the archive has records
without it.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 25,874/150,217
rows (17.22%), LT 2,707/79,451 rows (3.41%), 0 true nulls as submitted,
so these counts are the -9s, stripped to null in the published archive.

### WarpLength

Legacy name `Warplngt` · number · unit m · expected 0 to 4065

Length of warp in metres. Defined by fishing depth. Warp/depth ratio is
depends on survey, for further details see survey manuals.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 54,969/150,217
rows (36.59%), LT 4,149/79,451 rows (5.22%), 0 true nulls as submitted,
so these counts are the -9s, stripped to null in the published archive.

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

### DoorSurface

Never renamed · number · unit m2 · expected 0 to 20.2

Door surface area in square metres.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 80,860/150,217
rows (53.83%), LT 37,944/79,451 rows (47.76%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive.

### DoorWeight

Legacy name `DoorWgt` · number · unit kg · expected 0 to 1720

Door weight in kilograms.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 78,068/150,217
rows (51.97%), LT 37,471/79,451 rows (47.16%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive.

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

### Buoyancy

Never renamed · number · unit kg · expected 0 to 398

Total buoyancy of the net floats in kilograms. Recommended values depend
on survey, see survey manuals for further details.

### KiteArea

Legacy name `KiteDim` · number · unit m2 · expected 0 to 1

Kite area in square metres.

Evidence and curation notes

Coarse, equipment-spec values (0, 0.5, 0.7, 0.72, 0.8, 1) rather than a
continuously measured quantity – only 6 distinct values across 30,116
rows.

### GroundRopeWeight

Legacy name `WgtGroundRope` · number · unit kg · expected 0 to 2212

Total weight of the ground rope in kilograms. Recommended weight depends
on survey, see survey manuals for further details.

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

### SpeedWater

Never renamed · number · unit knots · expected 0 to 22

Trawl speed on water in knots.

Evidence and curation notes

-9 is the ICES-wide sanctioned 'no information' convention
(data-raw/audit/build_field_description_snapshot.R): HH 134,829/150,217
rows (89.76%), LT 67,354/79,451 rows (84.77%), 0 true nulls as
submitted, so these counts are the -9s, stripped to null in the
published archive – the modal value in both tables, not the exception.

### SurfaceCurrentDirection

Legacy name `SurCurDir` · number · unit degrees · expected 0 to 360

Surface current direction in degrees. No movement = 0, 360=direction
from south to north.

Evidence and curation notes

Two single-occurrence values just above 360 (392, 390) excluded; the
rest of the archive is densely populated right up to 360.

### SurfaceCurrentSpeed

Legacy name `SurCurSpeed` · number · unit m/s · expected 0 to 9.3

Surface current speed in m/sec.

Evidence and curation notes

99 (marker) and 46.3 and 16 (each a single, isolated occurrence with no
support nearby) excluded; a smoother, better-populated tail resumes at
9.3 (3 rows) and below.

### BottomCurrentDirection

Legacy name `BotCurDir` · number · unit degrees · expected 0 to 359

Bottom current direction in degrees. No movement = 0, 360=direction from
south to north.

### BottomCurrentSpeed

Legacy name `BotCurSpeed` · number · unit m/s · expected 0 to 9.9

Bottom current speed in metres/sec.

Evidence and curation notes

9.9 (1 row) is unusually high for a bottom current and resembles the
'9-family' marker pattern seen elsewhere in HH, but a genuinely fast
tidal-race reading can't be ruled out – kept in range rather than
excluded, unlike the more clear-cut cases above.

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

### WindSpeed

Never renamed · number · unit m/s · expected 0 to 28

Speed of wind in metres/sec.

Evidence and curation notes

Ceiling follows the Beaufort 10 upper bound (28.4 m/s, storm force) – no
vessel would be actively trawling above this. Excluding the -9 sentinel:
HH 1,407 of 106,109 real measurements (1.33%) exceed it, up to a max of
342 m/s; LT 1,149 of 64,985 (1.77%), up to 77 m/s. Both tail off
smoothly, consistent with a real distribution below and noise above.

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

### SwellHeight

Never renamed · number · unit m · expected 0 to 13

Height of (swell) waves, in metres

**Known issue.** icesVocab declares this field an enum (codes
H/L/M/N/NR/VH, an unprefixed 'SwellHeight' key); real archive data in
both tables is continuous numeric, not categorical codes.

Evidence and curation notes

See known issue swell_height_type_mismatch (DATRAS-known-issues.yaml,
not yet filed): icesVocab declares this an enum (codes H/L/M/N/NR/VH for
height classes), but real HH archive data shows this is a measured
quantity, not a categorized class. Of all 150,217 rows: 0 true nulls as
submitted; 112,815 (75.10%) carry the standard DATRAS -9 'not recorded'
sentinel, stripped to null in the published archive; the remaining
37,402 are real, continuous numeric measurements (0-60m). Range set to
0-13m using WindSpeed as an independent co-parameter check: median
WindSpeed rises smoothly with SwellHeight through 13m (8m/24, 9m/26,
10m/22, 12m/28, 13m/24 m/s), consistent with genuine rough-weather
readings, but breaks down sharply above it (15m/5, 16m/8, 20m/4, 25m/13,
30m/7, 60m/16 m/s – implausibly calm for the claimed swell height,
matching the wind speeds already seen at 1.5m/1.6m/2.0m/2.5m/3.0m/6.0m,
the values these look like decimal-shifted versions of). The 23 rows
above 13m are excluded as data-entry errors on this evidence, not
genuine extreme swells.

### SurfaceTemperature

Legacy name `SurTemp` · number · unit degC · expected -1.5 to 36

Temperature at the surface water layer in Celsius degrees.

### BottomTemperature

Legacy name `BotTemp` · number · unit degC · expected -1 to 35.4

Temperature at the bottom water layer in degrees Celsius

### SurfaceSalinity

Legacy name `SurSal` · number · unit PSU · expected 0 to 38.52

Salinity at the surface water layer in Practical Salinity Units (PSU).

### BottomSalinity

Legacy name `BotSal` · number · unit PSU · expected 3.13 to 39.93

Salinity at the bottom water layer in Practical Salinity Units (PSU).

### ThermoCline

Never renamed · code

Indication whether thermocline (min. 2 degrees temperature changes over
10 metres depth) was observed

3 codes

| Code | Meaning                                              |
|------|------------------------------------------------------|
| `N`  | No                                                   |
| `Y`  | Yes                                                  |
| `y`  | Observed in the archive; not documented in icesVocab |

Evidence and curation notes

150,217 rows: 148,985 carry the -9 sentinel (null in the published
archive), 1,062 are 'Y', 167 are 'N', and 3 a lower-case 'y'. 3 rows
carry a lowercase 'y' instead of 'Y' – a real submitter case slip, not a
separate value. icesVocab's TS_ThermoCline resolves this as a controlled
3-code list (-9/N/Y) – fully consistent with the case-slip already noted
above: the archive's only values are exactly these three codes plus the
lowercase 'y' slip, not a genuine 4th value. values: restricted to the 3
code(s) observed in this table's published archive (icesVocab's
TS_ThermoCline defines 3 in total); observed but not documented in
icesVocab: y. A value outside this list in new data fails D04 enum
validation and needs review: data error or a genuinely new code.

### ThermoClineDepth

Legacy name `ThClineDepth` · number · unit m · expected 0 to 90

Depth (metres, measured from water surface) at which the thermocline was
found. Requires Y in Thermocline field.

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

### SecchiDepth

Never renamed · number · unit m · expected 0 to 9

Secchi depth in metres

### Turbidity

Never renamed · number · unit NTU · expected 0 to 0

Turbidity in NTU

Evidence and curation notes

149,675 of 150,217 rows carry the -9 sentinel (null in the published
archive); 0 true nulls as submitted. The remaining 202 rows all carry
exactly 0 – too sparse to characterize a real range beyond that single
value; this reflects what was actually observed, not a claim that
Turbidity never varies.

### TidePhase

Never renamed · number · unit min · expected -540 to 780

Tidal phase in minutes before the next high tide

Evidence and curation notes

Strong clustering at exact-hour multiples (e.g. 660 min: 1095 rows, 600
min: 1093, 540 min: 949) versus sparse off-hour values reads as
providers rounding to the nearest hour, not an error. Separately: a
genuine reading of exactly -9 minutes (9 minutes before high tide) would
be indistinguishable from missing, since icesDatras's fetch pipeline
scrubs literal -9 to NA for every numeric column regardless of whether
-9 is that field's own sentinel.

### TideSpeed

Never renamed · number · unit m/s · expected 0 to 7

Speed of tide in m/s

### PelagicSamplingType

Legacy name `PelSampType` · code

Pelagic trawl sampling type

4 codes

| Code | Meaning |
|----|----|
| `-9` | Not known |
| `1` | Shallower than DSL, in which redfish could be acoustically identified |
| `2` | Shallower than 500m and within DSL |
| `3` | Zones deeper than 500m |

Evidence and curation notes

icesVocab's TS_PelSampType resolves this as a controlled 4-code
pelagic-sampling-type list. Against the real HH archive: only 1 of the 4
codes is actually in use, but that one value is a valid code, not an
outside value.

### MinTrawlDepth

Never renamed · number · unit m · expected 0 to 699

Highest point of the pelagic trawling

Evidence and curation notes

Unit is inferred, not stated in ICES's own field description ('Highest
point of the pelagic trawling') – assumed metres by convention with the
rest of HH's depth fields.

### MaxTrawlDepth

Never renamed · number · unit m · expected 0 to 712

Lowest point of the pelagic trawling

Evidence and curation notes

Same inferred-unit caveat as MinTrawlDepth above.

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
own minimum is years later). A -9 sentinel (11,574 rows, 7.93% of
non-null; already excluded by the lower bound above) reads as the
standard DATRAS 'not recorded' convention for this server-computed field
– not yet (re)calculated for this record.

**Where ICES's sources differ:** Not documented under this name in
ICES's field-description spreadsheet (snapshot
datras_field_descriptions_20260817_075550_52c1a5f5.xlsx). 'Under this
name': the spreadsheet uses ICES's new field names, which do not all
agree with the names ICES's own field-list service documents.
