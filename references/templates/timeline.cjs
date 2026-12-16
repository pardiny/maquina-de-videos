const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const ROOT = __dirname;
const SRC = path.join(ROOT, "audio", "narracao");
const FAST = path.join(ROOT, "audio", "narracao-fast");
const cfg = JSON.parse(fs.readFileSync(path.join(ROOT, "roteiro.json"), "utf8"));
const TEMPO = 1.0; // SONO: nunca acelerar a voz
const GAP = cfg.gap;

fs.mkdirSync(FAST, { recursive: true });

const deaccent = (s) =>
  s.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();

function normWithMap(text) {
  let out = "";
  const map = [];
  for (let i = 0; i < text.length; i++) {
    const ch = deaccent(text[i]);
    if (/[a-z0-9]/.test(ch)) { out += ch; map.push(i); }
    else if (/\s/.test(ch)) {
      if (out.length && out[out.length - 1] !== " ") { out += " "; map.push(i); }
    }
  }
  return { out: out.trim(), map };
}

function findPhraseTime(align, text, phrase, fallbackDur) {
  const { out, map } = normWithMap(text);
  const p = deaccent(phrase).replace(/[^a-z0-9 ]/g, "").replace(/\s+/g, " ").trim();
  const idx = out.indexOf(p);
  if (idx >= 0) { const origIdx = map[idx]; return align.starts[origIdx] / TEMPO; }
  const raw = text.toLowerCase();
  const pos = Math.max(0, raw.indexOf(phrase.toLowerCase().split(" ")[0]));
  return (pos / Math.max(1, text.length)) * fallbackDur;
}

function fastFile(id) {
  const src = path.join(SRC, id + ".mp3");
  const dst = path.join(FAST, id + ".mp3");
  if (TEMPO === 1) {
    if (!fs.existsSync(dst) || fs.statSync(dst).mtimeMs < fs.statSync(src).mtimeMs) fs.copyFileSync(src, dst);
  } else if (!fs.existsSync(dst) || fs.statSync(dst).mtimeMs < fs.statSync(src).mtimeMs) {
    execFileSync("ffmpeg", ["-y", "-v", "error", "-i", src, "-filter:a", `atempo=${TEMPO}`, "-b:a", "192k", dst]);
  }
  return dst;
}

const timeline = { tempo: TEMPO, gap: GAP, parts: {} };
let t = 0;
const scenes = [];
let words = 0;
for (const scene of cfg.parts.p1) {
  const file = fastFile(scene.id);
  const dur = parseFloat(
    execFileSync("ffprobe", ["-v", "error", "-show_entries", "format=duration", "-of", "default=nw=1:nk=1", file]).toString().trim()
  );
  const pad = scene.pad || 0;
  const align = JSON.parse(fs.readFileSync(path.join(SRC, scene.id + ".align.json"), "utf8"));
  const trig = {};
  for (const [key, phrase] of Object.entries(scene.trig || {})) {
    trig[key] = Math.min(dur - 0.05, Math.max(0, findPhraseTime(align, scene.text, phrase, dur)));
  }
  scenes.push({ id: scene.id, start: +t.toFixed(3), dur: +(dur + pad).toFixed(3), speech: +dur.toFixed(3), pad, trig });
  t += dur + pad + GAP;
  words += scene.text.trim().split(/\s+/).length;
}
timeline.parts.p1 = { total: +(t - GAP).toFixed(3), words, scenes };

fs.writeFileSync(path.join(ROOT, "timeline.json"), JSON.stringify(timeline, null, 2));
console.log("total", timeline.parts.p1.total, "min", (timeline.parts.p1.total / 60).toFixed(2), "words", words, "wpm", (words / (timeline.parts.p1.total / 60)).toFixed(1));
console.log(timeline.parts.p1.scenes.map((s) => `${s.id}@${s.start}+${s.dur}`).join("\n"));
