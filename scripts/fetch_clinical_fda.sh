#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Copyright 2026 M. Drake Stapleton (Accelerated Cure / Omega-Bio)
#
# Milestone 5B: Reproducible Public Clinical Registry & FAERS JSON Fetcher
# Fetches live JSON snapshots from ClinicalTrials.gov API v2 and OpenFDA
# FAERS public event-count API for all 16 M3 compounds & comparators plus
# cohort-specific and combination queries, then locks SHA-256 digests in
# data/raw/CLINICAL_SHA256SUMS.txt.
# Zero Python/jq compute; all JSON parsing runs in Pure-OM-2 src/obio_clinical_audit.om.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RAW="$ROOT/data/raw"
mkdir -p "$RAW"

CT_FIELDS="NCTId,BriefTitle,OverallStatus,Phase,Condition,InterventionName"

fetch_ctgov() {
  local fname="$1"
  local intr="$2"
  local cond="$3"
  local dest="$RAW/$fname"
  local url="https://clinicaltrials.gov/api/v2/studies?query.intr=${intr}&query.cond=${cond}&pageSize=20&countTotal=true&fields=${CT_FIELDS}"

  local code
  code="$(timeout --kill-after=10s 60s curl -sS -L --retry 3 --retry-delay 2 -w '%{http_code}' -o "$dest.part" "$url")"
  if [[ "$code" != "200" ]]; then
    echo "[ERROR] ClinicalTrials.gov HTTP $code for $fname ($url)" >&2
    rm -f "$dest.part"
    exit 1
  fi
  if [[ ! -s "$dest.part" ]]; then
    echo "[ERROR] Empty JSON response for $fname" >&2
    rm -f "$dest.part"
    exit 1
  fi
  mv -f "$dest.part" "$dest"
  echo "[CTGOV-200] $fname ($(stat -c%s "$dest") B) intr=${intr} cond=${cond}"
}

fetch_openfda() {
  local drug_lower="$1"
  local drug_upper="$2"
  local fname="openfda_${drug_lower}.json"
  local dest="$RAW/$fname"
  local url="https://api.fda.gov/drug/event.json?search=patient.drug.medicinalproduct:%22${drug_upper}%22&count=patient.reaction.reactionmeddrapt.exact&limit=15"

  local code
  code="$(timeout --kill-after=10s 60s curl -sS -L --retry 3 --retry-delay 2 -w '%{http_code}' -o "$dest.part" "$url")"
  if [[ "$code" == "200" ]]; then
    if [[ ! -s "$dest.part" ]]; then
      echo "[ERROR] Empty OpenFDA 200 JSON response for $fname" >&2
      rm -f "$dest.part"
      exit 1
    fi
    mv -f "$dest.part" "$dest"
    echo "[OPENFDA-200] $fname ($(stat -c%s "$dest") B) drug=${drug_upper}"
  elif [[ "$code" == "404" ]]; then
    if [[ ! -s "$dest.part" ]]; then
      printf '{"error":{"code":"NOT_FOUND","message":"No matches found!"},"results":[]}\n' > "$dest.part"
    fi
    mv -f "$dest.part" "$dest"
    echo "[OPENFDA-404-ZERO-FAERS] $fname ($(stat -c%s "$dest") B) drug=${drug_upper} (0 FAERS entries logged honestly)"
  else
    echo "[ERROR] OpenFDA HTTP $code for $fname ($url)" >&2
    rm -f "$dest.part"
    exit 1
  fi
  sleep 0.2
}

echo "=== [M5B Fetch 1/3] ClinicalTrials.gov API v2: 16 Compounds (Primary & Multi-Cohort Indications) ==="
# PDAC M3 winners & comparators
fetch_ctgov "ctgov_trametinib.json"          "trametinib"      "pancreatic+cancer"
fetch_ctgov "ctgov_romidepsin.json"          "romidepsin"      "pancreatic+cancer"
fetch_ctgov "ctgov_ceritinib.json"           "ceritinib"       "pancreatic+cancer"
fetch_ctgov "ctgov_podophyllotoxin.json"     "podophyllotoxin" "pancreatic+cancer"
fetch_ctgov "ctgov_panobinostat.json"        "panobinostat"    "pancreatic+cancer"
fetch_ctgov "ctgov_erlotinib_pdac.json"      "erlotinib"       "pancreatic+cancer"
fetch_ctgov "ctgov_regorafenib_pdac.json"    "regorafenib"     "pancreatic+cancer"

