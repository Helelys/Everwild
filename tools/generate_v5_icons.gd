extends SceneTree
## Grava os icones 32x32 do catalogo no estilo V5 (assets/monsters/<id>.png),
## a partir de tools/v5_icon.gd. So' estes 14 PNGs sao escritos.

const V5Icon := preload("res://tools/v5_icon.gd")
const IDS: Array[StringName] = [&"varkhan", &"nerith", &"sylvarn", &"kaedron", &"thalassor", &"nymbryalis",
	&"zarveth", &"caldrak", &"verdaryn", &"elarion", &"morvane", &"ravok", &"myrthalis", &"draeven"]


func _initialize() -> void:
	for id: StringName in IDS:
		var path := "res://assets/monsters/%s.png" % id
		var err: int = V5Icon.icon(id).save_png(ProjectSettings.globalize_path(path))
		if err != OK:
			push_error("Falha ao salvar %s (erro %d)" % [path, err])
		else:
			print("Gerado: ", path)
	quit()
