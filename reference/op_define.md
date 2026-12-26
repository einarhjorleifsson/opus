# Apply a named filter definition

Apply a named filter definition

## Usage

``` r
op_define(d, table, name, path = op_archive())
```

## Arguments

- d:

  A data frame or lazy \`tbl\`.

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- name:

  Definition name; see \[op_definitions()\].

- path:

  Archive root; see \[op_archive()\].

## Value

\`d\`, filtered.
