## Prototype screens of the redesign with dragons: the Week screen and the "Mais" menu
## (vault/Fluxo de telas.md). The UI is built in code because it is temporary. It has no game rules.
## For now dragons only rest or conceive: the screens of the Calendar and the word notebook
## are hidden until their tickets bring them back.
extends Control

const RULES_PATH := "res://data/rules.tres"
## Screen ID → title, in the order of the "Mais" menu.
const SCREENS := {
	"shop": "Loja",
	"eggs": "Ovos",
	"slots": "Vagas e venda",
	"breeding": "Procriação",
	"memorial": "Memorial",
	"game": "Jogo",
}
## In the order of TrainingRules.Stat.
const STAT_NAMES: Array[String] = ["Golpe", "Mordida", "Fogo", "Velocidade", "Precisão", "Inteligência"]
## In the order of the genome letters a, b, c.
const RESISTANCE_NAMES: Array[String] = ["Res. Golpe", "Res. Mordida", "Res. Fogo"]
const SEX_NAMES := {Dragon.Sex.MALE: "Macho", Dragon.Sex.FEMALE: "Fêmea"}

const EXPORT_FILE_NAME := "monster-keeper-save.json"

var game: Game
## The last week report. It goes in the save, so it shows again when the player comes back.
var last_report := {}
## Text of the last refused command, shown on the screen that sent it.
var refusal := ""
var store := SaveStore.new()
## A message about the save, shown once on the Week screen.
var notice := ""
## Why the save could not open. Empty when a game is open.
var blocked_reason := ""
## The pair chosen on the Breeding screen. 0 is no dragon.
var breeding_father_id := 0
var breeding_mother_id := 0
## Keeps the JavaScript callback of the file upload alive while the browser waits.
var file_callback: JavaScriptObject

@onready var content: VBoxContainer = $Margin/Scroll/Content


func _ready() -> void:
	var result := store.read()
	if not result["found"]:
		start_new_game()
		return
	if result["status"] != SaveFormat.Status.OK:
		show_blocked(result["error"])
		return
	load_save(result["data"])
	if result["used_backup"]:
		notice = "O save principal estava com defeito. O jogo abriu a cópia anterior."
	show_week()


func clear_content() -> void:
	for child in content.get_children():
		child.queue_free()


func add_label(text: String, font_size := 16, parent: Node = content) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label


func add_button(text: String, on_pressed: Callable, parent: Node = content) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(on_pressed)
	parent.add_child(button)
	return button


## "Golpe 130%  Mordida 100% ..." for the 6 trainable stats of a genome.
func bonus_text(genome: Genome) -> String:
	var parts := PackedStringArray()
	for stat in STAT_NAMES.size():
		parts.append("%s %d%%" % [STAT_NAMES[stat], roundi(genome.bonus(Genome.RESISTANCE_COUNT + stat) * 100)])
	return "  ".join(parts)


## "Res. Fogo: −29% de dano" for the 3 resistances: the damage reduction, so more is better
## (vault/llm/Genoma.md, O que o jogador vê).
func resistance_text(genome: Genome) -> String:
	var parts := PackedStringArray()
	for i in RESISTANCE_NAMES.size():
		parts.append("%s: −%d%% de dano" % [RESISTANCE_NAMES[i], roundi((1.0 - genome.bonus(i)) * 100)])
	return "  ".join(parts)


func power_text(genome: Genome) -> String:
	return "Poder %d%%" % roundi(genome.power() * 100)


# --- Week ---

