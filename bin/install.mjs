#!/usr/bin/env node
// Instala a Maquina de Videos e tudo que ela usa.
// Uso: npx github:pardiny/maquina-de-videos        (pergunta antes de cada passo)
//      npx github:pardiny/maquina-de-videos --yes  (aceita tudo)
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { spawnSync } from "node:child_process";
import readline from "node:readline/promises";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.dirname(HERE);
const YES = process.argv.includes("--yes") || process.argv.includes("-y");
const WIN = process.platform === "win32";
const SKILL_DEST = path.join(os.homedir(), ".config", "opencode", "skills", "maquina-de-videos");
const AGENTS_DEST = path.join(os.homedir(), ".config", "opencode", "agents");

const rl = YES ? null : readline.createInterface({ input: process.stdin, output: process.stdout });
const log = (s = "") => console.log(s);

function has(cmd) {
  const r = spawnSync(WIN ? "where" : "which", [cmd], { encoding: "utf8" });
  return r.status === 0;
}

async function confirm(what, why) {
  log("");
  log(`-> ${what}`);
  log(`   Por que: ${why}`);
  if (YES) { log("   (aceito automaticamente por --yes)"); return true; }
  const a = (await rl.question("   Instalar agora? [s/N] ")).trim().toLowerCase();
  return ["s", "sim", "y", "yes"].includes(a);
}

function run(cmd, args) {
  const r = spawnSync(cmd, args, { stdio: "inherit" });
  return r.status === 0;
}

async function installProgram(cmd, winId, brewName, what, why) {
  if (has(cmd)) { log(`   ${cmd} já instalado`); return; }
  if (!(await confirm(what, why))) { log(`   pulado: ${what}`); return; }
  if (WIN) {
    if (!has("winget")) { log(`   winget não encontrado: instale ${what} manualmente`); return; }
    run("winget", ["install", "--id", winId, "--exact", "--accept-source-agreements", "--accept-package-agreements", "--silent"]);
  } else {
    if (!has("brew")) { log(`   brew não encontrado: instale ${what} manualmente`); return; }
    run("brew", ["install", brewName]);
  }
}

log("== Maquina de Videos: instalação ==");
log("Cada passo é explicado e só roda com a sua permissão.");

log("\n== 1/5 Programas base ==");
await installProgram("ffmpeg", "Gyan.FFmpeg", "ffmpeg", "ffmpeg", "converte, corta e mixa vídeo e áudio");
await installProgram("git", "Git.Git", "git", "git", "baixar e atualizar a skill pelo GitHub");

log("\n== 2/5 HyperFrames ==");
if (await confirm("HyperFrames + skills oficiais", "é o motor que renderiza os vídeos em MP4 1080p e valida o layout")) {
  const npx = WIN ? "npx.cmd" : "npx";
  run(npx, ["--yes", "hyperframes", "skills", "update"]);
  run(npx, ["--yes", "hyperframes", "--version"]);
} else log("   pulado: HyperFrames");

log("\n== 3/5 Copiar a skill ==");
if (await confirm(`Maquina de Videos em ${SKILL_DEST}`, "ficar disponível no OpenCode")) {
  fs.mkdirSync(SKILL_DEST, { recursive: true });
  for (const f of ["SKILL.md", "README.md"]) fs.copyFileSync(path.join(REPO, f), path.join(SKILL_DEST, f));
  fs.cpSync(path.join(REPO, "references"), path.join(SKILL_DEST, "references"), { recursive: true, force: true });
  log(`   instalada em ${SKILL_DEST}`);
} else log("   pulado: copiar skill");

log("\n== 4/5 Agentes ==");
if (await confirm("Criar os agentes (video-humor, documentarista, analista-canal, conferente-video)", "dividir o trabalho do canal entre subagentes")) {
  fs.mkdirSync(AGENTS_DEST, { recursive: true });
  const modelo = rl ? (await rl.question("   Modelo dos agentes (ex.: opencode-go/deepseek-v4.1-flash) - Enter deixa em branco: ")).trim() : "";
  const dir = path.join(REPO, "references", "templates", "agents");
  for (const f of fs.readdirSync(dir).filter((n) => n.endsWith(".md"))) {
    const target = path.join(AGENTS_DEST, f);
    if (fs.existsSync(target)) { log(`   já existe: ${f} (não sobrescrevi)`); continue; }
    let t = fs.readFileSync(path.join(dir, f), "utf8");
    t = modelo ? t.replace(/^model:.*$/m, `model: ${modelo}`) : t.replace(/^model:.*\r?\n/m, "");
    fs.writeFileSync(target, t, "utf8");
    log(`   criado: ${f}`);
  }
} else log("   pulado: agentes");

log("\n== 5/5 ElevenLabs ==");
if (process.env.ELEVENLABS_API_KEY) {
  log("   chave já definida no ambiente");
} else if (await confirm("Configurar a chave ElevenLabs", "gerar a voz dos vídeos (fica só na variável de ambiente, nunca no repo)")) {
  const key = rl ? (await rl.question("   Cole a chave (sk_...) - Enter pula: ")).trim() : "";
  if (key) {
    if (WIN) run("setx", ["ELEVENLABS_API_KEY", key]);
    else {
      const rc = path.join(os.homedir(), process.env.SHELL?.includes("zsh") ? ".zshrc" : ".bashrc");
      fs.appendFileSync(rc, `\nexport ELEVENLABS_API_KEY=${key}\n`);
      log(`   chave salva em ${rc}`);
    }
    if (WIN) log("   chave salva na variável de ambiente do usuário (abra um terminal novo)");
  } else log("   sem chave: a voz não gera até definir ELEVENLABS_API_KEY");
} else log("   pulado: chave ElevenLabs");

rl?.close();
log("\n== Pronto ==");
log("Abra o OpenCode e diga: 'instale a máquina de vídeos no meu canal'.");
