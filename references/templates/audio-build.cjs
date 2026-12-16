/* Áudio do episódio: concatena a narração, sobrepõe a trilha de fundo (bem baixa)
   e mixa em −16 LUFS. Uso: node audio-build.cjs
   Opcional: TRILHA=assets/trilha.mp3  AUDIO_WORK=E:\work */
const fs = require("fs");
const path = require("path");
const { execSync, spawnSync } = require("child_process");

const ROOT = __dirname;
const AUD = path.join(ROOT, "audio");
const WORK = process.env.AUDIO_WORK || path.join(AUD, "tmp");
const SR = 48000;
fs.mkdirSync(WORK, { recursive: true });

const tl = JSON.parse(fs.readFileSync(path.join(ROOT, "timeline.json"), "utf8"));
const P = tl.parts.p1;
const cfg = (() => {
  try { return JSON.parse(fs.readFileSync(path.join(ROOT, "roteiro.json"), "utf8")); } catch { return {}; }
})();

const run = (args) => spawnSync("ffmpeg", args, { encoding: "utf8", maxBuffer: 1 << 28 });
const sh = (cmd) => execSync(cmd, { stdio: "pipe", maxBuffer: 1 << 28 });

/* ---------- narração: concatena as falas com o gap da timeline ---------- */
function narration() {
  const list = [];
  const sil = path.join(WORK, "sil.wav");
  sh(`ffmpeg -y -f lavfi -i anullsrc=r=${SR}:cl=stereo -t ${tl.gap} -c:a pcm_s16le "${sil}"`);
  P.scenes.forEach((s, i) => {
    const src = path.join(AUD, "narracao-fast", s.id + ".mp3");
    if (!fs.existsSync(src)) return;
    const dst = path.join(WORK, "n-" + s.id + ".wav");
    sh(`ffmpeg -y -v error -i "${src}" -af "aresample=${SR},apad=whole_dur=${s.dur.toFixed(3)}" -ac 2 -c:a pcm_s16le "${dst}"`);
    list.push(dst);
    if (i < P.scenes.length - 1) list.push(sil);
  });
  const txt = path.join(WORK, "list.txt");
  fs.writeFileSync(txt, list.map((f) => `file '${f.replace(/\\/g, "/")}'`).join("\n"), "utf8");
  const out = path.join(WORK, "narracao.wav");
  sh(`ffmpeg -y -v error -f concat -safe 0 -i "${txt}" -c copy "${out}"`);
  return out;
}

/* ---------- trilha de fundo (loop com crossfade) ---------- */
function trilha(dur) {
  const src = process.env.TRILHA || path.join(ROOT, "assets", "trilha.mp3");
  if (!fs.existsSync(src)) return null;
  const out = path.join(WORK, "trilha.wav");
  const r = run([
    "-y", "-v", "error", "-stream_loop", "-1", "-i", src, "-t", dur.toFixed(2),
    "-af", `afade=t=in:d=3,afade=t=out:st=${(dur - 4).toFixed(2)}:d=4,aresample=${SR}`,
    "-ac", "2", "-c:a", "pcm_s16le", out,
  ]);
  if (r.status !== 0) throw new Error("trilha falhou: " + (r.stderr || "").slice(-400));
  return out;
}

/* ---------- mix + loudnorm -16 LUFS em 2 passadas ---------- */
function mix(nar, mus) {
  const raw = path.join(WORK, "mix_raw.wav");
  const gain = process.env.TRILHA_GAIN || "0.035";
  if (mus) {
    sh(`ffmpeg -y -v error -i "${nar}" -i "${mus}" -filter_complex "[0:a]volume=1.0[n];[1:a]volume=${gain}[m];[n][m]amix=inputs=2:duration=first:normalize=0" -ar ${SR} -c:a pcm_s16le "${raw}"`);
  } else {
    sh(`ffmpeg -y -v error -i "${nar}" -ar ${SR} -c:a pcm_s16le "${raw}"`);
  }

  const LN = "loudnorm=I=-16:TP=-1.5:LRA=11";
  const p1 = run(["-hide_banner", "-i", raw, "-af", LN + ":print_format=json", "-f", "null", "-"]);
  const out = path.join(WORK, "mix.wav");
  const m = (p1.stderr || "").match(/\{[\s\S]*"input_i"[\s\S]*?\}/);
  if (m) {
    try {
      const j = JSON.parse(m[0]);
      const r = run(["-y", "-v", "error", "-i", raw, "-af",
        `${LN}:measured_I=${j.input_i}:measured_TP=${j.input_tp}:measured_LRA=${j.input_lra}:measured_thresh=${j.input_thresh}:offset=${j.target_offset}:linear=true`,
        "-ar", String(SR), "-c:a", "pcm_s16le", out]);
      if (r.status === 0) return out;
    } catch { /* cai no single pass */ }
  }
  sh(`ffmpeg -y -v error -i "${raw}" -af ${LN} -ar ${SR} -c:a pcm_s16le "${out}"`);
  return out;
}

const nar = narration();
const mus = trilha(P.total + 1);
const mx = mix(nar, mus);
console.log("ok", path.basename(mx), "total", P.total, "trilha:", mus ? path.basename(mus) : "sem trilha");
