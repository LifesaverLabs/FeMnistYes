#!/bin/zsh
# Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
#
# Syncs the sherpa-onnx ML models (ASR + speaker ID + VAD, ~96MB) from the
# safeword-mobile app into this app's assets. The models are shared between
# the two apps in this monorepo and are NOT committed twice — this app's
# copy is gitignored (assets/models/sherpa_onnx/) and recreated on demand.
#
# Usage: ./scripts/sync_models.sh   (or: mise run models)

set -euo pipefail

SCRIPT_DIR="${0:A:h}"
APP_DIR="${SCRIPT_DIR:h}"
SOURCE_DIR="${APP_DIR:h}/safeword-mobile/assets/models/sherpa_onnx"
TARGET_DIR="${APP_DIR}/assets/models/sherpa_onnx"

if [[ ! -d "${SOURCE_DIR}" ]]; then
  echo "ERROR: sherpa-onnx model source not found at:" >&2
  echo "  ${SOURCE_DIR}" >&2
  echo "" >&2
  echo "The models live in the safeword-mobile app in this monorepo." >&2
  echo "Make sure the full workspace is checked out (safeword-mobile/ must" >&2
  echo "be a sibling of saferyes-mobile/) and try again." >&2
  exit 1
fi

mkdir -p "${TARGET_DIR}"
rsync -a --delete "${SOURCE_DIR}/" "${TARGET_DIR}/"

echo "Synced sherpa-onnx models:"
du -sh "${TARGET_DIR}"
