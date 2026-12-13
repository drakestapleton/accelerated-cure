# Accelerated Cure: Open Computational Assay Prioritization Catalog & Preclinical Dossier

- **Repository:** `accelerated-cure` (`Accelerated Cure / Omega-Bio`)
- **Date:** 2026-12-12 (`v2.1.0` Systemic-Human FDA Upgrade)
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Upstream Sealed Inputs:** `specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv`, `data/sealed/M2_TRAIN_CANDIDATES.tsv`, `data/sealed/M3_ESCAPE_PROOFS.tsv`, `data/sealed/M3_ADAPTIVE_TRAJECTORIES.tsv`, `data/sealed/M4_ACTIVE_LAB_SLATE.tsv`, `data/sealed/M5_STRUCT_DOCK.tsv`, `data/sealed/M5_CLINICAL_AUDIT.tsv`, `data/sealed/V2_SELECTIVITY_AUDIT.tsv`, `data/sealed/V2_INTERVAL_FLUX_PK.tsv`
- **Status:** Open Computational Benchmark Catalog (Pre-Experimental; Independent Laboratory Validation Required; Evidentia `CONDITIONAL` on `OPEN_WETLAB_PREREQUISITE`)

> **Important Scientific & Safety Notice:** Every candidate drug pair, triplet, structural pocket score, active-learning rank, and checkerboard matrix layout in this document is strictly an **open computational research benchmark** derived from public cancer genomics (Broad DepMap 24Q4, PRISM 19Q4, NIH/NCI-ALMANAC), public 3D structures (RCSB PDB), and public clinical/pharmacovigilance registries (ClinicalTrials.gov API v2, OpenFDA FAERS). **Nothing in this dossier is medical advice, clinical guidance, or a validated therapeutic protocol.** All outputs require independent biosafety-compliant in vitro wet-lab validation, preclinical pharmacology/toxicology studies, and regulated human clinical trials before any patient-facing application.

**What this unlocks:** Instead of starting preclinical combination screening from unstructured intuition or opaque notebooks, any independent oncology laboratory can pull a single reproducible catalog linking verified DepMap 24Q4 human cancer cell-line IDs, formally certified `ACTIVE_FDA_SYSTEMIC` M3 combinations that are escape-closed under the modeled bypass graph, M4 active-learning information-gain ranks (`6.59x` faster hypothesis narrowing on NCI-ALMANAC), M5A 3D PDB pocket geometry and CNS-MPO checks, M5B live ClinicalTrials.gov plus OpenFDA FAERS overlap flags, and v2.1 pan-essential collateral selectivity and hypoxic-core PK bounds. Every failure mode, steric constraint, pan-essential collateral risk, and overlapping organ toxicity flag is printed alongside every candidate so laboratories can test both positive leads and falsification controls on the same plates.

---

## 1. Verified DepMap 24Q4 Human Cancer Cell-Line Panel

All recommended assay panels use publicly cataloged human cancer cell lines verified directly in `data/raw/depmap_Model.csv` and `data/raw/depmap_OmicsSomaticMutations.csv` (Broad DepMap 24Q4, CC BY 4.0). Driver mutation annotations below are extracted directly from the repository's SHA-256-locked somatic mutation table.

