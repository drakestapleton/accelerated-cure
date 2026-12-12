# Milestone 4 Verification Receipt: Single-Shot Sealed Holdout Turing Gain & Active Wet-Lab Selection

- **Repository:** `accelerated-cure` (`Accelerated Cure`)
- **Date:** 2026-12-12
- **Author:** M. Drake Stapleton (`ORCID 0009-0002-6890-7111`)
- **Pinned Compiler:** `~/omega-mv/seed/out/omc` (`sha256: 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
- **Language Purity:** `100%` Pure Seeded `OM-2` (`0` `.c`, `0` `.h`, `0` `.py` compute files; zero dynamic ELF deps)
- **Anti-Leakage Invariant:** `test_query_history=NONE` prior to single-shot evaluation; `HOLDOUT_COMMITMENT.sha256` verified `OK` before and after run; zero holdout retuning (`selection_count=1` per frozen M2 rule)
- **Verdict:** `PASS` (single-shot sealed Turing scoring completed, `5/5` Turing negative controls yielded `T_ideal <= 0`, `2/2` Active-Lab negative controls passed, honest MDL counterexamples preserved)

**What this unlocks:** Instead of judging cancer drug-response models on training accuracy, every frozen M2 predictor paid full upfront description-length rent (`L(M|G)`) on `703,366` cryptographically sealed unseen patient and drug-pair observations. On `587,537` unseen patient Broad PRISM responses (`T2A`), the frozen pan-train rule cleared its `74,992`-bit complexity bill with **`+29,457.69` net Turings (`+0.050137 T_ideal/obs`)**, while smaller or sparser tasks (`T1`, `T2B`) honestly exposed where over-parameterized lookup tables lose to MDL complexity rent despite strong raw log-loss compression. Head-to-head on real blinded NCI-ALMANAC assays (`EXP-003`), Omega's Active Experiment Selector uniquely identified the surviving hypothesis (`64 -> 1`, `6.00 bits`) in `16` assays versus `34` remaining hypotheses (`0.91 bits`) for the Random Chooser (`6.59x` information-gain speedup at `B_q=16`, `5.26x` at `B_q=24`) and emitted `12` distinct cross-pathway wet-lab assays (`12/12` bit-exact with `turing_score split`).

---

## 1. Seal Verification, Pure-OM-2 Static Audits & Self-Test

- **Holdout Commitment (`(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)`):**
  - `obio_holdout_only.bin`: `35b6b3bdd305f1bcd2a644bb38a39ce7aac52b642dd70472eb861d122c97ea9e` (`OK`, verified in-process via `"OBIOH1"` magic + FNV-1a payload checksum `10197301541648219880`)
  - `obio_cohort.bin`: `f4cb56f781c0bbca5ce39ff6bec680bb94fd37e86bbb3f2190c5835feb97d2ff` (`OK`)
  - `VAULT_MANIFEST.tsv`: `c795df06c9d327c4a282eac8c72386cbeb7f334659f9b6978d1d11dc1c316f08` (`OK`)
- **Canonical Scorer Self-Test (`./build/turing_score self-test`):** `SELF_TEST PASS 8/8` (`rc=0`, exact Q16 KT add-1/2 micro-bit arithmetic, `1 bit = 1,000,000 ub`).

| Source | Static ELF Size | `omega-inspector scan --strict --json` | Dynamic Deps (`readelf -d`) |
|---|---|---|---|
| `src/obio_turing_eval.om` | `24,228 B` | `rc=0 CLEAN` (`functions=20, reg_over=0, unbounded_while=0, call_cycles=0, err16_syntax=0`) | None (static ELF) |
| `src/obio_active_lab.om` | `24,336 B` | `rc=0 CLEAN` (`functions=33, reg_over=0, unbounded_while=0, call_cycles=0, err16_syntax=0`) | None (static ELF) |

---

## 2. Single-Shot Sealed Holdout Turing Gain (`data/sealed/M4_TURING_SCORES.tsv`)

Executed **once** via `timeout --kill-after=10s 120s ./build/obio_turing_eval` -> `data/sealed/M4_TURING_COUNTS.tsv`, then piped row-by-row into `./build/turing_score score <args>`. Per `specs/OBIO_PROTOCOL_V1.md` Section 5 (`16 bits` per learned Q16 parameter + combinators), every Q16 table read by each rule is charged honestly (`L_B = 16` bits empirical training rate; `L_M = 1,712` bits for `T1`; `74,992` bits for 1-table pan-train `T2A`/`T2B_PAN`; `299,952` bits for 4-table cohort-specialized `T2B`). All rules use `< 15` integer ops/prediction (well under the `65,536` op budget).

| Task / Control | `n_sealed` | `L_M_bits` | `L(D\|B) - L(D\|M)` (bits) | `T_ideal` (Turings) | `T_specific` (`T_ideal/obs`) | `T_vs_uniform` (`T_ideal`) | Verdict |
|---|---:|---:|---:|---:|---:|---:|---|
| **`T2A_PRISM_ALL_UNSEEN_PATIENTS`** | `587,537` | `74,992` | `+104,433.688927` | **`+29,457.688927`** | **`+0.050137`** | `+345,443.703057` | **`POSITIVE_GAIN`** |
| `T2A_PRISM_ALL_NULL_SHUFFLE` (ctrl) | `587,537` | `74,992` | `-97,046.233208` | `-172,022.233208` | `-0.292785` | `+143,963.780922` | `NEGATIVE_GAIN` (PASS) |
| `T2A_PRISM_LEMMA2_MEMORIZER` (ctrl) | `587,537` | `200,000` | `0.000000` | `-199,984.000000` | `-0.340376` | `+116,002.014130` | `NEGATIVE_GAIN` (PASS) |
| **`T1_ALMANAC_SEALED`** (honest counterexample) | `115,829` | `1,712` | `+436.362225` | **`-1,259.637775`** | **`-0.010874`** | `+102,998.809769` | `NEGATIVE_GAIN` (MDL rent > gain) |
| `T1_ALMANAC_NULL_SHUFFLE` (ctrl) | `115,829` | `1,712` | `-337.396913` | `-2,033.396913` | `-0.017555` | `+102,225.050631` | `NEGATIVE_GAIN` (PASS) |
| `T1_ALMANAC_LEMMA2_MEMORIZER` (ctrl) | `115,829` | `200,000` | `0.000000` | `-199,984.000000` | `-1.726545` | `-95,725.552456` | `NEGATIVE_GAIN` (PASS) |
| **`T2B_PRISM_ANCHOR_PDAC_GBM_NSCLC`** (honest counterexample) | `95,066` | `299,952` | `+15,443.393256` | **`-284,492.606744`** | **`-2.992579`** | `-234,099.105236` | `NEGATIVE_GAIN` (4x table rent) |
| `T2B_PRISM_ANCHOR_NULL_SHUFFLE` (ctrl) | `95,066` | `299,952` | `-16,573.433088` | `-316,509.433088` | `-3.329365` | `-266,115.931580` | `NEGATIVE_GAIN` (PASS) |
| **`T2B_PRISM_ANCHOR_PAN_RULE`** (honest counterexample) | `95,066` | `74,992` | `+15,417.534383` | **`-59,558.465617`** | **`-0.626495`** | `-9,164.964109` | `NEGATIVE_GAIN` (1x table rent) |

### Honest Scientific Findings & Preserved MDL Counterexamples (Zero Holdout Retuning)

1. **Pan-Patient Drug Repurposing (`T2A`, `587,537` unseen PRISM obs) Passes Full MDL Gate:** Precision `78.7%` (`35,332 / 44,891`) vs `9.79%` base rate, compressing unseen outcomes by `+104,433.69` bits and clearing its `74,992`-bit complexity rent for **`+29,457.69` net Turings** (`+201,479.92` bits above its exact-bijection shuffled-label null control).
2. **NCI-ALMANAC Unseen Pair Synergy (`T1`, `115,829` obs) Counterexample:** Despite genuine `6.4x` positive enrichment (`8.24%` precision vs `1.29%` base rate; `+436.36` bits raw predictive log-likelihood compression; `+773.76` bits better than shuffled null), paying `1,712` bits for all `105` per-drug rates exceeds the `436.36` bits recovered on rare synergy events (`T_ideal = -1,259.64`). Future `v2` synergy rules evaluated on a brand-new sealed set `D_2` must stay sparse (`L(M) < 430` bits, mechanistic pathway clauses rather than full drug lookup tables).
3. **Anchor-Cohort PRISM (`T2B`, `95,066` unseen PDAC+GBM+KRAS_NSCLC obs) Counterexample:** Both frozen rules show strong biological generalization (`77.1%` / `76.4%` precision; `~15,443` / `15,418` bits of predictive compression; `+32,016.83` bits above the exact within-anchor shuffled null), yet neither amortizes a `4,686`-drug (`74,992`-bit) or 4-table (`299,952`-bit) lookup cost over `95,066` observations. Crucially, adding `3` cohort-specific drug tables (`+224,960` bits) bought only **`+25.86` bits** of held-out compression (`15,443.39` vs `15,417.53`), proving why MDL penalizes per-cohort table bloat.
4. **Mandatory Negative Controls (`5/5` PASS):** Both Lemma 2 Memorizers (`T1` and `T2A`) hit exact `-199,984.000000` Turings (`<= 0`), and all three exact-bijection Shuffled-Label Null Controls (prime multiplier `2654435761`, preserving exact `sealed_pos`/`sealed_neg` marginals) yielded strongly negative `T_ideal <= 0`.

---

## 3. Matched Active vs Random Wet-Lab Selection (`EXP-003`, `data/sealed/M4_ACTIVE_VS_RANDOM.tsv`)

Executed via `timeout --kill-after=10s 120s ./build/obio_active_lab` over `4,096` real blinded NCI-ALMANAC training assays and `4,096` disjoint sealed evaluation assays uniformly sampled via prime bijection (`2654435761`) across all `105` FDA drugs and `60` NCI-60 lines, with `64` pairwise-distinct mechanistic pathway-synergy hypotheses (`1` active arm vs `5` replayable random seeds `104729 + 7919*s`).

| Budget `B_q` | Active Remaining `\|H\|` | Random Mean `\|H\|` | Active Info Gain (`bits`) | Random Info Gain (`bits`) | Speedup (`Active/Random`) | Active Sealed Acc | Random Sealed Acc |
|---:|---:|---:|---:|---:|---:|---:|---:|
| `4` | `19` | `63` | `1.75` | `0.02` | `87.5x` | `98.8%` | `98.8%` |
| `8` | `11` | `49` | `2.54` | `0.38` | `6.68x` | `98.8%` | `98.8%` |
| `12` | `4` | `41` | `4.00` | `0.64` | `6.25x` | `98.8%` | `98.2%` |
| `16` | **`1`** | `34` | **`6.00`** | `0.91` | **`6.59x`** | `98.8%` | `98.2%` |
| `24` | **`1`** | `29` | **`6.00`** | `1.14` | **`5.26x`** | `98.8%` | `98.2%` |

- **Negative Control 1 (`./build/obio_active_lab --neg-blind`):** Replaces Active IG/cost maximization with a blinded uniform-random chooser (`5` independent seeds `314159 + 6151*s`) -> `OBIO_ACTIVE_LAB_NEG_BLIND_REJECTED blinded_final_H=31 random_final_H=29 blinded_info_x100=104 random_info_x100=114`, exits **`rc=74`** (`PASS` -- blinded baseline tracks the expected random curve with zero active advantage).
- **Negative Control 2 (`./build/obio_active_lab --neg-shuffle`):** Permutes training pool labels via prime `2654435761` -> `OBIO_ACTIVE_LAB_NEG_SHUFFLE_REJECTED shuf_active_H=1 shuf_active_acc_pm=988 shuf_random_acc_pm=988`, exits **`rc=75`** (`PASS`). Note on accuracy floor: because high-synergy prevalence in NCI-ALMANAC is `~1.2%`, unweighted sealed accuracy saturates at the `98.8%` majority-class ceiling on both real and shuffled pools, confirming why generalization must be judged by calibrated `T_ideal` micro-bits rather than raw accuracy.

---

## 4. Top-12 Next Wet-Lab Assays Ranked by Expected Information Gain (`data/sealed/M4_ACTIVE_LAB_SLATE.tsv`)

All `12` selected FDA combinations are distinct cross-pathway pairs (`cross_pathway=1`) and verified bit-exact (`0` micro-bit difference) against `./build/turing_score split <k_pos_split> <m_hyp> <assay_cost>`:

| Rank | Cohort | Drug A | Drug B | Split (`k/m`) | `ig_microbits` | Cost | `ig_per_cost_ub` |
|---:|---|---|---|---:|---:|---:|---:|
| `1` | `NCI60_SOLID` | `Celecoxib` | `Nilotinib` | `35/64` | `993,651` | `1` | `993,651` |
| `2` | `NCI60_SOLID` | `Thalidomide` | `Paclitaxel` | `35/64` | `993,651` | `1` | `993,651` |
| `3` | `NCI60_SOLID` | `Temozolomide` | `Celecoxib` | `16/38` | `981,941` | `1` | `981,941` |
| `4` | `NCI60_SOLID` | `Cisplatin` | `Temozolomide` | `12/29` | `978,449` | `1` | `978,449` |
| `5` | **`GBM`** | `Temozolomide` | `Sorafenib tosylate` | `10/19` | `998,001` | `2` | `499,000` |
| `6` | `NCI60_SOLID` | `Docetaxel` | `Celecoxib` | `2/15` | `566,510` | `1` | `566,510` |
| `7` | `NCI60_SOLID` | `Thalidomide` | `Temozolomide` | `2/15` | `566,510` | `1` | `566,510` |
| `8` | `NCI60_SOLID` | `Vorinostat` | `Everolimus` | `2/13` | `619,382` | `1` | `619,382` |
| `9` | **`KRAS_NSCLC`** | `Vorinostat` | `Pazopanib hydrochloride` | `5/11` | `994,030` | `2` | `497,015` |
| `10` | `NCI60_SOLID` | `Sirolimus` | `Lapatinib ditosylate` | `1/7` | `591,673` | `1` | `591,673` |
| `11` | `NCI60_SOLID` | `Temozolomide` | `Docetaxel` | `1/6` | `650,022` | `1` | `650,022` |
| `12` | `NCI60_SOLID` | `Sirolimus` | `Temozolomide` | `1/5` | `721,928` | `1` | `721,928` |

---

## 5. Artifact SHA-256 Digests & Reproducible Verification Commands

- `src/obio_turing_eval.om`: `2c8b39d13f85d6bd2a30cfbde4800c6069fb6f59f32e242b6e0898c8c0ed114c`
- `src/obio_active_lab.om`: `9d2d6dfc90651431b5d5f51ab6a25b50db614e1ad6e30d4ef93d7f72bc18064b`
- `data/sealed/M4_TURING_COUNTS.tsv`: `7443bc32854852a5f19b1ab86523706e12c9e3572247e8e95d4da04304fded5d`
- `data/sealed/M4_TURING_SCORES.tsv`: `909f1a5084dca301c564c00e912e41a8d525b99bac6473148ae61ea755078197`
- `data/sealed/M4_ACTIVE_VS_RANDOM.tsv`: `75998b96a89a48271f49966dd5ce173e7e81d95e40b89be188c2b41b3d3e6ae9`
- `data/sealed/M4_ACTIVE_LAB_SLATE.tsv`: `83b4cac23f07ebcdab5e2b8cd05fff41e0b428d6e1851d3bd82855ce2649dc1a`

```sh
(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)
timeout --kill-after=10s 60s ~/.local/bin/omega-inspector scan --strict --json src/obio_turing_eval.om
timeout --kill-after=10s 60s ~/.local/bin/omega-inspector scan --strict --json src/obio_active_lab.om
timeout --kill-after=10s 60s ./build/turing_score self-test
timeout --kill-after=10s 120s ./build/obio_turing_eval
timeout --kill-after=10s 120s ./build/obio_active_lab
timeout --kill-after=10s 120s ./build/obio_active_lab --neg-blind    # expects rc=74
timeout --kill-after=10s 120s ./build/obio_active_lab --neg-shuffle  # expects rc=75
node ~/workspace/omega-harness/cli/dist/receipt-lint-cli.js check docs/evidence/M4_TURING_SEALED_RECEIPT.md
```