func show_week() -> void:
	clear_content()
	add_label("Semana %d" % game.week, 28)
	show_save_warnings()
	add_label("Dinheiro: %d   Vagas: %d" % [game.money, game.slots])

	if not last_report.is_empty():
		add_label("O que aconteceu", 22)
		# A report read from the save has floats, not ints.
		var last_week := int(last_report.get("last_week", last_report["week"]))
		if last_week == int(last_report["week"]):
			add_label("A semana %d passou." % last_week)
		else:
			add_label("As semanas %d a %d passaram." % [int(last_report["week"]), last_week])
		for dragon_id: Variant in last_report["births"]:
			add_birth_card(int(dragon_id))
		for dragon_id: Variant in last_report.get("deaths", []):
			add_death_card(int(dragon_id))
		var ranch_eggs: int = last_report.get("ranch_eggs", []).size()
		if ranch_eggs > 0:
			add_label("%d ovo(s) do rancho foram para os ovos guardados." % ranch_eggs)
		add_report_stop(last_report)
		if last_report["shop_refreshed"]:
			add_label("A loja trocou os ovos.")
		if last_report["free_egg"]:
			add_label("Sem dragão, sem ovo e sem dinheiro: você recebeu um ovo grátis.")

	add_label("Pendências", 22)
	for item: Dictionary in game.pending():
		var row := HBoxContainer.new()
		content.add_child(row)
		var label := add_label(item["text"], 16, row)
		if item.get("highlight", false):
			label.add_theme_color_override("font_color", Color.GOLD)
		add_button(item["button"], show_screen.bind(item["screen"]), row)

	if not game.dragons.is_empty():
		add_label("Dragões", 22)
	for dragon in game.dragons:
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("%s (%s) — %s — %s" % [dragon.name, SEX_NAMES[dragon.sex], power_text(dragon.genome),
			"concebe" if not game.conception_of(dragon.id).is_empty() else "descansa"], 16, row)
		add_button("Ficha", show_sheet.bind(dragon.id), row)

	var buttons := HBoxContainer.new()
	content.add_child(buttons)
	add_button("Passar 1 semana", on_advance_week, buttons).grab_focus()
	add_button("Avançar até um aviso", on_advance_until_alert, buttons)

	add_label("Mais", 22)
	var more := HFlowContainer.new()
	content.add_child(more)
	for screen: String in SCREENS:
		add_button(SCREENS[screen], show_screen.bind(screen), more)


## Why "Avançar até um aviso" stopped: the alerts, the limit of weeks or the empty ranch.
func add_report_stop(report: Dictionary) -> void:
	match report.get("stop", ""):
		"alert":
			add_label("Avisos", 20)
			for alert: Dictionary in report["alerts"]:
				add_label(alert["text"]).add_theme_color_override("font_color", Color.GOLD)
		"limit":
			add_label("Nenhum aviso em %d semanas." % int(report["weeks"]))
		"empty_ranch":
			add_label("O rancho ficou sem dragão e sem ovo em incubação.")


func on_advance_week() -> void:
	last_report = game.advance_week()
	# Save before the report shows: if the tab closes now, the report shows on return.
	save_now()
	show_week()


func on_advance_until_alert() -> void:
	last_report = game.advance_until_alert()
	# Save before the report shows, as after 1 week.
	save_now()
	show_week()


# --- Shop and eggs ---

func show_shop() -> void:
	clear_content()
	add_label("Loja", 28)
	add_label("Dinheiro: %d   Próxima troca dos ovos: semana %d" % [game.money, game.shop_refresh_week])
	show_refusal()
	if game.shop.is_empty():
		add_label("A loja está vazia.")
	for i in game.shop.size():
		var egg := game.shop[i]
		add_egg(egg, "Ovo %s — %d" % [SEX_NAMES[egg.sex], egg.price])
		add_button("Comprar", on_buy_egg.bind(i))
	add_button("Voltar", show_week).grab_focus()


