## Jogo: new game, export and import of the save, and the screen of a save that cannot open
## (vault/llm/Save.md).
class_name GameScreen
extends Screen

const EXPORT_FILE_NAME := "monster-keeper-save.json"

## Why the save could not open. Empty when a game is open.
var blocked_reason := ""
## Keeps the JavaScript callback of the file upload alive while the browser waits.
var file_callback: JavaScriptObject


func open() -> void:
	clear_content()
	add_label(SCREENS["game"], 28)
	show_save_warnings()
	var save := Components.card(content)
	add_label("O jogo salva sozinho depois de cada semana e de cada ação.", 16, save)
	add_button("Exportar save", on_export, save)

	var import := Components.card(content)
	add_label("Importar", 22, import)
	if OS.has_feature("web"):
		add_button("Importar arquivo", on_pick_file, import)
	add_label("Ou cole o texto do save:", 16, import)
	var paste := TextEdit.new()
	paste.custom_minimum_size = Vector2(0, 120)
	import.add_child(paste)
	add_button("Importar texto", func() -> void: on_import_text(paste.text), import)

	# A new game erases the save, so it has its own card and a red button.
	var new_game := Components.card(content, Components.Kind.DANGER)
	add_label("Novo jogo apaga o save atual.", 16, new_game)
	Components.danger_button(new_game, "Novo jogo", on_new_game)
	add_button("Voltar", show_week).grab_focus()


## The save could not open: newer than the game, or invalid with no good backup.
## The game does not change the save. The player can export it or start a new game.
func show_blocked(reason: String) -> void:
	blocked_reason = reason
	clear_content()
	add_label("Não foi possível abrir o save", 28)
	add_warning(reason)
	if notice != "":
		add_warning(notice)
		notice = ""
	add_label("O save não foi alterado. Exporte o save para guardar uma cópia, ou comece um novo jogo.")
	add_button("Exportar", on_export).grab_focus()
	Components.danger_button(content, "Novo jogo", on_new_game)


func on_new_game() -> void:
	Components.confirm(main, "Novo jogo apaga o save atual. A partida atual não volta. Continuar?", main.start_new_game,
		"Novo jogo")


func on_export() -> void:
	# With no game open (blocked save), export the file as it is, without change.
	var text := main.store.raw_text() if game == null \
		else JSON.stringify(SaveFormat.make(game, last_report), "\t")
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(), EXPORT_FILE_NAME, "application/json")
	else:
		DisplayServer.clipboard_set(text)
		notice = "O texto do save foi copiado para a área de transferência."
		if game == null:
			show_blocked(blocked_reason)
		else:
			open()


## Opens the browser's file picker with an <input type="file">.
func on_pick_file() -> void:
	file_callback = JavaScriptBridge.create_callback(on_web_file_read)
	JavaScriptBridge.eval("""
		window.monsterKeeperPickSave = function (callback) {
			const input = document.createElement('input');
			input.type = 'file';
			input.accept = '.json,application/json,text/plain';
			input.onchange = function () {
				if (input.files.length > 0) {
					input.files[0].text().then(function (text) { callback(text); });
				}
			};
			input.click();
		};
	""", true)
	JavaScriptBridge.get_interface("window").monsterKeeperPickSave(file_callback)


## Called by the browser with [file text].
func on_web_file_read(args: Array) -> void:
	on_import_text.call_deferred(String(args[0]))


func on_import_text(text: String) -> void:
	var result := SaveFormat.parse(text)
	if result["status"] != SaveFormat.Status.OK:
		notice = "Não foi possível importar: %s" % result["error"]
		open()
		return
	var data: Dictionary = result["data"]
	Components.confirm(main, "Importar substitui o save atual pelo save da semana %d. Continuar?" % int(data["game"]["week"]),
		func() -> void:
			main.load_save(data)
			save_now()
			notice = "Save importado."
			show_week(), "Importar")
