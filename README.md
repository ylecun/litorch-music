# litorch-music

Music, real-time audio/MIDI, analog & differentiable modular synthesizers, and jazz modeling packages for LiTorch.

Part of the [LiTorch](https://github.com/ylecun/litorch) package ecosystem.

## Install via `lipip`

```bash
# Install the entire litorch-music bundle:
./lipip install gh:ylecun/litorch-music

# Or install any single package (with optional --sys-deps for native C++ extensions):
./lipip install music --sys-deps
```

## Included Packages (8)

- `packages/music` — `./lipip install music`
- `packages/midi_tracker` — `./lipip install midi_tracker`
- `packages/analog_synth` — `./lipip install analog_synth`
- `packages/modular` — `./lipip install modular`
- `packages/eurorack_gui` — `./lipip install eurorack_gui`
- `packages/neural_synth` — `./lipip install neural_synth`
- `packages/jazz_composer` — `./lipip install jazz_composer`
- `packages/jazz_chords` — `./lipip install jazz_chords`

## Running Tests

After installing into LiTorch (`./lipip install gh:ylecun/litorch-music`), run any test script with `litorch tests/test_<pkg>.scm`.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