# GBM M3 winners & comparators
fetch_ctgov "ctgov_belinostat.json"          "belinostat"      "glioblastoma"
fetch_ctgov "ctgov_thiram.json"              "thiram"          "glioblastoma"
fetch_ctgov "ctgov_ruxolitinib.json"         "ruxolitinib"     "glioblastoma"
fetch_ctgov "ctgov_trapidil.json"            "trapidil"        "glioblastoma"
fetch_ctgov "ctgov_podophyllotoxin_gbm.json" "podophyllotoxin" "glioblastoma"
fetch_ctgov "ctgov_lapatinib.json"           "lapatinib"       "glioblastoma"
fetch_ctgov "ctgov_lenvatinib.json"          "lenvatinib"      "glioblastoma"
fetch_ctgov "ctgov_regorafenib.json"         "regorafenib"     "glioblastoma"
fetch_ctgov "ctgov_erlotinib_gbm.json"       "erlotinib"       "glioblastoma"
fetch_ctgov "ctgov_sirolimus_gbm.json"       "sirolimus"       "glioblastoma"

# KRAS-NSCLC M3 winners & comparators
fetch_ctgov "ctgov_copanlisib.json"            "copanlisib"      "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_romidepsin_nsclc.json"      "romidepsin"      "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_ceritinib_nsclc.json"       "ceritinib"       "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_podophyllotoxin_nsclc.json" "podophyllotoxin" "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_panobinostat_nsclc.json"    "panobinostat"    "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_erlotinib.json"             "erlotinib"       "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_bortezomib.json"            "bortezomib"      "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_lapatinib_nsclc.json"       "lapatinib"       "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_sirolimus.json"             "sirolimus"       "non-small+cell+lung+cancer"

echo "=== [M5B Fetch 2/3] ClinicalTrials.gov API v2: 9 M3 Escape-Proof Cut-Sets & 3 Clinical Comparators ==="
# 9 M3 minimal escape-proof combinations (PDAC 1-3, GBM 1-3, KRAS-NSCLC 1-3)
fetch_ctgov "ctgov_combo_pdac_1.json"  "trametinib+romidepsin+ceritinib"        "pancreatic+cancer"
fetch_ctgov "ctgov_combo_pdac_2.json"  "trametinib+podophyllotoxin+romidepsin"  "pancreatic+cancer"
fetch_ctgov "ctgov_combo_pdac_3.json"  "panobinostat+trametinib+ceritinib"      "pancreatic+cancer"
fetch_ctgov "ctgov_combo_gbm_1.json"   "belinostat+thiram+podophyllotoxin"      "glioblastoma"
fetch_ctgov "ctgov_combo_gbm_2.json"   "belinostat+podophyllotoxin+ruxolitinib" "glioblastoma"
fetch_ctgov "ctgov_combo_gbm_3.json"   "belinostat+thiram+trapidil"             "glioblastoma"
fetch_ctgov "ctgov_combo_nsclc_1.json" "podophyllotoxin+romidepsin+copanlisib"  "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_combo_nsclc_2.json" "romidepsin+ceritinib+copanlisib"        "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_combo_nsclc_3.json" "panobinostat+podophyllotoxin+copanlisib" "non-small+cell+lung+cancer"

# 3 clinical benchmark comparator combinations from the same 16 drugs
fetch_ctgov "ctgov_combo_cmp_bortezomib_erlotinib_nsclc.json" "bortezomib+erlotinib" "non-small+cell+lung+cancer"
fetch_ctgov "ctgov_combo_cmp_erlotinib_sirolimus_gbm.json"    "erlotinib+sirolimus"  "glioblastoma"
fetch_ctgov "ctgov_combo_cmp_lapatinib_sirolimus_nsclc.json"  "lapatinib+sirolimus"  "non-small+cell+lung+cancer"

echo "=== [M5B Fetch 3/3] OpenFDA Public FAERS Event-Count API: All 16 Compounds ==="
fetch_openfda "trametinib"      "TRAMETINIB"
fetch_openfda "romidepsin"      "ROMIDEPSIN"
fetch_openfda "ceritinib"       "CERITINIB"
fetch_openfda "podophyllotoxin" "PODOPHYLLOTOXIN"
fetch_openfda "panobinostat"    "PANOBINOSTAT"
fetch_openfda "belinostat"      "BELINOSTAT"
fetch_openfda "thiram"          "THIRAM"
fetch_openfda "ruxolitinib"     "RUXOLITINIB"
fetch_openfda "trapidil"        "TRAPIDIL"
fetch_openfda "copanlisib"      "COPANLISIB"
fetch_openfda "erlotinib"       "ERLOTINIB"
fetch_openfda "bortezomib"      "BORTEZOMIB"
fetch_openfda "lapatinib"       "LAPATINIB"
fetch_openfda "lenvatinib"      "LENVATINIB"
fetch_openfda "regorafenib"     "REGORAFENIB"
fetch_openfda "sirolimus"       "SIROLIMUS"

echo "=== [M5B Lock] Writing data/raw/CLINICAL_SHA256SUMS.txt ==="
(
  cd "$RAW"
  LC_ALL=C sha256sum ctgov_*.json openfda_*.json > CLINICAL_SHA256SUMS.txt
  sha256sum -c CLINICAL_SHA256SUMS.txt > /dev/null
)

echo "[DONE] Locked $(wc -l < "$RAW/CLINICAL_SHA256SUMS.txt") real clinical/FAERS JSON files in data/raw/CLINICAL_SHA256SUMS.txt"
