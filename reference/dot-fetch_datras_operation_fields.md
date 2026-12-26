# Fetch the real field names an ICES DATRAS operation actually returns

Thin wrapper over \[op_datras_operation_types()\] – the field-name half
of the same crawl. Kept as a named internal because
\[op_datras_field_list()\]'s algorithm reads as intended with it, but it
holds no parsing logic of its own: there is exactly one implementation
of the ASMX crawl, in \`R/datras_service.R\`.

## Usage

``` r
.fetch_datras_operation_fields(operation)
```

## Arguments

- operation:

  Character scalar: an ICES DATRAS web service operation name, e.g.
  \`"getCAdata"\`.

## Value

Character vector of field names, in the order the operation returns
them.
