// Leva os sons gerados para o jogo (2026-12-24): junta os canais, reduz a taxa
// (24 kHz mono, para o repositorio nao inchar), iguala o volume medio e grava
// o ponto de loop. Uso, na raiz: node art_src/audio/export.mjs
import fs from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"

const HERE = path.dirname(fileURLToPath(import.meta.url))
const GAME = path.join(HERE, "../../assets/audio")
const RATE = 24000
const MUSIC_RMS = -20, AMBIENCE_RMS = -30, PEAK = -2
const KEEP = ["boss"] // ja' estava no jogo, do jeito que foi aprovado
const db = (v) => 20 * Math.log10(Math.max(v, 1e-9))

function read(file) {
  const b = fs.readFileSync(file)
  let at = 12, fmt, data
  while (at + 8 <= b.length) {
    const id = b.toString("ascii", at, at + 4), size = b.readUInt32LE(at + 4)
    if (id === "fmt ") fmt = { channels: b.readUInt16LE(at + 10), rate: b.readUInt32LE(at + 12) }
    if (id === "data") data = b.subarray(at + 8, at + 8 + size)
    at += 8 + size + (size & 1)
  }
  const n = data.length / 2 / fmt.channels, mono = new Float64Array(n)
  for (let i = 0; i < n; i++) for (let c = 0; c < fmt.channels; c++) mono[i] += data.readInt16LE((i * fmt.channels + c) * 2) / 32768 / fmt.channels
  return { rate: fmt.rate, mono }
}

// Sinc com janela de Hann, dando a volta no fim: o loop continua sem emenda.
function resample({ rate, mono }) {
  const n = Math.round((mono.length * RATE) / rate), step = mono.length / n
  const cut = Math.min(1, 0.94 / step), half = Math.ceil(16 / cut), out = new Float64Array(n)
  for (let i = 0; i < n; i++) {
    const x = i * step, from = Math.ceil(x - half), to = Math.floor(x + half)
    let sum = 0
    for (let j = from; j <= to; j++) {
      const t = x - j, a = Math.PI * t * cut
      sum += mono[((j % mono.length) + mono.length) % mono.length] * (a ? Math.sin(a) / a : 1) * cut * (0.5 + 0.5 * Math.cos((Math.PI * t) / half))
    }
    out[i] = sum
  }
  return out
}

function write(file, samples) {
  const data = Buffer.alloc(samples.length * 2)
  samples.forEach((v, i) => data.writeInt16LE(Math.round(Math.max(-1, Math.min(1, v)) * 32767), i * 2))
  const head = Buffer.alloc(44)
  head.write("RIFF", 0); head.writeUInt32LE(36 + data.length + 68, 4); head.write("WAVEfmt ", 8)
  head.writeUInt32LE(16, 16); head.writeUInt16LE(1, 20); head.writeUInt16LE(1, 22); head.writeUInt32LE(RATE, 24)
  head.writeUInt32LE(RATE * 2, 28); head.writeUInt16LE(2, 32); head.writeUInt16LE(16, 34)
  head.write("data", 36); head.writeUInt32LE(data.length, 40)
  const smpl = Buffer.alloc(68)
  smpl.write("smpl", 0); smpl.writeUInt32LE(60, 4); smpl.writeUInt32LE(Math.round(1e9 / RATE), 16); smpl.writeUInt32LE(60, 20)
  smpl.writeUInt32LE(1, 36); smpl.writeUInt32LE(0, 52); smpl.writeUInt32LE(samples.length - 1, 56)
  fs.mkdirSync(path.dirname(file), { recursive: true })
  fs.writeFileSync(file, Buffer.concat([head, data, smpl]))
}

function level(samples, target) {
  let peak = 0, sum = 0
  for (const v of samples) { peak = Math.max(peak, Math.abs(v)); sum += v * v }
  const rms = Math.sqrt(sum / samples.length)
  const gain = Math.min(target - db(rms), PEAK - db(peak))
  const k = 10 ** (gain / 20)
  return { samples: samples.map((v) => v * k), rms: db(rms) + gain, peak: db(peak) + gain }
}

const only = process.argv.slice(2)
for (const [folder, target, to] of [["music", MUSIC_RMS, "music"], ["sfx", AMBIENCE_RMS, "ambience"]]) {
  const dir = path.join(HERE, "out", folder)
  if (!fs.existsSync(dir)) continue
  for (const f of fs.readdirSync(dir).filter((f) => f.endsWith(".wav") && !f.startsWith("grass_"))) {
    const name = path.basename(f, ".wav")
    if (KEEP.includes(name) || (only.length && !only.includes(name))) continue
    const done = level(resample(read(path.join(dir, f))), target)
    write(path.join(GAME, to, f), done.samples)
    console.log(`${to}/${name}  ${(done.samples.length / RATE).toFixed(1)}s  rms ${done.rms.toFixed(1)}  pico ${done.peak.toFixed(1)} dBFS`)
  }
}
const pack = path.join(HERE, "out/_preview/sfx")
if (!only.length && fs.existsSync(pack)) {
  const files = fs.readdirSync(pack).filter((f) => f.endsWith(".wav"))
  // Nome unico para todos: id_1.wav, id_2.wav... (SfxPlayer.SOUNDS conta quantos).
  const named = (f) => f.replace(/_0(\d)\.wav$/, "_$1.wav").replace(/^([a-z_]*[a-z])\.wav$/, "$1_1.wav")
  for (const f of files) fs.copyFileSync(path.join(pack, f), path.join(GAME, "sfx", named(f)))
  console.log(`sfx: ${files.length} arquivos`)
}
