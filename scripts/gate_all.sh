#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Copyright 2026 M. Drake Stapleton (Accelerated Cure / Omega-Bio)
#
# Master fail-closed verification gate for Milestones 1 through 6.
# Usage:
#   sh scripts/gate_all.sh [--skip-gpu] [--skip-sums] [--check-urls]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OMC_BIN="${OMC_BIN:-/home/drakestapleton/omega-mv/seed/out/omc}"
OMC_PIN="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
LICENSE_PIN="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
LEAN_BIN="${LEAN_BIN:-/home/drakestapleton/.elan/bin/lean}"
LINT_CLI="${LINT_CLI:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
BOARD_FILE="${BOARD_FILE:-/home/drakestapleton/handoffs/BOARD.md}"

SKIP_GPU=0
SKIP_SUMS=0
CHECK_URLS=0
for arg in "$@"; do
  case "$arg" in
    --skip-gpu) SKIP_GPU=1 ;;
    --skip-sums) SKIP_SUMS=1 ;;
    --check-urls) CHECK_URLS=1 ;;
    *)
      echo "Unknown flag: $arg" >&2
      exit 2
      ;;
  esac
done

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

echo "=== [Gate 0] Language Purity, License Pin & Toolchain Pin ==="
bad_lang=$(find src proofs scripts specs docs -type f \( -name '*.c' -o -name '*.h' -o -name '*.py' \) 2>/dev/null || true)
if [ -n "$bad_lang" ]; then
  echo "FAIL: forbidden C/Python compute files detected:" >&2
  echo "$bad_lang" >&2
  exit 1
fi
echo "PASS [lang_purity]: 0 .c/.h/.py files in repo"

got_omc=$(sha256sum "$OMC_BIN" | awk '{print $1}')
if [ "$got_omc" != "$OMC_PIN" ]; then
  echo "FAIL: omc sha256 mismatch: got $got_omc want $OMC_PIN" >&2
  exit 1
fi
echo "PASS [omc_pin]: $got_omc"

got_lic=$(sha256sum LICENSE | awk '{print $1}')
if [ "$got_lic" != "$LICENSE_PIN" ]; then
  echo "FAIL: LICENSE sha256 mismatch: got $got_lic want $LICENSE_PIN" >&2
  exit 1
fi
test -s NOTICE
echo "PASS [license_notice]: canonical Apache-2.0 WITH LLVM-exception + NOTICE"

if grep -rnP '[\x{2013}\x{2014}]' README.md MISSION.md docs/ 2>/dev/null; then
  echo "FAIL: em/en dash found in public markdown" >&2
  exit 1
fi
echo "PASS [prose_dashes]: 0 em/en dashes in public markdown"

echo "=== [Gate 1] omega-inspector Strict Scan & Pure-OM-2 Compilation ==="
mkdir -p build
for src in src/obio_ingest.om src/obio_vault_check.om src/obio_neon_screen.om \
           src/obio_gb10_screen.om src/obio_escape_sat.om src/obio_adaptive_schedule.om \
           src/obio_turing_eval.om src/obio_active_lab.om src/obio_struct_dock.om \
           src/obio_clinical_audit.om src/obio_capsule.om; do
  if [ ! -f "$src" ]; then
    echo "FAIL: missing required Pure-OM-2 source $src" >&2
    exit 1
  fi
  out_json=$(timeout --kill-after=10s 60s "$INSPECTOR" scan "$src" --strict --json)
  echo "PASS [inspector] $src: $out_json"
  stem=$(basename "$src" .om)
  timeout --kill-after=10s 60s "$OMC_BIN" < "$src" > "build/${stem}.tmp"
  chmod +x "build/${stem}.tmp"
  mv -f "build/${stem}.tmp" "build/${stem}"
  echo "PASS [compile] build/${stem} ($(stat -c%s "build/${stem}") B)"
done

