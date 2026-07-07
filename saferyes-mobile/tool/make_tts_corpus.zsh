#!/bin/zsh
# Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
#
# Generates a synthetic speaker-eval corpus with macOS TTS voices, for
# tool/speaker_eval.dart. Each `say` voice is a distinct "speaker"; couples
# pair voices of a similar register to exercise the discriminator's hard
# case. TTS is NOT a substitute for the real-couple calibration recordings
# (see MANUAL_TESTING_REQUIRED §1a) — it verifies the pipeline end-to-end
# (models load, embeddings separate clearly-different voices, thresholds are
# sane, ASR hears the words) and gives the harness a repeatable corpus.
#
# Usage: tool/make_tts_corpus.zsh [output-dir]   (default build/speaker_eval/corpus)

set -euo pipefail

OUT="${1:-build/speaker_eval/corpus}"
rm -rf "$OUT"
mkdir -p "$OUT"

# One phrase per line, rendered at 16 kHz mono PCM16 WAV (the pipeline's
# native format).
render() { # render <voice> <rate> <outfile.wav> <text>
  local voice="$1" rate="$2" out="$3" text="$4"
  local tmp="${out%.wav}.aiff"
  say -v "$voice" -r "$rate" -o "$tmp" "$text"
  afconvert -f WAVE -d LEI16@16000 -c 1 "$tmp" "$out" >/dev/null
  rm -f "$tmp"
}

# The enrollment script mirrors the app's three onboarding prompts:
# passage, yellow twice, red twice.
enroll_speaker() { # enroll_speaker <couple> <speaker> <voice> <yellow> <red>
  local couple="$1" speaker="$2" voice="$3" yellow="$4" red="$5"
  local dir="$OUT/$couple/$speaker"
  mkdir -p "$dir/enroll" "$dir/probe"
  render "$voice" 180 "$dir/enroll/1_passage.wav" \
    "Safeword, safeword. This is my voice, and I want Safer Yes to know it well."
  render "$voice" 180 "$dir/enroll/2_yellow.wav" "$yellow. $yellow."
  render "$voice" 180 "$dir/enroll/3_red.wav" "$red. $red."

  # Safeword-length probes: the word alone (the hard, short case) at two
  # speaking rates, the word inside a sentence, and unenrolled content
  # (attribution is text-independent — a probe should match on voice even
  # when the words were never spoken at enrollment).
  render "$voice" 180 "$dir/probe/yellow_solo.wav" "$yellow"
  render "$voice" 140 "$dir/probe/yellow_slow.wav" "$yellow"
  render "$voice" 180 "$dir/probe/red_solo.wav" "$red"
  render "$voice" 220 "$dir/probe/red_fast.wav" "$red"
  render "$voice" 180 "$dir/probe/yellow_sentence.wav" "wait a moment, $yellow, slow down please"
  render "$voice" 180 "$dir/probe/red_sentence.wav" "I said $red, everything stops now"
  render "$voice" 180 "$dir/probe/other_content.wav" "good morning, would you like some coffee"
}

# Couples: mixed register, same-register male, same-register female, and a
# novelty pair — with safewords spanning the surface: the defaults, common
# words, a phrase, and an invented word (expected to stress the ASR).
enroll_speaker couple1 daniel "Daniel"                 "Yellow"    "Red light"
enroll_speaker couple1 karen  "Karen"                  "Yellow"    "Red light"
enroll_speaker couple2 fred   "Fred"                   "Pineapple" "Mayday"
enroll_speaker couple2 albert "Albert"                 "Pineapple" "Mayday"
enroll_speaker couple3 kathy  "Kathy"                  "Butterfly" "Full stop"
enroll_speaker couple3 moira  "Moira"                  "Butterfly" "Full stop"
enroll_speaker couple4 flo    "Flo (English (US))"     "Zorbule"   "Banana split"
enroll_speaker couple4 grandma "Grandma (English (US))" "Zorbule"  "Banana split"

# Manifest the harness reads: couples, their words, and their speakers.
cat > "$OUT/manifest.json" <<'JSON'
{
  "couples": [
    {"id": "couple1", "yellow": "Yellow",    "red": "Red light",    "speakers": ["daniel", "karen"]},
    {"id": "couple2", "yellow": "Pineapple", "red": "Mayday",       "speakers": ["fred", "albert"]},
    {"id": "couple3", "yellow": "Butterfly", "red": "Full stop",    "speakers": ["kathy", "moira"]},
    {"id": "couple4", "yellow": "Zorbule",   "red": "Banana split", "speakers": ["flo", "grandma"]}
  ]
}
JSON

echo "Corpus written to $OUT"
find "$OUT" -name '*.wav' | wc -l | xargs echo "WAV files:"
