#!/usr/bin/env bash
set -euo pipefail

# Accelerated Cure: Reproducible Real Public Cancer Dataset Fetcher
# Downloads immutable raw snapshots from DepMap 24Q4, Broad PRISM 19Q4,
# NIH/NCI-ALMANAC, and RCSB PDB, checks upstream MD5s where provided,
# and writes data/raw/RAW_SHA256SUMS.txt.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RAW="$ROOT/data/raw"
mkdir -p "$RAW"

fetch_file() {
  local name="$1"
  local url="$2"
  local expected_md5="${3:-}"
  local dest="$RAW/$name"

  if [[ -f "$dest" && -s "$dest" ]]; then
    if [[ -n "$expected_md5" ]]; then
      local got
      got="$(md5sum "$dest" | awk '{print $1}')"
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
  timeout --kill-after=15s 300s curl -fL --retry 3 --retry-delay 2 --silent --show-error -o "$dest.part" "$url"
  mv -f "$dest.part" "$dest"

  if [[ -n "$expected_md5" ]]; then
    local got
    got="$(md5sum "$dest" | awk '{print $1}')"
    if [[ "$got" != "$expected_md5" ]]; then
      echo "[ERROR] MD5 mismatch for $name: got=$got expected=$expected_md5" >&2
      rm -f "$dest"
      exit 1
    fi
    echo "[MD5-OK] $name ($got)"
  fi
}

# 1. Broad DepMap 24Q4 Public (DOI: 10.25452/figshare.plus.27993248.v1, CC BY 4.0)
fetch_file "depmap_Model.csv" \
  "https://ndownloader.figshare.com/files/51065297" \
  "675210d17675f3517b0ce39a3c274f16"

fetch_file "depmap_CRISPRGeneEffect.csv" \
  "https://ndownloader.figshare.com/files/51064667" \
  "6edf7ade09b9b34199210b559d4745d3"

fetch_file "depmap_OmicsSomaticMutations.csv" \
  "https://ndownloader.figshare.com/files/51065732" \
  "7bdba347a1602fe96d5654a74d6e52f1"

fetch_file "depmap_OmicsExpressionProteinCodingGenesTPMLogp1.csv" \
  "https://ndownloader.figshare.com/files/51065489" \
  "71794802b750ce77c422dad0720a40af"

# 2. Broad PRISM Repurposing 19Q4 Primary Screen (DOI: 10.6084/m9.figshare.9393293.v4)
fetch_file "prism_primary_logfold_change.csv" \
  "https://ndownloader.figshare.com/files/20237709" \
  "47ee90bbca457ed07c238f1803018033"

fetch_file "prism_primary_treatment_info.csv" \
  "https://ndownloader.figshare.com/files/20237715" \
  "ec1da11ef0710944269cdd783b5bd341"

# 3. NIH / NCI-ALMANAC Full 2-Drug Human Cancer Combination Screen
fetch_file "almanac_ComboDrugGrowth_Nov2017.zip" \
  "https://wiki.nci.nih.gov/download/attachments/338237347/ComboDrugGrowth_Nov2017.zip"

fetch_file "almanac_ComboCompoundNames_small.txt" \
  "https://wiki.nci.nih.gov/download/attachments/338237347/ComboCompoundNames_small.txt"

fetch_file "almanac_ALMANAC_DataFields.txt" \
  "https://wiki.nci.nih.gov/download/attachments/338237347/ALMANAC_DataFields.txt"

if [[ ! -s "$RAW/ComboDrugGrowth_Nov2017.csv" ]]; then
  echo "[UNZIP] ComboDrugGrowth_Nov2017.csv"
  timeout --kill-after=10s 120s unzip -o -q "$RAW/almanac_ComboDrugGrowth_Nov2017.zip" -d "$RAW"
fi

# 4. Real 3D RCSB PDB Co-Crystal Structures for Target Pocket Audit (Milestone 5)
# 6OIM: KRAS G12C + Sotorasib | 7RPZ: KRAS G12D + MRTX1133 | 4HJO: EGFR + Erlotinib
# 5EHR: SHP2 + SHP099 | 5L2I: CDK6 + Palbociclib | 6GUE: WEE1 + Adavosertib
for pdb in 6OIM 7RPZ 4HJO 5EHR 5L2I 6GUE; do
  fetch_file "pdb_${pdb}.pdb" "https://files.rcsb.org/download/${pdb}.pdb"
done

# 5. Lock cryptographic SHA-256 digests of all raw inputs
(
  cd "$RAW"
  sha256sum \
    depmap_Model.csv \
    depmap_CRISPRGeneEffect.csv \
    depmap_OmicsSomaticMutations.csv \
    depmap_OmicsExpressionProteinCodingGenesTPMLogp1.csv \
    prism_primary_logfold_change.csv \
    prism_primary_treatment_info.csv \
    almanac_ComboDrugGrowth_Nov2017.zip \
    almanac_ComboCompoundNames_small.txt \
    almanac_ALMANAC_DataFields.txt \
    ComboDrugGrowth_Nov2017.csv \
    pdb_6OIM.pdb \
    pdb_7RPZ.pdb \
    pdb_4HJO.pdb \
    pdb_5EHR.pdb \
    pdb_5L2I.pdb \
    pdb_6GUE.pdb \
    > RAW_SHA256SUMS.txt
)

echo "[DONE] Verified and locked $(wc -l < "$RAW/RAW_SHA256SUMS.txt") real public dataset files in data/raw/RAW_SHA256SUMS.txt"
