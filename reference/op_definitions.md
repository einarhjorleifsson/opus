# Reusable definitions and their translations

Definitions are the dictionary's named filters, metrics and derived
values. Each arrives with code already rendered for R and DuckDB, so the
same rule can be applied eagerly or pushed down to the database.

## Usage

``` r
op_definitions(table, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- path:

  Archive root; see \[op_archive()\].

## Value

A data frame of \`name\`, \`kind\`, \`expression\`, \`r\`, \`sql\`, or
\`NULL\`.