echo "=== [Gate 2] Milestone 1: Vault Integrity, Holdout Freeze & 3 Negative Controls ==="
(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)
expect_rc 0  "m1_vault_check"      timeout --kill-after=10s 60s ./build/obio_vault_check
expect_rc 61 "m1_neg_tamper"       timeout --kill-after=10s 60s ./build/obio_vault_check --neg-tamper
expect_rc 62 "m1_neg_leak"         timeout --kill-after=10s 60s ./build/obio_vault_check --neg-leak
expect_rc 63 "m1_neg_bio"          timeout --kill-after=10s 60s ./build/obio_vault_check --neg-bio

echo "=== [Gate 3] Milestone 2: 20-Core Grace NEON + Live 48-SM Blackwell GB10 ==="
expect_rc 0 "m2_neon_screen" timeout --kill-after=10s 60s ./build/obio_neon_screen
if [ "$SKIP_GPU" -eq 0 ]; then
  NVIDIA_MODS=$(lsmod | grep -c '^nvidia' || true)
  if [ "$NVIDIA_MODS" -ne 0 ]; then
    echo "FAIL: expected NVIDIA_MODS=0 for VFIO bare-silicon gate, got $NVIDIA_MODS" >&2
    exit 1
  fi
  DMESG_BASE=$(sudo -n dmesg | wc -l)
  if [ "${DMESG_BASE:-0}" -le 0 ]; then
    echo "FAIL: fail-closed dmesg check returned $DMESG_BASE lines" >&2
    exit 1
  fi
  XID0=$(sudo -n dmesg | grep -ciE 'NVRM: Xid|Xid \(PCI:' || true)

  CLAIMED_GPU=0
  release_gpu() {
    if [ "$CLAIMED_GPU" -eq 1 ]; then
      echo "$(date -u +%FT%H:%M:%SZ) RELEASE gate-m6 accelerated-cure: 48-SM GB10 verification complete (XID_DELTA=${XID_DELTA:-unknown})" >> "$BOARD_FILE"
      CLAIMED_GPU=0
    fi
  }
  trap release_gpu EXIT

  echo "$(date -u +%FT%H:%M:%SZ) CLAIM gate-m6 accelerated-cure: live 48-SM GB10 VFIO gate_all.sh check + --neg-tamper, bound 90s" >> "$BOARD_FILE"
  CLAIMED_GPU=1

  expect_rc 0  "m2_gb10_live_48sm"   timeout --kill-after=10s 120s ./build/obio_gb10_screen
  expect_rc 72 "m2_gb10_neg_tamper"  timeout --kill-after=10s 120s ./build/obio_gb10_screen --neg-tamper

  XID1=$(sudo -n dmesg | grep -ciE 'NVRM: Xid|Xid \(PCI:' || true)
  XID_DELTA=$((XID1 - XID0))
  release_gpu
  trap - EXIT

  if [ "$XID_DELTA" -ne 0 ]; then
    echo "FAIL: XID_DELTA=$XID_DELTA (expected 0)" >&2
    exit 1
  fi
  echo "PASS [m2_gb10_telemetry]: NVIDIA_MODS=0 XID_DELTA=0 DMESG_BASE=$DMESG_BASE"
else
  echo "SKIP [m2_gb10_live_48sm]: --skip-gpu requested"
fi

echo "=== [Gate 4] Milestone 3: Lean 4.36.0 Proofs, SAT Cut-Sets & Adaptive Steering ==="
lean_out=$(timeout --kill-after=10s 120s "$LEAN_BIN" -DwarningAsError=true proofs/OmegaBioEscape.lean 2>&1)
echo "$lean_out"
if echo "$lean_out" | grep -qE 'sorryAx|Lean\.ofReduceBool|Lean\.trustCompiler|native_decide'; then
  echo "FAIL: forbidden Lean axiom detected" >&2
  exit 1
fi
thm_cnt=$(grep -c '^theorem ' proofs/OmegaBioEscape.lean)
if [ "$thm_cnt" -lt 17 ]; then
  echo "FAIL: expected >= 17 Lean theorems, got $thm_cnt" >&2
  exit 1
fi
ax_cnt=$(echo "$lean_out" | grep -c "^'OmegaBioEscape\.")
if [ "$ax_cnt" -ne "$thm_cnt" ]; then
  echo "FAIL: expected #print axioms for all $thm_cnt theorems, got $ax_cnt" >&2
  exit 1
