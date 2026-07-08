# Speaker identification & safeword-ASR verification

How we verify that Safer Yes can (a) hear a couple's chosen safewords and
(b) attribute them to the right partner — and what the current numbers say.
Companion to the runtime gate: safewords are only **confirmed** for a user
after a live speak-check on their own device passes
(`SafewordTrialService`), so every shipped safeword has already proven
itself once in the owner's voice.

## The three verification tiers

| Tier | What runs | What it proves |
|------|-----------|----------------|
| Unit tests | Synthetic vectors through `SpeakerDiscriminator`, scripted trials through the cubits | Decision logic, gates, and state machines |
| **Offline harness** (`mise run speaker-eval`) | Real WAV audio through the real bundled ONNX models and the production windowing/scoring/matching code, on a desktop Mac | The pipeline end-to-end: model loading, embedding separation, threshold behavior, ASR keyword recall |
| On-device protocol (`MANUAL_TESTING_REQUIRED.md` §1a) | Two humans, two phones, real mics | The things only humans can prove: real-voice discrimination, whispers, distance, noise |

## The offline harness

```zsh
mise run speaker-eval        # corpus is generated on first run (macOS `say`)
# or directly, with fixture regeneration:
tool/speaker_eval.zsh --write-fixtures test/fixtures/speaker_embeddings.json

mise run speaker-validate -- --corpus <dir>   # intake-check a corpus first
tool/speaker_eval.zsh --corpus <dir> --acceptance   # evaluate a real corpus
mise run speaker-smoke       # full real-corpus flow on TTS stand-in audio
```

- `tool/make_tts_corpus.zsh` synthesizes four "couples" from macOS TTS
  voices (mixed-, same-male-, same-female-register, novelty), each with an
  enrollment set mirroring the app's three prompts and safeword-length
  probes (solo word, rate variants, in-sentence, unenrolled content). Their
  safewords span the surface: the defaults, common words, a two-word
  phrase, and an invented word. With `--real-layout` it instead emits one
  couple + impostor in the full real-corpus layout (every condition tag,
  cross-talk rows, `"source": "tts"`) for smoke-testing the real path.
- `tool/speaker_eval.dart` enrolls and probes through the **production
  classes** (`AudioWindowing`, `SpeakerDiscriminator`, `PhraseMatcher`) and
  reports attribution quality (aggregate AND per condition — style,
  distance, noise, cross-talk), a threshold sweep, and per-word ASR recall.
  `--verbose` prints every missed word with what the ASR actually heard;
  `--acceptance` applies the real-couple acceptance criteria mechanically
  and exits 1 on FAIL.