| Anchor Cohort | DepMap `ModelID` | Cell Line | RRID (Cellosaurus) | Oncotree Subtype | Verified Somatic Drivers (DepMap 24Q4) | Structural / Assay Alignment |
|---|---|---|---|---|---|---|
| `PDAC` | `ACH-000164` | `PANC-1` | `CVCL_0480` | Pancreatic Adenocarcinoma (`PAAD`) | `KRAS p.G12D`, `TP53 p.R273H` | Matches `7RPZ` (`KRAS_G12D`) pocket benchmark |
| `PDAC` | `ACH-000601` | `MIA PaCa-2` | `CVCL_0428` | Pancreatic Adenocarcinoma (`PAAD`) | `KRAS p.G12C`, `TP53 p.R248W` | Matches `6OIM` (`KRAS_G12C`) pocket benchmark |
| `PDAC` | `ACH-000094` | `HPAF-II` | `CVCL_0313` | Pancreatic Adenocarcinoma (`PAAD`) | `KRAS p.G12D`, `TP53 p.P151S` | Primary PDAC `KRAS_G12D` replication line |
| `PDAC` | `ACH-000023` | `PA-TU-8988T` | `CVCL_1847` | Pancreatic Adenocarcinoma (`PAAD`) | `KRAS p.G12V`, `TP53 p.R282W` | Patient-grouped sibling with `PA-TU-8988S` (`ACH-000022`) |
| `GBM` | `ACH-000075` | `U-87 MG` | `CVCL_0022` | Glioblastoma (`GB`) | `PTEN` mutated | Standard CNS GBM benchmark line |
| `GBM` | `ACH-000571` | `T98G` | `CVCL_0556` | Glioblastoma (`GB`) | `PTEN p.L42R`, `TP53 p.M237I` | Temozolomide-resistant GBM comparator line |
| `GBM` | `ACH-000376` | `SF-295` | `CVCL_1690` | Glioblastoma (`GB`) | `PTEN p.R233Ter`, `TP53 p.R248Q` | Direct NCI-ALMANAC CNS panel overlap |
| `GBM` | `ACH-000232` | `U-251 MG` | `CVCL_0021` | Astrocytoma (`ASTR`) | High-grade glioma panel | Direct NCI-ALMANAC CNS panel overlap |
| `KRAS_NSCLC` | `ACH-000681` | `A549` | `CVCL_0023` | Lung Adenocarcinoma (`LUAD`) | `KRAS p.G12S` | Direct NCI-ALMANAC NSCLC panel overlap |
| `KRAS_NSCLC` | `ACH-000860` | `NCI-H358` | `CVCL_1559` | Lung Adenocarcinoma (`LUAD`) | `KRAS p.G12C`, `EGFR p.C307R` | Matches `6OIM` (`KRAS_G12C`) and `4HJO` (`EGFR`) |
| `KRAS_NSCLC` | `ACH-000900` | `NCI-H23` | `CVCL_1547` | Lung Adenocarcinoma (`LUAD`) | `KRAS p.G12C`, `TP53 p.M246I` | Direct NCI-ALMANAC NSCLC panel overlap |
| `KRAS_NSCLC` | `ACH-000861` | `HOP-62` | `CVCL_1285` | Lung Adenocarcinoma (`LUAD`) | `KRAS p.G12C`, `TP53` mutated | Direct NCI-ALMANAC NSCLC panel overlap |
| `KRAS_NSCLC` | `ACH-000463` | `NCI-H460` | `CVCL_0459` | Large Cell Lung Carcinoma (`LCLC`) | `KRAS p.Q61H` | Direct NCI-ALMANAC NSCLC panel overlap |

---

## 2. Standard 6x6 Checkerboard Matrix Design & Controls

To make cross-laboratory validation directly comparable to NIH/NCI-ALMANAC and Broad PRISM benchmarks, every candidate pair (M4 active-learning slate) and every M3 triplet (tested as pairwise 6x6 sub-matrices plus fixed sub-IC30 third-agent anchor plates) follows a standardized 6x6 viability checkerboard architecture.

### 2.1 Plate Geometry & Vehicle Controls
- **Grid Dimensions:** `6 x 6` dose-response checkerboard (`36` wells per biological replicate, `n >= 3` independent plates per cell line):
  - **Row 0 / Column 0:** `0` concentration vehicle control (`DMSO` held constant across every well at `<= 0.1% v/v` final concentration).
  - **Rows 1..5 (Drug A) & Columns 1..5 (Drug B):** `5` half-log (`3.16x`) or quarter-log serial dilutions centered on each compound's cell-line-specific single-agent `IC50` (determined first in a single-agent 9-point titration curve).
  - **Triplet Extension (M3 Cut-Sets):** Run all `3` pairwise `6 x 6` matrices (`A+B`, `A+C`, `B+C`) alongside a `6 x 6` `A+B` plate supplemented with fixed sub-cytotoxic `IC20` of Drug C, explicitly testing the M3 SAT drop-one-drug prediction (`data/sealed/M3_ESCAPE_PROOFS.tsv`, `DROP_ONE_NEG_CTRL`) that dropping any essential route re-opens tumor escape under the modeled bypass graph.
