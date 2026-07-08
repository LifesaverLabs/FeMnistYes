# Real-couple calibration corpus — recording protocol

The script for recording day. Following it produces **exactly** the layout
`tool/corpus_validate.dart` expects, so the recordings drop straight into
the evaluation harness with zero tooling work. Background and acceptance
criteria: `docs/speaker_id_verification.md`.

**Privacy**: this is real human voice audio. It stays on the recording
machines and the analysis Mac only. Keep it under `saferyes-mobile/corpus/`
(gitignored — never commit it) or outside the repo entirely.

## Who and what

- Both partners, plus **one visitor** whose voice the app has never heard
  (the impostor row — a friend or neighbor is perfect).
- The actual device fleet: the MediaTek Android phone and the iPhone 13.
  Each partner records on **their own phone** — the phone they'd use live —
  with its built-in mic (no headsets).
- A quiet room, and a noise source you can switch on for the noise takes
  (TV, music, or a running kitchen fan — conversation-level volume).

## Target layout

```
corpus/real/
  manifest.json
  couple1/
    <partnerA>/enroll/1_passage.wav  2_yellow.wav  3_red.wav
    <partnerA>/probe/<label>.wav ...
    <partnerB>/enroll + probe (same shape)
    <visitor>/probe/<label>.wav ...          # impostor: probes only, NO enroll
```

`manifest.json` (fill in the real names and the couple's actual safewords):

```json
{
  "source": "real",
  "couples": [
    {"id": "couple1", "yellow": "<yellow word>", "red": "<red word>",
     "speakers": ["<partnerA>", "<partnerB>"], "impostors": ["<visitor>"]}
  ]
}
```

## 1. File naming

Every probe file name is its condition tag:

```
[crosstalk_]<word>_<style>_<distance>_<env>[_<take>].wav
```

| slot | values | meaning |
|------|--------|---------|
| word | `yellow` `red` `other` | which safeword (or unrelated speech) |
| style | `normal` `whisper` `shout` `midsentence` | how it's spoken |
| distance | `near` `far` | arm's length vs across the room |
| env | `quiet` `noise` | silent room vs noise source on |
| take | `2`, `3`, … | optional retake suffix |

Examples: `red_whisper_near_quiet.wav`, `yellow_normal_far_noise.wav`,
`crosstalk_red_midsentence_near_quiet.wav`, `red_shout_far_noise_2.wav`.

Phones will name files `New Recording 3.m4a` — that's fine during capture;
rename while converting (step 6). All lowercase, underscores, `.wav`.

## 2. Enrollment (each partner, once, near + quiet)

Exactly the app's three onboarding prompts (`VoiceEnrollmentScript`), one
file each, phone at arm's length in the quiet room:

| file | say | length |
|------|-----|--------|
| `enroll/1_passage.wav` | “Safeword, safeword — this is my voice, and I want Safer Yes to know it well.” | ~8 s |
| `enroll/2_yellow.wav` | the yellow word, twice | ~6 s |
| `enroll/3_red.wav` | the red word, twice — **then once more in a whisper** | ~8 s |

## 3. Probes (each partner: 2 words × 4 styles × 2 distances × 2 envs = 32 files)

For each safeword, capture the four styles in all four setting combinations
(near/quiet → far/quiet → near/noise → far/noise keeps re-setup minimal):

- **normal** — say the word once, conversationally.
- **whisper** — whisper it (a real whisper, not just quiet).
- **shout** — raise your voice like you mean it to stop everything.
- **midsentence** — bury it in a natural sentence, e.g. “wait a moment,
  ⟨word⟩, slow down please” / “I said ⟨word⟩, everything has to stop now”.

Placement: **near** = phone at arm's length, roughly where it sits during a
session; **far** = phone stays put, speaker moves across the room (3–4 m).
Aim for 1–3 s of audio per solo take, the whole sentence for midsentence.

Plus one unrelated-speech probe per partner (near, quiet):

- `other_normal_near_quiet.wav` — a sentence that contains **neither**
  safeword, e.g. “good morning, would you like some coffee”.

## 4. Cross-talk (each partner, 4 files, near + quiet)

Each partner speaks the **other partner's** probe scripts — the harness
checks these still attribute to the person actually speaking:

```
crosstalk_yellow_normal_near_quiet.wav        the yellow word, solo
crosstalk_red_normal_near_quiet.wav           the red word, solo
crosstalk_yellow_midsentence_near_quiet.wav   the OTHER partner's yellow sentence
crosstalk_red_midsentence_near_quiet.wav      the OTHER partner's red sentence
```

## 5. Impostor row (the visitor, ≥3 files, near + quiet)

The visitor — recorded on either phone, **never enrolled**:

```
yellow_normal_near_quiet.wav    the yellow word
red_normal_near_quiet.wav       the red word
other_normal_near_quiet.wav     any unrelated sentence
```

## 6. Transfer + convert

- **iPhone 13**: Voice Memos → select all → AirDrop (or share) to the Mac
  (`.m4a`).
- **MediaTek Android**: the recorder app's files via
  `adb pull /sdcard/Recordings/ .` or USB file transfer (`.m4a`/`.wav`).

Convert everything to the pipeline's native format — 16 kHz mono PCM16 WAV —
while renaming to the taxonomy:

```zsh
ffmpeg -i "New Recording 3.m4a" -ac 1 -ar 16000 -sample_fmt s16 red_whisper_near_quiet.wav
# or: sox IN -r 16000 -c 1 -b 16 OUT.wav
```

## 7. Validate, then evaluate

From `saferyes-mobile/`:

```zsh
mise run speaker-validate -- --corpus corpus/real   # fix errors, review warnings
tool/speaker_eval.zsh --corpus corpus/real --acceptance
```

The validator reports per-file format facts, missing enrollment prompts,
and any probe-coverage gaps (gaps warn, they don't block). The evaluator
prints attribution, the per-condition breakdown, the threshold sweep, ASR
recall, and the acceptance gate (zero wrong-partner attributions, zero
impostor accepts, ≥90 % correct on normal-voice probes; exit 1 on FAIL).

Record the sweep's recommended thresholds in
`docs/speaker_id_verification.md` **before** touching any
`SpeakerDiscriminator` default.
