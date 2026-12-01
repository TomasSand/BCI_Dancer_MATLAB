# BCI Dancer in MATLAB

A MATLAB version of a small brain-computer interface for dance and music: EEG is turned into a neurofeedback index, and the index drives the rhythmic density of a four-voice polyphony.

It follows the idea presented in *A Biofeedback System to Compose Your Own Music While Dancing* (see [Publication](#publication)). It is a simplified re-implementation, not the system used in the paper.

## What it does

1. Applies a 55–65 Hz notch filter to one EEG channel and keeps a 5-second buffer.
2. Every 0.2 s, computes delta, theta, alpha and beta power on a 1-second window and averages the recent values.
3. Computes the Alpha/Delta, Beta/Theta and Theta/Alpha ratios, and sends Alpha/Delta over OSC (`/pred`, `127.0.0.1:12345`).
4. Generates one 4/4 bar for four voices on a random 7-note scale, then plots and plays it. High attention gives quarter, eighth and sixteenth notes and rests; low attention gives whole, half and quarter notes and rests.

## Differences from the paper

| Paper | This repository |
| --- | --- |
| NeuroSky headset and its attention value | Muse-style LSL stream; Beta/Theta as an attention proxy |
| Score displayed for live musicians | Piano-roll plot and sine-tone playback |
| Graphical interface to choose the scale | Random scale, selectable in the code |

"High attention" means that Beta/Theta is above the median of the values seen so far. This rule is a choice of this implementation.

## Origin of the code

The signal processing and the scale enumeration are translated from the original Python scripts and Max patches. The rhythm and polyphony generator is written from the description in the paper. The signal-processing functions derive from the muse-lsl neurofeedback example (see `THIRD_PARTY_NOTICES.txt`).

## Usage

Without hardware, on simulated EEG:

```matlab
demo_offline
```

With a headset, you need [liblsl-Matlab](https://github.com/labstreaminglayer/liblsl-Matlab) on the MATLAB path and a 256 Hz EEG stream:

```matlab
main_dancer
```

Tests:

```matlab
run('tests/run_tests.m')
```

Only base MATLAB is required (no toolboxes); tested on R2026b with its bundled Java.

## Status

- The signal processing matches the Python operations on synthetic data (`tests/make_reference.py` regenerates the reference).
- The offline demo and the generators are tested. **The live LSL loop has not been run with a headset.**
- As in the original code, the ratios are computed on log10 band powers, so they can be negative or unstable, especially in the first seconds.

## Publication

C. Ardito, T. Colafiglio, T. Di Noia, E. Di Sciascio, "A Biofeedback System to Compose Your Own Music While Dancing", *18th IFIP Conference on Human-Computer Interaction (INTERACT 2021)*, Bari, Italy, pp. 309–312.

- [Author manuscript on HAL](https://inria.hal.science/hal-04291228/document) (CC BY 4.0)
- DOI: [10.1007/978-3-030-85607-6_27](https://doi.org/10.1007/978-3-030-85607-6_27)

```bibtex
@inproceedings{ardito2021biofeedback,
  author    = {Ardito, Carmelo and Colafiglio, Tommaso and Di Noia, Tommaso and Di Sciascio, Eugenio},
  title     = {A Biofeedback System to Compose Your Own Music While Dancing},
  booktitle = {Human-Computer Interaction -- INTERACT 2021},
  pages     = {309--312},
  publisher = {Springer},
  year      = {2021},
  doi       = {10.1007/978-3-030-85607-6_27}
}
```
