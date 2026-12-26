# The documented WSDL type overrides

The per-field exceptions to ICES's declared WSDL types, each with the
evidence for overriding it. Exposed so the list is inspectable rather
than buried in the caster.

## Usage

``` r
op_wsdl_type_overrides()
```

## Value

Data frame: \`table\`, \`legacy_field\`, \`wsdl\` (what ICES declares),
\`override\` (what opus uses instead), \`kind\` (\`"ices-error"\` where
ICES is wrong, \`"spec-driven"\` where the dictionary's \`enum\` typing
requires string-like storage), \`reason\`.

## Details

Keyed by \*\*legacy\*\* field name, because the cast runs before
\[op_rename_to_new()\] – e.g. \`SpeciesCategory\` appears here under its
wire name \`CatIdentifier\`.

## Examples

``` r
op_wsdl_type_overrides()
#>   table      legacy_field   wsdl override        kind
#> 1    HL       Valid_Aphia string      int  ices-error
#> 2    CA       Valid_Aphia string      int  ices-error
#> 3    LT DateofCalculation string      int  ices-error
#> 4    HH           Tickler    int   string spec-driven
#> 5    LT           Tickler    int   string spec-driven
#> 6    HL     CatIdentifier    int   string spec-driven
#>                                                                                                                                                                                                                                                                          reason
#> 1                                                                                                                                          Valid_Aphia holds a numeric WoRMS AphiaID; the dictionary types it number(id). ICES's WSDL declaring it string is an upstream error.
#> 2                                                                                                                                          Valid_Aphia holds a numeric WoRMS AphiaID; the dictionary types it number(id). ICES's WSDL declaring it string is an upstream error.
#> 3                                                                                                         HH, HL and CA all declare DateofCalculation int; only LT's operation declares string, for the same YYYYMMDD field. An ICES-side inconsistency, not a real difference.
#> 4 Dictionary types Tickler as enum: icesVocab TS_Tickler is a controlled code list (0-30 plus '-9' = 'no ticklers allowed', a real answer rather than a missing value). Enum data must be string-like, so the codes are stored as strings and keep their labels in the catalog.
#> 5 Dictionary types Tickler as enum: icesVocab TS_Tickler is a controlled code list (0-30 plus '-9' = 'no ticklers allowed', a real answer rather than a missing value). Enum data must be string-like, so the codes are stored as strings and keep their labels in the catalog.
#> 6               Dictionary types SpeciesCategory (wire name CatIdentifier) as enum: icesVocab TS_CatIdentifier is a controlled leveled code list of 56 codes plus '-9'. Enum data must be string-like, so the codes are stored as strings and keep their labels in the catalog.
```
