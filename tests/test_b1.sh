#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Copyright 2026 M. Drake Stapleton (Accelerated Cure / Omega-Bio)
#
# B1 checks the frozen v1 hashes, nine input digests, exact output hashes,
# deterministic generation, and rejection of missing or altered inputs.
# The four CLI controls exercise specific conditions. No new model is scored.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OMC_BIN="${OMC_BIN:-/home/drakestapleton/omega-mv/seed/out/omc}"
OMC_PIN="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
LINT_CLI="${LINT_CLI:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

expect_rc() {
  local want="$1"
  local label="$2"
  shift 2
  set +e
  "$@"
  local got=$?
  set -e
  if [ "$got" -ne "$want" ]; then
    echo "FAIL [$label]: expected rc=$want, got rc=$got" >&2
    exit 1
  fi
  echo "PASS [$label]: rc=$got"
}

echo "=== [B1.1] Frozen v1 Holdout Commitment Check (Must Stay 3/3 OK) ==="
(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)

echo "=== [B1.2] Raw 5-Source Provenance SHA-256 Verification ==="
sha256sum --strict --check data/raw/OBIO02_RAW_SHA256SUMS.txt

echo "=== [B1.3] Pinned omc + omega-inspector Strict Scan + Compile ==="
got_omc="$(sha256sum "$OMC_BIN" | cut -d' ' -f1)"
if [ "$got_omc" != "$OMC_PIN" ]; then
  echo "FAIL [omc_pin]: got=$got_omc want=$OMC_PIN" >&2
  exit 1
fi
scan_json="$(timeout --kill-after=10s 60s "$INSPECTOR" scan src/obio_ingest_v2.om --strict --json)"
echo "PASS [inspector]: $scan_json"
echo "$scan_json" | grep -q '"verdict":"CLEAN"'
echo "$scan_json" | grep -q '"call_cycles":0'

mkdir -p build
timeout --kill-after=10s 60s "$OMC_BIN" < src/obio_ingest_v2.om > build/obio_ingest_v2.tmp
chmod +x build/obio_ingest_v2.tmp
mv -f build/obio_ingest_v2.tmp build/obio_ingest_v2
echo "PASS [compile]: build/obio_ingest_v2 ($(stat -c%s build/obio_ingest_v2) B)"

echo "=== [B1.4] Native input verification and deterministic output ==="
expect_rc 0 "b1_verify_inputs" timeout --kill-after=10s 120s ./build/obio_ingest_v2 --verify-inputs
# Exercise the normal entry point in a disposable tree. Never alter the real cache.
(
  tmp="$(mktemp -d)"
  trap 'rm -rf -- "$tmp"' EXIT
  cd "$tmp"
  mkdir -p data/raw data/sealed specs
  ln -s "$ROOT/data/raw/obio02" data/raw/obio02
  ln -s "$ROOT/specs/GENE_PANEL_128.tsv" specs/GENE_PANEL_128.tsv
  ln -s "$ROOT/data/raw/depmap_Model.csv" data/raw/depmap_Model.csv
  sed -E 's/^[0-9a-f]{64}/0000000000000000000000000000000000000000000000000000000000000000/' \
    "$ROOT/data/raw/OBIO02_RAW_SHA256SUMS.txt" > data/raw/OBIO02_RAW_SHA256SUMS.txt
  expect_rc 79 "b1_wrong_digests" timeout 60 "$ROOT/build/obio_ingest_v2"
  cp "$ROOT/data/raw/OBIO02_RAW_SHA256SUMS.txt" data/raw/
  # Replace only the fixture symlink. The target stays read-only to this test.
  unlink data/raw/depmap_Model.csv
  : > data/raw/depmap_Model.csv
  expect_rc 79 "b1_changed_file" timeout 60 "$ROOT/build/obio_ingest_v2"
  expect_rc 2 "b1_unknown_option" timeout 60 "$ROOT/build/obio_ingest_v2" --invalid
  test -z "$(ls -A data/sealed)"
)
expect_rc 0 "b1_ingest_run1" timeout --kill-after=10s 120s ./build/obio_ingest_v2
h_bin_1="$(sha256sum data/sealed/obio02_verified.bin | cut -d' ' -f1)"
h_man_1="$(sha256sum data/sealed/OBIO02_VAULT_MANIFEST.tsv | cut -d' ' -f1)"
h_qua_1="$(sha256sum data/sealed/OBIO02_DATA_QUARANTINE.tsv | cut -d' ' -f1)"

