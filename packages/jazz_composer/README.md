# Bebop & Hardbop Piano-Roll Jazz Composition System (`packages/jazz_composer`)

`packages/jazz_composer` ([init.scm](init.scm)) is an autoregressive **chord-conditioned 3-track piano-roll Transformer** (`JazzPianoRollPredictor`) for bebop and hardbop jazz composition running natively on CPU, Intel Arc `xpu`, NVIDIA `cuda`, or Apple Silicon `mps`. It connects directly with [`packages/jazz_chords`](../jazz_chords/README.md) for chord generation and [`packages/neural_synth`](../neural_synth/README.md) / [`packages/music`](../music/README.md) for audio rendering.

---

## Installation

```bash
./lipip install jazz_composer --sys-deps
# Or install the entire litorch-music bundle:
./lipip install gh:ylecun/litorch-music --sys-deps
```

**Dependencies:** [`music`](../music/README.md) (automatically resolved by `lipip`).

Load with:
```scheme
(import "jazz_composer")
```

---

## Piano-Roll Representation & Architecture (`JazzPianoRollPredictor`)

- **3-Track Quantized Piano Roll (`[T, 360]`)**: 5-octave pitch range (`MIDI 36..95`, 60 pitches) across 3 tracks (`solo`, `comp`, `bass`), each with explicit **active** and **onset** channels (`6 × 60 = 360` dims/step) so repeated eighth-note bebop articulations stay crisp.
- **Harmonic & Metrical Conditioning (`[T, 38]`)**: 30-dim chord feature (12 pitch-class chroma + 12 root one-hot + 6 jazz chord qualities: `maj7`, `m7`, `7`/`7b9`, `m7b5`, `dim7`, `m6`) + 8-dim metrical sin/cos encoding (beat, bar, 2-bar, 4-bar phrase).
- **Causal Transformer Predictor**: Pre-RMSNorm + SwiGLU `TransformerBlock` stack trained with track-balanced, numerically stable positive-weighted BCE loss (`weighted-bce-with-logits-loss`).
- **Built-In Bebop & Hardbop Standards (8 tunes)**: *Bebop Blues in F*, *Bb Rhythm Changes*, *Confirmation*, *Autumn Leaves*, *Blue Bossa*, *Tune Up*, *Giant Steps*, and *Modal Hardbop* — transposed across keys with idiomatic bebop scales, enclosures, rootless voicings, and chromatic walking bass.

### Core Functions
- **Chords & Standards:** `jazz-parse-chord`, `jazz-transpose-chord`, `jazz-chord-feature-list`, `jazz-meter-feature-list`, `jazz-standard-names`, `jazz-find-standard`, `jazz-generate-standard-piece`.
- **Dataset & Tensor I/O:** `jazz-load-piece`, `jazz-save-piece!`, `jazz-load-dataset-dir`, `jazz-piece->tensors`, `jazz-roll-tensor->notes`, `jazz-build-training-corpus`.
- **Training & Composition:** `JazzPianoRollPredictor`, `jazz-train!`, `jazz-compose`.

---

## Extracting Real Bebop/Hardbop Recordings via Meta Demucs + Pitch Tracking

Use [scripts/extract_jazz_pianoroll.py](../../scripts/extract_jazz_pianoroll.py) to build a custom training corpus from real jazz audio recordings (`.wav`, `.flac`, `.mp3`) or MIDI files (`.mid`):

```bash
# Separate audio with Meta Hybrid Demucs (torchaudio HDEMUCS_HIGH_MUSDB_PLUS),
# track bass (YIN) + horn/piano (CQT + harmonic comb) + jazz chords -> .jazzroll.scm
python3 scripts/extract_jazz_pianoroll.py recordings/parker_track.wav -o data/jazz/ --export-midi parker_transcribed.mid

# Batch-import a folder of jazz MIDI or audio files
python3 scripts/extract_jazz_pianoroll.py path/to/bebop_collection/ -o data/jazz/
```

---

## End-to-End AI Jazz Quartet (Composer → Neural Synthesizer)

```bash
# Train both models (loading any .jazzroll.scm files in data/jazz/ + built-in standards),
# compose a new chorus over Confirmation, and render through NeuralSynth!
./litorch examples/music-audio/jazz_composer_demo.scm --standard "Confirmation" --play

# Compose over Giant Steps with Muted Trumpet solo
./litorch examples/music-audio/jazz_composer_demo.scm --standard "Giant Steps" --solo-inst trumpet --play
```

---

## Examples & Tests

- [examples/music-audio/jazz_composer_demo.scm](../../examples/music-audio/jazz_composer_demo.scm) — Full AI Jazz Quartet composition & `NeuralSynth` rendering demo
- [tests/test_jazz_composer.scm](../../tests/test_jazz_composer.scm) — Automated test suite

---

← Back to [litorch-music README](../../README.md) · Companion packages: [`jazz_chords`](../jazz_chords/README.md) · [`neural_synth`](../neural_synth/README.md)
