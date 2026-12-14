# B1 replay of the OBIO02 snapshot

## 1. Result on 2026-12-13 UTC

The repaired importer reproduced the original 62,995 observation records exactly. Comparing the two 2,127,712-byte vaults after the 128-byte header found zero changed bytes. Two header values changed. The raw inventory checksum now includes LF terminators, and the total includes 2,479 previously omitted exclusions.

The original B1 snapshot is preserved at `17809ff`. Its ledger totaled 799,262 while a separate counter already included those exclusions. The corrected [ledger](../../data/sealed/OBIO02_DATA_QUARANTINE.tsv) sums to 801,741. Its 4,399 distinct groups use the full normalized key instead of a 32-byte display prefix. The [format specification](../../specs/OBIO02_HYGIENE_SPEC.md) describes the limits of these keys.

| Build or check | Result |
|---|---|
| Compiler SHA-256 | `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` |
| Compiled importer SHA-256 | `ed20e82b3eaa0593513f644f33b411c4d55a7dbef574b39aa92c09abc1e7d58c` |
| Strict static scan | `CLEAN`, `call_cycles=0`. The scanner also reported 16 register warnings, 10 spills and 3 eager bounds flags. |
| Frozen v1 hashes | 3 of 3 matched before and after |
| Repeated B1 builds | All three outputs matched [the reviewed hashes](../../data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt) |

## 2. Input snapshot

The replay used local copies. The locations below come from the fetch script. Fresh downloads, HTTP status and current contents at those locations were `NOT_RUN`. The [inventory](../../data/raw/OBIO02_RAW_SHA256SUMS.txt) includes both compressed archives as well as the five files below. The model map and gene panel have separate pins in the importer.

| # | Dataset | Recorded source URL | Unpacked File | Bytes | SHA-256 |
|---|---|---|---|---:|---|
| 1 | US FDA Orange Book | `https://www.fda.gov/media/76860/download` | `data/raw/obio02/fda_orange_book_products.txt` | 7,568,466 | `b60a115e422b90ab934ae6c25fb519f4172d78eb47a2b363e828c4f666a3b5e2` |
| 2 | Broad PRISM 19Q4 Secondary | `https://ndownloader.figshare.com/files/20237739` | `data/raw/obio02/prism_secondary_dose_response.csv` | 264,340,589 | `88d1013506e0cd6f191a51c5f3fdd3fb2be54f8afb4e19a5d1f8538e81fbfec8` |
| 3 | B3DB Blood-Brain Barrier DB | `https://raw.githubusercontent.com/theochem/B3DB/main/B3DB/B3DB_regression.tsv` | `data/raw/obio02/b3db_regression.tsv` | 378,224 | `1be4e33ab1fa1d99897541b6e0a9a00cd6061cf970a36dc838e640407735eba1` |
| 4 | GTEx v8 median TPM | `https://storage.googleapis.com/adult-gtex/bulk-gex/v8/rna-seq/GTEx_Analysis_2017-06-05_v8_RNASeQCv1.1.9_gene_median_tpm.gct.gz` | `data/raw/obio02/gtex_v8_gene_median_tpm.gct` | 17,780,477 | `73215808fcbec246639aaf1f8eadba30ceb31dd74aa6074222a5c081ce3a9e72` |
| 5 | Wellcome Sanger GDSC2 | `https://ndownloader.figshare.com/files/39806563` | `data/raw/obio02/gdsc2_fitted_dose_response.csv` | 20,355,833 | `0883b3ef6e440603094c43c74044e1d333fce61e92e3efa374ea3a54f0b50302` |

## 3. Admitted vs Quarantined Counts (`data/sealed/OBIO02_VAULT_MANIFEST.tsv`)

| Metric | Verified Count |
|---|---:|
| `provenance_flags` | `31` (seven files and two prerequisites matched) |
| `gene_count` / `gtex_matched_genes` | `128` / `128` across `54` tissue columns |
| `model_count` (`depmap_Model.csv`) | `2,105` |
| `fda_systemic_active_drugs` (normalized keys) | `1,314` |
| `fda_quarantined_rows` (including 2,479 multi-ingredient exclusions) | `28,490` |
| `b3db_experimental_logbb_count` (`b3db_fda_linked_drugs`) | `957` (`155`) |
| `prism_total_rows` -> `prism_admitted_curves` (`train` / `holdout`) | `701,004` -> `28,734` (`22,046` / `6,688`) |
| `prism_quarantined_non_fda` | `564,184` |
| `prism_quarantined_low_r2_or_qc` | `104,825` |
| `prism_quarantined_heuristic_bbb_gbm` | `1,232` |
| `prism_quarantined_unmapped_model` | `2,029` |
| `gdsc2_total_rows` -> `gdsc2_admitted_curves` (`train` / `holdout`) | `135,242` -> `34,261` (`26,539` / `7,722`) |
| `gdsc2_quarantined_non_fda` | `99,974` |
| `gdsc2_quarantined_high_rmse` | `0` |
| `gdsc2_quarantined_heuristic_bbb_gbm` | `913` |
| `gdsc2_quarantined_unmapped_model` | `94` |
| `cross_lab_prism_gdsc2_overlap_drugs` | `40` |
| `gbm_b3db_admitted_curves` | `359` |
| `quarantined_total_rows` (`quarantine_unique_entries`) | `801,741` (`4,399`) |
| `patient_split_overlap` | `0` |
| `obio02_verified.bin` size / SHA-256 | `2,127,712 B` / `23add5ca62e9261b6f5dc23563f00207b7a501f320eb232bb0003442c491d2c5` |
| `obio02_payload_fnv64` | `17199596051293855688` |
| `raw_manifest_fnv64` | `15478392466795479053` |

## 4. Checks and limits

The four controls left the binary, manifest and ledger unchanged. Only the last one exercises the input inventory.

| Argument | What the control tests | Exit |
|---|---|---:|
| `--neg-non-systemic` | Four fixed keys absent from the filtered index | 76 |
| `--neg-low-r2-curve` | A fixed failing example passed to the quality predicate | 77 |
| `--neg-heuristic-bbb` | Missing lookup flag passed to the cohort predicate | 78 |
| `--neg-missing-provenance` | Final inventory entry removed in memory before verification | 79 |

The test also runs normal ingestion with an inventory of zero digests and then with an empty model map in a disposable directory. Both returned 79 before output creation. An unrecognized option returned 2.

During the audit, replacing each of the nine input files in turn returned 79. Blank, shortened, missing and altered inventories also returned 79. A forced file-size limit during the first write returned 80 and no subsequent receipts were created. These extra checks used disposable copies.

The accepted rows represent 975 model indices and 953 patient IDs, including 737 training IDs and 216 holdout IDs. An independent check of all 62,995 stored rows found zero invalid indices and zero split disagreements. The model and reference joins still require review. Neither identity nor independence follows from matching text keys.

## 5. Offline reproduction

Use a disposable checkout with the pinned inputs and v1 commitments present. The test compiles the importer, writes the local vault and regenerates the two tracked TSV files. It requires the pinned compiler, the inspector, Node and the harness receipt linter. The separate v1/v2 suite does not run B1.

```bash
bash tests/test_b1.sh
sha256sum --strict --check data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt
```