func show_eggs() -> void:
	clear_content()
	add_label("Ovos", 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	add_label("Vagas livres: %d" % game.free_slots())
	for egg in game.incubations:
		add_egg(egg, "Em incubação: ovo %s — choca em %d semana(s)" % [SEX_NAMES[egg.sex], egg.weeks_left])
	if game.eggs.is_empty():
		add_label("Você não tem ovos guardados.")
	for egg in game.eggs:
		add_egg(egg, "Ovo %s" % SEX_NAMES[egg.sex])
		var row := HBoxContainer.new()
		content.add_child(row)
		add_button("Incubar", on_start_incubation.bind(egg.id), row).disabled = game.free_slots() <= 0
		add_button("Vender por %d" % game.rules.egg_sale_price(egg.price), on_sell_egg.bind(egg.id), row)
	add_button("Voltar", show_week).grab_focus()


## Shows the refusal of the last command once.
func show_refusal() -> void:
	if refusal != "":
		add_label(refusal).add_theme_color_override("font_color", Color.ORANGE_RED)
		refusal = ""


## An egg with the bonus of each stat and the power of its 2 parents. The genome of the egg and
## the genes of the parents stay hidden (vault/llm/Ovo.md, O que o jogador vê).
func add_egg(egg: Egg, title: String) -> void:
	add_label(title, 20)
	for parent: Genome in [egg.father, egg.mother]:
		var role := "Pai" if parent == egg.father else "Mãe"
		add_label("%s: %s — %s" % [role, power_text(parent), bonus_text(parent)])
		add_label("      %s" % resistance_text(parent))


func on_buy_egg(shop_index: int) -> void:
	refusal = game.buy_egg(shop_index)
	if refusal == "":
		save_now()
	show_shop()


func on_sell_egg(egg_id: int) -> void:
	refusal = game.sell_egg(egg_id)
	if refusal == "":
		save_now()
	show_eggs()


func on_start_incubation(egg_id: int) -> void:
	refusal = game.start_incubation(egg_id)
	if refusal == "":
		save_now()
	show_eggs()


# --- Birth and dragon sheet (vault/Fluxo de telas.md, Nascimento and Ficha) ---

## Big birth card: name, sex, genome and initial stats. The genome shows now for the first time.
func add_birth_card(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		return
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	add_label("Nasceu %s! (%s)" % [dragon.name, SEX_NAMES[dragon.sex]], 24, box)
	var name_row := HBoxContainer.new()
	box.add_child(name_row)
	var field := LineEdit.new()
	field.text = dragon.name
	field.custom_minimum_size.x = 160
	name_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename(dragon.id, field.text, show_week), name_row)
	add_label("Genoma: %s — %s" % [genome_display(dragon.genome), power_text(dragon.genome)], 16, box)
	var stats := PackedStringArray()
	for stat in STAT_NAMES.size():
		stats.append("%s %d" % [STAT_NAMES[stat], dragon.stats[stat]])
	add_label("  ".join(stats), 16, box)


## Big death card: the memorial record of the dragon (vault/Fluxo de telas.md, O que aconteceu).
func add_death_card(dragon_id: int) -> void:
	var record := game.memorial_of(dragon_id)
	if record.is_empty():
		return
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	add_label("%s morreu na semana %d de vida." % [record["name"], game.rules.life_weeks], 24, box)
	add_memorial_record(record, box)


## Final stats, wins and titles of a dead dragon.
func add_memorial_record(record: Dictionary, parent: Node) -> void:
	var stats := PackedStringArray()
	for stat in STAT_NAMES.size():
		stats.append("%s %d" % [STAT_NAMES[stat], int(record["stats"][stat])])
	add_label("  ".join(stats), 16, parent)
	add_label("Vitórias %d — títulos %d" % [int(record["wins"]), int(record["titles"])], 16, parent)


## The dead dragons, the oldest first. A sold dragon does not enter (vault/llm/Progressão.md, Venda).
func show_memorial() -> void:
	clear_content()
	add_label(SCREENS["memorial"], 28)
	if game.memorial.is_empty():
		add_label("Nenhum dragão morreu ainda.")
	for record: Dictionary in game.memorial:
		add_label(record["name"], 20)
		add_memorial_record(record, content)
	add_button("Voltar", show_week).grab_focus()


## The genes with a space between them, or a text for an empty genome.
func genome_display(genome: Genome) -> String:
	var text := genome.to_text()
	if text == "":
		return "nenhum gene"
	var genes := PackedStringArray()
	for i in range(0, text.length(), 2):
		genes.append(text.substr(i, 2))
	return " ".join(genes)


func show_sheet(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		show_week()
		return
	clear_content()
	add_label(dragon.name, 28)
	add_label("%s — %s, semana %d de vida — nível %s — vitórias %d — títulos %d" % [SEX_NAMES[dragon.sex],
		game.rules.phase_names[game.rules.phase_of(dragon.age)], dragon.age, game.rules.tournament_levels[dragon.level].name,
		dragon.wins, dragon.titles])
	add_label("Rotina: descansar (o treino volta numa versão futura).")
	var breeding := breeding_state_text(dragon)
	if breeding != "":
		add_label(breeding)
	show_refusal()

	add_label("Genoma", 22)
	add_label("%s — %s" % [genome_display(dragon.genome), power_text(dragon.genome)])

	add_label("Stats", 22)
	add_label("Vitalidade %d (média dos 6 stats × fator de idade %d%%)" % [roundi(dragon.vitality()),
		roundi(FightRules.age_factor(dragon.age) * 100)])
	for stat in STAT_NAMES.size():
		add_label("%s %d — Bônus %d%%" % [STAT_NAMES[stat], dragon.stats[stat], roundi(dragon.bonus(stat) * 100)])
	add_label("Resistências", 22)
	add_label(resistance_text(dragon.genome))

	var name_row := HBoxContainer.new()
	content.add_child(name_row)
	var field := LineEdit.new()
	field.text = dragon.name
	field.custom_minimum_size.x = 160
	name_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename(dragon_id, field.text, show_sheet.bind(dragon_id)), name_row)
	add_button("Vender por %d" % game.dragon_sale_price(dragon), on_sell_dragon.bind(dragon_id, show_sheet.bind(dragon_id)))
	add_button("Voltar", show_week).grab_focus()


## Renames, then redraws the screen that sent the command (with the refusal, if any).
func on_rename(dragon_id: int, new_name: String, then: Callable) -> void:
	refusal = game.rename(dragon_id, new_name)
	if refusal == "":
		save_now()
	then.call()
	show_refusal()


# --- Breeding (vault/llm/Procriação.md) ---

## The gestation or the recovery of a mother, or "".
func breeding_state_text(dragon: Dragon) -> String:
	if dragon.gestation_week > 0:
		return "Grávida: semana %d de %d da gestação." % [dragon.gestation_week, game.rules.gestation_weeks]
	if dragon.recovery_weeks > 0:
		return "Recuperação: faltam %d semana(s)." % dragon.recovery_weeks
	return ""


## Choose a pair, see the full genomes of the 2 parents and conceive in this week. The screen
## shows nothing about the child (vault/llm/Procriação.md, O que o jogador vê).
func show_breeding() -> void:
	clear_content()
	add_label(SCREENS["breeding"], 28)
	add_label("A concepção usa a ação desta semana dos 2 pais e não tem custo. O ovo vem depois de %d semanas."
		% game.rules.gestation_weeks).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	show_refusal()
	for pair: Array in game.conceptions:
		add_label("Concepção marcada nesta semana: %s e %s." % [game.dragon_of(pair[0]).name,
			game.dragon_of(pair[1]).name]).add_theme_color_override("font_color", Color.GOLD)
	var father := add_parent_choice("Pai", Dragon.Sex.MALE, breeding_father_id)
	var mother := add_parent_choice("Mãe", Dragon.Sex.FEMALE, breeding_mother_id)
	breeding_father_id = father.id if father != null else 0
	breeding_mother_id = mother.id if mother != null else 0
	if father != null and mother != null:
		var block := game.breeding_block(father.id, mother.id)
		if block == "":
			add_button("Conceber nesta semana", on_conceive.bind(father.id, mother.id))
		else:
			add_label(block).add_theme_color_override("font_color", Color.ORANGE)
	add_button("Voltar", show_week).grab_focus()


## A list of the living dragons of one sex and the full data of the chosen one. Returns the
## chosen dragon, or null when there is none of that sex.
func add_parent_choice(role: String, sex: Dragon.Sex, chosen_id: int) -> Dragon:
	add_label(role, 22)
	var options := game.dragons.filter(func(dragon: Dragon) -> bool: return dragon.sex == sex)
	if options.is_empty():
		add_label("Nenhum dragão %s no rancho." % SEX_NAMES[sex].to_lower())
		return null
	var picker := OptionButton.new()
	content.add_child(picker)
	var chosen: Dragon = options[0]
	for i in options.size():
		var dragon: Dragon = options[i]
		picker.add_item("%s — semana %d de vida" % [dragon.name, dragon.age], dragon.id)
		if dragon.id == chosen_id:
			chosen = dragon
			picker.select(i)
	picker.item_selected.connect(func(index: int) -> void:
		if sex == Dragon.Sex.MALE:
			breeding_father_id = picker.get_item_id(index)
		else:
			breeding_mother_id = picker.get_item_id(index)
		show_breeding())
	add_label("Genoma: %s — %s" % [genome_display(chosen.genome), power_text(chosen.genome)])
	add_label(bonus_text(chosen.genome))
	add_label(resistance_text(chosen.genome))
	var state := breeding_state_text(chosen)
	if state != "":
		add_label(state)
	return chosen


func on_conceive(father_id: int, mother_id: int) -> void:
	refusal = game.conceive(father_id, mother_id)
	if refusal == "":
		save_now()
	show_breeding()


# --- Save (vault/llm/Save.md) ---

func start_new_game() -> void:
	# The game seed is rolled with no choice by the player.
	game = Game.new(load(RULES_PATH) as GameRules, randi())
	last_report = {}
	save_now()
	show_week()


func load_save(data: Dictionary) -> void:
	game = Game.from_dict(data["game"], load(RULES_PATH) as GameRules)
	last_report = data["report"]


## Call after each week and each immediate action. There is no save button.
func save_now() -> void:
	var error := store.write(SaveFormat.make(game, last_report))
	if error != OK:
		notice = "O jogo não conseguiu salvar (erro %d)." % error


func show_save_warnings() -> void:
	if not OS.is_userfs_persistent():
		add_warning("Atenção: este navegador pode não guardar o save (ex.: aba anônima). Use Exportar na tela Jogo.")
	if notice != "":
		add_warning(notice)
		notice = ""


func add_warning(text: String) -> void:
	var label := add_label(text)
	label.add_theme_color_override("font_color", Color.ORANGE)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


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
	add_button("Novo jogo", on_new_game)


func show_game_screen() -> void:
	clear_content()
	add_label(SCREENS["game"], 28)
	show_save_warnings()
	add_label("O jogo salva sozinho depois de cada semana e de cada ação.")
	add_button("Novo jogo", on_new_game)
	add_button("Exportar save", on_export)

	add_label("Importar", 22)
	if OS.has_feature("web"):
		add_button("Importar arquivo", on_pick_file)
	add_label("Ou cole o texto do save:")
	var paste := TextEdit.new()
	paste.custom_minimum_size = Vector2(0, 120)
	content.add_child(paste)
	add_button("Importar texto", func() -> void: on_import_text(paste.text))
	add_button("Voltar", show_week).grab_focus()


func on_new_game() -> void:
	confirm("Novo jogo apaga o save atual. A partida atual não volta. Continuar?", start_new_game)


func on_export() -> void:
	# With no game open (blocked save), export the file as it is, without change.
	var text := store.raw_text() if game == null \
		else JSON.stringify(SaveFormat.make(game, last_report), "\t")
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(), EXPORT_FILE_NAME, "application/json")
	else:
		DisplayServer.clipboard_set(text)
		notice = "O texto do save foi copiado para a área de transferência."
		if game == null:
			show_blocked(blocked_reason)
		else:
			show_game_screen()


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
		show_game_screen()
		return
	var data: Dictionary = result["data"]
	confirm("Importar substitui o save atual pelo save da semana %d. Continuar?" % int(data["game"]["week"]),
		func() -> void:
			load_save(data)
			save_now()
			notice = "Save importado."
			show_week())


