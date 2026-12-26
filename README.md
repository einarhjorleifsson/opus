
<!-- README.md is generated from README.Rmd. Please edit that file -->

# opus

opus is the data dictionary for the ICES DATRAS trawl survey data. It
documents every field in the exchange tables: what it is called, what it
means, what type and unit it has, and which codes it may hold.

It also publishes the tables themselves, HH, HL, CA and LT, as parquet
files that carry the dictionary inside them.

## Where to start

| You want to | Go to |
|----|----|
| Look up a field | [The data dictionary](https://einarhjorleifsson.github.io/opus/articles/dictionary.html) |
| Look up a code, or what `-9` means | [Codes and vocabularies](https://einarhjorleifsson.github.io/opus/articles/vocabulary.html) |
| Read the raw records in R | [Reading the published archive](https://einarhjorleifsson.github.io/opus/articles/archive.html) |
| Get catch per haul, lengths over time or maps | [obus](https://einarhjorleifsson.github.io/obus/), which builds on these files |
| See what is wrong in ICES’s documentation | [Issues found](https://einarhjorleifsson.github.io/opus/articles/issues.html) |
| Know how the dictionary was made | [How the dictionary was built](https://einarhjorleifsson.github.io/opus/articles/approach.html) |

## Install

``` r
remotes::install_github("einarhjorleifsson/opus")
```

## Use

``` r
library(opus)

op_dict("HH")                    # every field in HH
op_enums("HH", "HaulValidity")   # what the codes mean
op_con("HH")                     # the records, as a lazy table
```

The files are read over the internet. Nothing has to be downloaded
first.

## Check a file before submitting it

``` r
result <- op_validate_data(
  data_path = "my_submission.parquet",
  table = "HH",
  dict_path = system.file("DATRAS-imbus.yaml", package = "opus")
)
result$valid
```

This needs the [data-dict](https://data-dict.tidyverse.org/)
command-line program. The dictionary describes the published files, so
the check expects their field names, and missing values rather than
`-9`.

## The files

The dictionary is a set of YAML files, usable from any language:

- [`DATRAS-imbus.yaml`](https://github.com/einarhjorleifsson/opus/blob/main/inst/DATRAS-imbus.yaml):
  the dictionary, checked against the archive.
- [`DATRAS-ices.yaml`](https://github.com/einarhjorleifsson/opus/blob/main/inst/DATRAS-ices.yaml):
  what ICES’s own sources say, uncorrected.
- [`DATRAS-known-issues.yaml`](https://github.com/einarhjorleifsson/opus/blob/main/inst/DATRAS-known-issues.yaml):
  where ICES’s documentation and the data disagree.

They are written by the scripts in `data-raw/spec/`. Change those, not
the YAML.

opus serves the IMBUS project’s work on a reference specification for
DATRAS. The contents are in the public domain (CC0).
