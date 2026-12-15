# Follow-up comments for icesDatras #63 and #64

Drafted 2026-12-14, not posted. Every output below was run on that date against
the live API, with icesDatras 1.5.4 (origin/master, d671c95).

- #63: https://github.com/ices-tools-prod/icesDatras/issues/63
- #64: https://github.com/ices-tools-prod/icesDatras/issues/64

---

## Comment for #63

Re-checked against the live API today (2026-12-14): the HH export is fixed on
the server side.

```bash
API=https://datras.ices.dk/Data_products/Download/DATRASDownloadAPI.aspx
curl -sL -o hh.zip "$API?recordtype=HH&survey=DWS&year=1965:2030&quarter=1:4"
unzip -p hh.zip | tr -d '\r' | awk -F',' 'NR<=3 {print NR": "NF" fields"}'
#> 1: 73 fields
#> 2: 73 fields
#> 3: 73 fields
```

Every data row now has as many fields as the header: all 72 DWS rows and all
37,171 NS-IBTS rows. The header spells the field `EDMO`, as
`getDatrasFieldList()` does, and it carries values: institute codes on recent
NS-IBTS hauls, `-9` elsewhere. `ReasonHaulDisruption` is present in every row
(`-9` throughout so far), and `DateofCalculation` is back in its own column.

icesDatras 1.5.4 reads it without the warning, as you expected:

```r
library(icesDatras)  # 1.5.4
d <- getDatrasUnaggregated("HH", "DWS", "1965:2030", "1:4", data.table.output = FALSE)
str(d[c("SurveyIndexArea", "Survey", "EDMO", "ReasonHaulDisruption",
        "DATRASSurvey", "DateofCalculation")])
#> 'data.frame':	72 obs. of  6 variables:
#>  $ SurveyIndexArea     : chr  "-9" "-9" "-9" "-9" ...
#>  $ Survey              : chr  "-9" "-9" "-9" "-9" ...
#>  $ EDMO                : chr  "-9" "-9" "-9" "-9" ...
#>  $ ReasonHaulDisruption: chr  "-9" "-9" "-9" "-9" ...
#>  $ DATRASSurvey        : chr  "DWS" "DWS" "DWS" "DWS" ...
#>  $ DateofCalculation   : int  20130614 20130614 20130614 20130614 ...
```

The header went from 72 to 73 fields with a new column, `DATRASSurvey`, and
`Survey` itself changed meaning, as the `-9` above shows. That is a naming
question rather than a parsing one, so I have put it under #64.

As far as the original report goes, this can be closed.

---

## Comment for #64

Re-checked against the live API today (2026-12-14). The export now uses one
name per concept in HL and CA:

| concept | CSV HL | CSV CA | ASMX HL and CA | in `getDatrasFieldList()` |
|---|---|---|---|---|
| Valid AphiaID | `AphiaID` | `AphiaID` | `Valid_Aphia` | no |
| WoRMS scientific name | `Species` | `Species` | not served | no |
| number at length | `NumberAtLength` | `CANoAtLngt` | `HLNoAtLngt` / `CANoAtLngt` | yes, both |

HL's `AphiaID` is the valid AphiaID: building DWS HL from the CSV with
`AphiaID` read as `Valid_Aphia` reproduces the ASMX records row for row. So the
first request above is done. The field-list entries and CA's `CANoAtLngt` are
still open, and `new_names = TRUE` leaves `AphiaID` and `Species` as they are:

```r
library(icesDatras)  # 1.5.4
d <- getDatrasUnaggregated("CA", "NIGFS", "1965:2030", "1:4",
                           data.table.output = FALSE, new_names = TRUE)
grep("Aphia|^Species$|NumberAtLength", names(d), value = TRUE)
#> [1] "NumberAtLength" "AphiaID"        "Species"
fl <- getDatrasFieldList()
c("AphiaID", "Species", "DATRASSurvey") %in% c(fl$FieldName, fl$FieldNameOld)
#> [1] FALSE FALSE FALSE
```

### New in the same export: `Survey` changed meaning

In all three CSV record types, `Survey` now holds the survey code from the ICES
vocabulary that the field description points to ("Survey code as used in ICES
products",
[vocab](https://vocab.ices.dk/?codetypeguid=016362a4-90be-424b-af01-a37ae58ca023)),
one per survey and quarter. NS-IBTS is `G1022` in Q1, `G2603` in Q2, `G2829`
in Q3 and `G0339` in Q4; a survey without a code (DWS) gets `-9`. The DATRAS
survey name has moved to a new column, `DATRASSurvey`:

```r
unique(d$Survey)
#> [1] "G7144" "G7655"
unique(d$DATRASSurvey)
#> [1] "NIGFS"
nrow(subset(d, Survey == "NIGFS"))
#> [1] 0
```

The code may well be the intended content of `Survey`, but three things follow:

- **The two services now disagree on `Survey`.** The ASMX service still returns
  the name (`NS-IBTS`), so anyone combining the two routes, or moving from one to
  the other, filters and joins on a column whose values have changed.
- **It changes results without an error.** `getDatrasUnaggregated("CA", "NIGFS",
  ...)` returns no row with `Survey == "NIGFS"`, and no warning, so existing code
  that subsets on the survey name after download now gets nothing.
- **`new_names` cannot carry the name across.** `getDatrasFieldList()` has no
  `DATRASSurvey`, and lists HH, HL and CA `Survey` with no `FieldNameOld`.

On the server side, adding `DATRASSurvey` to the field list with `Survey` as its
`FieldNameOld` would say what happened, and let `new_names` handle it. On the
package side, a NEWS entry at least, since results change silently.
