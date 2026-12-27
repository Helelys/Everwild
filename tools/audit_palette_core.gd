extends RefCounted
## Nucleo de leitura da auditoria de paleta (Etapa V1).
##
## SOMENTE LEITURA: nenhuma funcao deste arquivo cria, altera ou apaga
## arquivos. A CLI fica em tools/audit_palette.gd e o validador em
## tools/validate_v1.gd consome analyze()/format_report() daqui.
##
## O que a auditoria mede:
## 1. Tokens centralizados em scripts/art/palette.gd (categorias, aliases,
##    duplicatas de valor).
## 2. Excecoes historicas do ART_GUIDELINES §5.8 (cada hex legado tem token?).
## 3. Literais Color(...) em .gd/.tscn/project.godot, classificados por area:
##    gerador (inline / const / MONSTER_ART), scripts, cenas, ferramentas.
## 4. Paleta dos PNGs de assets/** (cores unicas por arquivo e total) e
##    cobertura por token / por MONSTER_ART.

const Palette := preload("res://scripts/art/palette.gd")

const GENERATOR_PATH := "res://tools/generate_pixel_art.gd"
const PALETTE_PATH := "res://scripts/art/palette.gd"
const UI_THEME_PATH := "res://scripts/ui/ui_theme.gd"
const PROJECT_SETTINGS_PATH := "res://project.godot"
const SCRIPTS_ROOT := "res://scripts"
const SCENES_ROOT := "res://scenes"
const TOOLS_ROOT := "res://tools"
const ASSETS_ROOT := "res://assets"
## Alvo de longo prazo do projeto (ART_GUIDELINES PAL-01: <= 128 cores).
const MAX_UNIQUE_COLORS := 128
## Baseline medido na V1 (leitura exata dos PNGs). A V0 registrou 112 por erro
## de medicao (ver docs/ART_AUDIT.md D-16). O criterio (b) bloqueia apenas
## regressao acima deste baseline; o alvo de 128 continua sendo a meta.
## 251 -> 265 em 2026-12-21: interiores da cidade (aprovado pelo usuario, ate 271).
## 265 -> 270 em 2026-12-21: 5 tons CLIFF_* dos paredoes.
## 270 -> 271 no mesmo dia: CLOTH_PURPLE dos moveis (o teto aprovado).
## 271 -> 268 em 2026-12-27: a arte antiga da tela inicial saiu de assets/ (agora em art/ui/title/).
const KNOWN_BASELINE_COLORS := 268

## Hexes promovidos na V1 a partir de ART_GUIDELINES §5.8 (48 cores distintas
## que existiam como literal inline no gerador).
const LEGACY_58_HEXES: Array[String] = [
	"3f7a35", "57a04b", "e87ba6", "ffd95e", "f5d75c", "e08a2c", "f5f2e6", "f2cf5b",
	"6fb35a", "4f9146", "3f7a38", "99948c", "b9b4ab", "736e67",
	"7a5432", "96703f", "5b3c22", "46301c", "5a4630", "75603f", "42331f", "2f2416",
	"a9c7d6", "9a8442", "b06a38", "7d5f30",
	"e9e2cf", "b9ad94", "c8403c", "e86a5c", "6b4527", "8a5a34", "ab7748",
	"3f7a46", "2f6238", "27522f", "4a8a50", "244a2c", "0f2a24",
	"7f8fe0", "aebbf5", "5c6bb8", "8f9ce8",
	"c8324a", "ff6b7a", "ffd0d8", "7e1c36", "6b4a2f",
]

static var _rx_hex: RegEx = null
static var _rx_floats: RegEx = null
static var _rx_color8: RegEx = null
static var _rx_const_name: RegEx = null


static func _regex_hex() -> RegEx:
	if _rx_hex == null:
		_rx_hex = RegEx.new()
		_rx_hex.compile("Color\\(\\s*\"([0-9a-fA-F]{3,8})\"\\s*\\)")
	return _rx_hex


