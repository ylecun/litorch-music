# `midi_tracker` — MIDI Tracker Sequencer, Effects & Standard MIDI File I/O

`packages/midi_tracker` is a full-featured classic-meets-modern **MIDI Tracker library** for LiTorch. Compose multi-track patterns with classic tracker effect commands, arrange songs, import/export binary **Standard MIDI Files (`.mid` SMF Type 0/1)**, export PyTorch piano-roll tensors, and audition immediately through the built-in multi-timbral `TrackerSynth` or external ALSA/PipeWire/CoreMIDI hardware & softsynths.

## Installation

```bash
./lipip install midi_tracker
# Or install the full litorch-music bundle:
./lipip install gh:ylecun/litorch-music
```

No hard dependencies (`packages/music` is detected automatically for live hardware MIDI & audio output).

## Quick Start

```scheme
(import "midi_tracker")

;; Create a 4-track, 32-row pattern and edit cells (row, track, note, inst, vol, fx, fx-val)
(define pat (TrackerPattern 0 4 32 "Groove"))
(pat 'set-note! 0 0 60 0 100 'A #x47)    ; C-4 with major-triad Arpeggio (A47)
(pat 'set-note! 4 0 64 0 110)
(pat 'set-off!  8 0)

;; Fill track 1 with a 5-over-16 Euclidean kick rhythm
(pat 'euclid-fill! 1 5 16 36 8 112 0)

;; Transpose, copy/paste regions, and interpolate CC/FX columns
(pat 'transpose-track! 0 12)
(pat 'interpolate-fx! 2 0 4 'F 20 100)

;; Load a built-in demo song and export to Standard MIDI File (.mid)
(define song (make-demo-song-electro))
(smf-export-song! song "/tmp/electro.mid")
(define imported (tracker-import-midi "/tmp/electro.mid"))
```

## Submodules & Core Classes

| Component | Highlights |
| :--- | :--- |
| `TrackerInstrument` | MIDI channel, GM Program, transpose, default velocity, and built-in synth voice (`make-default-instruments`) |
| `TrackerPattern` | 2D grid of `(note inst vol fx fx-val)` cells with `set-note!`, `set-off!`, `transpose-track!`, `copy-region`/`paste-region!`, `interpolate-fx!`, `euclid-fill!` (`tracker-euclidean-rhythm`), humanize & arpeggio helpers |
| `TrackerSong` | Multi-pattern arrangement order list, BPM / LPB / TPB / Swing, track mute/solo, `.lttrk` project save/load (`tracker-load-project`), SMF `.mid` import/export, and PyTorch piano-roll tensor export |
| `TrackerPlayer` | Real-time & deterministic sub-tick sequencer supporting Arpeggio (`Axy`), Pitch Slides (`Uxx`/`Dxx`), Note Delay (`Qxx`), Note Cut (`Kxx`), Retrigger (`Rxy`), MIDI CC (`Pxx` Pan, `Mxx` Mod, `Fxx` Filter, `Exx` Expr), Tempo (`Txx`), Pattern Jump/Break (`Bxx`/`Jxx`), 24 PPQN MIDI Clock, and zero-stuck-note tracking |
| `TrackerSynth` | Built-in multi-timbral polyphonic PyTorch tensor synthesizer + drum kit for instant auditioning |
| `smf_io.scm` | Zero-dependency binary Standard MIDI File (SMF Type 0/1) encoder & decoder (`smf-export-song!`, `smf-import-song`, `smf-read-file`) |
| Built-in Demo Songs | `make-demo-song-electro`, `make-demo-song-jazz-bop`, `make-demo-song-chiptune`, `make-blank-song` |

## Examples & Tests

- [midi_tracker_app.scm](../../examples/music-audio/midi_tracker_app.scm) — Full interactive Qt 6 MIDI Tracker application
- [test_midi_tracker.scm](../../tests/test_midi_tracker.scm) — Automated test suite (patterns, effects, sequencer, SMF round-trip)

## Documentation

- Repository index: [litorch-music README](../../README.md)
