# Codes and vocabularies

30 DATRAS fields hold codes rather than measurements or text. This page
lists the codes in use with their meanings. For what the fields
themselves are, see [the data
dictionary](https://einarhjorleifsson.github.io/opus/articles/dictionary.md).

## `-9`: missing, or an answer?

DATRAS uses `-9` for “no information”. In the [published
files](https://einarhjorleifsson.github.io/opus/articles/archive.md)
opus has replaced it with a missing value, so that it cannot end up in a
mean.

In 3 fields `-9` is a code with a meaning of its own. There it is left
as it is:

| Field | Tables | Meaning of -9 |
|----|----|----|
| `DataType` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#datatype), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#datatype) | Invalid hauls |
| `Tickler` | [HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#tickler), [LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#tickler) | No ticklers are allowed |
| `AgePlusGroup` | [CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#ageplusgroup) | No plus group |

How common `-9` is does not settle the question: it is the usual value
of `Tickler`, and a real answer there. What settles it is the meaning
ICES publishes for the code. A label such as “Not known” or “Not
available” means missing. A label that opus does not recognise as
“missing” is kept.

``` r

library(opus)
subset(op_sentinel_policy("HH"), action == "keep", c(field, action, label))
```

          field action                   label
    29 DataType   keep           Invalid hauls
    32  Tickler   keep No ticklers are allowed

## The codes

Each list gives the codes in use, and the tables that use them, as of 16
September 2026, when the dictionary was last checked against the
archive. “Also on ICES’s list” are codes that no record used then.

A code in newer data that is not listed for its table is either an error
or newly in use.
[`op_validate_data()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_data.md)
reports such codes in a data file.

### AgePlusGroup

Records with high age categories can be grouped into the Plus group. If
the plus group age is specified, no higher ages can be reported for the
species in the haul.

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#ageplusgroup)
· ICES vocabulary:
[`TS_PlusGr`](https://vocab.ices.dk/services/api/Code/TS_PlusGr)

| Code | Meaning        | Used in |
|------|----------------|---------|
| `-9` | No plus group  | CA      |
| `+`  | Age plus group | CA      |

### AgePreparationMethod

Preparation method of the sampled tissue

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#agepreparationmethod)
· ICES vocabulary:
[`PreparationMethod`](https://vocab.ices.dk/services/api/Code/PreparationMethod)

| Code   | Meaning               | Used in |
|--------|-----------------------|---------|
| `AL`   | Whole untreated       | CA      |
| `ALEt` | Whole in Ethanol      | CA      |
| `ALR`  | Whole in resin        | CA      |
| `BB`   | Broken and burnt      | CA      |
| `Br`   | Broken                | CA      |
| `Se`   | Sectioned             | CA      |
| `SS`   | Sectioned and stained | CA      |

Also on ICES's list: `BK`, `BR`, `CP`, `NO`, `WA`, `WO`.

### AgeSource

Biological sample type

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#agesource)
· ICES vocabulary:
[`SampleType`](https://vocab.ices.dk/services/api/Code/SampleType)

| Code      | Meaning | Used in |
|-----------|---------|---------|
| `otolith` | Otolith | CA      |

Also on ICES's list: `LB`, `OT`, `SC`, `VR`.

### BycatchSpeciesCode

Information on which bycatch species have been recorded.

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#bycatchspeciescode)
· ICES vocabulary:
[`TS_BySpecRecCode`](https://vocab.ices.dk/services/api/Code/TS_BySpecRecCode)

| Code | Meaning | Used in |
|----|----|----|
| `0` | No by-catch species recorded | HH |
| `1` | Open ended by-catch list - all species, even species complexes | HH |
| `2` | Closed by-catch list - All species recorded | HH |
| `3` | Closed by-catch list - Gadoid species recorded | HH |
| `4` | Closed by-catch list - Flatfish species recorded | HH |
| `5` | Closed by-catch list - Various species recorded | HH |
| `6` | Open ended fish species list and limited benthos list | HH |

### DataType

Specification of the data aggregation in the HL record. C: CPUE (per
hour) data; TotalNo and CatCatchWgt are adjusted per hour trawling. R
(raw), S (subsample of the entire catch): data as recorded during the
cruise, and P (pseudocategory sampling, only used by Scotland).

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#datatype),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#datatype)
· ICES vocabulary:
[`TS_DataType`](https://vocab.ices.dk/services/api/Code/TS_DataType)

| Code | Meaning                                   | Used in |
|------|-------------------------------------------|---------|
| `-9` | Invalid hauls                             | HH, LT  |
| `C`  | Data calculated as CPUE (number per hour) | HH, LT  |
| `P`  | Pseudocategory sampling                   | HH, LT  |
| `R`  | Data by haul                              | HH, LT  |
| `S`  | Sub sampled data                          | HH      |

### DayNight

Timing of sampling: at daytime or at night. See survey manuals for
further details

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#daynight)
· ICES vocabulary:
[`TS_DayNight`](https://vocab.ices.dk/services/api/Code/TS_DayNight)

| Code | Meaning | Used in |
|------|---------|---------|
| `D`  | Day     | HH      |
| `N`  | Night   | HH      |

### DevelopmentStage

Development or maturity stage defined by non-invasive observations

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#developmentstage)
· ICES vocabulary:
[`TS_DevStage`](https://vocab.ices.dk/services/api/Code/TS_DevStage)

| Code | Meaning  | Used in |
|------|----------|---------|
| `B`  | Berried  | HL      |
| `E`  | Egg      | HL      |
| `J`  | Juvenile | HL      |

### DoorType

Type of door used

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#doortype),
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#doortype),
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#doortype),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#doortype)
· ICES vocabulary:
[`TS_DoorType`](https://vocab.ices.dk/services/api/Code/TS_DoorType)

| Code | Meaning                               | Used in        |
|------|---------------------------------------|----------------|
| `F`  | Flat                                  | HH, HL, CA     |
| `P`  | Polyvalent                            | HH, HL, CA, LT |
| `PE` | Portuguese Euronete round nose        | HH, HL, CA     |
| `PI` | Poly Ice Oval                         | HH, HL, CA     |
| `R`  | Rectangle                             | HH, HL, CA     |
| `T`  | Thyboroen Trawl Doors Type 2          | HH, HL, CA, LT |
| `T4` | Thyboroen Trawl Doors Type 4          | HH, HL, CA, LT |
| `T6` | Thyboroen Type 16 straight oval doors | HH, HL, CA     |
| `V`  | Vee                                   | HH, HL, CA, LT |
| `WR` | Wooden rectangular doors              | HH, HL, CA, LT |

Also on ICES's list: `K`.

### Gear

Gear type code

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#gear),
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#gear),
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#gear),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#gear)
· ICES vocabulary:
[`Gear`](https://vocab.ices.dk/services/api/Code/Gear)

| Code | Meaning | Used in |
|----|----|----|
| `ABD` | Aberdeen 18 ft trawl | HH, HL, CA |
| `BAK` | Baka trawl | HH, HL, CA, LT |
| `BOT` | Bottom Trawl | HH, HL, CA |
| `BT12` | Beam Trawl 12 meters | HH, HL, CA |
| `BT3` | Beam trawl 3 meters | HH, HL, CA |
| `BT4A` | Four m Beam trawl, aft | HH, HL, CA, LT |
| `BT4AI` | Four m Beam trawl, aft - in IrishSea q3 BTS | HH, HL, CA, LT |
| `BT4P` | Four m Beam Trawl, port | HH, HL, CA, LT |
| `BT4S` | Four m Beam Trawl, starboard | HH, HL, CA, LT |
| `BT6` | Beam trawl 6 meters | HH, HL, CA, LT |
| `BT7` | Seven m Beam trawl | HH, HL, CA, LT |
| `BT8` | Eight m Beam trawl | HH, HL, CA, LT |
| `CAM` | Unspecified Gear | HH, HL |
| `CAR` | Bottom trawl FGAV019 | HH, HL, CA |
| `CHP` | Cod Hopper | HH, HL, CA |
| `DHT` | Dutch Herring Trawl | HH, HL, CA |
| `DSD` | Danish Sandeel dredge, used at the Danish Sandeel survey | HH, HL, CA |
| `DT` | Russian bottom trawl | HH, HL, CA |
| `EGY` | Unspecified Gear | HH, HL |
| `ESB` | Estonian small bottom trawl | HH, HL, CA |
| `EXP` | EXPO trawl - winged midwater trawl | HH, HL, CA |
| `FOT` | Foto midwater trawl | HH, HL, CA |
| `GOV` | GOV Trawl | HH, HL, CA, LT |
| `GRT` | Granton trawl | HH, HL, CA |
| `H12` | Herring Bottom Trawl 120 feet | HH, HL, CA |
| `H18` | Herring Bottom Trawl 180 feet | HH, HL, CA |
| `H20` | Herring ground trawl (HG20/25) | HH, HL, CA |
| `HAK` | Hake-4M | HH, HL, CA |
| `HOB` | High Opening Bottom Trawl | HH, HL, CA |
| `HT` | Herring Bottom Trawl | HH, HL, CA |
| `JDT` | Jackson Trawl, modified otter trawl | HH, HL, CA |
| `JTDS` | Jackson Trawl Downscaled | HH, HL, CA, LT |
| `JTFS` | Jackson Trawl Full Scale | HH, HL, CA |
| `KAB` | Pelagic trawl net Kabeljaubomber | HH, HL, CA |
| `LBT` | Latvian Bottom Trawl | HH, HL, CA |
| `LPT` | Latvian Pelagic Trawl | HH, HL, CA |
| `NCT` | Norwegian Campell Trawl 1800/96 | HH, HL, CA, LT |
| `P20` | Herring Bottom Trawl (P20/25) | HH, HL, CA |
| `PEL` | Pelagic midwater trawl | HH, HL |
| `PG1` | Pelagic trawl Gloria 1024 SW | HH, HL, CA |
| `PG2` | Pelagic trawl Gloria 2048 HO | HH, HL, CA |
| `PG3` | Pelagic trawl Gloria 2560 HO | HH, HL, CA |
| `PORB` | Porcupine Baka | HH, HL, CA, LT |
| `RAPIA` | Modified beam trawl with a rigid mouth (Width-3.5 m Weight-225 kg Four 120-mm wide skids 46-mm codend mesh size) | HH, HL, CA |
| `ROT` | Rock hopper otter trawl | HH, HL, CA |
| `SON` | Sonderborg trawl | HH, HL, CA |
| `SOV` | SOV-NET | HH, HL, CA |
| `TVCOD` | Trawl model TV112-24-646 | HH, HL, CA |
| `TVL` | Large TV trawl | HH, HL, CA, LT |
| `TVM` | Bottom trawl TV3-280x80 | HH, HL, CA |
| `TVS` | Small TV trawl | HH, HL, CA, LT |
| `US4` | US 4 Seam 3 Bridle | HH, HL, CA |
| `VIN` | Vinge trawl | HH, HL, CA |
| `W2A` | Western IIA | HH, HL, CA |
| `Y36` | Yankee \#36 | HH, HL, CA |

### GearExceptions

Deviations of the standard gear. Depends on survey, see survey manuals
for further details.

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#gearexceptions),
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#gearexceptions),
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#gearexceptions),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#gearexceptions)
· ICES vocabulary:
[`TS_GearEx`](https://vocab.ices.dk/services/api/Code/TS_GearEx)

| Code | Meaning                                              | Used in        |
|------|------------------------------------------------------|----------------|
| `B`  | Bobbins                                              | HH, HL, CA, LT |
| `D`  | Double sweeps                                        | HH, HL, CA, LT |
| `DB` | Double beam, catch from two beam trawls put together | HH, HL, CA, LT |
| `I2` | Groundgear D with 16" bobbins                        | HH, HL, CA, LT |
| `MN` | Without multisampler                                 | CA             |
| `MY` | With multisampler                                    | CA             |
| `R`  | Rockhopper                                           | HH, HL, CA, LT |
| `S`  | Standard                                             | HH, HL, CA, LT |
| `S2` | Groundgear with 16" hoppers                          | HH, HL, CA     |
| `SB` | Single beam, catch from one beam trawl               | HH, HL, CA, LT |

Also on ICES's list: `S1`, `ST`.

### GeneticSamplingFlag

Flag whether genetic sample was taken

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#geneticsamplingflag)
· ICES vocabulary: [`NA`](https://vocab.ices.dk/services/api/Code/NA)

| Code | Meaning                | Used in |
|------|------------------------|---------|
| `N`  | (no meaning published) | CA      |
| `Y`  | (no meaning published) | CA      |

### HaulValidity

Haul validity code

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#haulvalidity),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#haulvalidity)
· ICES vocabulary:
[`TS_HaulVal`](https://vocab.ices.dk/services/api/Code/TS_HaulVal)

| Code | Meaning                                                   | Used in |
|------|-----------------------------------------------------------|---------|
| `A`  | Additional valid stations not used for index calculations | HH, LT  |
| `C`  | Calibrated (BITS only)                                    | HH      |
| `I`  | Invalid haul                                              | HH, LT  |
| `M`  | Pelagic Midwater Trawl (BITS only)                        | HH      |
| `N`  | No oxygen (BITS only)                                     | HH, LT  |
| `V`  | Valid haul                                                | HH, LT  |

Also on ICES's list: `S`.

### IndividualSex

Gender of the described species category. In CA-records should be
defined by dissection. If no determination was performed, report '-9'.
If determination failed, report 'U'.

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#individualsex)
· ICES vocabulary:
[`TS_Sex`](https://vocab.ices.dk/services/api/Code/TS_Sex)

| Code | Meaning      | Used in |
|------|--------------|---------|
| `B`  | Berried      | CA      |
| `F`  | Female       | CA      |
| `M`  | Male         | CA      |
| `U`  | Unidentified | CA      |

Also on ICES's list: `N`, `T`.

### LengthCode

Measurement accuracy used for the LngtClass (mm, 0.5 cm, cm, 5 cm).
Survey and species specific, see survey manuals for further details.
When measured to the mm or 0.5 below: report LngtClass as mm (10.1=101),
for cm and 5 cm report cm in LngtClass

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#lengthcode),
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#lengthcode)
· ICES vocabulary:
[`TS_LngtCode`](https://vocab.ices.dk/services/api/Code/TS_LngtCode)

| Code | Meaning                                  | Used in |
|------|------------------------------------------|---------|
| `0`  | 0.5 cm length class, reporting units: mm | HL, CA  |
| `1`  | 1 cm length class, reporting units: cm   | HL, CA  |
| `5`  | 5 cm length class, reporting units: cm   | HL, CA  |
| `.`  | 1 mm length class, reporting units: mm   | HL, CA  |

Also on ICES's list: `2`, `9`.

### LengthType

Type of length measurement

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#lengthtype)
· ICES vocabulary:
[`TS_LenMeasType`](https://vocab.ices.dk/services/api/Code/TS_LenMeasType)

| Code | Meaning                     | Used in |
|------|-----------------------------|---------|
| `1`  | Total Length, linear        | HL      |
| `2`  | Standard Length             | HL      |
| `3`  | Pre Supra-Caudal Fin Length | HL      |
| `4`  | Pre Anal-Fin Length         | HL      |
| `5`  | Mantle Length               | HL      |
| `6`  | Carapace Length             | HL      |
| `7`  | Carapace Width              | HL      |
| `8`  | Second Dorsal Fin Length    | HL      |
| `9`  | Shell Height                | HL      |
| `10` | Shell Width                 | HL      |

Also on ICES's list: `11`, `12`, `13`.

### LTREF

Reference code of the list used for categorizing litter. See LTREF in
ICES vocabulary for options

Field entry:
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#ltref)
· ICES vocabulary:
[`LTREF`](https://vocab.ices.dk/services/api/Code/LTREF)

| Code        | Meaning                                             | Used in |
|-------------|-----------------------------------------------------|---------|
| `C-TS-REV`  | Revised CEFAS Trawl Litter Survey parameters (2013) | LT      |
| `C-TS-REV2` | Revised CEFAS Trawl Litter Survey parameters (2023) | LT      |
| `RECO-LT`   | ICES RECO litter list                               | LT      |

Also on ICES's list: `C-TS`, `H01`, `JCODELIST`, `LT-FM`, `MEDITS`,
`OSPAR-LT`, `TSG-ML`, `UNEP`, `UNEP-RLC`.

### LTSRC

If the source of litter origin is posible to identify, the appropriate
option should be reported here.

Field entry:
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#ltsrc)
· ICES vocabulary:
[`LTSRC`](https://vocab.ices.dk/services/api/Code/LTSRC)

| Code   | Meaning                                              | Used in |
|--------|------------------------------------------------------|---------|
| `LB`   | Land based                                           | LT      |
| `LBF`  | Land based - landfill                                | LT      |
| `LBI`  | Land based - industry                                | LT      |
| `LBM`  | Land based - medical                                 | LT      |
| `LBS`  | Land based - sewage related waste                    | LT      |
| `LBT`  | Land based - tourism                                 | LT      |
| `OB`   | Ocean based                                          | LT      |
| `sba`  | Observed in the archive; not documented in icesVocab | LT      |
| `SBF`  | Sea based - fisheries                                | LT      |
| `SBG`  | Sea based - offshore gas and oil                     | LT      |
| `SBMR` | Sea based - military/research                        | LT      |
| `SBR`  | Sea based - recreational                             | LT      |
| `SBS`  | Sea based - shipping                                 | LT      |
| `SBT`  | Sea based - transport                                | LT      |
| `UNK`  | Unknown                                              | LT      |

Also on ICES's list: `RBI`, `SBA`.

### MaturityScale

Maturity scale type used in the Maturity field. From 2021 only M6 and
SMSF will be accepted for new submissions.

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#maturityscale)
· ICES vocabulary:
[`TS_MaturityScale`](https://vocab.ices.dk/services/api/Code/TS_MaturityScale)

| Code   | Meaning                                | Used in |
|--------|----------------------------------------|---------|
| `M6`   | Six-stage international maturity scale | CA      |
| `R1`   | RIVO 4-stage scale - OLD               | CA      |
| `R2`   | RIVO 4-stage scale - NEW               | CA      |
| `SMSF` | WKASMSF 2018 scale                     | CA      |

Also on ICES's list: `M1`, `M10`, `M4`, `M5`, `MRF6`, `S6`.

### OtolithGrading

Grading of the otolith reading

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#otolithgrading)
· ICES vocabulary:
[`TS_OtGrading`](https://vocab.ices.dk/services/api/Code/TS_OtGrading)

| Code | Meaning | Used in |
|----|----|----|
| `1` | Rings can be counted with certainty | CA |
| `2` | Rings can be counted, but with difficulty and some doubt | CA |
| `3` | Rings can not be counted, the calcified structure is considered unreadable (no age assigned). | CA |
| `4` | Rings can not be counted, the calcified structure is considered unreadable, age assigned for QA purposes only. | CA |

### ParasiteSamplingFlag

Flag whether parasites sampling was performed

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#parasitesamplingflag)
· ICES vocabulary: [`NA`](https://vocab.ices.dk/services/api/Code/NA)

| Code | Meaning                | Used in |
|------|------------------------|---------|
| `N`  | (no meaning published) | CA      |
| `Y`  | (no meaning published) | CA      |

### PelagicSamplingType

Pelagic trawl sampling type

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#pelagicsamplingtype)
· ICES vocabulary:
[`TS_PelSampType`](https://vocab.ices.dk/services/api/Code/TS_PelSampType)

| Code | Meaning | Used in |
|----|----|----|
| `-9` | Not known | HH |
| `1` | Shallower than DSL, in which redfish could be acoustically identified | HH |
| `2` | Shallower than 500m and within DSL | HH |
| `3` | Zones deeper than 500m | HH |

### Rigging

The way the gear is rigged. Rigging depends on survey, see survey
manuals for further details.

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#rigging),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#rigging)
· ICES vocabulary:
[`TS_Rigging`](https://vocab.ices.dk/services/api/Code/TS_Rigging)

| Code | Meaning                                                   | Used in |
|------|-----------------------------------------------------------|---------|
| `BC` | Bobbin, tickler, chain groundrope                         | HH      |
| `BM` | Bobbin, mixed metal-nylon groundrope                      | HH, LT  |
| `BN` | Bobbin, nylon groundrope                                  | HH      |
| `D`  | Tooth tickler                                             | HH      |
| `F`  | Flip-up rope                                              | HH, LT  |
| `FB` | Flip-up rope and chain mat, poly prop net with blinder    | HH, LT  |
| `FM` | Flip-up rope and chain mat, standard net with blinder     | HH, LT  |
| `FT` | Flip-up rope and tickler chains                           | HH, LT  |
| `FW` | Flip-up rope and chain mat, poly prop net without blinder | HH, LT  |
| `M`  | Chain mat                                                 | HH, LT  |
| `T`  | Tickler chains                                            | HH, LT  |
| `TS` | Tickler and sumwing                                       | HH      |

Also on ICES's list: `S`, `TT`.

### SpeciesCategory

Subsampling category by size for same species in the haul. If DataType
is C, CatIdentifier is always 1. Further details on survey specific
subsampling categories are available in the survey manuals.

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciescategory)
· ICES vocabulary:
[`TS_CatIdentifier`](https://vocab.ices.dk/services/api/Code/TS_CatIdentifier)

| Code | Meaning    | Used in |
|------|------------|---------|
| `1`  | 1\. Level  | HL      |
| `2`  | 2\. Level  | HL      |
| `3`  | 3\. Level  | HL      |
| `4`  | 4\. Level  | HL      |
| `5`  | 5\. Level  | HL      |
| `11` | 11\. Level | HL      |
| `12` | 12\. Level | HL      |
| `13` | 13\. Level | HL      |
| `14` | 14\. Level | HL      |
| `21` | 21\. Level | HL      |
| `22` | 22\. Level | HL      |
| `23` | 23\. Level | HL      |
| `31` | 31\. Level | HL      |

### SpeciesCodeType

Type of species code used for species definition at the record. Use 'W'
for WoRMS AphiaID

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciescodetype),
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#speciescodetype)
· ICES vocabulary:
[`TS_SpecCodeType`](https://vocab.ices.dk/services/api/Code/TS_SpecCodeType)

| Code | Meaning                                            | Used in |
|------|----------------------------------------------------|---------|
| `T`  | TSN code - should not be used for data submissions | HL, CA  |
| `W`  | WoRMS AphiaID code                                 | HL, CA  |

### SpeciesSex

Gender of the described species category. In CA-records should be
defined by dissection. If no determination was performed, report '-9'.
If determination failed, report 'U'.

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciessex)
· ICES vocabulary:
[`TS_Sex`](https://vocab.ices.dk/services/api/Code/TS_Sex)

| Code | Meaning      | Used in |
|------|--------------|---------|
| `B`  | Berried      | HL      |
| `F`  | Female       | HL      |
| `M`  | Male         | HL      |
| `U`  | Unidentified | HL      |

Also on ICES's list: `N`, `T`.

### SpeciesValidity

Validity of species records, e.g. to specify if species has only been
counted, measured, weighed, etc.

Field entry:
[HL](https://einarhjorleifsson.github.io/opus/articles/dictionary-hl.html#speciesvalidity)
· ICES vocabulary:
[`TS_SpecVal`](https://vocab.ices.dk/services/api/Code/TS_SpecVal)

| Code | Meaning | Used in |
|----|----|----|
| `0` | Invalid information. Use in data products: no. | HL |
| `1` | Representative length information (length measurements, numbers and category catch weights). Use in data products: yes. | HL |
| `2` | Representative length information only for commercial/assessed species. Full set of species to be completed next year after a two-years ban to allow national data use. Use in data products: yes, only for commercial/assessed species. | HL |
| `4` | Total number only. No length measurements or category catch weight. Use in data products: yes. | HL |
| `5` | Presence/absence only. No length measurements, numbers or category catch weights. Use in DATRAS products: yes. | HL |
| `6` | Category catch weight only. No length measurements or numbers. Use in DATRAS products: yes. | HL |
| `7` | Numbers and category catch weights only. No length measurements. Use in DATRAS products: yes. | HL |
| `10` | Length measurements and numbers only. No category catch weights. Use in data products: yes. | HL |

Also on ICES's list: `8`, `9`.

### StandardSpeciesCode

Information on the whether standard species have been recorded. Standard
species depend on survey, see survey manuals for details.

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#standardspeciescode)
· ICES vocabulary:
[`TS_StdSpecRecCode`](https://vocab.ices.dk/services/api/Code/TS_StdSpecRecCode)

| Code | Meaning                              | Used in |
|------|--------------------------------------|---------|
| `0`  | No standard species recorded         | HH      |
| `1`  | All standard species recorded        | HH      |
| `3`  | Roundfish standard species recorded  | HH      |
| `4`  | Individual standard species recorded | HH      |

Also on ICES's list: `2`.

### StomachSamplingFlag

Flag whether stomach sampling was performed

Field entry:
[CA](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.html#stomachsamplingflag)
· ICES vocabulary: [`NA`](https://vocab.ices.dk/services/api/Code/NA)

| Code | Meaning                | Used in |
|------|------------------------|---------|
| `N`  | (no meaning published) | CA      |
| `Y`  | (no meaning published) | CA      |

### ThermoCline

Indication whether thermocline (min. 2 degrees temperature changes over
10 metres depth) was observed

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#thermocline)
· ICES vocabulary:
[`TS_ThermoCline`](https://vocab.ices.dk/services/api/Code/TS_ThermoCline)

| Code | Meaning                                              | Used in |
|------|------------------------------------------------------|---------|
| `N`  | No                                                   | HH      |
| `Y`  | Yes                                                  | HH      |
| `y`  | Observed in the archive; not documented in icesVocab | HH      |

### Tickler

Amount of ticklers connected to the gear.

Field entry:
[HH](https://einarhjorleifsson.github.io/opus/articles/dictionary-hh.html#tickler),
[LT](https://einarhjorleifsson.github.io/opus/articles/dictionary-lt.html#tickler)
· ICES vocabulary:
[`TS_Tickler`](https://vocab.ices.dk/services/api/Code/TS_Tickler)

| Code | Meaning                 | Used in |
|------|-------------------------|---------|
| `-9` | No ticklers are allowed | HH, LT  |
| `0`  | Zero ticklers           | HH, LT  |
| `1`  | One tickler             | HH      |
| `4`  | Four ticklers           | HH      |
| `5`  | Five ticklers           | HH, LT  |
| `8`  | Eight ticklers          | HH, LT  |
| `10` | Ten ticklers            | HH      |
| `20` | Twenty ticklers         | HH      |
| `21` | Twenty one ticklers     | HH      |
| `27` | Twenty seven ticklers   | HH      |

## Where the codes come from

The meanings come from [icesVocab](https://vocab.ices.dk/), ICES’s
service for code lists. It serves many databases besides DATRAS, and
neither service says which list belongs to which DATRAS field. opus has
worked out the match for every coded field, and checked that the list
covers the codes in the data. The “ICES vocabulary” link under each
field shows the result.

Anyone looking up a list directly should know three things:

- **Lists follow the legacy field name.** The list for `HaulValidity` is
  `TS_HaulVal`, after the legacy name `HaulVal`.
- **The prefix matters.** `TS_` marks trawl survey lists. A search for
  the current name finds `AC_HaulValidity`, which belongs to acoustic
  surveys and has only some of the codes. Nothing warns about the
  mix-up.
- **Some lists only point to another.** `TS_AgeSource` says “see
  SampleType”, and the codes are in `SampleType`.

The matches are also in the package, as a file.
[`op_vocab_get_codes()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_get_codes.md)
fetches a list as it stands at ICES today:

``` r

read.csv(system.file("DATRAS-vocab-correction.csv", package = "opus"))
op_vocab_get_codes("TS_HaulVal")
```

ICES has not confirmed these matches. The full table and the request to
ICES are under [Issues 7 and
8](https://einarhjorleifsson.github.io/opus/articles/issues.md).

## Open lists

Some fields hold codes from lists too long, or too open, to print here:

| Field | What the codes are | Where to look |
|----|----|----|
| `Survey` | Survey acronyms, such as `NS-IBTS` | [`op_surveys()`](https://einarhjorleifsson.github.io/opus/reference/op_surveys.md) |
| `Country` | Country codes | [`ISO_3166`](https://vocab.ices.dk/services/api/Code/ISO_3166) |
| `Platform` | Ship codes | [`SHIPC`](https://vocab.ices.dk/services/api/Code/SHIPC) |
| `Valid_Aphia` | Species, as AphiaIDs | [WoRMS](https://www.marinespecies.org/) |
| `PARAM` | Litter types, in LT | [`PARAM`](https://vocab.ices.dk/services/api/Code/PARAM) |

`Survey` has a namesake in icesVocab that is not the same thing: ICES’s
`Survey` list holds internal numbers, not the acronyms used in DATRAS.
