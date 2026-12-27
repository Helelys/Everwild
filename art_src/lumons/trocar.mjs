// Troca a arte dos Lumons entre o estilo antigo (art_src/lumons_antigos/) e o pixel fino.
// Uso: node art_src/lumons/trocar.mjs antigo|novo <id> [<id> ...] | todos       depois: godot --headless --path . --import
import { copyFileSync, readdirSync, readFileSync, writeFileSync, existsSync } from "node:fs"
import { execFile } from "node:child_process"
import { promisify } from "node:util"
import { fileURLToPath } from "node:url"
const aqui = fileURLToPath(new URL(".", import.meta.url)).replace(/\\/g, "/"), R = aqui + "../..", B = R + "/art_src/lumons_antigos", LISTA = R + "/scripts/art/lumon_art.gd"
const [, , estilo, ...quais] = process.argv, todos = readdirSync(B).filter((d) => !d.includes(".")), ids = quais[0] === "todos" ? todos : quais
if (!["antigo", "novo"].includes(estilo) || !ids.length || ids.some((i) => !todos.includes(i))) { console.error("Uso: trocar.mjs antigo|novo <id...>|todos. Ids: " + todos.join(" ")); process.exit(1) }
let s = readFileSync(LISTA, "utf8"); const bloco = /const FINE: Array\[StringName\] = \[[^\]]*\]/, finos = new Set([...s.match(bloco)[0].matchAll(/&"(\w+)"/g)].map((m) => m[1]))
const pinta = promisify(execFile), fila = [...ids]
async function vez() { for (let id; (id = fila.shift());) {
  // Lumons que ja' nasceram em pixel fino (2026-12-27) so' tem o molde das animacoes, sem folha antiga
  if (estilo === "antigo" && !existsSync(`${B}/${id}/${id}_sheet.png`)) { console.log("sem arte antiga:", id); continue }
  if (estilo === "antigo") { for (const f of readdirSync(`${B}/${id}`)) copyFileSync(`${B}/${id}/${f}`, `${R}/art/${id}/${f}`); finos.delete(id) }
  else { if (!existsSync(`${aqui}${id}.mjs`)) { console.error("sem arte nova:", id); continue } await pinta(process.execPath, [aqui + "folha.mjs", R, id]); finos.add(id) } } }
await Promise.all(Array.from({ length: 6 }, vez))
const L = todos.filter((i) => finos.has(i)).map((i) => `&"${i}"`), linhas = []; for (let i = 0; i < L.length; i += 6) linhas.push("\t" + L.slice(i, i + 6).join(", ") + ",")
s = s.replace(bloco, `const FINE: Array[StringName] = [${L.length ? "\n" + linhas.join("\n") + "\n" : ""}]`); writeFileSync(LISTA, s); console.log(estilo + ":", ids.join(" "))
