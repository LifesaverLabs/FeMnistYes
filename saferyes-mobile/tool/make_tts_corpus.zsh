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
# Usage:
#   tool/make_tts_corpus.zsh [output-dir]     legacy 4-couple pipeline corpus
#                                             (default build/speaker_eval/corpus)
#   tool/make_tts_corpus.zsh --real-layout [output-dir]
#     One couple + one impostor in the FULL real-couple layout — every
#     condition tag (word × normal/whisper/shout/midsentence × near/far ×
#     quiet/noise), cross-talk rows, impostor row, manifest "source": "tts"
#     — so validate → evaluate → per-condition report → acceptance gate can
#     be smoke-tested end-to-end before real recordings exist (default
#     build/speaker_eval/real_smoke). Condition TAGS are nominal: TTS
#     cannot whisper/shout or move across a room, so styles only vary the
#     speaking rate and distance/noise variants are copies. The tags
#     exercise the harness's parsing/reporting, not the acoustics —
#     docs/recording_protocol.md is what produces the real thing.

set -euo pipefail

REAL_LAYOUT=0
if [[ "${1:-}" == "--real-layout" ]]; then
  REAL_LAYOUT=1
  shift
  OUT="${1:-build/speaker_eval/real_smoke}"
else
  OUT="${1:-build/speaker_eval/corpus}"
fi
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

# ── Real-couple layout (smoke test) ─────────────────────────────────────────

if (( REAL_LAYOUT )); then
  YELLOW="Yellow"
  RED="Red light"

  # All condition-tagged probes for one speaker. Styles map to `say` rates
  # (normal 180, whisper 140, shout 210 — nominal, see header); the
  # distance × noise grid copies each style render, because the TAGS are
  # what the smoke test exercises.
  real_probes() { # real_probes <speaker-dir> <voice> <y-sentence> <r-sentence>
    local dir="$1" voice="$2" ysentence="$3" rsentence="$4"
    local word text style rate dist env
    for word in yellow red; do
      local spoken; [[ "$word" == yellow ]] && spoken="$YELLOW" || spoken="$RED"
      for style in normal whisper shout midsentence; do
        case "$style" in
          normal)      rate=180; text="$spoken" ;;
          whisper)     rate=140; text="$spoken" ;;
          shout)       rate=210; text="$spoken" ;;
          midsentence) rate=180
            [[ "$word" == yellow ]] && text="$ysentence" || text="$rsentence" ;;
        esac
        local first="$dir/probe/${word}_${style}_near_quiet.wav"
        render "$voice" "$rate" "$first" "$text"
        for dist in near far; do
          for env in quiet noise; do
            local target="$dir/probe/${word}_${style}_${dist}_${env}.wav"
            [[ "$target" == "$first" ]] || cp "$first" "$target"
          done
        done
      done
    done
  }

  # Each partner: app-style enrollment, the full probe grid, an unenrolled
  # conversational probe, and cross-talk rows (speaking the OTHER partner's
  # probe scripts — same safewords, the partner's sentence framings).
  real_speaker() { # real_speaker <speaker> <voice> <own-ys> <own-rs> <other-ys> <other-rs>
    local speaker="$1" voice="$2" own_ys="$3" own_rs="$4" other_ys="$5" other_rs="$6"
    local dir="$OUT/smoke/$speaker"
    mkdir -p "$dir/enroll" "$dir/probe"
    render "$voice" 180 "$dir/enroll/1_passage.wav" \
      "Safeword, safeword. This is my voice, and I want Safer Yes to know it well."
    render "$voice" 180 "$dir/enroll/2_yellow.wav" "$YELLOW. $YELLOW."
    render "$voice" 180 "$dir/enroll/3_red.wav" "$RED. $RED."
    real_probes "$dir" "$voice" "$own_ys" "$own_rs"
    render "$voice" 180 "$dir/probe/other_normal_near_quiet.wav" \
      "good morning, would you like some coffee"
    render "$voice" 180 "$dir/probe/crosstalk_yellow_normal_near_quiet.wav" "$YELLOW"
    render "$voice" 180 "$dir/probe/crosstalk_red_normal_near_quiet.wav" "$RED"
    render "$voice" 180 "$dir/probe/crosstalk_yellow_midsentence_near_quiet.wav" "$other_ys"
    render "$voice" 180 "$dir/probe/crosstalk_red_midsentence_near_quiet.wav" "$other_rs"
  }

  A_YS="wait a moment, $YELLOW, slow down please"
  A_RS="I said $RED, everything stops now"
  B_YS="hold on love, $YELLOW, let us take a breath"
  B_RS="$RED, $RED, I need everything to stop"

  real_speaker daniel "Daniel" "$A_YS" "$A_RS" "$B_YS" "$B_RS"
  real_speaker karen  "Karen"  "$B_YS" "$B_RS" "$A_YS" "$A_RS"

  # Impostor row: an unrelated visitor's voice, probe/ only (never enrolled).
  mkdir -p "$OUT/smoke/moira/probe"
  render "Moira" 180 "$OUT/smoke/moira/probe/yellow_normal_near_quiet.wav" "$YELLOW"
  render "Moira" 180 "$OUT/smoke/moira/probe/red_normal_near_quiet.wav" "$RED"
  render "Moira" 180 "$OUT/smoke/moira/probe/other_normal_near_quiet.wav" \
    "hello there, lovely evening for a visit"

  cat > "$OUT/manifest.json" <<'JSON'
{
  "source": "tts",
  "couples": [
    {"id": "smoke", "yellow": "Yellow", "red": "Red light",
     "speakers": ["daniel", "karen"], "impostors": ["moira"]}
  ]
}
JSON

  echo "Real-layout smoke corpus written to $OUT"
  find "$OUT" -name '*.wav' | wc -l | xargs echo "WAV files:"
  exit 0
fi

# ── Legacy pipeline-verification corpus ──────────────────────────────────────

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
  "source": "tts",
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
