# List the DATRAS web service's currently exposed operations

Reads the ASMX service-description page (no \`?op=\` parameter), which
lists every operation the service exposes as a link.

## Usage

``` r
op_datras_operations(
  base_url = "https://datras.ices.dk/WebServices/DATRASWebService.asmx"
)
```

## Arguments

- base_url:

  The DATRAS web service endpoint.

## Value

Character vector of operation names, sorted.

## Details

Useful as a migration tripwire as well as a lookup: ICES is moving
DATRAS from legacy to current field names one table at a time, and each
converted table appears here as a new \`\*NewHeaders\` operation. As of
2026-08-29 only \`getHLdataNewHeaders\` exists; the appearance of
\`getHHdataNewHeaders\` or \`getCAdataNewHeaders\` is the signal that
those tables have flipped.

## Examples

``` r
if (FALSE) { # \dontrun{
  ops <- op_datras_operations()
  grep("NewHeaders", ops, value = TRUE)
} # }
```
