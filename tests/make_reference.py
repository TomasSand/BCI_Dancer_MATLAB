"""Regenerate reference.csv with the original Python operations (synthetic data)."""
import os
import numpy as np
from scipy.signal import butter, lfilter, lfilter_zi

rng = np.random.default_rng(0)
fs = 256
b, a = butter(4, np.array([55, 65]) / (fs / 2), btype='bandstop')


def band_powers(x):
    n = len(x)
    y = np.fft.fft((x - x.mean()) * np.hamming(n), n=256) / n
    psd = 2 * np.abs(y[:128])
    f = fs / 2 * np.linspace(0, 1, 128)
    masks = [f < 4, (f >= 4) & (f <= 8), (f >= 8) & (f <= 12), (f >= 12) & (f < 30)]
    return np.log10([psd[m].mean() for m in masks])


shift = int((1 - 0.8) * fs)
signal = 30 * rng.standard_normal(60 * shift)
eeg = np.zeros(5 * fs)
bands = np.zeros((int(np.floor(4 / (1 - 0.8) + 1)), 4))
state = lfilter_zi(b, a)
metrics = []
for k in range(60):
    chunk, state = lfilter(b, a, signal[k * shift:(k + 1) * shift], zi=state)
    eeg = np.concatenate([eeg, chunk])[len(chunk):]
    bands = np.vstack([bands, band_powers(eeg[-fs:])])[1:]
    d, t, al, be = bands.mean(axis=0)
    metrics.append([al / d, be / t, t / al])

here = os.path.dirname(os.path.abspath(__file__))
np.savetxt(os.path.join(here, 'input.csv'), signal, fmt='%.17g')
np.savetxt(os.path.join(here, 'reference.csv'), metrics, delimiter=',', fmt='%.17g')
