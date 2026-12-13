# Milestone 5 Verification Receipt: 3D Structural Pocket Audit (M5A) & Public Clinical Registry JSON Audit (M5B)

- **Repository:** `accelerated-cure` (`Accelerated Cure / Omega-Bio`)
- **Date:** 2026-12-12 (`v2.1.0` Systemic-Human FDA Upgrade)
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Pinned Compiler:** `~/omega-mv/seed/out/omc` (`sha256: 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
- **Language Purity:** `100%` Pure Seeded `OM-2` for all PDB 3D geometry, SMILES pharmacophore, ClinicalTrials.gov v2 JSON, and OpenFDA FAERS JSON parsing and auditing (`0` `.c`, `0` `.h`, `0` `.py`, `0` `jq` compute; zero dynamic ELF dependencies)
- **Systemic Human Filter (`v2.1.0`):** Aligned with `specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv` (`ROUTE_SYSTEMIC_HUMAN`), auditing strictly `ACTIVE_FDA_SYSTEMIC` human drug triplets from `data/sealed/M3_ESCAPE_PROOFS.tsv` (`m3_tsv_cutsets=9`) and excluding topical/agrochemical/non-US agents (`thiram`, `podophyllotoxin`, `trapidil`) and withdrawn accelerated approvals (`panobinostat`, `copanlisib`).
- **Verdict:** `PASS` (`6/6` RCSB PDB co-crystal native poses pass with `0` clashes; `17/17` PRISM SMILES audited; `79/79` live ClinicalTrials.gov v2 + OpenFDA JSON snapshots locked in `data/raw/CLINICAL_SHA256SUMS.txt` with `54/54` active `v2.1.0` panel snapshots parsed in OM-2; `4/4` mandatory CLI negative controls pass with output TSVs untouched; `0` receipt-lint errors)

**What this unlocks:** Every computationally synthesized combination from Milestones 3 and 4 is now cross-checked in Pure Seeded Omega against two independent real-world filters: physical 3D protein-pocket geometry from `6` RCSB PDB co-crystal structures plus `17` Broad PRISM SMILES pharmacophores (M5A), and `54` live, SHA-256-locked ClinicalTrials.gov API v2 and OpenFDA FAERS pharmacovigilance JSON snapshots for the `v2.1.0` systemic-human panel (M5B). All `9/9` M3 `ACTIVE_FDA_SYSTEMIC` combinations that are escape-closed under the modeled bypass graph are parsed directly from `data/sealed/M3_ESCAPE_PROOFS.tsv` (`m3_tsv_cutsets=9`) and verified as `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0` prior human trials for the exact triplet), `0/9` suffer 3-way organ-class toxicity collisions (`3/9` show `NO_SHARED_OVERLAP`; `6/9` flag 2-way overlap for staggered dosing), `3/3` GBM triplets clear the Lean-verified `BBB >= 32768` Q16 floor (`min_bbb_q16 = 57999`), and real clinical benchmarks (`erlotinib`, `ceritinib`, `regorafenib`, `erlotinib+sirolimus`, `imatinib` GBM) plus the terminated trial autopsy (`bortezomib+erlotinib` `NCT00283634`) calibrate the classifier end to end.

---

## 1. Pure-OM-2 Static Audits & Compiled Binaries

Both Milestone 5 engines compile cleanly with the pinned AArch64 `omc` compiler into standalone static ELF binaries with zero dynamic dependencies (`readelf -d`: `There is no dynamic section in this file`).

| Engine | Source SHA-256 | Static ELF Size | Binary SHA-256 | `omega-inspector scan --strict --json` |
|---|---|---:|---|---|
| `src/obio_struct_dock.om` (M5A) | `0b8cad8128ae1529c34429c28643f016d2eee6c4bc18f76bfd696dbb99fac052` | `48,824 B` | `82464b1ab5285433af1d58486bb2d53b2a36048c8a602a26f28b8a527eb27211` | `rc=0 CLEAN` (`functions=56, edges=85, reg_over=0, param_over6=0, decl_after_fn=0, nested_new=0, long_ident=0, eager_bounds=0, unbounded_while=0, call_cycles=0, err16_syntax=0`) |
| `src/obio_clinical_audit.om` (M5B) | `1b00741c3a1c601166e9678825a0a4d3bede4f9ebf3c2bebbeb579aa0053d7a6` | `42,764 B` | `7f7c5324cb6c611b6b0e0925c7ac548931adcddff03471f93c7d20abc999ebc6` | `rc=0 CLEAN` (`functions=58, edges=103, reg_over=0, param_over6=0, decl_after_fn=0, nested_new=0, long_ident=0, eager_bounds=0, unbounded_while=0, call_cycles=0, err16_syntax=0`) |

---

## 2. Milestone 5A: 3D RCSB PDB Co-Crystal Pocket Audit & PRISM SMILES Compatibility

Executed via `timeout --kill-after=10s 60s ./build/obio_struct_dock` -> `OBIO_STRUCT_DOCK_PASS pdbs=6 drugs=17 native_beats_1a=6/6 native_beats_15a=6/6 decoy_rejected=6/6 out=data/sealed/M5_STRUCT_DOCK.tsv` (`rc=0`, bit-exact across reruns).

### 2.1 Six Real RCSB PDB Co-Crystal Pockets (Exact Integer Milliangstroms & Q16)

| PDB ID | Target Protein | Native Ligand (`Res`, Chain) | `prot_atoms` | `lig_heavy` | Pocket (`atoms`/`res`/`polar`) | Vol (`A^3`) | `vdW` / `HB` / `Cov` / `Clashes` | `native_score_q16` | `perturb_1a_best_q16` | `shift_15a_score_q16` | `margin_15a_q16` | `decoy_clash_score_q16` | Gate |
|---|---|---|---:|---:|---|---:|---|---:|---:|---:|---:|---:|---|
| `6OIM` | `KRAS_G12C` | `Sotorasib_AMG510` (`MOV`, `A`) | `1336` | `41` | `140` / `27` / `51` | `791` | `219` / `7` / `1` / `0` | `+1,169,408` | `+700,416` | `+8,192` | `+1,161,216` | `-49,633,280` | `NATIVE_POSE_PASS` |
| `7RPZ` | `KRAS_G12D` | `MRTX1133` (`6IC`, `A`) | `1342` | `44` | `157` / `27` / `59` | `738` | `296` / `16` / `0` / `0` | `+1,931,264` | `+786,432` | `0` | `+1,931,264` | `-44,345,344` | `NATIVE_POSE_PASS` |
| `4HJO` | `EGFR_TKD` | `Erlotinib` (`AQ4`, `A`) | `2201` | `29` | `119` / `26` / `40` | `648` | `187` / `3` / `0` / `0` | `+833,536` | `+391,168` | `-3,700,736` | `+4,534,272` | `-47,757,312` | `NATIVE_POSE_PASS` |
| `5EHR` | `SHP2_PTPN11` | `SHP099` (`5OD`, `A`) | `7743` | `23` | `129` / `25` / `54` | `396` | `181` / `5` / `0` / `0` | `+1,028,096` | `+405,504` | `-13,971,456` | `+14,999,552` | `-56,578,048` | `NATIVE_POSE_PASS` |
| `5L2I` | `CDK6` | `Palbociclib` (`LQQ`, `A`) | `2084` | `33` | `122` / `25` / `43` | `671` | `164` / `4` / `0` / `0` | `+808,960` | `+643,072` | `-11,094,016` | `+11,902,976` | `-47,331,328` | `NATIVE_POSE_PASS` |
| `6GUE` | `CDK2_CYCLINA` | `AZD5438` (`FB8`, `A`) | `8886` | `26` | `123` / `23` / `37` | `490` | `155` / `7` / `0` / `0` | `+862,208` | `+583,680` | `-409,600` | `+1,271,808` | `-49,381,376` | `NATIVE_POSE_PASS` |

- **Honest RCSB PDB Note (`pdb_6GUE.pdb`):** `data/raw/pdb_6GUE.pdb` carries RCSB `HEADER`/`TITLE` `"CDK2/CYCLINA IN COMPLEX WITH AZD5438"` (ligand `FB8`, chain `A`), NOT `WEE1/Adavosertib`. `data/sealed/M5_STRUCT_DOCK.tsv` records the exact RCSB target (`CDK2_CYCLINA`) and ligand (`AZD5438`).

### 2.2 Seventeen Broad PRISM SMILES Pharmacophore & CNS-MPO Audits (`v2.1.0` Systemic-Human Panel)

Parsed directly from `data/raw/prism_primary_treatment_info.csv` in `src/obio_struct_dock.om` (`data/sealed/M5_STRUCT_DOCK.tsv`):
- **Atom-for-Atom Co-Crystal Cross-Checks:** `erlotinib` (`29` heavy, `7` N+O, `393 Da`, `67%` fill of `4HJO`, `cns_mpo_q16=57671`) and `palbociclib` (`33` heavy, `9` N+O, `445 Da`, `73%` fill of `5L2I`, `cns_mpo_q16=37027`) match their RCSB PDB co-crystal ligand heavy-atom counts exactly.
- **GBM Systemic M3 Cut-Set Drugs (`5/5 COMPATIBLE_FIT`, `5/5 Ro5 PASS`, `5/5 CNS MPO >= 5.31/6.00`, `bbb_pass=1`):** `belinostat` (`MPO 5.80`, `cns_mpo_q16=63351`, `49%` of `5L2I`), `axitinib` (`MPO 5.31`, `cns_mpo_q16=57999`, `64%` of `4HJO`), `vorinostat` (`MPO 6.00`, `cns_mpo_q16=65536`, `42%` of `5L2I`), `aspirin` (`MPO 6.00`, `cns_mpo_q16=65536`, `29%` of `5L2I`), `acetylcysteine` (`MPO 6.00`, `cns_mpo_q16=65536`, `22%` of `5L2I`).
- **PDAC & KRAS-NSCLC Systemic M3 Cut-Set Drugs:** `trametinib` (`609 Da`, `75%` of `7RPZ`, `COMPATIBLE_FIT`), `ceritinib` (`558 Da`, `87%` of `4HJO`, `COMPATIBLE_FIT`), `romidepsin` (`540 Da`, `73%` of `7RPZ`, `COMPATIBLE_FIT`), `dasatinib` (`488 Da`, `76%` of `4HJO`, `cns_mpo_q16=33641`, `COMPATIBLE_FIT`), `imatinib` (`493 Da`, `85%` of `4HJO`, `cns_mpo_q16=25777`, `COMPATIBLE_FIT`, honestly `bbb_pass=0` below GBM floor), and macrocycle mTOR inhibitors `everolimus` (`68` heavy, `958 Da`, `Ro5 viol=3`, `cns_mpo_q16=10922`, `128%` fill of `6OIM` -> `OVERSIZED_INCOMPATIBLE`) and `sirolimus` (`65` heavy, `914 Da`, `Ro5 viol=3`, `cns_mpo_q16=10922`, `123%` fill of `6OIM` -> `OVERSIZED_INCOMPATIBLE`, also serving as the macrocycle steric negative control).
- **Clinical Comparators:** `regorafenib` (`482 Da`, `cns_mpo_q16=47622`, `76%` of `4HJO`, `COMPATIBLE_FIT`, `bbb_pass=1`), `bortezomib` (`384 Da`, `cns_mpo_q16=53302`, `53%` of `6OIM`, `COMPATIBLE_FIT`, `bbb_pass=1`), and `lapatinib` (`581 Da`, `cns_mpo_q16=18568`, `92%` of `4HJO`, `BORDERLINE_BULKY`).

### 2.3 M5A Mandatory CLI Negative Controls (`2/2 PASS`, `M5_STRUCT_DOCK.tsv` Untouched)
- `./build/obio_struct_dock --neg-decoy` -> **`rc=66`**: `OBIO_STRUCT_NEG_DECOY_REJECTED pdb=6OIM clashes=239 decoy_vol_a3=1800 pocket_vol_a3=791 decoy_score_q16=-49633280 rc=66`
- `./build/obio_struct_dock --neg-shift` -> **`rc=69`**: `OBIO_STRUCT_NEG_SHIFT_REJECTED pdb=6OIM shift_vdw=2 shift_score_q16=8192 native_score_q16=1169408 rc=69`

---

## 3. Milestone 5B: Live ClinicalTrials.gov v2 & OpenFDA FAERS JSON Audit

### 3.1 Live Public Registry Snapshot Lock (`data/raw/CLINICAL_SHA256SUMS.txt`)
- Baseline `v1` snapshot lock (`54` live endpoints via `scripts/fetch_clinical_fda.sh`, pure `bash` + `curl` + `sha256sum`; zero Python/jq compute) was expanded in `v2.1.0` by `25` additional live HTTP `200` ClinicalTrials.gov v2 and OpenFDA FAERS JSON snapshots covering `dasatinib`, `imatinib`, `axitinib`, `vorinostat`, `aspirin`, `everolimus`, `acetylcysteine`, and all `9` `ACTIVE_FDA_SYSTEMIC` M3 triplet queries.
- **Result:** `79/79` locked public JSON snapshots pass `(cd data/raw && sha256sum -c CLINICAL_SHA256SUMS.txt)` (`0` failures, `0` OpenFDA 404s; `data/raw/RAW_SHA256SUMS.txt` untouched). `src/obio_clinical_audit.om` parses all `54` active `v2.1.0` panel snapshots (`16` primary per-drug ClinicalTrials.gov v2 queries, `10` multi-cohort ClinicalTrials.gov v2 queries, `12` combination ClinicalTrials.gov v2 queries, and `16` OpenFDA FAERS top-15 reaction-count queries) in Pure Seeded OM-2.

### 3.2 Pure-OM-2 Per-Drug Registry & OpenFDA Organ-Class Counts (`data/sealed/M5_CLINICAL_AUDIT.tsv` Section 1)

Executed via `timeout --kill-after=10s 60s ./build/obio_clinical_audit` -> `OBIO_CLINICAL_AUDIT_PASS drugs=16 json_files=54 m3_tsv_cutsets=9 combos=17 novel=10 validated_std=6 failed_autopsy=1 stagger_flagged=9 gbm_m3_bbb_pass=3/3 out=data/sealed/M5_CLINICAL_AUDIT.tsv` (`rc=0`, bit-exact across reruns).

| Drug | Primary Cohort | `cns_mpo_q16` (`BBB`) | `CT.gov` Total (`Comp`/`Rec`/`Term`/`Wdr`/`P3`) | FAERS Terms | `hem` | `hep` | `card_qt` | `pulm` | `neuro` | Organ Flags |
|---|---|---:|---|---:|---:|---:|---:|---:|---:|---|
| `trametinib` | `PDAC` | `19442` (`0`) | `17` (`7`/`1`/`4`/`0`/`1`) | `15` | `0` | `0` | `0` | `0` | `0` | `NONE` |
| `romidepsin` | `PDAC` | `26432` (`0`) | `4` (`3`/`0`/`1`/`0`/`0`) | `15` | `158` | `0` | `82` | `0` | `0` | `hematologic+cardiac_qt` |
| `ceritinib` | `PDAC` | `30692` (`0`) | `3` (`1`/`1`/`1`/`0`/`0`) | `15` | `0` | `0` | `0` | `0` | `0` | `NONE` |
| `dasatinib` | `PDAC` | `33641` (`1`) | `10` (`5`/`0`/`3`/`0`/`0`) | `15` | `788` | `0` | `0` | `441` | `0` | `hematologic+pulmonary` |
| `imatinib` | `PDAC` | `25777` (`0`) | `4` (`2`/`0`/`2`/`0`/`0`) | `15` | `0` | `0` | `0` | `766` | `0` | `pulmonary` |
| `belinostat` | `GBM` | `63351` (`1`) | `1` (`1`/`0`/`0`/`0`/`0`) | `15` | `144` | `0` | `0` | `49` | `16` | `hematologic+pulmonary+neurologic` |
| `axitinib` | `GBM` | `57999` (`1`) | `5` (`2`/`0`/`1`/`2`/`0`) | `15` | `0` | `0` | `0` | `0` | `0` | `NONE` |
| `vorinostat` | `GBM` | `65536` (`1`) | `14` (`10`/`0`/`3`/`0`/`0`) | `15` | `769` | `0` | `0` | `188` | `0` | `hematologic+pulmonary` |
| `aspirin` | `GBM` | `65536` (`1`) | `2` (`0`/`0`/`1`/`0`/`0`) | `15` | `0` | `0` | `0` | `51834` | `27237` | `pulmonary+neurologic` |
| `everolimus` | `KRAS_NSCLC` | `10922` (`0`) | `21` (`14`/`0`/`4`/`0`/`0`) | `15` | `559` | `0` | `0` | `1324` | `0` | `hematologic+pulmonary` |
| `erlotinib` | `KRAS_NSCLC` | `57671` (`1`) | `463` (`10`/`0`/`5`/`0`/`0`) | `15` | `694` | `0` | `0` | `1389` | `0` | `hematologic+pulmonary` |
| `bortezomib` | `KRAS_NSCLC` | `53302` (`1`) | `29` (`13`/`0`/`4`/`2`/`0`) | `15` | `4562` | `0` | `0` | `1684` | `1999` | `hematologic+pulmonary+neurologic` |
| `lapatinib` | `GBM` | `18568` (`0`) | `7` (`6`/`1`/`0`/`0`/`0`) | `15` | `647` | `0` | `0` | `287` | `0` | `hematologic+pulmonary` |
| `acetylcysteine` | `GBM` | `65536` (`1`) | `2` (`0`/`1`/`1`/`0`/`0`) | `15` | `0` | `0` | `0` | `1609` | `0` | `pulmonary` |
| `regorafenib` | `GBM` | `47622` (`1`) | `8` (`6`/`2`/`0`/`0`/`1`) | `15` | `0` | `0` | `0` | `0` | `0` | `NONE` |
| `sirolimus` | `KRAS_NSCLC` | `10922` (`0`) | `47` (`14`/`0`/`4`/`1`/`0`) | `15` | `396` | `0` | `0` | `531` | `0` | `hematologic+pulmonary` |

- **Additional 10 Multi-Cohort CT.gov Snapshots Parsed in OM-2 (`Section 1B`):** `erlotinib` PDAC (`91` trials, `12` comp, `1` P3), `regorafenib` PDAC (`8`), `imatinib` GBM (`14`, `11` comp, `2` P3), `erlotinib` GBM (`24`), `sirolimus` GBM (`43`), `romidepsin` NSCLC (`4`), `ceritinib` NSCLC (`31`, `1` P3), `aspirin` NSCLC (`8`, `2` P3), `vorinostat` NSCLC (`7`), `lapatinib` NSCLC (`6`).

### 3.3 Combination & Clinical Comparator Classification (`data/sealed/M5_CLINICAL_AUDIT.tsv` Section 2)

- **Direct `M3_ESCAPE_PROOFS.tsv` Ingestion (`v2.1.0`):** `src/obio_escape_sat.om` now refuses to clobber `data/sealed/M3_ESCAPE_PROOFS.tsv` during `--neg-drop` or `--neg-non-systemic`, so `src/obio_clinical_audit.om` parses all `9/9` `ACTIVE_FDA_SYSTEMIC` cut-sets directly from `data/sealed/M3_ESCAPE_PROOFS.tsv` (`m3_tsv_cutsets=9`, `source=M3_TSV_PARSED` on all `9` rows).
- **Registry Classification Summary (`17` audited entries):**
  - **`NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`10`):** All `9/9` `v2.1.0` M3 systemic triplets that are escape-closed under the modeled bypass graph (`0` ClinicalTrials.gov combination studies each) plus M4 Slate #10 comparator `lapatinib + sirolimus` in NSCLC (`1` `UNKNOWN` multi-arm basket trial `NCT04591431`, `0` completed/terminated dedicated trials).
  - **`VALIDATED_CLINICAL_STANDARD` (`6`):** `erlotinib` NSCLC (`463`), `erlotinib` PDAC (`91`), `ceritinib` NSCLC (`31`), `regorafenib` GBM (`8`, `GBM_BBB_PASS`), `erlotinib + sirolimus` GBM (`4` completed trials including `NCT00672243`, `NCT00509431`; honestly flagged `GBM_BBB_FAIL_BELOW_32768` because `sirolimus` `cns_mpo_q16=10922 < 32768`), and `imatinib` GBM (`14` trials including `NCT00154375`, `NCT03632135`; honestly flagged `GBM_BBB_FAIL_BELOW_32768` because `imatinib` `cns_mpo_q16=25777 < 32768`, matching its exclusion from `v2.1.0` GBM cut-sets).
  - **`FAILED_TRIAL_AUTOPSY` (`1`):** `bortezomib + erlotinib` NSCLC (`1` terminated Phase 2 trial `NCT00283634`, 2-way `hematologic+pulmonary` overlap).