static func _regex_floats() -> RegEx:
	if _rx_floats == null:
		_rx_floats = RegEx.new()
		_rx_floats.compile("Color\\(\\s*(-?[0-9]*\\.?[0-9]+)\\s*,\\s*(-?[0-9]*\\.?[0-9]+)\\s*,\\s*(-?[0-9]*\\.?[0-9]+)\\s*(?:,\\s*(-?[0-9]*\\.?[0-9]+)\\s*)?\\)")
	return _rx_floats


static func _regex_color8() -> RegEx:
	if _rx_color8 == null:
		_rx_color8 = RegEx.new()
		_rx_color8.compile("Color8\\(\\s*(\\d+)\\s*,\\s*(\\d+)\\s*,\\s*(\\d+)\\s*(?:,\\s*(\\d+)\\s*)?\\)")
	return _rx_color8


static func _regex_const_name() -> RegEx:
	if _rx_const_name == null:
		_rx_const_name = RegEx.new()
		_rx_const_name.compile("^\\s*const\\s+(\\w+)\\s*:?=")
	return _rx_const_name


## Remove o comentario `# ...` de uma linha (respeitando strings).
static func strip_comment(line: String) -> String:
	var in_string := false
	var quote := ""
	var i := 0
	while i < line.length():
		var ch := line[i]
		if in_string:
			if ch == "\\":
				i += 1
			elif ch == quote:
				in_string = false
		elif ch == "\"" or ch == "'":
			in_string = true
			quote = ch
		elif ch == "#":
			return line.substr(0, i)
		i += 1
	return line


## Lista recursiva de arquivos com as extensoes pedidas (caminhos res://, ordenados).
static func list_files(root: String, extensions: Array) -> Array[String]:
	var found: Array[String] = []
	_walk_dir(root, extensions, found)
	found.sort()
	return found


