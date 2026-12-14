#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Copyright 2026 M. Drake Stapleton (Accelerated Cure / Omega-Bio)
#
# OBIO02 Real Public 5-Source Biomedical Dataset Fetcher.
# Downloads ONLY genuine open-access upstream files, verifies HTTP 200 and
# upstream MD5s where provided, uncompresses archives cleanly for Pure-OM-2
# streaming, and checks cached and newly fetched files against the committed SHA-256 list.
# ZERO Python/jq/awk compute.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RAW="$ROOT/data/raw/obio02"
SUMS_FILE="$ROOT/data/raw/OBIO02_RAW_SHA256SUMS.txt"
mkdir -p "$RAW"

fetch_file() {
  local name="$1"
  local url="$2"
  local expected_md5="${3:-}"
  local dest="$RAW/$name"

  if [[ -f "$dest" && -s "$dest" ]]; then
    if [[ -n "$expected_md5" ]]; then
      local got
      got="$(md5sum "$dest" | cut -d' ' -f1)"
      if [[ "$got" == "$expected_md5" ]]; then
        echo "[SKIP-OK] $name (md5 verified)"
        return 0
      fi
      echo "[RE-FETCH] $name (md5 mismatch: got=$got expected=$expected_md5)"
      rm -f "$dest"
    else
      echo "[SKIP-OK] $name (present)"
      return 0
    fi
  fi

  echo "[FETCH] $name <- $url"
  local http_code
  http_code="$(timeout --kill-after=10s 120s curl -fL --retry 3 --retry-delay 2 \
    --silent --show-error -w '%{http_code}' -o "$dest.part" "$url")"
  if [[ "$http_code" != "200" ]]; then
    echo "[ERROR] Expected HTTP 200 for $name, got HTTP $http_code" >&2
    rm -f "$dest.part"
    exit 1
  fi
  mv -f "$dest.part" "$dest"

  if [[ -n "$expected_md5" ]]; then
    local got
    got="$(md5sum "$dest" | cut -d' ' -f1)"
    if [[ "$got" != "$expected_md5" ]]; then
      echo "[ERROR] MD5 mismatch for $name: got=$got expected=$expected_md5" >&2
      rm -f "$dest"
      exit 1
    fi
    echo "[MD5-OK] $name ($got, HTTP $http_code, $(stat -c%s "$dest") B)"
  else
    echo "[OK] $name (HTTP $http_code, $(stat -c%s "$dest") B)"
  fi
}

# 1. US FDA Orange Book (Official Electronic Orange Book Zip -> products.txt)
fetch_file "fda_orange_book.zip" \
  "https://www.fda.gov/media/76860/download"

if [[ ! -s "$RAW/fda_orange_book_products.txt" ]]; then
  echo "[UNZIP] fda_orange_book_products.txt"
  timeout --kill-after=10s 120s unzip -p "$RAW/fda_orange_book.zip" products.txt > "$RAW/fda_orange_book_products.txt.tmp"
  mv -f "$RAW/fda_orange_book_products.txt.tmp" "$RAW/fda_orange_book_products.txt"
fi

# 2. Broad PRISM Repurposing 19Q4 Secondary Screen (8-point dose-response curves)
# DOI: 10.6084/m9.figshare.9393293.v4
fetch_file "prism_secondary_dose_response.csv" \
  "https://ndownloader.figshare.com/files/20237739" \
  "e629b9d505ad3d6bf65fde96f1c54bee"

# 3. B3DB Blood-Brain Barrier Database (Experimentally measured logBB)
# DOI: 10.1038/s41597-021-01069-5 (theochem/B3DB)
fetch_file "b3db_regression.tsv" \
  "https://raw.githubusercontent.com/theochem/B3DB/main/B3DB/B3DB_regression.tsv"

# 4. GTEx v8 Adult Human Tissue Median Expression (54 healthy human tissues, TPM)
# DOI: 10.1126/science.aaz1776
fetch_file "gtex_v8_gene_median_tpm.gct.gz" \
  "https://storage.googleapis.com/adult-gtex/bulk-gex/v8/rna-seq/GTEx_Analysis_2017-06-05_v8_RNASeQCv1.1.9_gene_median_tpm.gct.gz"

if [[ ! -s "$RAW/gtex_v8_gene_median_tpm.gct" ]]; then
  echo "[GUNZIP] gtex_v8_gene_median_tpm.gct"
  timeout --kill-after=10s 120s gzip -dc "$RAW/gtex_v8_gene_median_tpm.gct.gz" > "$RAW/gtex_v8_gene_median_tpm.gct.tmp"
  mv -f "$RAW/gtex_v8_gene_median_tpm.gct.tmp" "$RAW/gtex_v8_gene_median_tpm.gct"
fi

# 5. Wellcome Sanger GDSC2 Fitted Dose Response (Independent European Lab Replication)
# DOI: 10.6084/m9.figshare.22362739.v1
fetch_file "gdsc2_fitted_dose_response.csv" \
  "https://ndownloader.figshare.com/files/39806563" \
  "8d2483d41bae3de071bb8a84e0a4c357"

# Compare to the reviewed inventory. A new release needs a separate source review.
(
  cd "$ROOT"
  sha256sum --strict --check "$SUMS_FILE"
)

echo "[DONE] Checked OBIO02 files against data/raw/OBIO02_RAW_SHA256SUMS.txt"
