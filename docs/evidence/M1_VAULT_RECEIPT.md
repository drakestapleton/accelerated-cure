# Milestone 1 Verification Receipt: Real Cancer Data Vault (`OBIO01`) & Frozen Sealed Split

- **Repository:** `accelerated-cure` (`Accelerated Cure`)
- **Date:** 2026-12-12
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Pinned Compiler:** `~/omega-mv/seed/out/omc` (`sha256: 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
- **Language Purity:** `100%` Pure Seeded `OM-2` (`0` `.c`, `0` `.h`, `0` `.py` compute files)
- **Verdict:** `PASS` (all positive biological controls and 3/3 negative controls passed; holdout SHA-256 frozen prior to modeling)

---

## 1. Real Public Experimental Datasets Locked (`data/raw/RAW_SHA256SUMS.txt`)

- **Broad DepMap 24Q4 Public (`10.25452/figshare.plus.27993248.v1`, CC BY 4.0):** `depmap_Model.csv`, `depmap_CRISPRGeneEffect.csv`, `depmap_OmicsSomaticMutations.csv`, `depmap_OmicsExpressionProteinCodingGenesTPMLogp1.csv` (all 4 upstream MD5 verified).
- **Broad PRISM Repurposing 19Q4 (`10.6084/m9.figshare.9393293.v4`):** `prism_primary_logfold_change.csv`, `prism_primary_treatment_info.csv` (both upstream MD5 verified).
- **NIH NCI-ALMANAC Full Combination Screen:** `ComboDrugGrowth_Nov2017.csv` (`3,686,474` raw experimental rows across `60` NCI-60 human cancer lines and `105` FDA oncology drugs), `almanac_ComboCompoundNames_small.txt`, `almanac_ALMANAC_DataFields.txt`.
- **RCSB PDB Real 3D Co-Crystal Targets (for M5):** `6OIM` (KRAS G12C), `7RPZ` (KRAS G12D), `4HJO` (EGFR), `5EHR` (SHP2), `5L2I` (CDK6), `6GUE` (WEE1).

---

## 2. Pure-OM-2 Binary Ingest & Zero-Leakage Audit Results

- **Static Hazard Scans (`omega-inspector --strict --json`):**
  - `src/obio_ingest.om`: `rc=0 CLEAN` (`functions=45, reg_over=0, unbounded_while=0, err16=0`).
  - `src/obio_vault_check.om`: `rc=0 CLEAN` (`functions=23, reg_over=0, unbounded_while=0, err16=0`).
- **Ingest Runtime:** `~4.1 s` native AArch64 static ELF (`52,528 B`) streaming `~2.0 GB` of raw CSVs into `data/sealed/obio_cohort.bin` (`23 MiB`) and `data/sealed/obio_holdout_only.bin` (`13 MiB`).
- **Frozen Holdout Commitment (`data/sealed/HOLDOUT_COMMITMENT.sha256`):**
  - `obio_holdout_only.bin`: `35b6b3bdd305f1bcd2a644bb38a39ce7aac52b642dd70472eb861d122c97ea9e`
  - `obio_cohort.bin`: `f4cb56f781c0bbca5ce39ff6bec680bb94fd37e86bbb3f2190c5835feb97d2ff`
- **Cohort & Split Counts (PatientID-Disjoint + Drug-Pair-Disjoint):**
  - DepMap models: `2,105` total (`PDAC: 54 train / 12 holdout`; `GBM: 53 train / 19 holdout`; `KRAS_NSCLC: 37 train / 9 holdout`; `WT_NSCLC: 118`; `REF_OTHER: 1,803`).
  - PRISM Repurposing: `578` cell lines x `4,686` drugs (`86` FDA-approved `Launched` drugs mapped to 128-gene panel).
  - NCI-ALMANAC: `60` cell lines x `105` drugs -> `304,943` aggregated synergy records (`25` FDA drugs mapped to 128-gene panel).
  - Total observations: `2,190,819` training (`SPLIT_TRAIN`) / `703,366` sealed holdout (`587,537` PRISM + `115,829` ALMANAC).
  - Cross-split leakage: `patient_split_overlap = 0`, `almanac_split_overlap = 0`.

---

## 3. Built-In Biological Calibration & Negative Controls

| Check | Measured Q16 (`Chronos`) | Expected | Verdict |
|---|---|---|---|
| Pan-essential positive control `RPL5` | `-167,117` (`-2.550`) | `<= -0.80` | `PASS` |
| Pan-essential positive control `POLR2B` | `-158,459` (`-2.418`) | `<= -0.80` | `PASS` |
| Non-essential control `OR1A1` | `-2,223` (`-0.034`) | `[-0.25, +0.25]` | `PASS` |
| Non-essential control `OR2B11` | `-6,998` (`-0.107`) | `[-0.25, +0.25]` | `PASS` |
| Oncogene addiction `KRAS` in PDAC vs WT-NSCLC | `-117,296` (`-1.790`) vs `-27,693` (`-0.423`) | delta `<= -0.50` | `PASS` (`-1.367`) |
| Oncogene addiction `KRAS` in KRAS-NSCLC vs WT-NSCLC | `-90,636` (`-1.383`) vs `-27,693` (`-0.423`) | delta `<= -0.50` | `PASS` (`-0.960`) |
| Negative Control 1 (`--neg-tamper`, 1-bit payload flip) | `OBIO_VAULT_FAIL_TAMPER` | `rc=61` | `PASS` |
| Negative Control 2 (`--neg-leak`, injected PatientID overlap) | `OBIO_VAULT_FAIL_PATIENT_LEAK` | `rc=62` | `PASS` |
| Negative Control 3 (`--neg-bio`, swapped RPL5/OR1A1) | `OBIO_VAULT_FAIL_BIO_CTRL` | `rc=63` | `PASS` |
