#!/bin/zsh
# Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
#
# One-command speaker-ID + safeword-ASR evaluation: generates the TTS corpus
# if it's missing, then runs the full harness (attribution, threshold sweep,
# ASR recall). Extra args are passed through to tool/speaker_eval.dart —
# e.g. `tool/speaker_eval.zsh --write-fixtures test/fixtures/speaker_embeddings.json`.
#
# 2>/dev/null hides sherpa-onnx's model-metadata dump (stderr); drop it when
# debugging model loading.

set -euo pipefail
cd "$(dirname "$0")/.."

CORPUS="build/speaker_eval/corpus"
if [[ ! -f "$CORPUS/manifest.json" ]]; then
  ./tool/make_tts_corpus.zsh "$CORPUS"
fi

exec mise exec -- dart run tool/speaker_eval.dart \
  --corpus "$CORPUS" --sweep --asr "$@" 2>/dev/null
