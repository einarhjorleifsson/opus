# opus development log

Dated development history: root causes, verification evidence, and the
reasoning behind non-obvious decisions. `AGENTS.md` documents opus's
*current* state (working principles, scope, architecture) and does not
carry this kind of narrative; `TODO.md` tracks only what's currently
open. Git commit messages remain the most granular record -- entries
here are a longer-form, human-browsable index of the same history.

Chronological, oldest first (new entries get appended at the bottom,
like a lab notebook).

---

## 2026-07-29 to 2026-08-01 -- initial build

Tier 1 (HH, HL, CA, LT) bootstrap workflow (WSDL seed -> parquet
enrich -> curate), R package scaffold, initial vignettes and test
data. Most field-level verification citations dated "2026-07-29"
throughout the shipped YAML trace back to this period, run against
obus's own icesDatras-fetched archive (see the 2026-08-16 entry below
for why several of those early "100% clean" claims later needed
correcting -- that archive silently scrubbed `-9` before opus ever saw
the data).

---

## 2026-08-02 -- what opus actually is; two systemic audits

**Critical architectural discovery: icesVocab code lookups are
dependent on field *names*, and DATRAS fields have two names (old/
legacy ICES names and new/current names) that sometimes point to
*different vocabularies*.** Example: `Sex` has `TS_Sex`/`AC_Sex`
(ambiguous between trawl and acoustic domains), but `IndividualSex`
does not; `GearEx` has `TS_GearEx` (13 codes) while `GearExceptions`
has `AC_GearExceptions` (1 code) -- both re-verified live 2026-08-08.
Solution adopted: document legacy field names in each column's
`details:` via a standardized `Legacy field name: {OldName}` prefix,
with dual-lookup wrappers in `R/vocab.R` + `R/field_names.R`. Full
discovery notes in `vignettes/articles/technical-notes.md`.

**Corollary, learned the hard way (2026-08-08):** knowing this
abstractly didn't prevent tripping over it. Checking `HH.HaulValidity`
and `HL.SpeciesValidity` against icesVocab using their *current* names
resolved to `AC_HaulValidity` (2 codes) and `AC_SpeciesValidity` (2
codes) -- producing a false "5 of 7 real values missing" / "8 of 10
missing" finding, reported as fact before being challenged.
Re-resolving against their *legacy* names (`HaulVal` -> `TS_HaulVal`,
`SpecVal` -> `TS_SpecVal`) showed a perfect match both directions --
no gap at all.

