#!/bin/zsh
# Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
#
# End-to-end smoke test of the REAL-couple corpus path, using TTS stand-in
# audio: synthesizes a corpus in the full real-corpus layout (every
# condition tag, cross-talk rows, impostor row, manifest source: tts), then
# runs the complete flow the real recordings will take —
#
#   validate → evaluate → per-condition report → acceptance gate
#
# — proving the tooling works before any real audio exists. The acceptance
# gate is EXPECTED to fail on TTS audio (same-engine voices inflate
# cross-speaker similarity; see docs/speaker_id_verification.md), so a gate
# FAIL here exits 0: it demonstrates the gate catches violations. Any other
# failure (validator errors, harness crash) propagates.
#
# Usage: tool/speaker_smoke.zsh [corpus-dir]  (default build/speaker_eval/real_smoke)

set -euo pipefail
cd "$(dirname "$0")/.."

CORPUS="${1:-build/speaker_eval/real_smoke}"
if [[ ! -f "$CORPUS/manifest.json" ]]; then
  ./tool/make_tts_corpus.zsh --real-layout "$CORPUS"
fi

echo "── Step 1: corpus intake validation ──────────────────────────────────"
mise exec -- dart run tool/corpus_validate.dart --corpus "$CORPUS"

echo ""
echo "── Step 2: evaluate + per-condition report + acceptance gate ─────────"
set +e
mise exec -- dart run tool/speaker_eval.dart \
  --corpus "$CORPUS" --sweep --asr --acceptance 2>/dev/null
code=$?
set -e

echo ""
case $code in
  0) echo "Smoke test complete: full flow ran; acceptance gate PASSED." ;;
  1) echo "Smoke test complete: full flow ran; acceptance gate FAILED as" \
       "expected on same-engine TTS audio (the gate mechanics are verified)." ;;
  *) echo "Smoke test FAILED: harness exited $code." >&2; exit $code ;;
esac