- **Safety & BBB Gates on M3 Triplets:** `0/9` trigger 3-way organ-class hard rejection (`max_organ_overlap <= 2` across all `9`); `3/9` cut-sets (`PDAC` `trametinib+romidepsin+ceritinib`, `PDAC` `trametinib+romidepsin+imatinib`, `KRAS_NSCLC` `aspirin+romidepsin+ceritinib`) have `NO_SHARED_OVERLAP`; `6/9` M3 cut-sets plus `3` comparators (`stagger_flagged=9` total) flag `STAGGER_SCHED_REQUIRED` on 2-way overlap; `3/3` GBM M3 cut-sets pass `GBM_BBB_PASS` (`min_bbb_q16 = 57999 >= 32768`).

### 3.4 M5B Mandatory CLI Negative Controls (`2/2 PASS`, `M5_CLINICAL_AUDIT.tsv` Untouched)
- `./build/obio_clinical_audit --neg-tox` -> **`rc=67`**: `OBIO_CLINICAL_NEG_TOX_REJECTED synthetic_3way_overlap=3 class=hematologic gate=HARD_REJECT_3WAY_OVERLAP rc=67`
- `./build/obio_clinical_audit --neg-bbb` -> **`rc=68`**: `OBIO_CLINICAL_NEG_BBB_REJECTED cohort=GBM min_bbb_q16=16384 floor_q16=32768 gate=GBM_BBB_FAIL_BELOW_32768 rc=68`

