# Accelerated Cure audit

**2026-12-13 UTC** | Base `0463b4d` | Recovered B1 snapshot `17809ff`

The archived score arithmetic reproduces. The broader analysis has positive gain, while both rules tested on the protocol's narrower group have negative gain. The evidence does not establish a positive result for that group. All eight certificates remain conditional.

The recovery preserves the original work in Git. It corrects the verifier bindings, the input checks, the exclusion ledger and the published interpretation. The archived predictions, saved counts, scores, proof terms, study protocol and v1 commitments are unchanged.

## Findings

| Priority | Finding and consequence | Disposition |
|---|---|---|
| High | The positive headline used a broader population than the protocol's T2 target. The saved table also lacks the separate B2 comparisons. | Corrected the [summary](README.md). The original protocol questions remain open. |
| High | Five certificates depended on a retired kernel. An intact file tree still failed verification. | Rechecked the original proof and reissued those five bindings in `1446caa`. [Verifier replay](docs/evidence/VERIFIER_REPLAY.md) |
| High | The B1 importer accepted digest-shaped strings without hashing the files. The fetch script could overwrite the expected checksums with those of a modified cache. | Pinned the inventory and checked actual contents before opening outputs in `4b6d96f`. [Input contract](specs/OBIO02_HYGIENE_SPEC.md) |
| High | A counter included 2,479 exclusions absent from the ledger. Different keys also printed identically. | Reconciled the ledger, preserved full normalized keys and pinned all three outputs in `4b6d96f`. [B1 replay](docs/evidence/B1_OBIO02_INGEST_RECEIPT.md) |
| Medium | The gate depended on an ignored scorer executable. It could report five passing controls without requiring five rows. | Added a pinned scorer build and a separate archive audit in `9cd554c`. |
| Open | Text joins, repeated observations and a lack of an independent access history limit what a replay can establish. | Bound the claims below. No new analysis of held-out outcomes was run. |

## What was scored

