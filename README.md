# Accelerated Cure

**Open, formally verified, bare-silicon cancer cure research in Pure Seeded Omega (`OM-2`) and Lean 4.**

## What This Unlocks

Most preclinical cancer discoveries fail when they reach a wet lab or clinical trial because of subtle data leakage, single-target pathway bypass, and unverified pipelines. **Accelerated Cure** works like an open wind tunnel for cancer therapy combinations: it ingests real public human cancer genetics, CRISPR knockouts, RNA expression, and drug-combination screens into a leak-proof binary vault, screens multi-target cut-sets and cell-state reprogramming perturbations on bare-metal DGX Spark Blackwell GB10 silicon, proves escape-closure and safety invariants in Lean 4, scores hypotheses once on cryptographically sealed unseen lab outcomes in Turings, and publishes free-to-view, wet-lab-ready validation dossiers for humanity.

Read our full founding charter in [MISSION.md](MISSION.md).

## Honest Scope & Scientific Boundary

Lean 4 proofs in this repository certify formal safety, logic-gated escape-closure, and dynamical stability invariants inside explicit biological models grounded in real public human cancer data. Computational proofs and sealed retrospective benchmarks do not replace wet-lab assays or clinical trials. Every output is packaged with exact provenance, negative controls, and reproducible protocols so independent laboratories can validate or falsify each candidate directly.

## Anchor Cancer Frontiers (Real Public Experimental Datasets)

| Disease Target | Primary Biological Failure Mode | Ground-Truth Datasets (Pinned SHA-256) |
|---|---|---|
| **Pancreatic Ductal Adenocarcinoma (PDAC)** | `KRAS`/`TP53`/`CDKN2A`/`SMAD4` bypass loops, autophagy survival, desmoplastic resistance | Broad DepMap 24Q4 (CRISPR, Mutations, RNA-seq), Broad PRISM 19Q4, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`7RPZ`, `5EHR`) |
| **Glioblastoma (GBM)** | `EGFR`/`PDGFRA`/`MET` receptor co-activation, `PTEN`/`PI3K` escape, `SOX2`/`OLIG2` stem-cell attractor, blood-brain barrier | Broad DepMap 24Q4, Broad PRISM 19Q4, NIH NCI-ALMANAC CNS panel, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`4HJO`, `5L2I`) |
| **KRAS-Mutant Lung Cancer (NSCLC)** | `KRAS G12C/D/V` + `SHP2`/`SOS1`/`EGFR` reactivation, `STK11`/`KEAP1` metabolic stress, mitotic escape | Broad DepMap 24Q4, Broad PRISM 19Q4, NIH NCI-ALMANAC NSCLC panel, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`6OIM`, `6GUE`) |

## Milestone Status

| Milestone | Scope | Status |
|---|---|---|
| **M1** | Open Charter, Real Public Cancer Data Vault (`OBIO01`), Patient-Disjoint Frozen Sealed Holdout | `PASS` ([M1 Receipt](docs/evidence/M1_VAULT_RECEIPT.md)) |
| **M2** | Bare-Silicon 48-SM GB10 (VFIO IPC) + 20-Core Grace NEON Synergy & Attractor Screener | `PASS` ([M2 Receipt](docs/evidence/M2_GB10_SCREEN_RECEIPT.md)) |
| **M3** | Pure-OM-2 CDCL+DRAT Escape-Proof Combo Synthesis, Adaptive Control & Lean 4.36.0 Proofs | `PASS` ([M3 Receipt](docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md)) |
| **M4** | Single-Shot Sealed Turing Gain Benchmark (`turing_score.om`) & Active Wet-Lab Selection | `IN_PROGRESS` |
| **M5** | 3D RCSB PDB Pocket Audit, ClinicalTrials.gov Autopsy, OpenFDA Toxicity & Wet-Lab Dossier | `NOT_RUN` |
| **M6** | 672-Byte `OMSC01` Capsule, Master Audit Gate, Interplane/GitHub Landing & Discovery Board | `NOT_RUN` |

## License

Licensed under `Apache-2.0 WITH LLVM-exception` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). All datasets remain under their respective upstream open licenses (Broad DepMap CC BY 4.0, NIH NCI-ALMANAC public domain, RCSB PDB CC0).
