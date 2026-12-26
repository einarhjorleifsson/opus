# Resolved join keys and column conflicts

Resolved join keys and column conflicts

## Usage

``` r
op_relationships(table, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- path:

  Archive root; see \[op_archive()\].

## Value

A list, one entry per relationship touching the table, each with
\`left\`, \`right\`, \`by\`, \`cardinality\` and \`conflicts\`.