- `tool/corpus_validate.dart` intake-checks a corpus before evaluation:
  16 kHz/mono/PCM16 per file (with sox/ffmpeg hints), enrollment prompts
  present, probe coverage against the condition taxonomy (gaps warn, they
  don't block), manifest well-formed.

### Probe condition taxonomy

Probe file names carry their recording conditions:

```
[crosstalk_]<word>_<style>_<distance>_<env>[_<take>].wav
word: yellow|red|other   style: normal|whisper|shout|midsentence
distance: near|far       env: quiet|noise
```

The harness parses these tags for the per-condition breakdown (legacy TTS
labels like `red_solo`/`yellow_sentence` map via aliases; untagged
dimensions report as `-`). `crosstalk_` marks a partner speaking the
OTHER's probe scripts; impostor speakers are listed in the manifest's
per-couple `"impostors"` and hold `probe/` only. A manifest
`"source": "tts"` makes every report state that the numbers are
pipeline-verification only.

### Interpreting TTS results — the caveats

TTS is a pipeline verifier, **not** a calibration source:

- Voices from the same TTS engine share vocoder/channel characteristics, so
  cross-voice similarities are **inflated** (impostor "accepts" at ~0.57
  cosine, sentence probes scoring 0.8–0.9 against *both* prints). Real human
  voices on real mics separate better.
- Legacy formant voices (Fred, Albert) garble the ASR in ways human speech
  does not.
- TTS cannot whisper in the same voice, so whisper robustness is only
  testable in the on-device protocol.

**Do not move `SpeakerDiscriminator` thresholds based on TTS numbers.**
The real-couple corpus (below) is the calibration source; TTS numbers are a
regression baseline.

## Current results (2026-07-07, CAM++ VoxCeleb en 16k, production thresholds)

Attribution over 56 probes (min-similarity 0.40, margin 0.10):
correct 30%, **misattributed 6** (all short solo-word probes at margins
0.11–0.13 — the TTS-similarity zone), uncertain/unknown 59% (the safe
nulls). The sweep found no zero-misattribution operating point on this
corpus — expected, per the caveats. The three same-couple misattributions
are pinned in `speaker_discriminator_fixture_test.dart`; any new one fails
CI.

ASR recall (probes at three rates, solo + in-sentence), after the
`PhraseMatcher` word-split fix:

| word | recall | reading |
|------|--------|---------|
| Yellow, Red light | 100% | defaults are rock solid |
| Mayday | 50% | "MAY DAY" splits now match; legacy-voice garbling remains |
| Pineapple, Butterfly, Full stop | 17–33% | mostly legacy-TTS-voice garbling, some real near-misses |
| Zorbule (invented) | 0% | vocabulary ASR cannot produce novel words — **the speak-check gate exists precisely to catch these at setup** |

What the harness has already caught and fixed:

- **BPE word-splits**: the streaming ASR emits compound safewords as two
  words ("Mayday" → "MAY DAY"); `PhraseMatcher` now also matches each
  adjacent word pair joined, and drops apostrophes ("BANANA'S" → bananas).
- **Cold-stream swallowing**: a recognizer stream fed a <0.6 s solo word
  from sample zero decodes nothing; with lead-in audio (a live session's
  always-running stream) the same word decodes fine. The harness streams
  with lead-in to match production.

## CI regression fixtures

`test/fixtures/speaker_embeddings.json` holds real CAM++ embeddings for two
fixture couples plus the decision the production discriminator made for
every probe. `speaker_discriminator_fixture_test.dart` replays them on each
`flutter test` run: any scoring/threshold change that shifts a decision, or
any NEW wrong-partner attribution, fails. After a *deliberate* model,
windowing, or threshold change, regenerate and review the diff:

```zsh
tool/speaker_eval.zsh --write-fixtures test/fixtures/speaker_embeddings.json
```

## The real-couple calibration corpus (open)

The decisive step for thresholds. Record on the actual device fleet
(MediaTek Android + iPhone 13), 16 kHz mono WAV, into the same corpus
layout — **the recording-day script is `docs/recording_protocol.md`**, and
it produces exactly what the tooling expects:

- per partner: the three enrollment prompts as the app captures them;
- probes: each safeword normal / whispered / shouted / mid-sentence, at
  arm's length and across the room, quiet and with background noise
  (the condition taxonomy above, 32 combinations per partner);
- plus each partner speaking the *other's* probes (cross-talk), and at
  least one unrelated visitor's voice (impostor row).

When the recordings arrive (keep them in the gitignored `corpus/` — real
voices never land in git):

```zsh
mise run speaker-validate -- --corpus corpus/real   # fix errors first
tool/speaker_eval.zsh --corpus corpus/real --acceptance
```

Acceptance (what `--acceptance` gates on): **zero wrong-partner
attributions** (uncertain/unknown are the designed safe fallbacks), zero
impostor accepts, correct attribution ≥ 90% on normal-voice probes — and
the sweep's recommended thresholds recorded here before any
`SpeakerDiscriminator` default changes. The whole path (validate →
evaluate → per-condition report → gate) is smoke-tested on TTS stand-in
audio by `mise run speaker-smoke`.

## Model verdict (so far)

Nothing in the offline runs indicts the CAM++ VoxCeleb model — failures
trace to corpus artifacts, the (fixed) matcher gap, or genuinely
out-of-vocabulary words. If the real-couple corpus shows same-register
partners failing to separate, the drop-in candidates are 3D-Speaker
ERes2NetV2 or a WeSpeaker ECAPA-TDNN (same `SpeakerEmbeddingExtractor`
API — swap the asset, regenerate fixtures, re-run). If invented-word
recall matters beyond what the speak-check gate steers users away from,
the escalation path is a sherpa-onnx open-vocabulary KWS model.
