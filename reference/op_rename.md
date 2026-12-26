# Rename between the legacy and current naming schemes

Rename between the legacy and current naming schemes

## Usage

``` r
op_rename(d, table, to = c("legacy", "current"), path = op_archive())
```

## Arguments

- d:

  A data frame or lazy \`tbl\`.

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- to:

  \`"legacy"\` for ICES's on-the-wire names, \`"current"\` for opus's.

- path:

  Archive root; see \[op_archive()\].

## Value

\`d\` with its columns renamed. Unmatched columns are left alone.

## Examples

``` r
if (FALSE) { # \dontrun{
hh <- op_con("HH") |> head(3) |> dplyr::collect()
op_rename(hh, "HH", to = "legacy")   # Platform -> Ship, HaulNumber -> HaulNo
} # }
```
