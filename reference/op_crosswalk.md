# The legacy/current name crosswalk, read from the file itself

No external list is involved: the mapping is written into the footer at
build time and read back from the same file as the data it describes, so
it cannot describe a different vintage of the archive than the one you
loaded.

## Usage

``` r
op_crosswalk(table, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- path:

  Archive root; see \[op_archive()\].

## Value

A data frame of \`old_name\` and \`new_name\`.
