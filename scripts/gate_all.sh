#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Copyright 2026 M. Drake Stapleton (Accelerated Cure / Omega-Bio)
#
# Master fail-closed verification gate for Accelerated Cure:
#   - v1 Milestones 1-6 (OBIO01 vault, NEON/GB10, SAT cut-sets, M4 Turing replay, M5 PDB/clinical, M6 OMSC01)
#   - v2 Omega Evidentia (patched OMEV01 8/8 OMEC01 certificates)
#   - Native Zero-Lean Zero-Axiom Evidentia OMEV02 (commit 61ed15d6327b, proofs/OmegaBioLaws.evp -> .omev2)
#   - Track B Milestone B1 (OBIO02 5-source zero-low-quality ingestion & quarantine gate)
#
# Usage:
#   bash scripts/gate_all.sh [--skip-gpu] [--skip-sums] [--check-urls]
#   bash scripts/gate_all.sh --audit-only    # archived evidence + OMEV02 proofs, no new predictions/GPU

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OMC_BIN="${OMC_BIN:-/home/drakestapleton/omega-mv/seed/out/omc}"
OMC_PIN="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
LICENSE_PIN="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
EVIDENTIA_KERNEL_V2="${EVIDENTIA_KERNEL_V2:-/home/drakestapleton/.local/bin/evidentia_kernel_v2}"
EVIDENTIA_STORE="${EVIDENTIA_STORE:-/home/drakestapleton/.local/bin/evidentia_store}"
EVIDENTIA_KERNEL_V2_PIN="a660e71cdff2f96a90afdcac826ab643e9eb45d270e970b9facb5808020f60dc"
EVIDENTIA_STORE_PIN="f82d0e926b79bbbd3637d01c61d7e3464dbdd94f1900b74b78cfc57448889049"
OMEV02_ROOT_PIN="fdb6cece2440a310017fbc3b26acfb5a7c6e6654660dc3450bce3541f7d0c01e"
LINT_CLI="${LINT_CLI:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
BOARD_FILE="${BOARD_FILE:-/home/drakestapleton/handoffs/BOARD.md}"
EVIDENTIA_DIR="${EVIDENTIA_DIR:-/home/drakestapleton/workspace/omega-evidentia}"
VFIO_LOCK="${VFIO_LOCK:-/tmp/omega_vfio_ipc.lock}"
VRAM_LOCK="${VRAM_LOCK:-/tmp/omega_vfio_vram.lock}"

TURING_SOURCE="${TURING_SOURCE:-$HOME/workspace/omega-harness/skills/omega-turing-swarm/turing_score.om}"
AUDIT_ONLY=0
SKIP_GPU=0
SKIP_SUMS=0
CHECK_URLS=0
for arg in "$@"; do
  case "$arg" in
    --audit-only) AUDIT_ONLY=1 ;;
    --skip-gpu) SKIP_GPU=1 ;;
    --skip-sums) SKIP_SUMS=1 ;;
    --check-urls) CHECK_URLS=1 ;;
    *)
      echo "Unknown flag: $arg" >&2
      exit 2
      ;;
  esac
done

if [ "$AUDIT_ONLY" -eq 1 ] && [ "$#" -ne 1 ]; then
  echo "Use --audit-only on its own. It always checks both checksum lists." >&2
  exit 2
fi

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

check_digest() {
  local expected="$1" file="$2"
  printf '%s  %s\n' "$expected" "$file" | sha256sum --check --strict
}

