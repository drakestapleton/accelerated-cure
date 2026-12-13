# Accelerated Cure

**Open, formally verified, bare-silicon cancer cure research in Pure Seeded Omega (`OM-2`), Omega Evidentia (`OMEV01`/`OMEC01`), and Lean 4.**

## What This Unlocks

Most preclinical cancer discoveries fail when they reach a wet lab or clinical trial because of subtle data leakage, single-target pathway bypass, binary toy models, and unverified pipelines. **Accelerated Cure** works like an open wind tunnel for cancer therapy combinations: it ingests real public human cancer genetics, CRISPR knockouts, RNA expression, and drug-combination screens into a leak-proof binary vault, screens multi-target cut-sets and cell-state reprogramming perturbations on bare-metal DGX Spark Blackwell GB10 silicon, verifies escape-closure, continuous Hill-flux intervals, open-world co-essential modules, and lineage-selectivity bounds via **Omega Evidentia** (`OMEV01` + `OMEC01` 3-axis certificates) dual-checked against Lean 4, scores hypotheses once on cryptographically sealed unseen lab outcomes in Turings, and publishes free-to-view, wet-lab-ready validation dossiers for humanity.

Read our full founding charter in [MISSION.md](MISSION.md).

## Honest Scope & Scientific Boundary

Formal proofs in this repository certify mathematical safety, escape-closure, outward-rounded interval contraction, and bounded-mutation stability invariants inside explicit biological models grounded in real public human cancer data. Computational proofs and sealed retrospective benchmarks do not replace wet-lab assays or clinical trials. Under Accelerated Cure v2, all 5 core scientific critiques (`CRIT-01` through `CRIT-05` in [specs/CRITIQUES_V2.tsv](specs/CRITIQUES_V2.tsv)) are registered with explicit empirical boundaries and all 5 remain `OPEN_WETLAB_PREREQUISITE`, so every Evidentia `OMEC01` certificate carries `conditional=CONDITIONAL` until wet-lab validation completes. Negative and inconclusive findings (including hypoxic-core PK failure and threshold-crossing intervals) are preserved as first-class `CONTRADICTED` and `INCONCLUSIVE` Evidentia certificates.

## Anchor Cancer Frontiers (Real Public Experimental Datasets)

| Disease Target | Primary Biological Failure Mode | Ground-Truth Datasets (Pinned SHA-256) |
|---|---|---|
| **Pancreatic Ductal Adenocarcinoma (PDAC)** | `KRAS`/`TP53`/`CDKN2A`/`SMAD4` bypass loops, autophagy survival, desmoplastic resistance | Broad DepMap 24Q4 (CRISPR, Mutations, RNA-seq), Broad PRISM 19Q4, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`7RPZ`, `5EHR`) |
| **Glioblastoma (GBM)** | `EGFR`/`PDGFRA`/`MET` receptor co-activation, `PTEN`/`PI3K` escape, `SOX2`/`OLIG2` stem-cell attractor, blood-brain barrier | Broad DepMap 24Q4, Broad PRISM 19Q4, NIH NCI-ALMANAC CNS panel, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`4HJO`, `5L2I`) |
| **KRAS-Mutant Lung Cancer (NSCLC)** | `KRAS G12C/D/V` + `SHP2`/`SOS1`/`EGFR` reactivation, `STK11`/`KEAP1` metabolic stress, mitotic escape | Broad DepMap 24Q4, Broad PRISM 19Q4, NIH NCI-ALMANAC NSCLC panel, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`6OIM`, `6GUE` CDK2/Cyclin A) |

## Milestone Status (v1: Effect 100% (6 of 6) + v2 Omega Evidentia: PASS)

Defaults: `FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `payload_bytes=524288`, `gemm_shape=8192x64B_NVFP4_E2M1_OMMA_SF_SP_168128`, `NVIDIA_MODS=0`, `XID_DELTA=0`.
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]`, `broken-model negative controls: 14 refuted` (7 in `OmegaBioEscape.lean` + 7 in `OmegaBioV2Dual.lean` + `--neg-flip-ge-gt` `rc=81`).

