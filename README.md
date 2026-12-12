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
| **KRAS-Mutant Lung Cancer (NSCLC)** | `KRAS G12C/D/V` + `SHP2`/`SOS1`/`EGFR` reactivation, `STK11`/`KEAP1` metabolic stress, mitotic escape | Broad DepMap 24Q4, Broad PRISM 19Q4, NIH NCI-ALMANAC NSCLC panel, ChEMBL, Open Targets, ClinicalTrials.gov, OpenFDA, RCSB PDB (`6OIM`, `6GUE` CDK2/Cyclin A) |

## Milestone Status (Effect: 100% (6 of 6))

Defaults: `FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `payload_bytes=524288`, `gemm_shape=8192x64B_NVFP4_E2M1_OMMA_SF_SP_168128`, `NVIDIA_MODS=0`, `XID_DELTA=0`.
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]`, `broken-model negative controls: 7/7 refuted`.

| Milestone | Scope | Status |
|---|---|---|
| **M1** | Open Charter, Real Public Cancer Data Vault (`OBIO01`), Patient-Disjoint Frozen Sealed Holdout | `PASS` ([M1 Receipt](docs/evidence/M1_VAULT_RECEIPT.md)) |
| **M2** | Bare-Silicon 48-SM GB10 (VFIO IPC, `983.96 TFLOP/s`, `0` parity diffs, `XID_DELTA=0`) + 20-Core Grace NEON Screener | `FULL_WORKLOAD_GPU_PASS` ([M2 Receipt](docs/evidence/M2_GB10_SCREEN_RECEIPT.md)) |
| **M3** | Pure-OM-2 CDCL+DRAT Escape-Proof Combo Synthesis, Adaptive Control & Lean 4.36.0 Proofs (`17` theorems, `7/7` broken-model negative controls refuted) | `PASS` ([M3 Receipt](docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md)) |
| **M4** | Single-Shot Sealed Turing Gain Benchmark (`T2A = +29,457.69` Turings, `6.59x` Active vs Random IG speedup, `7/7` controls) | `PASS` ([M4 Receipt](docs/evidence/M4_TURING_SEALED_RECEIPT.md)) |
| **M5** | 3D RCSB PDB Pocket Audit (`6/6`), ClinicalTrials.gov v2 + OpenFDA Autopsy (`54/54` JSONs, `4/4` neg controls) & Wet-Lab Dossier | `PASS` ([M5 Receipt](docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md), [Wet-Lab Dossier](docs/WETLAB_PROTOCOL_DOSSIER.md)) |
| **M6** | 672-byte `OMSC01` Proof Capsule (`omh08_x0=0xbee6935b50e56fcf`), Master Audit Gate (`scripts/gate_all.sh`), `SHA256SUMS.txt` & Public Release | `PASS` ([Master Receipt](docs/evidence/OMEGA_BIO_MASTER_RECEIPT.md)) |

## Reproducible Verification

```sh
# Run the complete end-to-end M1 through M6 audit gate (including live 48-SM GB10, Lean 4, negative controls, and OMSC01 capsule verification)
bash scripts/gate_all.sh

# Verify repository integrity manifest
sha256sum -c SHA256SUMS.txt
```

## Public Repositories

- **Canonical Interplane Mirror (`git clone`):** https://interplane.io/drakestapleton/accelerated-cure.git/info/refs
- **GitHub Mirror:** https://github.com/drakestapleton/accelerated-cure

## License

Licensed under `Apache-2.0 WITH LLVM-exception` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). All datasets remain under their respective upstream open licenses (Broad DepMap CC BY 4.0, NIH NCI-ALMANAC public domain, RCSB PDB CC0).
