#!/usr/bin/env python3
"""Free TTS via edge-tts (Microsoft Edge read-aloud voices, $0) with retries + word timings.
usage: tts.py VOICE RATE PITCH "text" out.mp3   -> also writes out.words.json"""
import asyncio, json, sys, time, os, edge_tts
async def _go(voice, rate, pitch, text, out):
    c = edge_tts.Communicate(text, voice, rate=rate, pitch=pitch, boundary="WordBoundary")
    words = []; audio = bytearray()
    async for ch in c.stream():
        if ch["type"] == "audio": audio += ch["data"]
        elif ch["type"] == "WordBoundary":
            words.append(dict(t=ch["offset"]/1e7, d=ch["duration"]/1e7, w=ch["text"]))
    if not audio: raise RuntimeError("no audio")
    open(out, "wb").write(audio); json.dump(words, open(out.rsplit(".",1)[0]+".words.json","w"), ensure_ascii=False)
def synth(voice, rate, pitch, text, out, tries=8):
    for i in range(tries):
        try: asyncio.run(_go(voice, rate, pitch, text, out)); return out
        except Exception as e: err = e; time.sleep(1.5*(i+1))
    raise SystemExit(f"TTS failed after {tries}: {err}")
if __name__ == "__main__": synth(*sys.argv[1:6]); print(sys.argv[5])