**Full systematic audit, same day (2026-08-08), all 52 Tier 1 enum
fields, both names checked for every one:** icesVocab is empirically
legacy-name-keyed, cleanly, no exceptions. Of the 21 renamed enum
fields where any vocab match exists at all, 100% (21/21) resolve via
the legacy name; 0/21 resolve via the current name. Overall: 46 fields
get a full bidirectional match on their best candidate, 6 have no
icesVocab entry under *either* name (`RecordHeader`/`RecordType` and
CA's three Sampling Flag fields -- legitimately no vocab exists), zero
genuine gaps once resolved correctly. This is the origin of Working
Principle 9 (audit exhaustively) -- each individual check on 2026-08-02
was genuinely empirical, yet the sweep still missed the answer because
it wasn't exhaustive; the two failures are independent, and both are
needed to actually verify something.

**Enum coverage audit:** Systematically audited all 52 enum fields in
Tier 1 against icesVocab. 35 fields (67%) full coverage; 17 (33%) no
icesVocab match (system/metadata fields); 4 incomplete (HaulValidity
29%, SpeciesValidity 20%, GearExceptions 8%, LengthCode 43%); 1 empty
vocab despite key existing (AgePreparationMethod); 12 exist under both
`TS_`/`AC_` prefixes with ambiguity. Outputs: `enum_field_inventory.csv`,
`enum_enrichment_analysis.md`. Key insight: incompleteness is systemic,
not random -- patterns suggesting domain-specific extensions not in
centralized icesVocab.

**Type source authority:** Three ICES metadata sources claim to define
field types and they diverge. WSDL is authoritative (auto-generated
from server code); getDatrasFieldList is secondary (hand-maintained).
Five confirmed divergences at the time: Year fields (WSDL=int, API=char;
real archive=int), Distance (WSDL=int, API=float; real archive=int).
opus seeds from WSDL only (documented in known-issues #10,
`datras_field_list_type_divergence`).

**What opus really is.** Not a data reformatting tool -- opus is
institutional data governance audit infrastructure. It systematically
exposes where ICES's three metadata sources (WSDL, getDatrasFieldList,
icesVocab) diverge from each other and from real data. The
known-issues registry is an accountability log: evidence, impact, fix.
This reconciliation work is the actual deliverable; the YAML specs are
the vehicle. (A trimmed version of this now lives in AGENTS.md's "What
the project does".)

---

## 2026-08-06 -- removed icesDatras/icesVocab R-package dependencies

Removed opus's R-package dependency on both `icesDatras` and
`icesVocab` (direct web-service calls instead, verified byte-identical
for icesVocab's two endpoints). Building the replacement
(`op_datras_field_list()`, `R/field_names.R`) required cross-verifying
ICES's live `getDatrasFieldList` metadata against each operation's own
ASMX response and the real archive, which surfaced 6 confirmed
ICES-side errors: LT coverage gap (only 22 of 58 real fields), 3 wrong
LT renames, a phantom LT `RecordHeader` field, CA's unverifiable
`IndividualAge`/`AgeRings` row, missing `DateofCalculation`/`Valid_Aphia`
entries, and LT's `Depth`/`BottomDepth` data duplication -- filed as
`data-raw/ICES_ISSUE_REPORT.md` (moved from `inst/` 2026-08-08), not
yet sent to ICES.

Corrected opus's own spec accordingly: `CA.IndividualAge` reverted to
`CA.Age` (the rename rested on an unverifiable metadata row), LT's ~23
shared fields renamed via verified cross-table inference.

Same-day session also produced several documents (`PHASE2_ISSUES_FOR_ICES.md`,
`PHASE3_ROADMAP.md`, `DATRAS_PHASE2_ORIGINAL_NAMES.yaml`,
`ICESVOCAB_MAPPING_AUDIT.md` and related CSVs) containing fabricated
row counts and misattributed sources, discovered when this session's
own rigor caught a specific bad claim. **Resolved 2026-08-07:** all
deleted; every one was untracked, so nothing was lost from git
history.

---

## 2026-08-08 -- data-raw/ reorganized; legacy/new parquet split; type-caster bug found and fixed

**data-raw/ audit and reorg.** Traced every `source()` call and
`Rscript data-raw/X` invocation across the whole repo (not
filenames/headers alone) to build the real dependency graph, confirming
two independent pipelines by actual git history: **spec-building**
(`spec_00_operation_types.R` -> `spec_01_seed_dict.R` ->
`spec_02_curate_dict.R` -> `spec_03_dict_to_qmd.R`, first committed
2026-07-31, builds `inst/DATRAS-data-dict.yaml`) and **data-archival**
(`archive_01_download_config.R`/`archive_02_download.R`/
`archive_03_catalog.R` -> `archive_04_parse_phase2.R` ->
`archive_05_backfill_lt_partitions.R` -> `archive_06_split_legacy_new.R`,
first committed 2026-08-05, downloads the real archive and consumes
the spec pipeline's yaml). Both renamed to a scoped `_0N_` prefix per
pipeline (deliberately two separate sequences, since the pipelines
don't run in one order).

Removed 6 confirmed-dead scripts, each verified individually rather
than assumed from naming: `datras_phase2_stage1.R` (read a spec file
that doesn't exist -- couldn't have run), `xml_to_parquet.R`/`.py` and
`xml_to_csv.py` (standalone converters from an earlier iteration, zero
callers, superseded by the inline parser in `archive_04_parse_phase2.R`),
`ices_api.R` (`op_fetch_datras_field_list()`/`op_fetch_vocab_codes()`,
zero callers, superseded by the exported `op_datras_field_list()`/
`op_vocab_get_codes()`), and `datras_vocabulary.R` (self-declared
deprecated, confirmed zero functional callers). Found but did **not**
remove a real duplicate: `archive_03_catalog.R::datras_get_field_list()`
is a second live implementation, actually called by
`archive_02_download.R` for manifest provenance hashing -- a different
purpose from the package's own `op_datras_field_list()`.

Every rename's cross-references were fixed by exhaustive repo-wide
grep before and after: `source()` calls, usage/help text, man pages
(regenerated via `devtools::document()`), vignettes, TODO.md, and
AGENTS.md. Moved the 9 untracked `*_retired.*` files into
`data-raw/retired/`; deleted the untracked, stray
`data-raw/DATRAS-data-dict_files/`.

**Legacy/new parquet split + full ground-truthing.** `.datras/parquet/LT`
had no partitioned directory (unlike HH/HL/CA) because LT's XML
predates the manifest-tracked downloader; backfilled via
`data-raw/archive_05_backfill_lt_partitions.R` (204 files, 75,310 rows
-- matches the pre-existing consolidated total exactly). That backfill
surfaced two latent bugs in `archive_04_parse_phase2.R` (LT wrongly
required a `RecordType` field it doesn't have; an all-empty XML file
crashed instead of being recorded as `EMPTY_RECORDS`), fixed in both
scripts. Then split the consolidated legacy archive from the curated
spec: `.datras/{HH,HL,CA,LT}_legacy.parquet` (current ICES field
names, full archive) alongside new `.datras/{HH,HL,CA,LT}.parquet`
(opus-curated names -- rename is the only difference) and
`.datras/DATRAS-data-dict-legacy.yaml`, all built by
`archive_06_split_legacy_new.R`. Crosswalk derived from the yaml's own
`Legacy field name:` annotations via the real `op_legacy_field_name()`
(not a second copy of its regex). Found and fixed a bad annotation:
LT's `BottomDepth` details wrongly said `Legacy field name: Depth`
(BottomDepth is its own legacy field, not a rename -- Issue 6).
Independently re-verified the full crosswalk for all four tables
directly against raw XML (at least one non-empty sample per survey,
all 28 surveys per table) -- zero discrepancies.

**Second-look review, same day:** re-verified column *values* (not
just names) survived the rename correctly -- sampled 50 random rows
per table, every column, legacy value equals the renamed column's
value, all four tables. Found the BottomDepth fix above had only
patched the symptom: `spec_02_curate_dict.R`'s `add_legacy_field_names()`
independently rebuilds its own old-name lookup and never inherited the
LT `Depth`/`BottomDepth` exception already applied a few dozen lines
above it -- so the cross-table inference kept wrongly tagging LT's
real, separate `BottomDepth` column. Fixed by excluding it from
`add_legacy_field_names()`'s lookup the same way the other step
already did.

**XML->parquet type casting was silently broken; fixed by moving to
WSDL-only, no yaml, no validation gates (2026-08-08/09).** User found
this by actually using the data: `open_dataset(".datras/parquet/CA")`
then a `str_detect(GenSamp, ...)` filter crashed with a DuckDB
schema-merge error. Root cause: `archive_04_parse_phase2.R`'s
yaml-based `apply_rigid_types(df, rt, spec)` checked `rt %in%
names(spec)`, but `spec` was the *whole* yaml object -- top-level
names are `tables`/`glossary`/`version`, never a table name. Always
true, so the function silently no-opped for every call, every column.
Confirmed via a real per-file schema scan: 16 CA columns and 8 HL
columns end up typed inconsistently across different files for the
same column (e.g. `GenSamp`: `int32` in all-`-9` files, `string` in
files with a real `Y`/`N`, though the yaml already documented GenSamp
as clean `Y`/`N` since 2026-07-29). HH and LT tested clean by luck of
their data, not correctness of the pipeline.

Fix, per two points from the same conversation: (1) this stage should
rely solely on live WSDL for types, never the curated yaml, and
shouldn't even know the word "enum" exists -- WSDL is keyed by the raw
XML's own legacy tag names, exactly what this stage parses, and
enum-ness is a curation conclusion reached by analyzing real data,
downstream of this stage (circular to depend on it here); (2) a
"required fields" completeness gate (reject a record for a missing
expected column) also doesn't belong at this stage -- a validation
judgment, not a type-casting one, removed from both scripts. Built
`data-raw/archive_00_wsdl_types.R`: `apply_wsdl_types(df, rt)`, casting
straight from live WSDL, fetched once per table and cached. Validated
against the two real files that exposed the bug, both now produce
`character` consistently.

Session paused mid-reprocessing (`TaskStop`) partway through the first
full-archive rerun, resumed cleanly after the required-fields fix
landed (unconditional overwrite self-heals a mixed starting state).
Full run, all four tables: 2,968 records written, 813 correctly
classified as genuinely empty ICES submissions (`EMPTY_RECORDS`, zero
`PARSE_ERROR`). Re-ran the schema-inconsistency scan: zero
inconsistent columns, all four tables (was 16 + 8). Reproduced the
user's original failing query: no error.

Simplified `archive_06_split_legacy_new.R`'s Step 1 while rebuilding
on top of the corrected data: instead of migrating a pre-existing file
of undocumented provenance via one-time rename, it now consolidates
directly from the partitioned directory every run -- fully known
provenance, self-heals on reprocessing. Row counts unchanged (145,958
/ 13,754,042 / 5,865,076 / 75,310), now consistently typed.

---

## 2026-08-09 -- legacy-name-primary restructure; icesDatras attribution corrected

**Curation pipeline restructured to be legacy-name-primary; icesVocab
audit extended to all 190 fields, not just the 52 enum ones.** Dated
proof the pipeline's file structure had it backwards: the yaml's own
"verified 2026-07-29" citations predate the very concept of new-named
parquet (invented 2026-08-08/09) by 10 days -- every check necessarily
ran against legacy-named data, yet the yaml stored the *new* name as
primary, the reverse of how data actually flows (raw XML ->
legacy-named parquet -> opus's own rename). Also, `build_vocab_correction.R`
only ever checked the 52 fields already curated as `type: enum` -- the
same blind spot Principle 9 exists to catch, one level up.

Rewrote `spec_01_seed_dict.R`/`spec_02_curate_dict.R` to key every
seed field, correction, and spec entry by legacy (real, on-the-wire)
name throughout (~140 individual substitutions, all 1:1 via the real
crosswalk). Cross-referenced all 40 `shared_field_specs` entries
against real per-table legacy names first; found exactly one case
where a table's legacy name for a shared concept diverges
(`BottomDepth`/`Depth`, Issue 6). `inst/DATRAS-data-dict.yaml` is no
longer hand-curated: a new final step, `spec_03_translate_new_names.R`,
does a pure rename off the newly-primary legacy yaml via
`op_datras_rename_crosswalk()`.

Two real bugs caught by verification: (1) `yaml::read_yaml()` silently
collapses a single-element YAML sequence back into a bare scalar on
read, breaking write-back for length-1 array fields -- fixed by
re-wrapping length-1 unnamed values before translating. (2) A
structural diff of the regenerated yaml against the pre-restructure
version caught a genuine content loss: LT's `BottomDepth` lost its
description and duplication note once the two tables' legacy names for
this field diverged -- fixed with an explicit backfill.

**Full audit (`build_vocab_field_audit.R`), all 190 fields by legacy
name against live icesVocab**, two stages (name-match, then
value-match): 115/190 zero candidates (expected, mostly genuine
measurements); 75/190 with >=1 candidate, 46 already-known enum
fields; 29 fields never typed `enum` still got a name match -- 16
already documented, 6 never checked before this sweep. Of those 6:
`Ship`->`TS_Ship` a false lead (79% of real values not covered, same
shape as known `Survey`/`Country` false leads); five genuine exact
matches, zero gaps: `Year`->`Year`, CA's `Maturity`->`TS_Maturity`,
HH's `DepthStratum`->`TS_DepthStratum`, HH+LT's `Tickler`->`TS_Tickler`,
HL's `CatIdentifier`->`TS_CatIdentifier`. Filed as Issue 9 in
`data-raw/ICES_ISSUE_REPORT.md`.

**icesDatras attribution corrected.** Earlier documentation (including
this log's own prior entries, since superseded) described `icesDatras`
as silently hand-patching `getDatrasFieldList()` (a fabricated
`lt_extra` table for LT, explicit overrides). Checked directly against
the current official `ices-tools-prod/icesDatras` on GitHub: its
`getDatrasFieldList()` is four lines -- fetch, parse, return. No
patches, no overrides, no `data-raw/` directory at all. That
patch-narrative described a personal development fork
(`einarhjorleifsson/icesDatras`, branch `einar_dev/integration`)
installed locally at the time, not the official package. One specific
claim this fed was actively wrong, not just imprecisely attributed:
`getDatrasFieldList()`'s CA `IndividualAge`/`AgeRings` row (Issue 4)
was described as something the icesDatras patch "still trusts" -- but
the fork's own patch had already fixed that exact row three weeks
before the report text was written. Every citation across opus
(comments, roxygen docs, the ICES issue report, the -9-sentinel claim
in the yaml) was re-checked against the current official repo and
corrected: retracted where the citation only exists on the fork (the
hand-patch narrative, `build_datras_schema.R` and siblings -- none
exist upstream), left in place and re-pointed where the underlying
fact turned out genuinely true of the official package too (the -9
scrub, real and current in `parseDatras()`, mis-cited as
`applyDatrasTypeSchema()`, which doesn't do it).

---

## 2026-08-10 -- Tickler/CatIdentifier retyped enum; undeclared icesVocab dependency fixed

The two fields flagged 2026-08-09. Re-verified fresh directly against
the real legacy parquet: HH's Tickler (9 distinct values) and LT's
Tickler (3, a subset of HH's) both fully covered by `TS_Tickler`'s 32
codes; HL's CatIdentifier (13 distinct values) fully covered by
`TS_CatIdentifier`'s 56 codes. Both vocab keys turned out to be
genuine controlled code lists once actually read, not just
name-matches. Retyped `enum` with the full vocab code list as
`values`.

Left `Year`, `Maturity`, `DepthStratum` (the other three matches from
the same sweep) unchanged, each for a distinct reason: `Year` is a
continuously-advancing ordinal, not a fixed closed set; `Maturity`'s
coding depends on the sibling `MaturityScale` field, so `TS_Maturity`'s
63 codes are plausibly a union across several scales; `DepthStratum`
is survey-specific per its own description, in tension with one
universal vocab key.

Found and fixed a real, unrelated bug while building the generic
version of this: the pre-existing `Gear` enum called `library(icesVocab);
getCodeList('Gear')` directly -- the *real* external package, not
opus's own `op_vocab_get_codes()` -- despite `icesVocab` appearing in
neither `Imports` nor `Suggests`. Would have failed on any machine
without that package, quietly contradicting opus's "zero R-package
dependency" claim. Confirmed byte-identical output (99 codes) before
generalizing.

Verified: structural diff of the regenerated yaml against the
pre-change version showed exactly the 3 intended changes and nothing
else. `devtools::check()` clean.

---

## 2026-08-16 -- data-dict feature adoption; a major archive-integrity bug; documentation architecture change

Started as a review of new data-dict features (`relationships`,
`todo`, `definitions`, assertions, the JSON/HTML `report` format,
`render`) opus wasn't yet using; became the single most consequential
session since the 2026-08-08/09 type-casting fix.

**`relationships` implemented.** HH's 8-field composite key marked
`primary_key`; HL/CA/LT's matching columns `required, foreign_key`;
three joins declared. Collapses four copies of the same prose
(previously hand-written per table) into one structurally-checked
fact. Caveat, confirmed by testing: `validate-data`'s `D05` only
checks single-column foreign keys, so this composite key always
reports `unevaluated` -- spec-level correctness only, no automatic
cross-table orphan detection.

**A real, systemic archive-integrity bug, found via that test.**
Testing the relationships surfaced a contradiction: `known-issues.yaml`
said CA's `HaulNo` carries a `-9` sentinel with "0 true nulls," but
`.datras/CA.parquet` showed 288,581 true nulls, zero `-9`. Root cause:
`archive_04_parse_phase2.R`/`archive_05_backfill_lt_partitions.R` each
carried a `GLOBAL_SENTINELS` list (`-9, -99, -999, -1, -5, -95, -100,
-900, 88888888`) applying a blanket, unconditional sentinel-to-`NA`
conversion across every column, before type casting -- introduced
between the pipeline's 2026-08-05 commit and the 2026-08-08 reorg,
*after* the `-9` finding had already been verified as real, non-null
data on 2026-08-07. Confirmed against raw XML: `CA_BTS_2004_Q3` has
513 literal `<HaulNo>-9</HaulNo>` tags, all silently becoming `NA`.

Not confined to one field: a full re-scan for all 9 sentinel values
across every numeric column found 101 (table, column, sentinel)
combinations with real counts. Worst: `HH.Tickler` -- icesVocab's own
code for `-9` is "No ticklers are allowed," a real answer, not an
absence of one -- was `-9` for 113,645 of 145,958 rows (78%), the
modal value. This directly undermined the 2026-08-10 Tickler/CatIdentifier
"zero gaps" finding: that check ran against an already-silently-scrubbed
archive.

Fix: removed `GLOBAL_SENTINELS`/`replace_sentinels()` entirely from
both scripts (sentinel *meaning* is a curation conclusion, not a
type-casting one -- same reasoning as the enum-detection fix). Full
reprocess from raw XML, all four tables: identical Success/Error
counts to the 2026-08-08/09 baseline. `op_flag_violations()`
re-confirmed the original finding exactly, now correctly `-9` not
null. Full writeup, including the quantity/ordinal/id/enum triage
technique for telling "standard missing" apart from "field-specific
meaning," in `vignettes/articles/technical-notes.md` section 4.

**Six field-level spec fixes followed, each root-caused against the
rebuilt archive:**
- `HH.SwellHeight`/`LT.SwellHeight`: retyped `number(quantity)` (was
  wrongly `enum` on LT, matching vocab codes neither table's real data
  uses -- confirmed exhaustively across all 580 registered vocab
  keys). Range `[0, 13]` for HH, settled using `WindSpeed` at the same
  haul as an independent check (a real discontinuity, not an
  arbitrary cutoff). LT is a byte-for-byte copy of HH's value
  (55,914/55,914 matched) and inherits HH's range/reasoning.
- `CA.Age`: `-9` (1,995,814 rows, 34%) was entirely undocumented.
- `DateofCalculation` (HH/HL/CA): `-9` (5.76-7.93%) already excluded
  by the declared range, just never named.
- `Quarter`/`Tickler`/`CatIdentifier`: live WSDL declares all three
  `int`, not string -- an accepted, permanent divergence, same class
  as the already-accepted `Valid_Aphia` pattern.

**Checked whether other "shared" fields are also literal HH copies**
-- ~30 are (100% or near-100%). Three real exceptions documented
instead of forced to match: `CA.GearEx` (92.27% -- CA supplements
HH's generic `-9` with a real code the other 7.73%, never
contradicts), `LT.Rigging` (95.33% at the time -- see the 2026-08-17
entry below for why this needed rechecking), `LT.HaulVal` (99.97%,
negligible). Diagnosed the 2.7% LT-to-HH composite-key match residual:
2,010 of 2,026 rows are `Survey=BTS, Year=2025, Quarter=1`, where HH's
own submission is genuinely empty -- an ICES-side submission gap
(`known-issues.yaml`'s new `lt_bts_2025_q1_orphaned`); the remaining
16 (`NS-IBTS`) later diagnosed as a different, still-open cause since
HH has abundant real data for both exact cells.

**`todo`/`definitions` adopted for the first time.** Six `todo:`
entries convert "flagged for review, not investigated"-style prose
into structured, `validate-spec`-visible (S31) notes. One
`definitions` entry: `CA.linkable_to_hh` (`HaulNo != -9`).

**`op_flag_violations()` reconsidered, not deprecated.** Confirmed the
CLI's report row-cap (5 per problem) isn't configurable, so exhaustive
per-row marking still can't be replaced by the report format,
correcting the function's own (false) docstring justification. Added
`op_validate_spec(json = TRUE)` and `op_validation_problems()`. 21
exported functions total, not 17.

**Documentation architecture decided: `render`, not the hand-rolled
Quarto generator.** `spec_04_dict_to_qmd.R` and its three generated
`.qmd` files removed; data-dict's own `render` (`op_render_spec()`)
does everything the generator did plus a relationship diagram, search,
and live data profiling (and actually renders `relationships`, which
the generator never did). `known-issues.yaml` gets no replacement page
(confirmed `render` rejects it -- never a real data-dict.yaml
document). `render` stays an on-demand tool, nothing committed --
`.datras/`'s full local archive is continuously growing, so a profiled
page can't be a "kept in sync" repo artifact. `op_render_spec()`
gained a `data_dir` parameter for exactly that use case.

**Follow-through, same day: two real bugs fixed in `.validate_via_dict()`**
(`R/validation.R`) that had silently made `op_validate_meta()`/
`op_validate_data()` non-functional against the shipped dictionary.
(1) The table end-boundary scan looked only for the next `- name:`
line, so the *last* table (LT) ran off the end and swallowed
`relationships:`/`glossary:` -- fixed by stopping at any unindented
line. (2) Once fixed, a second bug surfaced: removing an existing
`source:` block dropped only that line, not its indented `parquet:`
child, producing invalid YAML for every table -- fixed by walking
forward while lines stay nested. Verified against all four tables:
both validate cleanly now, 3 `M01` type mismatches for HH (`Quarter`,
`Month`, `Tickler`), all documented divergences (closed one genuine
gap this surfaced: `Month` had the same divergence as `Quarter`/
`Tickler` with no `details:` note of its own -- added).

**Pre-staging review, same day:** a three-part review before staging
the day's work -- (1) compared opus's yaml against data-dict's own
canonical worked examples; (2) audited against the data-dict CLI's
`skill-read`/`skill-create` prompts as a rubric; (3) a from-scratch
structural review of the whole repo. Two fixes landed directly:

- **`AgeSource`/`AgePrepMet` were resolving to redirect-only icesVocab
  keys.** `TS_AgeSource`/`TS_AgePrepMet` turned out non-authoritative
  -- each one's own icesVocab `Description` is a bare "see X"
  cross-reference to a different domain, invisible to name-matching.
  Real CA data matches `SampleType`/`PreparationMethod` exactly,
  code-for-code. Fixed in `spec_02_curate_dict.R`; `ICES_ISSUE_REPORT.md`
  Issue 8 gained an addendum on the general redirect-without-structure
  problem.
- **A real bug caught mid-fix:** the first attempt silently did
  nothing. Root cause: the entries lived in `col_labels`, whose apply
  loop hardcodes the update to `label` alone, silently discarding
  every other field with no warning. Fixed by moving to `field_specs`.
  Whether `col_labels`'s loop should instead reject unexpected keys
  outright is tracked in TODO.md.
- **Three CA sampling-flag columns (`GenSamp`/`StomSamp`/`ParSamp`)**
  had the same stale "100% clean" claim already fixed for
  Tickler/CatIdentifier/Age/SwellHeight, just missed by that pass --
  each was documented 2026-07-29 as clean Y/N, but that check ran
  against the same pre-scrubbed archive. Re-verified: `-9` is now
  dominant (82.9-85.6%) in all three.

Found the real provenance of `inst/*.parquet` along the way:
`data-raw/GENERATE_test_data_ns_ibts_2026q1.R` (2026-07-31) -- a
narrow single-survey/quarter extract from **obus's** local files, not
a broad sample. `inst/*.parquet`'s staleness relative to corrections
made since (e.g. `DateofCalculation`) is deliberately unresolved (see
TODO.md's D1 item); a draft resampling script,
`data-raw/archive_07_build_test_samples.R`, exists on disk, untracked,
pending that decision.

**Session-close correction, same day:** a post-commit status check
found three things investigated and verbally reported but never
actually written into AGENTS.md/TODO.md: the `swell_height_type_mismatch`
stale cross-reference, the render-adoption process lesson (below), and
`archive_07_build_test_samples.R`'s own false provenance claim. All
three re-added. **Lesson:** a verbal "still open, tracked" claim isn't
reliable on its own -- verify against the actual backlog file, not
memory of having written something down.

**Process lesson, written up late (should have been recorded
2026-08-08):** `render` was adopted 2026-08-08 (commit `638c9ac`), but
that decision was never recorded in AGENTS.md at the time -- so a
brand-new hand-rolled Quarto generator got built anyway two days
later and survived 8 days until this session found and removed it.

---

## 2026-08-17 -- read.delim() T/F-to-logical bug; dead R/ files removed; docs restructured

**A second, independent archive-integrity bug, root-caused and fixed:
`read.delim()`'s T/F-to-logical auto-coercion.** The "new
archive-integrity bug" flagged at the end of 2026-08-16 (literal
`"TRUE"`/`"FALSE"` text in several enum columns) was root-caused.
Checked raw XML first: ICES's real submissions are clean
(`<SpecCodeType>T</SpecCodeType>`, one character) -- the corruption is
entirely opus's own pipeline, not an ICES-side problem, so (unlike the
sentinel-scrub bug, similarly opus's own fault) no `known-issues.yaml`
entry was warranted.

Root cause: `archive_04_parse_phase2.R` and
`archive_05_backfill_lt_partitions.R` each carry their own independent
copy of `parse_xml_to_dataframe()`, both calling `read.delim(con,
stringsAsFactors = FALSE, na.strings = "")` with no `colClasses`, so
R's own type-guessing runs. Confirmed directly: `read.table`'s guesser
coerces bare `T`/`F`/`TRUE`/`FALSE` to `logical` (not `True`/`False`/
lowercase). Any file where a column's real values happen to be a
subset of `{T, F}` -- e.g. an HL file with no `W`-coded rows for
`SpecCodeType` -- silently became a `logical` vector at parse time,
before `apply_wsdl_types()` ever ran; its later `as.character()` cast
can't recover the original text (`as.character(TRUE)` is `"TRUE"`,
not `"T"`). Same failure shape as both the 2026-08-08/09 type-caster
bug and the sentinel scrub -- an earlier, implicit, per-file-value-
dependent step silently destroying information before the later,
correct, explicit step ever sees it.

Exhaustive scope check (every string column, all four tables) found 7
`(table, column)` pairs, one more than the 6 previously listed --
`CA.SpeciesCodeType` (514,216 rows) had been missed by the earlier ad
hoc discovery. Total ~2.12M affected rows, confirmed zero in LT:
`HH.DoorType` (733), `HH.Rigging` (1,784), `HL.DoorType` (60,844),
`HL.SpeciesCodeType` (1,536,333), `CA.DoorType` (9,141),
`CA.SpeciesCodeType` (514,216), `CA.IndividualSex` (87).

Fix: added `colClasses = "character"` to both scripts' `read.delim()`
call. Validated against a known-bad file (`HL_SP-NORTH_2009_Q3`, real
value `T`) before touching the full archive. Full reprocess, all four
tables: Success 2968 | Error 813 (all `EMPTY_RECORDS`) -- identical to
the 2026-08-16 baseline. Re-split legacy/new: row counts unchanged.
Re-ran the exhaustive scan: zero rows anywhere still equal
`TRUE`/`FALSE`. Spot-checked: `HL.SpeciesCodeType`'s `T` count
(2,008,425) exactly equals the old `T` + `TRUE` counts combined -- no
rows lost, only correctly retyped.

**Checked whether this had contaminated an existing conclusion -- it
hadn't.** The 2026-08-16 HH-vs-LT `Rigging` "95.33% match" was a
plausible suspect, since LT had zero rows affected by this bug while
HH.Rigging had 1,784 -- a row-level `"TRUE"` (HH) vs `"T"` (LT)
comparison for the same real haul would have shown a false mismatch.
Recomputed post-fix: 69,064/72,483 = 95.28% match, mismatches 100%
`FB`/`FW` swaps (3,419 -- the exact count already cited in
`spec_02_curate_dict.R`'s own comment), zero residual `TRUE`/`T`-shaped
mismatches. The small shift is denominator noise, not contamination --
the original conclusion holds. Worth having checked regardless: the
mechanism was real and plausible, it simply didn't reach far enough
into this particular downstream comparison to change its answer.

**Removed the 6 dead three-phase-bootstrap `R/` files**
(`op_apply_curated_spec.R`, `op_audit_yaml_phase2_mismatch.R`,
`op_build_final_yaml.R`, `op_check_type_mismatch.R`,
`op_enrich_stage2_yaml.R`, `op_minimal_yaml.R`). Verified empirically
before deleting: grepped the whole repo for each function name, found
zero real callers. `NAMESPACE` (hand-frozen, not roxygen-managed) had
zero `export()` entries for any of the six -- despite `@export` tags,
they were never actually part of the shipped API; the six `man/*.Rd`
pages existed only because roxygen2 generates a page for any
`@export`-tagged function regardless of NAMESPACE.

Read all six fully before deciding remove-vs-repurpose. Each
implements one phase of an abandoned three-phase merge design (WSDL
seed -> icesVocab enrich -> apply curated spec -> build final), and
every one requires an already-existing "curated_yaml" as input -- the
exact catch-22 the current `spec_00`(crawl)->`01`(seed)->`02`(curate)->
`03`(translate) pipeline was built to avoid, using one single verified
crosswalk instead of each function's own ad hoc lookup.
`op_check_type_mismatch()` additionally has a dead tautological branch
(`is_renamed && !is_renamed`, always `FALSE`). Verdict: remove, not
repurpose. `devtools::document()` correctly left `NAMESPACE` untouched
and auto-deleted the six orphaned man pages. `devtools::check()` clean
throughout.

**AGENTS.md/TODO.md restructured; this file created.** User flagged
that AGENTS.md had grown from 89 to 371 lines since 2026-07-31, every
single commit adding net content, never once trimmed -- duplicating
detail that git commit messages already carry. Considered and
rejected `NEWS.md` as the name for a split-out history file: that's
the R-ecosystem convention for package *consumer* release notes
(`tools::news()`, pkgdown's Changelog page), and opus has exactly one
user who is also its maintainer and will likely never have others --
there's no consumer audience to serve with that convention. Settled on
`DEVLOG.md` instead (this file), added to `.Rbuildignore` alongside
AGENTS.md/TODO.md as an internal working doc, not a package artifact.
AGENTS.md trimmed to current-state-only (principles, scope,
architecture); TODO.md trimmed to current backlog only, with resolved
items deleted outright rather than kept as struck-through paragraphs
(their story lives here and in git log instead). All of the historical
narrative above this entry was migrated from AGENTS.md's "Open Items"
section and TODO.md's resolved-item explanations, not rewritten from
memory.

---

## 2026-08-17 (continued) -- a fourth ICES data source found; full icesVocab snapshot built; Issue 11 filed

Investigating why `CA.HaulNo` has no icesVocab entry (a side question
during the AGENTS.md/TODO.md restructure above) led to a real, unplanned
discovery. Checked all 580 registered icesVocab code-types for anything
containing "haul" -- zero, confirming `HaulNo`/`HaulNumber` genuinely has
no controlled vocabulary under any name, prefix, or key, consistent with
it being a plain sequential identifier rather than a categorical code
(same class as `RecordHeader`/`RecordType` and CA's Sampling Flag
fields, already known to have none).

**Found and fetched ICES's real field-description spreadsheet** --
`DATRAS_Field_descriptions_and_example_file_December2025.xlsx`, linked
from the DATRAS format-description page. This is the closest thing to
the "Technical Reference" AGENTS.md has cited as one of opus's three
consolidated sources since the project's earliest days, but which had
literally never been fetched or checked against anything before this.
Downloaded and cached (`data-raw/build_field_description_snapshot.R`,
matching the existing hash-stamped snapshot convention).

Key findings from its "General Notes" sheet: an ICES-wide documented
convention -- **"for the fields with no information but header, please
submit -9"** -- the first time opus has had an actual ICES citation for
this, rather than inferring it field-by-field from icesVocab code
descriptions. Applies even to `HaulNumber` despite it being marked
`Mandatory: Yes` in the HH/CA field sheets ("mandatory" means "must be
present," not "must be a known value"). `HaulNumber`'s own description
is just "Sequential numbering of hauls during cruise" -- no key/
uniqueness declaration, consistent with opus's own `relationships`
treatment (part of an 8-field composite key, never unique alone) but
silent on CA's specific row-grain question.

`StatisticalRectangle`'s spreadsheet entry independently corroborates a
decision opus already made on 2026-07-29 (`type: string`, not `enum`,
with a `details:` note reading "not a fixed enum given the size of the
grid") -- the spreadsheet describes it via a geometric rule (0.5°
latitude x 1° longitude grid), not a code list, matching that reasoning
exactly, from a completely independent source. Nothing to fix; good to
have confirmed twice.

**Two fields found that opus doesn't have at all:** `ReasonHaulDisruption`
(HH) and `PreservationMethod` (CA), both explicitly called out as new in
the spreadsheet's December-2025 version notes. Checked live WSDL
(`getHHdata`: 69 fields, `getCAdata`: 34 fields) -- neither field
present. Checked the real downloaded archive
(`.datras/HH_legacy.parquet`/`CA_legacy.parquet`, also 69/34 columns) --
zero occurrences anywhere. So the spreadsheet says these fields exist;
the other two authoritative sources (live WSDL, real submitted data)
both disagree. Per Working Principle 1 (real data is ground truth) and
Principle 4 (don't guess; document), there is nothing to add to opus's
production yaml yet -- no real data exists to characterize either field
against. Filed as Issue 11 in `data-raw/ICES_ISSUE_REPORT.md` instead.

**A genuinely better vocabulary-resolution mechanism, found by accident.**
The spreadsheet's `Vocab` column is populated in exactly 1 of 154 field
rows -- `CA.PreservationMethod`, with a direct icesVocab codetypeguid URL
(`2f5a5876-c572-42bc-9348-3526ce413c59`). Checked the raw icesVocab
`CodeType` API response directly: it carries `guid`/`id`/`modified`
fields that `op_vocab_get_types()` had always silently discarded. The
spreadsheet's GUID resolves to exactly one code-type
(`key = "PreservationMethod"`, bare, no prefix) -- an exact,
ICES-declared match, unlike every other vocab-key resolution in this
project's history, which is explicitly caveated as a name-based guess
(`op_vocab_resolve_datras_key()`'s own docs: "always a guess, never an
ICES-declared fact"). Added `op_vocab_resolve_guid()` (R/vocab.R) and
extended `op_vocab_get_types()` to retain the `Guid`/`Modified` columns
(22 exported functions now, not 21). Not yet useful for
`PreservationMethod` itself, since that field isn't live anywhere yet --
but a real, reusable improvement for the next external source that
hands opus a GUID instead of a name to guess from.

**Built opus's own full icesVocab catalog snapshot**, at the user's
suggestion: they'd been using a `library(icesVocab); map(types, getCodeList)`
pattern for exactly this, which uses the real `icesVocab` package opus
removed 2026-08-06. Same idea, opus's own direct-HTTP way instead
(`data-raw/build_icesvocab_snapshot.R`): loop `op_vocab_get_types()`'s
580 code-types through `op_vocab_get_codes()`, cache the result with the
same hash-stamped provenance as every other ICES-source snapshot. Full
run: 557/580 code-types have >=1 code, 147,271 total (type, code) rows,
~5 minutes (580 live HTTP calls). Makes future audits that need many
codes at once (like this session's own field-by-field checks) fast,
offline, and reproducible against a fixed point in time, instead of
hundreds of live round-trips per run. Doesn't replace
`op_vocab_get_codes()`/`op_vocab_resolve_key()` for one-off live
lookups -- those stay simple and correct for a single field.

**Data Sources section in AGENTS.md now documents four sources, not
three** -- the field-description spreadsheet added as source #4, with
an explicit note that its `Vocab` column is nearly always empty (1/154
rows), so it mostly doesn't double as an icesVocab cross-reference.
`devtools::check()` clean (0 errors, 0 warnings, 0 notes) throughout.

**`NAMESPACE` switched from hand-maintained to roxygen2-generated.**
Having to manually add `op_vocab_resolve_guid()`'s export line moments
after writing it (`devtools::document()` printed the same "Skipping
NAMESPACE... not generated by roxygen2" message it always has) prompted
fixing the root cause instead of continuing to patch around it -- this
exact hand-maintenance gap is what let the six dead bootstrap-workflow
functions carry a live `@export` tag with no real NAMESPACE entry for
who knows how long, caught only by this session's own audit.

Verified safety before touching anything, not assumed: cross-checked
every `@export`-tagged function in `R/*.R` (22) against every
`export()` line in the hand-written `NAMESPACE` (22) -- exact match,
both directions, so the switch changes zero functions' export status.
The two `importFrom(yaml, ...)`/`importFrom(jsonlite, ...)` lines had
no corresponding `@importFrom` roxygen tag anywhere and zero bare
(unprefixed) call sites in the actual code -- every real call is
already fully-qualified (`yaml::read_yaml()`, `jsonlite::fromJSON()`)
-- so they were dead NAMESPACE entries, safe to drop.

Replaced `NAMESPACE`'s content with the `# Generated by roxygen2: do
not edit by hand` header roxygen2 requires before it will touch a file,
then ran `devtools::document()`: regenerated exactly the same 22
exports (alphabetically sorted), zero `importFrom` lines, confirming
the safety check above. `devtools::check()` clean. Going forward, any
new `@export` tag becomes live automatically on the next
`devtools::document()` -- the whole class of bug this session hit
twice (dead files with orphaned tags, a new function needing a manual
NAMESPACE edit) can't recur.

---

## 2026-08-17 (continued) -- a full remediation plan, not just a priority order

User's own instinct, mid-triage of the field-gap audit's findings (81%
`-9` on `CA.FishID`, 32% on `AreaCode`, 41 spreadsheet-vs-opus
conflicts): "small issues have been known to become bigger issues
later on in our prior processing" -- don't just prioritize a fix list,
plan it properly first. Backed by this project's own history: the
sentinel-scrub bug and the `read.delim()` T/F coercion bug both started
as one small anomaly. Entered plan mode; used two Explore agents in
parallel (root cause of the 41 missing-`required` fields; what
`CA.FishID`/`CA.AreaCode` actually are) and one Plan agent to validate
the resulting tier structure before writing the final plan
(`~/.claude/plans/tender-napping-bee.md`) and getting explicit approval
-- see that file for the full investigation writeup this entry
summarizes the *execution* of.

**Tier 0 (exhaustive sweep) itself caught a mistake before acting on
it.** The first grep for "verified 2026-07-29" citations in
`spec_02_curate_dict.R` was case-sensitive and found 11 sites. A second,
case-insensitive pass -- run specifically because the whole point of
this tier was not repeating "fixed one instance, missed the pattern" --
found 17 more, including `UnitWgt`/`UnitItem`/`LTSZC` (whose citations
used capital "Verified"). Checked all 28 candidate sites against current
`.datras/*_legacy.parquet`: 6 (`OSPARArea`, `MSFDArea`, `PARAM`, `EEZ`,
`NMArea`, `Valid_Aphia`) turned out genuinely clean (true nulls, not
sentinels) -- ruled out empirically, not assumed clean because they were
already suspected innocent.

**Tier 1: 13 fields fixed, same root cause as the already-known
sentinel-scrub bug, just missed by its own fix's verification sweep.**
`CA.FishID`, `CA.AreaCode`, `HH.StNo`, `HH.StatRec`, `HH.DepthStratum`,
`HH.HydroStNo`, `CA.AreaType`, `CA.Maturity`, `LT.LTSZC`, `LT.UnitWgt`,
`LT.UnitItem`, `LT.TYPPL`, `LT.LTPRP` -- all had 0 true nulls in the
current archive but were documented (originally verified 2026-07-29,
against obus's own pre-fix icesDatras archive) as substantially
"unpopulated." `LT.TYPPL` was the most dramatic: cited as "very sparse,
only 162 of 79,451 rows populated" -- the 162 was exactly right, the
other 79,289 rows were never absent, they were `-9` (99.79% of the
table). Plus 16 shared HH/LT gear and environmental-measurement fields
(`CodendMesh`, `DoorSpread`, `WarpDen`, etc.) got the same "`-9` is the
ICES-wide sanctioned convention" footnote already established for
`HaulNo` -- HH's own rates often exceed LT's (`WarpDen`: HH 96.1%, LT
60.3%), the modal value in both tables for several fields, not the
exception. `known-issues.yaml`'s `ca_haulno_unlinkable_to_hh` updated
with the same citation, sharpening its open question from "is -9 valid
here" to "why are so many mandatory composite-key values missing at
all." Batched into one `spec_02`/`spec_03` run; verified via structural
diff (order-insensitive for enum value sets, having learned from an
earlier false alarm over `Gear`'s cosmetic key-reordering -- confirmed
content-identical, never root-caused, now in `TODO.md`): exactly 52
`details`-only changes, nothing else. Committed separately from Tier 2
(`c74d4a2`) at the user's request, specifically so each commit's diff
stays reviewable against one coherent root cause rather than several
bundled together.

**Tier 2: a general mechanism, not a hand list -- and it repaired a bug
already in production.** 35 fields marked `Mandatory: Yes` in the
field-description spreadsheet had no `required` constraint in opus's
own spec. Root cause (an Explore agent's finding): `constraints` is set
by exactly two mechanisms in `spec_02_curate_dict.R` -- the composite-key
loop (2026-08-16) and 4 unrelated one-off hand edits -- and there had
never been a general mandatory-ness mechanism, because there had never
been a *source* for ICES's Mandatory flag before this session. Built
one: read the spreadsheet's Mandatory column programmatically, translate
curated names to legacy via `op_datras_rename_crosswalk()`, apply
`required` to any field lacking a stronger constraint whose real current
null rate is under 0.5%. All 35 qualified automatically; zero needed the
review-holdback path.

Before writing this, a Plan agent's validation pass found a real risk:
`apply_col_update()`'s `constraints` handling was a plain overwrite, not
a merge -- the new mechanism could have silently dropped a
composite-key field's `foreign_key` constraint. Fixed to a
de-duplicated union first. Verifying the fix's effect afterward found it
wasn't just precautionary: `HH.HaulNo` and `HH.Year` had *already*
silently lost their original `field_specs`-declared `required`
constraint (down to `primary_key` alone) the moment the 2026-08-16
composite-key loop first ran, undetected until this fix organically
restored it. Confirmed all 32 composite-key `foreign_key` constraints
intact afterward -- none dropped by the new loop. Structural diff:
exactly 37 `constraints`-only changes (35 new + 2 restored). Committed
separately (`a5d31a7`).

**Tier 3: closed a 2026-08-02 gap that had sat unfiled for over two
weeks.** `Year`'s WSDL-vs-documentation type divergence was noted
2026-08-02 (WSDL says `int`, `getDatrasFieldList` says `char`) and this
file's own narrative described it as "documented in known-issues #10" --
but it was never actually written into `inst/DATRAS-known-issues.yaml`
or `data-raw/ICES_ISSUE_REPORT.md`, confirmed by grepping both directly.
Today's field-gap audit independently corroborated it from a third
source (the field-description spreadsheet also says `char`) and found
the identical pattern for `SpecCode` (HL, CA). Filed as
`datras_field_list_type_divergence` in `known-issues.yaml` and Issue 12
in `ICES_ISSUE_REPORT.md`, framed correctly: not a bug in opus's own
spec (which already sides with WSDL and real data, correctly), but two
independently-maintained ICES documentation sources landing on the same
wrong answer, years apart, never reconciled against the live contract
they both describe.

**Tier 4: promoted the audit script; restructured known-issues.yaml
using today's own findings as the design material.**
`build_field_gap_audit.R` documented in `AGENTS.md` alongside
`build_vocab_correction.R`/`build_vocab_field_audit.R` -- none of which
had a "standalone audit tooling" section to live in before this, an
incompleteness of its own worth fixing while adding the new one, not
just plugging in the new script next to a gap. `known-issues.yaml`
gained a `scope` field (`field-level` / `systemic` / `opus-internal`) on
all 8 entries: the mapping fell out cleanly from what already existed --
5 entries are single-field findings, `icesVocab_gaps` and today's new
`datras_field_list_type_divergence` are genuinely systemic (one root
cause, multiple otherwise-unrelated fields), `sentinel_replacement_data_loss`
was already distinctly opus's own fault. Closes a `TODO.md` item that
had been open since before this session, designed around real examples
instead of guessed at in the abstract, exactly as planned.

Every tier verified with `devtools::check()` (clean throughout) and,
where a yaml regeneration was involved, a structural diff confirming
the change touched exactly what was intended and nothing else -- the
same discipline this project has applied to every field-level fix since
2026-08-08.

---

## 2026-08-17 (continued) -- why-opus.qmd and using-opus.qmd dropped; stale shipped test data removed; four generator bugs fixed

Working through `TODO.md`'s backlog this session surfaced a live,
uncommitted edit in `vignettes/articles/why-opus.qmd`: the user had
started annotating its own flagship example ("EINAR: It is wrong to
claim HaulNumber is supposed to link individual fish records back to
the haul in which they were captured...") but the note cut off
mid-sentence. Rather than reconstruct the intended correction, the user
chose to drop the file outright. Re-reading the rest of the vignette
confirmed this was a reasonable call on its own terms, not just
deference to the interrupted edit: past that one example, the remaining
sections (`What opus does`/`doesn't`, `Scope`, `Why now`, `The format`)
restate `AGENTS.md`'s own "What the project does"/Working Principles
content more thinly, with no second concrete example to fall back on.
Deleted (`git rm -f`, discarding the uncommitted note along with it,
per the user's explicit instruction); removed the now-dead pointer at
`AGENTS.md`'s former line 30.

**`vignettes/articles/using-opus.qmd` dropped too**, closing the
`TODO.md` backlog item that had left its fate undecided. Reading the
full file (untracked since 2026-07-30, per its own mtime -- this was
long-standing debt, not something drafted this session) confirmed it
documents a project phase that no longer exists: a "descriptive vs.
strict icesVocab-only" two-YAML split (today's actual split is
legacy-name vs. curated-name, per `AGENTS.md`), and a
`known-issues$issues` list with `title`/`status`/`description` fields
(today's registry is `known_violations`, keyed by
`id`/`severity`/`scope`/`field`/`table`/`issue`/`extent`/`implication`).
Every `{r, eval=FALSE}` chunk in the file would error against the
current package. Deleted along with its Quarto render byproduct
(`using-opus_files/`, also untracked); fixed the one place this file
was still referenced -- `README.md`/`README.Rmd` both pointed at a
third, never-existent path (`vignettes/using-opus.Rmd`, `.Rmd` not
`.qmd`, no `articles/` segment) that had never matched the real file's
location or extension.

**`inst/*.parquet` (the four bundled test-data samples) removed, not
regenerated.** `TODO.md`'s own backlog item (D1) had left this as an
open decision, with a draft resampling script
(`data-raw/archive_07_build_test_samples.R`, untracked, drafted
2026-08-16) sitting unrun. Checked directly rather than assumed: a
fresh sample drawn from the current `.datras/*.parquet` archive using
that script's own logic (same seed, same `min(20000, n)` sizing) was
compared against the committed `inst/*.parquet` files. Row counts
matched the *original* pre-fix sample sizes exactly (331/48,070/30,068/291
for HH/HL/CA/LT) -- confirming the script had never actually been run,
despite its own header comment's confidence. Worse, the comparison
found real drift, not just staleness: `inst/CA.parquet` still carries a
column named `IndividualAge` where the current archive (and current
spec) has `Age` (see `ICES_ISSUE_REPORT.md` Issue 4 -- `IndividualAge`
was never confirmed as a real rename), and `inst/LT.parquet` still
carries `GearEx` where the current archive has the already-renamed
`GearExceptions`. Given the choice between regenerating (fixing the
draft script's own wrong header claim first) and dropping shipped test
data entirely, the user chose to drop it. `git rm`'d the four parquet
files; deleted the now-pointless draft script; removed the `source:`
stanza this decision leaves dangling from both YAML generators
(`spec_02_curate_dict.R`'s per-table loop,
`spec_03_translate_new_names.R`'s per-table loop) rather than leave it
pointing at files that no longer exist -- `source` is optional per the
data-dict.yaml spec, and every opus R function already takes an
explicit `data_path` argument rather than reading it.

**Four smaller, purely mechanical fixes, verified via structural diff:**
- `tests/testthat/test_validation.R`: `skip_if_not(file.exists("HH.parquet"), ...)`
  checked the current working directory, not the installed package --
  always false under `devtools::test()`/`R CMD check`, silently
  skipping 6 of the file's 14 tests regardless of whether test data
  existed. Replaced with a `system.file("HH.parquet", package = "opus")`-resolved
  path (computed once, used in both the skip condition and the actual
  `op_*` calls that followed it -- the bare `"HH.parquet"` string had
  been passed to those too, which would have failed differently even
  if the skip check had been fixed alone). Now that `inst/*.parquet` is
  gone (above), these 6 correctly and honestly skip -- confirmed via a
  direct `testthat::test_file()` run, not inferred from `R CMD check`'s
  pass/fail summary alone.
- `DESCRIPTION`'s `Description:` field claimed "Data-only package (no
  computational functions)" against the package's own 22 exported
  functions -- reworded to describe the actual thin-wrapper role.
- Both YAMLs' `origin:` field carried a literal `<U+2192>` (eight
  characters of Unicode-escape *text*, not a real arrow) instead of the
  arrow character the R source (`spec_02_curate_dict.R`,
  `spec_03_translate_new_names.R`) actually contains -- a
  `yaml::write_yaml()` plain-scalar encoding quirk with the unquoted,
  unbracketed style `origin:` uses. Rather than chase the writer's
  internal handling, replaced the Unicode arrow with plain ASCII `->`
  at the source -- simpler, portable, and avoids the bug entirely.
- `HH.StartTime`/`LT.StartTime`'s `details` ended "...same as StatRec
  above." -- wrong on both counts. Traced to one shared source line
  (`spec_02_curate_dict.R`, the `TimeShot` field spec): the referenced
  field is actually *below* in file order (line 459/3239 vs.
  342/3207), and "StatRec" is the *legacy* name -- correct in the
  legacy YAML (where the field really is `StatRec`) but a bare,
  unqualified legacy-name reference in the current/curated-name YAML
  (where the field is `StatisticalRectangle`), where `spec_03`'s "pure
  rename, prose stays literal" design means it's never automatically
  retranslated. Fixed to `"same as {StatisticalRectangle or StatRec}
  below"`, matching the `{new or old}` bracket convention this same
  file already uses for the composite-key fields (`{Platform or
  Ship}`, `{StationName or StNo}`), which reads correctly in both
  YAMLs without needing yaml-specific branching.

Re-ran `spec_02_curate_dict.R` then `spec_03_translate_new_names.R`;
`git diff` confirmed exactly the intended changes and nothing else (2
arrow fixes, 2 StatRec fixes, 4 `source:` stanzas removed, per file).
`devtools::check()`: 0 errors, 0 warnings, 0 notes; direct
`testthat::test_file()` run confirmed the 6 previously-miscounted tests
now skip cleanly with the correct reason ("HH.parquet not found").

---

## 2026-08-18 -- remaining TODO.md backlog cleared; folded scalars; a real TimeShot bug found by hand; a systemic stale-citation audit

Cleared the rest of `TODO.md`'s Backlog in one continued session (dates
turn over from 2026-08-17 to 2026-08-18 partway through -- see the
`version:` field's own date bump, harmless and expected).

**`conflicts:` added to all three `relationships` entries, empirically
checked, not guessed from the one example TODO.md gave.** Every non-key
column HH shares with HL/CA/LT was checked against the real archive:
`RecordType`/`RecordHeader` conflicts for HL and CA (LT has no such
field); `DateofCalculation` conflicts for **LT only** -- HL/CA's copies
match HH 100.00% (5.6M-13.8M joined rows each), but LT's matches only
37.34% of the time (45,421 of 72,483 joined rows differ). `SweepLngt`/
`DoorType`/`GearEx` all confirmed 100% duplicates, not conflicts. Adding
this surfaced a real, unrelated bug: `spec_03_translate_new_names.R`'s
legacy-to-current translation was silently collapsing a one-item
`conflicts` array into a bare scalar on the YAML read/write round-trip
(same class of quirk as `apply_col_update()`'s own `constraints`
handling, fixed 2026-08-17), and never translated the column name at
all -- the current-name YAML would have shipped `conflicts: RecordType`,
a name that doesn't exist in that file. Fixed both: `conflicts` now
translates legacy->current names (resolved via HH's own rename map,
since every conflicts column is one HH also has) and round-trips as a
proper array (`vapply(..., USE.NAMES = FALSE)` -- the naive form
silently produces a *named* vector, which `as.list()` then turns into a
YAML mapping instead of a sequence).

**Trailing `.0` on range values, fixed by real type, not blanket
formatting.** `range = c(0, 360)` produces an R double; `yaml::write_yaml()`
then renders whole-number doubles with a spurious `.0`. Audited all ~85
range values showing this pattern against each field's *real* archive
column class: 55 (32 distinct fields, some declared per-table rather
than shared -- `Depth`, `LngtClass`) are genuinely integer-typed and got
their R literals converted to explicit integers (`0L`); the other ~29
are genuinely double-typed columns whose bound happens to be a whole
number (e.g. a Salinity range starting at `0.0`) and were left alone,
per the user's own rule: fix only where the underlying variable's real
type is integer.

**`col_labels` now rejects unexpected keys instead of silently dropping
them** -- the exact 2026-08-16 incident (an entry's `label`-only apply
loop silently discarded every other field a misplaced correction
carried) now fails loudly if a future entry repeats it.

**Glossary gained 7 entries** (`icesVocab`, `WSDL`, `WoRMS`/`AphiaID`,
the `M01`/`S24`/`D01`/`D04` rule codes, `CPUE`, `OSPAR`, `SeaDataNet`),
grounded against the sibling `data-dict` repo's own rule-code fixtures
(`crates/data-dict/tests/snapshots/validate_spec__s24_*`) rather than
guessed -- `M01`/`S24` are that CLI's own metadata/spec-tier codes, not
opus's invention.

**`HH.ThermoCline`/`LT.LTSRC`'s "two tiny case mismatches"**, recovered
from git history (`92bb3cb`'s own `AGENTS.md` diff had the detail TODO.md's
later summary dropped: "`HH.ThermoCline` 3 rows, `LT.LTSRC` 1 row") and
confirmed against the real archive: 3 HH rows carry lowercase `y`
instead of `Y`; 1 LT row carries lowercase `sba` instead of the declared
`SBA` code. Documented via `details:`, not added to `values:` -- both
read as one-off submitter slips, not an established alternate spelling
worth enumerating permanently.

**Folded (`>-`) scalar style, done as option B (the user's explicit
call after seeing the trade-off): remove `format_long_text()`'s
hard-`\n` bug first, then convert everything to real folded style.**
`yaml::write_yaml()` has no option to emit `>`/`>-` directly -- it
always picks plain or single-quoted style depending on content -- so
this rewrites the already-written file's raw text, same approach as
the existing quote-number-examples post-process (`fold_long_scalars()`,
added to both `spec_02`/`spec_03`, right after their own `write_yaml()`
calls). Verified safe two ways before trusting it: an isolated test
comparing parsed values before/after (byte-identical, after switching
the chomping indicator from bare `>` to `>-` -- bare `>` keeps one
trailing newline a plain/quoted scalar never had), then, once wired into
the real pipeline, a full column-by-column comparison across every one
of 190 fields in both files confirming zero unintended value changes.
One field (`HL.NoMeas`/`SubsampledNumber`) correctly stayed in literal
`|-` style: its description has a genuine two-line structure straight
from ICES's own seed text (a formula on its own line), and folding would
have collapsed that into a run-on sentence -- the skip-guard's job,
working as intended, not a bug.

**A real bug found by the user's own spot-check, not by any tooling
here: `TimeShot` (`HH`/`LT.StartTime`)'s "NOT zero-padded" claim was
backwards.** `hh |> select(TimeShot) |> mutate(n_char = nchar(TimeShot)) |>
count(n_char)` (the user's own query) showed all 145,958 HH rows are
exactly 4 characters -- confirmed against LT too (75,310 rows, same).
Real values ARE zero-padded (`'0730'`, not `'730'`); the file's own
`examples:` list even showed the wrong 3-character shapes. The citation's
row-count denominator (150,262) was stale too. Fixed both `examples:`
and `details:`; the 2026-07-29 citation's original basis isn't
recoverable from here, so the correction says so rather than guessing why
it was wrong.

**That single catch prompted a systemic audit, at the user's explicit
request ("no trouble adding more changes within this process"): every
`description:`/`details:` row-count citation across all 190 fields,
checked against today's real archive, not sampled.** Extracted every
`N/M`- and `N of M`-shaped citation (93, later 100 once new fixes added
their own), cross-referenced each `M` against the four real current
table totals (HH 145,958; HL 13,754,042; CA 5,865,076; LT 75,310).
Distinguishing a genuine bug from a false positive took actually reading
each flagged field, not just trusting the mechanical match: `HH.StNo`/
`StatRec`/`HydroStNo` and `CA.AreaCode` all cite the same stale
`150,262`/`5,966,950` totals *on purpose*, inside an explicit "framed
then as X... re-verified 2026-08-17 as Y" narrative already in the
text -- correctly already-fixed, not bugs. Genuinely still wrong,
fixed this pass:
- `HH.Turbidity` -- same root cause as the 13 fields fixed 2026-08-17
  (`-9` silently scrubbed to NA before the original 2026-07-29 check
  ever saw it), just missed by that sweep. 145,756 of 145,958 rows
  carry `-9`, not a null; only 202 real (all exactly 0), not "202 of
  150,262 populated."
- `LT.OSPARArea`/`MSFDArea`/`EEZ` -- numerator and distinct-value counts
  were already right; only the denominator (`79,451`, not LT's real
  `75,310`) was stale.
- `LT.PARAM`/`EEZ` -- same denominator fix, plus their own distinct-value
  counts had each drifted by exactly one (50->49, 20->19) since 2026-07-29.
- `LT.NMArea` -- denominator *and* both other numbers were wrong
  (18->17 distinct, 53,303->49,581 unpopulated), not just the total.
- `HH`/`LT.WindSpeed` -- one shared, undated citation (`1,641 of
  109,012`) matched neither table's real non-sentinel count; replaced
  with a proper per-table breakdown (HH: 1,407 of 106,109, 1.33%; LT:
  1,149 of 64,985, 1.77%) and dropped an unreconcilable "357 rows at
  exactly 28" claim rather than guess at it.
- `LT.LT_Items` -- previously cited 76,882 "populated rows", exceeding
  LT's own real 75,310-row total outright; not just stale, impossible.
- `HL.SubFactor` -- the already-known-and-described fix (from earlier
  today's status update, never actually applied until now): of 144,395
  rows showing `SubFactor < 1`, 144,041 are the `-9` sentinel, leaving
  354 genuine anomalies against a real 13,754,042-row total, not the
  previously cited 356 of 14,256,091.
- `LT.HaulVal`/`Rigging`/`SwellHeight` (HH-LT matched-row comparisons,
  originally checked 2026-08-16) -- discovered along the way: **LT has
  44,255 duplicate composite keys** (`HH` has zero), so a proper
  `inner_join` on the 8-field key fans out to more matched rows than a
  naive per-table count would suggest. All three fields' *difference*
  counts were already correct (21, 3,419, 0); only the matched-row
  denominator had drifted (73,263/73,284/55,914 -> a consistent 72,483/
  72,483/55,113). Fixed in `spec_02_curate_dict.R`, `DATRAS-known-issues.yaml`,
  and `ICES_ISSUE_REPORT.md` (all three carried the same stale number).

**Not chased further, flagged instead:** `LT`'s 44,255 duplicate
composite keys is a real structural fact about the table not documented
anywhere before this, potentially the same root cause behind
`LT.DateofCalculation`'s own conflict above (if a haul's multiple LT
rows were processed at different times) -- left open at the user's
request pending a clearer idea of what `DateofCalculation` actually
means per-table. A handful of vocab-code-coverage citations (`CA.AreaType`
"17 of 27", `LT.TYPPL` "6 of 30", `LT.LTSZC` "23 of 41") compare against
a *fixed external vocab list size*, not an archive row count, so they're
out of this audit's scope entirely, not overlooked.

`devtools::check()`: 0 errors, 0 warnings, 0 notes throughout every
regeneration this session.

---

## 2026-08-18 (continued) -- the two remaining Backlog items closed: one false alarm, one defensive fix

**`LT`'s 44,255 duplicate composite keys: not a bug, LT's real grain is
finer than "one row per haul."** Pulled a real example: two LT rows
sharing the exact 8-field key (`BITS`/2011/Q1/`DK`/`26D4`/`TVL`/228/28)
are identical on every HH-copied field (position, gear geometry,
environment) but differ on `PARAM` (`E5` vs `D`) and `LT_Weight`
(1.000 vs 1.476) -- two separate litter-category observations for the
same haul, exactly the same relationship HL/CA already have to HH (many
rows per haul, disambiguated by fields beyond the shared key). Checked
how far LT's own classification fields (`PARAM`, `LTSZC`, `TYPPL`,
`LTPRP`, `LTSRC`, `LTREF`) get toward uniqueness: 31,055 distinct with
the 8-field key alone, 65,883 with all six added -- closer, not
complete. The remaining 9,427 duplicate groups (16,140 rows) share
every one of those fields too and differ only in `LT_Weight`/`LT_Items`,
consistent with multiple physical litter items of the identical full
classification recorded as separate rows rather than summed into one --
LT carries no sequence/replicate field to disambiguate those, and none
seems to exist. Nothing to fix: the table's own `details` already says
"each row is one litter assessment/observation," and `relationships`
already declares `many-to-one`, both already consistent with what this
confirmed. Left as institutional knowledge in `TODO.md`'s history
rather than restated in the spec, since it doesn't change anything
already documented there.

**`Gear`'s enum key-order noise: root cause not confirmed, fixed
defensively anyway.** `get_vocab_enum_values()` (`spec_02_curate_dict.R`)
builds the `values` map straight from whatever row order
`op_vocab_get_codes()`'s live icesVocab call returns, with no sort.
Tried to reproduce the reported "different order every re-run" directly:
two live `op_vocab_get_codes("Gear")` calls a second apart, and two full
`spec_02` re-runs diffed byte-for-byte -- both came back perfectly
stable. Couldn't confirm the symptom recurs on a short timescale, so
either it's real but tied to a longer-timescale drift in the live
service (e.g. server-side reindexing between sessions days apart) than
this session tested, or the original observation was a one-off. Added
`codes[order(codes$Key), ]` before building the map regardless -- key
order carries no meaning for a map-form enum (data-dict spec: map form
is for labels, not sequence), so sorting is purely stabilizing, zero
content risk, and removes the possibility outright whether or not the
original cause is ever pinned down. Regenerating showed only a 2-line
diff per YAML -- the live service's natural order was already very
close to alphabetical, just not exactly.

Both items closed out `TODO.md`'s Backlog entirely; moved the
`ICES_ISSUE_REPORT.md` filing item (the one Backlog item deliberately
not touched this round) down into the `imbus/ICES liaison` section at
the user's request, with a one-line note that it's held on purpose
(more issues may still surface to fold in), not merely stuck.

`devtools::check()`: 0 errors, 0 warnings, 0 notes.

---

## 2026-08-18 (continued) -- ICES Issue 13 filed: DateofCalculation, corroborated from obus (read with explicit user permission)

The user connected the LT duplicate-key finding above to the earlier
`LT.DateofCalculation` conflict and suggested obus might already
document related behavior -- explicitly authorizing read access to
obus's repo for this (a deliberate, scoped exception to this project's
own standing "stay out of obus internals" habit, not a change to it
generally).

**obus's own `vignettes/articles/issues.qmd` (main branch, not a
feature branch) turned out directly relevant.** Two entries:
"FlexFile returns superseded `DateofCalculation` revisions per haul" --
`getFlexFile()` returns duplicate rows per haul, identical except
`DateofCalculation`, confirmed reprocessing revisions (739 of 53,859
distinct FL haul keys, full 2000-2026 pull) -- and "`DateofCalculation`
is encoded differently in different tables" (`YYYYMMDD` in HH,
`YYYYDDMM` in FlexFile). Both marked "not yet filed" with ICES by obus
itself. (A tempting-looking hit in an exploratory obus branch,
mentioning "LT" near a `DateofCalculation`-adjacent formula, turned out
to be a false lead on inspection -- "LT" there is the Lithuania country
code inside a quoted `{DATRAS}` package comment, not the Litter table;
included here as a reminder to read the actual context, not just trust
a grep match.)

**Extended opus's own verification before writing anything.** Confirmed
LT's own `DateofCalculation` is internally consistent across a haul's
multiple LT rows (0 of 14,059 multi-row hauls disagree with themselves)
-- so the HH-vs-LT conflict is a per-table difference, not an
LT-internal one. Checked HH/LT for obus's own digit-order finding
directly rather than assuming it transfers: neither table's own digit
pattern exceeds 12 in the position that would expose a day-before-month
encoding, so that specific sub-finding is FL-specific and was reported
as such, not generalized. Recomputed the HH-vs-LT mismatch on distinct
hauls rather than the earlier raw joined-row count (which double-counts
hauls with more than one LT row, though harmlessly, since LT's own
value doesn't vary within a haul): 30,364 distinct hauls with a value on
both sides, 19,193 (63.21%) disagree, median gap 120 days, max 2,557
days (~7 years), both directions.

Filed as `data-raw/ICES_ISSUE_REPORT.md` Issue 13 (own evidence primary,
obus's finding cited explicitly as corroboration, not merged in as if
it were opus's own) and `known-issues.yaml`'s
`dateofcalculation_cross_product_inconsistency` (`scope: systemic`).
`TODO.md`'s filing-item count updated 12->13.

---

## 2026-08-18 (continued) -- known-issues registry refinement: three false leads closed, one real gap surfaced, escalation list prioritized

`TODO.md`'s two remaining "Known-issues registry refinement" items:
inventory the original 5 D-level fields from the 2026-07-29/08-02
sessions, and prioritize escalation candidates for imbus using the
`scope` tag added 2026-08-17. Re-verified every original finding
directly against the current archive (`.datras/*_legacy.parquet`) and
the 2026-08-17 full icesVocab snapshot, rather than trusting prior
session notes at face value.

**3 of the 5 original fields turned out to be false leads, not real
issues.** `AgeSource` and `AgePreparationMethod` (CA): confirmed
2026-08-16 (see that date's entry) that `TS_AgeSource`/`TS_AgePrepMet`
are bare redirects ("see SampleType", "see PreparationMethod"), and
that fix was never folded back into `known-issues.yaml` itself --
re-verified again here (`AgeSource` real values are exactly
`{-9, otolith}`, both present in `SampleType`; `AgePrepMet`'s 8 real
values all present in `PreparationMethod`). `LTSRC` (LT) is a third,
independent false lead with a different mechanism: no prefix collision,
no redirect -- all 16 real codes, including a lone lowercase `sba`
case variant, match the vocab's own un-prefixed `LTSRC` key exactly
(re-checked directly against `.datras/LT_legacy.parquet` and the vocab
snapshot). The original 2026-07-29 "SB* codes missing" claim was simply
wrong or stale; no specific later fix corrected it, so there's no
`known_violations` entry to write -- closure recorded here only.

**The registry's own `icesVocab_gaps` entry was itself stale.** Its
first example, "GearExceptions (only 'B' in vocab)", was the exact
AC_/TS_ prefix collision already fixed 2026-08-08 (`AC_GearExceptions`
has 1 code; `TS_GearEx`, the correct legacy-name key, has 13) --
re-verified directly this session: HH's 9 real `GearEx` values
(`-9/S/SB/B/I2/DB/R/S2/D`) all match `TS_GearEx` exactly. The entry had
never been corrected after the 2026-08-08 fix, so it was quietly
carrying a debunked finding as if still live. Retired it, replaced with
two entries: `icesvocab_key_resolution_hazard` (`scope: systemic`) folds
in both the prefix-collision and the redirect-only-key findings as one
named hazard (icesVocab has no machine-readable way to mark a key as
scoped to one collection or as an alias/redirect -- filed with ICES as
Issues 7-8), and `param_vocab_incomplete` (`scope: field-level`) keeps
the one example from the old entry that actually held up: LT's `PARAM`
has 6 real codes (`A2/A3/A5/A6/A7/A14`) genuinely absent from
icesVocab's 1,938-code list, checked directly rather than sampled. That
finding had been sitting as an unaddressed `todo` in
`spec_02_curate_dict.R` since curation, never given its own registry
entry or filed anywhere.

**Escalation-candidate prioritization**, cross-referenced against
`ICES_ISSUE_REPORT.md`'s already-filed issues:

- *Already filed, nothing further needed:* `swell_height_vocab_unused`
  (Issue 10), `datras_field_list_type_divergence` (Issue 12),
  `dateofcalculation_cross_product_inconsistency` (Issue 13),
  `icesvocab_key_resolution_hazard` (Issues 7-8, new today).
- *Ready to file, not yet in the report:* `ca_haulno_unlinkable_to_hh`
  -- highest priority, largest volume (4.92% of CA rows), currently
  only mentioned in passing under an unrelated design suggestion, never
  its own issue; `lt_bts_2025_q1_orphaned` -- not mentioned at all;
  `param_vocab_incomplete` -- the todo above.
- *Not ready:* `ca_haulno_tail_mismatch` (700-row residual, cause still
  undiagnosed since 2026-08-07; checked again for any incidental lead
  from later sessions, found none).
- *Excluded:* `sentinel_replacement_data_loss` (`scope: opus-internal`
  -- not ICES's issue).

Scoped today's edits to `known-issues.yaml` itself, at the user's
choice: drafting the three ready-to-file items into
`ICES_ISSUE_REPORT.md` as new numbered issues stays under the
separately-tracked "imbus/ICES liaison" `TODO.md` item, not done here.

`devtools::check()`: 0 errors, 0 warnings, 0 notes.

---

## 2026-08-18 (continued) -- ICES_ISSUE_REPORT.md: 3 issues filed, a stale "false lead" corrected, dates/history stripped

Continuation of the same session: filed the three gaps identified above
(`ca_haulno_unlinkable_to_hh`, `lt_bts_2025_q1_orphaned`,
`param_vocab_incomplete`) as Issues 14-16, and reviewed the full report
end to end for staleness rather than just appending.

**Issue 9's own table was wrong, by the same mechanism Issue 8 itself
already names.** Its `Ship` row called `Ship` a "false lead" using
`TS_Ship`'s own codes (88 of 111 real values missing) -- but Issue 8's own
text, a few hundred lines earlier in the same document, already flags
`TS_Ship` as a bare redirect ("see SHIPC"). Nobody had gone back and
followed it. Checked directly: across HH/HL/CA/LT combined, 112 distinct
real `Ship` values, 109 match `SHIPC` (97%), only `AA36`/`DCA`/`HOL` don't.
`Country` had the identical problem, referenced only in Issue 9's prose
("already-known Survey/Country false leads") -- `TS_Country` misses 20 of
23 real values, but the redirect target `ISO_3166` covers 22 of 23 exactly
(the lone exception, `DUM`, reads as a placeholder; the archive's `SUHH`
correctly matches `ISO_3166`'s own convention of suffixing defunct
countries, `SUHH`=USSR). `Survey` was checked the same way and remains a
genuine false lead -- no redirect exists for it, the bare `Survey` key's
133 codes are simply a different, unrelated list from DATRAS's own 28
survey acronyms. Rewrote Issue 9's table and surrounding prose to reflect
the corrected picture, and folded in evidence for both corrected fields.
Also relocated a "Tickler/CatIdentifier adopted as enum" addendum that had
been orphaned at the very end of the file (after the unrelated "Suggestion
for consideration" section) back into Issue 9, where it actually belongs.
Added Ship/Country as two more confirmed instances to `known-issues.yaml`'s
`icesvocab_key_resolution_hazard` entry -- no opus-side bug resulted (Ship/
Country are typed as open strings, not enums), but the same hazard applies.

**At the user's explicit request, stripped discovery dates and
session-history narrative from the whole report.** Every "found
2026-08-16", "re-checked 2026-08-17", "First noticed 2026-08-02"-style
phrase removed; the "How this was verified" section's dated
"(added 2026-08-08)"/"(added 2026-08-09)" annotations folded into plain
numbered method descriptions; the top-level "Date: 2026-08-06" dropped
outright, since the document has kept changing since and was never
actually sent. What stayed: the substantive verification methodology
(which live sources, checked how) and all evidence/numbers -- an
ICES-facing report should read as a current-state account of what's wrong
and why, not a lab notebook of opus's own session-by-session path to
finding it. That narrative belongs here, in `DEVLOG.md`, exclusively.

Cross-referenced the three new issues back into their `known-issues.yaml`
entries ("Filed as ... Issue N"), corrected `param_vocab_incomplete`'s own
implication text (previously said "never actually filed," no longer true),
and bumped `TODO.md`'s stale issue count (13 -> 16).

`devtools::check()`: 0 errors, 0 warnings, 0 notes.

---

## 2026-08-18 (continued) -- a structural consistency checker between the two issue documents, which immediately found a third stale reference

User asked, after the "why two files" explanation above, for a script that
keeps `inst/DATRAS-known-issues.yaml` and `data-raw/ICES_ISSUE_REPORT.md`
in sync going forward. Wrote `data-raw/validate_issue_registry_sync.R`:
checks that every "ICES_ISSUE_REPORT.md Issue N" cited inside the yaml
resolves to a real `## Issue N:` header, the reverse (every yaml `id`
cited near "known issue(s)" in the .md still exists), that no
`scope: opus-internal` entry ever cites an ICES issue, and that the .md's
own Issue headers are unique and contiguous. Explicitly a linter, not a
fact-checker -- documented in the script's own header that it cannot
catch a claim going stale (today's earlier `icesVocab_gaps`/Issue 9 bugs
were both factual errors, not broken cross-references; neither would have
tripped this script). Verified detection actually works, not just that it
runs clean: copied both files to a scratch dir, corrupted each of the four
checks in turn (a dangling yaml->md number, a renamed yaml id still cited
in the .md, an opus-internal entry given a fake filing, a duplicated
`## Issue` header), and confirmed each specific break was caught with the
right message before reverting.

**Running it clean surfaced a third stale reference no one had caught by
hand.** `swell_height_vocab_unused`'s own text still said "Candidate for
`data-raw/ICES_ISSUE_REPORT.md`" -- even though Issue 10 already exists
and covers exactly this finding. This one had been silently wrong since
Issue 10 was written, and the "escalation candidate" list given to the
user just one turn earlier had wrongly asserted it as already
cross-referenced (an inherited assumption, not independently re-checked
at the time). Fixed the yaml text to say "Filed as ... Issue 10" once the
checker flagged it; re-running confirmed the fix and produced the correct
7-filed / 2-not-yet-filed split (`ca_haulno_tail_mismatch`, genuinely
undiagnosed; `swell_height_type_mismatch`, resolved on opus's own side
with no remaining ICES-facing angle -- both correctly informational, not
errors).

`devtools::check()`: 0 errors, 0 warnings, 0 notes.

---

## 2026-08-19 -- considered and declined a shipped icesVocab full-catalog csv

Investigated whether to add a tidy `inst/*.csv` snapshot of the entire
icesVocab catalog (every code-type, every code, plus the prefix-stripped
join key Issues 7-9 already reason about) as a stable,
`system.file()`-accessible artifact, independent of the `icesVocab` R
package. `data-raw/build_icesvocab_snapshot.R` already does almost
exactly this, but writes to a gitignored cache under a hashed filename
and drops the join-key columns `op_vocab_get_types()` already computes --
so relocating it alone wouldn't have been enough. Decided not to pursue,
at least for now, once the shape was fully scoped; no changes made. The
live-vs-cached distinction stays as-is regardless of this csv's fate:
`op_vocab_get_types()`/`op_vocab_get_codes()`/`op_vocab_resolve_key()` and
the drift-catching validator (see below) never read a shipped snapshot.

## 2026-08-20 -- Quarto documentation site replaces pkgdown/vignettes; the ICES issue report becomes an article in it

opus isn't a package with an external R-user audience (single user,
feeds IMBUS/ICES directly) -- pkgdown conventions and a `vignettes/`
directory were solving a problem opus doesn't have. Replaced both with a
plain Quarto website at the repo root (`_quarto.yml`, `index.qmd`,
`articles/`), rendered to `docs/` and committed so GitHub Pages can serve
it from `main` with no build step. Removed `_pkgdown.yml` and the
`vignettes/` directory entirely.

`data-raw/ICES_ISSUE_REPORT.md` is now `articles/issues.qmd` -- confirmed
via a full diff that nothing was lost in the move before deleting the
original. `data-raw/build_field_gap_audit.R` and
`data-raw/validate_issue_registry_sync.R` were re-pointed at the new
location.

`articles/dictionary.qmd` embeds a rendered profile of the shipped yaml
against the full local archive (via the external `data-dict` CLI's own
`render` command, `op_render_spec()`) -- deliberately a dated,
regenerate-at-milestones snapshot rather than a live page, since the
archive it profiles against isn't part of this repository and keeps
growing.

RStudio's own "Render Website" button doesn't work here: `opus.Rproj`'s
`BuildType: Package` line conflicts with Quarto's website-project
detection, and RStudio re-adds that line on every project open regardless
of edits to the .Rproj file. Settled on `quarto preview` from the
terminal instead of fighting the IDE.

Separately, went through `articles/issues.qmd`'s prose in three passes at
the user's request: rephrased away from insider framing ("Tier 1", "not a
sample", process-narration like "at all before this sweep") to read as a
novice-facing account; reordered issues by generality/severity with LT
issues always last (display order only, verified content-preserving via
a scripted diff check); and corrected one factual overreach -- "The two
services do not cross-reference each other anywhere" overstated what a
live schema check of both APIs actually shows. A user-supplied
`icesVocab::getCodeTypeList()`/`getCodeList()` script is a *consumer's*
name-matching workaround, not evidence of a real cross-reference, so the
text now reads "Neither service's own metadata cross-references the
other, anywhere."

`devtools::check()`: 0 errors, 0 warnings, 0 notes.

## 2026-08-20 (continued) -- de-historicized the yaml's curation notes; the vocab-annotation validator no longer depends on a cached csv

User flagged the yaml's own `TimeShot` entry as an example of a broader
problem: its `details:` read like a lab notebook of opus's own discovery
process ("corrected 2026-08-18, found via the user's own spot-check...
traced back to a 2026-07-29 citation whose basis... isn't recoverable
from here") rather than a description of the field itself -- "something
that is of no interest to the user of the yaml." Went through every
shipped `details:`/`todo:`/`mechanism:` string in
`data-raw/spec_02_curate_dict.R` (the `corrections`, `field_specs`,
`shared_field_specs`, and `table_specs` lists -- roughly 50 field entries
plus the four table overviews) and stripped dates, "originally X /
re-verified Y", internal-process citations, and discovery narrative,
while keeping every quantitative fact and legitimate present-tense
caveat. R-comment provenance (why the script does something, dated for
future maintainers) was left alone -- that's workshop notes for this
repo's own contributors, not part of the shipped deliverable.

Two of the strings being touched were more than stylistic. `TimeShot`'s
zero-padding claim had the polarity backwards relative to the real
archive. `LTSRC` and `ThermoCline` each still said "not added to
`values:` given the tiny count" even though a later block in the same
pipeline does add `values:` to them -- a leftover from before that later
block existed. Also found three citations to
`data-raw/tier1_field_stats.R`, a file renamed to
`data-raw/retired/tier1_field_stats_retired.R` in an earlier cleanup;
dropped the dead pointer rather than redirect to a "retired" script,
since the underlying claim (icesDatras's fetch pipeline scrubbing `-9` to
NA) doesn't need one to stand on its own.

Regenerated both `inst/DATRAS-data-dict-legacy.yaml` and
`inst/DATRAS-data-dict.yaml` (`spec_02` -> `spec_03`); 0 mismatches in a
full legacy/curated parity check across all 190 fields. Re-rendered the
dictionary snapshot (`articles/dictionary-snapshot-2026-08-20.html`,
replacing 08-18's -- the render embeds the yaml's own prose, so the old
file was now visibly stale) and the full site.

Separately, rewrote `data-raw/validate_vocab_annotations_sync.R` to stop
reading `data-raw/DATRAS-vocab-field-audit.csv` -- that csv was found 8
days stale relative to the archive it was supposedly auditing, and
re-deriving everything live (`op_vocab_resolve_key()`/
`op_vocab_get_types()`/`op_vocab_get_codes()` plus direct
`.datras/*.parquet` reads) removes the staleness risk structurally rather
than needing a fresher re-run each time. Correctly separates a mechanical
check (enum fields missing `values:`/`details:` completeness) from an
informational "possible enum promotion" worklist (non-enum fields with a
live full data-fit, never auto-applied) -- an earlier version of this
script wrongly flagged `Year`/`DepthStratum`/`StatisticalRectangle`/
`Maturity` as errors before that distinction was added.

`devtools::check()`: 0 errors, 0 warnings, 0 notes. Vocab-annotation
validator: 0 structural errors.

## 2026-08-20 (continued) -- ICES distribution pitch: parquet +
catalog.duckdb as a SOAP alternative

Explored, verified hands-on, and implemented a possible pitch to ICES:
publish Tier 1 tables as parquet plus a small companion `.duckdb`
"catalog" file at a plain https URL, as an alternative to DATRAS's
SOAP/WSDL access. `obus::dr_con()` already does the remote-parquet half
in production (pointed at `https://heima.hafro.is/~einarhj/datras`, the
user's own institutional server, run as a demo -- not the eventual
host); this adds a metadata/semantic layer DuckDB supports natively:
`COMMENT ON TABLE/COLUMN` (durable, queryable via `duckdb_columns()`/
`duckdb_views()`) and lookup tables for enum labels and range
constraints (DuckDB's native `CREATE TYPE ... AS ENUM` doesn't carry
labels, and view `CHECK` constraints aren't implemented). A catalog-only
`.duckdb` file (views over external parquet plus comments, zero data
rows) is ~275KB regardless of data volume, and `ATTACH
'https://.../catalog.duckdb' AS cat (READ_ONLY)` works directly with no
local download step -- confirmed against a real loopback HTTP server.

Built `data-raw/spec_04_build_catalog.R`: reads both shipped yaml
dictionaries, mirrors `op_flag_violations()`'s (`R/validation.R`) exact
field-walking logic for `values`/`range`/`constraints` -- including its
`.inf`-maps-to-Inf-on-either-side quirk, kept verbatim rather than
silently "fixed" -- and emits `CREATE VIEW`/`COMMENT ON TABLE`/`COMMENT
ON COLUMN` plus three lookup tables (`enum_labels`,
`range_constraints`, `field_constraints`) into
`.datras/to_https/catalog.duckdb`. Retargeted
`archive_06_split_legacy_new.R`'s output there too (`{TABLE}_legacy.
parquet` / `{TABLE}_new.parquet`), so the parquet and its catalog stage
side by side for manual upload.

Real discovery during implementation: DuckDB's `COMMENT ON COLUMN`
eagerly resolves the view's *actual current remote schema*, so it
errored against a stale trial file already sitting at the demo URL from
before this session's yaml curation -- and `CREATE OR REPLACE VIEW`
(tried as a workaround) wipes all existing column comments, so that
doesn't work either. Net effect is a real ordering constraint for any
future run: parquet must already be live at the target URL *before* the
catalog is built, not after or alongside. Verified the full pipeline by
temporarily pointing `BASE_URL` at the local `.datras/to_https` path --
all 8 views (4 tables x curated/legacy) built cleanly, and
`range_constraints` came out to exactly 192 rows (96 yaml `range:`
fields x 2 name variants), an independent cross-check.

Open question, not resolved this session: where the *connector* half
(ATTACH + return a lazy tbl, `dr_con()`-equivalent) should live long
term -- it's data access, not spec curation, so by opus's own scope
rule it belongs with obus, not here. obus itself is expected to be
restructured rather than scrapped, so this is a live design question,
not a blocker.

## 2026-08-26/27 -- XML download pipeline: fixed duplicate-file bug,
full restart, LT tag + EVHOE fixes

`.datras/xml/` could end up with two files for the same (record_type,
survey, year, quarter) cell: `archive_02_download.R` generated a
timestamp-suffixed filename on every fetch instead of a stable one, so
any re-fetch -- deliberate, or from the manifest simply not yet knowing
about an already-downloaded cell -- wrote a second file instead of
overwriting the first. A comment in the code already described a
`Quarter={quarter}/` partition level that the path-building code right
below it never actually implemented. Found 5 cells (HL/CA, NS-IBTS,
2025-2026) where this had corrupted the manifest -- recorded
`status="empty"`/`n_rows=0` despite the real XML holding tens of
thousands of records; a sorted-line diff confirmed the duplicate pairs
were byte-identical, just reordered by ICES's server, so no real data
was ever at risk. A broader catalog-vs-manifest check also found 72% of
(cell x record_type) combinations ICES actually has had no manifest row
at all, root cause undiagnosed -- moot given the restart below.

Rather than surgically dedupe an already-corrupted ~20GB/4790-file
cache, wiped `.datras/xml/` and `.datras/manifest.tsv` entirely and
relaunched a fresh 1965-2026, all-surveys, all-record-types download
(`.datras/catalog.tsv` and all downstream derived output left
untouched). Fixed in code first: stable path
`.../Survey=X/Year=Y/Quarter=Q/{rt}_{survey}_{year}_Q{quarter}.xml`, a
stable-path check before hitting the network at all, a new
`OPUS_FORCE_REFRESH_YEARS` config for a deliberate re-fetch, and a log
warning when a response is classified "empty" but is implausibly large
(a real empty DATRAS response is ~200 bytes).

The ~5.5 hour restart surfaced two more real bugs, both fixed and fully
repaired -- final manifest is 0 errors, 0 corrupted rows, full
973x4=3892-cell coverage (HH 972/1, HL 971/2, CA 906/67, LT 215/758,
`ok`/`empty`):

- **LT tag-pattern bug**: every LT fetch counted zero rows regardless of
  content -- the row-counting logic assumed `Cls_DatrasExchange_{rt}`
  universally, but LT's real element name is
  `Cls_DatrasExchange_LitterAssessmentOutput` (matches its distinct
  `getLitterAssessmentOutput` endpoint, unlike HH/HL/CA's
  `get{RT}data`). All 973 LT cells came back "empty"; 204 actually had
  content, caught by the implausibly-large-empty-response warning added
  earlier in the same session (fired exactly 204 times). Fixed the
  tag-pattern computation in `archive_02_download.R`, then repaired the
  204 rows locally (re-read the already-downloaded XML, recompute with
  the right tag) rather than re-fetching.
- **EVHOE padding (Issue 17)**: confirmed live against ICES's own
  `getSurveyList` that `EVHOE` -- and only `EVHOE`, of 30 surveys --
  comes back as `"EVHOE     "`, 5 trailing spaces baked into ICES's XML.
  Filed as Issue 17 in `articles/issues.qmd`. Fixed at the source
  (`trimws()` in `archive_03_catalog.R`'s `datras_get_surveys()`) plus
  `URLencode()` on the survey param as defense in depth. All 116
  previously-`error` EVHOE cells (29 cells x 4 record types) were
  retried in a small standalone script bypassing the shared
  `catalog.tsv` cache -- 100% succeeded, confirming padding was the sole
  cause.
- Also cleaned up manifest corruption from a since-fixed bug: multi-line
  curl error messages, written with `quote = FALSE`, had split single
  logical rows across physical lines. Stripped the resulting phantom
  rows and collapsed remaining multi-line `error_msg` values to one
  line.

`.datras/xml/` and `.datras/manifest.tsv` are now a complete, clean,
ready-to-use raw archive. `.datras/` itself is gitignored, so none of
this shows in git history directly -- only the code fix does
(`archive_01_download_config.R`, `archive_02_download.R`,
`archive_03_catalog.R`, `archive_05_backfill_lt_partitions.R`).

## 2026-08-27 -- data-dict pull check: R package shipped, tidyverse/Posit
now, opus's CLI integration verified still compatible

User pulled a fresh `~/garbage/data-dict` (53 commits since the last
check-in around 2026-08-05/06) and asked for a check against opus. The
project has re-homed under tidyverse/Posit (authored by Gabor Csardi and
Hadley Wickham), moved to `github.com/tidyverse/data-dict` and
data-dict.tidyverse.org, and is on a CRAN submission track -- no longer
an independent side tool.

The headline item, a new `r/` R package (`datadict`, v0.1.0), turned out
to be thin and consumer-facing: `dd_install()` downloads a released
binary (no Rust toolchain needed), `dd_run()` is generic, and
`dd_validate_data()` is the only validation-specific function -- it runs
`validate-data` and writes+opens an HTML report. It doesn't expose
validate-spec/meta, export-spec/data, render, describe, or draft
separately, and it can't inject a `source: parquet:` path the way opus's
own `validate_against_dict()` (`data-raw/validate_against_datadict.R`)
already has to, since the shipped yaml deliberately omits
machine-specific paths. So it doesn't replace or reduce opus's own
22-function `R/validation.R` -- it's a pointer worth giving to *consumers*
of `DATRAS-data-dict.yaml` (WP3, ICES submitters) who want a
zero-setup self-check, not something opus itself depends on. Checked the
PyPI side too (`data-dict-yaml`): confirmed from `tools/pypi/
make_wheels.py`'s own docstring that it repacks the compiled binary into
wheels with "no Python code involved" -- CLI distribution parity, not a
Python API analogous to the R package.

opus's local CLI binary (`~/garbage/data-dict/target/release/data-dict`,
what `validate_against_dict()` and `R/validation.R`'s wrappers all shell
out to) was stale -- last built 2026-08-16, 11 days behind a source tree
that had since grown the entire assertions feature and the R package
itself. Rebuilt it (`cargo build --release -p data-dict-cli`, now tool
v0.0.3) and diffed every flag opus's own code passes (`--json`,
`--table`, `--html`, `-o`/`--output`, `--pretty`, every subcommand name)
against live `--help` output for each wrapped subcommand. All unchanged.
Spec format version is still `$version: 0.1.0`, matching opus's yaml.
No compatibility breaks, no code changes needed.

The one substantive new feature is Assertions: a full `assert`-expression
language (SQL-like, three-valued logic, row-level or aggregate),
`language: r`/`python` passthrough read into the same semantics rather
than executed as-is, a `translate` CLI command, and three new data-check
codes (D07 violated, D08 not evaluable, D09 integer-overflowed). Spec
checks grew from S01-S27 to S01-S36 plus a reorganized S60-S69
"structural checks" block; D01-D06 grew to D01-D09. None of this is
hardcoded anywhere in opus's wrappers, which pass the CLI's JSON through
generically. AGENTS.md's existing line -- "not yet assertions, for which
no evidence-backed candidate has been identified" -- is still accurate;
no candidate rule surfaced in this pass either, and none was invented to
match the newly-available feature (Working Principle 4).

Updated AGENTS.md's three passages that talked about the R-package in
future tense ("R-package (when available)", "if/when R-package
matures", "when their R-package ships") to reflect that it has shipped,
and to state its actual (narrower-than-implied) scope, so a future
session doesn't re-discover the same gap. Updated the corresponding
memory entries (`data_dict_current_status`, `data_dict_trajectory`,
`data_dict_spec_tidyverse`) to match.

---

## 2026-08-28 -- obus's consistency check finds the WSDL-vs-curated type seam

Raised from obus, not from opus's own testing. obus ran the
parquet-vs-xml class-consistency check its `AGENTS.md` prescribes
(fetch the same table both ways, compare `sapply(x, class)`) on
NS-IBTS 2022 Q1. Row counts matched exactly; **types did not** -- 7
mismatched columns in HL, 6 in CA, plus `.id` present only in the
parquet.

**Root cause: opus answers "what type is this field" two different
ways, and nothing says which is authoritative.**

1. `data-raw/archive_00_wsdl_types.R` types the parquet archive from
   ICES's **WSDL physical types** (string/int/decimal). This is
   deliberate and well-reasoned -- that file's own header explains why
   the curated spec must not be an input here (enum-ness is a curation
   conclusion drawn from archive data, so feeding it back in would be
   circular), and states plainly that the YAML "plays no role here and
   is never loaded by this file or its callers."
2. `op_field_spec()` reports the **curated semantic types**
   (`number(quantity)`, `number(ordinal)`, `enum`) from the YAML.

Both are internally consistent. The problem is only visible downstream,
where a consumer touches both: obus types its live-XML path from (2)
and reads an archive built from (1), so the same column arrives as a
different R class depending on which source the user asked for --
silently, with no error anywhere.

Traced to the physical parquet schema rather than inferred from R
classes, which is what made the three distinct mechanisms legible:

- `SweepLength`, `LengthClass`, `SubsampleWeight`,
  `SpeciesCategoryWeight`, `SubsampledNumber`, `NumberAtLength`, `Age`
  -- **INT32** in the archive (R integer); `number(quantity)` in the
  YAML (R numeric). The straightforward physical-vs-semantic case.
- `Year` -- **INT64** in the archive. R has no native 64-bit integer,
  so it renders as numeric; the YAML's `number(ordinal)` gives integer.
  Not a typing disagreement at all -- a representation artifact of a
  storage width that looks like overkill for a year.
- `DateofCalculation` -- INT32 carrying a parquet **DATE** logical type
  (R `Date`); `number(ordinal)` in the YAML. Here the archive made a
  real semantic choice the WSDL doesn't express.

Worth noting the WSDL reports a plain `int` for **all five** of the
fields checked, including `Year` and `DateofCalculation` -- so "the
archive follows the WSDL" is not a complete account either. Something
downstream of `archive_00_wsdl_types.R` widened `Year` to INT64 and
annotated `DateofCalculation` as DATE; worth locating if the
reconciliation item is taken up.

Nothing was changed in opus as a result. The finding is recorded in
`TODO.md` as three items -- the reconciliation decision itself, the
narrower `DateofCalculation` question (a date typed `number(ordinal)`
looks wrong regardless of how the larger question resolves), and a
missing R accessor for `inst/DATRAS-known-issues.yaml`, which turned
out to have no reader anywhere in `R/` and is blocking obus's
sentinel-to-`NA` work.

**Also surfaced, unrelated to types:** NS-IBTS 2022 Q1 HL is exactly
32767 rows (2^15 - 1) in *both* the live ICES response and the archive,
while neighbouring quarters of the same survey run 44k-52k (2021 Q1:
51151; 2023 Q1: 45752). A scan of the whole HL archive found it is the
only one of 971 survey/year/quarter groups on that value, and that 115
groups exceed it (max 54712) -- so there is no global cap, and a
signed-16-bit truncation specific to that submission is the most likely
reading. Unproven; logged in `TODO.md` as a candidate registry entry
pending a targeted check against ICES.

The general lesson matches the 2026-08-16 entry's: a divergence between
two internally-consistent sources is invisible to anyone reading either
one, and only shows up when something reads both and compares real
values. opus has no such consumer of its own -- obus is it.

---

## 2026-08-29 -- the XML->parquet conversion becomes an R API; archive rebuilt; sentinel policy written down

Driven by a question from obus: the same DATRAS column arrived as a
different R class depending on whether it came from the parquet archive or
a live XML fetch. Tracing it found not a bug but a seam -- opus answered
"what type is this field" two ways (WSDL physical types building the
archive, curated semantic types in the yaml) and nothing reconciled them.

**The fix was structural rather than a reconciliation.** The conversion
moved out of `data-raw/` and into `R/` as four exported functions --
`op_cast_wsdl_types()`, `op_rename_to_new()`, `op_strip_sentinels()`,
`op_cast_to_spec()` -- so the archive build and any downstream consumer run
the *same code* rather than two implementations that agree by luck. The
question of which type system wins is now answered once, inside those
functions, instead of per-consumer. Also promoted: the ASMX readers
(`op_datras_operations()`, `op_datras_operation_types()`,
`op_datras_field_metadata()`) and the sentinel accessors. 22 exports -> 34.

**All three data-raw/R duplications resolved**, two of which the code's own
comments admitted to. `spec_00_operation_types.R` was a port of
`R/field_names.R`'s ASMX crawler; `archive_03`'s `datras_get_field_list()`
independently re-implemented `.fetch_live_datras_field_list()` down to the
same malformed-namespace fix; `archive_00_wsdl_types.R` held the caster.
All deleted, callers repointed. Recorded as Working Principle 7b. The
vocab helpers were already correct (they call `op_vocab_get_codes()` and
add only caching) and are cited as the model. One remains:
`spec_04_build_catalog.R` still mirrors `op_flag_violations()` verbatim.

**Two real bugs found by doing this.** `apply_wsdl_types()`'s switch handled
`int`/`decimal`/`string` and silently passed anything else through: exactly
one field in the specification is declared `float` (LT's `BottomDepth`) and
it had been a text column throughout. And -- introduced during this work,
caught by the acceptance test -- caching the rename crosswalk *per table*
degraded it silently, because tier 2 borrows evidence between tables:
asked for `"LT"` alone it returned 1 rename instead of 23. Fixed at source
so no caller can ask the question in a way that quietly degrades, rather
than by documenting the hazard.

**The sentinel policy is now written down and machine-readable.** A sweep
found `-9` in 133 column-instances (an earlier count of 98 was wrong: it
compared `CAST(col AS VARCHAR) = '-9'`, which misses every double column
because DuckDB renders those as `"-9.0"`). Prevalence turned out to be
useless as a discriminator -- `Tickler` is 78% `-9` and real, `Turbidity`
99.6% and never recorded. What separates them is the label ICES publishes:
of 29 enum fields documenting a `-9` code, 24 label it as absence and 5 as
a real answer. `inst/DATRAS-known-issues.yaml` grew a `sentinels:
resolution` block -- a list of absence-meaning labels plus explicit keep
entries -- and an unrecognised label resolves to *keep*, so a documented
code can never be silently destroyed.

**Dictionary retypes.** `Quarter`/`Month` -> `number(ordinal)` with ranges;
`DateofCalculation` -> `date` (the format's `date` type, previously unused);
`Tickler`/`SpeciesCategory` stay `enum` but are now stored as text, because
`S07` forbids a `values:` map on a number column and their 32 and 56 code
labels are load-bearing. Applied to both dictionaries in lockstep.

**Archive rebuilt from `.datras/xml/`** -- verified beforehand that the
rebuild depends on nothing else in `.datras/` -- and consolidated to
`.datras/to_https/raw/{T}.parquet`, current names only.
`archive_06_split_legacy_new.R` became `archive_06_consolidate.R`: one step
instead of three, no legacy-named output, with the per-file crosswalk
assertion moved into `op_rename_to_new()`.

`op_validate_meta()` now passes on all four tables -- **194 checks, 0
failures, from 13**. Every column is all-or-nothing on sentinels; the only
five still holding `-9` are the documented keeps, at exactly their
pre-rebuild counts. `DateofCalculation` is a real `DATE` everywhere and no
column is `INT64`.

**Ordering note worth keeping.** Converting `DateofCalculation` to a date
while sentinels are present turns every `-9` into a null -- individually
correct, collectively destructive, and it reports nothing. The published
archive had done exactly that: its null count matched the sentinel count
exactly. Hence strip-then-cast, and `op_cast_to_spec()` refuses to convert
anything it cannot parse rather than producing `NA`.

**Site.** `articles/approach.qmd` written (it had been a stub outline).
`articles/reference.qmd` added, generated from `man/*.Rd` by
`data-raw/build_reference.R` -- which fails if an export belongs to no
group, so the curation cannot rot. The dictionary snapshot was regenerated
and now *actually profiles the data*: `op_render_spec()`'s `data_dir` only
rewrote existing `source:` lines, and the shipped dictionary declares none,
so every previous render was spec-only despite the page claiming otherwise.
It now injects one (395KB -> 923KB, with real row counts).

The `icesDatras` rationale in `approach.qmd` was corrected: the reason is
not a fork, it is that the official `ices-tools-prod/icesDatras` *corrects*
rather than merely fetches -- `fix_types` (on by default) and `new_names`
apply a bundled schema derived from `getDatrasFieldList`, so its
corrections carry that source's errors forward silently. Its bundled table
renames CA's `Age` to `IndividualAge`; the live operation returns `Age`.
Fine for most users, wrong for a project whose job is to document where
that metadata is wrong.

`.datras/` tidied: superseded artifacts moved to `.datras/retired/` with a
README, not deleted. `devtools::check()`: 0 errors, 0 warnings, 0 notes.

---

## 2026-08-29 (continued) -- archive published; catalog built; a date range that could not fit a DOUBLE

The rebuilt parquet went live at
`https://heima.hafro.is/~einarhj/datras/raw/{HH,HL,CA,LT}.parquet`,
byte-identical to the locally validated files (sizes match exactly, and a
remote read confirms the same row counts, `DATE`-typed `DateofCalculation`
and no `INT64` columns). `op_validate_meta()` takes a local path rather than
a URL, so it validated the staged copies; identical bytes make that the same
check.

With the parquet live, `spec_04_build_catalog.R` could run -- the ordering
constraint is real and it held. All four views resolve against the published
files, and `enum_labels` carries Tickler's 32 and SpeciesCategory's 56 codes,
which is the entire reason those two stayed enums stored as text. The five
`-9` labels a user needs to read the kept sentinels (`No ticklers are
allowed`, `Invalid hauls`, `No plus group`) are all present.

**The `date` retype surfaced a latent catalog bug.** `range_constraints` was
declared `min_value DOUBLE, max_value DOUBLE`, but `RANGE_TYPES` has always
included `date` and `datetime`. Once `DateofCalculation` became a `date`, its
bound `'2012-04-19'` hit `as.numeric()` and silently became `NULL` for all
four tables -- four "NAs introduced by coercion" warnings and a lost
constraint. Bounds are now `VARCHAR`, so numeric and date ranges both survive
and consumers cast per the column's declared type. Nothing consumed the
catalog yet (it had never been published), so the schema change costs
nothing.

**Two archives are now live, and obus reads the older one.** The root
`…/datras/{T}.parquet` files remain in place and are a genuinely different
artifact from `…/datras/raw/{T}.parquet`: HL is 14,400,747 rows against
14,423,771, 30 columns against 29, and it carries obus's Tier-3 `aphia`/`sex`
names plus an `.id` column the new archive has no equivalent for. Pointing
obus at `raw/` is therefore not a URL change -- it needs a decision on the
Tier-3 naming layer and on `.id`. Recorded in TODO.md rather than resolved
here.

One incidental confirmation: both archives report 1,050,496 nulls in HL's
`DateofCalculation`. The old file reached that by silently coercing `-9`
during an implicit date cast; the new one reaches it by a declared,
registered sentinel decision. Same number, opposite epistemic status -- and
the agreement is a useful cross-check that the strip removed exactly the set
the old cast had destroyed.

---

## 2026-08-29 (continued) -- catalog published and exercised; two things the rebuild had quietly changed

The catalog went live at `.../datras/raw/catalog.duckdb`, byte-identical to
the local build. It works remotely with no download: `ATTACH '<url>' AS cat
(READ_ONLY)` streams over HTTP range requests, all four views resolve
against the published parquet, and a filtered aggregate over HL's 14.4M rows
returned in 0.3s because the predicate pushes down to parquet row-group
statistics. `httpfs` auto-installs; there is nothing to set up. dplyr works
via `tbl(con, I("cat.HH"))` -- the `I()` is needed for the schema-qualified
name.

The join that makes the sentinel work legible from the outside:

    SELECT h.Tickler, e.label, COUNT(*)
    FROM cat.HH h LEFT JOIN cat.enum_labels e
      ON e.table_name='HH' AND e.column_name='Tickler' AND e.code=h.Tickler

returns `-9 | No ticklers are allowed | 117290`. A user who knows nothing
about any of this reads it correctly.

**Catalog placement settled, and the earlier reasoning was wrong.** It now
sits *inside* `raw/`, with the exchange tables it describes. The earlier
argument for the root assumed one catalog spanning every layer; the actual
intent is that `raw/` is the minimum faithful parquet rendering of the
exchange data and downstream products may get their own catalog. A catalog
per layer means each lives beside its own data. Nothing constrains this
mechanically -- the view URLs are absolute -- so it is a judgement about
what the file describes.

**Two things surfaced by questions rather than by testing.**

*The rebuild dropped embedded metadata.* The old archive carried `obus:file`
(1.2 KB) and `obus:fields` (140 KB) in the parquet footer, so a detached
file described itself and `duckdbfs::open_dataset()` alone could reach it.
`archive_06_consolidate.R` uses `arrow::write_parquet()` and embeds only
`ARROW:schema`. Not a decision -- an omission, found when asked whether the
metadata was reachable without the catalog. Logged in TODO.md.

*The duplication objection did not survive checking.* Against embedding
per-file dictionaries I argued four copies could drift. But the yaml already
duplicates shared fields per table, both artifacts are generated from it in
one run, and a check of all 50 multi-table field names found `type` and
`units` identical in every case; the 23 that differ do so only in
`constraints`, `range`, `label` and `values`, all legitimately per-table. The
argument was wrong and the correction is recorded in AGENTS.md, because it
matters for any future decision that would duplicate field definitions.

**`arrow` vs DuckDB.** Prompted by the question of why the writer is `arrow`
at all. `archive_06_consolidate.R:53` collects 14.4M rows into memory purely
to write them out again; DuckDB's `COPY (SELECT * FROM read_parquet(...)) TO
...` streams it and takes `KV_METADATA` in the same statement, so the
embedding above would come free. `arrow` is a hard `Imports` while `duckdb`
is not declared at all, despite the catalog, the validation wrappers and
every consumer already being DuckDB. Verified that `KV_METADATA` writes and
`decode(value)` reads back byte-identically (29 KB test blob). Deferred to a
fresh session rather than started at the end of a long one; the full
rationale, caveats and open question are in TODO.md.

---

## 2026-08-29 (continued) -- the dictionary moves into the parquet footer; the sidecar catalog retired

The previous entry recorded, as an omission rather than a decision,
that the rebuild had dropped the embedded metadata the old archive
carried. This restores it and goes further: each published
`raw/{HH,HL,CA,LT}.parquet` now carries five `datras:` keys in its own
footer -- `dict` (the table's slice of the dictionary as `data-dict
export-spec` resolves it, plus per-column `legacy_name`,
`parquet_type` and `r_type`), `provenance`, `sentinels`, `coverage`
and `known_issues`. A detached file therefore carries its own field
descriptions, its own legacy-name crosswalk, and the record of which
sentinels were stripped from it. Over https a footer read costs one
range request (~0.14s), not a download.

`data-raw/archive_06_metadata.R` builds the payload;
`archive_06_consolidate.R` writes it in the same call as the data, so
no staged file exists without its dictionary. `R/archive.R` reads it:
16 exported `op_*` functions, including `op_catalog()`, which rebuilds
in memory everything the published `catalog.duckdb` served. Verified
row-for-row against that file before it was removed -- `enum_labels`
(869) and column comments (169) identical, differing only by resolving
`.inf` to a null bound rather than the string `"Inf"`, and by
expanding `primary_key` into its implied unique/required.
`spec_04_build_catalog.R` is deleted, so there is no second yaml
field-walk to keep in step.

**The writer changed from arrow to nanoparquet**, with
`write_arrow_metadata = FALSE`. arrow serializes custom metadata a
second time inside `ARROW:schema` (~1.37x), and that key is arrow's
own sidecar, which parquet does not require and DuckDB never reads.
Round-trip verified identical to arrow's across all four tables --
names, dimensions, column classes, data, 20.6M rows -- including
`DateofCalculation`'s DATE logical type.

Worth keeping in mind for any future schema work:
`infer_parquet_schema()` is **not** a faithful predictor of
`write_parquet()`. It reports DOUBLE for a Date column that is
actually written as INT32/DATE. So `dm_written_schema()` learns the
schema from a real write, and `dm_assert_schema()` re-checks every
finished file against its own footer.

**Two dictionary corrections, both found by cross-checking a claim
against the data it describes.**

*CA's `linkable_to_hh` filtered correctly only by accident.* It tested
`HaulNumber != -9` on an archive where that field is sentinel policy
`strip`, so no `-9` survives to be matched: the condition matched
nothing it was written to match. Now `HaulNumber IS NOT NULL`, and
reframed -- it names which rows a haul-level join reaches and is
explicitly not a data-quality filter. The 305,276 rows it excludes
hold 599,407 aged fish at area grain and must not be dropped.

*Every statistic in the field prose was stale.* All of it had been
measured against an older, smaller archive -- CA 5,865,076 rows
against today's 5,968,027; HL 13,754,042 against 14,423,771; HH
145,958 against 150,217; LT 75,310 against 79,451. All 100+ figures
were recomputed against the published files and reframed to
distinguish the submitted view (`-9` present) from the published one
(stripped to null). An audit over all 71 well-formed figures now
reports no inconsistent percentages and no denominator that is not a
real row count. This will drift again on the next rebuild; the audit
that catches it is in TODO.md.

HL gains `count_at_length` and `total_number`, the `contract.md`
DataType formula authored as definitions so the rule travels with the
data in both R and SQL. `contract.md`'s AreaType guard was **not**
authored: AreaType is ICES `TS_AreaType` (`'0'` rectangles, `'2'` NS
roundfish areas, `'13'` ICES divisions) and has no `'H'` code, so
`AreaType == "H"` would match zero rows. Logged in TODO.md as a
decision about §4 rather than silently skipped.

R CMD check: Status OK.

---

## 2026-08-29 (continued) -- TODO.md trimmed to open work; the type-system "open decision" retired; `.datras/retired/` deleted

TODO.md had grown to 252 lines, roughly half of it completed items
kept inline with their full rationale -- which is DEVLOG's job.
Rewritten to 151 lines carrying only the 22 outstanding items, each
one's substance preserved. Three entries were stale and were corrected
rather than carried forward: `DateofCalculation` typed
`number(ordinal)` (resolved -- the YAML types it `date` and the
archive stores a real parquet DATE); "no R accessor for the
known-issues registry" (overstated -- `R/sentinels.R` has read the
`sentinels:` half all along, so it narrowed to the genuine gap, an
accessor for `known_violations` from the shipped YAML); and "two type
systems, unreconciled", re-measured rather than repeated, which
collapsed the divergence to one uniform shape -- `number(quantity)` in
the YAML against `integer` in the archive, 30 columns.

**Then that last one was retired entirely, because the framing was
wrong.** TODO.md had asked opus to decide which of two type systems is
the public contract. There is no unreconciled split in this package,
checked three independent ways:

1. *The format already draws the line.* `site/spec.md`: types capture
   data types "at a level that makes sense for analysis, which is
   typically coarser than the logical types of the underlying data",
   and a type should match *approximately* the underlying one. The
   implementation enforces exactly that -- `parquet_element_type()`
   collapses INT32, INT64, FLOAT and DOUBLE all to `number`, the
   measure qualifier is never read from a file because it is a
   semantic claim, and `validate_meta.rs` asserts
   `types_compatible("number(quantity)", "number")`.
2. *ICES sends integers.* All 31 fields where the YAML says
   `number(quantity)` and the archive stores integer are declared
   `int` by the WSDL, and a full scan of `.datras/xml/` -- 29 distinct
   tags, 3,892 files, 19.8 GB -- found **0 decimal values in
   100,280,647**. The archive's INT32 storage loses nothing.
3. *opus never casts from a curated type.* `op_cast_wsdl_types()`
   casts from WSDL physical types; `op_cast_to_spec()` filters to
   `date`/`datetime` and touches nothing else.

The single place a curated type is used as a casting rule is obus's
`dr_settypes()` (`number(quantity)` -> `as.numeric()`), which
manufactures a divergence the archive does not have. That is the whole
of what obus reported, and the fix belongs there -- cast from the
`r_type`/`parquet_type` each footer now carries, or from the WSDL.
opus's remaining action is coordination only; the contract moved into
AGENTS.md as a Key Fact, since it is settled design rather than
outstanding work.

Worth naming, because it is the reusable lesson: the answer was
already visible in this repo and was not drawn on. `op_validate_meta()`
had been clean on all four tables throughout, which *is* the statement
that the archive conforms to the curated spec. An "open decision" was
carried for weeks over a question the existing validation had already
answered.

AGENTS.md was also out of date on its own package: the export count
said 34 and is 50, `R/archive.R` was undocumented, and the enum-label
pointer still sent readers to the retired catalog's table. Added the
archive-access group with all 16 functions, noting that each is a
footer read, that the crosswalk needs no external list, and that
`op_dict()` carries three type views deliberately.

**`.datras/retired/` (656M) deleted.** It held the pre-2026-08-29
archive, kept only for a before/after comparison against the rebuild;
that window closed when the rebuilt archive was published. Checked
before removing: nothing in `R/` or `data-raw/` reads it, and its own
README recorded that everything in it was either regenerable from
`.datras/xml/` or a stale copy of a git-tracked file.

Removing it surfaced a documentation drift: AGENTS.md cited
`data-raw/ICES_ISSUE_REPORT.md`, which became `articles/issues.qmd` on
2026-08-18 -- the "Issue N" numbering carried over, so only the path
was wrong. Eleven further citations of that dead path remain in
current documents and were **not** fixed: nine in
`inst/DATRAS-known-issues.yaml`, and one in each of the two data-dict
yamls. (The commit message said ten; recounted 2026-08-30 as eleven.)
They need their own pass, because the known-issues file is embedded in
the published parquet footers and propagating a fix means a rebuild.
Now tracked in TODO.md. DEVLOG's own references to the old path are
left alone: this is a dated history, and the 2026-08-18 entry records
the rename.

---

## 2026-08-29 (continued) -- DATRAS encodes "no value" two ways, and does not say which to expect where

Found while benchmarking XML parsers, not by looking for it: a
hand-written scanner that treated `<NMArea />` as an opening tag
produced 570 rows where LT has 423. The parser bug was mine, not
ICES's -- but chasing it surfaced a real encoding inconsistency.

Verified against the full local XML archive (3,892 files, 19.3 GB):

- Empty elements appear in **207 of 973 LT files**, and in **0 of 973**
  for each of HH, CA and HL.
- `GearEx` is the sharpest case, because it exists in both products
  and uses both encodings: HH is 0 empty / 95,743 `-9` / 54,474 real
  of 150,217 rows; LT is 19,296 empty / 26,856 `-9` / 33,299 real of
  79,451.
- Six further LT fields are empty-element-only, with zero `-9`:
  `NMArea` 53,303, `OSPARArea` 14,498, `MSFDArea` 4,295, `EEZ` 162,
  `LTREF` 2, `PARAM` 2.

An empty element is valid XML and semantically identical to
`<Tag></Tag>`, so this is an encoding-consistency issue, not malformed
output. What makes it an ICES-side gap is that the `-9` convention is
documented as the ICES-wide answer, LT does not follow it, and
`GearEx` does not follow it consistently even within LT.

opus's output is unaffected -- both encodings reach the archive as
null, and LT's null counts equal empty + `-9` exactly
(`GearExceptions` 19,296 + 26,856 = 46,152, matching the archive). But
they arrive by **two different routes**: an empty element becomes null
during parsing, `-9` via `op_strip_sentinels()`. So
`op_sentinel_policy()` described only one of them, and for the six
empty-element-only LT fields the strip action it declares never fires.
Its roxygen now says so, because reading that table as the complete
account of how a column acquires NA would be wrong for LT.

Registry entry `absent_value_encoding_inconsistency`, queued in
TODO.md for the `IMBUS_FISHMAP#29` batch alongside the `-9`
overloading entry. Archive rebuilt so the entry travels in the HH and
LT parquet footers. R CMD check: Status OK.

---

## 2026-08-29 (continued) -- the CSV download route: two icesDatras issues filed, a route built, and then paused

The ASMX XML service serves roughly 1.5 MB/s, one survey/year/quarter
per request, so a full archive pull runs to hours.
`DATRASDownloadAPI.aspx` returns a **whole survey** -- all years, all
quarters -- as one zipped CSV. Measured 2026-08-29: all of NS-IBTS
(37,180 HH rows, 4,101,389 HL, 2,020,963 CA) in **86 seconds**,
against 31.5s for a *single* CA survey/year/quarter by XML; roughly
128x smaller on the wire for CA. That is the case for taking it
seriously, and it is why the evaluation happened.

**First finding: the HH CSV is ragged --
[icesDatras#63](https://github.com/ices-tools-prod/icesDatras/issues/63).**
A 72-field header over 70-field data rows. `icesDatras`'s
`fread(fill = TRUE)` pads at the end, so the trailing
`DateofCalculation` value binds to the 70th header name (`EDOM`), and
`ReasonHaulDisruption` and `DateofCalculation` come back NA. Silent:
correct row count, expected column names, no warning. Verified against
the live API -- every one of the 37,180 NS-IBTS HH rows carries 70
fields, and the same 72/70 split holds for DWS, IS-IDPS, NL-BSAS and
SE-SOUND. HL and CA are internally consistent (30 fields in all
4,101,389 HL rows, 36 in all 2,020,963 CA), so the defect is specific
to the HH export. Both reproductions in the filed issue -- the R call
and a curl/awk check needing no R -- were run verbatim before filing.

**The workaround, and how the missing columns were identified.**
`read_datras_csv_hh()` reads positionally and binds the trailing value
to the *last* header name rather than the first unfilled one. Which
two columns are absent was established empirically, by joining the CSV
to opus's own XML-derived archive on the 8-field composite haul key:

- All 10,379 NS-IBTS rows where CSV column 70 is `-9` have a NULL
  `DateofCalculation` in the archive -- a perfect correspondence, and
  one no other column would produce.
- 20,267 of the 25,231 date-valued rows match the archive exactly. The
  4,964 that differ all carry an **older** stamp in the CSV, which is
  the already-filed `dateofcalculation_cross_product_inconsistency`: a
  per-product reprocessing timestamp, not a per-haul fact. Not
  evidence against the identification.
- For DWS the match is 72 of 72.
- Column 69 is uniformly `-9`, consistent with `SurveyIndexArea` being
  unpopulated.

The function refuses rather than guesses if the shape changes: it
checks for 72/70 and that header positions 70-71 really are
`EDOM`/`ReasonHaulDisruption`. A comment offering it upstream was
drafted and its code run verbatim as a reader would paste it, then not
posted -- the workaround stays because it is useful locally regardless.

**Second finding:
[icesDatras#64](https://github.com/ices-tools-prod/icesDatras/issues/64),
filed 2026-08-29.** The CSV gives two concepts four names across HL
and CA -- `ValidAphiaID`/`AphiaID` for the AphiaID, and
`ScientificName_WoRMS`/`Species` for the WoRMS name -- and they reach
the caller unchanged, because `getDatrasFieldList()` has no entry for
any of them under either `FieldName` or `FieldNameOld`. So neither
`applyDatrasNameSchema()` nor `applyDatrasTypeSchema()` can act on
them, and `new_names = TRUE` silently leaves all four alone with no
signal that it could not. The ASMX service uses `Valid_Aphia` in both
tables, so this is a **regression against the older route**, not a
long-standing quirk. `NumberAtLength` went into the issue as the
covered counterpart: HL already sends the new name while CA sends
legacy `CANoAtLngt`, so one concept arrives under two names in a
single session -- same class of problem, but the field list covers
that pair, so `new_names = TRUE` happens to fix it.

**The ingest path.** `data-raw/archive_02b_download_csv.R` replaces
archive_02 + archive_04 for the three record types served as CSV,
writing to `.datras/parquet_csv/` so the XML-derived tree stays intact
and the two can be compared; archive_06 gained `OPUS_PARQUET_ROOT` and
`OPUS_STAGE_DIR` environment overrides (defaults unchanged) so either
tree can be consolidated. Only the name mapping is new -- the four
conversion steps are the existing `op_cast_wsdl_types` ->
`op_rename_to_new` -> `op_strip_sentinels` -> `op_cast_to_spec` chain,
reached by mapping the CSV's names back to legacy first. Verified
end-to-end on DWS: the CSV-derived and XML-derived partitions came out
**72 x 69 each, with identical column names, order, classes and no
differing values in any column.**

Not covered, still XML-only: **LT** (the endpoint serves HH/HL/CA
only; `recordtype=LT` returns HTTP 200 with a 3-byte CSV -- a BOM --
and the same for FL, Litter and LitterAssessmentOutput), and
**CODS-Q4** (present in the XML service and in this archive, 2024 Q4
and 2025 Q4, but the download API returns a valid header and zero rows
for it; the other 28 surveys work, with byte-identical headers).

Five CSV-only columns are dropped, with the evidence recorded inline
because **the verdict differs per column**: HH's `SurveyIndexArea` is
100% `-9` and its `EDOM`/`ReasonHaulDisruption` are absent from every
row, so those three carry nothing -- but HL's `ScientificName_WoRMS`
is populated in all 4,101,389 rows, CA's `Species` in all 2,020,963,
and CA's `LiverWeight` holds 1,328 real measurements available by no
other route. Dropping those three **is** data loss. Documenting them
instead needs a decision on whether one dictionary can describe two
archive shapes; it cannot, as archive_06 is written.

**The decision: paused, and not because it fails.** The endpoint is in
flux and, on the evidence gathered that day, a step backwards from the
ASMX service rather than forwards. Its HH export is malformed and
loses a column (#63). It names one concept four ways where the XML
service is consistent, so moving to it *acquires* an inconsistency
(#64). It serves no LT or FL and misses CODS-Q4. It ships no metadata
whatsoever -- one file, always `DATRASDataTable.csv`, no schema, no
provenance. Its type source, `getDatrasFieldList()`, is already
recorded here as wrong about `Year` and `SpecCode` and has no entry
for eight of the columns it serves. And it reports failure as HTTP 200
with a valid-looking zip, which is why row counts are asserted per
request.

Building a second archive on a moving, lossier foundation would buy
download speed at the cost of correctness that already holds. The
script is kept rather than deleted -- it is working code and the
investigation is worth having -- but marked clearly as not part of the
pipeline, with the reasoning at the top so it is not re-litigated from
scratch. Its guards will fail loudly if the endpoint's shape changes
underneath it. Revisit when #63 and #64 close and LT is served.

---

## 2026-08-30 -- `getDatrasUnaggregated()` returns new names by default, and the option that would say so cannot

A follow-up question about #64, worth recording because it is a trap
for any consumer of that route and it is not what the option name
suggests.

The CSV inside the zip is already in the **new** vocabulary, almost
throughout. Measured against opus's own crosswalk: HH 39/39 renamed
fields arrive under their new names, HL 21/21, CA 19/20. The
exceptions are the ones #64 is about -- `ValidAphiaID` (HL) and
`AphiaID` (CA), where legacy and new are both `Valid_Aphia`, so the
CSV spells it a third way -- plus CA's `CANoAtLngt`, the one surviving
legacy name, and CA's `IndividualAge`, which *is* an ICES-documented
new name but is paired in `getDatrasFieldList()` with old-name
`AgeRings` rather than `Age`, which is why opus never adopted it.

The consequence: `applyDatrasNameSchema()` maps `FieldNameOld ->
FieldName` and never the reverse. So `new_names = FALSE` -- the
default -- does not give legacy names on this route; the CSV's names
pass straight through and the caller gets new ones. That is the
opposite of `getHHdata()`/`getDATRAS()` off the ASMX service, where
the same default yields legacy names. Setting `new_names = TRUE`
changes exactly one column across the three tables (CA's `CANoAtLngt`
-> `NumberAtLength`); the four Aphia/species columns stay unmapped,
silently, which is #64.

Nothing to change in opus: `archive_02b`'s explicit `CSV_FIXUP` map
already handles all of it, and that route is paused anyway.

---

## 2026-09-14 -- DuckDB can read the DATRAS formats natively; a silent icesDatras truncation found along the way

An exploratory day (console only; no pipeline code changed) toward a
possible `op_read_datras(source = c("xml","csv"), scope = c("archive","live"))`
that would eliminate both the Python/`ElementTree` subprocess in
`archive_04_parse_phase2.R` and any reliance on icesDatras's parsing.
All measurements preserved in `data-raw/read_datras_benchmarks_2026-09-14.md`.

**XML via DuckDB `webbed`** (community extension, formerly duckdb_xml).
`read_xml()` with its default sampled type inference is **not safe** on
this data: it inferred `SpecCodeType` INTEGER from early `W` values and
errored on a later `U` (HL_NS-IBTS_1989_Q1, HL_NS-IBTS_2017_Q3) -- the
same T/F-guessing class of failure the 2026-08-17 `colClasses` fix
documents. Declaring every column a priori as VARCHAR via `columns=`,
built from `op_datras_operation_types()` (the WSDL map opus already
owns), both fixes this and is the dominant speed factor: the full HL
tree (973 files, 13.56 GB, 14.42M rows) parses in 16-23 s warm-cache vs
549 s for the Python route (~30x), and after the unchanged four-step
`opus::` chain the result is value-identical to the reference parquet
on 971 of 973 files (the other 2 are zero-record files both parsers
agree on).

**Two operational traps found, both about silence.**
`read_xml()` parses a *truncated* XML file without error and returns a
partial row count (a `curl -m 20` cut-off produced 18,508 of 47,663
rows and briefly looked like an NS-IBTS 2020 Q1 "resubmission" -- it
was not; the complete re-download is identical to the archive). Any
reader built on this must verify completeness (closing root tag /
record count) before parsing. And `read_csv(columns=)` requires the
map to cover every field in the file, extras included, and must not be
given `nullstr='-9'` -- that would re-introduce the blanket sentinel
scrub the pipeline deliberately removed on 2026-08-16.

**Live reads.** The ASMX endpoints are plain GETs (same URL shape
`icesDatras::getDATRAS` builds); DuckDB's httpfs cannot fetch them
directly (SSL certificate error), so a tempfile download step remains
regardless. Speed test on HL/DWS (4 cells, 18 MB XML, 20,143 rows; all
routes content-identical): archive read 0.24 s, CSV-live (one zip per
survey) 1.36 s, XML-live (sequential per-cell GETs) 6.10 s, XML-live
with 4 concurrent curls ~4.6 s. Parallelism does not close the gap:
wire size (18 MB XML vs 2.7 MB zip for identical rows), not
concurrency, is the bottleneck, and the server appears to throttle per
connection. CSV-live is the right default for whole-survey pulls;
XML-live remains necessary for LT (not served by the CSV API) and for
single-cell queries.

**Head-to-head vs icesDatras, live NS-IBTS HL** (4,101,389 rows; 48.7
MB zip): end-to-end 19.8 s vs 23.8 s -- pure network jitter, since the
download dominates and the parse steps are 1.13 s (`fread`) vs 1.38 s
(DuckDB `read_csv`). The real difference is correctness, and it is a
genuine bug: `getDatrasUnaggregated()` calls `formatDatras()` **without
`record=`**, so `applyDatrasTypeSchema()` runs against the unfiltered
`getDatrasFieldList()`, where `NumberAtLength` is `decimal` for HL but
`int` for CA (legacy `CANoAtLngt`). The int coercion runs first and
silently truncates every fractional HL value (9.85 -> 9). Verified the
server is not at fault: the zips are byte-size-identical, and `fread` +
`formatDatras(record="HL")` on the same file preserves all 189,106
fractions. Scale across the HL archive (measured on the parquet
partitions, which keep the fractions): 9 surveys affected; FR-WCGFS
61.4% and SE-SOUND 51.2% of *all* rows fractional, FR-CGFS 24.5%,
EVHOE 8.7%, BITS 5.7%, NS-IBTS ~5%. Issue drafted with concrete
per-haul examples at
`data-raw/issue-drafts/icesDatras-numberatlength-truncation.md`
(companion to #63/#64; unlike them, this is icesDatras-side, not
endpoint-side).

**Side findings.** `getDatrasUnaggregated()`'s year/quarter arguments
must be range *strings* ("1965:2030") -- vector inputs vectorize the
URL through `paste0` and corrupt the zip (observed as an unzip
failure). LiverWeight confirmed CSV-API-only, exhaustively: documented
in `getDatrasFieldList()` and the field-description spreadsheet
(decimal2), served by neither `getCAdata` nor `getCAdataSp` (34 fields,
verified live), and absent from every file in `.datras/xml` (grep, 0
hits) -- consistent with the 2026-08-29 archive_02b assessment.

**Follow-up, same day: the NS-IBTS archive-vs-live-CSV row gap, and
CA's `NumberAtLength` type.** Two threads left open above, now closed.

The ~63k-row difference between the HL parquet archive (4,164,330) and
the live CSV whole-survey pull (4,101,389) is not archive staleness in
one direction; it decomposes into *both* endpoints disagreeing with
each other, per cell:

- **Recent quarters: the CSV extract lags.** 2026 Q1 (48,070 rows) is
  absent from the CSV API entirely (its NS-IBTS range ends 2025), and
  2025 Q3 is partial (34,296 served vs 47,288 in the archive).
  Smaller lags at 2024 Q3 (+740), 2025 Q1 (+1,081), 2018 Q1 (+61).
  Same failure class as CODS-Q4: the download product is a periodic
  extract, not a live view.
- **Old quarters: the CSV serves rows the XML service withholds.**
  1985/86/87/91/92 Q1 each carry exactly 2 extra rows in the CSV --
  the 10 anonymized records (blank Country/Platform, StNo/HaulNo=999,
  DoC 2021/2024). Verified the endpoints see the same database
  vintage: archive 1985 Q1 carries the same DateofCalculation
  (2024-01-16) as the anonymized rows, and a fresh live XML pull of
  that cell returns 45,054 records (archive's count), not 45,056.
  So the XML service filters blank-Country rows out of its response
  while the CSV export includes them. A two-endpoints-disagree fact;
  known-issues registry candidate.

And item 3 of the day's open questions: CA's `NumberAtLength` is safe
under its `int` declaration as submitted -- 5,968,027 archive rows,
zero fractional values (and exactly one NA). The int/decimal collision
that corrupts HL does not currently corrupt anything in CA, though the
same `record=` bug would destroy CA fractions the day any are
submitted.

---

## 2026-09-15 -- data-raw/ grouped into subdirectories

data-raw/ had grown to 36 top-level entries mixing two pipelines, on-demand
audits, and generated assets. Moved (plain `mv`, nothing staged) into
`spec/` (dictionary pipeline, 01-03), `archive/` (download/parse/consolidate,
01-06), `audit/` (build_*, validate_*, vocab_fit_helper -- run on demand, no
numbers), and `assets/` (generated qmd, audit CSVs, benchmark outputs).
`seed/`, `issue-drafts/`, `mock/`, `retired/` unchanged. A global numeric
prefix across data-raw/ was considered and rejected: the two pipelines are
independent and the audits have no execution order, so a single sequence
would assert a flow that does not exist; ordering stays encoded within each
pipeline's existing 0N prefixes.

Basenames deliberately unchanged: the shipped yaml's `details` prose cites
script paths (94 citations, 65 of them build_field_description_snapshot.R)
and those propagate into the published parquet footers, so renaming
basenames would have manufactured dead citations for no gain. The generator
strings in spec/*.R were updated to the new audit/ paths. The shipped
yamls' own stale citations were first fixed by direct sed, then that sed
was REVERTED the same day when Policy B was chosen (below): under
generator-is-source-of-truth, citation fixes flow through the reconciled
regeneration, not through hand edits. Footer copies catch up at the next
archive rebuild, alongside the already-deferred ICES_ISSUE_REPORT.md path
fix.

**spec_02_curate_dict.R resurrected the same day.** Its 2026-08-29
retirement note said it "will not run as-is" (it read
`.datras/{TABLE}_legacy.parquet`, long gone). With more yaml curation ahead,
the dead dependency was replaced by reading the published current-named
parquet and viewing it under legacy names via `op_rename(to = "legacy")` --
the crosswalk comes from the file's own footer, so it cannot describe a
different vintage than the data. Both spec_02 and spec_03 now run clean.
**But the regenerated yaml exposed that the generator lags three weeks of
deliberate hand curation** (95 diff hunks): the Quarter/Month retypes to
number(ordinal), DateofCalculation as `date`, archive statistics refreshed
against the 150,217-row build, and 13 hand-added `required` constraints all
predate no generator string and were silently reverted. The regenerated
yamls were therefore discarded (`git checkout inst/`).

**Policy B chosen the same day: the generator is the source of truth.**
The maintenance rule is again "never edit the yaml by hand; regenerate via
spec_02 -> spec_03", and the hand edits made since the 2026-08-29
retirement are debt to be ported into spec_02's corrections. That debt is
recorded as a comment block atop both shipped yamls (comments do not
survive yaml::write_yaml(); the first reconciled regeneration removes the
block, which is its point), as a TODO item, and here. Reconciling the
generator's baked-in corrections with the hand-maintained yaml is the
first task of the next curation round, accepting only when `git diff
inst/` shows the date plus intended changes. The README's "never edit
.yaml by hand" line, stale since the retirement, was rewritten to state
Policy B.

All source() and write.csv() paths in moved scripts updated
(archive_01_download_config, archive_03_catalog, archive_06_metadata,
vocab_fit_helper, the two audit CSVs); every moved script re-parsed after
the move. AGENTS.md, R/ roxygen pointers, articles/issues.qmd,
articles/reference.qmd and articles/technical-notes.qmd live references
updated; DEVLOG/PLAN/html renderings left as historical record.

Two side-effects worth recording:

- build_reference.R gained a `tier` tag per group ("core" vs "maintainer")
  so the 50 exports render under two top-level headings instead of reading
  as 50 peers -- the actual fix for the "package feels big" perception,
  since R/ itself is 8 files / ~3000 lines.
- Found and fixed a latent bug in build_reference.R while testing:
  `on.exit(close(con))` at top level fires per-expression under source()
  and closed the output connection before writeLines() ran; it had only
  ever worked under Rscript. Now an explicit close().

---

## 2026-09-15 (evening) -- spec_02 reconciliation, batch 1: the retypes

First batch of the generator-vs-hand-curation reconciliation (the TODO item
parked this morning): Quarter/Month (enum -> number(ordinal)) and
DateofCalculation (number(ordinal) -> date), ported from the hand-maintained
yaml into spec_02_curate_dict.R's corrections.

Mechanics: apply_col_update()'s existing `values = NULL` explicit-removal
branch (added for exactly this kind of case) drops the old TS_Quarter /
TS_Month values maps; the two vocab-annotation entries that supplied them
were removed, their coverage facts folded into the retype details. The
canonical details text is the fuller main-yaml wording ("resolving a
standing M01"), with CatIdentifier kept in the legacy context; the legacy
yaml's shorter "mirroring the same change..." text is superseded in both
files. DateofCalculation needed only type + string date bounds
("2012-04-19"/"2015-11-27", upper .inf) -- its generator details already
matched the hand text verbatim.

Verified by field-level semantic comparison of HEAD vs regenerated output:
all types/ranges/values identical, Month details identical, main-yaml
Quarter differs only in naming CatIdentifier instead of SpeciesCategory
(spec_03 carries details verbatim; accepted -- legacy names in details
prose are already the convention, e.g. the "Legacy field name:"
annotations). Ranges render block-style rather than the hand-written [1, 4]
flow style; that flow style existed only on these six hand-edited entries
and block style matches every other range in the generated file.

The regenerated yamls were again discarded (git checkout inst/): the
statistics and required-constraint batches are still unreconciled, and
under Policy B the shipped yaml does not change until the whole
reconciliation passes. Remaining: archive statistics refresh (145,958 ->
150,217 era) and the 13 hand-added `required` constraints.

## 2026-09-15 (evening, cont.) -- spec_02 reconciliation, batch 2: statistics

Ported the 2026-08-29 hand statistics refresh into the generator. Scope
turned out larger than the morning's estimate: the refresh had touched
~100 statistics and had been applied to the main yaml ONLY -- the legacy
yaml was never refreshed, which masked the scope (legacy-vs-legacy
comparisons showed both sides stale, hence identical). Verification is
therefore always regenerated-main vs HEAD-main; the legacy yaml's
staleness is fixed by the same port as a side effect.

~55 field-level details strings, four table-level details tails, and the
HL/CA `definitions` expressions ported. Two latent problems surfaced:

- spec_03's `translate_definition_expr()` subscripted a named character
  vector directly (`rename_map[[tok]]`), erroring on any token not in the
  map (IS/NOT/NULL/SUM in the new multi-word exprs). Fixed with a
  membership check.
- The generator's LT SwellHeight mechanism text carried a hand-written
  55,113 that matched nothing; HEAD says 38,100. Corrected to HEAD's.

Verification (key-by-key identical() on parsed yaml, regenerated main vs
HEAD main): only accepted residuals remain -- Quarter's CatIdentifier
naming, a CA table-details em-dash byte artifact, citation-path updates,
values-map sort order, and the 13 constraints/todo fields.

Batch 3 (the 13 hand-added `required` constraints) is DEFERRED by Einar's
decision the same day: it is not mechanics but the open required-vs-strip
question -- the hand edit declares ICES's Mandatory rule, the generator
demotes Mandatory fields with >0.5% real nulls to a `todo`, and the two
sides are exactly the 26-collision D01 finding from the 2026-09-12
validate-data run. Left as the known residual pending that decision.

Regenerated yamls again discarded (Policy B); only the two spec scripts
carry the batch.

## 2026-09-15 (evening, cont.) -- batch 3 DECIDED; reconciliation closed; Policy B fully live

Einar decided the required-vs-strip question: **the dictionary describes
the published archive, so `todo` wins over `required`** for
Mandatory-but-null-heavy fields. Rationale recorded: opus's Tier 1
dictionary is descriptive of what the archive contains; on the published
(stripped) archive those columns genuinely are null-heavy, so `required`
is simply false there; a permanently-failing constraint would make
validate-data useless as a rebuild ratchet (the archive_07 proposal
depends on "same codes as last build" being a meaningful pass); and
nothing is lost, because the `todo` text already carries ICES's Mandatory
claim and the measured null rate, and the submission-rule side of the
story belongs to the known-issues registry and to WP3's pre-submission
tooling, not to a constraint guaranteed false downstream.

The 13 hand-added `required`s were therefore NOT ported -- the generator
already emitted the `todo` form, so batch 3 was a decision, not code.
Full regeneration then verified: key-by-key identical() against HEAD shows
only the accepted residuals (Quarter's CatIdentifier naming, block-style
ranges, post-reorg citation paths, two values-map sort orders, one CA
em-dash byte difference, the 13 constraints/todo swaps, and the legacy
yaml's refreshed statistics). Health gate re-run against the regenerated
dictionary: op_validate_meta TRUE on all four tables; D01 findings dropped
26 -> 13 (the remainder get `required` from other passes, e.g. the
composite-key loop -- their own question, not part of this decision).

Shipped the regenerated yamls (the first Policy-B-compliant regeneration):
the comment blocks listing the porting debt are gone, removed by the
regenerating yaml::write_yaml() exactly as designed.

## 2026-09-15 (night) -- residual D01 columns traced; session close-out

After the required-vs-strip decision, 13 D01 nulls_in_required columns
remained. Checked whether any still carried a strip policy: none do, so the
residuals are TRUE nulls in required fields, not the collision. Breakdown:
StationName in all four tables (already a candidate registry entry), HH
HaulDuration (51 nulls, covered by its range-violation candidate), CA
HaulNumber (the known 305,276 unlinkable rows), CA LengthClass /
NumberAtLength (the 377,784-row block from the 2026-09-12 findings), and
four genuinely new ones worth targeted checks: HH ShootLatitude /
ShootLongitude (check against DataType -- the parent-survey pattern made
HaulLatitude 33.6% null under C), HL SpeciesCategory, LT LTREF / PARAM.
Recorded as a TODO item; each is a registry candidate or a constraint that
should soften to todo, none mechanical.

Also parked: the consolidated datras_sources.duckdb idea (one queryable,
provenance-stamped store of icesVocab codes, the field-description
spreadsheet, WSDL types, and getDatrasFieldList) as internal audit
tooling. Rejected: flag-generated dual YAMLs (ICES-literal vs descriptive)
-- two shipped dictionaries are two contracts, divergence already lives
annotated in one artifact, and an ICES-literal view, if ever needed, is an
on-demand report rather than a parallel dictionary.

---

## 2026-09-15 (late night) -- two dictionaries ship: DATRAS-imbus.yaml + DATRAS-ices.yaml

The dual-yaml idea parked earlier the same day (see above: "two shipped
dictionaries are two contracts") came back in a different frame and this
time won. The earlier rejection read the ICES-literal yaml as a second
*contract*; the decisive reframe is that it is not a contract but
*evidence* -- a faithful consolidation of what ICES's own four metadata
sources currently say, existing so that the diff against the
archive-verified dictionary is itself the corrections story for the ICES
Datacenter. Strategic context: rather than bringing ICES a list of
questions, bring them a specification they can confirm or deny -- opus's
archive-grounded knowledge of what DATRAS actually contains likely exceeds
any single ICES source's.

**What changed:**

- `inst/DATRAS-data-dict.yaml` -> `inst/DATRAS-imbus.yaml` (same role, new
  name): the archive-side spec. Two new archive-grounded passes in
  spec_02: (1) every enum's `values:` trimmed to the codes actually
  observed in the published archive (38 enum columns trimmed, 464
  unobserved icesVocab codes dropped, 2 undocumented-but-observed codes
  kept and marked -- the ThermoCline "y" and LTSRC "sba" case-slips), so a
  novel code in new data fails D04 and forces the explicit
  error-vs-new-code decision; (2) the dictionary's first real assertions:
  `assert: {field} >= 0` on every physically non-negative number(quantity)
  field (43 fields; an exhaustive-stop guard fails the build if a quantity
  field ever lacks a non-negativity decision). range: stays the
  descriptive observed envelope -- data-dict validates nothing against
  range; D07 is the gate.
- `inst/DATRAS-ices.yaml` (new, spec_04): the seed (WSDL types,
  getDatrasFieldList descriptions, unfiltered icesVocab code lists)
  renamed to current names, then merged with the field-description
  spreadsheet (descriptions preferred; Mandatory -> required; DataType/WSDL
  conflicts noted in details, WSDL kept). No opus corrections anywhere.
  data-dict's S07 requires a representative-values key on every typed
  column and ICES's own example records cover only HH/HL/CA -- LT examples
  (and any other gap) are archive-drawn, disclosed in the file's own
  description.
- Legacy-named yamls no longer ship: spec_02's output moved to
  `data-raw/seed/DATRAS-curated-legacy.yaml`. The retired
  `Legacy field name: {old}.` details stamp (retired 2026-08-09 as
  redundant when two side-by-side files existed) is un-retired --
  op_translate_dict_names() writes it at rename time and op_field_spec()
  reads the shipped imbus yaml back through it. One shipped file per
  dictionary, both naming schemes self-contained.
- New exported functions: op_translate_dict_names() (the rename machinery
  extracted from spec_03, extended to rewrite assert expressions and do
  the stamping) and op_write_dict_yaml() (write_yaml + the fold/quote
  post-processors, extracted from their two inline copies -- spec_04 would
  have been a third).

**Findings the restructure itself surfaced (all verified against the live
sources, not inherited):**

- The spreadsheet documents ten fields the WSDL does not serve:
  HH SurveyIndexArea/EDMO/ReasonHaulDisruption, CA
  IndividualAge/LiverWeight/PreservationMethod, LT
  RecordHeader/Reserved1/Reserved2/DatrasSurvey. And it calls CA's Age
  "IndividualAge" where ICES's own field-list service maps Age -> Age.
  ICES-internal divergence, now visible in DATRAS-ices.yaml's details.
- The new asserts fire on real archive errors that are NOT the standard -9
  sentinel and were previously invisible: HL SpeciesCategoryWeight -900
  (2,562 rows) and -100 (1); CA Age -1 (2,322 rows), -5 (1), -95 (1); LT
  LT_Weight -99 (3). Plus the already-known HH HaulDuration negatives (2).
  Registry candidates, not yet filed.
- Validation after restructure: op_validate_spec clean on both yamls;
  op_validate_meta clean on all four tables (the gate); D04 enum findings
  against the archive now zero by construction; D07 findings are exactly
  the known/now-known data errors above.

Earlier the same day, before the restructure: built
data-raw/audit/build_reference_artifact.R (consolidated
DATRAS-reference.xlsx/.duckdb: fields/codes/corrections/ices_reference
sheets) as a possible demo artifact for the ICES Datacenter conversation,
and drafted data-raw/issue-drafts/ices-datacenter-meeting-agenda.md. The
two-yaml split supersedes the artifact's role as the meeting's evidence,
but the script stays -- its corrections table is the mechanical diff of
the two yamls and remains useful.

---

## 2026-09-16 -- archive rebuilt with current-yaml footers; session cache staleness

Re-ran `data-raw/archive/archive_06_consolidate.R` so the four
`.datras/to_https/raw/*.parquet` footers were rewritten from the
post-Policy-B `inst/DATRAS-imbus.yaml` (dict_sha256 in each file's
provenance verified byte-identical to the on-disk yaml), then synced to
the https server. Motivation, found while rendering the IMBUS D2.2
deliverable: the footers still carried the pre-2026-09-15 full icesVocab
enum lists, so `op_enums()` showed e.g. all 32 TS_Tickler codes where the
shipped yaml now restricts `values:` to the 10 archive-observed ones --
a rendered document reading the footers would contradict the yaml it
claims to describe. After the rebuild, 20/20 enum fields spot-checked
match between footer and yaml, and the `op_validate_meta()` gate is
clean on all four tables.

**Session cache serves stale dictionaries silently after a rebuild.**
`.op_kv()` caches parsed footer metadata per (file, key) for the session;
the cache key has no mtime/content component, so an R session that read
a footer before a consolidation keeps returning the old dictionary for
the re-written file at the same path. Debugging was further confused by
the cache keys being dot-prefixed paths (".datras/..."), which `ls()`
hides without `all.names = TRUE` -- a first cache-clear attempt via
`rm(list = ls(envir = cache))` therefore removed nothing, without
complaint. Not fixed; candidate fix is keying on path + mtime (or file
size) so a rebuild invalidates automatically. Quarkus-fresh render
processes are unaffected (each `quarto render` starts a new R session).

Also verified live, while settling a D2.2 footnote: ICES's field-list
service documents `IndividualAge`/`AgeRings` for CA's age field, but that
pair never appears in the live response -- the wire serves `Age`
(`op_datras_field_list()` tiers it `no_evidence`). The D2.2 text was
corrected accordingly.

---

## 2026-09-16 (later) -- one em-dash was dropping the whole LT table

`inst/DATRAS-imbus.yaml` held exactly three non-ASCII bytes -- `e2 80 94`, a
UTF-8 em-dash -- on line 2764, inside CA's *table-level* `details` ("not the
full catch -- a subsample"). LT's block starts 24 lines later, at 2788. In an R
session whose `LC_CTYPE` is `C`, which is what a bare `Rscript` gets on this
machine, `yaml::read_yaml()` warns *"invalid input found on input connection"*
and returns **three tables, not four**. No error, no mention of LT. Under a
UTF-8 locale all four parse, which is why this survived: interactive R and
`quarto render` are UTF-8, so nothing a human watched ever showed it.

The cost was real, not cosmetic. `op_field_spec()` -- the export that exists to
serve obus -- returned 132 rows instead of 190, silently missing LT's 58
columns, and `R/sentinels.R:81` reads the same file, so LT's sentinel policy
vanished with it. Any `Rscript`-driven pipeline step inherited the truncation.

The 2026-09-15 entry above lists this character among the accepted residuals of
the Policy B reconciliation, as "one CA em-dash byte difference". **That
assessment was wrong** -- the character was load-bearing, and "accepted
residual" is precisely the label that stopped anyone looking at it again.

Fixed at source under Policy B: one ASCII `--` in
`data-raw/spec/spec_02_curate_dict.R:980`, then `spec_02` -> `spec_03`. The
intermediate `data-raw/seed/DATRAS-curated-legacy.yaml` and the shipped yaml
each diff against their predecessor in exactly two places, the version date and
that character. The shipped file is now pure ASCII, parses to four tables with
LT's 58 columns under `LC_CTYPE=C`, and `op_field_spec()` returns 190 rows with
no warnings. `op_validate_spec` clean on the regenerated file; suite 45 pass /
0 fail / 6 skip (the known fixture skips).

`DATRAS-ices.yaml` and `DATRAS-known-issues.yaml` were checked the same way and
are pure ASCII. The `checkmark`/`cross` characters in the three spec scripts are
console output only and touch no artifact. The copy of the dictionary sent out
with IMBUS D2.2 on 2026-09-16 carries the old bytes; the file itself is
complete and correct, and D2.2's scope is HH/HL/CA, so nothing in that
deliverable is wrong -- only a C-locale R parse of that copy is short.

**Left open: the footers now disagree with the yaml.** `datras:dict` is stored
as JSON, which `jsonlite` decodes as UTF-8 regardless of locale, so the em-dash
does no harm there and each footer carries only its own table. But
`datras:provenance.dict_sha256` in all four published files is still
`7e31260e...`, the pre-fix dictionary, where the shipped yaml is now
`fa7ca42e...` -- so the drift check that footer exists to support currently
reports drift. It is one character in CA's table-level prose; folding the
rebuild into the next archive consolidation (alongside the deferred
`ICES_ISSUE_REPORT.md` path fix, already waiting on exactly that) is the
proportionate call, rather than materialising 14.4M HL rows and re-syncing the
server for it.

Also corrected the same day: `AGENTS.md`'s header still said version 0.2.0+ and
principle 3 still said "34 R functions" (now 0.3.0 and 53 exported functions
across 9 files); four live citations of the pre-rename
`inst/DATRAS-data-dict.yaml` in `articles/technical-notes.qmd` and three in
`TODO.md`, including two stale line numbers for the `LengthClass` label issue
(now 1910 / 2455) and a reference to the no-longer-shipped legacy yaml. The
one remaining mention, in technical-notes' dated 2026-08-09 note, is accurate
as history and already superseded by the 2026-09-15 note below it.


## 2026-10-05 -- AGENTS.md and TODO.md rewritten to current state

Done from the obus session, at the user's direction: AGENTS.md and TODO.md hold
current state and rules only, which is also this repo's own standing rule (no
discovery narrative outside DEVLOG.md). Earlier versions of AGENTS.md are in git.

What changed beyond removing dates, narratives and counts tied to the archive
before its 2026-10-04 rebuild:
- **Stale claims fixed in AGENTS.md:** `validate_with_datadict()` and
  `validate_against_dict()` never existed (the wrappers are the `op_validate_*`
  functions); obus no longer has `dr_settypes()`, so the "type is not a casting
  instruction" point is now stated generally; the orphaned paragraph about
  `op_datras_field_list()`/`op_datras_rename_crosswalk()` resolving over the full
  Tier 1 set moved to where those functions are listed; the duplicated "why we
  monitor data-dict" passage became one; dangling wiki-links went; the registry's
  scope statement now matches what it holds (schema and vocabulary gaps, and
  systemic submission patterns a reader must know about); the `IndividualAge`
  sentence now says the spreadsheet and the field list agree with each other and
  differ from the WSDL and the archive.
- **TODO.md closed or removed:** the stale server-root files (deleted
  2026-09-11); the withdrawn NS-IBTS 32767 finding; the completed spec_02
  reconciliation; the `dict_sha256` drift (staged footers match `inst/` again);
  the `dr_settypes()` coordination item; the `contract.md` AreaType item (no
  such file exists in opus or obus; CA's `linkable_to_hh` definition carries the
  concern).
- **Registry:** `Distance` added to `datras_field_list_type_divergence` (the
  field list says float; the WSDL and the spreadsheet say int; the archive stores
  INT32). New entry `datras_field_list_fa_descriptions_shifted`: in the live
  field list, FA `StationName` carries `HaulNumber`'s description, `HaulNumber`
  carries `Year`'s, and `Year` carries `SpeciesCodeType`'s.
  `validate_issue_registry_sync.R` passes.
- **The live field list, 2026-10-05:** 349 entries (CA 33, FA 21, HH 71, HL 27,
  LT 22), XML namespace `ices.dk.local/DATRAS`. It documents HH
  `SurveyIndexArea`, `EDMO`, `ReasonHaulDisruption`, CA `IndividualAge` and
  `LiverWeight`, LT `EDMO`, `Reserved1`, `Reserved2`; not CA `PreservationMethod`
  or LT `DatrasSurvey`. Some `FieldName` values carry an embedded line break.

### The previous TODO.md, verbatim (its measurements predate the 2026-10-04 rebuild)

# opus — TODO

**Status:** Tier 1 (HH, HL, CA, LT) curated, validated and published. The
archive at `…/datras/raw/` is self-describing: each parquet carries its own
dictionary in its footer, read by `R/archive.R`'s `op_*` accessors. Forward
work is Tier 2 and imbus coordination.

*This file tracks outstanding work only. Dated development history — what was
done, when, and why — lives in `DEVLOG.md`; settled design lives in `AGENTS.md`.*

---

## Immediate

- [ ] **Two stale files are still served at the server root.** *(Corrected
      twice. 2026-09-02: this item used to end "and obus consumes the older
      one." It does not — `opus::op_archive()` returns `…/datras/raw`.
      **2026-09-09: the correction itself was wrong, and dangerously so.** It
      claimed obus's `dr_con()` whitelist "has no `HL`/`CA`/`LT` entry at
      all" and concluded "delete the four stale files". `obus/R/dr_con.R:32`
      has `DR_TABLES <- c("HH", "HL", "CA", …)`. Root `HL.parquet` and
      `CA.parquet` are **obus's own published record layer**, and deleting
      them destroys 20.4M rows that `dr_con("HL")` and `dr_con("CA")` read.
      Do not run the old recommendation.)*

      Measured live 2026-09-09, root against `raw/`:

      | root file | rows | cols | vs `raw/` | verdict |
      |---|---:|---:|---|---|
      | `HH.parquet` | 150,217 | 70 | raw + `.id` | **obus's, keep** |
      | `HL.parquet` | 14,423,771 | 30 | raw + `.id` | **obus's, keep** |
      | `CA.parquet` | 5,968,027 | 35 | raw + `.id` | **obus's, keep** |
      | `LT.parquet` | 79,451 | 58 | `GearEx` for raw's `GearExceptions`, no `Depth` | stale, delete |
      | `HL_standardised.parquet` | 15,483,270 | 19 | carries `aphia`/`type` | stale, delete |

      So HH, HL and CA at the root are each exactly `raw + .id` — that is
      obus's published contract, and its own `test-published-schema.R`
      asserts it online. The 2026-09-02 note already carved out `HH` on
      exactly those grounds; it simply failed to apply the same reasoning to
      `HL` and `CA`, whose row counts had moved since (HL was 14,400,747
      when that note was written and is 14,423,771 now — it was republished,
      not abandoned).

      Only two files are genuinely orphaned. Neither is produced by any
      current build script and nothing in obus reads either — `DR_TABLES`
      has no `LT` entry, so `dr_con_raw("LT")` reads `raw/LT.parquet`, the
      live one. obus's own TODO carries the same list and the command:

      ```
      ssh einarhj@heima.hafro.is 'rm ~/public_html/datras/{HL_standardised,LT}.parquet'
      ```

      `CPUEL.parquet` at the root is **not** in this list — it is ICES's own
      product, mirrored deliberately, and both obus's article and
      datrasdoodle2's Appendix A read it.

      The live problem is what a **reader** gets by guessing the obvious URL
      for those two: a superseded file with older names, silently. That is
      the decision `datrasdoodle2`'s Ch 3 ("Getting data") is blocked on —
      the chapter is gated on this, not on writing. Delete the two, or move
      them under a dated path, or document them as deliberate; any of the
      three unblocks the chapter.

- [ ] **One test file, fifty exports.** `tests/testthat/test_validation.R`
      is the whole suite, against obus's 10 files and 209 tests. opus is
      the spec authority for obus's builds *and* for every "what this field
      is supposed to mean" sentence in `datrasdoodle2`, so a regression in
      the dictionary, the enum tables or the registry propagates silently
      into both and nothing fails. Assessed 2026-09-02 as the largest
      structural fragility in the three-repo stack — and the least visible,
      because opus is the part that currently feels most finished.

      Cheapest first slice, if a full suite is too much at once: assert the
      registry and dictionary *load* and satisfy their own schema, that
      every `known_violations` id is unique, and that the accessors return
      the documented shapes. `data-raw/validate_issue_registry_sync.R`
      already does some of this outside the test suite — moving it inside
      `R CMD check` costs little and catches the loudest failures.

      **Progress 2026-09-09.** The suite now asserts values rather than
      shapes, and 41 assertions execute where 8 did. What it still does not
      have is a fixture, and that is parked on a real question rather than on
      effort — see the next item.

- [ ] **Six tests still skip for want of a fixture, and the fix needs a
      decision first: is this suite proving the wrappers work, or that the
      archive conforms?** Parked 2026-09-09, deliberately.

      **What it cost so far, measured not supposed.** `test_validation.R`
      opens with `hh_path <- system.file("HH.parquet", package = "opus")`,
      which returns `""`, so six tests carry
      `skip_if_not(file.exists(hh_path))` and skip. That is not an oversight:
      `a382b2c` (2026-07-31) added `inst/{HH,HL,CA,LT}.parquet` via Git LFS
      and `57b34c0` (2026-08-18) deleted them for sound reasons — they had
      drifted from real renames (CA `IndividualAge`/`Age`, LT
      `GearEx`/`GearExceptions`) and the resampling script had never been
      run. What that commit did not do was update the six dependent tests.

      Three defects were sitting behind those skips, all found 2026-09-09:
      `op_validate_full()` could never run at all (`cli_bin` passed
      positionally into `op_validate_spec()`'s `json`);
      `op_validation_problems()` returned 0 rows against a 20-problem report;
      and `op_inspect_parquet()`'s test asserts a `result$output` field the
      function does not return. The first two are fixed. **The third is
      **fixed 2026-09-09**, independently of everything below: it now asserts
      the contract the function's own `@return` already documented (`valid`,
      `columns` with name/type/parquet_type, `raw_output`, `command`). The
      function and its roxygen were both right all along; the assertion
      predated data-dict v0.0.3, when `types parquet` gave way to
      `describe --json`. It still skips, so the eight assertions were
      verified by hand against the staged HH.

      **The three candidate fixtures, and what each actually buys.**

      | option | runs where | ships | can go stale |
      |---|---|---|---|
      | `inst/HH.parquet` (331 rows, 40.8 KB) | anywhere | 41 KB | yes — this is what bit `57b34c0` |
      | point tests at `.datras/` | this machine only | nothing | no |
      | synthetic, generated from `op_field_spec("HH")` | anywhere | nothing | no |

      `.datras/` is both gitignored and Rbuildignored, so option 2 restores
      today's skip on any fresh clone. Note there is no CI in this repo, so
      the machine option 1 exists for does not currently exist.

      Option 3 was measured and works: 69 columns, 1 row, 11.5 KB in a
      tempfile, and it produces results identical to the real 331-row
      subset — `op_validate_meta()` TRUE, `op_inspect_parquet()` 69 columns,
      `op_validate_full()` TRUE/TRUE/FALSE. It must be generated *from* the
      dictionary, never from a hand-written column list, or the test becomes
      a second source of truth for DATRAS field names. (Generating data to
      *satisfy* a declared `type` is legitimate; casting real data *from*
      one is the thing Working Principle 1 forbids.)

      **Why this is parked rather than done: half of it is a tautology.**

      - Synthetic fixture + "does this function run and return its
        documented shape" is **not** circular. It is plumbing, and it would
        have caught all three defects above, none of which involved data
        content.
      - Synthetic fixture + `expect_true(meta_valid)` **is** circular. A
        file built from the dictionary, checked against the dictionary,
        always passes. That assertion looks like conformance evidence and is
        not — which matters, because the current suite carries exactly that
        assertion and it was previously described here as the guard against
        fixture drift. On synthetic data it guards nothing.

      So the two purposes want different fixtures, and conflating them is
      what produced the original mess: `57b34c0` removed the real data and
      left behind assertions only real data could satisfy. The likely answer
      is both — a synthetic fixture for the plumbing, running everywhere,
      and a separate conformance test against `.datras/` that skips honestly
      elsewhere — but that is a decision about what this suite is for, not a
      task, so it waits for a human.

      **The conformance half is answered by the next item, and it is not a
      fixture at all.** A fixture is frozen by construction, so no fixture
      can ever test the dictionary; only data the dictionary has not seen
      can, and that arrives on every archive rebuild. So this item is only
      ever about plumbing, which shrinks it considerably.

- [ ] **The archive build validates the dictionary but never validates the
      data against it — so nothing checks the spec on the one input that can
      falsify it: new data.** Found 2026-09-09, from the question "on the
      tautology, is the real test not e.g. new data?", which is the right
      question and reframes the fixture item above.

      **What runs today.** Spec-level validation is wired in:
      `spec_02_curate_dict.R:1283` and `spec_03_translate_new_names.R:303`
      call `op_validate_spec()`, and `archive_06_metadata.R` notes that
      `export-spec` runs the same pass with the same `S##` diagnostics, so a
      dictionary that would not validate never reaches a file. That part is
      sound.

      **What does not run.** `op_validate_meta()` and `op_validate_data()` —
      the two that compare *data* against the dictionary — are invoked
      nowhere in the pipeline. `archive_06_consolidate.R:143` only prints a
      suggestion:

      ```r
      message("Verify with: opus::op_validate_meta('", OUT_DIR, "/HH.parquet', 'HH')")
      ```

      So every build asks the operator to check by hand and records nothing
      about whether they did. Measured 2026-09-09 on the staged HH:
      `meta_valid` TRUE, `data_valid` FALSE on 9 errors (8 x D01, a null in a
      `required` field; 1 x D04, a value outside an allowed set). Every one
      is a known ICES-side defect. The point is not that they exist — it is
      that a tenth would appear in silence.

      **Two things new data falsifies, needing different treatment.**

      1. *Hard constraints* — the D01/D04 codes. Mechanical, already
         implemented, simply never invoked on new data.
      2. *The measured prose* — the dictionary's `details` fields carry hard
         counts about the archive they describe. 614 lines contain a 3+ digit
         number, e.g. "1,894,960 rows", and `ThermoCline`'s breakdown is
         precise down to its 3 lower-case `y`s. Each is a claim a rebuild can
         silently falsify. This is the existing "re-verify the field prose"
         item, and it is the harder half: automating it means *generating*
         those statistics rather than writing them.

      **The shape of the fix is a ratchet, not a check.** An
      `archive_07_validate.R` after consolidate, over all four tables:

      ```r
      for (tbl in OP_TABLES) {
        f <- file.path(OUT_DIR, paste0(tbl, ".parquet"))
        m <- op_validate_meta(f, tbl)
        d <- op_validate_data(f, tbl)
        # per-code counts, not just the verdict -- the verdict is FALSE either way
        codes <- table(op_validation_problems(d)$code)
        ...
      }
      # write logs/validation_<built_utc>.json, then DIFF the previous one
      ```

      The diff is the whole value: "9 errors, same codes as last build" is a
      pass; "HH gained a D01 on `BottomDepth`" is a finding. Note
      `op_validation_problems()` only became usable for this on 2026-09-09 —
      before that it returned 0 rows against a report holding 20.

      **It should reach the provenance block too.** The footer records
      `dict_sha256`, `built_utc`, `opus_version`, `opus_git_sha`, `writer`
      and `pipeline`, so a published file says which dictionary it matched
      but not whether it *conformed*. A `validate-data` verdict there makes
      each build self-reporting, and is the missing half of the metadata work
      recorded at the end of this file.

      **Two honest limits.** The diff fires only when the archive is
      rebuilt, so it is exactly as frequent as downloads are — the newest log
      is `logs/download_2026-08-26_195940.log`. And it reports that a number
      moved, never whether the data or the spec is the thing that is wrong;
      that judgement is what the known-issues registry exists to record.

- [ ] **`archive_06_consolidate.R` still materialises the whole table in
      memory** (`arrow::open_dataset(part_dir) |> collect()`, 14.4M rows for
      HL) purely to write it out again. DuckDB's `COPY (SELECT * FROM
      read_parquet(...)) TO ... (FORMAT parquet, KV_METADATA {...})` would
      stream it and embed the metadata in the same statement. Not taken when the
      metadata work landed because DuckDB drops `DateofCalculation`'s DATE
      logical type, which nanoparquet preserves — so this needs either a fix for
      that or a deliberate trade. Worth revisiting on its own merits.

## Type contract — settled; residual is obus-side

- [ ] **Tell obus that `type` is not a casting instruction.** This was recorded
      here as an open decision for opus ("which type system is authoritative?").
      It is not one: data-dict already answers it, and opus already behaves
      correctly. Checked 2026-08-29, three independent ways:

      1. **The format says so.** `site/spec.md`: *"Types capture data types at a
         level that makes sense for analysis, which is typically coarser than
         the logical types of the underlying data"*, and `type` "should match
         (**approximately**) the underlying data type". The implementation
         enforces exactly that — `parquet_element_type()` collapses INT32,
         INT64, FLOAT and DOUBLE all to `number`, the measure qualifier
         (`(quantity)`/`(ordinal)`/`(id)`) is never read from a file because it
         is a semantic claim, and `validate_meta.rs` asserts
         `types_compatible("number(quantity)", "number")`. Which is why
         `op_validate_meta()` is clean on all four tables: the archive has been
         conformant throughout.
      2. **ICES sends integers.** All 31 fields where the YAML says
         `number(quantity)` and the archive stores integer are declared `int` by
         the WSDL, and a full scan of `.datras/xml/` — every one of the 29
         distinct tags, all 3,892 files, 19.8 GB — found **0 decimal values in
         100,280,647**. The archive's INT32 storage loses nothing.
      3. **opus never casts from the curated type.** `op_cast_wsdl_types()`
         casts from WSDL physical types; `op_cast_to_spec()` filters to
         `type %in% c("date","datetime")` and touches nothing else — the one
         semantic type the wire cannot express. There is no second type system
         in this package's conversion path.

      The one place a curated type is used as a casting rule is obus's
      `dr_settypes()` (`key_dbl <- ...type == "number(quantity)"` →
      `as.numeric()`), which turns a deliberately-coarse analysis label into a
      precise storage instruction. That is the whole of the divergence obus
      reported, and the fix belongs there: cast from the `r_type` /
      `parquet_type` now carried in each parquet footer, or from the WSDL, not
      from `type`.

      **opus's action is coordination only** — pass this on rather than change
      anything here. Recorded in `AGENTS.md` under Key Facts.

## ICES-side reporting and the known-issues registry

- [ ] **File the `-9` overloading with ICES** — a new `systemic`
      `known_violations` entry plus an `articles/issues.qmd` section for the
      `IMBUS_FISHMAP#29` batch. Worked example: `Tickler` (a documented real
      code, 78% of HH rows) against `Turbidity` (never recorded, 99.6%),
      indistinguishable by value or by frequency and separable only by
      consulting a vocabulary.

- [ ] **File the inconsistent encoding of absent values** — registry entry
      `absent_value_encoding_inconsistency` (added 2026-08-29), for the same
      `IMBUS_FISHMAP#29` batch as the `-9` overloading above. HH/CA/HL always
      use the documented `-9`; LT also returns an empty XML element for the
      same meaning, and `GearEx` uses both inside LT (19,296 empty vs 26,856
      `-9`). Nothing in ICES's documentation says which to expect where.

- [ ] **The CSV download route is paused — revisit only if ICES catches up.**
      `DATRASDownloadAPI.aspx` is dramatically faster (all of NS-IBTS in 86s
      against hours by XML, ~128x smaller on the wire for CA) and
      `data-raw/archive_02b_download_csv.R` is written and verified — on DWS the
      CSV-derived and XML-derived partitions matched exactly, 72 x 69, same
      names, order, classes and values. It is paused anyway, and not because it
      fails: **the endpoint is in flux and on the evidence is a step backwards
      from the ASMX service.** Its HH export is malformed (#63); it names one
      concept four ways where the XML is consistent (#64); it serves no LT or FL
      and misses CODS-Q4; it ships no metadata at all; its type source is wrong
      about `Year`/`SpecCode` and silent about eight of its own columns; and it
      reports failure as HTTP 200. Building a second archive on that buys
      download speed at the cost of correctness that already holds. The archive
      stays XML-derived. Revisit when #63 and #64 close and LT is served.

- [ ] **Track the two filed icesDatras issues** —
      [#63](https://github.com/ices-tools-prod/icesDatras/issues/63) (HH CSV has
      a 72-field header over 70-field rows, so `DateofCalculation` is lost and
      its values surface under `EDOM`) and
      [#64](https://github.com/ices-tools-prod/icesDatras/issues/64) (`AphiaID`
      and the WoRMS name are called four different things across HL and CA, and
      `getDatrasFieldList()` covers none of them). Both were found while
      evaluating `DATRASDownloadAPI.aspx` as a faster ingest route; source text
      and evidence in `data-raw/issue-drafts/`. #63 has a verified local
      workaround (`icesDatras-hh-workaround.R`) that `archive_02b` already uses,
      so opus is unblocked either way — this is watch-and-close, not a
      dependency.

- [ ] **Two smaller ICES-side items**, both handled locally for now by
      `op_wsdl_type_overrides()`: `Valid_Aphia` declared `string` while holding
      numeric AphiaIDs, and `DateofCalculation` declared `string` by LT's
      operation but `int` by HH/HL/CA. The latter is distinct from the existing
      `dateofcalculation_cross_product_inconsistency` entry, which is about
      *values* disagreeing between products, not types.

- [x] **WITHDRAWN — NS-IBTS 2022 Q1 HL's 32767 rows is a coincidence, not a
      truncation. Do not report this to ICES.** obus investigated and resolved
      it 2026-08-31 (see `obus/TODO.md`); independently re-verified here
      2026-09-02 while writing `datrasdoodle2`'s HH chapter.

      **The row count is exactly what the haul count predicts.** NS-IBTS Q1
      2022 ran **249 hauls**, against 325–387 in every other year 2014–2026 —
      a real drop in survey effort, concentrated in two countries (DE 67 → 10,
      GB-SCT 61 → 15 between 2021 and 2022). Rows per haul is **131.6**, sitting
      mid-range against neighbouring years (117.2–145.2). A truncated file would
      leave HH untouched and rows-per-haul anomalously low; neither holds.

      **The original reasoning contains a base-rate error worth remembering.**
      "It is the only one of 971 survey/year/quarter groups sitting on exactly
      that value" is not evidence — nearly every specific row count is hit at
      most once, so uniqueness at a value carries no information. The question
      that settles it is whether the count is anomalous *given the haul count*,
      and it is not.

      Original text kept for the record: both the live ICES XML response and the
      archive return that identical count, while neighbouring quarters run
      44k–52k (2021 Q1: 51,151; 2023 Q1: 45,752); 115 groups exceed it (max
      54,712), so there is no global cap.

      Filing this would have sent ICES a defect report for ordinary reduced
      survey effort.

- [ ] **Amend the filed `dateofcalculation_cross_product_inconsistency`
      entry: a second product pair, HH vs CPUEL — and it is the stronger
      evidence.** The entry currently rests on HH vs LT (30,364 hauls on both
      sides, 63.21% disagreeing). The same behaviour reproduces against a
      third product, measured 2026-09-02 on the published `HH` and the CPUEL
      snapshot at `…/datras/CPUEL.parquet` (11,774,468 rows, 8 surveys):

      **49,275 hauls carry a `DateofCalculation` on both sides; 22,538
      (45.74%) disagree.** CPUEL is the later side in 17,678 and HH in 4,860,
      so it runs both directions here too. Median gap when disagreeing 1,036
      days; max 2,539 days (~7 years) — the same order as the LT-side max.
      CPUEL is internally consistent: all 60,542 distinct `.id` values carry
      exactly one date. (The only multi-date group is the null-`.id` bucket —
      1,059,736 rows, 9.0% of CPUEL, carrying no haul key at all. Separate
      issue, noted here only so the 60,542 is not misread.)

      Per survey, share of shared hauls disagreeing: ROCKALL 364/364
      (100%), SWC-IBTS 2,327/2,327 (100%), IE-IGFS 93.4%, SCOROC 87.1%,
      EVHOE 73.3%, NS-IBTS 44.3%, BITS 25.2%, SCOWCGFS 14.2%.

      **Why this pair is worth adding rather than merely corroborating.** The
      LT evidence establishes that the dates differ. The CPUEL pair
      establishes that the difference *carries no information about the
      data*: ROCKALL and SWC-IBTS both disagree on 100% of hauls, with CPUEL
      roughly three years later in each case, and their catch data agree
      **99.6%** and **0.4%** respectively. Same date signature, opposite
      outcome. So `DateofCalculation` cannot be used to rank two products by
      freshness — which is the use a reader will most naturally reach for.

      Not a download artifact on our side: ICES's exchange copy of SWC-IBTS
      reports 2016-06-08, and a full re-download on 2026-08-26
      (`logs/download_2026-08-26_195940.log`, 188 SWC-IBTS requests)
      returned the same date, on an archive whose newest calculation
      anywhere is 2026-08-24.

      **Caveat, and it matters for filing:** CPUEL is Tier 2 and opus has
      not curated it — its field names are the older style and were taken
      as-is, and the join uses CPUEL's own `.id` column. Not verified
      against ICES's production code. Safe as `extent` evidence for a
      behaviour already filed; *not* safe as a standalone claim about
      CPUEL's correctness.

      Drafted amendment (needs a human to approve touching an entry already
      filed as Issue 13):

      - `table:` → `HH, LT, CPUEL`
      - `extent:` append — *"The same behaviour reproduces against CPUEL
        (Tier 2, uncurated): of 49,275 hauls carrying a date in both HH and
        CPUEL, 22,538 (45.74%) disagree; CPUEL later in 17,678, HH later in
        4,860; median gap when disagreeing 1,036 days, max 2,539. Two
        surveys disagree on every shared haul (ROCKALL 364/364, SWC-IBTS
        2,327/2,327). Verified 2026-09-02."*
      - `implication:` append — *"The CPUEL pair additionally shows the gap
        is not a freshness ordering: ROCKALL and SWC-IBTS share the same
        100%-disagreement signature, with CPUEL ~3 years later in both
        cases, yet their catch data agree 99.6% and 0.4% respectively."*

      Found via `datrasdoodle2`'s CPUEL appendix, which had read the same
      dates as a staleness ordering and concluded a fresh download would
      close the SWC-IBTS gap. It does not; the appendix has been corrected.

- [ ] **Candidate registry entry: `HaulDuration` violates its own declared
      range in published data.** `inst/DATRAS-imbus.yaml` declares HH
      `HaulDuration` as `constraints: [required]` with `range_min: 1`,
      `range_max: 120` (minutes). Measured on the published archive
      2026-09-02, over 150,217 HH rows: **219 rows below 1** (including two
      negatives, −514 and −238 minutes, both Can-Mar 2017), **178 above 120**
      (max 1470), and **51 NULL** despite `required`.

      The sub-1 tail is mostly self-declaring — the two negatives and 18 of
      the zeros are already `HaulValidity == "I"`, and the remaining 199
      zeros are all `HaulValidity == "N"` ("No oxygen", BITS), i.e. hauls
      that were never fished. Those are arguably correct as submitted.

      **The upper tail is not.** 167 of the 178 over-120 hauls are flagged
      `HaulValidity == "V"`: NL-BSAS 156, BITS 4, DWS 3, NS-IDPS 3, EVHOE 1.
      So one survey routinely submits, and marks valid, durations the format
      says are out of range. Either the 1–120 bound is wrong (NL-BSAS
      genuinely tows longer than the format anticipates) or the values are,
      and nothing in the data settles which — it needs someone who knows the
      survey. Worth a targeted check before it becomes either a registry
      entry or a dictionary correction.

      Distinct from the existing "re-verify the field prose" item below:
      that is about stale `details` statistics, this is a declared
      *constraint* contradicted by the data it describes. Found while
      writing `datrasdoodle2`'s HH chapter.

- [ ] **Candidate registry entry: `StationName` is a `required` `primary_key`
      component that is NULL on 4.59% of HH.** Declared
      `constraints: [primary_key, unique, required]`; measured 2026-09-02,
      **6,899 of 150,217 HH rows have no `StationName`** — BTS 4,048,
      NS-IBTS 1,543, BITS 979, SP-NORTH 325, NSSS 4. A required primary-key
      component with nulls is an internal contradiction in the dictionary's
      own terms, so one of the two sides is wrong.

      Note the field is documented as *"Station number. National coding
      system, not defined by ICES"* — which is a reason to doubt the
      `required`/`primary_key` claim rather than the data. Nothing downstream
      is blocked (obus's `dr_add_id()` skips NA fields when building `.id`,
      and `.id` is still exactly unique over all 150,217 hauls, verified), so
      this is a spec-accuracy question, not an outage. Found the same way.

- [ ] **Candidate registry entry: HL's taxonomic scope expands over time, so
      an absent row is not evidence of absence for non-fish taxa.** Found
      while writing `datrasdoodle2`'s HL chapter, measured on NS-IBTS Q1
      (321,750 `HL_summary` rows, all of which resolve against the species
      lookup — zero unmatched aphia).

      Distinct taxa reported per decade, split by group:

      | decade | fish | arthropods | molluscs | echinoderms | other | total |
      |---|---:|---:|---:|---:|---:|---:|
      | 1960s | 97 | 0 | 0 | 0 | 0 | 97 |
      | 1970s | 150 | 0 | 0 | 0 | 1 | 151 |
      | 1980s | 145 | 1 | 2 | 0 | 1 | 149 |
      | 1990s | 164 | 6 | 9 | 0 | 1 | 180 |
      | 2000s | 168 | 15 | 32 | 0 | 0 | 215 |
      | 2010s | 181 | 65 | 56 | **37** | 27 | 366 |
      | 2020s | 163 | 60 | 70 | 14 | 47 | 354 |

      Fish grow 1.4x from an already-broad base (93 taxa/year in 1984 to 126
      in 2026, Spearman +0.90 — real, but gradual). Everything else starts at
      nothing: molluscs 0 -> 70, arthropods 0 -> 65, and **no echinoderm is
      recorded anywhere in the series before 2011**, after which 37 taxa
      appear at once. NS-IBTS is a groundfish survey; the invertebrates were
      in the net all along and only became reportable later.

      **Why this belongs in the registry rather than in a consumer's head.**
      The standard operation on this table is to complete haul x species and
      set the missing combinations to zero — which is *required* for an
      unbiased CPUE (dropping the absences inflates the mean by exactly
      `1 / occupancy`). But applied across a period when a taxon was not
      being recorded, that same step manufactures confident zeros, and it
      manufactures them at the start of the series, which is the shape of a
      textbook colonisation curve. Worked example: *Alloteuthis subulata*
      goes from 0 of 2,877 hauls in the 1980s to 41.6% in the 2010s, which
      is uninterpretable as ecology because cephalopod reporting went from 2
      taxa to 40 over the same window.

      Note the asymmetry, which is what makes the entry actionable rather
      than merely discouraging: rising reporting effort can fabricate an
      apparent increase but **cannot** fabricate a decline. So declines are
      safe to read and increases are not, and the guidance can say exactly
      that.

      Suggested shape: `systemic` scope, field/table-level note on HL (and CA,
      which is presumably the same story — **not checked**), with the
      per-decade taxa counts as evidence and an explicit "safe for fish;
      suspect for molluscs and arthropods before ~2000; meaningless for
      echinoderms before 2011" for NS-IBTS. **Per-survey generality is not
      established** — only NS-IBTS Q1 was measured, and the onset year will
      differ by survey.

- [ ] **Candidate registry entry: CA `Age` carries out-of-range values and a
      sentinel sitting on its own range ceiling.** `Age` is declared
      `number(quantity)` with `range_min: 0`, `range_max: 99`, and the sentinel
      policy for it is `strip` ("no documented code for this sentinel").
      Measured on the published archive 2026-09-02 over 5,968,027 CA rows
      (3,918,845 with an age):

      - **2,324 rows are below the declared floor** — `-1` on 2,322, plus a
        single `-5` and a single `-95`. Only `-9` is stripped, so these
        survive. They will drag down any unguarded `mean(Age)`.
      - **54 rows are aged exactly 99**, which is the declared *maximum* and
        therefore legal by the spec and stripped by nothing. The real tail
        thins smoothly and stops at 57; a gap from 57 to 99 followed by a
        spike precisely at the range ceiling is the signature of a sentinel
        that `range_max: 99` has accidentally legitimised.

      Worth deciding whether `range_max` should be lowered to something
      biologically defensible (the observed real maximum is 57) so that 99
      becomes a detectable violation, or whether 99 should join the sentinel
      list for this field. Either way the sub-zero values are a
      straightforward unstripped-sentinel violation. Found while writing
      `datrasdoodle2`'s CA chapter.

      Note in passing that `AgePlusGroup`'s `keep` policy is **correct and
      should not be touched** — `-9` there is the documented real answer "no
      plus group" (5,963,393 rows, against 4,634 `"+"`), and the registry's
      own reason field says so. This was checked before being written up as a
      leak; it is not one.

- [ ] **Candidate registry entry: implausible waterbird records in DYFS.**
      Four `Mergellus albellus` (smew, a freshwater diving duck) and one
      `Calidris bairdii` (Baird's sandpiper, a Nearctic vagrant wader) in
      `HL_summary`, all DYFS, 2021-2023. **One 2021 haul records
      `n_totalnumber = 320` smew.** Three hundred and twenty diving ducks in
      one beam-trawl tow is not a bycatch event. None of the five records
      carries a weight, so nothing internal settles whether the number, the
      species code, or the record itself is wrong.

      DYFS is shallow coastal beam trawl, so a waterbird is at least
      physically possible there — the seal and porpoise records elsewhere in
      the archive (one each) look like genuine, if grim, bycatch. It is the
      *count* that fails here, which is the point worth recording: a taxon
      plausibility rule keyed only on "is this marine?" passes all five of
      these, and would also wrongly flag the 1,900-odd legitimate algae
      records (`Ulva` 945, `Rhodophyta` 775). A usable check has to combine
      taxon, gear, place and **number**.

      Historical note: `datrasdoodle` recorded mosquitoes (`Culex`) in NS-IBTS
      in 2018. There is no `Insecta` anywhere in the archive today, so that
      one has been resolved upstream at some point — evidence this class of
      record does get cleaned, and worth reporting rather than working around.

- [ ] **No accessor for the registry's `known_violations` section.**
      `R/sentinels.R` reads the `sentinels:` half (`op_sentinels()`,
      `op_sentinel_policy()`, `op_sentinel_audit()`), and `op_known_issues()`
      returns the per-table slice embedded in each parquet footer — but nothing
      reads `known_violations` from the shipped YAML directly. That is the gap
      for any consumer working outside the archive: a `flag_known_issues()`-style
      feature, or validating a submission before it reaches ICES.

## Dictionary curation

- [ ] **Residual 13 D01 columns after the required-vs-strip decision are true
      nulls in `required` fields, not the collision.** Enumerated 2026-09-15
      against the regenerated dictionary (no residual D01 column carries a
      strip policy): `StationName` in all four tables (already a candidate
      registry entry — required primary-key component, null on 4.59% of HH),
      HH `HaulDuration` (51 nulls; covered by the HaulDuration range
      candidate), CA `HaulNumber` (the known 305,276 unlinkable rows), CA
      `LengthClass`/`NumberAtLength` (the 377,784-row block from the
      2026-09-12 findings). Genuinely new and worth a targeted check: HH
      `ShootLatitude`/`ShootLongitude` (required but null — check against
      `DataType`; the parent-survey pattern made `HaulLatitude` 33.6% null
      under C), HL `SpeciesCategory`, and LT `LTREF`/`PARAM`. Each is either
      a registry candidate or a constraint that should soften to `todo`;
      none is mechanical.

- [x] **DONE 2026-09-15 — `spec_02_curate_dict.R` reconciled with the
      hand-maintained YAML and the dictionaries regenerated under Policy B.**
      All three batches landed: retypes (Quarter/Month → number(ordinal),
      DateofCalculation → date), the ~100-figure statistics refresh, and the
      13 forced `required` constraints — the last DECIDED against (the
      required-vs-strip collision: the dictionary describes the published
      archive, where those columns are null-heavy, so they carry a `todo`
      recording ICES's Mandatory claim, not `required`; D01 findings dropped
      26 → 13). The shipped YAMLs are generator output again; the Policy B
      comment blocks are gone (removed by the regenerating write_yaml, as
      designed). Accepted residuals, all documented in DEVLOG: Quarter's
      details name CatIdentifier in both files, ranges render block-style,
      citation paths now point at the post-reorg layout, two values maps
      re-sorted, one CA em-dash byte difference. Full history in DEVLOG.md
      (2026-09-15 entries). Original item below for the record.

      The script runs again (2026-09-15, legacy
      parquet dependency replaced by `op_rename(to = "legacy")` over the
      published archive), but its baked-in corrections predate the 2026-08-29
      hand pass and silently revert it: the `Quarter`/`Month` retypes to
      `number(ordinal)`, `DateofCalculation` as `date`, archive statistics
      refreshed against the 150,217-row build, and 13 hand-added `required`
      constraints (95 diff hunks total when re-run 2026-09-15; the regenerated
      YAMLs were discarded). **Progress 2026-09-15: the retype batch is
      ported** — `Quarter`/`Month` → `number(ordinal)` and
      `DateofCalculation` → `date` now regenerate exactly (verified by
      field-level comparison against HEAD: every type/range/values identical;
      Month's details identical; Quarter's main-YAML details differ only in
      naming `CatIdentifier` instead of `SpeciesCategory`, accepted as
      consistent with the pure-rename invariant — spec_03 carries details
      verbatim and legacy names in prose are already conventional). Two
      cosmetic acceptances: ranges render block-style (`- 1` / `- 4`) rather
      than the hand-written `[1, 4]` flow style, matching every other range
      in the generated file; the legacy YAML's shorter "mirroring…" retype
      text is superseded by the fuller main-YAML wording in both files.
      **Progress 2026-09-15 (evening): the statistics batch is ported** —
      all refreshed field-level details (~55 fields, including the LT-only
      litter fields), the four table-level details tails, and the HL/CA
      `definitions` expressions now regenerate exactly; verified by
      key-by-key `identical()` comparison of regenerated main vs HEAD, with
      only accepted residuals remaining (Quarter's CatIdentifier naming, a
      CA em-dash byte artifact, citation paths, values-map sort order, and
      the 13 `constraints`/`todo` fields). One spec_03 bug fixed en route
      (`translate_definition_expr()` subscripted a named vector directly,
      erroring on multi-word exprs like `HaulNo IS NOT NULL`). The legacy
      YAML's stale 145,958-era statistics are superseded by the refreshed
      numbers in both files (the 2026-08-29 hand refresh had been applied
      to the main YAML only). **Remaining batch — deferred by decision
      2026-09-15:** the 13 hand-added `required` constraints are left as
      the known residual while the required-vs-strip question (ICES
      Mandatory vs observed null rates; the same collision as the 26 D01
      validate-data findings) gets its own decision. **UPDATE (later the
      same day): decided AGAINST `required`** — the dictionary describes the
      published archive, where those columns are null-heavy, so they carry a
      `todo`; the hand edit was not ported. **Policy B (2026-09-15): the generator is the
      source of truth** — YAML changes arrive only via regeneration, and the
      hand edits since 2026-08-29 are porting debt, recorded as a comment
      block atop both shipped YAMLs (a regenerating `yaml::write_yaml()`
      drops comments, so the block disappears exactly when the debt is
      paid). Port each deliberate hand edit into the generator's corrections,
      re-running until `git diff inst/` shows only the date plus intended
      changes — including the script-path citations, which stay stale in the
      shipped YAML until then (the direct sed fix was considered and
      reverted the same day, as a Policy B violation). Until then, `spec_02`
      output must not be shipped blindly.

- [ ] **Re-verify the field prose against the archive whenever it is rebuilt.**
      All ~100 statistics in the field `details` were recomputed on 2026-08-29
      after being found stale against an older, smaller archive; they now
      distinguish the submitted view (`-9` present) from the published one
      (stripped to null). They will drift again on the next rebuild. The audit
      that catches it: check every `A/B rows (P%)` figure for internal
      consistency, and every denominator against the real row counts.
      `articles/archive.qmd` carries captured outputs from the same archive
      (row counts, coverage, the CA worked example) and drifts with it.

- [ ] **`LengthClass`'s `label` says `(cm)`, and the field is mm about half the
      time.** Both copies -- HL `inst/DATRAS-imbus.yaml:1910` and CA
      `:2455` -- carry `label: Length Class (cm)`, which contradicts the
      `description` and `details` sitting directly above it: the unit varies by
      the sibling `LengthCode` (`.`/`0` are mm, `1`/`2`/`5` are cm). Measured on
      the published archive 2026-09-02: **HL 39.65% mm / 57.73% cm** (2.62%
      sentinel or missing), **CA 48.23% mm / 51.77% cm**. So the label is wrong
      for roughly half the rows in each table, and it is not inert -- `label`
      lands in the archive catalog (`R/archive.R:145`) and is the fallback
      column comment when a `description` is absent (`:397`). Only these two
      labels and `Total Litter Weight (kg)` assert a unit at all; the fix is
      probably to drop the parenthetical rather than to add a conditional the
      label field cannot express. Found while obus was building its
      length-weight cascade, which has to know the unit and the bin geometry to
      predict weight at all.

      The `description` itself is correct and needs no change: *"Lower length
      boundary of the Length class. In cm or mm depending on the LngtCode. E.g.
      10-11 cm=10"*, verbatim from ICES. Worth recording that this is the one
      place the lower-boundary semantics is written down for downstream
      consumers -- obus had been predicting weight from the bin's lower bound,
      which under-estimates by 5.1% at 30 cm with 1 cm bins, until this was
      checked against the dictionary.

- [ ] **`contract.md` §4's AreaType guard cannot be authored as written.** It
      says to filter CA to `AreaType == "H"` before joining to HH, but AreaType
      is ICES `TS_AreaType` (`'0'` statistical rectangles, `'2'` NS roundfish
      areas, `'13'` ICES divisions …) and has **no `'H'` code** — the filter
      would match zero rows. The underlying concern is real (CA rows attributed
      to an area rather than a haul are a coarser grain than HH), and CA's
      `linkable_to_hh` definition now names that set correctly. Decide whether
      §4 gets rewritten against the real code set, or retired.

- [ ] **Eleven citations of the dead path `data-raw/ICES_ISSUE_REPORT.md`
      remain in shipped files.** That document became `articles/issues.qmd` on
      2026-08-18; the "Issue N" numbering carried over, so only the path is
      wrong. Nine are in `inst/DATRAS-known-issues.yaml` and one in
      `inst/DATRAS-imbus.yaml` (plus one in the unshipped pipeline intermediate
      `data-raw/seed/DATRAS-curated-legacy.yaml`).
      AGENTS.md's was fixed on 2026-08-29; these were deliberately left, because
      the known-issues file is embedded in the published parquet footers and
      propagating the fix means rebuilding and re-uploading the archive. Worth
      folding into the next rebuild rather than doing on its own.

      **A second item now waits on the same rebuild (2026-09-16).** The
      em-dash fix in CA's table-level details changed the dictionary, so
      `datras:provenance.dict_sha256` in all four published files still reads
      `7e31260e...` where `inst/DATRAS-imbus.yaml` is now `fa7ca42e...` -- the
      drift check those footers exist to support currently reports drift. The
      content difference is one character of prose, and `datras:dict` is JSON,
      which parses as UTF-8 regardless of locale, so nothing downstream reads
      wrong; only the sha is stale.

## imbus / ICES liaison (WP2 handoff)

- [ ] Post opus's confirmed issues (17, in `articles/issues.qmd`) to ICES's own
      tracker, `ices-tools-dev/IMBUS_FISHMAP#29`. The venue question is settled
      (see `DEVLOG.md`), but posting needs explicit go-ahead each time — it is a
      public ICES-side ticket, not opus's own repo — and the format (one comment
      per issue vs. a consolidated summary) is still an open choice.
- [ ] Clarify opus's role vs. imbus's data governance work.
- [ ] Establish a timeline for the ICES feedback loop (e.g. HaulValidity vocab
      completion).

## QC workflow

- [ ] **Consolidate the four metadata sources into one queryable store.**
      Idea (2026-09-15): a single `datras_sources.duckdb` bundling the
      icesVocab codes snapshot, the field-description spreadsheet snapshot,
      WSDL operation types, and getDatrasFieldList, each with snapshot-date
      provenance — replacing the piecemeal `.datras/ices-schemas/` caches and
      giving spec_02 and the `audit/` scripts one place to read "what did
      source X say on date Y". Internal curation/audit tooling only, not a
      shipped product. Considered and rejected the same day: flag-generated
      dual YAMLs (ICES-literal vs. descriptive) — two shipped dictionaries
      are two contracts, the ICES-literal one would mislead, and divergence
      already lives annotated in one artifact (todo fields, details prose,
      known-issues registry). If an ICES-literal view is ever needed for the
      ICES dialogue, generate it on demand as a report, not as a shipped
      dictionary.

- [ ] Domain-expert review of borderline constraints (range calls, enum
      membership).
- [ ] Spot-check Quarto renders for accuracy.
- [ ] Validate the enum audit results (`data-raw/enum_field_inventory.csv`).

## Forward: Tier 2 (FL, CPUEL, CPUEA, IDX)

- [ ] Assess WSDL coverage (complete vs. gaps).
- [ ] Decide: seed from WSDL, or hand-author directly — depends on confidence in
      the source.
- [ ] Follow the Tier 1 workflow if seeding (bootstrap → curate → audit).
- [ ] Test parquet availability for validation data.

## Metadata for downstream products (2026-09-04)

obus publishes eight derived tables to `…/datras/` and **none of them carry
any parquet key-value metadata** (measured 2026-09-04: all four `raw/*.parquet`
carry the five `datras:*` blocks, all eight published files carry zero). The
agreed split is that the *format and writer* are opus's, the *content for
obus's own derived columns* is obus's, and the source `dict_sha256` must travel
with every derived table. Full reasoning lives in `../obus/TODO.md`
("Metadata on the derived tables"); the outstanding opus work is:

- [ ] **Export a writer**, or at minimum the block schema, so a downstream
      package can emit the same five-block footer. It must be expressible as
      `COPY … (FORMAT PARQUET, KV_METADATA {…})` rather than assuming an
      in-memory data frame and `nanoparquet`, because obus streams from DuckDB
      and never materialises in R. *(Feasibility confirmed 2026-09-04: obus's
      `duckdbfs::write_dataset()` forwards a multi-element `options` vector
      straight into the `COPY` parens, verified on a lazy input with JSON
      payloads and multiple keys. The one trap is that these are single-quoted
      SQL literals, so any prose payload — `known_issues` especially — must go
      through `DBI::dbQuoteString()`; a bare apostrophe is a parser error. If
      opus exports a helper that assembles the clause, it should own that
      escaping.)*
- [ ] **Decide how the accessors reach a non-Tier-1 file.** `.op_path()` does
      `match.arg(table, OP_TABLES)` with `OP_TABLES <- c("HH","HL","CA","LT")`
      (`R/archive.R:14`, `:47`), so `op_dict("HL_length", path)` errors today
      even if the file carried a dictionary — and `op_archive()` additionally
      insists the directory be named `raw`. Either relax both, or add
      path-based accessors alongside the table-name wrappers. Note
      `op_describe_parquet()` and `op_inspect_parquet()` already take a
      `parquet_path`, so the precedent exists.
- [ ] **Decide which blocks are meaningful for a derived table.** `dict` and
      `provenance` clearly are. `sentinels` arguably is not — obus scrubs
      nothing, so the block would restate opus's policy rather than record an
      action. `coverage` and `known_issues` need a call.
- [ ] **Provenance contract:** a derived table's receipt must name the source
      archive's `dict_sha256`, `opus_version` and `opus_git_sha`, so a
      published product can be tied to the archive build it came from. This is
      the item obus most needs — it has already been bitten by stale
      published files that looked current.
- [ ] Consider a `datras:grain` block, or a grain field in `dict`. obus
      documents both catch tables' grain in prose that has twice been wrong;
      machine-readable grain is testable.

## Future: Tier 3 (obus contracts)

- [ ] Hand-authored specs, no ICES source; deferred until Tier 1 + 2 are stable.
- [ ] Coordinate with obus on contract-specific constraints and enums. The
      `.id` composite key is already authored here as the HL/CA/LT → HH
      relationships. *(Corrected 2026-09-04: this item used to name the
      `aphia`/`sex`/`age` layer in obus's `.dr_obus_rename` as the candidate
      seed. That layer no longer exists — obus dropped its own field names on
      2026-09-01 and the derived tables now carry opus's names verbatim;
      `.dr_obus_rename` greps to nothing in obus. The candidate seed is now
      obus's genuinely new columns: `n_haul`, `n_hour`, `n_measured`,
      `length_mm`, `length_cm`, `length_cm_mid`, `accuracy`, `w_haul`.)*

---

## 2026-12-14 -- the CSV download API, re-checked

Re-tested `DATRASDownloadAPI.aspx` against the XML service while the archive
was re-downloaded from scratch, and updated `archive_02b_download_csv.R`.

- **#63 fixed in the export.** HH is 73 fields in header and rows alike (DWS 72
  rows, NS-IBTS 37,171). `EDOM` is now `EDMO`, an institute code: 1,097 NS-IBTS
  hauls, 2014-2025, seven codes, the rest -9. `ReasonHaulDisruption` is all -9.
  `DateofCalculation` is in its own column (-9 on 11,232 NS-IBTS hauls, all
  before 2000).
- **#64 fixed in the export.** HL now uses `AphiaID` and `Species`, as CA does;
  it used `ValidAphiaID` and `ScientificName_WoRMS`. CA still mixes
  `CANoAtLngt` with `IndividualAge`. Both issues are still open on GitHub.
- **`Survey` changed meaning.** It now carries the ICES vocabulary code the
  field description defines (`inst/DATRAS-ices.yaml`, example `G1022`): one per
  survey and quarter (NS-IBTS G1022 Q1, G2603 Q2, G2829 Q3, G0339 Q4), -9 where
  none is assigned (DWS). The DATRAS name moved to a new column,
  `DATRASSurvey`. The XML service still puts the name in `Survey`. The script
  maps `DATRASSurvey` to `Survey`, drops the CSV's own `Survey`, and asserts
  every file holds the survey it asked for.
- **It lags the XML service.** NS-IBTS 2026 (702 hauls in today's XML) and
  NIGFS 2025 Q1 and Q4 (80 hauls) return no rows from the CSV, even asked for
  by year. The script now stops on any survey-quarter the XML archive has and
  the CSV lacks.
- **Still missing:** LT (a 3-byte file), CODS-Q4 (header only), metadata.
  `getDatrasFieldList()` has no entry for `AphiaID`, `Species` or
  `DATRASSurvey`.
- **Where both have data they agree exactly.** DWS HH and HL built through the
  CSV route match the October XML partitions in column names, order, types and
  every row. The script also stopped at the first survey without CA (DWS has
  none in either route); an empty answer is now an error only where the XML
  archive has rows.
- **Speed:** NS-IBTS HH in 10 s, NIGFS CA in 11 s, one BITS HL quarter in
  0.5 s. The XML route ran at about 2.9 MB/s today, against 0.7 MB/s in
  October, with identical payloads.

---

## 2026-12-14 -- the archive rebuilt from a full download, published as `raw-v2026.12`

The old host stopped serving, so the archive was re-downloaded from scratch
through the XML service (the October XML, partitions and staged files are kept
under `.datras/*-2026-10-04`) and published as the `raw-v2026.12` release of
`einarhjorleifsson/mimisbrunnur`, with `datras-data-dict.html` rendered against
it. `OP_WEB` points there.

- **Download.** 981 survey-quarters per table. One CA cell (SP-NORTH 2020 Q4)
  failed on a dropped connection and came through on the retry; everything else
  was fetched or empty at ICES. Parse: 3,088 partitions, no errors or recorded
  issues.
- **NS-IBTS 2027 Q1 is not in the archive, by accident of `OPUS_YEARS`
  (1965:2026).** ICES lists it and serves 57 Dutch (64T2) hauls for it. They are
  the 57 NL NS-IBTS 2024 Q1 hauls resubmitted under Year 2027: the same haul
  numbers, shoot positions, months and days, with depth changed on 3 hauls and
  temperatures on about 20, and `DateofCalculation` 20261202 against 20260625.
  ICES's CPUEL carries both copies. Whether the archive should hold a cell
  whose year is wrong is a decision not yet taken; today it is out by range,
  not by rule.
- **Rows, October -> now.** HH 150,480 -> 151,426; HL 14,458,213 ->
  14,549,399; CA 5,978,396 -> 6,022,638; LT 79,552 -> 79,594.
- **Provenance.** opus 0.3.0 at 56b1cd0 (the installed package is that commit),
  data-dict 0.0.3 rebuilt from the current checkout, dictionary sha256
  `fa7ca42e...`, nanoparquet 0.5.1.
- **`op_validate_meta()`**: valid on all four tables, as in October.
- **`op_validate_data()`**: the same failures as October on HH, HL and LT, with
  near-identical failing-row counts; CA adds one, D04 on `IndividualSex`.
  3,018 rows carry `N`, all PT-IBTS 2025 Q4. `N` is a current TS_Sex code ("Not
  included when calculating data"), so this is the "genuinely new code" case the
  field's `details` anticipates; the YAML's observed-code list (B, F, M, U) does
  not include it yet.

## 2026-12-17 -- `DateofCalculation` is one value per dataset

Measured on the `raw-v2026.12` archive, read through obus's `dr_con_raw()`
(the published files, not obus internals), while checking whether a recent
`DateofCalculation` marks the NS-IBTS catch weights the IBTSWG asked to have
corrected. Grouped by Survey × Year × Quarter × Country × Platform × Gear:

| table | datasets | more than one date | a date on some rows, none on others | no date |
|---|---:|---:|---:|---:|
| HH | 2,591 | 0 | 0 | 256 |
| HL | 2,588 | 0 | 0 | 256 |
| CA | 2,352 | 0 | 0 | 235 |

HH's 256 dateless datasets hold the 11,574 null hauls that the field's
`details` already describe. Added to the extent of
`dateofcalculation_cross_product_inconsistency` (Issue 13): it supports the
entry's reading of the field as a reprocessing stamp, here one per dataset.
The downstream consequence, that datasets whose catch weights are still a
hundredfold too low carry dates as late as 2025, is a QC finding and is
recorded in obus's and the book's data-issues B6, not here.

## 2026-12-26 -- the site moves to pkgdown, and the dictionary becomes its centre

Reverses the 2026-08-20 decision. The committed Quarto site was never served
(GitHub Pages was not enabled), and opus now has readers who come from obus and
its site. The site is built the way obus's is, by an Action, to `gh-pages`.

- **Dictionary.** The article embedded a data-dict render dated 2026-08-29. It
  is replaced by an overview, a page per table and a page of codes, generated
  from the shipped YAML by `vignettes/articles/_dictionary.R`. The data-dict
  render remains in each raw release as `datras-data-dict.html`.
- **Archive.** Outputs were pasted from the August build; the article now runs
  against the published release.
- **Approach.** Shortened. It said the dictionaries were kept by hand, which
  contradicted the generator-first rule.
- **Dropped:** `technical-notes.qmd` (superseded, and its advice that `-9` is
  literal in the archive no longer holds; what still holds is in the approach
  and vocabulary articles), `reference.qmd` with `build_reference.R` (pkgdown
  does both jobs, with the same grouping), and the two dictionary snapshots.
- **Seen while checking the pages against `raw-v2026.12`:** `HH.PelagicSamplingType`
  is null on every row, while the dictionary lists four codes for it.

## 2026-12-26 (continued) -- data-dict pull check: nothing to adapt

data-dict pulled from 2c3a081 to e3e3eb0: two commits, Python wheel permissions
and an `AGENTS.md` for its R package. The CLI and the format (0.1.0) are
unchanged, and `cargo build` confirms the binary of 2026-12-14 is current.

All of opus's wrappers were run against it on the `raw-v2026.12` files:
`op_validate_meta()` is valid on all four tables, and `op_validate_data()` gives
the failures recorded on 2026-12-14. `op_render_spec(diagram = FALSE)` depends on
a `--no-diagram` flag that exists only as uncommitted edits in the local
data-dict checkout; its documentation now says so.

## 2026-12-26 (continued) -- the first site build failed: dbplyr was not declared

The pkgdown Action failed on b6429b9. `op_con()` opens a DuckDB table through
dplyr, which needs dbplyr, and `DESCRIPTION` did not list it. It is installed on
the development machine, so nothing failed there; with dbplyr hidden, the archive
article stops in `check_dbplyr()`. dbplyr is now in `Imports`, so `op_con()` also
works for a user who installs opus alone.
