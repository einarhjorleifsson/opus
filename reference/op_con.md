# Connect to one raw exchange table

Connect to one raw exchange table

## Usage

``` r
op_con(table, path = op_archive())
```

## Arguments

- table:

  One of \`"HH"\`, \`"HL"\`, \`"CA"\`, \`"LT"\`.

- path:

  Archive root; see \[op_archive()\].

## Value

A lazy \`tbl\`. Pipe dplyr verbs and call \[dplyr::collect()\].

## Examples

``` r
if (FALSE) { # \dontrun{
op_con("HH") |> dplyr::filter(Survey == "NS-IBTS", Year == 2022) |> dplyr::collect()
} # }
```
