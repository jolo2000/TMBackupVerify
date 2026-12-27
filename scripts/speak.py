"""Speaks text with Kokoro: speak.py MODEL VOICES VOICE target.wav textfile"""
import sys, soundfile
from kokoro_onnx import Kokoro

model, voices, voice, out, textfile = sys.argv[1:6]
samples, rate = Kokoro(model, voices).create(open(textfile).read(), voice=voice, speed=1.05, lang="en-us")
soundfile.write(out, samples, rate)