expect_rc 0 "b1_ingest_run2" timeout --kill-after=10s 120s ./build/obio_ingest_v2
h_bin_2="$(sha256sum data/sealed/obio02_verified.bin | cut -d' ' -f1)"
h_man_2="$(sha256sum data/sealed/OBIO02_VAULT_MANIFEST.tsv | cut -d' ' -f1)"
h_qua_2="$(sha256sum data/sealed/OBIO02_DATA_QUARANTINE.tsv | cut -d' ' -f1)"

if [ "$h_bin_1" != "$h_bin_2" ] || [ "$h_man_1" != "$h_man_2" ] || [ "$h_qua_1" != "$h_qua_2" ]; then
  echo "FAIL [determinism]: outputs differed across two identical runs" >&2
  exit 1
fi
echo "PASS [determinism]: obio02_verified.bin sha256=$h_bin_1"

echo "=== [B1.5] 4 Mandatory CLI Negative Controls (0 Mutations) ==="
expect_rc 76 "b1_neg_non_systemic"       timeout --kill-after=10s 60s ./build/obio_ingest_v2 --neg-non-systemic
expect_rc 77 "b1_neg_low_r2_curve"       timeout --kill-after=10s 60s ./build/obio_ingest_v2 --neg-low-r2-curve
expect_rc 78 "b1_neg_heuristic_bbb"      timeout --kill-after=10s 60s ./build/obio_ingest_v2 --neg-heuristic-bbb
expect_rc 79 "b1_neg_missing_provenance" timeout --kill-after=10s 60s ./build/obio_ingest_v2 --neg-missing-provenance

h_bin_3="$(sha256sum data/sealed/obio02_verified.bin | cut -d' ' -f1)"
h_man_3="$(sha256sum data/sealed/OBIO02_VAULT_MANIFEST.tsv | cut -d' ' -f1)"
h_qua_3="$(sha256sum data/sealed/OBIO02_DATA_QUARANTINE.tsv | cut -d' ' -f1)"
if [ "$h_bin_1" != "$h_bin_3" ] || [ "$h_man_1" != "$h_man_3" ] || [ "$h_qua_1" != "$h_qua_3" ]; then
  echo "FAIL [neg_zero_mutation]: negative controls mutated vault or receipts" >&2
  exit 1
fi
echo "PASS [neg_zero_mutation]: 0 mutations across all 4 negative controls"

echo "=== [B1.6] Compare all three files to the reviewed snapshot ==="
sha256sum --strict --check data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt
grep -q '^quarantined_total_rows	801741$' data/sealed/OBIO02_VAULT_MANIFEST.tsv
grep -q '^quarantine_unique_entries	4399$' data/sealed/OBIO02_VAULT_MANIFEST.tsv
grep -q '	REJECT_MULTI_INGREDIENT	' data/sealed/OBIO02_DATA_QUARANTINE.tsv
grep -q '^provenance_flags	31$' data/sealed/OBIO02_VAULT_MANIFEST.tsv
grep -q '^gtex_tissue_count	54$' data/sealed/OBIO02_VAULT_MANIFEST.tsv
grep -q '^gtex_matched_genes	128$' data/sealed/OBIO02_VAULT_MANIFEST.tsv
grep -q '^patient_split_overlap	0$' data/sealed/OBIO02_VAULT_MANIFEST.tsv
grep -q '^FDA_ORANGE_BOOK	PODOFILOX	REJECT_NON_SYSTEMIC_OR_DISCN	' data/sealed/OBIO02_DATA_QUARANTINE.tsv
grep -q '^PRISM_SECONDARY	THIRAM	REJECT_NON_SYSTEMIC_OR_NON_FDA	' data/sealed/OBIO02_DATA_QUARANTINE.tsv
grep -q '^PRISM_SECONDARY	PODOPHYLLOTOXIN	REJECT_NON_SYSTEMIC_OR_NON_FDA	' data/sealed/OBIO02_DATA_QUARANTINE.tsv
grep -q '^PRISM_SECONDARY	TRAPIDIL	REJECT_NON_SYSTEMIC_OR_NON_FDA	' data/sealed/OBIO02_DATA_QUARANTINE.tsv
grep -q '^GDSC2	PODOPHYLLOTOXIN	REJECT_NON_SYSTEMIC_OR_NON_FDA	' data/sealed/OBIO02_DATA_QUARANTINE.tsv
echo "PASS [hygiene_invariants]: 128/128 symbols, 54 columns, 801741 excluded rows in 4399 groups"

echo "=== [B1.7] Re-verify Frozen v1 Holdout Commitment & Receipt Lint ==="
(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)
timeout --kill-after=10s 60s node "$LINT_CLI" docs/evidence/B1_OBIO02_INGEST_RECEIPT.md
echo "PASS [receipt_lint]: docs/evidence/B1_OBIO02_INGEST_RECEIPT.md"

echo "B1_TEST_SUITE_PASS"
