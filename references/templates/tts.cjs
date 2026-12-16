const fs = require("fs");
const path = require("path");

const TOKEN = process.env.ELEVENLABS_API_KEY;
if (!TOKEN) throw new Error("Defina ELEVENLABS_API_KEY no ambiente (nunca no arquivo).");
const BASE = "https://api.elevenlabs.io";
const ROOT = __dirname;
const OUT = path.join(ROOT, "audio", "narracao");
const cfg = JSON.parse(fs.readFileSync(path.join(ROOT, "roteiro.json"), "utf8"));
const FORCE = process.argv.includes("--force");

fs.mkdirSync(OUT, { recursive: true });

async function tts(scene) {
  const file = path.join(OUT, scene.id + ".mp3");
  const alignFile = path.join(OUT, scene.id + ".align.json");
  if (!FORCE && fs.existsSync(file) && fs.existsSync(alignFile)) return { id: scene.id, skipped: true };

  for (let attempt = 1; attempt <= 3; attempt++) {
    const r = await fetch(`${BASE}/v1/text-to-speech/${cfg.voice}/with-timestamps?output_format=mp3_44100_128`, {
      method: "POST",
      headers: { "xi-api-key": TOKEN, "Content-Type": "application/json" },
      body: JSON.stringify({
        text: scene.text,
        model_id: cfg.model,
        language_code: "pt",
        voice_settings: {
          stability: cfg.stability ?? 0.6,
          similarity_boost: cfg.similarity_boost ?? 0.8,
          style: cfg.style ?? 0.2,
          use_speaker_boost: true,
          speed: cfg.speed,
        },
      }),
    });
    if (r.status === 429 || r.status >= 500) {
      await new Promise((res) => setTimeout(res, 1500 * attempt));
      continue;
    }
    const t = await r.text();
    if (!r.ok) throw new Error(`${scene.id} HTTP ${r.status}: ${t.slice(0, 300)}`);
    const j = JSON.parse(t);
    fs.writeFileSync(file, Buffer.from(j.audio_base64, "base64"));
    const a = j.normalized_alignment || j.alignment;
    fs.writeFileSync(alignFile, JSON.stringify({
      characters: a.characters,
      starts: a.character_start_times_seconds,
      ends: a.character_end_times_seconds,
    }));
    return { id: scene.id, bytes: fs.statSync(file).size, dur: a.character_end_times_seconds.slice(-1)[0] };
  }
  throw new Error(`${scene.id}: retries exhausted`);
}

(async () => {
  const all = cfg.parts.p1;
  const results = [];
  const queue = all.slice();
  const workers = Array.from({ length: 3 }, async () => {
    while (queue.length) {
      const s = queue.shift();
      const res = await tts(s);
      results.push(res);
      console.log(JSON.stringify(res));
    }
  });
  await Promise.all(workers);
  console.log("DONE", results.length);
})();
