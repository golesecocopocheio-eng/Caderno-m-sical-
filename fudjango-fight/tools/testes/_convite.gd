extends Node
## Convite do Wi-Fi: link da versão instalada, igual à do APK, e código da sala lido de volta. -> "CONVITE_RESULT ok=N falhas=M"
func _ready() -> void:
	var r := [0, 0]
	var chk := func(c: bool, t: String): r[0 if c else 1] += 1; if not c: print("FALHA ", t)
	var O = load("res://scripts/screens/online.gd")
	var v := String(ProjectSettings.get_setting("application/config/version"))
	var ex := ConfigFile.new(); ex.load("res://export_presets.cfg")
	chk.call(String(ex.get_value("preset.0.options", "version/name", "")) == v, "versão do APK diferente da do jogo")
	var o = O.new(); add_child(o)
	o.code_lbl.text = "43.17"
	var t: String = o._invite()
	print(t)
	chk.call(t.contains("/fudjango-v%s/FudjangoFight3D-v%s.apk" % [v, v]), "link da versão")
	chk.call(not t.contains("raw/fudjango-apk"), "link antigo")
	chk.call(O._code_in(t) == "43.17", "código colado: " + O._code_in(t))
	print("CONVITE_RESULT ok=%d falhas=%d" % r); get_tree().quit()