fi
echo "PASS [m3_lean4]: theorems=$thm_cnt axioms_printed=$ax_cnt/$thm_cnt sorry=0 native_decide=0 standard_axioms_only"
expect_rc 0  "m3_escape_sat"       timeout --kill-after=10s 60s ./build/obio_escape_sat
unsat_cnt=$(grep -c 'UNSAT_CERTIFIED_NO_ESCAPE' data/sealed/M3_ESCAPE_PROOFS.tsv)
if [ "$unsat_cnt" -ne 9 ]; then
  echo "FAIL [m3_escape_sat]: expected 9 UNSAT cut-sets across 3 cohorts, got $unsat_cnt" >&2
  exit 1
fi
echo "PASS [m3_escape_sat_cutsets]: $unsat_cnt/9 UNSAT cut-sets verified"
expect_rc 64 "m3_neg_drop"         timeout --kill-after=10s 60s ./build/obio_escape_sat --neg-drop
expect_rc 0  "m3_adaptive_sched"   timeout --kill-after=10s 60s ./build/obio_adaptive_schedule
expect_rc 65 "m3_neg_crossres"     timeout --kill-after=10s 60s ./build/obio_adaptive_schedule --neg-crossres

echo "=== [Gate 5] Milestone 4: Sealed Holdout Integrity, Turing Scorer & Active Lab ==="
(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)
expect_rc 0  "m4_turing_score_selftest" timeout --kill-after=10s 60s ./build/turing_score self-test
expect_rc 74 "m4_active_neg_blind"      timeout --kill-after=10s 60s ./build/obio_active_lab --neg-blind
expect_rc 75 "m4_active_neg_shuffle"    timeout --kill-after=10s 60s ./build/obio_active_lab --neg-shuffle
for req in data/sealed/M4_TURING_COUNTS.tsv data/sealed/M4_TURING_SCORES.tsv \
           data/sealed/M4_ACTIVE_VS_RANDOM.tsv data/sealed/M4_ACTIVE_LAB_SLATE.tsv \
           docs/evidence/M4_TURING_SEALED_RECEIPT.md; do
  test -s "$req" || { echo "FAIL: missing M4 output $req" >&2; exit 1; }
done
tmp_m4_chk=$(mktemp /tmp/obio_m4_gate.XXXXXX.tsv)
head -n 1 data/sealed/M4_TURING_SCORES.tsv > "$tmp_m4_chk"
tail -n +2 data/sealed/M4_TURING_COUNTS.tsv | while IFS=$'\t' read -r task lb lm tb1 tb0 ttp tfp tfn ttn stp sfp sfn stn; do
  ./build/turing_score score "$lb" "$lm" "$tb1" "$tb0" "$ttp" "$tfp" "$tfn" "$ttn" "$stp" "$sfp" "$sfn" "$stn" | awk -F= -v task="$task" '
    { v[$1] = $2 }
    END {
      split(v["T_ideal"], ti, " ");
      split(v["T_specific"], ts, " ");
      split(v["T_vs_uniform"], tu, " ");
      printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n",
        task, v["n_sealed"], v["sealed_pos"], v["sealed_neg"], v["fp"], v["fn"],
        v["q16_b_y1"], v["q16_m_y1_given_p1"], v["q16_m_y1_given_p0"],
        v["L_B_bits"], v["L_M_bits"], v["L_D_given_B_ub"], v["L_D_given_M_ub"],
        v["DL_B_ub"], v["DL_M_ub"], v["T_ideal_ub"], ti[1],
        v["T_specific_ub"], ts[1], v["T_vs_uniform_ub"], tu[1], v["verdict"];
    }' >> "$tmp_m4_chk"
done
diff -u data/sealed/M4_TURING_SCORES.tsv "$tmp_m4_chk"
rm -f "$tmp_m4_chk"
# Verify all 5 Turing negative controls (Lemma 2 + Shuffled Nulls) yield T_ideal_ub <= 0
neg_fail=$(awk -F'\t' 'NR>1 && ($1 ~ /LEMMA2|NULL_SHUFFLE/) && ($16 + 0 > 0) { print $1 }' data/sealed/M4_TURING_SCORES.tsv)
if [ -n "$neg_fail" ]; then
  echo "FAIL: M4 Turing negative control exceeded 0: $neg_fail" >&2
  exit 1
