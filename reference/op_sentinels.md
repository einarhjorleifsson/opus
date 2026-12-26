# Read the sentinel registry

Direct accessor for \`inst/DATRAS-known-issues.yaml\`'s \`sentinels:\`
block. Returns the registry as recorded, without interpretation – see
\[op_sentinel_policy()\] for the resolved per-column verdict.

## Usage

``` r
op_sentinels()
```

## Value

List with \`global\`, \`field_specific\` and \`resolution\` components.

## Examples

``` r
str(op_sentinels()$resolution$labels_meaning_absent)
#>  chr [1:9] "not known" "not know" "not available" "not provided" ...
```
