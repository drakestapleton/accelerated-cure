# OBIO01 Binary Vault Format Specification (v1)

All public cancer CSV datasets are compiled by Pure Seeded `OM-2` (`src/obio_ingest.om`) into deterministic, fixed-width, little-endian binary tables with zero dynamic allocation and zero artificial drug/cell truncation. Sentinel for missing (`NA`) Q16 values: `NA_Q16 = -2147483647`.

## 1. Main Vault Header (`data/sealed/obio_cohort.bin`, 80 Bytes)

| Offset | Type | Field | Description |
|---|---|---|---|
| `0..7` | `u8[8]` | `magic` | ASCII `"OBIO01\0\0"` |
| `8..11` | `u32` | `version` | `1` |
| `12..15` | `u32` | `gene_count` | `128` (`specs/GENE_PANEL_128.tsv`) |
| `16..19` | `u32` | `model_count` | DepMap 24Q4 human cell-line models (`<= 2560`) |
| `20..23` | `u32` | `prism_row_count` | Broad PRISM 19Q4 cell-line rows (`<= 640`) |
| `24..27` | `u32` | `prism_drug_count` | Broad PRISM 19Q4 FDA/clinical drugs (`<= 5120`) |
| `28..31` | `u32` | `almanac_drug_count` | NIH NCI-ALMANAC FDA oncology drugs (`<= 128`) |
| `32..35` | `u32` | `almanac_cell_count` | NIH NCI-60 human tumor cell lines (`<= 64`) |
| `36..39` | `u32` | `almanac_obs_count` | Aggregated `(cell, drugA, drugB)` synergy records |
| `40..47` | `u64` | `fnv64_payload` | FNV-1a 64-bit checksum over bytes `[80 .. EOF)` |
| `48..55` | `u64` | `train_obs_total` | Non-NA `SPLIT_TRAIN` observations (PRISM + ALMANAC) |
| `56..63` | `u64` | `holdout_obs_total` | Non-NA `SPLIT_SEALED_HOLDOUT` observations (PRISM + ALMANAC) |
| `64..71` | `u64` | `cohort_counts` | `pdac | (gbm << 16) | (kras_nsclc << 32) | (wt_nsclc << 48)` |
| `72..79` | `u64` | `holdout_fnv64` | FNV-1a 64-bit digest binding `obio_holdout_only.bin` |

## 2. Sequential Sections After Byte 80

1. **Gene Panel (`128 * 32 B = 4,096 B`):** `symbol[16]`, `pathway_mask (u64)`, `role_flags (u32)`, `reserved (u32)`.
2. **DepMap Models (`model_count * 80 B`):** `model_id[16]`, `patient_id[16]`, `cell_name[24]`, `cohort_id (u32)`, `split_tag (u32)`, `mut_mask_lo (u64)`, `mut_mask_hi (u64)`.
3. **CRISPR Gene Effect Matrix (`model_count * 128 * 4 B`):** `i32` Q16 (`Chronos * 65536`).
4. **RNA-Seq Expression Matrix (`model_count * 128 * 4 B`):** `i32` Q16 (`log2(TPM+1) * 65536`).
5. **PRISM Row-to-Model Index (`prism_row_count * 4 B`):** `u32` (`model_idx`, `0xffffffff` if unmapped).
6. **PRISM Drug Table (`prism_drug_count * 64 B`):** `name[32]`, `phase_code (u32)`, `bbb_q16 (i32)`, `target_lo (u64)`, `target_hi (u64)`, `tox_flags (u64)`.
7. **PRISM Viability Matrix (`prism_row_count * prism_drug_count * 4 B`):** `i32` Q16 (`log2_fold_change * 65536`).
8. **NCI-ALMANAC Drug Table (`almanac_drug_count * 64 B`):** `nsc_id (u32)`, `reserved (u32)`, `target_lo (u64)`, `target_hi (u64)`, `name[40]`.
9. **NCI-ALMANAC Cell Table (`almanac_cell_count * 48 B`):** `cell_name[32]`, `cohort_id (u32)`, `split_tag (u32)`, `cell_hash (u64)`.
10. **NCI-ALMANAC Synergy Records (`almanac_obs_count * 32 B`):** `cell_idx (u32)`, `drug_a (u32)`, `drug_b (u32)`, `split_and_cnt (u32)` (bit 31 = `split_tag`, bits `0..30` = replicate count), `mean_growth_q16 (i32)`, `expected_growth_q16 (i32)`, `comboscore_q16 (i32)`, `cohort_id (u32)`.

## 3. Sealed Holdout Companion Shard (`data/sealed/obio_holdout_only.bin`)

- **Header (48 B):** `"OBIOH1\0\0"`, `version (u32)=1`, `prism_holdout_obs (u32)`, `almanac_holdout_obs (u32)`, `reserved (u32)`, `fnv64_payload (u64)`, `holdout_patient_count (u64)`, `holdout_pair_count (u64)`.
- **PRISM Holdout Records (`prism_holdout_obs * 16 B`):** `model_idx (u32)`, `drug_idx (u32)`, `lfc_q16 (i32)`, `cohort_id (u32)`.
- **ALMANAC Holdout Records (`almanac_holdout_obs * 32 B`):** exact 32-byte synergy records with `split_tag == 1`.