---

## 4. Artifact SHA-256 Digests & Reproducible Verification Commands

- `scripts/fetch_clinical_fda.sh`: `ce929ba6fc94d9db1caa0684e3774cbbe69cd17ccab5f942e00f680a4b95ffab`
- `data/raw/CLINICAL_SHA256SUMS.txt`: `070d4d924b528a64da67b300076fa5bbc0940a1fd79015a6d0ec8693a94390b8` (`79/79 OK`)
- `src/obio_struct_dock.om`: `0b8cad8128ae1529c34429c28643f016d2eee6c4bc18f76bfd696dbb99fac052`
- `build/obio_struct_dock`: `82464b1ab5285433af1d58486bb2d53b2a36048c8a602a26f28b8a527eb27211`
- `data/sealed/M5_STRUCT_DOCK.tsv`: `d305ad71ca942d45975d6783bf83ed1596bd84b2b9db5cc3ac4bd8e7d10e6204`
- `src/obio_clinical_audit.om`: `1b00741c3a1c601166e9678825a0a4d3bede4f9ebf3c2bebbeb579aa0053d7a6`
- `build/obio_clinical_audit`: `7f7c5324cb6c611b6b0e0925c7ac548931adcddff03471f93c7d20abc999ebc6`
- `data/sealed/M5_CLINICAL_AUDIT.tsv`: `0ab332606d9cf5ea0b5e8952c9b5ba1af0db4d3ac814e3c9058f63585531d152`