static func _walk_dir(dir_path: String, extensions: Array, found: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if not entry.begins_with("."):
			var path := dir_path.path_join(entry)
			if dir.current_is_dir():
				_walk_dir(path, extensions, found)
			else:
				for ext: String in extensions:
					if entry.ends_with(ext):
						found.append(path)
						break
		entry = dir.get_next()
	dir.list_dir_end()


## Literais Color(...) de um arquivo: [{ "line": int, "text": String, "hex": String }].
static func literals_in_file(path: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return out
	var line_number := 0
	while not file.eof_reached():
		var raw := file.get_line()
		line_number += 1
		var line := strip_comment(raw)
		if line.find("Color") == -1:
			continue
		for m in _regex_hex().search_all(line):
			var color := Color(m.get_string(1))
			out.append(_literal(path, line_number, color, m.get_string(0)))
		for m in _regex_floats().search_all(line):
			var a := float(m.get_string(4)) if m.get_string(4) != "" else 1.0
			var color := Color(float(m.get_string(1)), float(m.get_string(2)), float(m.get_string(3)), a)
			out.append(_literal(path, line_number, color, m.get_string(0)))
		for m in _regex_color8().search_all(line):
			var a := int(m.get_string(4)) if m.get_string(4) != "" else 255
			var color := Color8(int(m.get_string(1)), int(m.get_string(2)), int(m.get_string(3)), a)
			out.append(_literal(path, line_number, color, m.get_string(0)))
	return out


static func _literal(path: String, line: int, color: Color, text: String) -> Dictionary:
	return {"path": path, "line": line, "text": text, "hex": color.to_html(true), "rgb": color.to_html(false)}


static func read_lines(path: String) -> Array[String]:
	var lines: Array[String] = []
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return lines
	while not file.eof_reached():
		lines.append(file.get_line())
	return lines


## Intervalo (1-based, inclusivo) do bloco const MONSTER_ART no gerador.
static func monster_art_range() -> Vector2i:
	var lines := read_lines(GENERATOR_PATH)
	var start := 0
	for i in lines.size():
		if lines[i].strip_edges().begins_with("const MONSTER_ART"):
			start = i + 1
			break
	if start == 0:
		return Vector2i.ZERO
	for i in range(start, lines.size()):
		if lines[i].strip_edges() == "]":
			return Vector2i(start, i + 1)
	return Vector2i(start, lines.size())


## Classifica os literais Color(...) do gerador procedural.
static func analyze_generator() -> Dictionary:
	var lines := read_lines(GENERATOR_PATH)
	var range_monster := monster_art_range()
	var inline: Array[Dictionary] = []
	var const_literals: Array[Dictionary] = []
	var monster: Array[Dictionary] = []
	var transparent := 0
	for lit: Dictionary in literals_in_file(GENERATOR_PATH):
		if lit["hex"] == "00000000":
			transparent += 1
			continue
		var line_number: int = lit["line"]
		var raw: String = lines[line_number - 1] if line_number - 1 < lines.size() else ""
		if line_number >= range_monster.x and line_number <= range_monster.y:
			monster.append(lit)
		elif raw.strip_edges().begins_with("const "):
			const_literals.append(lit)
		else:
			inline.append(lit)
	return {
		"monster_range": range_monster,
		"inline": inline,
		"const_literals": const_literals,
		"monster_literals": monster,
		"transparent": transparent,
	}


## Analisa scripts/art/palette.gd: literais fora de linhas `const`.
static func analyze_palette_file() -> Dictionary:
	var lines := read_lines(PALETTE_PATH)
	var definitions: Array[Dictionary] = []
	var inline: Array[Dictionary] = []
	for lit: Dictionary in literals_in_file(PALETTE_PATH):
		var line_number: int = lit["line"]
		var raw: String = lines[line_number - 1] if line_number - 1 < lines.size() else ""
		if _regex_const_name().search(raw) != null:
			var m := _regex_const_name().search(raw)
			lit["token_name"] = m.get_string(1)
			definitions.append(lit)
		else:
			inline.append(lit)
	return {"definitions": definitions, "inline": inline}


## Le a paleta real de todos os PNGs de assets/** (alpha 0 e' ignorado).
static func scan_pngs() -> Dictionary:
	var per_file := {}
	var unique := {}
	var monster_unique := {}
	var other_unique := {}
	var files := list_files(ASSETS_ROOT, [".png"])
	for path: String in files:
		var image := Image.load_from_file(ProjectSettings.globalize_path(path))
		if image == null:
			per_file[path] = -1
			continue
		var is_monster := path.begins_with("res://assets/monsters/")
		var colors := {}
		for y in image.get_height():
			for x in image.get_width():
				var color := image.get_pixel(x, y)
				if color.a <= 0.0:
					continue
				colors[color.to_html(false)] = true
		per_file[path] = colors.size()
		for key: String in colors:
			unique[key] = true
			if is_monster:
				monster_unique[key] = true
			else:
				other_unique[key] = true
	return {
		"files": per_file,
		"unique": unique,
		"monster_unique": monster_unique,
		"other_unique": other_unique,
	}


## Executa a auditoria completa (somente leitura). Devolve todos os dados.
static func analyze() -> Dictionary:
	var tokens: Dictionary = Palette.tokens()
	var by_category := {}
	var canonical_by_category := {}
	var grouped: Dictionary = Palette.grouped_tokens()
	for category_name: String in Palette.CATEGORY_ORDER:
		var group: Dictionary = grouped.get(category_name, {})
		by_category[category_name] = group.size()
		var canonical := 0
		for token_name: String in group:
			if not Palette.ALIASES.has(token_name):
				canonical += 1
		canonical_by_category[category_name] = canonical

	var token_hex := {}
	for token_name: String in tokens:
		var key: String = Palette.hex_of(tokens[token_name])
		if not token_hex.has(key):
			token_hex[key] = []
		(token_hex[key] as Array).append(token_name)
	for key: String in token_hex:
		(token_hex[key] as Array).sort()
	var token_rgb := {}
	for key: String in token_hex:
		var rgb: String = key.substr(0, 6)
		if not token_rgb.has(rgb):
			token_rgb[rgb] = []
		for token_name: String in token_hex[key]:
			(token_rgb[rgb] as Array).append(token_name)

	# --- Excecoes historicas do ART_GUIDELINES §5.8 ---
	var legacy_mapped := {}
	var legacy_missing: Array[String] = []
	for hex: String in LEGACY_58_HEXES:
		if token_rgb.has(hex):
			legacy_mapped[hex] = token_rgb[hex]
		else:
			legacy_missing.append(hex)

	# --- Literais de cor ---
	var palette_scan := analyze_palette_file()
	var generator := analyze_generator()

	var monster_rgb := {}
	for lit: Dictionary in generator["monster_literals"]:
		monster_rgb[lit["rgb"]] = true

	var ui_theme_literals: Array[Dictionary] = []
	var other_script_literals: Array[Dictionary] = []
	var script_files := {}
	for path: String in list_files(SCRIPTS_ROOT, [".gd"]):
		if path == PALETTE_PATH:
			continue
		var found := literals_in_file(path)
		if found.is_empty():
			continue
		script_files[path] = found.size()
		for lit: Dictionary in found:
			if lit["path"] == UI_THEME_PATH:
				ui_theme_literals.append(lit)
			else:
				other_script_literals.append(lit)

	var scene_literals: Array[Dictionary] = []
	var scene_files := {}
	for path: String in list_files(SCENES_ROOT, [".tscn"]):
		var found := literals_in_file(path)
		if found.is_empty():
			continue
		scene_files[path] = found.size()
		scene_literals.append_array(found)
	var scene_without_token: Array[Dictionary] = []
	for lit: Dictionary in scene_literals:
		if not token_hex.has(lit["hex"]):
			scene_without_token.append(lit)

	var tools_other_literals := 0
	for path: String in list_files(TOOLS_ROOT, [".gd"]):
		if path == GENERATOR_PATH:
			continue
		tools_other_literals += literals_in_file(path).size()

	var project_literals := literals_in_file(PROJECT_SETTINGS_PATH)

	# --- Paleta dos PNGs ---
	var pngs := scan_pngs()
	var covered_by_tokens := 0
	var covered_by_monster := 0
	var uncovered: Array[String] = []
	for rgb: String in pngs["unique"]:
		if token_rgb.has(rgb):
			covered_by_tokens += 1
		elif monster_rgb.has(rgb):
			covered_by_monster += 1
		else:
			uncovered.append(rgb)
	uncovered.sort()
	var monster_in_tokens: Array[String] = []
	for rgb: String in monster_rgb:
		if token_rgb.has(rgb):
			monster_in_tokens.append(rgb)
	monster_in_tokens.sort()

	var duplicates := Palette.duplicates_by_value()
	var undocumented := Palette.undocumented_duplicates()

	# --- Criterios V1 ---
	var criteria: Array[Dictionary] = []
	criteria.append({
		"id": "a",
		"informative": false,
		"ok": (generator["inline"] as Array).is_empty() and (generator["const_literals"] as Array).is_empty(),
		"label": "gerador sem literais de cor inline (fora de MONSTER_ART)",
		"detail": "%d inline, %d em const, %d em MONSTER_ART, %d transparentes" % [
			(generator["inline"] as Array).size(), (generator["const_literals"] as Array).size(),
			(generator["monster_literals"] as Array).size(), int(generator["transparent"])],
	})
	var unique_count: int = (pngs["unique"] as Dictionary).size()
	criteria.append({
		"id": "b",
		"informative": false,
		"ok": unique_count <= KNOWN_BASELINE_COLORS,
		"warning": unique_count > MAX_UNIQUE_COLORS,
		"label": "orçamento de cores: sem regressão sobre o baseline V1 (alvo PAL-01 <= %d)" % MAX_UNIQUE_COLORS,
		"detail": "%d cores únicas em %d PNGs (baseline V1: %d; alvo PAL-01: %d; faltam %d)" % [
			unique_count, (pngs["files"] as Dictionary).size(), KNOWN_BASELINE_COLORS,
			MAX_UNIQUE_COLORS, maxi(0, unique_count - MAX_UNIQUE_COLORS)],
	})
	criteria.append({
		"id": "c",
		"informative": false,
		"ok": other_script_literals.is_empty() and ui_theme_literals.is_empty(),
		"label": "scripts .gd sem Color(...) literal (fora de palette.gd)",
		"detail": "%d em scripts de jogo, %d em ui_theme.gd" % [other_script_literals.size(), ui_theme_literals.size()],
	})
	criteria.append({
		"id": "d",
		"informative": false,
		"ok": uncovered.is_empty(),
		"label": "toda cor de PNG coberta por token ou MONSTER_ART",
		"detail": "%d por tokens, %d por MONSTER_ART, %d sem classificação" % [covered_by_tokens, covered_by_monster, uncovered.size()],
	})
	criteria.append({
		"id": "e",
		"informative": false,
		"ok": undocumented.is_empty(),
		"label": "duplicatas de valor apenas como aliases documentados",
		"detail": "%d grupos repetidos, %d não documentados" % [duplicates.size(), undocumented.size()],
	})
	criteria.append({
		"id": "f",
		"informative": false,
		"ok": legacy_missing.is_empty(),
		"label": "hexes de ART_GUIDELINES 5.8 promovidos a token",
		"detail": "%d de %d hexes com token" % [legacy_mapped.size(), LEGACY_58_HEXES.size()],
	})
	criteria.append({
		"id": "g",
		"informative": false,
		"ok": (palette_scan["inline"] as Array).is_empty(),
		"label": "palette.gd declara cores apenas em constantes",
		"detail": "%d declarações const, %d literais inline" % [(palette_scan["definitions"] as Array).size(), (palette_scan["inline"] as Array).size()],
	})
	criteria.append({
		"id": "h",
		"informative": true,
		"ok": scene_without_token.is_empty(),
		"label": "literais de cena (.tscn) tem token equivalente (informativo na V1; zero é exigido na V4)",
		"detail": "%d literais em %d cenas, %d sem token" % [scene_literals.size(), scene_files.size(), scene_without_token.size()],
	})

	var failures := 0
	for c: Dictionary in criteria:
		if not bool(c["ok"]) and not bool(c["informative"]):
			failures += 1

	return {
		"godot": String(Engine.get_version_info().get("string", "")),
		"timestamp": Time.get_datetime_string_from_system(),
		"tokens": {
			"total": tokens.size(),
			"canonical": tokens.size() - Palette.ALIASES.size(),
			"aliases": Palette.ALIASES.size(),
			"by_category": by_category,
			"canonical_by_category": canonical_by_category,
		},
		"duplicates": {"groups": duplicates, "undocumented": undocumented},
		"legacy58": {"mapped": legacy_mapped, "missing": legacy_missing, "total": LEGACY_58_HEXES.size()},
		"palette_file": palette_scan,
		"generator": generator,
		"scripts": {
			"files": script_files,
			"literal_count": ui_theme_literals.size() + other_script_literals.size(),
			"ui_theme_inline": ui_theme_literals,
			"game_inline": other_script_literals,
		},
		"scenes": {"files": scene_files, "literal_count": scene_literals.size(), "without_token": scene_without_token},
		"tools_other_literals": tools_other_literals,
		"project_literals": project_literals,
		"pngs": {
			"files": pngs["files"],
			"unique_total": unique_count,
			"budget": MAX_UNIQUE_COLORS,
			"covered_by_tokens": covered_by_tokens,
			"covered_by_monster": covered_by_monster,
			"uncovered": uncovered,
			"monster_in_tokens": monster_in_tokens,
			"monster_distinct": monster_rgb.size(),
			"monster_png_total": (pngs["monster_unique"] as Dictionary).size(),
			"other_png_total": (pngs["other_unique"] as Dictionary).size(),
		},
		"criteria": criteria,
		"failures": failures,
	}


## Codigo de saida da CLI (0 = sem falhas).
static func exit_code(data: Dictionary) -> int:
	return 0 if int(data["failures"]) == 0 else 1


## Relatorio legivel em texto plano. `detail = false` gera a versao resumida.
static func format_report(data: Dictionary, detail: bool = true) -> String:
	var out: Array[String] = []
	out.append("=== Auditoria de paleta — FarmRPG (Etapa V1) ===")
	out.append("Ferramenta: tools/audit_palette.gd (somente leitura: nenhum arquivo é alterado)")
	out.append("Godot: %s | gerado em %s" % [data["godot"], data["timestamp"]])
	out.append("Modo: %s" % ("detalhado" if detail else "resumido"))
	out.append("")

	# --- 1. Tokens ---
	var tokens: Dictionary = data["tokens"]
	out.append("--- 1. Tokens centralizados (scripts/art/palette.gd) ---")
	out.append("Tokens: %d (%d canônicos + %d aliases) em %d categorias" % [
		int(tokens["total"]), int(tokens["canonical"]), int(tokens["aliases"]), Palette.CATEGORY_ORDER.size()])
	if detail:
		for category_name: String in Palette.CATEGORY_ORDER:
			out.append("  %-24s %3d (%d canônicos)" % [
				category_name, int(tokens["by_category"].get(category_name, 0)),
				int(tokens["canonical_by_category"].get(category_name, 0))])
	var groups: Dictionary = data["duplicates"]["groups"]
	out.append("Grupos de valor repetido (1 canônica + aliases documentados): %d" % groups.size())
	if detail:
		for key: String in groups:
			var canonical := ""
			var alias_list: Array[String] = []
			for name: String in groups[key]:
				if Palette.ALIASES.has(name):
					alias_list.append(name)
				else:
					canonical = name
			out.append("  #%s -> %s + %s" % [key.substr(0, 6), canonical, ", ".join(PackedStringArray(alias_list))])
	var undocumented: Array = data["duplicates"]["undocumented"]
	out.append("Duplicatas não documentadas: %d%s" % [
		undocumented.size(), (" -> " + ", ".join(PackedStringArray(undocumented))) if not undocumented.is_empty() else ""])
	out.append("")

	# --- 2. Excecoes 5.8 ---
	var legacy: Dictionary = data["legacy58"]
	out.append("--- 2. Exceções históricas (ART_GUIDELINES 5.8) ---")
	out.append("Hexes legados: %d | com token: %d | ausentes: %d" % [
		int(legacy["total"]), (legacy["mapped"] as Dictionary).size(), (legacy["missing"] as Array).size()])
	if detail:
		if not (legacy["missing"] as Array).is_empty():
			out.append("  SEM TOKEN: " + ", ".join(PackedStringArray(legacy["missing"])))
		for hex: String in legacy["mapped"]:
			out.append("  #%s -> %s" % [hex, ", ".join(PackedStringArray(legacy["mapped"][hex]))])
	out.append("")

	# --- 3. Literais por area ---
	out.append("--- 3. Literais de cor por área ---")
	var generator: Dictionary = data["generator"]
	var monster_range: Vector2i = generator["monster_range"]
	out.append("Gerador (tools/generate_pixel_art.gd): %d inline | %d em const | %d em MONSTER_ART (linhas %d-%d — rampas das criaturas, V2) | %d transparentes" % [
		(generator["inline"] as Array).size(), (generator["const_literals"] as Array).size(),
		(generator["monster_literals"] as Array).size(), monster_range.x, monster_range.y, int(generator["transparent"])])
	if detail:
		for lit: Dictionary in generator["inline"]:
			out.append("  INLINE linha %d: %s" % [int(lit["line"]), lit["text"]])
	var palette_file: Dictionary = data["palette_file"]
	out.append("Módulo de tokens (scripts/art/palette.gd): %d declarações const | %d literais inline" % [
		(palette_file["definitions"] as Array).size(), (palette_file["inline"] as Array).size()])
	var scripts: Dictionary = data["scripts"]
	out.append("Scripts (res://scripts/**, exceto palette.gd): %d literais Color(...) | ui_theme.gd: %d" % [
		(scripts["game_inline"] as Array).size(), (scripts["ui_theme_inline"] as Array).size()])
	if detail:
		for path: String in scripts["files"]:
			out.append("  %-48s %2d literais" % [String(path).replace("res://", ""), int(scripts["files"][path])])
	var scenes: Dictionary = data["scenes"]
	out.append("Cenas (.tscn): %d literais em %d arquivos | sem token: %d (informativo na V1; migracao para o tema na V4)" % [
		int(scenes["literal_count"]), (scenes["files"] as Dictionary).size(), (scenes["without_token"] as Array).size()])
	if detail:
		for path: String in scenes["files"]:
			out.append("  %-48s %2d literais" % [String(path).replace("res://", ""), int(scenes["files"][path])])
	out.append("Ferramentas de desenvolvimento (tools/*.gd fora do gerador): %d literais (fora do orçamento de arte)" % int(data["tools_other_literals"]))
	out.append("project.godot: %d literal (clear color do engine)" % (data["project_literals"] as Array).size())
	out.append("")

	# --- 4. Paleta dos PNGs ---
	var pngs: Dictionary = data["pngs"]
	out.append("--- 4. Paleta dos PNGs (assets/**) ---")
	out.append("Arquivos: %d | cores únicas: %d | orçamento: %d (%s)" % [
		(pngs["files"] as Dictionary).size(), int(pngs["unique_total"]), int(pngs["budget"]),
		"OK" if int(pngs["unique_total"]) <= int(pngs["budget"]) else "EXCEDIDO"])
	out.append("Cobertura: %d por tokens | %d por MONSTER_ART | %d sem classificação" % [
		int(pngs["covered_by_tokens"]), int(pngs["covered_by_monster"]), (pngs["uncovered"] as Array).size()])
	out.append("Corte: %d cores em ambiente/personagem/UI + %d cores nas 14 criaturas (MONSTER_ART)" % [
		int(pngs["other_png_total"]), int(pngs["monster_png_total"])])
	if detail:
		if not (pngs["uncovered"] as Array).is_empty():
			out.append("  SEM CLASSIFICACAO: " + ", ".join(PackedStringArray(pngs["uncovered"])))
		for path: String in pngs["files"]:
			out.append("  %-52s %2d cores" % [String(path).replace("res://", ""), int(pngs["files"][path])])
		var overlaps: Array = pngs["monster_in_tokens"]
		out.append("Cores de MONSTER_ART que coincidem com tokens: %d%s" % [
			overlaps.size(), (" (" + ", ".join(PackedStringArray(overlaps)) + ")") if not overlaps.is_empty() else ""])
	out.append("")

	# --- 5. Criterios ---
	out.append("--- 5. Critérios V1 ---")
	for c: Dictionary in data["criteria"]:
		var status := "  OK  "
		if bool(c["ok"]):
			if bool(c.get("warning", false)):
				status = "ALERTA"
		elif bool(c["informative"]):
			status = " INFO "
		else:
			status = " FAIL "
		out.append("[%s] (%s) %s — %s" % [status, c["id"], c["label"], c["detail"]])
	var alerts := 0
	for c: Dictionary in data["criteria"]:
		if bool(c["ok"]) and bool(c.get("warning", false)):
			alerts += 1
	out.append("")
	out.append("FAIL=%d | ALERTAS=%d" % [int(data["failures"]), alerts])
	return "\n".join(PackedStringArray(out))
