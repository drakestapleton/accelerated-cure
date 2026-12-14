# Evidentia M2B dependency audit

**2026-12-13 UTC.** The 29-module Yang replay and the local two-store Bazinga test reproduced. A separate Mathlib-linked pilot failed on the landed kernel. Two small exports reproduce independent failures. Neither result changes the status of the Accelerated Cure certificates, which use [the OMEV01 verifier](evidence/VERIFIER_REPLAY.md).

## Version boundary

| Project | Revision examined |
|---|---|
| [Omega Evidentia](https://interplane.io/drakestapleton/omega-evidentia) | `7a69d1e8a1a80deb6d86009e2df32048809ce78e` |
| Yang | `c03e96c498d9acd92cfc845d9adcd01ada5d8c3b` |
| Bazinga | `495a3e5e7e10e8a4d4c52a5d3c3a2c295916c9bf` |
| Mathlib for the two reduced examples | `81a5d257c8e410db227a6665ed08f64fea08e997` |

At the initial check, Evidentia HEAD and the three local tracking refs agreed with Interplane's advertised main revision. The working copy subsequently changed. All release results below use isolated builds of the pinned source. No changes were made to the other repositories.

## Phase 1 reproduced

The manifest has 1,347 entries. I checked 1,344 source hashes, including 1,337 proof modules and seven scripts. Three further entries refer to missing library files. A comment- and string-aware text scan found no occurrences of the specified proof escape markers in code. This is a source inventory check. Only the 29 modules in the pure subset were rebuilt here.

I compiled those modules with Lean 4.32.0 and warnings as errors. The list of 822 roots matches `yang_pure29_roots.txt`. The older `yang_pure10_roots.txt` has just 539 entries, even though the combined wrapper and slab still use the older name. Both fresh NDJSON exports and both regenerated OMEV02 slabs matched the handoff copies byte for byte.

| Input | Root names present | Declarations | Expressions | Kernel elapsed | Peak RSS |
|---|---:|---:|---:|---:|---:|
| SU3FoldedGrid | 9 / 9 | 1,615 | 82,410 | 0.69 s | 24,808 KiB |
| All 29 pure modules together | 822 / 822 | 4,814 | 429,610 | 202.80 s | 949,928 KiB |

The combined number includes shared dependencies once. The first example is part of the larger set. The reported 174.24 s in the handoff was a different timing observation. Both replay commands used `env -i PATH=/usr/bin:/bin`. Lean was available on the host for building and exporting. It was absent from the replay path.

I checked the binary against the export used by `nanoda_bin`. The ordered names, level records, expression operands including literals and the declaration tuples matched. The tuple comparison used kind, name ID, universe parameter count, type ID and value ID. All requested root names were present. This comparison checks the decoded data and the two verdicts. It cannot establish equivalence of the two typechecker implementations.

An initial reference run reported one pretty-printer error because the configuration requested axiom printing without an output destination. Supplying a destination gave clean checks for both exports. Lean 4 metadata records `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]` and `broken_model_controls: 42/42 refuted`. The 42 controls comprise 36 kernel CLI cases, three tampered files and three bridge cases. The axioms are dependencies of the exported closures, distinct from the source marker scan.

## Phase 2 pilot rejected

The preserved `OpenAiYmBridge` NDJSON has 5,520,761 lines and 298,064,508 bytes. The pinned importer regenerated the staged 138,327,356-byte OMEV02 slab exactly in 11.06 s. All 40 roots were present. The comparison above also matched the 47,567 declaration tuples and 5,184,915 expressions of this pilot.

- The reference checker accepted all 47,567 declarations in 38.83 s with the same three allowed axioms.
- The release kernel returned **76**, `K_ERR_DEFEQ`, in 26.40 s. A diagnostic copy that only printed the failing index and name ID located zero-based declaration 7,333, name ID 41,090, `Multiset.nodup_attach`.
- Each of the two failing declarations below also fails on its own dependency closure with the **unchanged release binary**. The failures do not require the full bridge export. A rejection here is a disagreement between checkers. It does not refute the mathematical statement.

| Root selected from Mathlib | Exported declarations | Reference | Release kernel |
|---|---:|---|---|
| `List.nodup_attach` | 239 | Accepted | Accepted |
| `Multiset.nodup_attach` | 405 | Accepted | 76 at index 404 |
| `OrderDual.instSemilatticeSup` | 446 | Accepted | 76 at index 445 |

**First discrepancy.** The trace reaches `Quot.mk` in the reduction path in `src/evidentia_kernel_v2.om` at lines 5398 to 5449 and 5817 to 5828 of `7a69d1e`. It is registered as a quotient primitive. The helper only decomposes ordinary constructors and compares universe levels structurally. I tested the two decisions separately in disposable builds. Recognizing the registered quotient constructor alone still failed. Using the existing universe equality test alone still failed. Doing both, with an explicit positive equality result required, let the 405-declaration example pass.

**Second discrepancy.** That diagnostic build then stopped at zero-based index 8,920, `OrderDual.instSemilatticeSup`. The separate 446-declaration export needs no axioms and reproduces the failure on the original kernel. The trace concerns equality of projected order operations. The underlying cause remains open. The combined diagnostic build still passed 36 existing negative cases, four positive fixtures and four single-byte corruption tests. These checks are insufficient to qualify a verifier change. No experimental kernel was installed or used to certify a result.

A separate uncommitted source snapshot (`3ac1ad34b397bf95369bdec0fdf148771397f8154c25fa112643809028c6edae` by SHA-256) accepted the multiset example and rejected the order example in a private build. This observation applies only to that snapshot. The live working copy continued to change.

The remaining 76 Mathlib and 1,232 YM_CORE proof modules have no full replay result in this audit. Treat completion of Phase 2 as **NOT_RUN**. Retain both small cases and the passing control before relying on a future kernel.

## Bazinga and gate scope

- Both `scripts/gate_cpu_nolean.sh` and `scripts/gate_all.sh --skip-gpu` passed in isolated Evidentia checkouts. The logs included `NO_LEAN_REPRO=1`, `FULL_DUAL_VERIFIED=1` and a 13-file receipt lint pass.
- At lines 272 to 292 of the latter script the Yang gate covers SU3FoldedGrid only. The 29-module run above was independent. Bazinga can be skipped when its executable is absent. I supplied the rebuilt binary and checked that the bridge ran.
- The two local stores yielded matching roots under both union orders. All three projected files matched the originals. They contained 113 declarations. The tampered slab, invalid receipt and already-quarantined actor returned 74, 41 and 32. A separate check confirmed the 176-byte OMQT01 record.
- The publish path verifies a slab before admission. A failed verification returns to the caller. Quarantining an actor is a separate signed command, as shown in `src/evidentia_bazinga_sync.om` at lines 1162 to 1176 and 1208 to 1243. The test demonstrates a local example of equal union roots. General commutativity and distributed deployment were not established by that example.
- `env_lookup` uses linear probing in `src/evidentia_kernel_v2.om` at lines 3790 to 3812. The table supports expected constant-time lookup under a suitable distribution. The loop can probe up to the table capacity.

## Reproduce the two failures

The local recovery worktree includes a Git-ignored `build/m2b-replay/` directory with the pinned AArch64 tools, three small exports, both Phase 1 exports, the single Phase 2 pilot, check logs and SHA-256 inventory. No signing keys or experimental executables are included. Run these commands from that directory. Each of the last two checks should return 76 on this revision.

```bash
sha256sum --strict --check SHA256SUMS.txt
for root in List.nodup_attach Multiset.nodup_attach OrderDual.instSemilatticeSup; do
  nanoda_bin "cases/$root.json"
  rc=0
  env -i PATH=/usr/bin:/bin bin/evidentia_kernel_v2 --verify-v2 "cases/$root.omev2" || rc=$?
  printf '%s exit %s\n' "$root" "$rc"
done
```

To regenerate the small cases independently, export one root at a time using `lean4export-v4320 MODULE -- ROOT` with the pinned Mathlib libraries on the search path. Both list cases use `Mathlib.Data.Multiset.MapFold`. The order instance uses `Mathlib.Order.Lattice`. Convert the resulting NDJSON with `evidentia_l4e_ingest INPUT OUTPUT --inventory`.

| Artifact | SHA-256 |
|---|---|
| Release kernel | `2a196347627b25b40bdb601dea01bf1e776d23d677cd8bb3ec8abc5785a09c63` |
| Importer | `9e58ad6af8e537c7f14d868b053ce4c66d74528d5921daf1f741e5301b556735` |
| Bridge | `1a4e17cd04061a186fa89dd406e4a0fe93fc6c235942ea6a952a6d2c5f2c033b` |
| Reference checker | `9e839c5777bb5fd868f1aba827a49d03349e38c582e315eac2bad24cab91450b` |
| SU3FoldedGrid slab | `6c88568e994ce15ee37ff1ef2f68a1b3b80dbc83148fcb28b767d3d65330fa23` |
| 29-module slab | `4d40309b6f46b538c9c4b823bcb30ccf2886756f72c470765c2cef6ea4d2d523` |
| OpenAiYmBridge slab | `2f8c7b00b0466b07486f87a721b9514492a502ab588552847f6575ecd29c21f7` |
| Multiset failure | `998de5d4c4764f00515d6d83cd777d6b63d9dcaeb1578a3d8e7aaba785d870ee` |
| OrderDual failure | `6f0a965563b5f54388d5453cfc765eebd8a9ae8576f173e7e5f51a2cc6c1a767` |
| List control | `65b284d30042da71f689fbb09e43d2ae7c84c3c2506442d8581eafbe9f7e09f0` |
