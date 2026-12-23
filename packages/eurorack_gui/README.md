# `eurorack_gui` — Interactive Eurorack Studio Qt 6 GUI

`packages/eurorack_gui` provides a full interactive **Qt 6 Eurorack synthesizer studio** for [`packages/modular`](../modular/README.md), complete with a live module skiff, custom faceplates for every module class, a dynamic **VCS3 / Arturia MatrixBrute-style CV & Audio pin matrix**, real-time audio/MIDI streaming, a CRT oscilloscope, an on-screen keyboard, and one-click **PyTorch gradient sound matching**.

## Installation

```bash
./lipip install eurorack_gui --sys-deps
# Or install the full litorch-music bundle:
./lipip install gh:ylecun/litorch-music --sys-deps
```

**Dependencies:** `gui`, `modular` (automatically resolved by `lipip`) · **System Requirements:** Qt 6 Widgets (`build/liblitorch_qt.so`) & ALSA/CoreAudio via `music`.

## Quick Start

```scheme
(import "eurorack_gui")

(define studio (EurorackStudio))
(studio.show!)
((Application) 'run)   ; omit when running inside the interactive Live REPL
```

Or launch directly via helper `(eurorack-gui)` or the standalone demo script:

```bash
./litorch examples/music-audio/eurorack_studio.scm
```

## Key Features & API

- **Live Modular Skiff (`*eurorack-catalog*`):** dynamically add, remove, and reorder all 26 module classes from `packages/modular` at runtime (`eurorack-find-spec-by-name`, `eurorack-find-spec-for-module`).
- **Custom Module Faceplates:** rotary drag knobs with linear/log curves, waveform & scale selectors, LED toggles, live ADSR envelope curve plots, interactive 8-step sequencer pitch/gate grids, CV/MIDI meters, and 3.5 mm patch jack bays.
- **VCS3 / MatrixBrute Pin Matrix:** automatically updates as modules are added/removed, color-codes Audio (amber) vs. CV (cyan) jacks, and supports click-toggle plus vertical drag for continuous bipolar attenuverter gains `[-1.0, +1.0]`.
- **Live Performance & AI Sound Matching:** real-time PipeWire/ALSA/CoreAudio output, USB/virtual MIDI input, live CRT oscilloscope, playable keyboard, 4 starter Eurorack systems, and interactive gradient-based patch optimization against loaded audio samples.

## Examples & Tests

- [eurorack_studio.scm](../../examples/music-audio/eurorack_studio.scm) — Full interactive Eurorack Studio application
- [test_eurorack_gui.scm](../../tests/test_eurorack_gui.scm) — Automated test suite (runs headless with `QT_QPA_PLATFORM=offscreen`)

## Documentation

- Underlying differentiable modular engine: [`modular`](../modular/README.md)
- Repository index: [litorch-music README](../../README.md)
