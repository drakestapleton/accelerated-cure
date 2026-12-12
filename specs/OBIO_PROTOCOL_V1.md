# OBIO Protocol v1: Preregistered Turing Gain & Anti-Leakage Measurement Profile

- **Project:** Accelerated Cure (`accelerated-cure`)
- **Status:** Preregistered BEFORE any model construction, screening score tuning, or holdout evaluation (Milestone 1).
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Arithmetic Standard:** Exact 64-bit signed integer fixed-point (`Q16`: `1.0 = 65536`; `1 Turing = 1 bit = 1,000,000 micro-bits (ub)`) matching `turing_score.om` (`ty_core_lib.om`). Zero floating-point drift across nodes.

---

## 1. Anchor Disease Cohorts (Real Public Experimental Data Only)

All records come exclusively from SHA-256-pinned public experimental human cancer datasets (zero synthetic training or evaluation labels):

| Cohort | Code | Primary Experimental Ground Truth |
|---|---|---|
| **Pancreatic Ductal Adenocarcinoma** | `PDAC` | DepMap 24Q4 CRISPR + Mutations + RNA-seq; Broad PRISM 19Q4 drug viability |
| **Glioblastoma / Diffuse Glioma** | `GBM` | DepMap 24Q4 CRISPR + Mutations + RNA-seq; Broad PRISM 19Q4; NCI-ALMANAC CNS panel (`SF-268`, `SF-295`, `SF-539`, `SNB-19`, `SNB-75`, `U251`) |
| **KRAS-Mutant Non-Small Cell Lung Cancer** | `KRAS_NSCLC` | DepMap 24Q4 CRISPR + `KRAS` somatic mutations + RNA-seq; Broad PRISM 19Q4; NCI-ALMANAC NSCLC panel (`A549/ATCC`, `HOP-62`, `NCI-H23`, `NCI-H460`, etc.) |
| **Reference Non-Anchor Lineage Panel** | `REF_OTHER` | DepMap 24Q4 + PRISM 19Q4 + NCI-ALMANAC non-anchor human tumor lineages used strictly for tumor-selectivity contrast and out-of-lineage transfer checks |

---

## 2. Declared Shared Background `G`

The fixed shared background `G` available to all baselines and candidate hypotheses consists strictly of:
1. Pinned Pure-OM-2 compiler (`TOOLCHAIN_PIN.sha256`), `turing_score.om` Q16 KT add-1/2 scorer, and the `OBIO01` binary schema (`specs/OBIO_BINARY_FORMAT.md`).
2. Public gene-symbol dictionary (128 curated oncology, bypass-kinase, DNA-repair, metabolic, immune, differentiation-attractor, and control genes).
3. Training-split partitions (`SPLIT_TRAIN = 0`) of DepMap 24Q4, PRISM 19Q4, and NCI-ALMANAC ONLY.

Any use of `SPLIT_SEALED_HOLDOUT = 1` records during hypothesis construction, parameter fitting, threshold selection, or feature filtering invalidates the measurement (`test_query_history` MUST remain `NONE` until Milestone 4 single-shot scoring).

---

## 3. Disjoint Sealing Policy (Zero Scaffold / Cell-Line Leakage)

