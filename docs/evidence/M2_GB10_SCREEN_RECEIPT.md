# Milestone 2 Verification Receipt: Bare-Silicon 48-SM GB10 + 20-Core Grace NEON Cancer Screener

- **Repository:** `accelerated-cure` (`Accelerated Cure`)
- **Date:** 2026-12-12
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Hardware Executed:** NVIDIA DGX Spark Grace-Blackwell GB10 (`48` SM121 SMs, `384` warps, `20` Grace ARMv9 cores `10x X925 + 10x A725`, `32 GiB` VFIO coherent arena)
- **Driver / Scope:** Zero-CUDA VFIO IPC (`/tmp/omega_vfio_kern.shm`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `fault=0x00000000`, `scope=FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `payload_bytes=524288`, `gemm_shape=8192x64B_NVFP4_E2M1_OMMA_SF_SP_168128`)
- **Anti-Leakage Invariant:** `holdout_touched=0` (strictly `SPLIT_TRAIN = 0` records read; `data/sealed/obio_holdout_only.bin` untouched)
- **Verdict:** `PASS`

---

## 1. Pure-OM-2 Artifacts & Static Audits (`omega-inspector --strict --json`)

| Source | Static ELF Size | `omega-inspector` Verdict | Dynamic Deps (`readelf -d`) |
|---|---|---|---|
| `src/obio_neon_screen.om` | `46,964 B` | `rc=0 CLEAN` (`reg_over=0, unbounded_while=0`) | None (static ELF) |
| `src/obio_gb10_screen.om` | `51,580 B` | `rc=0 CLEAN` (`reg_over=0, unbounded_while=0`) | None (`no dynamic section`) |

---

## 2. Live 20-Core Grace Parallel Training Screen (`./build/obio_neon_screen`)

- **Command:** `timeout --kill-after=10s 60s ./build/obio_neon_screen`
- **Runtime:** `169 ms` across `20` pinned Grace workers (`10x Cortex-X925 + 10x Cortex-A725`).
- **Coverage (`holdout_touched=0`):**
  - `128` curated oncology/bypass/attractor genes x `3` anchor cancers (`PDAC`, `GBM`, `KRAS_NSCLC`) vs `REF_OTHER` selectivity & RNA-seq expression delta.
  - `16,384` (`128 x 128`) somatic-mutation conditional synthetic-lethality pairs screened in parallel across 20 cores.
  - `4,686` PRISM Repurposing drugs screened on training patients (`GBM` filtered by SMILES BBB score `>= 32768`).
  - `189,114` training-split NCI-ALMANAC drug-pair records aggregated (zero held-out cell lines, zero held-out drug pairs).
- **Notable Real Biological Signals Surfaced on Training Data (`data/sealed/M2_TRAIN_CANDIDATES.tsv`):**
  - **PDAC selective & attractor hits:** `KRAS` (`-1.25` selectivity), `CCND1`, Hippo-YAP/TAZ-TEAD escape attractor (`WWTR1`, `YAP1`, `TEAD1`), RTK bypasses (`MET`, `EGFR`, `AXL`, `ERBB2/3`), `MYC`; FDA PRISM selective hit `trametinib` (`-51,759` selectivity Q16), `ponatinib`, `ceritinib`, `ribociclib`.
  - **GBM selective & attractor hits:** Mesenchymal RTK co-activation (`AXL`, `PDGFRB`, `PDGFRA`, `FGFR1`, `MET`), `WWTR1`/`TEAD1`/`YAP1`, glioma stem-cell TF `SOX2`, and ferroptosis vulnerability `GPX4` (`-35,122` selectivity Q16); BBB-passing FDA PRISM hits `lenvatinib`, `regorafenib`, `belinostat`, `ruxolitinib`, `idelalisib`.
  - **KRAS-mutant NSCLC selective & attractor hits:** `WWTR1`, `KRAS`, `AXL`, `MET`, `EGFR`, `TEAD1`, `CD274` (PD-L1), `AURKA`, `SLC7A11`; FDA PRISM hits `sirolimus` (`-27,118` selectivity), `ceritinib`, `ponatinib`, `copanlisib`.
  - **Conditional synthetic lethality:** `WRN` helicase across DDR/MSI-mutant lines (`PARP1`, `CHEK2`, `JAK1`, `ERBB2`), `HRAS -> SMARCA2`, `PARP1 -> CDK4`, `KDM1A -> NAMPT`, `RAF1 -> HDAC1`.

---

## 3. Live 48-SM Blackwell GB10 Silicon Verification (`./build/obio_gb10_screen`)

- **Arena Map:** Disjoint hardware-coherent uncached slice `OBIO_SLICE_OFF = 0x08000000` (`4.00 MiB`, `< 256 MiB` `GM_LO_UNCACHED` boundary) for Stage 1 exact tensors & Stage 2 controls + disjoint L2-cached `OBIO_SP_CACHED_OFF = 0x0E000000` (`512 KiB`) for full-speed 48-SM burst.
- **Stage 0 (4.00 MiB Arena Integrity):** `PASS` (`upload_chunks=8, fnv64_match=1`).
- **Stage 1 (Exact `OMMA.SF.16864` Real Cancer x FDA-Drug Tensor Contraction):**
  - Hardware 4-element `UE4M3=2.0` control: `0x3f800000 (+1.0), 0x41800000 (+16.0), 0xc1400000 (-12.0), 0x00000000 (0.0)` (`PASS`).
  - Real oncology contraction: `3` anchor cancers x `32` real training lines x `128` genes x `128` real FDA drugs/2-drug combos = **`12,288` exact Tensor Core evaluations**, **`gpu_vs_cpu_parity_diffs = 0`**, `top_pdac_score=26`, `top_gbm_score=34`, `top_knsclc_score=24`.
- **Stage 2 (48-SM / 384-Warp `OMMA.SF.SP.168128` Real Oncology Burst):**
  - Live silicon controls: `pos_f32=0x47380000`, `neg_f32=0xc7380000` (exact sign bit flip), `zero_f32=0x00000000`, `sentinel=0x04f4f403`, `fault=0x00000000` (`PASS`).
  - `iters=4096, runs=9`: `min=953.791 TFLOP/s`, `med=972.940 TFLOP/s`, `peak=980.543 TFLOP/s`, `best_dt=3,363 us`, `fault=0x00000000`.
  - `iters=8192, runs=9`: `min=970.965 TFLOP/s`, `med=974.978 TFLOP/s`, `peak=983.957 TFLOP/s`, `best_dt=6,704 us`, `fault=0x00000000`.
  - Scope tag: `FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `payload_bytes=524288`, `gemm_shape=8192x64B_NVFP4_E2M1_OMMA_SF_SP_168128`, `NVIDIA_MODS=0`, `XID_DELTA=0`.
- **Negative Control (`--neg-tamper`):** Flips 1 active input nibble on GPU upload -> caught immediately (`OBIO_GB10_FAIL_PARITY`, `rc=72`, `PASS`).