- **Required Plate Controls (Every Assay Plate):**
  1. **Negative Vehicle Control:** `0.1%` DMSO media-only wells (`>= 6` wells/plate) establishing `100%` baseline viability and `Z'-factor >= 0.50`.
  2. **Positive Cytotoxic Control:** Standard pan-active reference control (for example, staurosporine or bortezomib high-dose reference wells) defining `0%` viable-signal floor.
  3. **Cohort Reference Comparator:** Cohort-matched clinical benchmark from M5B (`erlotinib` for `PDAC`/`KRAS_NSCLC`, `regorafenib` or `temozolomide` for `GBM`).
  4. **Structural / Registry Negative Controls:** Macrocycle steric control (`sirolimus`, M5A `OVERSIZED_INCOMPATIBLE`, `123%` pocket fill, `cns_mpo_q16=10922` below GBM BBB floor) and terminated clinical autopsy control (`bortezomib + erlotinib` in NSCLC, `NCT00283634`).

### 2.2 Synergy Readout & Staggered-Schedule Arm
- **Primary Readout:** ATP luminescence or metabolic viability at `72 h` (paired with `0 h` seeding-day baseline `T0` to distinguish cytostasis from net cell kill per NCI-60 / NCI-ALMANAC convention).
- **Synergy Scoring:** Compute exact **Bliss Independence excess**, **Loewe Additivity**, and **NCI-ALMANAC ComboScore** (preregistered threshold `ComboScore >= +10.0` AND `PERCENTGROWTH <= 25.0%` from `specs/OBIO_PROTOCOL_V1.md`).
- **Staggered vs Co-Administered Arm (M3 + M5B Integration):** Whenever M5B flags `STAGGER_SCHED_REQUIRED` (2-way shared OpenFDA organ-class signal), test BOTH simultaneous (`t = 0 h`) exposure and a `24 h` staggered sequence (`Drug 1 at 0 h`, wash/add `Drug 2 at 24 h`) to evaluate whether efficacy is preserved while minimizing simultaneous overlapping toxicity, directly testing M3's alternating/adaptive control findings (`data/sealed/M3_ADAPTIVE_TRAJECTORIES.tsv` and `data/sealed/V2_ADAPTIVE_MUTATION.tsv`).

---

## 3. Milestone 3 Systemic-Human Triplets (Escape-Closed Under the Modeled Bypass Graph) Cross-Referenced with M5A & M5B

In `v2.1.0`, `src/obio_escape_sat.om` enforces `specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv` (`ROUTE_SYSTEMIC_HUMAN`, verified by `--neg-non-systemic rc=76`), restricting M3 cut-sets strictly to `ACTIVE_FDA_SYSTEMIC` human drugs and rejecting non-systemic, topical, agrochemical, veterinary, and non-US agents (`thiram`, `podophyllotoxin`, `trapidil`) as well as withdrawn accelerated approvals (`panobinostat`, `copanlisib`). All `9` formally certified minimal `UNSAT` triplets that are escape-closed under the modeled bypass graph (`data/sealed/M3_ESCAPE_PROOFS.tsv`, `docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md`) were parsed directly in Pure Seeded OM-2 (`m3_tsv_cutsets=9`) and audited against live ClinicalTrials.gov v2 combination queries (`ctgov_combo_*.json`), OpenFDA FAERS top-15 reaction terms (`openfda_*.json`), and M5A PRISM SMILES / 3D PDB pocket metrics (`data/sealed/M5_STRUCT_DOCK.tsv`).