```sh
(cd data/raw && sha256sum -c CLINICAL_SHA256SUMS.txt)
timeout --kill-after=10s 60s ~/.local/bin/omega-inspector scan --strict --json src/obio_struct_dock.om
timeout --kill-after=10s 60s ~/.local/bin/omega-inspector scan --strict --json src/obio_clinical_audit.om
timeout --kill-after=10s 60s ~/omega-mv/seed/out/omc < src/obio_struct_dock.om > build/obio_struct_dock.tmp && chmod +x build/obio_struct_dock.tmp && mv -f build/obio_struct_dock.tmp build/obio_struct_dock
timeout --kill-after=10s 60s ~/omega-mv/seed/out/omc < src/obio_clinical_audit.om > build/obio_clinical_audit.tmp && chmod +x build/obio_clinical_audit.tmp && mv -f build/obio_clinical_audit.tmp build/obio_clinical_audit
timeout --kill-after=10s 60s ./build/obio_struct_dock
timeout --kill-after=10s 60s ./build/obio_struct_dock --neg-decoy   # expects rc=66
timeout --kill-after=10s 60s ./build/obio_struct_dock --neg-shift   # expects rc=69
timeout --kill-after=10s 60s ./build/obio_clinical_audit
timeout --kill-after=10s 60s ./build/obio_clinical_audit --neg-tox  # expects rc=67
timeout --kill-after=10s 60s ./build/obio_clinical_audit --neg-bbb  # expects rc=68
node ~/workspace/omega-harness/cli/dist/receipt-lint-cli.js check docs/WETLAB_PROTOCOL_DOSSIER.md docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md
```
