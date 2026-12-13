# Milestone 3 Verification Receipt: Escape-Closed Under Modeled Bypass Graph Synthesis, Adaptive Control & Lean 4.36.0 Proofs

- **Repository:** `accelerated-cure` (`Accelerated Cure`)
- **Date:** 2026-12-12 (`v2.1.0` systemic-human FDA filter upgrade)
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Verification Toolchain:** Lean `4.36.0` (`-DwarningAsError=true`, zero Mathlib, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]`, `broken_model_controls: 7/7 refuted`), pinned Pure Seeded `OM-2` `omc` (`6ac2b1e7...`), `omega-inspector --strict --json`.
- **Anti-Leakage Invariant:** `holdout_touched=0` (uses strictly `SPLIT_TRAIN = 0` drug potencies from `data/sealed/M2_TRAIN_MODEL.bin`).
- **Systemic Human Filter (`v2.1.0`):** Enforces `specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv` (`ROUTE_SYSTEMIC_HUMAN`), restricting M3 cut-sets strictly to `ACTIVE_FDA_SYSTEMIC` human drugs and rejecting non-systemic/topical/agrochemical/non-US agents (`thiram`, `podophyllotoxin`, `trapidil`) and withdrawn accelerated approvals (`panobinostat`, `copanlisib`).
- **Verdict:** `PASS`

---

## 1. Formal Machine-Checked Lean 4.36.0 Proofs (`proofs/OmegaBioEscape.lean`)

- **Command:** `timeout --kill-after=10s 120s ~/.elan/bin/lean -DwarningAsError=true proofs/OmegaBioEscape.lean`
- **Axiom Audit (`#print axioms`):** `17` public theorems (`10` core 2126 oncology control theorems + `7` broken-model negative controls `neg_ctrl_01..07`, `broken_model_controls: 7/7 refuted`) with `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]` (standard core axioms only; zero custom axioms).
- **Core Proved Laws:**
  1. `cutset_blocks_all_survival_paths`, `pair_cutset_escape_closure`, `normal_cell_sparing`, `tumor_cell_targeted` (logic-gated minimal cut-set escape closure under the modeled 3-pathway bypass graph + abstract AND-gate healthy-tissue sparing, explicitly bounded as `UNVERIFIED_HYPOTHESIS` for small molecules in v2).
  2. `gbm_bbb_and_toxicity_soundness` (GBM `BBB_MIN = 32768` CNS exposure + `MAX_TOX = 3` additive toxicity safety ceiling).
  3. `attractor_lyapunov_one_step`, `attractor_finite_basin_exit` (strict Lyapunov descent out of malignant proliferative/stem attractor basin in finite steps).
  4. `adaptive_containment_beats_mtd`, `adaptive_resistant_arrest`, `collateral_sensitivity_cycle_contraction` (exact Lotka-Volterra competitive-release penalty of open-loop MTD vs adaptive containment, complete resistant arrest, and constructive alternating collateral-sensitivity contraction).
- **7 Broken-Model Negative Controls (`7/7` proved):**
  - `neg_ctrl_01_single_pathway_escape`
  - `neg_ctrl_02_drop_one_drug_breaks_closure`
  - `neg_ctrl_03_unselective_drug_harms_normal`
  - `neg_ctrl_04_bbb_violation_fails_cns_delivery`
  - `neg_ctrl_05_toxic_overlap_exceeds_ceiling`
  - `neg_ctrl_06_weak_reprogramming_stays_trapped`
  - `neg_ctrl_07_cross_resistance_breaks_cycling`

---

## 2. Pure-OM-2 SAT/UNSAT Escape-Closed Systemic FDA Combination Synthesizer (`src/obio_escape_sat.om`)

- **`omega-inspector scan --strict --json`:** `rc=0 CLEAN` (`functions=39, edges=54, reg_over=0, call_cycles=0, param_over6=0, unbounded_while=0`).
- **Execution (`./build/obio_escape_sat`):** `OBIO_ESCAPE_SAT_PASS cohorts=3 mono_escapes_proved=3 minimal_cutsets_unsat=9 drop_neg_ctrls=3/3 systemic_human_only=1 holdout_touched=0`.
- **Certified Minimal `UNSAT` Systemic FDA Combinations (`ACTIVE_FDA_SYSTEMIC` only, escape-closed under the modeled bypass graph and independently double-checked by exhaustive truth-table UNSAT verifier):**
  - **PDAC:** `trametinib + romidepsin + ceritinib`, `trametinib + dasatinib + romidepsin`, `trametinib + romidepsin + imatinib` (`tox_load=3`, `pathways_closed=3/3`, `UNSAT`, `ACTIVE_FDA_SYSTEMIC`).
  - **GBM (100% single-SMILES BBB `>= 32768`):** `aspirin + belinostat + axitinib`, `aspirin + axitinib + vorinostat`, `belinostat + axitinib + acetylcysteine` (`tox_load=3`, `bbb_ok=1`, `pathways_closed=3/3`, `UNSAT`, `ACTIVE_FDA_SYSTEMIC`).
  - **KRAS-NSCLC:** `romidepsin + sirolimus + ceritinib`, `aspirin + romidepsin + ceritinib`, `everolimus + romidepsin + ceritinib` (`tox_load=3`, `pathways_closed=3/3`, `UNSAT`, `ACTIVE_FDA_SYSTEMIC`).
- **Negative Control 1 (`--neg-drop`, `M3_ESCAPE_PROOFS.tsv` untouched):** Dropping 1 essential drug from the winning minimal PDAC cut-set immediately resurrects a concrete escape witness (`ROUTE_B_PI3K_MTOR_OR_STEM`) and exits `rc=64` (`PASS`).
- **Negative Control 2 (`--neg-non-systemic`, `v2.1.0`):** Verifies `thiram`, `podophyllotoxin`, and `trapidil` are classified `REJECTED_NON_SYSTEMIC_OR_NON_US` in `specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv` and refused by `ROUTE_SYSTEMIC_HUMAN` across all 3 cohorts, printing `OBIO_ESCAPE_SAT_NEG_NON_SYSTEMIC_REJECTED rejected=thiram,podophyllotoxin,trapidil gate=ROUTE_SYSTEMIC_HUMAN rc=76` and exiting **`rc=76`** (`PASS`).

---

## 3. Pure-OM-2 Exact Q16 Multi-Clone Adaptive & Collateral-Sensitivity Controller (`src/obio_adaptive_schedule.om`)

- **`omega-inspector scan --strict --json`:** `rc=0 CLEAN` (`functions=10, max_regs=15, spill_regs=0, eager_bounds=0, reg_over=0`).
- **120-Step Exact Q16 Trajectory Results (`data/sealed/M3_ADAPTIVE_TRAJECTORIES.tsv`):**
  - `OPEN_LOOP_MTD`: `S=3`, `RA=6,553,600` (ceiling takeover), `P_att=985,201`, `total=7,538,809` -> `RESISTANT_ESCAPE`.
  - `CLOSED_LOOP_ADAPTIVE`: `S=2,307,491`, `RA=338,586` (`19.4x` lower resistant burden than MTD), `total=2,874,146` -> `CONTAINED_STABLE`.
  - `COLLATERAL_STEERING_PLUS_ATTRACTOR`: `S=6`, `RA=6`, `RB=5`, `P_att=7`, `total=24` (`< 0.001%` of initial burden) -> `ALL_CLONES_CONTRACTING`.
- **Negative Control (`--neg-crossres`):** Injecting positive cross-resistance breaks cycling (`OBIO_ADAPTIVE_FAIL_CROSS_RESISTANCE`, `rc=65`, `PASS`).
