# Replay of the v2 proof and certificates

On 2026-12-13 UTC the unmodified `0463b4d` checkout passed all 84 recorded file checks. Five of the eight empirical certificates nevertheless failed with exit 79, `KERNEL_MANIFEST_OR_HASH_MISMATCH`. The first failing case in the main suite was `v2_selectivity`. It also failed twice on its own. The three certificates with no kernel binding passed.

Evidentia retired the previous kernel under `EVID-SOUNDNESS-002`. See [the upstream audit](https://interplane.io/drakestapleton/omega-evidentia) in `docs/evidence/M0_SOUNDNESS_QUARANTINE_RECEIPT.md`. The December 12 [v2 receipt](V2_EVIDENTIA_BENCHMARK_RECEIPT.md) and its hashes describe the historical run. Its old kernel attestations remain untrusted. Git commit `0463b4da56b3f9a8d054649de3f5fdb817ef2265` preserves the original files.

## Reproduction on Spark

Lean 4 checks recorded `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]` and `broken_model_controls: 12/12 refuted`. The controls comprise seven `neg_ctrl_` theorems from the original file and five `neg_` theorems from the v2 file. These theorems test consequences of the model assumptions.

The three tools built from `omega-evidentia` commit `2b4737d2673162f284f9313be744973c45f6573e` using the compiler in `TOOLCHAIN_PIN.sha256` matched the installed executables byte for byte. Their sources also match commit `7a69d1e8a1a80deb6d86009e2df32048809ce78e`. These tests use the OMEV01 verifier. The separate OMEV02 verifier and Bazinga bridge do not participate.

| Item | SHA-256 |
|---|---|
| Retired kernel | `1d9c0f07c401fd31213cf76995fcfea2432c4aa24c2eb794eb6c4e1f16c80131` |
| Rebuilt kernel | `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8` |
| Frontend | `dc80fa7a87c4ba9fb20fcedd9f04235959f599854483d174231689a037648701` |
| Certificate verifier | `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e` |
| Original proof, unchanged | `9cd9bff1474547442e41a3a693c4081b4e476c33638948c51ad412e4d5841cc0` |

The patched kernel emitted a new per-theorem manifest for the existing proof. All 15 rows matched the prior results, names, dependencies, axiom lists and proof hashes. Lean 4.36.0 checked both files with warnings as errors and printed dependencies for 17 and 15 theorems. The frontend independently returned `DUAL_VERIFIED defs=3 thms=15 kernel_rc=0 lean_checked=1`. Its comparison mutation was rejected with exit 81.

After those checks, the aggregate manifest retained the verified fields and recorded the new kernel digest. The certificate tool reissued only the five affected certificates from their existing specs. Comparing the old and new empirical manifests showed changes exclusively to `kernel_sha256`, `timestamp_ns` and `cert_sha256`. The historical outcomes, intervals, thresholds, datasets, grades and open critiques are unchanged. All eight remain conditional. Formal derivability under assumptions does not validate those assumptions experimentally.

| Check | Observed result |
|---|---|
| Current certificates | 8 of 8 verified |
| Pre-replay certificate with retired kernel binding | Rejected, exit 79 |
| Altered dataset copy | Rejected, exit 74 |
| Damaged certificate copy | Rejected, exit 71 |

## Verification commands

Run from the repository root with `EVID` set to the directory of the three pinned tools. Existing specs and manifests include an absolute kernel path. The kernel at that location must match the pinned binary. The first command writes only to the caller's temporary path.

```bash
set -eu
manifest=$(mktemp)
"$EVID/evidentia_kernel" --verify data/sealed/v2_core.omev --emit-manifest "$manifest"
cmp "$manifest" data/sealed/v2_core.manifest.tsv
rm -f "$manifest"
"$EVID/evidentia_frontend" verify-dual specs/accelerated_cure_v2.espec data/sealed/v2_core.omev proofs/OmegaBioV2Dual.lean --kernel "$EVID/evidentia_kernel" --lean "$HOME/.elan/bin/lean"
for f in data/sealed/*.emanifest.tsv; do
  "$EVID/evidentia_cert" verify "${f%.emanifest.tsv}.omec" "$f"
done
sha256sum --check --strict SHA256SUMS.txt
```

The replay covers the proof and certificate checks only. No new holdout evaluation, GPU run, candidate search or laboratory work was performed.