| Release / Milestone | Scope | Status |
|---|---|---|
| **v1 M1** | Open Charter, Real Public Cancer Data Vault (`OBIO01`), Patient-Disjoint Frozen Sealed Holdout | `PASS` ([M1 Receipt](docs/evidence/M1_VAULT_RECEIPT.md)) |
| **v1 M2** | Bare-Silicon 48-SM GB10 (VFIO IPC, `983.96 TFLOP/s`, `0` parity diffs, `XID_DELTA=0`) + 20-Core Grace NEON Screener | `FULL_WORKLOAD_GPU_PASS` ([M2 Receipt](docs/evidence/M2_GB10_SCREEN_RECEIPT.md)) |
| **v1 M3** | Pure-OM-2 CDCL+DRAT Escape-Closed Combo Synthesis (Under Modeled Bypass Graph, `9/9` `ACTIVE_FDA_SYSTEMIC` Human Triplets, `--neg-non-systemic` `rc=76`), Adaptive Control & Lean 4.36.0 Proofs (`17` theorems, `7/7` broken-model negative controls refuted) | `PASS` ([M3 Receipt](docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md), [Systemic Whitelist](specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv)) |
| **v1 M4** | Single-Shot Sealed Turing Gain Benchmark (`T2A = +29,457.69` Turings, `6.59x` Active vs Random IG speedup, `7/7` controls) | `PASS` ([M4 Receipt](docs/evidence/M4_TURING_SEALED_RECEIPT.md)) |
| **v1 M5** | 3D RCSB PDB Pocket Audit (`6/6`), ClinicalTrials.gov v2 + OpenFDA Autopsy (`79/79` JSONs, `4/4` neg controls) & Wet-Lab Dossier | `PASS` ([M5 Receipt](docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md), [Wet-Lab Dossier](docs/WETLAB_PROTOCOL_DOSSIER.md)) |
| **v1 M6** | 672-byte `OMSC01` Proof Capsule (`omh08_x0=0x502038922fddaee6`), Master Audit Gate (`scripts/gate_all.sh`), `SHA256SUMS.txt` & Public Release | `PASS` ([Master Receipt](docs/evidence/OMEGA_BIO_MASTER_RECEIPT.md)) |
| **v2.1.0 (Omega Evidentia + Systemic FDA)** | Zero-fork external `omega-evidentia` verification (`specs/accelerated_cure_v2.espec` `15/15` `DUAL_VERIFIED`, `--neg-flip-ge-gt` `rc=81`), hard `ROUTE_SYSTEMIC_HUMAN` filter (`62` `ACTIVE_FDA_SYSTEMIC`, `2` withdrawn, `20` non-systemic/non-US rejected, `--neg-non-systemic` `rc=76`), `CRIT-01..05` open-world DepMap modules (`17,916` genes, `holdout_touched=0`), pan-essential selectivity audit (`5` v2.1 M3 systemic drugs flagged collateral-high), continuous Q28 Hill-flux intervals (`2/9` vascular interval-crossing forced `INCONCLUSIVE`), `189,114` ALMANAC train antagonism + 3-compartment hypoxic PK audit (`CONTRADICTED`), bounded-mutation adaptive steering (`246.3x` lower upper bound vs MTD), `8/8` `OMEC01` certificates (`conditional=CONDITIONAL`), live dataset-swap isolation (`rc=74` vs kernel `rc=0`) | `PASS` ([v2 Evidentia Receipt](docs/evidence/V2_EVIDENTIA_BENCHMARK_RECEIPT.md), [Critiques Registry](specs/CRITIQUES_V2.tsv)) |

## Reproducible Verification

```sh
# Run the complete end-to-end v1 (M1-M6) + v2 (Omega Evidentia) audit gate
bash scripts/gate_all.sh

# Verify repository integrity manifests
sha256sum -c SHA256SUMS.txt
sha256sum -c docs/evidence/SHA256SUMS.txt
```

## Public Repositories

- **Canonical Interplane Mirror (`git clone`):** https://interplane.io/drakestapleton/accelerated-cure.git/info/refs
- **GitHub Mirror:** https://github.com/drakestapleton/accelerated-cure
- **Verification Engine (`omega-evidentia`):** https://github.com/drakestapleton/omega-evidentia

## License

Licensed under `Apache-2.0 WITH LLVM-exception` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). All datasets remain under their respective upstream open licenses (Broad DepMap CC BY 4.0, NIH NCI-ALMANAC public domain, RCSB PDB CC0).
