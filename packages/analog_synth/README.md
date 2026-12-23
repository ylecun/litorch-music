# `analog_synth` — Polyphonic Minimoog Model D & EMS VCS3 Analog Synthesizer

`packages/analog_synth` is a polyphonic analog synthesizer engine combining classic **Minimoog Model D** architecture (3 anti-aliased PolyBLEP oscillators, Osc 3 audio/LFO switch, CP3 mixer overdrive, 24 dB/oct nonlinear 4-pole transistor ladder filter, dual exponential ADSR contours, glide) with signature **EMS VCS3 ("Putney")** features (Ring Modulator, 5×5 Pin Modulation Matrix, Stereo Spring Reverb Tank).

All audio DSP runs in a zero-allocation C++17 native kernel (`define-native`) operating directly on contiguous `float32` PyTorch tensors for sub-millisecond block latency at 48 kHz, with bidirectional audio & MIDI integration via [`packages/music`](../music/README.md).

## Installation

```bash
./lipip install analog_synth --sys-deps
# Or install the full litorch-music bundle:
./lipip install gh:ylecun/litorch-music --sys-deps
```

**Dependencies:** `music` (automatically resolved by `lipip`).

## Quick Start

```scheme
(import "analog_synth")

;; Create an 8-voice polyphonic analog synthesizer at 48 kHz
(define synth (AnalogSynth 48000 8))

;; Load one of the 8 built-in presets (or tweak any of the 48 DSP parameters)
(println "Presets:" (synth 'preset-names))
(synth 'load-preset! 0)
(synth 'set-param! 'cutoff 2400.0)
(synth 'set-param! 'resonance 0.45)

;; Play a chord and render stereo [2, N] float32 PyTorch tensors
(synth 'note-on! 'A3 100)
(synth 'note-on! 'E4 95)
(define stereo-block (synth 'render 256))   ; shape: (2 256)
(synth 'all-notes-off!)
```

## Architecture & Key API

- **Oscillators & Mixer:** 3 PolyBLEP oscillators (`Saw`, `Shark`, `Pulse`, `Tri`, `Sine`), Osc 3 audio/LFO toggle, noise generator, Ring Modulator, and saturating CP3 mixer overdrive.
- **Filter & Envelopes:** nonlinear 4-pole 24 dB/oct Moog transistor ladder filter (`cutoff`, `resonance`, `filter-env-amt`), dual exponential ADSR envelopes (filter & amplitude), and polyphonic voice stealing.
- **VCS3 Pin Matrix & Effects:** 5×5 modulation matrix routing `Osc3/LFO`, `FiltEnv`, `RingMod`, `Noise`, `MW+AT` to `Osc1Pt`, `Osc2Pt`, `Cutoff`, `PWM`, `VCA`, plus a stereo spring reverb tank.
- **`AnalogSynth` Methods:** `'load-preset!`, `'preset-names`, `'set-param!`, `'get-param`, `'note-on!`, `'note-off!`, `'all-notes-off!`, `'active-voice-count`, `'handle-midi!`, `'render`.

## Examples & Tests

- [poly_analog_synth.scm](../../examples/music-audio/poly_analog_synth.scm) — Interactive Qt 6 polyphonic analog synth + MIDI keyboard
- [minimoog_model_d.scm](../../examples/music-audio/minimoog_model_d.scm) — Dedicated Minimoog Model D emulation demo
- [vcs3_synthi_aks.scm](../../examples/music-audio/vcs3_synthi_aks.scm) — Dedicated EMS VCS3 / Synthi AKS pin-matrix demo
- [test_analog_synth.scm](../../tests/test_analog_synth.scm) — Automated test suite

## Documentation

- Companion audio/MIDI package: [`music`](../music/README.md)
- Repository index: [litorch-music README](../../README.md)
