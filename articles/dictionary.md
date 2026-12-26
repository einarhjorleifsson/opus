# The data dictionary

DATRAS data come as four exchange tables. opus documents all 190 fields
in them:

| Table | What a record holds | Fields | With a code list |
|----|----|----|----|
| [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.md) | Hauls: position, time, gear and conditions | 69 | 13 |
| [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.md) | Length frequencies: numbers by species and length class | 29 | 11 |
| [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.md) | Individual fish: age, length, weight, sex and maturity | 34 | 15 |
| [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.md) | Litter found in the trawl | 58 | 9 |

The codes themselves, and what `-9` means, are in [Codes and
vocabularies](https://einarhjorleifsson.github.io/opus/articles/vocabulary.md).

These pages are made from the dictionary files in the package each time
the site is built. The same dictionary is stored inside each [published
data
file](https://einarhjorleifsson.github.io/opus/articles/archive.md).

## How to read an entry

This is the entry for a haul’s validity:

| Part | For this field | What it tells you |
|----|----|----|
| Name | `HaulValidity` | ICES's current name, used in the published files. |
| Legacy name | `HaulVal` | The name used in older files and in much existing code. |
| Type | code | See the list below. |
| Expected on every record | yes | The field should be filled in. A few records can still lack it. |
| Codes | `A`, `C`, `I`, `M`, `N`, `V` | The values in use. Each is explained in the full entry. |
| Description | Haul validity code | ICES's own wording wherever ICES has one. |

The full entry is [`HaulValidity` under
HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haulvalidity).
Numeric fields have two more parts:

- **Unit**, where there is one. `LengthClass` has none, because its unit
  depends on `LengthCode`.
- **Expected range**, set by looking at the archive. Values outside it
  exist. They are kept in the published files and are worth checking
  before use.

“Evidence and curation notes” holds the reasoning behind an entry, and
what ICES’s own sources say when they differ. Record counts in those
notes were right when the note was written and move as the archive
grows.

### Types

| Type | Meaning |
|----|----|
| code | One of a fixed list of values |
| text | Free text, or an open list such as ship codes |
| number | A measurement or a count |
| number (ordered) | A number with an order but no arithmetic, such as `Quarter` |
| number (identifier) | A number that names something, such as an AphiaID |
| date | A calendar date |

Some codes look like numbers, for example `Tickler`. They are stored as
text.

## Find a field by its legacy name

ICES has given 65 fields a new name. The published files use the new
names throughout. Fields that kept their name are not listed.

| Legacy name | Current name | Tables |
|----|----|----|
| `AgePrepMet` | `AgePreparationMethod` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#agepreparationmethod) |
| `BotCurDir` | `BottomCurrentDirection` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bottomcurrentdirection) |
| `BotCurSpeed` | `BottomCurrentSpeed` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bottomcurrentspeed) |
| `BotSal` | `BottomSalinity` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bottomsalinity) |
| `BotTemp` | `BottomTemperature` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bottomtemperature) |
| `BySpecRecCode` | `BycatchSpeciesCode` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bycatchspeciescode) |
| `CANoAtLngt` | `NumberAtLength` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#numberatlength) |
| `CatCatchWgt` | `SpeciesCategoryWeight` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciescategoryweight) |
| `CatIdentifier` | `SpeciesCategory` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciescategory) |
| `Depth` | `BottomDepth` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bottomdepth) |
| `DevStage` | `DevelopmentStage` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#developmentstage) |
| `DoorWgt` | `DoorWeight` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#doorweight), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#doorweight) |
| `GearEx` | `GearExceptions` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#gearexceptions), [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#gearexceptions), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#gearexceptions), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#gearexceptions) |
| `GenSamp` | `GeneticSamplingFlag` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#geneticsamplingflag) |
| `GroundSpeed` | `SpeedGround` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#speedground), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#speedground) |
| `HaulDur` | `HaulDuration` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haulduration), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#haulduration) |
| `HaulLat` | `HaulLatitude` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haullatitude), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#haullatitude) |
| `HaulLong` | `HaulLongitude` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haullongitude), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#haullongitude) |
| `HaulNo` | `HaulNumber` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haulnumber), [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#haulnumber), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#haulnumber), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#haulnumber) |
| `HaulVal` | `HaulValidity` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haulvalidity), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#haulvalidity) |
| `HLNoAtLngt` | `NumberAtLength` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#numberatlength) |
| `HydroStNo` | `HydrographicStationID` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#hydrographicstationid) |
| `IndWgt` | `IndividualWeight` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#individualweight) |
| `KiteDim` | `KiteArea` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#kitearea) |
| `LenMeasType` | `LengthType` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#lengthtype) |
| `LngtClass` | `LengthClass` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#lengthclass), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#lengthclass) |
| `LngtCode` | `LengthCode` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#lengthcode), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#lengthcode) |
| `Maturity` | `IndividualMaturity` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#individualmaturity) |
| `Netopening` | `NetOpening` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#netopening), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#netopening) |
| `NoMeas` | `SubsampledNumber` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#subsamplednumber) |
| `OtGrading` | `OtolithGrading` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#otolithgrading) |
| `ParSamp` | `ParasiteSamplingFlag` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#parasitesamplingflag) |
| `PelSampType` | `PelagicSamplingType` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#pelagicsamplingtype) |
| `PlusGr` | `AgePlusGroup` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#ageplusgroup) |
| `RecordType` | `RecordHeader` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#recordheader), [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#recordheader), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#recordheader) |
| `Sex` | `IndividualSex` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#individualsex) |
| `Sex` | `SpeciesSex` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciessex) |
| `Ship` | `Platform` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#platform), [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#platform), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#platform), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#platform) |
| `ShootLat` | `ShootLatitude` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#shootlatitude), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#shootlatitude) |
| `ShootLong` | `ShootLongitude` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#shootlongitude), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#shootlongitude) |
| `SpecCode` | `SpeciesCode` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciescode), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#speciescode) |
| `SpecCodeType` | `SpeciesCodeType` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciescodetype), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#speciescodetype) |
| `SpecVal` | `SpeciesValidity` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciesvalidity) |
| `StatRec` | `StatisticalRectangle` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#statisticalrectangle), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#statisticalrectangle) |
| `StdSpecRecCode` | `StandardSpeciesCode` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#standardspeciescode) |
| `StNo` | `StationName` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#stationname), [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#stationname), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#stationname), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#stationname) |
| `StomSamp` | `StomachSamplingFlag` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#stomachsamplingflag) |
| `SubFactor` | `SubsamplingFactor` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#subsamplingfactor) |
| `SubWgt` | `SubsampleWeight` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#subsampleweight) |
| `SurCurDir` | `SurfaceCurrentDirection` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#surfacecurrentdirection) |
| `SurCurSpeed` | `SurfaceCurrentSpeed` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#surfacecurrentspeed) |
| `SurSal` | `SurfaceSalinity` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#surfacesalinity) |
| `SurTemp` | `SurfaceTemperature` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#surfacetemperature) |
| `SweepLngt` | `SweepLength` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#sweeplength), [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#sweeplength), [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#sweeplength), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#sweeplength) |
| `SwellDir` | `SwellDirection` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#swelldirection), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#swelldirection) |
| `ThClineDepth` | `ThermoClineDepth` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#thermoclinedepth) |
| `TimeShot` | `StartTime` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#starttime), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#starttime) |
| `TotalNo` | `TotalNumber` | [HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#totalnumber) |
| `TowDir` | `TowDirection` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#towdirection), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#towdirection) |
| `UnitWgt` | `UnitWeight` | [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#unitweight) |
| `WarpDen` | `WarpDensity` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#warpdensity), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#warpdensity) |
| `Warpdia` | `WarpDiameter` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#warpdiameter), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#warpdiameter) |
| `Warplngt` | `WarpLength` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#warplength), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#warplength) |
| `WgtGroundRope` | `GroundRopeWeight` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#groundropeweight) |
| `WindDir` | `WindDirection` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#winddirection), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#winddirection) |

Legacy `Sex` became two fields, because it held two different things:
[`SpeciesSex`](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciessex)
in HL is the sex of a group of fish in the catch, and
[`IndividualSex`](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#individualsex)
in CA is the sex of one fish.

[`op_rename()`](https://einarhjorleifsson.github.io/opus/reference/op_rename.md)
changes a data frame from one set of names to the other.

## How the tables join

HL, CA and LT each point to a haul in HH through the same eight fields:

`Survey`, `Quarter`, `Country`, `Platform`, `Gear`, `StationName`,
`HaulNumber`, `Year`.

All eight are needed, because a haul number alone is not unique. Two
things to watch for:

- **`StationName` is missing for some hauls.** A join in a database
  treats a missing value as different from every other, so use
  `na_matches = "na"`.
- **Some CA records have no `HaulNumber`** and match no haul
  ([more](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.md)).

[obus](https://einarhjorleifsson.github.io/obus/) adds a single haul
identifier, `.id`, that takes care of the first.

## The dictionary in R

[`op_field_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_field_spec.md)
returns the names and types from the package:

``` r

library(opus)
head(op_field_spec("HL"))
```

      RecordHeader   old_name     new_name            type
    1           HL RecordType RecordHeader            enum
    2           HL     Survey       Survey          string
    3           HL    Quarter      Quarter number(ordinal)
    4           HL    Country      Country          string
    5           HL       Ship     Platform          string
    6           HL       Gear         Gear            enum

[`op_dict()`](https://einarhjorleifsson.github.io/opus/reference/op_dict.md)
and
[`op_enums()`](https://einarhjorleifsson.github.io/opus/reference/op_enums.md)
return the full entries and the codes from a data file; see [Reading the
published
archive](https://einarhjorleifsson.github.io/opus/articles/archive.md).

## The files

The dictionary is a set of YAML files that any language can read:

- [`DATRAS-imbus.yaml`](https://github.com/einarhjorleifsson/opus/blob/main/inst/DATRAS-imbus.yaml)
  is the dictionary shown here, checked against the archive.
- [`DATRAS-ices.yaml`](https://github.com/einarhjorleifsson/opus/blob/main/inst/DATRAS-ices.yaml)
  is what ICES’s own sources say, without corrections.
- [`DATRAS-known-issues.yaml`](https://github.com/einarhjorleifsson/opus/blob/main/inst/DATRAS-known-issues.yaml)
  lists where the two, or the data, disagree.

The first two follow the [data-dict](https://data-dict.tidyverse.org/)
format. Each release of the [published
archive](https://github.com/einarhjorleifsson/mimisbrunnur/releases)
also has a `datras-data-dict.html`: one page to download, with a profile
of the values in every column.

## Terms

- Haul: A single deployment of a trawl net. The primary unit of
  observation in DATRAS: one haul's catch (HH record) is subsampled and
  analyzed into length frequencies (HL) and aged individuals (CA).
- Length-stratified subsample: A subset of fish taken from a haul's
  catch, selected across the full range of observed length classes. Used
  in CA for cost-efficient age sampling without exhaustively aging every
  fish.
- Valid_Aphia: The ICES Datacenter's server-inserted, validated WoRMS
  AphiaID for each species. May differ from SpecCode (submitted value)
  due to ICES corrections or updates to the WoRMS taxonomy.
- DateofCalculation: The timestamp (YYYYMMDD) when the ICES Datacenter
  last recalculated and reprocessed this record. Not submitted by data
  providers; inserted and updated server-side as part of ICES's QC
  workflow.
- Litter Assessment: A qualitative and quantitative survey of marine
  debris (plastics, metal, rubber, natural materials, fishing gear)
  observed in the trawl catch. LT records are a thematic extension
  beyond HH/HL/CA's focus on fishery target species.
- Survey: A coordinated research program that conducts regular sampling
  (e.g., NS-IBTS: North Sea International Bottom Trawl Survey). DATRAS
  is the archive of submissions from many regional surveys with
  different spatial/temporal coverage.
- WoRMS / AphiaID: World Register of Marine Species: the taxonomic
  reference ICES validates submitted species codes against. AphiaID is
  WoRMS's own numeric species identifier – HL/CA's Valid_Aphia field
  carries the ICES Datacenter's server-validated AphiaID, which may
  differ from the submitter's own SpecCode.
- OSPAR: The Convention for the Protection of the Marine Environment of
  the North-East Atlantic, and the regional body it establishes. LT's
  OSPARArea field records which OSPAR region a haul falls within, for
  marine-litter reporting under that convention.