[The original protocol](specs/OBIO_PROTOCOL_V1.md#4-preregistered-prediction-tasks--baselines-b) dates to `5d5809d`. Its SHA-256 still matches that commit. Lines 45 to 51 specify T1 and T2. T2 targets three anchor cohorts. Lines 55 to 62 specify description costs and baseline comparisons.

| Row in [the saved table](data/sealed/M4_TURING_SCORES.tsv) | Observations | Model cost in bits | Gain in Turings |
|---|---:|---:|---:|
| 2. T1 | 115,829 | 1,712 | -1,259.637775 |
| 5. T2A, broader population | 587,537 | 74,992 | +29,457.688927 |
| 8. T2B, anchor rule | 95,066 | 299,952 | -284,492.606744 |
| 10. T2B, broader rule on the same anchors | 95,066 | 74,992 | -59,558.465617 |

The anchor rows are a subset of T2A. They cannot be added to it or counted as independent replications. Both anchor gains are negative after charging the stated model costs. The positive T2A gain is about 0.050137 Turings per observation. The saved scores compare against an empirical rate and also report a uniform reference. Neither the planned T1 additive comparison nor the T2 lineage-only comparison appears as a separate B2 result.

The replay rebuilt the harness scorer from `skills/omega-turing-swarm/turing_score.om` (source as of `971e395`). The scorer passed eight self-tests. It reconstructed all nine data rows from [the stored counts](data/sealed/M4_TURING_COUNTS.tsv), including three shuffled controls and two memorizer controls. All five gains were non-positive. The archived score file has SHA-256 `909f1a5084dca301c564c00e912e41a8d525b99bac6473148ae61ea755078197`.

**Limit of the freeze.** The [commitment](data/sealed/HOLDOUT_COMMITMENT.sha256) hashes the v1 cohort, holdout and manifest. It does not record who read them or how many times. The evaluator references an ignored `M2_TRAIN_MODEL.bin` and computes some quantities from the training rows. The commitment predates that model and contains no hash for it. The saved arithmetic alone cannot independently establish one-time use or reconstruct the provenance of every prediction. I found no evidence of retuning in the archived records reviewed.

## What changed in B1

B1 is a different snapshot from M4. The archive checks on locally available inputs passed for all 16 original files, 79 clinical cache files, seven B1 files and three v1 commitments. The five B1 unpacked files and two archives matched the reviewed inventory. Both compressed files expanded to their cached counterparts. This was a local integrity check. It did not re-fetch the originals or validate upstream source quality.

- **Input verification.** In `17809ff`, [the importer](src/obio_ingest_v2.om) at lines 1285 onward checked text and filenames. The negative control at line 2528 used a constant. A zero-digest inventory reached file loading. The old fetcher at lines 103 to 116 replaced the expected digests after a cache change. The current `verify_provenance` checks the exact inventory, all seven files, the model map and the panel. The new [fetcher](scripts/fetch_obio02_datasets.sh) compares with the committed inventory.
- **Exclusion accounting.** In `17809ff` the branch at line 1567 incremented the summary counter without appending to the ledger. The old 4,147 exported groups had only 4,111 distinct printed keys. There were 36 excess entries across 26 repeated keys. The corrected file contains 4,399 distinct source, normalized entity and reason triples, including 252 groups for the missing 2,479 exclusions.
- **Binary compatibility.** The header now binds the complete inventory including line terminators and carries the corrected exclusion count. Everything after the 128-byte header is byte-identical. The old and new payload SHA-256 is `aef39058df907af6fdc144098752d36c04bffc8d1d9ab53076d3690e006ff4e1`. Use [the new whole-file hashes](data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt) for full-file comparisons.

| Source | Input rows | Accepted observations | Rows in the exclusion ledger |
|---|---:|---:|---:|
| Orange Book | 49,166 | Reference table | 28,490 |
| PRISM Secondary | 701,004 | 28,734 | 672,270 |
| GDSC2 | 135,242 | 34,261 | 100,981 |
| Total exclusions | | | **801,741** |

The two observation tables reconcile individually. Orange Book input rows can collapse to a single reference key. GTEx and B3DB supply reference data outside this ledger.

### Independent checks of the stored rows

I decoded the little-endian records separately from the importer. I checked the section lengths and index bounds, looked up each model's patient ID in the pinned map, recomputed FNV-1a modulo five and compared it with bit 31 of the stored split field. All 62,995 records matched. None addressed an invalid model or key.

| Unit | Observed count |
|---|---:|
| Model IDs in the reference map | 2,105 |
| Patient IDs in the reference map | 1,909 |
| Models represented in accepted records | 975 |
| Patient IDs represented | 953 |
| Training / holdout IDs | 737 / 216 |
| IDs in both partitions | 0 |
| Unique model and key pairs in PRISM / GDSC2 | 25,225 / 31,638 |
| Repeated rows beyond one per pair in each table | 3,509 / 2,623 |
| Shared key indices / shared model and key pairs across tables | 40 / 4,464 |
| Distinct model and key pairs across both tables | 52,399 |

The split result concerns the recorded identifiers. It cannot detect mistakes in the upstream identity links. Repeated pairs may reflect legitimate repeated measurements. Retaining them preserves the snapshot. Treating each row as an independent patient would overstate the sample size.

### Remaining data limitations

- Of the model map's 2,105 rows, 887 lack a Sanger ID. One stripped name maps to two patient IDs. One duplicated Sanger ID stays within a single patient ID. A name is insufficient to establish identity. No misassignment is inferred from that ambiguity alone.
- The line reader does not assemble quoted multiline fields. The B3DB reference has 1,060 physical data lines and 1,058 logical records in a quote-aware read, including 22 records with empty names. The importer retained 957 normalized lookup keys. These quantities measure different things. The effect on individual joins remains unverified.
- Key normalization stops at 60 bytes and may remove a suffix. Keeping the full normalized key in the ledger fixes the additional 32-byte truncation. It cannot recover distinctions already lost during normalization.
- The PRISM table has 739 accepted records with a missing IC50 field. The current checks permit this. Coverage of a field must be assessed separately from row acceptance.
- Input verification and parsing open the files separately. Use a stable snapshot. The three output writes are sequential. A failed run may leave partial files, which must fail the [output checks](data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt).

## Verification boundary

Run `bash scripts/gate_all.sh --audit-only` with the [pinned host dependencies](README.md#reproduce-the-checks). On a clean archive with no raw inputs, prebuilt scorer or local vault, the command passed and left every project file unchanged. On the recovery worktree it also checked the B1 vault. Deliberately changed score data, missing checksums, shortened score tables, missing controls, positive control gains and incorrect scorer hashes were rejected in disposable copies.

The v1 capsule verified with `omh08_x0=0x502038922fddaee6`. Its [file list](src/obio_capsule.om#L39-L90) predates v2 and B1. Those have separate checks. The current eight certificates comprise four supported, three contradicted and one inconclusive outcome. The three certificates for the score tables have proof status `UNCHECKED`. All eight are conditional. The [M2B dependency check](docs/EVIDENTIA_M2B_AUDIT.md) covers a different proof format and adds no experimental evidence.

**NOT_RUN** for Accelerated Cure includes the full workload suite, hardware access, new predictions, a new holdout evaluation, external replication, laboratory work and clinical validation. No original protocol, model or score was changed to make a test pass.
