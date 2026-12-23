# Causal À Trous ConvNet Neural Synthesizer (`packages/neural_synth`)

`packages/neural_synth` ([init.scm](init.scm)) implements a differentiable **WaveNet / dilated-TCN causal neural audio synthesizer** (`NeuralSynth`) running natively on Intel Arc `xpu`, NVIDIA `cuda`, Apple Silicon `mps`, or `cpu`. It integrates directly with [`packages/jazz_composer`](../jazz_composer/README.md) and [`packages/jazz_chords`](../jazz_chords/README.md) to render solo horn, Rhodes EP, and upright bass straight to audio or live MIDI.

---

## Installation

```bash
./lipip install neural_synth --sys-deps
# Or install the entire litorch-music bundle:
./lipip install gh:ylecun/litorch-music --sys-deps
```

**Dependencies:** [`music`](../music/README.md) (automatically resolved by `lipip`).

Load with:
```scheme
(import "neural_synth")
```

---

## Input Representation (`neural-synth-encode-features`)

Every audio sample $t$ is conditioned on four explicit musical control streams:

1. **Pitch & Phase Sine-Cosine Waves**:
   - Instantaneous cumulative phase $\phi(t) = \phi_0 + 2\pi \sum_{\tau \le t} f_0(\tau) / f_s$, encoded as $\sin(h\,\phi(t)), \cos(h\,\phi(t))$ for harmonics $h = 1 \dots H$ (`'n-harmonics`, default `4`).
   - Normalized register pitch encoding $\sin(\pi\,p_{\text{norm}}), \cos(\pi\,p_{\text{norm}})$ so instrument formants scale realistically across registers.
2. **Timbre Parameters**: continuous vector `[B, D_timbre]` (static) or `[B, D_timbre, L]` (smooth real-time timbre morphing!), plus a learnable `TimbreBank` (`Embedding`) for discrete instrument IDs (`0: Tenor Sax`, `1: Muted Trumpet`, `2: Rhodes EP`, `3: Upright Bass`).
3. **Breath / Volume / Expression Control**: $e(t) \in [0, 1]$ (`[B, expr-dim, L]`).
4. **Power-of-Two Onset Positional Encoding**: samples elapsed since note onset $\Delta t(t)$, encoded as
   $$\sin\!\left(\frac{2\pi\,\Delta t(t)}{2^k}\right), \quad \cos\!\left(\frac{2\pi\,\Delta t(t)}{2^k}\right), \quad k \in [k_{\min}, k_{\min} + N_{\text{bands}} - 1]$$
   (default $2^4 = 16$ samples to $2^{15} = 32768$ samples, capturing millisecond attack transients through multi-second sustain/decay).

---

## Architecture (`CausalAtrousConv1d`, `AtrousBlock`, `NeuralSynth`)

- **Causal Convolutions à Trous**: exponentially dilated 1D convolutions (default `'dilations '(1 2 4 8 16 32 64 128 256 512)`, `'kernel-size 3`, giving an exact receptive field of **2047 samples / 128 ms at 16 kHz** with zero future leakage).
- **WaveNet-Style Gated Residual + Skip Blocks**: `tanh(z_f) * sigmoid(z_g)` with local breath+timbre conditioning injection, variance-preserving residual connections, and multi-scale skip-connection aggregation.
- **Training Loss (`neural-synth-loss`)**: device-aware batched Multi-Scale STFT loss (`batched-multi-scale-stft-loss`: spectral convergence + log-magnitude L1) + phase-aligned waveform L1.
- **Real-Time Streaming (`NeuralSynthStreamer`)**: maintains continuous phase, onset counter, and causal feature context ring-buffer for click-free chunked synthesis or live ALSA/PipeWire MIDI playability.
- **Real Audio Training (`neural-synth-extract-from-wav`)**: extracts `(f0, breath, onset-samples, waveform)` from any monophonic instrument WAV via YIN pitch tracking (`lib/audio.scm`).

---

## Quick Start

```bash
# Train multi-timbre NeuralSynth on XPU/CPU & render bebop showcase + timbre morph WAV
./litorch examples/music-audio/neural_synth_demo.scm --steps 150 --play

# Fine-tune directly on a real solo instrument WAV recording
./litorch examples/music-audio/neural_synth_demo.scm --train-wav my_sax.wav --steps 200 --play

# Play the trained NeuralSynth live from a USB MIDI keyboard (PipeWire/ALSA)
./litorch examples/music-audio/neural_synth_demo.scm --load checkpoints/neural_synth --midi
```

---

## Examples & Tests

- [examples/music-audio/neural_synth_demo.scm](../../examples/music-audio/neural_synth_demo.scm) — Multi-timbre training, WAV fine-tuning, timbre morphing & live MIDI showcase
- [tests/test_neural_synth.scm](../../tests/test_neural_synth.scm) — Automated test suite

---

← Back to [litorch-music README](../../README.md) · Companion packages: [`jazz_composer`](../jazz_composer/README.md) · [`jazz_chords`](../jazz_chords/README.md)
