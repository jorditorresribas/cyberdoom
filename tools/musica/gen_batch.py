"""Genera todos los temas de tracks.json con el modelo cargado una vez. Salta los ya hechos."""
import os, sys, json, time, wave
import numpy as np, torch
from transformers import AutoProcessor, MusicgenForConditionalGeneration
MODEL = "facebook/musicgen-medium"; OUT = os.environ.get("MG_OUT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")); os.makedirs(OUT, exist_ok=True)
tracks = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), sys.argv[1] if len(sys.argv) > 1 else "tracks.json")))
proc = AutoProcessor.from_pretrained(MODEL)
model = MusicgenForConditionalGeneration.from_pretrained(MODEL, torch_dtype=torch.float16).to("cuda").eval()
model.audio_encoder.float()
sr = model.config.audio_encoder.sampling_rate

def gen(prompt, audio_prompt, new_s, gs=3.0):
    kw = dict(text=[prompt], padding=True, return_tensors="pt")
    if audio_prompt is not None: kw.update(audio=[audio_prompt], sampling_rate=sr)
    inp = proc(**kw).to("cuda")
    if "input_values" in inp: inp["input_values"] = inp["input_values"].float()
    with torch.no_grad():
        out = model.generate(**inp, do_sample=True, guidance_scale=gs, max_new_tokens=int(new_s * 50))
    return out[0, 0].float().cpu().numpy()

for tr in tracks:
    tid, total, seed = tr[:3]; gs = tr[3] if len(tr) == 5 else 3.0; prompt = tr[-1]
    fn = os.path.join(OUT, f"{tid}.wav")
    if os.path.exists(fn): print("ya existe", tid, flush=True); continue
    t0 = time.time(); torch.manual_seed(seed)
    song = gen(prompt, None, min(30, total), gs)
    while len(song) / sr < total - 1:
        ctx = song[-10 * sr:]
        out = gen(prompt, ctx, min(20, total - len(song) / sr), gs)
        song = np.concatenate([song, out[len(ctx):] if len(out) > len(ctx) + sr else out])
    pcm = (song / (np.max(np.abs(song)) or 1) * 0.95 * 32767).astype(np.int16)
    tmp = fn + ".part"
    with wave.open(tmp, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes(pcm.tobytes())
    os.replace(tmp, fn)
    print(f"HECHO {tid} {len(song)/sr:.0f}s en {time.time()-t0:.0f}s", flush=True)
print("TODO_TERMINADO", flush=True)
