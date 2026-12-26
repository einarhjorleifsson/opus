# Resolve the archive root

An opus archive is a directory named \`raw\` holding the four exchange
tables, or a \`raw-v\<version\>\` release of them in the mimisbrunnur
repository: either the local staging directory or its published twin on
the web. The narrowness is deliberate – it is what lets every accessor
below assume the \`datras:\` keys are present.

## Usage

``` r
op_archive(path = getOption("opus.archive", NULL))
```

## Arguments

- path:

  Archive root. Defaults to \`getOption("opus.archive")\`, then the
  local staging directory if it exists, then the published archive.

## Value

The resolved root, as a character string.

## Examples

``` r
if (FALSE) { # \dontrun{
op_archive()
op_archive(paste0("https://github.com/einarhjorleifsson/mimisbrunnur/",
                  "releases/download/raw-v2026.12"))
} # }
```
