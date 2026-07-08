#!/bin/zsh
# Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
#
# One-command speaker-ID + safeword-ASR evaluation: generates the TTS corpus
# if it's missing, then runs the full harness (attribution, threshold sweep,
# ASR recall). Extra args are passed through to tool/speaker_eval.dart —
# e.g. `tool/speaker_eval.zsh --write-fixtures test/fixtures/speaker_embeddings.json`.
#
# Pass your own `--corpus <dir>` (e.g. the real-couple recordings, laid out
# per docs/recording_protocol.md) to evaluate that corpus instead; no TTS
# generation happens then. Add `--acceptance` to apply the real-couple
# acceptance criteria (exit 1 on FAIL).
#
# 2>/dev/null hides sherpa-onnx's model-metadata dump (stderr); drop it when
# debugging model loading.

set -euo pipefail
cd "$(dirname "$0")/.."

if [[ " $* " == *" --corpus "* ]]; then
  exec mise exec -- dart run tool/speaker_eval.dart \
    --sweep --asr "$@" 2>/dev/null
fi

CORPUS="build/speaker_eval/corpus"
if [[ ! -f "$CORPUS/manifest.json" ]]; then
  ./tool/make_tts_corpus.zsh "$CORPUS"
fi

exec mise exec -- dart run tool/speaker_eval.dart \
  --corpus "$CORPUS" --sweep --asr "$@" 2>/dev/null