func confirm(text: String, on_confirmed: Callable) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "Confirmação"
	dialog.dialog_text = text
	dialog.dialog_autowrap = true
	dialog.ok_button_text = "Sim"
	dialog.cancel_button_text = "Cancelar"
	dialog.confirmed.connect(on_confirmed)
	dialog.visibility_changed.connect(func() -> void:
		if not dialog.visible:
			dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered(Vector2i(480, 0))


# --- Slots and sale ---

## Buy the next slot, and sell dragons to free a slot (vault/llm/Progressão.md, Rancho and Venda).
func show_slots() -> void:
	clear_content()
	add_label(SCREENS["slots"], 28)
	add_label("Dinheiro: %d   Vagas: %d (livres: %d)" % [game.money, game.slots, game.free_slots()])
	show_refusal()
	var price := game.next_slot_price()
	if price == -1:
		add_label("O rancho já tem o máximo de vagas.")
	else:
		add_button("Comprar a %dª vaga por %d" % [game.slots + 1, price], on_buy_slot)
	add_label("Dragões", 22)
	if game.dragons.is_empty():
		add_label("Você não tem dragões.")
	for dragon in game.dragons:
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("%s — %s, nível %s" % [dragon.name, game.rules.phase_names[game.rules.phase_of(dragon.age)],
			game.rules.tournament_levels[dragon.level].name], 16, row)
		add_button("Vender por %d" % game.dragon_sale_price(dragon), on_sell_dragon.bind(dragon.id, show_slots), row)
	add_button("Voltar", show_week).grab_focus()


func on_buy_slot() -> void:
	refusal = game.buy_slot()
	if refusal == "":
		save_now()
	show_slots()


## The sale cannot be undone, so it asks first. then redraws the screen that sent it.
func on_sell_dragon(dragon_id: int, then: Callable) -> void:
	var dragon := game.dragon_of(dragon_id)
	var text := "Vender %s por %d? O dragão sai do rancho." % [dragon.name, game.dragon_sale_price(dragon)]
	if game.sale_warning(dragon_id) != "":
		text += " " + game.sale_warning(dragon_id)
	confirm(text,
		func() -> void:
			refusal = game.sell_dragon(dragon_id)
			if refusal == "":
				save_now()
			then.call())


func show_screen(screen: String) -> void:
	match screen:
		"shop":
			show_shop()
		"eggs":
			show_eggs()
		"slots":
			show_slots()
		"breeding":
			show_breeding()
		"memorial":
			show_memorial()
		"game":
			show_game_screen()
