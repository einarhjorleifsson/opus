# Package index

## Using the dictionary and the archive

### The specification

The dictionary as data. Reach the YAML through these rather than parsing
it, so the shape of the specification is known in one place.

- [`op_field_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_field_spec.md)
  : Build a combined old-name / new-name / type spec from opus's shipped
  dictionary
- [`op_field_name_map()`](https://einarhjorleifsson.github.io/opus/reference/op_field_name_map.md)
  : Build field name mapping from data-dict YAML
- [`op_legacy_field_name()`](https://einarhjorleifsson.github.io/opus/reference/op_legacy_field_name.md)
  : Extract legacy field name from column details
- [`op_translate_dict_names()`](https://einarhjorleifsson.github.io/opus/reference/op_translate_dict_names.md)
  : Translate a parsed DATRAS dictionary from legacy to current field
  names
- [`op_write_dict_yaml()`](https://einarhjorleifsson.github.io/opus/reference/op_write_dict_yaml.md)
  : Write a parsed dictionary to YAML with opus's canonical
  post-processing

### Reading the published archive

Four parquet files that describe themselves. Metadata calls read a
file’s footer, not the file.

- [`opus-archive`](https://einarhjorleifsson.github.io/opus/reference/opus-archive.md)
  : Read the raw DATRAS archive and the dictionary embedded in it
- [`op_archive()`](https://einarhjorleifsson.github.io/opus/reference/op_archive.md)
  : Resolve the archive root
- [`op_con()`](https://einarhjorleifsson.github.io/opus/reference/op_con.md)
  : Connect to one raw exchange table
- [`op_catalog()`](https://einarhjorleifsson.github.io/opus/reference/op_catalog.md)
  : Build the SQL catalog from the files' own footers
- [`op_define()`](https://einarhjorleifsson.github.io/opus/reference/op_define.md)
  : Apply a named filter definition
- [`op_rename()`](https://einarhjorleifsson.github.io/opus/reference/op_rename.md)
  : Rename between the legacy and current naming schemes

### The metadata each file carries

The dictionary, the legacy names, the code labels, the `-9` policy, the
coverage and the known issues, all read from the same file as the data.

- [`op_keys()`](https://einarhjorleifsson.github.io/opus/reference/op_keys.md)
  : List the metadata keys a file carries
- [`op_dict()`](https://einarhjorleifsson.github.io/opus/reference/op_dict.md)
  : The data dictionary, one row per column
- [`op_crosswalk()`](https://einarhjorleifsson.github.io/opus/reference/op_crosswalk.md)
  : The legacy/current name crosswalk, read from the file itself
- [`op_enums()`](https://einarhjorleifsson.github.io/opus/reference/op_enums.md)
  : Enum code/label pairs
- [`op_definitions()`](https://einarhjorleifsson.github.io/opus/reference/op_definitions.md)
  : Reusable definitions and their translations
- [`op_relationships()`](https://einarhjorleifsson.github.io/opus/reference/op_relationships.md)
  : Resolved join keys and column conflicts
- [`op_coverage()`](https://einarhjorleifsson.github.io/opus/reference/op_coverage.md)
  : What the archive actually covers
- [`op_surveys()`](https://einarhjorleifsson.github.io/opus/reference/op_surveys.md)
  : The survey list, without a live ICES call
- [`op_sentinel_meta()`](https://einarhjorleifsson.github.io/opus/reference/op_sentinel_meta.md)
  : The sentinel policy actually applied to this file
- [`op_provenance()`](https://einarhjorleifsson.github.io/opus/reference/op_provenance.md)
  : Who built this file, from what
- [`op_known_issues()`](https://einarhjorleifsson.github.io/opus/reference/op_known_issues.md)
  : Known issues affecting this table

### Sentinels

In most fields `-9` means “not recorded”; in a few it is a documented
answer. These read the policy and measure it against real data.

- [`op_sentinels()`](https://einarhjorleifsson.github.io/opus/reference/op_sentinels.md)
  : Read the sentinel registry
- [`op_sentinel_policy()`](https://einarhjorleifsson.github.io/opus/reference/op_sentinel_policy.md)
  : Resolve, per column, whether a sentinel means absence
- [`op_sentinel_audit()`](https://einarhjorleifsson.github.io/opus/reference/op_sentinel_audit.md)
  : Count sentinel values per column in a parquet file

### Validation

Is the dictionary well formed, and does it still describe the data?

- [`op_validate_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_spec.md)
  : Validate opus specs against real DATRAS data
- [`op_validate_meta()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_meta.md)
  : Validate dataset metadata against dictionary
- [`op_validate_data()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_data.md)
  : Validate dataset values against dictionary constraints