echo "=== [Gate 0] Language Purity (Zero C/Python/Lean), License Pin & Toolchain Pin ==="
bad_lang=$(find src proofs scripts specs docs -type f \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.lean' \) 2>/dev/null || true)
if [ -n "$bad_lang" ]; then
  echo "FAIL: forbidden C/Python/Lean files detected:" >&2
  echo "$bad_lang" >&2
  exit 1
fi
echo "PASS [lang_purity]: 0 .c/.h/.py/.lean files in repo"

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

if LC_ALL=C.UTF-8 grep -rnP '[\x{2013}\x{2014}]' --include='*.md' README.md MISSION.md AUDIT.md docs/; then
  echo "FAIL: em/en dash found in public markdown" >&2
  exit 1
fi
echo "PASS [prose_dashes]: 0 em/en dashes in public markdown"

# Standalone Zero-Lean Zero-Axiom Evidentia OMEV02 (commit 61ed15d6327b) verification
check_omev02_proofs() (
  tmp_evp=$(mktemp -d /tmp/obio_omev02.XXXXXXXX)
  trap 'rm -rf -- "$tmp_evp"' EXIT

  check_digest "$EVIDENTIA_KERNEL_V2_PIN" "$EVIDENTIA_KERNEL_V2"
  check_digest "$EVIDENTIA_STORE_PIN" "$EVIDENTIA_STORE"

  # 1. Verify proofs/evid.manifest schema, module digest, and body_sha256
  grep -q '^format = "OMEV02-MANIFEST-V1"$' proofs/evid.manifest
  grep -q '^evidentia_kernel_commit = "61ed15d6327b"$' proofs/evid.manifest
  grep -q '^evidentia_max_axioms = 0$' proofs/evid.manifest
  evp_disk_sha=$(sha256sum proofs/OmegaBioLaws.evp | awk '{print $1}')
  grep -q "^sha256 = \"$evp_disk_sha\"\$" proofs/evid.manifest
  want_body_sha=$(sed -n 's/^body_sha256 = "\([0-9a-f]\{64\}\)"$/\1/p' proofs/evid.manifest)
  got_body_sha=$(head -n -1 proofs/evid.manifest | sha256sum | awk '{print $1}')
  if [ -z "$want_body_sha" ] || [ "$want_body_sha" != "$got_body_sha" ]; then
    echo "FAIL [evid.manifest]: body_sha256 mismatch (got=$got_body_sha want=$want_body_sha)" >&2
    exit 1
  fi
  echo "PASS [evid.manifest]: OMEV02-MANIFEST-V1 body_sha256=$got_body_sha"

  # 2. Deterministic re-authoring parity against committed OmegaBioLaws.omev2
  timeout --kill-after=10s 120s "$EVIDENTIA_STORE" author proofs/OmegaBioLaws.evp "$tmp_evp/rebuilt.omev2"
  cmp proofs/OmegaBioLaws.omev2 "$tmp_evp/rebuilt.omev2"
  echo "PASS [omev02_reauthor]: proofs/OmegaBioLaws.omev2 bit-exact deterministic"

  # 3. Clean-room zero-Lean, zero-axiom kernel verification with pinned Merkle root
  kv_out=$(env -i PATH=/usr/bin:/bin timeout --kill-after=10s 120s "$EVIDENTIA_KERNEL_V2" \
    --verify-v2 proofs/OmegaBioLaws.omev2 --no-axioms --require-root "$OMEV02_ROOT_PIN")
  echo "$kv_out"
  echo "$kv_out" | grep -q '^OMEV02_KERNEL_V2_PASS '
  echo "$kv_out" | grep -q "slab_merkle_root=$OMEV02_ROOT_PIN"
  echo "$kv_out" | grep -q 'axiom_mask=0 '
  echo "$kv_out" | grep -q 'declared_axioms=NONE$'
  echo "PASS [omev02_kernel_v2]: zero-Lean, zero-axiom verified (root=$OMEV02_ROOT_PIN)"

  # 4. Verify all 32 migrated theorems + exact type digests in correspondence_manifest.tsv
  timeout --kill-after=10s 60s "$EVIDENTIA_STORE" goals proofs/OmegaBioLaws.omev2 > "$tmp_evp/goals.txt"
  checked_goals=0
  while IFS=$'\t' read -r cid orig_src orig_nm evp_thm cat_nm ty_dig ax_str st_str; do
    [ "$cid" = "id" ] && continue
    if [ "$ax_str" != "NONE" ] || [ "$st_str" != "VERIFIED_OMEV02_ZERO_AXIOMS" ]; then
      echo "FAIL [correspondence]: bad status/axioms on $evp_thm" >&2
      exit 1
    fi
    if ! grep -qxF "goal $evp_thm $ty_dig" "$tmp_evp/goals.txt"; then
      echo "FAIL [correspondence]: missing or mismatched goal digest for $evp_thm" >&2
      exit 1
    fi
    checked_goals=$((checked_goals + 1))
  done < proofs/correspondence_manifest.tsv
  if [ "$checked_goals" -ne 32 ]; then
    echo "FAIL [correspondence]: expected 32 verified goals, got $checked_goals" >&2
    exit 1
  fi
  echo "PASS [correspondence_manifest]: 32/32 migrated theorems matched exact OMEV02 type digests"

  # 5. Four mandatory adversarial & tamper negative controls
  timeout --kill-after=10s 60s "$EVIDENTIA_STORE" author proofs/adversarial/spoof_nat.evp "$tmp_evp/spoof_nat.omev2" >/dev/null
  expect_rc 75 "omev02_neg_spoof_nat" env -i PATH=/usr/bin:/bin timeout --kill-after=10s 60s "$EVIDENTIA_KERNEL_V2" \
    --verify-v2 "$tmp_evp/spoof_nat.omev2" --no-axioms

  expect_rc 85 "omev02_neg_inject_axiom" timeout --kill-after=10s 60s "$EVIDENTIA_STORE" \
    author proofs/adversarial/inject_axiom.evp "$tmp_evp/inject_axiom.omev2"

  timeout --kill-after=10s 60s "$EVIDENTIA_STORE" author proofs/adversarial/wrong_prop.evp "$tmp_evp/wrong_prop.omev2" >/dev/null
  expect_rc 76 "omev02_neg_wrong_prop" env -i PATH=/usr/bin:/bin timeout --kill-after=10s 60s "$EVIDENTIA_KERNEL_V2" \
    --verify-v2 "$tmp_evp/wrong_prop.omev2" --no-axioms

  cp proofs/OmegaBioLaws.omev2 "$tmp_evp/tamper.omev2"
  orig_hex=$(od -An -tx1 -j200 -N1 "$tmp_evp/tamper.omev2" | tr -d ' \n')
  flip_hex=$(printf '%02x' $((0x$orig_hex ^ 1)))
  printf "\\x$flip_hex" | dd of="$tmp_evp/tamper.omev2" bs=1 seek=200 count=1 conv=notrunc 2>/dev/null
  expect_rc 74 "omev02_neg_1bit_tamper" env -i PATH=/usr/bin:/bin timeout --kill-after=10s 60s "$EVIDENTIA_KERNEL_V2" \
    --verify-v2 "$tmp_evp/tamper.omev2" --no-axioms --require-root "$OMEV02_ROOT_PIN"
)

# Replay uses the saved counts and never invokes the original evaluator.
replay_saved_scores() (
  tmp=$(mktemp -d /tmp/obio_scores.XXXXXXXX)
  trap 'rm -rf -- "$tmp"' EXIT
  scorer="$tmp/turing_score"
  tmp_m4_chk="$tmp/scores.tsv"
  if [ -f "$TURING_SOURCE" ]; then
    check_digest 3045ec6842895b6d2831b6988bbbb313d87152f3e4b31682bfc9f9a6add5fce4 "$TURING_SOURCE"
    timeout --kill-after=10s 60s "$OMC_BIN" < "$TURING_SOURCE" > "$scorer"
    chmod 700 "$scorer"
  else
    scorer=./build/turing_score
  fi
  check_digest 42ee533320c8fefa3ccf6be980fae5d9fecbaf60523211eddb562e7b22e35b5c "$scorer"
  expect_rc 0 "m4_turing_score_selftest" timeout --kill-after=10s 60s "$scorer" self-test
  head -n 1 data/sealed/M4_TURING_SCORES.tsv > "$tmp_m4_chk"
  tail -n +2 data/sealed/M4_TURING_COUNTS.tsv | while IFS=$'\t' read -r task lb lm tb1 tb0 ttp tfp tfn ttn stp sfp sfn stn; do
    "$scorer" score "$lb" "$lm" "$tb1" "$tb0" "$ttp" "$tfp" "$tfn" "$ttn" "$stp" "$sfp" "$sfn" "$stn" | awk -F= -v task="$task" '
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
  awk -F'\t' '
    NR > 1 {
      if (seen[$1]++) bad = 1
      if ($1 ~ /_(LEMMA2_MEMORIZER|NULL_SHUFFLE)$/) {
        if ($16 !~ /^-?[0-9]+$/ || $16 + 0 > 0) bad = 1
        n++
      }
    }
    END { exit (bad || n != 5 || NR != 10) }
  ' "$tmp_m4_chk" || { echo "FAIL [m4] check rows and control gains" >&2; exit 1; }
  echo "PASS [m4_turing_exact]: 9 saved rows reproduced, 5 controls non-positive"
)

# Historical v2 OMEV01 proof + 8/8 OMEC01 empirical certificates (patched OMEV01 kernel, zero Lean)
check_evidentia_certs() (
  tmp_swap=$(mktemp -d /tmp/obio_v2_swap.XXXXXXXX)
  trap 'rm -rf -- "$tmp_swap"' EXIT
  check_digest 0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8 "$EVIDENTIA_DIR/build/evidentia_kernel"
  check_digest 8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e "$EVIDENTIA_DIR/build/evidentia_cert"
  expect_rc 0 "v2_evidentia_kernel_verify" timeout --kill-after=10s 60s "$EVIDENTIA_DIR/build/evidentia_kernel" \
    --verify data/sealed/v2_core.omev --emit-manifest "$tmp_swap/core.tsv"
  cmp data/sealed/v2_core.manifest.tsv "$tmp_swap/core.tsv"

  for stem in v2_turing_pos v2_turing_neg_almanac v2_turing_neg_anchor v2_selectivity v2_modules v2_interval_flux_inconclusive v2_adaptive_mutation v2_almanac_pk_contradicted; do
    expect_rc 0 "v2_cert_${stem}" timeout --kill-after=10s 60s "$EVIDENTIA_DIR/build/evidentia_cert" verify "data/sealed/${stem}.omec" "data/sealed/${stem}.emanifest.tsv"
  done

  cp data/sealed/M4_TURING_SCORES.tsv "$tmp_swap/swapped.tsv"
  echo "TAMPERED_ROW" >> "$tmp_swap/swapped.tsv"
  sed "s|data/sealed/M4_TURING_SCORES.tsv|$tmp_swap/swapped.tsv|g" data/sealed/v2_turing_pos.emanifest.tsv > "$tmp_swap/swapped.emanifest.tsv"
  expect_rc 74 "v2_dataset_swap_cert_reject" timeout --kill-after=10s 60s "$EVIDENTIA_DIR/build/evidentia_cert" verify data/sealed/v2_turing_pos.omec "$tmp_swap/swapped.emanifest.tsv"
  expect_rc 0  "v2_dataset_swap_kernel_ok"   timeout --kill-after=10s 60s "$EVIDENTIA_DIR/build/evidentia_kernel" --verify data/sealed/v2_core.omev
)

check_receipts() {
  local r
  local -a RECEIPTS=(
    README.md
    AUDIT.md
    docs/EVIDENTIA_M2B_AUDIT.md
    specs/OBIO02_HYGIENE_SPEC.md
    docs/evidence/B1_OBIO02_INGEST_RECEIPT.md
    docs/evidence/VERIFIER_REPLAY.md
    docs/WETLAB_PROTOCOL_DOSSIER.md
    docs/evidence/M1_VAULT_RECEIPT.md
    docs/evidence/M2_GB10_SCREEN_RECEIPT.md
    docs/evidence/M3_ESCAPE_PROOF_RECEIPT.md
    docs/evidence/M4_TURING_SEALED_RECEIPT.md
    docs/evidence/M5_STRUCT_CLINICAL_RECEIPT.md
    docs/evidence/OMEGA_BIO_MASTER_RECEIPT.md
    docs/evidence/V2_EVIDENTIA_BENCHMARK_RECEIPT.md
  )
  for r in "${RECEIPTS[@]}"; do
    test -s "$r" || { echo "FAIL: missing receipt $r" >&2; exit 1; }
  done
  test -s docs/evidence/lean_to_evidentia_cutover_parity.txt
  expect_rc 0 "m6_v2_receipt_lint" timeout --kill-after=10s 60s node "$LINT_CLI" check "${RECEIPTS[@]}"
  if [ "$CHECK_URLS" -eq 1 ]; then
    expect_rc 0 "m6_v2_url_http200" timeout --kill-after=10s 60s node "$LINT_CLI" urls "${RECEIPTS[@]}"
  fi
}

if [ "$AUDIT_ONLY" -eq 1 ]; then
  echo "=== Archived evidence + Native OMEV02 Zero-Lean Audit ==="
  sha256sum --quiet --strict --check SHA256SUMS.txt
  sha256sum --quiet --strict --check docs/evidence/SHA256SUMS.txt
  check_omev02_proofs
  replay_saved_scores
  expect_rc 0 "m6_inspector_ver" timeout --kill-after=10s 60s "$INSPECTOR" verify-capsule docs/evidence/accelerated_cure_m6.omp
  check_evidentia_certs
  check_receipts
  if [ -f data/sealed/obio02_verified.bin ]; then
    sha256sum --strict --check data/sealed/OBIO02_OUTPUT_SHA256SUMS.txt
  else
    echo "NOT_RUN [B1 vault hash] local binary absent"
  fi
  echo "NOT_RUN [workloads] raw ingestion, training, holdout evaluation, GPU"
  echo "=== ACCELERATED_CURE_ARCHIVE_AUDIT_PASS ==="
  exit 0
fi

echo "=== [Gate 1] omega-inspector Strict Scan & Pure-OM-2 Compilation ==="
mkdir -p build
for src in src/obio_ingest.om src/obio_ingest_v2.om src/obio_vault_check.om src/obio_neon_screen.om \
           src/obio_gb10_screen.om src/obio_escape_sat.om src/obio_adaptive_schedule.om \
           src/obio_turing_eval.om src/obio_active_lab.om src/obio_struct_dock.om \
           src/obio_clinical_audit.om src/obio_capsule.om \
           src/obio_v2_modules_selectivity.om src/obio_v2_interval_flux.om; do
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

  expect_rc 0  "m2_gb10_live_48sm"   timeout --kill-after=10s 120s flock -w 90 "$VRAM_LOCK" flock -w 90 "$VFIO_LOCK" ./build/obio_gb10_screen
  expect_rc 72 "m2_gb10_neg_tamper"  timeout --kill-after=10s 120s flock -w 90 "$VRAM_LOCK" flock -w 90 "$VFIO_LOCK" ./build/obio_gb10_screen --neg-tamper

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
  echo "NOT_RUN [m2_gb10_live_48sm]: --skip-gpu requested"
fi

echo "=== [Gate 4] Native Zero-Lean OMEV02 Proofs (32/32 Laws, 4/4 Adversarial), SAT Cut-Sets & Adaptive Steering ==="
check_omev02_proofs
test -s specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv || { echo "FAIL: missing specs/FDA_SYSTEMIC_HUMAN_WHITELIST.tsv" >&2; exit 1; }
expect_rc 0  "m3_escape_sat"       timeout --kill-after=10s 60s ./build/obio_escape_sat
unsat_cnt=$(grep -c 'UNSAT_CERTIFIED_NO_ESCAPE' data/sealed/M3_ESCAPE_PROOFS.tsv)
if [ "$unsat_cnt" -ne 9 ]; then
  echo "FAIL [m3_escape_sat]: expected 9 UNSAT cut-sets across 3 cohorts, got $unsat_cnt" >&2
  exit 1
fi
if grep -qiE 'thiram|podophyllotoxin|trapidil' data/sealed/M3_ESCAPE_PROOFS.tsv; then
  echo "FAIL [m3_systemic_filter]: forbidden non-systemic agent leaked into M3_ESCAPE_PROOFS.tsv" >&2
  exit 1
fi
echo "PASS [m3_escape_sat_cutsets]: $unsat_cnt/9 UNSAT systemic-human cut-sets verified (0 non-systemic agents)"
expect_rc 64 "m3_neg_drop"         timeout --kill-after=10s 60s ./build/obio_escape_sat --neg-drop
expect_rc 76 "m3_neg_non_systemic" timeout --kill-after=10s 60s ./build/obio_escape_sat --neg-non-systemic
expect_rc 0  "m3_adaptive_sched"   timeout --kill-after=10s 60s ./build/obio_adaptive_schedule
expect_rc 65 "m3_neg_crossres"     timeout --kill-after=10s 60s ./build/obio_adaptive_schedule --neg-crossres

echo "=== [Gate 5] Milestone 4: Sealed Holdout Integrity, Turing Scorer & Active Lab ==="
(cd data/sealed && sha256sum -c HOLDOUT_COMMITMENT.sha256)
expect_rc 74 "m4_active_neg_blind"      timeout --kill-after=10s 60s ./build/obio_active_lab --neg-blind
expect_rc 75 "m4_active_neg_shuffle"    timeout --kill-after=10s 60s ./build/obio_active_lab --neg-shuffle
for req in data/sealed/M4_TURING_COUNTS.tsv data/sealed/M4_TURING_SCORES.tsv \
           data/sealed/M4_ACTIVE_VS_RANDOM.tsv data/sealed/M4_ACTIVE_LAB_SLATE.tsv \
           docs/evidence/M4_TURING_SEALED_RECEIPT.md; do
  test -s "$req" || { echo "FAIL: missing M4 output $req" >&2; exit 1; }
done
replay_saved_scores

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

echo "=== [Gate 7] Milestone 6: 672-Byte OMSC01 Capsule & 1-Bit Tamper ==="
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

echo "=== [Gate 8] Accelerated Cure v2: Critiques #1-#5 & 8/8 Patched OMEC01 Certificates ==="
crit_cnt=$(tail -n +2 specs/CRITIQUES_V2.tsv | grep -c '^CRIT-0[1-5]')
wetlab_open=$(tail -n +2 specs/CRITIQUES_V2.tsv | grep -c 'OPEN_WETLAB_PREREQUISITE')
if [ "$crit_cnt" -ne 5 ] || [ "$wetlab_open" -ne 5 ]; then
  echo "FAIL [v2_critiques]: expected 5/5 critiques with 5/5 OPEN_WETLAB_PREREQUISITE, got $crit_cnt/$wetlab_open" >&2
  exit 1
fi
echo "PASS [v2_critiques]: 5/5 critiques registered, 5/5 honestly OPEN_WETLAB_PREREQUISITE"

expect_rc 0  "v2_modules_selectivity"    timeout --kill-after=10s 60s ./build/obio_v2_modules_selectivity
expect_rc 62 "v2_neg_leak_holdout"       timeout --kill-after=10s 60s ./build/obio_v2_modules_selectivity --neg-leak-holdout
expect_rc 63 "v2_neg_false_selectivity"  timeout --kill-after=10s 60s ./build/obio_v2_modules_selectivity --neg-false-selectivity
expect_rc 0  "v2_interval_flux"          timeout --kill-after=10s 60s ./build/obio_v2_interval_flux
expect_rc 66 "v2_neg_leak_cross"         timeout --kill-after=10s 60s ./build/obio_v2_interval_flux --neg-leak-cross
expect_rc 67 "v2_neg_antag"              timeout --kill-after=10s 60s ./build/obio_v2_interval_flux --neg-antag
expect_rc 68 "v2_neg_pk_hypoxic"         timeout --kill-after=10s 60s ./build/obio_v2_interval_flux --neg-pk-hypoxic

check_evidentia_certs

echo "=== [Gate 9] Track B Milestone B1: OBIO02 5-Source Hygiene & Quarantine Gate ==="
if [ -d data/raw/obio02 ]; then
  expect_rc 0 "b1_test_suite" bash tests/test_b1.sh
else
  echo "NOT_RUN [b1_test_suite]: local data/raw/obio02 cache absent"
fi

check_receipts

if [ "$SKIP_SUMS" -eq 0 ]; then
  expect_rc 0 "m6_v2_sha256sums" sha256sum --strict --check SHA256SUMS.txt
  expect_rc 0 "m6_v2_evidence_sha256sums" sha256sum --strict --check docs/evidence/SHA256SUMS.txt
fi

echo "=== ACCELERATED_CURE_OMEV02_B1_GATE_ALL_PASS ==="
