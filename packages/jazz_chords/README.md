# Jazz Chord Progressions Corpus Dataset & Predictor (`packages/jazz_chords`)

`packages/jazz_chords` ([init.scm](init.scm)) is a fast LibTorch dataset loader and Causal Transformer predictor built from Carey Bunks' [Jazz-Chord-Progressions-Corpus](https://github.com/carey-bunks/Jazz-Chord-Progressions-Corpus) (**2,614 jazz standards**, 230,308 bar-aligned tokens, 140-token canonical chord vocabulary, leak-free title-grouped `train`/`val`/`test` splits of 2,237 / 189 / 188 songs).

Generated chord progressions plug straight into [`packages/jazz_composer`](../jazz_composer/README.md) via `tokens->chart` and render to audio via [`packages/neural_synth`](../neural_synth/README.md).

---

## Installation

```bash
./lipip install jazz_chords --sys-deps
# Or install the entire litorch-music bundle:
./lipip install gh:ylecun/litorch-music --sys-deps
```

**Dependencies:** [`jazz_composer`](../jazz_composer/README.md) (and transitively [`music`](../music/README.md), automatically resolved by `lipip`).

Load with:
```scheme
(import "jazz_chords")
```

---

## Rebuild / Convert Raw Corpus

Use [scripts/build_jazz_chords_dataset.py](../../scripts/build_jazz_chords_dataset.py) to convert raw SongDB files into fast tensor/metadata archives:

```bash
python3 scripts/build_jazz_chords_dataset.py --raw-dir data/jazz_chords_raw/SongDB --out-dir data/jazz_chords
```

### Dataset Files (`data/jazz_chords/`)
- **Native LibTorch `.pt` tensors** (load in milliseconds via `tensor-load`):
  - `train_tokens.pt`, `val_tokens.pt`, `test_tokens.pt` (`int64` packed bar-delimited token streams)
  - `train_rel_tokens.pt`, `val_rel_tokens.pt`, `test_rel_tokens.pt` (key-normalized to C / Roman-numeral mode)
  - `train_offsets.pt`, `val_offsets.pt`, `test_offsets.pt` (`[N_songs, 3]`: `(start, length, key_pc)`)
  - `transpose_table.pt` (`[12, 140]` O(1) GPU/XPU 12-key transposition augmentation table)
  - `chord_chroma.pt` (`[140, 12]` `float32` pitch-class chroma lookup table)
- **LiTorch S-expression catalogs**: `vocab.scm` (140-token canonical jazz chord vocab), `songs_meta.scm` (all 2,614 song titles, composers, keys, time signatures, bars, splits), and `songs_charts.scm` (beat-annotated charts compatible with `packages/jazz_composer`).

---

## API Reference (`packages/jazz_chords`)

- **`(JazzChordsDataset [dir="data/jazz_chords"] ['mode 'absolute|'relative] ['device 'cpu])`**:
  - `(ds 'summary)`, `(ds 'to! dev)`
  - `(ds 'sample-batch split batch-size seq-len ['augment-keys? #t] ['device dev])` → `(list bx by)` (`[B, T]` `int64`)
  - `(ds 'transpose-tokens ids-tensor semitones)` — O(1) 12-key transposition on `device`
  - `(ds 'str->token s)` / `(ds 'token->str id)` / `(ds 'encode str-list)` / `(ds 'decode id-list)` — accepts canonical symbols (`"Dm7"`, `"Cmaj7"`) and common aliases (`"FM7"`, `"C#m7"`, `"Fo7"`, `"|"`)
  - `(ds 'format-bars id-list [bars-per-line=4])` — Real Book style 4-bars-per-line formatting
  - `(ds 'tokens->chart id-list [beats-per-bar=4])` — converts any generated progression directly to a beat-annotated `((beats . "Chord") ...)` chart ready for `packages/jazz_composer`
  - `(ds 'find-songs query)` / `(ds 'find-composer query)` / `(ds 'get-song-tokens meta)` / `(ds 'get-song-chart title-query)`
- **`(JazzChordPredictor vocab-size ['block-size 128] ['n-layer 4] ['n-head 4] ['n-embd 192] ['dropout 0.1] ['norm 'rmsnorm] ['mlp 'swiglu] ['device 'cpu])`**:
  - Built on `GPT` with Pre-RMSNorm + SwiGLU blocks and a weight-tied LM head
  - `(model 'loss idx targets)` — cross-entropy training loss
  - `(model 'evaluate ds split ['batches 20] ['batch-size 16] ['seq-len 96])` → `(list mean-loss perplexity top1-acc top5-acc)`
  - `(model 'predict-next ds prompt-tokens [k=8])` → top-`k` `(token-str probability)` predictions
  - `(model 'generate-progression ds prompt-tokens ['max-tokens 96] ['max-bars 32] ['temperature 0.85] ['topk 12])` → autoregressive progression stopping on `<EOS>` or `max-bars`
- **`(jazz-chords-train! model ds ['steps 300] ['batch-size 32] ['seq-len 96] ['lr 3e-3] ['min-lr 3e-4] ['augment-keys? #t] ['log-every 50] ['save-dir #f])`** — AdamW + `CosineLRScheduler` + grad clipping + 12-key augmentation loop.

---

## Interactive Example & Bridge to `jazz_composer`

```scheme
(import "jazz_chords")
(define dev   (torch-default-device))
(define ds    (JazzChordsDataset "data/jazz_chords" 'mode 'absolute 'device dev))
(define model (JazzChordPredictor (field ds 'vocab-size) 'device dev))

(jazz-chords-train! model ds 'steps 200 'batch-size 32 'augment-keys? #t)
(println (model 'predict-next ds '("<BOS>" "<TS_4_4>" "<BAR>" "Dm7" "<BAR>" "G7" "<BAR>") 5))

;; Generate a new 16-bar progression and convert to a jazz_composer chart!
(define toks  (model 'generate-progression ds '("<BOS>" "<TS_4_4>" "<BAR>" "Dm7" "<BAR>" "G7") 'max-bars 16))
(println (ds 'format-bars toks 4))
(define chart (ds 'tokens->chart toks 4))
```

## Quick Start CLI

```bash
# Train a Causal Transformer (`JazzChordPredictor`) on 2,614 jazz standards with 12-key augmentation
./litorch examples/music-audio/jazz_chords_demo.scm --steps 250

# Train in key-invariant (Roman-numeral / transposed-to-C) mode
./litorch examples/music-audio/jazz_chords_demo.scm --mode relative --steps 250
```

---

## Examples & Tests

- [examples/music-audio/jazz_chords_demo.scm](../../examples/music-audio/jazz_chords_demo.scm) — Corpus exploration, Transformer training, chord generation & quartet playback
- [tests/test_jazz_chords.scm](../../tests/test_jazz_chords.scm) — Automated test suite

---

← Back to [litorch-music README](../../README.md) · Companion packages: [`jazz_composer`](../jazz_composer/README.md) · [`neural_synth`](../neural_synth/README.md)