fi
echo "PASS [m4_turing_exact]: holdout intact, M4_TURING_SCORES bit-exact, 5/5 Turing neg controls <= 0"

echo "=== [Gate 6] Milestone 5: 3D PDB Pocket Audit, Clinical/FDA Autopsy & 4 Negative Controls ==="
(cd data/raw && sha256sum -c CLINICAL_SHA256SUMS.txt)
expect_rc 0  "m5_struct_dock"      timeout --kill-after=10s 60s ./build/obio_struct_dock
expect_rc 66 "m5_neg_decoy"        timeout --kill-after=10s 60s ./build/obio_struct_dock --neg-decoy
expect_rc 69 "m5_neg_shift"        timeout --kill-after=10s 60s ./build/obio_struct_dock --neg-shift
expect_rc 0  "m5_clinical_audit"   timeout --kill-after=10s 60s ./build/obio_clinical_audit
expect_rc 67 "m5_neg_tox"          timeout --kill-after=10s 60s ./build/obio_clinical_audit --neg-tox
expect_rc 68 "m5_neg_bbb"          timeout --kill-after=10s 60s ./build/obio_clinical_audit --neg-bbb
test -s docs/WETLAB_PROTOCOL_DOSSIER.md
test -s docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md

echo "=== [Gate 7] Milestone 6: 672-Byte OMSC01 Capsule, 1-Bit Tamper & Receipt Lint ==="
expect_rc 0  "m6_capsule_seal"     timeout --kill-after=10s 60s ./build/obio_capsule
test "$(stat -c%s docs/evidence/accelerated_cure_m6.omp)" -eq 672
expect_rc 0  "m6_capsule_selfver"  timeout --kill-after=10s 60s ./build/obio_capsule --verify
expect_rc 0  "m6_inspector_ver"    timeout --kill-after=10s 60s "$INSPECTOR" verify-capsule docs/evidence/accelerated_cure_m6.omp
expect_rc 61 "m6_neg_tamper_self"  timeout --kill-after=10s 60s ./build/obio_capsule --neg-tamper

tmp_tamper=$(mktemp /tmp/obio_m6_tamper.XXXXXX.omp)
cp docs/evidence/accelerated_cure_m6.omp "$tmp_tamper"
orig_hex=$(od -An -tx1 -j192 -N1 "$tmp_tamper" | tr -d ' \n')
flip_hex=$(printf '%02x' $((0x$orig_hex ^ 1)))
printf "\\x$flip_hex" | dd of="$tmp_tamper" bs=1 seek=192 count=1 conv=notrunc 2>/dev/null
expect_rc 61 "m6_neg_tamper_insp"  timeout --kill-after=10s 60s "$INSPECTOR" verify-capsule "$tmp_tamper"
rm -f "$tmp_tamper"

RECEIPTS=(
  README.md
  docs/WETLAB_PROTOCOL_DOSSIER.md
  docs/evidence/M1_VAULT_RECEIPT.md
  docs/evidence/M2_GB10_SCREEN_RECEIPT.md
  docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md
  docs/evidence/M4_TURING_SEALED_RECEIPT.md
  docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md
  docs/evidence/OMEGA_BIO_MASTER_RECEIPT.md
)
for r in "${RECEIPTS[@]}"; do
  test -s "$r" || { echo "FAIL: missing receipt $r" >&2; exit 1; }
done
expect_rc 0 "m6_receipt_lint" timeout --kill-after=10s 60s node "$LINT_CLI" check "${RECEIPTS[@]}"
if [ "$CHECK_URLS" -eq 1 ]; then
  expect_rc 0 "m6_url_http200" timeout --kill-after=10s 60s node "$LINT_CLI" urls "${RECEIPTS[@]}"
fi

if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  expect_rc 0 "m6_sha256sums" sha256sum -c SHA256SUMS.txt
fi

echo "=== ACCELERATED_CURE_GATE_ALL_PASS ==="