- [`op_validate_full()`](https://einarhjorleifsson.github.io/opus/reference/op_validate_full.md)
  : Run full validation suite
- [`op_validation_problems()`](https://einarhjorleifsson.github.io/opus/reference/op_validation_problems.md)
  : Flatten a data-dict validation report's problems into a data frame
- [`op_flag_violations()`](https://einarhjorleifsson.github.io/opus/reference/op_flag_violations.md)
  : Flag rows with violations against dictionary constraints
- [`op_render_report()`](https://einarhjorleifsson.github.io/opus/reference/op_render_report.md)
  : Validate a table and render the report as a self-contained HTML page

## Building and auditing them

### Converting DATRAS XML to parquet

The four steps of the conversion, in the order they must run: physical
types, names, sentinels, then the types the XML cannot express.

- [`op_cast_wsdl_types()`](https://einarhjorleifsson.github.io/opus/reference/op_cast_wsdl_types.md)
  : Cast a parsed DATRAS table to its WSDL-declared physical types
- [`op_rename_to_new()`](https://einarhjorleifsson.github.io/opus/reference/op_rename_to_new.md)
  : Rename a DATRAS table from ICES's legacy names to opus's current
  names
- [`op_strip_sentinels()`](https://einarhjorleifsson.github.io/opus/reference/op_strip_sentinels.md)
  : Replace sentinels with NA, where they mean absence
- [`op_cast_to_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_cast_to_spec.md)
  : Realise the semantic types the wire format cannot express
- [`op_wsdl_type_overrides()`](https://einarhjorleifsson.github.io/opus/reference/op_wsdl_type_overrides.md)
  : The documented WSDL type overrides

### Field names

What ICES says about renamed fields, and what survives checking against
what the service returns.

- [`op_datras_field_metadata()`](https://einarhjorleifsson.github.io/opus/reference/op_datras_field_metadata.md)
  : Fetch ICES's getDatrasFieldList metadata, as ICES publishes it
- [`op_datras_field_list()`](https://einarhjorleifsson.github.io/opus/reference/op_datras_field_list.md)
  : Derive verified Tier 1 legacy field-name mappings, without
  icesDatras
- [`op_datras_rename_crosswalk()`](https://einarhjorleifsson.github.io/opus/reference/op_datras_rename_crosswalk.md)
  : Build a rename-ready legacy -\> new name crosswalk for one or more
  tables

### The DATRAS web service

- [`op_datras_operations()`](https://einarhjorleifsson.github.io/opus/reference/op_datras_operations.md)
  : List the DATRAS web service's currently exposed operations
- [`op_datras_operation_types()`](https://einarhjorleifsson.github.io/opus/reference/op_datras_operation_types.md)
  : Fetch the field names and types a DATRAS operation actually returns

### ICES vocabularies

Code lists from icesVocab, whose keys follow each field’s legacy name.

- [`op_vocab_resolve_datras_key()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_resolve_datras_key.md)
  : Resolve a DATRAS Tier 1 field to its correct icesVocab key (opus's
  audited proposal)
- [`op_vocab_resolve_key()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_resolve_key.md)
  : Resolve a Field Name to Candidate Vocabulary Keys
- [`op_vocab_resolve_guid()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_resolve_guid.md)
  : Resolve an ICES Vocabulary GUID to Its Key – an Exact Match, Not a
  Guess
- [`op_vocab_get_types()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_get_types.md)
  : Get ICES Vocabulary Types with Prefix Metadata
- [`op_vocab_get_codes()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_get_codes.md)
  : Fetch Code:Meaning Pairs from an ICES Vocabulary Key
- [`op_vocab_first_usable()`](https://einarhjorleifsson.github.io/opus/reference/op_vocab_first_usable.md)
  : Find the First Vocabulary Key with Usable Codes

### Parquet and export

- [`op_inspect_parquet()`](https://einarhjorleifsson.github.io/opus/reference/op_inspect_parquet.md)
  : Inspect parquet file schema
- [`op_describe_parquet()`](https://einarhjorleifsson.github.io/opus/reference/op_describe_parquet.md)
  : Describe columns of a parquet file
- [`op_draft_from_parquet()`](https://einarhjorleifsson.github.io/opus/reference/op_draft_from_parquet.md)
  : Draft a data-dict.yaml from parquet files
- [`op_export_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_export_spec.md)
  : Export dictionary as fully-resolved JSON
- [`op_export_data()`](https://einarhjorleifsson.github.io/opus/reference/op_export_data.md)
  : Export dictionary with per-column data profiles
- [`op_render_spec()`](https://einarhjorleifsson.github.io/opus/reference/op_render_spec.md)
  : Render a data dictionary as a self-contained HTML page