| Priority Slot | Cohort | M3 Certified Systemic Triplet | M5B Registry Class (`CT.gov` Combo Trials) | M5B Max Organ Overlap & Classes | M5B Schedule Flag | M5B Min `cns_mpo_q16` & GBM BBB Gate | M5A Structural Fit Summary |
|---|---|---|---|---:|---|---|---|
| `M3-PDAC-1` | `PDAC` | `trametinib + romidepsin + ceritinib` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `1` (`NONE`) | `NO_SHARED_OVERLAP` | `19442` (`NA_NON_GBM`) | `3/3 COMPATIBLE_FIT` (`75%`, `73%`, `87%` fill) |
| `M3-PDAC-2` | `PDAC` | `trametinib + dasatinib + romidepsin` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `2` (`hematologic`) | `STAGGER_SCHED_REQUIRED` | `19442` (`NA_NON_GBM`) | `3/3 COMPATIBLE_FIT` (`75%`, `76%`, `73%` fill) |
| `M3-PDAC-3` | `PDAC` | `trametinib + romidepsin + imatinib` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `1` (`NONE`) | `NO_SHARED_OVERLAP` | `19442` (`NA_NON_GBM`) | `3/3 COMPATIBLE_FIT` (`75%`, `73%`, `85%` fill) |
| `M3-GBM-1` | `GBM` | `aspirin + belinostat + axitinib` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `2` (`pulmonary+neurologic`) | `STAGGER_SCHED_REQUIRED` | `57999` (`GBM_BBB_PASS`) | `3/3 COMPATIBLE_FIT`, `3/3 Ro5 PASS`, `MPO >= 5.31` |
| `M3-GBM-2` | `GBM` | `aspirin + axitinib + vorinostat` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `2` (`pulmonary`) | `STAGGER_SCHED_REQUIRED` | `57999` (`GBM_BBB_PASS`) | `3/3 COMPATIBLE_FIT`, `3/3 Ro5 PASS`, `MPO >= 5.31` |
| `M3-GBM-3` | `GBM` | `belinostat + axitinib + acetylcysteine` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `2` (`pulmonary`) | `STAGGER_SCHED_REQUIRED` | `57999` (`GBM_BBB_PASS`) | `3/3 COMPATIBLE_FIT`, `3/3 Ro5 PASS`, `MPO >= 5.31` |
| `M3-NSCLC-1` | `KRAS_NSCLC` | `romidepsin + sirolimus + ceritinib` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `2` (`hematologic`) | `STAGGER_SCHED_REQUIRED` | `10922` (`NA_NON_GBM`) | `2/3 COMPATIBLE_FIT`; `sirolimus` `OVERSIZED_INCOMPATIBLE` (`123%` of `6OIM`, macrocycle) |
| `M3-NSCLC-2` | `KRAS_NSCLC` | `aspirin + romidepsin + ceritinib` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `1` (`NONE`) | `NO_SHARED_OVERLAP` | `26432` (`NA_NON_GBM`) | `3/3 COMPATIBLE_FIT` (`29%`, `73%`, `87%` fill) |
| `M3-NSCLC-3` | `KRAS_NSCLC` | `everolimus + romidepsin + ceritinib` | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` (`0`) | `2` (`hematologic`) | `STAGGER_SCHED_REQUIRED` | `10922` (`NA_NON_GBM`) | `2/3 COMPATIBLE_FIT`; `everolimus` `OVERSIZED_INCOMPATIBLE` (`128%` of `6OIM`, macrocycle) |

### Key Prioritization Takeaways from M3 + M5A + M5B + v2.1 Selectivity & PK Audits
1. **Cleanest Zero-Overlap PDAC Leads (`M3-PDAC-1` & `M3-PDAC-3`):** Both `trametinib + romidepsin + ceritinib` and `trametinib + romidepsin + imatinib` clear `3/3 COMPATIBLE_FIT` in M5A and carry `0` shared top-15 OpenFDA organ-class overlaps in M5B (`NO_SHARED_OVERLAP`), with documented single-agent PDAC clinical experience (`17` trametinib trials, `4` romidepsin trials including `NCT01638533`, `3` ceritinib trials, `4` imatinib trials including `NCT00161213`) and `0` prior 3-drug clinical trials. Note that `data/sealed/V2_SELECTIVITY_AUDIT.tsv` flags `romidepsin` as `PAN_ESSENTIAL_COLLATERAL_HIGH` (`HDAC1/2`), so wet-lab assays MUST pair tumor killing with non-malignant human cell selectivity controls rather than assuming small-molecule AND-gate sparing (`UNVERIFIED_HYPOTHESIS`).
2. **Highest CNS-Exposure Systemic GBM Leads (`M3-GBM-2`, `M3-GBM-1`, & `M3-GBM-3`):** Replacing `v1` non-systemic agents (`thiram`, `podophyllotoxin`, `trapidil`) with `ACTIVE_FDA_SYSTEMIC` drugs produces `3/3` GBM triplets clearing `BBB >= 32768` (`min_bbb_q16 = 57999`, `MPO 5.31..6.00`, `Ro5 = 0` violations) and `0` 3-way organ collisions. Notably, `vorinostat` (`14` GBM trials, `10` completed including `NCT00641706`), `axitinib` (`5` GBM trials, `2` completed including `NCT01562197`, `NCT03291314`, `0` top-15 FAERS flags), and `belinostat` (`NCT02137759` completed Phase 2 GBM) all have prior human GBM clinical trial records, making `M3-GBM-2` (`aspirin + axitinib + vorinostat`, single 2-way `pulmonary` stagger flag) the cleanest GBM systemic benchmark triplet. Notice also that `data/sealed/V2_INTERVAL_FLUX_PK.tsv` classifies `M3-GBM-1` and `M3-GBM-2` as `INCONCLUSIVE` at mid-perivascular compartment depth (`[-0.143695, +0.001381]` crossing `0`) and all `9/9` triplets as non-contracting in hypoxic cores, prioritizing 3D spheroid / hypoxic-core PK validation.
3. **Zero-Overlap vs Macrocycle Staggered Leads in KRAS-NSCLC (`M3-NSCLC-2`, `M3-NSCLC-1`, `M3-NSCLC-3`):** `M3-NSCLC-2` (`aspirin + romidepsin + ceritinib`) achieves `3/3 COMPATIBLE_FIT` and `NO_SHARED_OVERLAP`, whereas `M3-NSCLC-1` (`sirolimus`) and `M3-NSCLC-3` (`everolimus`) carry a 2-way `hematologic` stagger flag (`STAGGER_SCHED_REQUIRED`) plus documented macrocycle size flags (`OVERSIZED_INCOMPATIBLE` against the compact `6OIM` small-molecule pocket, reflecting FKBP12-mediated allosteric mTOR inhibition rather than canonical kinase ATP-pocket binding) and `14` completed NSCLC trials each for `sirolimus` and `everolimus`.

---

## 4. Milestone 4 Active-Learning Top-12 Wet-Lab Slate (Expected Information Gain)

In Milestone 4 (`data/sealed/M4_ACTIVE_LAB_SLATE.tsv`), Omega's Pure-OM-2 Active Experiment Selector (`src/obio_active_lab.om`) narrowed `64` distinct mechanistic pathway-synergy hypotheses down to `|H| = 1` (`6.00 bits`) in `16` blinded NCI-ALMANAC assays versus `|H| = 34` (`0.91 bits`) for the matched Random Chooser (`6.59x` IG speedup at `B_q = 16`, `5.26x` at `B_q = 24`). All `12` ranked pairs below are distinct cross-pathway (`cross_pathway = 1`) FDA combinations verified bit-exact with `turing_score split`.

| M4 Rank | Cohort | Drug A | Drug B | Hypothesis Split (`k/m`) | `ig_microbits` | Cost | `ig_per_cost_ub` | Assay Priority & Registry Context |
|---:|---|---|---|---:|---:|---:|---:|---|
| `1` | `NCI60_SOLID` | `Celecoxib` | `Nilotinib` | `35/64` | `993,651` | `1` | `993,651` | Top pan-solid binary splitter (`~1 bit/assay`) |
| `2` | `NCI60_SOLID` | `Thalidomide` | `Paclitaxel` | `35/64` | `993,651` | `1` | `993,651` | Co-equal pan-solid maximum-entropy splitter |
| `3` | `NCI60_SOLID` | `Temozolomide` | `Celecoxib` | `16/38` | `981,941` | `1` | `981,941` | Alkylator + COX-2 inflammatory axis splitter |
| `4` | `NCI60_SOLID` | `Cisplatin` | `Temozolomide` | `12/29` | `978,449` | `1` | `978,449` | Dual DNA-damage cross-pathway benchmark |
| `5` | **`GBM`** | `Temozolomide` | `Sorafenib tosylate` | `10/19` | `998,001` | `2` | `499,000` | Highest single-assay IG (`0.998 bits`); test on `ACH-000571` (`T98G`) & `ACH-000376` (`SF-295`) |
| `6` | `NCI60_SOLID` | `Docetaxel` | `Celecoxib` | `2/15` | `566,510` | `1` | `566,510` | Taxane + COX-2 secondary discrimination pair |
| `7` | `NCI60_SOLID` | `Thalidomide` | `Temozolomide` | `2/15` | `566,510` | `1` | `566,510` | Secondary alkylator-immunomodulator check |
| `8` | `NCI60_SOLID` | `Vorinostat` | `Everolimus` | `2/13` | `619,382` | `1` | `619,382` | HDAC + mTOR epigenetic/PI3K cross-pathway pair |
| `9` | **`KRAS_NSCLC`** | `Vorinostat` | `Pazopanib hydrochloride` | `5/11` | `994,030` | `2` | `497,015` | High-IG (`0.994 bits`) HDAC + multi-RTK pair; test on `ACH-000681` (`A549`) & `ACH-000900` (`NCI-H23`) |
| `10` | `NCI60_SOLID` | `Sirolimus` | `Lapatinib ditosylate` | `1/7` | `591,673` | `1` | `591,673` | Audited in M5B (`NCT04591431` UNKNOWN basket; `NOVEL_UNTESTED`, 2-way `hematologic+pulmonary` overlap; sirolimus `OVERSIZED_INCOMPATIBLE` macrocycle control) |
| `11` | `NCI60_SOLID` | `Temozolomide` | `Docetaxel` | `1/6` | `650,022` | `1` | `650,022` | Alkylator + microtubule stabilizer refinement |
| `12` | `NCI60_SOLID` | `Sirolimus` | `Temozolomide` | `1/5` | `721,928` | `1` | `721,928` | mTOR + alkylator terminal hypothesis resolver |

---

## 5. Milestone 5A 3D PDB Co-Crystal Pocket Reference Metrics

All `6` real RCSB PDB co-crystal structures were parsed in exact integer milliangstroms (`mA`, `1 A = 1000 mA`) and Q16 scoring by Pure Seeded OM-2 `src/obio_struct_dock.om` (`data/sealed/M5_STRUCT_DOCK.tsv`), with `6/6 NATIVE_POSE_PASS`, `0` native clashes, and native poses strictly outscoring both `+/-1 A` rigid-body perturbations and `+15 A` outward decoys.

| PDB ID | True RCSB Target Protein | Native Ligand (`Res`, Chain) | Pocket Atoms (`Res`, Polar) | Pocket Vol (`A^3`) | Contacts (`vdW` / `HB` / `Cov`) | Native Score (`Q16`) | `1A` Perturb Best (`Q16`) | `+15A` Shift (`Q16`) | Decoy Clash (`Q16`) | Gate |
|---|---|---|---:|---:|---|---:|---:|---:|---:|---|
| `6OIM` | `KRAS_G12C` | `Sotorasib_AMG510` (`MOV`, `A`) | `140` (`27`, `51`) | `791` | `219` / `7` / `1` (`Cys12 SG-C25`) | `+1,169,408` | `+700,416` | `+8,192` | `-49,633,280` | `NATIVE_POSE_PASS` |
| `7RPZ` | `KRAS_G12D` | `MRTX1133` (`6IC`, `A`) | `157` (`27`, `59`) | `738` | `296` / `16` / `0` | `+1,931,264` | `+786,432` | `0` | `-44,345,344` | `NATIVE_POSE_PASS` |
| `4HJO` | `EGFR_TKD` | `Erlotinib` (`AQ4`, `A`) | `119` (`26`, `40`) | `648` | `187` / `3` / `0` | `+833,536` | `+391,168` | `-3,700,736` | `-47,757,312` | `NATIVE_POSE_PASS` |
| `5EHR` | `SHP2_PTPN11` | `SHP099` (`5OD`, `A`) | `129` (`25`, `54`) | `396` | `181` / `5` / `0` | `+1,028,096` | `+405,504` | `-13,971,456` | `-56,578,048` | `NATIVE_POSE_PASS` |
| `5L2I` | `CDK6` | `Palbociclib` (`LQQ`, `A`) | `122` (`25`, `43`) | `671` | `164` / `4` / `0` | `+808,960` | `+643,072` | `-11,094,016` | `-47,331,328` | `NATIVE_POSE_PASS` |
| `6GUE` | **`CDK2_CYCLINA`** | **`AZD5438`** (`FB8`, `A`) | `123` (`23`, `37`) | `490` | `155` / `7` / `0` | `+862,208` | `+583,680` | `-409,600` | `-49,381,376` | `NATIVE_POSE_PASS` |

> **Honest RCSB Metadata Correction (`pdb_6GUE.pdb`):** While `scripts/fetch_real_datasets.sh` originally commented `6GUE` as `WEE1 + Adavosertib`, direct inspection of the real downloaded RCSB PDB file `data/raw/pdb_6GUE.pdb` shows `HEADER / TITLE: "CDK2/CYCLINA IN COMPLEX WITH AZD5438"` with co-crystal ligand `FB8` (`26` heavy atoms, chain `A`). Both `data/sealed/M5_STRUCT_DOCK.tsv` and this dossier record the true RCSB target (`CDK2_CYCLINA`) and ligand (`AZD5438 / FB8`) honestly as a kinase ATP-pocket reference (`490 A^3`).

---

## 6. Milestone 5B Clinical Benchmark & Failed-Trial Autopsy Comparators

Running the exact same Pure-OM-2 ClinicalTrials.gov v2 + OpenFDA FAERS auditor (`src/obio_clinical_audit.om`) over clinical comparators from our `16`-compound `v2.1.0` systemic panel yields three empirical calibration anchors for wet-lab assay interpretation:

| Cohort | Comparator Regimen | `CT.gov` Trials (`Comp` / `Rec` / `Term` / `Wdr`) | M5B Registry Class | M5B Overlap & BBB Flags | Concrete Clinical Autopsy & Benchmark Lesson |
|---|---|---:|---|---|---|
| `KRAS_NSCLC` | `erlotinib` | `463` (`10` / `0` / `5` / `0`) | `VALIDATED_CLINICAL_STANDARD` | `NO_SHARED_OVERLAP`, `bbb=57671` | Established EGFR TKI reference; exact `4HJO` co-crystal control (`29` heavy, `7` polar) |
| `PDAC` | `erlotinib` | `91` (`12` / `0` / `5` / `0`, `1` P3) | `VALIDATED_CLINICAL_STANDARD` | `NO_SHARED_OVERLAP`, `bbb=57671` | FDA-approved PDAC comparator (gemcitabine+erlotinib benchmark) |
| `KRAS_NSCLC` | `ceritinib` | `31` (`9` / `1` / `4` / `0`, `1` P3) | `VALIDATED_CLINICAL_STANDARD` | `NO_SHARED_OVERLAP`, `bbb=30692` | Established RTK benchmark (`87%` fill in `4HJO`) |
| `GBM` | `regorafenib` | `8` (`6` / `2` / `0` / `0`, `1` P3) | `VALIDATED_CLINICAL_STANDARD` | `NO_SHARED_OVERLAP`, `bbb=47622` (`GBM_BBB_PASS`) | REGOMA Phase 2/3 GBM benchmark passing both pocket fit (`76%`) and BBB floor |
| `GBM` | `erlotinib + sirolimus` | `4` (`4` / `0` / `0` / `0`) | `VALIDATED_CLINICAL_STANDARD` | `STAGGER_SCHED_REQUIRED` (`hematologic+pulmonary`), **`GBM_BBB_FAIL_BELOW_32768`** (`10922`) | Completed GBM trials (`NCT00672243`, `NCT00509431`), yet M5A+M5B expose why durable CNS efficacy stalled: `sirolimus` is an oversized macrocycle (`914 Da`, `3` Ro5 viol, `cns_mpo_q16=10922 < 32768`) with 2-way `hematologic+pulmonary` overlap |
| `KRAS_NSCLC` | `bortezomib + erlotinib` | `1` (`0` / `0` / `1` / `0`) | **`FAILED_TRIAL_AUTOPSY`** | `STAGGER_SCHED_REQUIRED` (`hematologic+pulmonary`), `bbb=53302` | Terminated Phase 2 NSCLC trial (`NCT00283634`) with heavy 2-way FAERS `hematologic` (`4562` + `694`) and `pulmonary` (`1684` + `1389`) burden |
| `GBM` | `imatinib` | `14` (`11` / `0` / `3` / `0`, `2` P3) | `VALIDATED_CLINICAL_STANDARD` | `NO_SHARED_OVERLAP`, **`GBM_BBB_FAIL_BELOW_32768`** (`25777`) | Extensively trialed in GBM (`NCT00154375`, `NCT03632135` Phase 3; `NCT00171938` terminated Phase 2), yet M5A+M5B honestly flag CNS-MPO `25777 < 32768`, consistent with P-gp efflux and poor CNS penetration that excluded `imatinib` from `v2.1.0` GBM cut-sets |
| `KRAS_NSCLC` | `lapatinib + sirolimus` | `1` (`0` / `0` / `0` / `0`) | `NOVEL_UNTESTED_REPURPOSING_CANDIDATE` | `STAGGER_SCHED_REQUIRED` (`hematologic+pulmonary`), `bbb=10922` | M4 Slate #10; sole CT.gov match is multi-arm `UNKNOWN` basket study (`NCT04591431`), no dedicated completed NSCLC trial |

---

## 7. Scientific Boundary & Independent Validation Requirement

All findings in this catalog are **computational benchmarks** generated deterministically from frozen public datasets (`DepMap 24Q4`, `PRISM 19Q4`, `NCI-ALMANAC`, `RCSB PDB`, `ClinicalTrials.gov API v2`, and `OpenFDA FAERS`). No wet-lab experiments, animal studies, or human clinical interventions have been conducted by this repository; all Evidentia `OMEC01` certificates remain explicitly `CONDITIONAL` on `OPEN_WETLAB_PREREQUISITE`. Independent academic or clinical-research laboratories evaluating any combination in this catalog must apply institutional biosafety approvals, cell-line STR authentication, mycoplasma testing, full single-agent and combination dose-response validation, non-malignant selectivity controls, hypoxic-core PK verification, and independent toxicological review.
