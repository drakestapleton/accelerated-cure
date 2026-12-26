# Accelerated Cure

Accelerated Cure is a retrospective cancer research project built with Pure Seeded Omega (`OM-2`) and standalone zero-axiom Omega Evidentia (`OMEV02`, commit `61ed15d6327b`). The repository contains a [study protocol](specs/OBIO_PROTOCOL_V1.md), [archived scores](data/sealed/M4_TURING_SCORES.tsv), zero-Lean native `OMEV02` model proofs (`proofs/OmegaBioLaws.evp` -> `proofs/OmegaBioLaws.omev2`), patched conditional `OMEC01` certificates, and the five-source `OBIO02` data hygiene snapshot. See the [founding charter](MISSION.md) for the research goals.

## What the evidence supports

The [December 13 audit](AUDIT.md) reproduced all nine saved score rows. **The only positive gain came from the broader PRISM analysis.** Both reported rules lost to the empirical baseline on the narrower group named in the protocol. The saved tables do not report all the planned baseline comparisons.

| Archived evaluation | Observations | Gain in Turings |
|---|---:|---:|
| T1, ALMANAC | 115,829 | -1,259.64 |
| T2A, broader PRISM group | 587,537 | +29,457.69 |
| T2B, anchor group with the group-specific rule | 95,066 | -284,492.61 |
| T2B, same group with the broader rule | 95,066 | -59,558.47 |

These rows overlap. The counts refer to observations, and the gains include the reported model description costs. OBIO02 did not produce these historical scores.

The [proof replay](docs/evidence/VERIFIER_REPLAY.md) verified eight conditional `OMEC01` certificates with the patched `OMEV01` verifier (`0e664d3d...`). Five bind to the historical `OMEV01` model proof (`data/sealed/v2_core.omev`). Three cover saved benchmark results without a kernel proof. All 32 model theorems (17 from `OmegaBioEscape` + 15 from `OmegaBioV2Dual`, including all 12 broken-model negative controls) now live in native zero-axiom `OMEV02` ([OmegaBioLaws.evp](proofs/OmegaBioLaws.evp), [correspondence_manifest.tsv](proofs/correspondence_manifest.tsv), [cutover parity receipt](docs/evidence/lean_to_evidentia_cutover_parity.txt)), verified zero-Lean by standalone `evidentia_kernel_v2` (`61ed15d6327b`, `axiom_mask=0`, `declared_axioms=NONE`, root `fdb6cece2440a310017fbc3b26acfb5a7c6e6654660dc3450bce3541f7d0c01e`). All five [scientific critiques](specs/CRITIQUES_V2.tsv) remain open. The proofs establish consequences of the stated assumptions. Clinical benefit, safety and experimental replication remain unestablished.

## Reproduce the checks

```sh
# Check archived scores, proofs, certificates, receipts and checksums on the pinned host.
bash scripts/gate_all.sh --audit-only

# Check tracked files alone with GNU coreutils.
sha256sum --strict --check SHA256SUMS.txt
sha256sum --strict --check docs/evidence/SHA256SUMS.txt
```

The archive check uses the [pinned AArch64 toolchain](TOOLCHAIN_PIN.sha256), the external [Evidentia tools](docs/evidence/VERIFIER_REPLAY.md), the Omega harness scorer and receipt linter. It works without raw data, a model run or GPU access. It checks a local OBIO02 binary when present and reports `NOT_RUN` when absent.

The separate [B1 test](tests/test_b1.sh) requires the pinned input cache and v1 holdout files. It regenerates the vault and two TSV files. Use a disposable checkout for this test and for the original workload gate. Running `scripts/gate_all.sh` without arguments executes the historical v1/v2 workloads, including hardware operations, and can rewrite outputs.

## Evidence index

| Area | Record |
|---|---|
| M1 data partition | [Vault receipt](docs/evidence/M1_VAULT_RECEIPT.md) and [frozen hashes](data/sealed/HOLDOUT_COMMITMENT.sha256) |
| M2 hardware run | [Historical measurement](docs/evidence/M2_GB10_SCREEN_RECEIPT.md) |
| M3 model assumptions | [Proof receipt](docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md) and [input whitelist](specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv) |
| M4 scoring | [Historical receipt](docs/evidence/M4_TURING_SEALED_RECEIPT.md) and [scope corrections](AUDIT.md) |
| M5 source review | [Historical receipt](docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md) and [proposed validation dossier](docs/WETLAB_PROTOCOL_DOSSIER.md) |
| M6 v1 capsule | [Master receipt](docs/evidence/OMEGA_BIO_MASTER_RECEIPT.md) |
| v2 certificates | [Historical receipt](docs/evidence/V2_EVIDENTIA_BENCHMARK_RECEIPT.md) and [current verifier bindings](docs/evidence/VERIFIER_REPLAY.md) |
| Native OMEV02 proofs | [OmegaBioLaws.evp](proofs/OmegaBioLaws.evp), [evid.manifest](proofs/evid.manifest), [correspondence_manifest.tsv](proofs/correspondence_manifest.tsv), and [cutover parity receipt](docs/evidence/lean_to_evidentia_cutover_parity.txt) |
| B1 data integrity | [OBIO02 format](specs/OBIO02_HYGIENE_SPEC.md) and [replay receipt](docs/evidence/B1_OBIO02_INGEST_RECEIPT.md) |

Native `OMEV02` verification metadata (`proofs/OmegaBioLaws.omev2`, `231` declarations, `32/32` migrated oncology & dual theorems): `axiom_mask=0`, `declared_axioms=NONE`, `sorry_count: 0`, `native_decide_count: 0`, `broken_model_controls: 12/12 refuted`, `adversarial_and_tamper_controls: 4/4 rejected` (`spoof_nat rc=75`, `inject_axiom rc=85`, `wrong_prop rc=76`, `1-bit slab tamper rc=74`), zero `.lean` files in repository. Pre-excision Lean 4.36.0 parity (`sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]`) is archived in [lean_to_evidentia_cutover_parity.txt](docs/evidence/lean_to_evidentia_cutover_parity.txt). Re-sealed 672-byte `OMSC01` capsule: `omh08_x0=0x727da75fc5004159`, `root_digest=0xa3037d0c770c289b`.

## Public Repositories

- [Canonical Interplane repository](https://interplane.io/drakestapleton/accelerated-cure)
- **GitHub Mirror:** https://github.com/drakestapleton/accelerated-cure
- **Verification Engine (`omega-evidentia`):** https://github.com/drakestapleton/omega-evidentia

## License

First-party software and bundled docs are licensed under the [MIT License](LICENSE) (see [NOTICE](NOTICE)). All datasets remain under their respective upstream open licenses (Broad DepMap CC BY 4.0, NIH NCI-ALMANAC public domain, RCSB PDB CC0).
