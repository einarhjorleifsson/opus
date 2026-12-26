# How the dictionary was built

What you need to know to read DATRAS correctly is published by ICES, but
in four places that do not fully agree. opus brings them together,
checks them against the data, and records where they part.

## The four sources

| Source | Used for | Limits |
|----|----|----|
| [The web service’s own description](https://datras.ices.dk/WebServices/DATRASWebService.asmx) (WSDL) | Which fields exist, and their types | Generated from the running service, so it matches what is sent. Says nothing about meaning. |
| `getDatrasFieldList`, an operation of the same service | Legacy and current names, descriptions | Kept by hand. Leaves out fields, lists some that do not exist, and pairs some names wrongly. |
| [icesVocab](https://vocab.ices.dk/) | What codes mean | Does not say which list belongs to which field ([more](https://einarhjorleifsson.github.io/opus/articles/vocabulary.html#icesvocab)). |
| [The field description spreadsheet](https://www.ices.dk/data/data-portals/Pages/DATRAS_format_description.aspx) | Descriptions, and which fields are mandatory | Kept by hand, and not in step with the others. |

A claim goes into the dictionary when two independent sources agree, or
when one agrees with the data. When a source and the data disagree about
what the archive holds, the data win and the source becomes an [issue to
report](https://einarhjorleifsson.github.io/opus/articles/issues.md).

## Two dictionaries

- `DATRAS-ices.yaml` is what ICES’s sources say, with nothing corrected.
  Where they contradict each other, the contradiction is noted.
- `DATRAS-imbus.yaml` is the dictionary after checking. Its code lists
  hold the codes the archive uses, its ranges come from the values found
  there, and it is what [the dictionary
  pages](https://einarhjorleifsson.github.io/opus/articles/dictionary.md)
  show.

The difference between the two is the list of corrections.

Both are written by scripts in
[`data-raw/spec/`](https://github.com/einarhjorleifsson/opus/tree/main/data-raw/spec).
The first collects what the sources say, the second applies each
correction with its reason, and the third changes legacy names to
current ones and nothing else. A correction is made in the script, never
in the YAML, so it survives the next build.

## From ICES’s XML to parquet

Four functions convert a downloaded table, in this order:

``` r

df <- op_cast_wsdl_types(df, "HL")   # types, as the service declares them
df <- op_rename_to_new(df, "HL")     # legacy names to current names
df <- op_strip_sentinels(df, "HL")   # -9 to NA, where it means missing
df <- op_cast_to_spec(df, "HL")      # dates
```

The order matters. The service declares types under the legacy names, so
types come before names. The rules for `-9` use the current names, so
they come after. A date cannot hold `-9`, so dates come last.
[`op_cast_to_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_cast_to_spec.md)
stops at a value it cannot convert, rather than turning it into a
missing one.

Another package can call the same functions on its own download and get
the same result as the published archive.

## Why `-9` is handled field by field

Replacing every `-9` is the obvious shortcut, and it destroys data. In
`Tickler`, `-9` means that no tickler chains are allowed, and it is the
most common value. In `Turbidity` it is also the most common value, and
means that nobody measured it. Neither the number nor how often it
occurs tells them apart, only the meaning ICES publishes. Once replaced,
the evidence is gone too.

[Codes and
vocabularies](https://einarhjorleifsson.github.io/opus/articles/vocabulary.html#minus-nine)
lists the fields where `-9` is kept.

## Ranges

An expected range says what a plausible value looks like, judged from
the data. Where that was unclear, a related field helped. Swell heights
up to 13 m, for example, go with rising wind speeds. Above that the
recorded wind is light, which points to a slipped decimal, so the range
stops at 13 m.

Values outside a range are not removed. Whether a value is right for its
haul is a question for quality control, which opus leaves to others.

## Why not use `{icesDatras}`

[`{icesDatras}`](https://github.com/ices-tools-prod/icesDatras) is
ICES’s own R package, and a sensible way to download DATRAS data. It can
also correct names and types as it reads them, using a table based on
`getDatrasFieldList`. opus exists to find the errors in such sources, so
it has to see the data before anything is corrected, and reads the
services directly.

## Keeping it true

- [`op_validate_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_spec.md)
  checks that a dictionary is well formed.
- [`op_validate_meta()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_meta.md)
  checks a file’s names and types against it.
- [`op_validate_data()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_data.md)
  checks the values.

The same functions work on a file that has not been submitted yet, so an
institute can check its data against the dictionary first. They need the
[data-dict](https://data-dict.tidyverse.org/) command-line program.
