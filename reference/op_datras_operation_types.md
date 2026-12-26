# Fetch the field names and types a DATRAS operation actually returns

Reads the operation's own ASMX description page, which embeds a sample
SOAP response with each field's type shown as a placeholder:
\`&lt;Area&gt;\<font class=value\>string\</font\>&lt;/Area&gt;\`.

## Usage

``` r
op_datras_operation_types(
  operation,
  base_url = "https://datras.ices.dk/WebServices/DATRASWebService.asmx"
)
```

## Arguments

- operation:

  Character scalar: an operation name, e.g. \`"getCAdata"\`. See
  \[op_datras_operations()\].

- base_url:

  The DATRAS web service endpoint.

## Value

Data frame with one row per field, in the order the operation returns
them: \`field\` (character) and \`type\` (character – ICES's own WSDL
type, one of \`string\`, \`int\`, \`decimal\`, \`float\`).

## Details

This is the server's \*\*own\*\* type declaration, generated from the
operation's actual server-side return type, so it cannot drift the way a
separately-maintained table can. That distinction is not theoretical:
this page reports CPUEL/CPUEA's \`Area\` as \`string\` while
\`getDatrasFieldList()\` reports \`int\`, and real EVHOE 2001 data
(codes \`Gn\`/\`Cc\`/\`Cs\`/\`Gs\`/\`Cn\`) proves the page right –
trusting the metadata service there silently destroys real area codes.

Only the operation's own result block is scanned, which excludes the
operation's \*request\* parameters (lowercase
\`survey\`/\`year\`/\`quarter\`) that sit outside it. The block repeats
(SOAP 1.1 and 1.2 samples, and one per example record for
array-returning operations); duplicates collapse.

## See also

\[op_datras_operations()\] for valid operation names,
\[op_datras_field_list()\] for the legacy/current name crosswalk.

## Examples

``` r
if (FALSE) { # \dontrun{
  op_datras_operation_types("getHLdata")
  op_datras_operation_types("getHLdataNewHeaders")
} # }
```