To defeat the classic biomedical ML leakage failure mode (predicting a drug pair on a cell line already seen during training):
1. **Patient-Disjoint Cell-Line Split (`split_cell`):** Every DepMap model is grouped by its biological `PatientID` (falling back to `ModelID` only if `PatientID` is empty) so sibling lines derived from the same patient (such as `PA-TU-8988S`/`PA-TU-8988T` or `GOS-3`/`U343`) NEVER cross the train/holdout boundary. Each `PatientID` is deterministically hashed via FNV-64 (`seed = 0xcbf29ce484222325`) modulo 5: hash bucket `4` (`~20%`) is sealed into `SPLIT_SEALED_HOLDOUT = 1`; buckets `0..3` (`~80%`) form `SPLIT_TRAIN = 0`. Stratification guarantees every anchor cancer (`PDAC`, `GBM`, `KRAS_NSCLC`) has non-empty held-out patients and cell lines.
2. **NCI-ALMANAC Drug-Pair + Cell-Line Disjoint Split (`split_combo`):** Every unique `(NSC_A, NSC_B)` unordered drug pair is deterministically hashed modulo 5 (`bucket == 4` -> held-out drug pair). Any NCI-ALMANAC record where EITHER the cell line is held out OR the drug pair is held out is assigned `SPLIT_SEALED_HOLDOUT = 1`. Training models NEVER observe a held-out cell line OR a held-out drug pair.
3. **Cryptographic Freeze:** Immediately after `obio_ingest` builds `data/sealed/obio_cohort.bin`, `data/sealed/HOLDOUT_COMMITMENT.sha256` records the exact SHA-256 of the sealed holdout binary shard (`data/sealed/obio_holdout_only.bin`) and is committed in Milestone 1 before Milestones 2, 3, or 4 begin.

---

## 4. Preregistered Prediction Tasks & Baselines `B`

### Task T1: High-Synergy Cancer Drug Combination Identification (NCI-ALMANAC Sealed Holdout)
- **Target Binary Label `y = 1`:** Observed mean experimental `COMBOSCORE >= +10.0` (standard NCI-ALMANAC positive synergy threshold; `Q16 >= 655360`) AND strong tumor growth arrest (`mean PERCENTGROWTH <= 25.0%`), indicating genuine supra-additive combination efficacy rather than noise.
- **Primary Baseline `B1` (Empirical Additive Single-Agent Prior):** Predicts positive synergy strictly from training-split marginal positive rate `p_train` (and calibrated Bliss/single-agent additive predictor `B2`, plus uniform `p = 0.5` sensitivity baseline `B0`).

### Task T2: Selective Tumor Vulnerability / Drug Repurposing Sensitivity (PRISM + DepMap Sealed Cell-Line Holdout)
- **Target Binary Label `y = 1`:** Observed PRISM drug viability `log2_fold_change <= -1.0` (`Q16 <= -65536`, >50% tumor viability reduction) on a held-out PDAC, GBM, or KRAS-mutant NSCLC cell line.
- **Primary Baselines:** Uniform `B0` (`p = 0.5`), training empirical marginal rate `B1`, and tissue-lineage-only marginal rate `B2`.

---

## 5. Rule Description-Length Grammar `L(M | G)` & Budgets

Every frozen candidate rule `M` pays explicit complexity rent in bits before scoring:
- `16 bits` per active pathway/cut-set clause or gene-target rule term;
- `16 bits` per learned integer threshold or Q16 weight parameter;
- `8 bits` per logical combinator (`AND`, `OR`, `NOT`, `IMPLIES`) or lineage condition.
- **Op Budget:** Maximum `65,536` integer operations per `(cell_line, drug_pair)` prediction (zero hidden search inside the frozen evaluator).
- **Reporting Fields:** Exact `L_B_bits`, `L_M_bits`, `L_D_given_B_ub`, `L_D_given_M_ub`, `T_ideal_ub`, `T_ideal` (in Turings), `T_specific = T_ideal / n`, and `baseline_sensitivity` (`T_vs_uniform`, `T_vs_empirical`, `T_vs_additive`).

---

## 6. Mandatory Negative Controls (Zero Cheating)

Every Milestone 4 evaluation receipt MUST pass and preserve:
1. **Lemma 2 Memorizer Control:** Memorizing training outcomes with `L(M_mem | G) > L(B | G)` and defaulting to `B` on unseen `D` MUST yield `T_ideal <= 0`.
2. **Shuffled-Label Null Control:** Scoring the frozen rule against a deterministic permutation of sealed holdout labels MUST yield `T_ideal <= 0`.
3. **Single-Drug / Non-Synergistic Decoy Control:** Dropping the bypass-blocking second drug in an escape-proof pair MUST degrade predicted synergy and expose a SAT escape counterexample.
4. **Counterexample Preservation:** If any cohort or task yields `T_ideal <= 0`, record the honest negative score and smallest counterexample without retuning on `D`.
