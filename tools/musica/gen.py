"""Genera temas darksynth con MusicGen (GPU) en ./out (o $MG_OUT).
Uso: python gen.py <id> <segundos> "<prompt>" [semilla]
Tramo inicial de 30 s y continuaciones de 20 s condicionadas a los últimos 10 s."""
import os, sys, time, wave
import numpy as np, torch
from transformers import AutoProcessor, MusicgenForConditionalGeneration

tid, total, prompt = sys.argv[1], float(sys.argv[2]), sys.argv[3]
seed = int(sys.argv[4]) if len(sys.argv) > 4 else 1234
MODEL = os.environ.get("MG_MODEL", "facebook/musicgen-medium")
OUT = os.environ.get("MG_OUT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")); os.makedirs(OUT, exist_ok=True)
torch.manual_seed(seed)
t0 = time.time()
proc = AutoProcessor.from_pretrained(MODEL)
model = MusicgenForConditionalGeneration.from_pretrained(MODEL, torch_dtype=torch.float16).to("cuda").eval()
model.audio_encoder.float()   # EnCodec en fp32: mejor calidad de audio
sr = model.config.audio_encoder.sampling_rate
print(f"modelo {MODEL} cargado en {time.time()-t0:.0f}s, sr={sr}", flush=True)

def gen(audio_prompt, new_s):
    kw = dict(text=[prompt], padding=True, return_tensors="pt")
    if audio_prompt is not None:
        kw.update(audio=[audio_prompt], sampling_rate=sr)
    inp = proc(**kw).to("cuda")
    if "input_values" in inp: inp["input_values"] = inp["input_values"].float()
    with torch.no_grad():
        out = model.generate(**inp, do_sample=True, guidance_scale=3.0, max_new_tokens=int(new_s * 50))
    return out[0, 0].float().cpu().numpy()

t1 = time.time()
song = gen(None, min(30, total))
print(f"tramo 1: {len(song)/sr:.1f}s en {time.time()-t1:.0f}s", flush=True)
while len(song) / sr < total - 1:
    t1 = time.time()
    ctx = song[-10 * sr:]
    new = min(20, total - len(song) / sr)
    out = gen(ctx, new)
    # la salida incluye el contexto: quedarnos con lo nuevo
    add = out[len(ctx):] if len(out) > len(ctx) + sr else out
    song = np.concatenate([song, add])
    print(f"continuación: total {len(song)/sr:.1f}s (salida {len(out)/sr:.1f}s) en {time.time()-t1:.0f}s", flush=True)

pk = np.max(np.abs(song)) or 1.0
pcm = (song / pk * 0.95 * 32767).astype(np.int16)
fn = os.path.join(OUT, f"{tid}.wav")
with wave.open(fn, "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes(pcm.tobytes())
print(f"OK {fn} {len(song)/sr:.1f}s total {time.time()-t0:.0f}s", flush=True)
