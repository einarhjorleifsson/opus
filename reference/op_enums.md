# Enum code/label pairs

Enum code/label pairs

## Usage

``` r
op_enums(table, column = NULL, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- column:

  Restrict to one column. Default: all enum columns.

- path:

  Archive root; see \[op_archive()\].

## Value

A data frame of \`column\`, \`code\`, \`label\`.
