# Reading the published archive

opus publishes HH, HL, CA and LT as parquet files, converted from ICES’s
web service. They hold what was submitted to ICES, record for record,
with the current field names, proper types, and `-9` turned into a
missing value [where it means
that](https://einarhjorleifsson.github.io/opus/articles/vocabulary.html#minus-nine).

Each file also carries its own dictionary. A file that has been copied
or renamed still knows what its columns mean, what they used to be
called, and which known issues affect it.

If you want catch per haul, lengths over time or maps, start with
[obus](https://einarhjorleifsson.github.io/obus/) instead. It reads the
same files and builds those tables. This article is for using the raw
records.

The code below ran against the published files when this page was built.

## Open a table

``` r

library(opus)
library(dplyr)

op_con("HH")
#> # A query:  ?? x 69
#> # Database: DuckDB 2.0.1 [unknown@Linux 7.0.0-1024-azure:R 4.6.2/:memory:]
#>    RecordHeader Survey Quarter Country Platform Gear  SweepLength GearExceptions DoorType
#>    <chr>        <chr>    <int> <chr>   <chr>    <chr>       <int> <chr>          <chr>   
#>  1 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  2 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  3 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  4 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  5 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  6 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  7 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  8 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#>  9 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#> 10 HH           BITS         1 LV      90MX     LBT            NA <NA>           <NA>    
#> # ℹ more rows
#> # ℹ 60 more variables: StationName <chr>, HaulNumber <int>, Year <int>, Month <int>, Day <int>,
#> #   StartTime <chr>, DepthStratum <chr>, HaulDuration <int>, DayNight <chr>, ShootLatitude <dbl>,
#> #   ShootLongitude <dbl>, HaulLatitude <dbl>, HaulLongitude <dbl>, StatisticalRectangle <chr>,
#> #   BottomDepth <int>, HaulValidity <chr>, HydrographicStationID <chr>, StandardSpeciesCode <chr>,
#> #   BycatchSpeciesCode <chr>, DataType <chr>, NetOpening <dbl>, Rigging <chr>, Tickler <chr>,
#> #   Distance <int>, WarpLength <int>, WarpDiameter <int>, WarpDensity <int>, DoorSurface <dbl>, …
```

With no local copy in the working directory,
[`op_con()`](https://einarhjorleifsson.github.io/opus/reference/op_con.md)
opens the current release on
[GitHub](https://github.com/einarhjorleifsson/mimisbrunnur/releases).
The `path` argument, or the `opus.archive` option, points it somewhere
else.

The table is lazy: [dplyr](https://dplyr.tidyverse.org) verbs run in a
database, and
[`collect()`](https://dplyr.tidyverse.org/reference/compute.html) brings
the result into R. Only the parts of the file that are needed are
fetched.

``` r

op_con("HH") |>
  filter(Survey == "NS-IBTS", Year >= 2020, Quarter == 1) |>
  count(Year, HaulValidity) |>
  arrange(Year, HaulValidity) |>
  collect()
#> # A tibble: 16 × 3
#>     Year HaulValidity     n
#>    <int> <chr>        <dbl>
#>  1  2020 I                8
#>  2  2020 V              340
#>  3  2021 A                1
#>  4  2021 I               10
#>  5  2021 V              374
#>  6  2022 I               12
#>  7  2022 V              237
#>  8  2023 I                8
#>  9  2023 V              317
#> 10  2024 I               10
#> 11  2024 V              341
#> 12  2025 A                6
#> 13  2025 I                9
#> 14  2025 V              361
#> 15  2026 I                7
#> 16  2026 V              324
```

[`op_surveys()`](https://einarhjorleifsson.github.io/opus/reference/op_surveys.md)
lists the surveys, and
[`op_coverage()`](https://einarhjorleifsson.github.io/opus/reference/op_coverage.md)
the years and quarters of each table:

``` r

op_surveys()
#>  [1] "BITS"      "BTS"       "BTS-GSA17" "BTS-VIII"  "CODS-Q4"   "Can-Mar"   "DWS"       "DYFS"     
#>  [9] "EVHOE"     "FR-CGFS"   "FR-WCGFS"  "IE-IAMS"   "IE-IGFS"   "IS-IDPS"   "NIGFS"     "NL-BSAS"  
#> [17] "NS-IBTS"   "NS-IDPS"   "NSSS"      "PT-IBTS"   "ROCKALL"   "SCOROC"    "SCOWCGFS"  "SE-SOUND" 
#> [25] "SNS"       "SP-ARSA"   "SP-NORTH"  "SP-PORC"   "SWC-IBTS"
head(op_coverage("CA"))
#>   Survey Year Quarter
#> 1   BITS 1991       1
#> 2   BITS 1991       2
#> 3   BITS 1991       3
#> 4   BITS 1991       4
#> 5   BITS 1992       1
#> 6   BITS 1992       3
```

## Look up a field

[`op_dict()`](https://einarhjorleifsson.github.io/opus/reference/op_dict.md)
gives one row per column. These calls read only the end of the file,
where the dictionary is, so they are quick even for HL.

``` r

op_dict("HL") |>
  select(name, legacy_name, type, units, r_type) |>
  head(12)
#>              name legacy_name             type units    r_type
#> 1    RecordHeader  RecordType             enum  <NA> character
#> 2          Survey      Survey           string  <NA> character
#> 3         Quarter     Quarter  number(ordinal)  <NA>   integer
#> 4         Country     Country           string  <NA> character
#> 5        Platform        Ship           string  <NA> character
#> 6            Gear        Gear             enum  <NA> character
#> 7     SweepLength   SweepLngt number(quantity)     m   integer
#> 8  GearExceptions      GearEx             enum  <NA> character
#> 9        DoorType    DoorType             enum  <NA> character
#> 10    StationName        StNo           string  <NA> character
#> 11     HaulNumber      HaulNo  number(ordinal)  <NA>   integer
#> 12           Year        Year  number(ordinal)  <NA>   integer
```

`type` is what the field means, and `r_type` is what you get in R. The
two can differ: a quantity may be stored as a whole number. To convert a
column, go by `r_type`.

The description is in the same table:

``` r

d <- op_dict("HL")
strwrap(d$description[d$name == "LengthClass"], 90)
#> [1] "Lower length boundary of the Length class. In cm or mm depending on the LngtCode. E.g."
#> [2] "10-11 cm=10"
```

[The data
dictionary](https://einarhjorleifsson.github.io/opus/articles/dictionary.md)
has the same entries as web pages.

## Look up a code

``` r

op_enums("HH", "HaulValidity")
#>         column code                                                     label
#> 1 HaulValidity    A Additional valid stations not used for index calculations
#> 2 HaulValidity    C                                    Calibrated (BITS only)
#> 3 HaulValidity    I                                              Invalid haul
#> 4 HaulValidity    M                        Pelagic Midwater Trawl (BITS only)
#> 5 HaulValidity    N                                     No oxygen (BITS only)
#> 6 HaulValidity    V                                                Valid haul
```

`op_enums("HH")` returns every code in the table. It is an ordinary data
frame, so it can be joined to put labels on the data:

``` r

gears <- op_enums("HH", "Gear")

op_con("HH") |>
  filter(Survey == "BITS") |>
  count(Gear, name = "hauls") |>
  collect() |>
  left_join(select(gears, Gear = code, label), by = "Gear") |>
  arrange(desc(hauls)) |>
  head(5)
#> # A tibble: 5 × 3
#>   Gear  hauls label                         
#>   <chr> <dbl> <chr>                         
#> 1 TVL    9106 Large TV trawl                
#> 2 TVS    6693 Small TV trawl                
#> 3 H20     996 Herring ground trawl (HG20/25)
#> 4 P20     761 Herring Bottom Trawl (P20/25) 
#> 5 GRT     643 Granton trawl
```

## Use the legacy names

``` r

op_con("HH") |>
  filter(Survey == "DWS", Year == 2009) |>
  select(Survey, Year, StationName, HaulNumber, HaulValidity) |>
  head(3) |>
  collect() |>
  op_rename("HH", to = "legacy")
#> # A tibble: 3 × 5
#>   Survey  Year StNo  HaulNo HaulVal
#>   <chr>  <int> <chr>  <int> <chr>  
#> 1 DWS     2009 2          2 V      
#> 2 DWS     2009 4          4 V      
#> 3 DWS     2009 5          5 V
```

[`op_crosswalk()`](https://einarhjorleifsson.github.io/opus/reference/op_crosswalk.md)
returns the pairs of names.

## Known issues and named calculations

[`op_known_issues()`](https://einarhjorleifsson.github.io/opus/reference/op_known_issues.md)
lists the documented problems that affect a table:

``` r

op_known_issues("CA") |> select(id, field)
#>                                   id
#> 1     sentinel_replacement_data_loss
#> 2         ca_haulno_unlinkable_to_hh
#> 3            ca_haulno_tail_mismatch
#> 4    icesvocab_key_resolution_hazard
#> 5  datras_field_list_type_divergence
#> 6 csv_xml_endpoint_rowset_divergence
#>                                                                                                       field
#> 1                                                                                       all numeric columns
#> 2                                                                                                    HaulNo
#> 3                                                                                                    HaulNo
#> 4 HaulValidity, SpeciesValidity, GearExceptions, LengthCode, AgeSource, AgePreparationMethod, Ship, Country
#> 5                                                                                  Year, SpecCode, Distance
#> 6                                                                                   (row sets, not a field)
```

Some rules travel with the data by name. In CA, `linkable_to_hh` picks
the records that can be joined to a haul:

``` r

op_con("CA") |>
  filter(Survey == "NS-IBTS", Year == 2022, Quarter == 1) |>
  op_define("CA", "linkable_to_hh") |>
  summarise(records = n(), aged = sum(as.integer(!is.na(Age)), na.rm = TRUE)) |>
  collect()
#> # A tibble: 1 × 2
#>   records  aged
#>     <dbl> <dbl>
#> 1   45593 15055
```

It says which records a join reaches, not which are good. The [records
it leaves
out](https://einarhjorleifsson.github.io/opus/articles/dictionary-ca.md)
are real fish recorded by area.

## Which version is this?

``` r

p <- op_provenance("HL")
unlist(p[c("source", "built_utc", "opus_version", "dict_sha256")])
#>                                                             source 
#>                                     "ICES DATRAS ASMX web service" 
#>                                                          built_utc 
#>                                             "2026-12-14T22:08:54Z" 
#>                                                       opus_version 
#>                                                            "0.3.0" 
#>                                                        dict_sha256 
#> "fa7ca42eec3254fa4cf5e2c8fdfc3daae81957d1db428db3fbe2104576a57ac3"
```

`dict_sha256` identifies the exact dictionary the file was built with. A
new download from ICES becomes a new release, and older releases stay as
they were, so an analysis can name the one it used.

## Without R

The files are ordinary parquet and open in Python, DuckDB and most other
tools. The dictionary is stored as JSON under the file’s `datras:` keys:

``` r

op_keys("HH")
#>                   key  bytes
#> 1     datras:coverage  16049
#> 2         datras:dict 101881
#> 3 datras:known_issues  11818
#> 4   datras:provenance    432
#> 5    datras:sentinels   6117
```

For working in SQL from R,
[`op_catalog()`](https://einarhjorleifsson.github.io/opus/reference/op_catalog.md)
returns a database connection with the four tables, their column
descriptions, and a table of code labels:

``` r

con <- op_catalog()
DBI::dbGetQuery(con, "
  SELECT h.Tickler, e.label, COUNT(*) AS hauls
  FROM HH h
  LEFT JOIN enum_labels e
    ON e.table_name = 'HH' AND e.column_name = 'Tickler' AND e.code = h.Tickler
  GROUP BY ALL ORDER BY hauls DESC LIMIT 3")
#>   Tickler                   label  hauls
#> 1      -9 No ticklers are allowed 117857
#> 2       0           Zero ticklers  12226
#> 3       1             One tickler  11612
DBI::dbDisconnect(con, shutdown = TRUE)
```
