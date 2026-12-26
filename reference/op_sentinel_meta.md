# The sentinel policy actually applied to this file

Records, per field, whether the \`-9\` sentinel was stripped to \`NA\`
or kept. Reading it is how a consumer knows which columns still carry
sentinels without having opus's YAML to hand.

## Usage

``` r
op_sentinel_meta(table, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- path:

  Archive root; see \[op_archive()\].

## Value

A data frame of \`field\`, \`action\`, \`why\`.
