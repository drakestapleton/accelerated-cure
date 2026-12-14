# OBIO02 input and binary format

## 1. Scope

B1 builds a versioned snapshot from five cached sources, a model map and a gene panel. It reproduces the M1 partition rule `fnv1a64(PatientID) % 5 == 4` for the holdout. The test checks the three hashes in `data/sealed/HOLDOUT_COMMITMENT.sha256` before and after the build. OBIO02 contains rows from both partitions. Anyone reading it can read both.

The [B1 receipt](../docs/evidence/B1_OBIO02_INGEST_RECEIPT.md) lists the acquisition locations and sizes. The [inventory](../data/raw/OBIO02_RAW_SHA256SUMS.txt) holds SHA-256 checksums and paths. A matching digest establishes byte equality with that snapshot. It says nothing about a source's accuracy, terms of use, clinical applicability or independence.

## 2. Input verification

The pinned compiler builds [the importer](../src/obio_ingest_v2.om). Running it with `--verify-inputs` checks these files without creating outputs.

- `pin_inventory` binds the exact seven-line inventory, including filenames, order and LF terminators. Five unpacked data files and two original archives must match its SHA-256 entries.
- `pin_models` and `pin_panel` cover `data/raw/depmap_Model.csv` and `specs/GENE_PANEL_128.tsv`. They are separate from the seven-line list.
- A missing file, modified digest or inventory mismatch returns 79 before any output is opened. An unknown or extra argument returns 2. With no arguments, the importer repeats the same checks before it reads the tables for processing.
- Use a stable, private input directory. Verification and parsing open the files separately. The fetch script checks the existing inventory and cannot regenerate it. A different release requires an explicit review of inputs, pins and outputs.

## 3. Interpretation of the existing filters

The Orange Book rows supply normalized keys with type and route flags. A multi-ingredient entry that otherwise passes those flags is counted under `REJECT_MULTI_INGREDIENT`. The two observation tables use their existing fixed-point checks in `check_prism_curve_qc` and `load_gdsc2`. The PRISM IC50 field can be missing on accepted rows. The cohort-specific check uses a B3DB lookup flag. GTEx contributes a shared matrix.

Labels are uppercased, shortened to at most 60 bytes and may have a suffix removed. The lookup tables use hashed keys. A name match or shared model index alone cannot establish identity or replication. The importer reads physical lines. Quoted multiline fields in a reference table need separate review. The four negative controls test particular branches and have expected exits 76, 77, 78 and 79.

## 4. Binary `OBIO02` Vault Schema (`data/sealed/obio02_verified.bin`)

All multi-byte integers are little-endian. Fixed-point values use signed 32-bit `Q16` (`val * 65536`) with missing sentinel `NA_Q16 = -2147483647`.

### 4.1 Header (128 Bytes)

| Offset | Type | Field | Description |
|---|---|---|---|
| `0..7` | `u8[8]` | `magic` | ASCII `"OBIO02\0\0"` |
| `8..11` | `u32` | `version` | `2` |
| `12..15` | `u32` | `provenance_flags` | Bitmask `0x1F` for five sources after all nine file checks |
| `16..19` | `u32` | `gene_count` | `128` (`specs/GENE_PANEL_128.tsv`) |
| `20..23` | `u32` | `gtex_tissue_count` | `54` (GTEx v8 tissue columns) |
| `24..27` | `u32` | `model_count` | DepMap 24Q4 models (`depmap_Model.csv`) |
| `28..31` | `u32` | `fda_drug_count` | Normalized Orange Book keys retained |
| `32..35` | `u32` | `b3db_count` | B3DB lookup keys retained |
| `36..39` | `u32` | `prism_curve_count` | Admitted PRISM Secondary QC-passed curves |
| `40..43` | `u32` | `gdsc2_curve_count` | Admitted Sanger GDSC2 QC-passed curves |
| `44..47` | `u32` | `overlap_drug_count` | Shared normalized key indices across both observation tables |
| `48..51` | `u32` | `patient_split_overlap` | PatientID overlap between train and holdout (`0` required) |
| `52..55` | `i32` | `r2_floor_q16` | `32768` (`0.50` in Q16) |
| `56..63` | `u64` | `fnv64_payload` | FNV-1a 64-bit checksum over bytes `[128 .. EOF)` |
| `64..71` | `u64` | `raw_manifest_fnv64` | FNV-1a over the full inventory bytes including LF |
| `72..79` | `u64` | `quarantined_total` | Total excluded rows in the three-source ledger |
| `80..87` | `u64` | `prism_train_curves` | Admitted PRISM Secondary `SPLIT_TRAIN` curves |
| `88..95` | `u64` | `prism_holdout_curves` | Admitted PRISM Secondary `SPLIT_SEALED_HOLDOUT` curves |
| `96..103` | `u64` | `gdsc2_train_curves` | Admitted GDSC2 `SPLIT_TRAIN` curves |
| `104..111` | `u64` | `gdsc2_holdout_curves` | Admitted GDSC2 `SPLIT_SEALED_HOLDOUT` curves |
| `112..119` | `u64` | `gbm_b3db_admitted_curves` | Rows with the recorded cohort and lookup flag |
| `120..127` | `u64` | `gtex_matched_genes` | Count of 128-gene panel symbols matched in GTEx v8 |

### 4.2 Sequential Sections After Byte 128

| Section | Length in bytes | Record fields in order |
|---|---:|---|
| GTEx matrix | `128 * 54 * 4` | Row-major Q16 values |
| Key table | `fda_drug_count * 64` | Display name (32 bytes), name hash (u64), route mask, B3DB flag, logBB, flags, PRISM count, GDSC2 count |
| PRISM | `prism_curve_count * 32` | Model index, key index, split and cohort, R2, AUC, IC50, slope, logBB |
| GDSC2 | `gdsc2_curve_count * 32` | Model index, key index, split and cohort, LN_IC50, AUC, RMSE, Z score, logBB |

Indices, counts, masks and flags use unsigned 32-bit integers. Observation indices are zero-based. Bit 31 of the third word marks holdout rows. Numeric measurements use signed Q16. The display name alone is insufficient to reconstruct the full normalized key.

## 5. Output checks

- `OBIO02_DATA_QUARANTINE.tsv` has fields `source`, `entity`, `reason_code`, `rejected_rows`, `worst_metric_q16`. Each row groups exclusions by source, normalized key and reason. The final field holds the largest observed value for reason 6, the smallest for other measured reasons, or the missing sentinel. Distinct original strings can normalize to the same key.
- `OBIO02_VAULT_MANIFEST.tsv` lists counters and two FNV-1a checksums. The ledger covers Orange Book exclusions and both observation tables. Neither GTEx nor B3DB is a row-by-row quarantine source.
- `accounting_ok` checks the ledger against the exclusion count for the first source and against total minus accepted for each observation table. It also checks train plus holdout against each accepted total. A count mismatch, ledger overflow, failed buffered write or failed output close returns 80. Writes to the three files are sequential. Discard partial outputs after any failure.
- [OBIO02_OUTPUT_SHA256SUMS.txt](../data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt) pins all three complete outputs. The B1 test compares two builds, exercises the controls and checks these independent pins. The vault is generated locally and excluded from Git.
