# Build the SQL catalog from the files' own footers

Reconstructs, in memory, everything the former published
\`catalog.duckdb\` offered: a view per table over the archive, \`COMMENT
ON TABLE\`/\`COLUMN\` from the dictionary's descriptions, and the
\`enum_labels\`, \`range_constraints\` and \`field_constraints\` lookup
tables.

## Usage

``` r
op_catalog(path = op_archive(), tables = OP_TABLES)
```

## Arguments

- path:

  Archive root; see \[op_archive()\].

- tables:

  Which tables to include.

## Value

A DBI connection to an in-memory DuckDB. Close it with
\[DBI::dbDisconnect()\] (\`shutdown = TRUE\`).

## Details

The difference is where it comes from. \`catalog.duckdb\` was a separate
published file describing other files: nothing forced it to be rebuilt
when the parquet was, and a consumer who downloaded one table alone got
no dictionary. This reads the same content out of the four footers on
demand, so it cannot describe a different vintage than the data it sits
beside.

Checked against the catalog it replaces (2026-08-29): \`enum_labels\`
(869 rows) and the column comments (169) are identical. It differs in
two places, in both cases by being more faithful to the dictionary:

\* \`DateofCalculation\`'s upper bound is \`NA\`, not the string
\`"Inf"\`. The YAML declares \`.inf\` – a deliberately open bound, since
the field is a live ICES recalculation stamp – and \`export-spec\`
resolves that to null. The old builder coerced it to \`"Inf"\`, which
nothing can meaningfully compare a date against. \* 111
\`field_constraints\` rather than 97. \`export-spec\` expands
\`primary_key\` into \`primary_key, unique, required\`; the old
builder's YAML walk recorded only what was written literally.

## Examples

``` r
if (FALSE) { # \dontrun{
con <- op_catalog()
DBI::dbGetQuery(con, "SELECT * FROM HH LIMIT 5")
DBI::dbGetQuery(con, "SELECT * FROM enum_labels WHERE column_name = 'DataType'")
DBI::dbGetQuery(con, "SELECT table_name, column_name, comment FROM duckdb_columns()")
DBI::dbDisconnect(con, shutdown = TRUE)
} # }
```
