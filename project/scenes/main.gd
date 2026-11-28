## Prototype screens, version 3: the Week screen and the "Mais" menu (vault/Fluxo de telas.md).
## The UI is built in code because it is temporary. It has no game rules.
extends Control

const RULES_PATH := "res://data/rules.tres"
## Screen ID → title. Some screens are empty for now.
const SCREENS := {
	"shop": "Loja",
	"eggs": "Ovos",
	"incubation": "Incubação",
	"calendar": "Calendário",
	"breeding": "Procriação",
	"words": "Caderno de palavras",
	"slots": "Vagas e venda",
	"memorial": "Memorial",
	"game": "Jogo",
}
const STAT_SHORT_NAMES: Array[String] = ["Vid", "For", "Int", "Pre", "Vel", "Def"]
const STAT_NAMES: Array[String] = ["Vida", "Força", "Inteligência", "Precisão", "Velocidade", "Defesa"]
const PHASE_NAMES: Array[String] = ["Jovem", "Auge", "Velho"]
const ATTRIBUTE_NAMES: Array[String] = ["Fadiga", "Estresse"]
const DAMAGE_TYPE_NAMES: Array[String] = ["cortante", "perfurante", "impactante"]
const SEX_NAMES := {Monster.Sex.MALE: "Macho", Monster.Sex.FEMALE: "Fêmea"}
## Screens that the "Mais" menu does not show (vault/Fluxo de telas.md).
const NOT_IN_MENU: Array[String] = ["incubation"]
const MUSIC_NAMES: Array[String] = ["Ninar", "Marcha", "Tambores", "Harpa"]
const TEMPERATURE_NAMES: Array[String] = ["Muito frio", "Frio", "Morno", "Quente", "Muito quente"]
const HUMIDITY_NAMES: Array[String] = ["Muito seco", "Seco", "Médio", "Úmido", "Muito úmido"]
const ASPECT_ORIGINS: Array[String] = ["incubação", "mãe", "pai"]
const STRATEGY_NAMES: Array[String] = ["Equilibrada", "Ataque", "Guarda"]
const UNDEFINED_COLOR := Color.GRAY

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
		# The big cards come first, also after many weeks (vault/Fluxo de telas.md).
		for monster_id: Variant in last_report["births"]:
			add_birth_card(int(monster_id))
		for result: Dictionary in last_report.get("tournaments", []):
			add_tournament_card(result)
		for record: Dictionary in last_report.get("deaths", []):
			add_death_card(record)
		add_report_stop(last_report)
		if last_report["shop_refreshed"]:
			add_label("A loja trocou os ovos.")
		if last_report["free_egg"]:
			add_label("Sem monstro, sem ovo e sem dinheiro: você recebeu um ovo grátis.")
		for egg_id: Variant in last_report.get("gestation_eggs", []):
			add_label("Um ovo saiu da gestação e está nos ovos guardados (ovo %d)." % int(egg_id), 20) \
				.add_theme_color_override("font_color", Color.GOLD)
		for conception: Dictionary in last_report.get("conceptions", []):
			add_label("%s e %s conceberam. A gestação dura %d semanas." % [monster_name(int(conception["mother"])),
				monster_name(int(conception["father"])), game.rules.gestation_weeks])
		for monster_id: Variant in last_report.get("recoveries", []):
			add_label("%s pode procriar de novo." % monster_name(int(monster_id)))
		for change: Dictionary in last_report.get("phase_changes", []):
			var changed := game.monster_of(int(change["monster"]))
			if changed:
				add_label("%s entrou na fase %s." % [changed.name, PHASE_NAMES[int(change["phase"])]])
		for monster_id: Variant in last_report.get("life_warnings", []):
			var warned := game.monster_of(int(monster_id))
			if warned:
				add_label("%s tem só %d semanas de vida." % [warned.name, game.rules.life_warning_weeks]) \
					.add_theme_color_override("font_color", Color.GOLD)
		add_report_actions(last_report.get("actions", []))

	add_label("Pendências", 22)
	for item: Dictionary in game.pending():
		var row := HBoxContainer.new()
		content.add_child(row)
		var label := add_label(item["text"], 16, row)
		if item.get("highlight", false):
			label.add_theme_color_override("font_color", Color.GOLD)
		add_button(item["button"], open_pending.bind(item), row)

	if not game.monsters.is_empty():
		add_label("Monstros", 22)
	for monster in game.monsters:
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("%s (%s) — fadiga %d, estresse %d — próxima semana: %s" % [monster.name, monster.breed.name,
			monster.fatigue, monster.stress, action_name(game.next_action(monster))], 16, row)
		add_button("Ficha", show_sheet.bind(monster.id), row)

	var buttons := HBoxContainer.new()
	content.add_child(buttons)
	add_button("Passar 1 semana", on_advance_week, buttons).grab_focus()
	add_button("Avançar até um aviso", on_advance_until_alert, buttons)

	add_label("Mais", 22)
	var more := HFlowContainer.new()
	content.add_child(more)
	for screen: String in SCREENS:
		if not screen in NOT_IN_MENU:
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
			add_label("O rancho ficou sem monstro e sem ovo em incubação.")


## Opens the screen of a pending item. The routine items open the sheet of the monster, and the
## tournament items open the entry of the edition.
func open_pending(item: Dictionary) -> void:
	if item["screen"] == "sheet":
		show_sheet(item["monster"])
	elif item["screen"] == "entry":
		show_entry(item["week"], item["level"], item["monster"])
	else:
		show_screen(item["screen"])


## The common actions ("Força +12") in a closed section the player can open (vault/Fluxo de telas.md).
func add_report_actions(actions: Array) -> void:
	if actions.is_empty():
		return
	var lines := VBoxContainer.new()
	lines.visible = false
	var toggle := Button.new()
	toggle.text = "Ações da semana (%d) ▸" % actions.size()
	toggle.pressed.connect(func() -> void:
		lines.visible = not lines.visible
		toggle.text = "Ações da semana (%d) %s" % [actions.size(), "▾" if lines.visible else "▸"])
	content.add_child(toggle)
	content.add_child(lines)
	for entry: Dictionary in actions:
		# A report read from the save has floats, not ints.
		var monster := game.monster_of(int(entry["monster"]))
		var monster_name := monster.name if monster else memorial_name(int(entry["monster"]))
		var action := int(entry["action"])
		var text := "descansou" if action == Routine.REST \
			else "lutou no torneio" if action == Game.TOURNAMENT \
			else "concebeu" if action == Game.CONCEPTION \
			else "%s +%d" % [STAT_NAMES[action], int(entry["gain"])]
		add_label("%s: %s" % [monster_name, text], 16, lines)


## The name of a monster that is not in the ranch: a dead one is in the memorial.
func memorial_name(monster_id: int) -> String:
	for record in game.memorial:
		if record["id"] == monster_id:
			return record["name"]
	return "Monstro %d" % monster_id


## The name of a monster in the ranch or in the memorial.
func monster_name(monster_id: int) -> String:
	var monster := game.monster_of(monster_id)
	return monster.name if monster else memorial_name(monster_id)


func action_name(action: int) -> String:
	if action == Game.TOURNAMENT:
		return "Torneio"
	if action == Game.CONCEPTION:
		return "Concepção"
	return "Descansar" if action == Routine.REST else STAT_NAMES[action]


## Big tournament card: the final table and the log of each fight of the player's monster,
## with the 2 kinds of disobedience (vault/Fluxo de telas.md, vault/Batalha.md).
## A report read from the save has floats, not ints.
func add_tournament_card(result: Dictionary) -> void:
	var monster := game.monster_of(int(result["monster"]))
	var monster_name := monster.name if monster else "Monstro %d" % int(result["monster"])
	var level: TournamentLevel = game.rules.tournament_levels[int(result["level"])]
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	var place := int(result["place"])
	add_label("%s — %s: %dº lugar" % [level.name, monster_name, place + 1], 24, box)
	add_label("Estratégia %s, obediência %d" % [STRATEGY_NAMES[int(result["strategy"])], int(result["obedience"])], 16, box)
	var prize_text := "Prêmio: %d" % int(result["prize"]) if int(result["prize"]) > 0 else "Sem prêmio."
	if int(result["egg"]) > 0:
		prize_text += " e um ovo de %s (nos ovos guardados)" % game.rules.breed_by_id(result["breed"]).name
	add_label(prize_text, 16, box)
	if result["level_up"]:
		add_label("%s subiu para o %s!" % [monster_name, game.rules.tournament_levels[int(result["level"]) + 1].name], 16, box) \
			.add_theme_color_override("font_color", Color.GOLD)
	add_label("Tabela", 20, box)
	for i in result["table"].size():
		var row: Dictionary = result["table"][i]
		var who := monster_name if int(row["fighter"]) == 0 \
			else "Oponente %d (%s)" % [int(row["fighter"]), game.rules.breed_by_id(row["breed"]).name]
		add_label("%dº %s — pontos: %d — soma da Vida restante: %d%%" % [i + 1, who, int(row["points"]), roundi(row["life"])], 16, box)
	for fight: Dictionary in result["fights"]:
		add_fight_log(fight, monster_name, game.rules.breed_by_id(result["breed"]), box)


## The log of 1 fight in a closed section the player can open.
func add_fight_log(fight: Dictionary, monster_name: String, monster_breed: Breed, parent: Node) -> void:
	var opponent := "Oponente %d (%s)" % [int(fight["opponent"]), game.rules.breed_by_id(fight["breed"]).name]
	var lines := VBoxContainer.new()
	lines.visible = false
	var toggle := Button.new()
	toggle.text = "Luta contra %s: %s ▸" % [opponent, "vitória" if fight["won"] else "derrota"]
	toggle.pressed.connect(func() -> void: lines.visible = not lines.visible)
	parent.add_child(toggle)
	parent.add_child(lines)
	var names: Array[String] = [monster_name, opponent]
	var breeds: Array[Breed] = [monster_breed, game.rules.breed_by_id(fight["breed"])]
	for event: Dictionary in fight["events"]:
		var actor := int(event["actor"])
		var text := ""
		match event["kind"]:
			"ignore_strategy":
				text = "%s ignora a estratégia." % names[actor]
			"skip":
				text = "%s ignora a ordem e não faz nada." % names[actor]
			"miss":
				text = "%s usa %s e erra." % [names[actor], breeds[actor].skills[int(event["skill"])].name]
			"hit":
				text = "%s usa %s: %d de dano." % [names[actor], breeds[actor].skills[int(event["skill"])].name, int(event["damage"])]
		add_label(text, 14, lines)
	add_label("Vida restante: %d%% x %d%%" % [roundi(fight["life_percent"][0]), roundi(fight["life_percent"][1])], 14, lines)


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
		add_egg(egg, "%s %s — %d" % [egg.breed.name, SEX_NAMES[egg.sex], egg.price])
		add_button("Comprar", on_buy_egg.bind(i))
	add_button("Voltar", show_week).grab_focus()


func show_eggs() -> void:
	clear_content()
	add_label("Ovos", 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	add_label("Vagas livres: %d" % game.free_slots())
	for incubation in game.incubations:
		var egg := incubation.egg
		add_egg(egg, "Em incubação: %s %s — semana %d de %d" % [egg.breed.name, SEX_NAMES[egg.sex],
			incubation.weeks_done + 1, game.rules.incubation_weeks])
		add_button("Ajustar", show_incubation)
	if game.eggs.is_empty():
		add_label("Você não tem ovos guardados.")
	for egg in game.eggs:
		add_egg(egg, "%s %s" % [egg.breed.name, SEX_NAMES[egg.sex]])
		var row := HBoxContainer.new()
		content.add_child(row)
		add_button("Incubar", show_cast_word.bind(egg.id), row).disabled = game.free_slots() <= 0
		add_button("Vender por %d" % game.rules.egg_sale_price(egg.price), on_sell_egg.bind(egg.id), row)
	add_button("Voltar", show_week).grab_focus()


## Shows the refusal of the last command once.
func show_refusal() -> void:
	if refusal != "":
		add_label(refusal).add_theme_color_override("font_color", Color.ORANGE_RED)
		refusal = ""


## An egg with the growth rate letters and the aspects of both parents.
func add_egg(egg: Egg, title: String) -> void:
	add_label(title, 20)
	for parent: Monster in [egg.father, egg.mother]:
		var row := HBoxContainer.new()
		content.add_child(row)
		var letters := PackedStringArray()
		for i in Monster.STAT_COUNT:
			letters.append("%s %s" % [STAT_SHORT_NAMES[i], Monster.grade(parent.growth_rates[i])])
		var role := "Pai" if parent == egg.father else "Mãe"
		add_label("%s: %s  |" % [role, "  ".join(letters)], 16, row)
		for aspect in parent.aspects:
			add_label(aspect.name, 16, row).add_theme_color_override("font_color", aspect.color)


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


# --- Incubation and birth ---

## First step of the incubation: cast the word (vault/Fluxo de telas.md, Incubação).
## A word in the notebook shows its effect; another word shows Estudar and "Lançar sem estudar".
func show_cast_word(egg_id: int, word := "") -> void:
	clear_content()
	add_label("Lançar a palavra", 28)
	add_label("Digite uma palavra de %d a %d letras. Ela não muda depois." % [WordEffect.MIN_LETTERS, WordEffect.MAX_LETTERS])
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	var field := LineEdit.new()
	field.placeholder_text = "palavra"
	field.max_length = WordEffect.MAX_LETTERS
	field.text = word
	content.add_child(field)
	var preview := VBoxContainer.new()
	content.add_child(preview)
	field.text_changed.connect(func(text: String) -> void: show_word_preview(preview, egg_id, text))
	show_word_preview(preview, egg_id, word)
	add_button("Voltar", show_eggs)
	field.grab_focus()
	field.caret_column = word.length()


func show_word_preview(box: VBoxContainer, egg_id: int, word: String) -> void:
	for child in box.get_children():
		child.queue_free()
	var effect := game.notebook_effect(word) if WordEffect.is_valid(word) else null
	if effect != null:
		add_label("Efeito: %s" % word_effect_text(effect), 16, box)
		add_button("Lançar", func() -> void: on_cast_word(egg_id, word), box)
		return
	add_label("Efeito desconhecido.", 16, box)
	var row := HBoxContainer.new()
	box.add_child(row)
	add_button("Estudar (%d)" % game.rules.word_study_price,
		func() -> void: on_study_word(word, show_cast_word.bind(egg_id, word)), row) \
		.disabled = game.study_refusal(word) != ""
	add_button("Lançar sem estudar", func() -> void: on_cast_word(egg_id, word), row)


## "força 75%: For +0.15, Int -0.04", with the current strength.
func word_effect_text(effect: WordEffect) -> String:
	return "força %d%%: %s %+.2f, %s %+.2f" % [roundi(effect.strength * 100),
		STAT_SHORT_NAMES[effect.plus_stat], effect.modifier(effect.plus_stat),
		STAT_SHORT_NAMES[effect.minus_stat], effect.modifier(effect.minus_stat)]


func on_study_word(word: String, then: Callable) -> void:
	refusal = game.study_word(word)
	if refusal == "":
		save_now()
	then.call()


func on_cast_word(egg_id: int, word: String) -> void:
	refusal = game.start_incubation(egg_id, word)
	if refusal == "":
		save_now()
		show_incubation()
	else:
		show_cast_word(egg_id)


## 1 adjustment per week and the result of the last week (vault/Personalidade.md).
func show_incubation() -> void:
	clear_content()
	add_label("Incubação", 28)
	show_refusal()
	if game.incubations.is_empty():
		add_label("Nenhum ovo em incubação.")
	for incubation in game.incubations:
		var egg := incubation.egg
		add_label("%s %s — semana %d de %d — palavra \"%s\"" % [egg.breed.name, SEX_NAMES[egg.sex],
			incubation.weeks_done + 1, game.rules.incubation_weeks, incubation.word], 20)
		if incubation.weeks_done == 0:
			add_label("Resultado da semana passada: nenhum ainda.")
		else:
			var aspect := game.rules.aspect_by_id(incubation.last_result)
			var result_label := add_label("Resultado da semana passada: %s" % (aspect.name if aspect else "Indefinido"))
			result_label.add_theme_color_override("font_color", aspect.color if aspect else UNDEFINED_COLOR)
		if incubation.weeks_done == game.rules.incubation_weeks - 1:
			add_label("Última semana: estes valores decidem o aspecto.").add_theme_color_override("font_color", Color.GOLD)
		var row := HBoxContainer.new()
		content.add_child(row)
		var music := add_options(MUSIC_NAMES, incubation.music, row)
		var temperature := add_options(TEMPERATURE_NAMES, incubation.temperature, row)
		var humidity := add_options(HUMIDITY_NAMES, incubation.humidity, row)
		if incubation.adjusted:
			add_label("Ajuste feito nesta semana.")
		else:
			add_button("Ajustar", func() -> void:
				on_adjust(egg.id, music.selected, temperature.selected, humidity.selected))
	add_button("Voltar", show_week).grab_focus()


func add_options(names: Array[String], selected: int, parent: Node) -> OptionButton:
	var options := OptionButton.new()
	for option_name in names:
		options.add_item(option_name)
	options.selected = selected
	parent.add_child(options)
	return options


func on_adjust(egg_id: int, music: int, temperature: int, humidity: int) -> void:
	refusal = game.adjust_incubation(egg_id, music, temperature, humidity)
	if refusal == "":
		save_now()
	show_incubation()


## Big birth card: word effect, 3 aspects with origin, stats and rates (vault/Fluxo de telas.md, Nascimento).
func add_birth_card(monster_id: int) -> void:
	var index := game.monsters.find_custom(func(monster: Monster) -> bool: return monster.id == monster_id)
	if index == -1:
		return
	var monster := game.monsters[index]
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	add_label("Nasceu %s! (%s %s)" % [monster.name, monster.breed.name, SEX_NAMES[monster.sex]], 24, box)
	var name_row := HBoxContainer.new()
	box.add_child(name_row)
	var field := LineEdit.new()
	field.text = monster.name
	field.custom_minimum_size.x = 160
	name_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename(monster.id, field.text), name_row)
	var effect := game.word_effect_of(monster)
	add_label("Palavra \"%s\" (força %d%%): %s %+.2f, %s %+.2f" % [monster.word, roundi(monster.word_strength * 100),
		STAT_SHORT_NAMES[effect.plus_stat], effect.modifier(effect.plus_stat),
		STAT_SHORT_NAMES[effect.minus_stat], effect.modifier(effect.minus_stat)], 16, box)
	var aspects_row := HBoxContainer.new()
	box.add_child(aspects_row)
	add_label("Aspectos:", 16, aspects_row)
	for i in monster.aspects.size():
		var aspect := monster.aspects[i]
		add_label("%s (%s)" % [aspect.name, ASPECT_ORIGINS[i]], 16, aspects_row) \
			.add_theme_color_override("font_color", aspect.color)
	var stats := PackedStringArray()
	for i in Monster.STAT_COUNT:
		stats.append("%s %d %s (%.2f)" % [STAT_SHORT_NAMES[i], monster.stats[i],
			Monster.grade(monster.growth_rates[i]), monster.growth_rates[i]])
	add_label("  ".join(stats), 16, box)


## Big death card (vault/Fluxo de telas.md, Tela da Semana). The monster is gone, so the card
## uses the memorial record. A record read from the save has floats, not ints.
func add_death_card(record: Dictionary) -> void:
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	add_label("%s morreu." % record["name"], 24, box)
	add_memorial_lines(record, box)


## Breed, final stats, wins and titles of a memorial record.
func add_memorial_lines(record: Dictionary, parent: Node) -> void:
	var breed := game.rules.breed_by_id(record["breed"])
	add_label("%s — vitórias %d, títulos %d" % [breed.name if breed else record["breed"],
		int(record["wins"]), int(record["titles"])], 16, parent)
	var stats := PackedStringArray()
	for i in Monster.STAT_COUNT:
		stats.append("%s %d" % [STAT_SHORT_NAMES[i], int(record["stats"][i])])
	add_label("  ".join(stats), 16, parent)


func on_rename(monster_id: int, new_name: String) -> void:
	refusal = game.rename(monster_id, new_name)
	if refusal == "":
		save_now()
	show_week()
	show_refusal()

# --- Monster sheet and routine (vault/Fluxo de telas.md, Ficha do monstro) ---

## The routine the player edits on the sheet. It goes to the game only with "Salvar rotina".
var draft_steps: Array[int] = []
var draft_rules: Array[Dictionary] = []


## Opens the sheet with a draft equal to the current routine.
func show_sheet(monster_id: int) -> void:
	var monster := game.monster_of(monster_id)
	if monster == null:
		show_week()
		return
	draft_steps = monster.routine.steps.duplicate()
	draft_rules = monster.routine.rules.duplicate(true)
	draw_sheet(monster_id)


func draw_sheet(monster_id: int) -> void:
	var monster := game.monster_of(monster_id)
	clear_content()
	add_label(monster.name, 28)
	add_label("%s %s — %s, semana %d de %d de vida — fadiga %d — estresse %d" % [monster.breed.name,
		SEX_NAMES[monster.sex], PHASE_NAMES[game.rules.phase_of(monster.age)], monster.age,
		game.rules.lifespan_weeks, monster.fatigue, monster.stress])
	add_label("Nível %s — vitórias %d — títulos %d" % [game.rules.tournament_levels[monster.level].name,
		monster.wins, monster.titles])
	if monster.gestation_left > 0:
		add_label("Grávida: semana %d de %d da gestação" % [game.rules.gestation_weeks - monster.gestation_left + 1,
			game.rules.gestation_weeks])
	elif monster.recovery_left > 0:
		add_label("Em recuperação depois do ovo: pode procriar em %d semana(s)" % monster.recovery_left)
	add_obedience(monster)
	show_refusal()

	add_label("Próximas %d semanas" % Game.GRID_WEEKS, 22)
	var grid := GridContainer.new()
	grid.columns = 6
	content.add_child(grid)
	for entry in game.monster_grid(monster_id, draft_steps):
		var action := action_name(entry["routine"])
		if entry["tournament"] != -1:
			action = "Torneio %s" % game.rules.tournament_levels[entry["tournament"]].name
		elif entry["conception"]:
			action = "Concepção"
		var text := "S%d: %s" % [entry["week"], action]
		if entry["gestation"] > 0:
			text += " (gestação %d/%d)" % [entry["gestation"], game.rules.gestation_weeks]
		if entry["phase_change"] != -1:
			text += " (%s)" % PHASE_NAMES[entry["phase_change"]]
		if entry["death"]:
			text += " (morte)"
		add_label(text, 16, grid)
	add_label("A grade mostra o plano da lista. As regras podem mudar a ação na semana.")

	add_routine_editor(monster_id)

	add_label("Stats", 22)
	var effect := game.word_effect_of(monster)
	for i in Monster.STAT_COUNT:
		var word_mark := ""
		if i == effect.plus_stat:
			word_mark = "  (palavra: +)"
		elif i == effect.minus_stat:
			word_mark = "  (palavra: −)"
		add_label("%s %d  %s%s" % [STAT_NAMES[i], monster.stats[i], Monster.grade(monster.growth_rates[i]), word_mark])

	add_label("Aspectos", 22)
	for i in monster.aspects.size():
		var aspect := monster.aspects[i]
		add_label("%s (%s): %s; custo: %s" % [aspect.name, ASPECT_ORIGINS[i], aspect.benefit, aspect.cost]) \
			.add_theme_color_override("font_color", aspect.color)

	add_label("Habilidades", 22)
	for index in monster.breed.skills.size():
		var skill := monster.breed.skills[index]
		var text := "%s — %s, %s" % [skill.name, DAMAGE_TYPE_NAMES[skill.damage_type], STAT_NAMES[skill.scale_stat]]
		if not index in monster.unlocked_skills:
			text += " — bloqueada: precisa de %s %d" % [STAT_NAMES[skill.scale_stat], skill.unlock_min]
		add_label(text)

	var name_row := HBoxContainer.new()
	content.add_child(name_row)
	var field := LineEdit.new()
	field.text = monster.name
	field.custom_minimum_size.x = 160
	name_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename_in_sheet(monster_id, field.text), name_row)
	add_button("Vender por %d" % game.monster_sale_price(monster), on_sell_monster.bind(monster_id, redraw_sheet.bind(monster_id)))
	add_button("Voltar", show_week).grab_focus()


## "Obediência 32: Base 40, Inteligência +4, estresse −12", and a warning when the monster can skip
## its action (vault/Atributos de estado.md, Obediência).
func add_obedience(monster: Monster, parent: Node = content) -> void:
	var parts := PackedStringArray()
	for part: Dictionary in game.obedience_parts(monster):
		parts.append("%s %+d" % [part["text"], roundi(part["value"])] if part["text"] != "Base" \
			else "Base %d" % roundi(part["value"]))
	var value := game.obedience(monster)
	add_label("Obediência %d: %s" % [value, ", ".join(parts)], 16, parent)
	if game.may_skip_orders(monster):
		add_label("Abaixo de %d: o monstro pode ignorar a ordem e não fazer nada durante a luta."
			% game.rules.battle_rules.skip_threshold, 16, parent) \
			.add_theme_color_override("font_color", Color.ORANGE)


## The list (up to 8 steps) and the rules (up to 3). The game refuses an invalid routine.
func add_routine_editor(monster_id: int) -> void:
	add_label("Rotina", 22)
	add_label("Lista (repete):")
	var action_names: Array[String] = STAT_NAMES.duplicate()
	action_names.append("Descansar")
	for i in draft_steps.size():
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("%d." % (i + 1), 16, row)
		var step := add_options(action_names, action_index(draft_steps[i]), row)
		step.item_selected.connect(func(index: int) -> void:
			draft_steps[i] = index_action(index)
			draw_sheet(monster_id))
		add_button("Tirar", func() -> void:
			draft_steps.remove_at(i)
			draw_sheet(monster_id), row)
	add_button("+ Passo", func() -> void:
		draft_steps.append(Routine.REST)
		draw_sheet(monster_id))

	add_label("Regras (a primeira verdadeira decide):")
	for i in draft_rules.size():
		var rule := draft_rules[i]
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("Se", 16, row)
		var attribute := add_options(ATTRIBUTE_NAMES, rule["attribute"], row)
		attribute.item_selected.connect(func(index: int) -> void: rule["attribute"] = index)
		add_label("for", 16, row)
		var threshold := SpinBox.new()
		threshold.max_value = Routine.MAX_THRESHOLD
		threshold.value = rule["threshold"]
		threshold.value_changed.connect(func(value: float) -> void: rule["threshold"] = int(value))
		row.add_child(threshold)
		add_label("ou mais:", 16, row)
		var action := add_options(action_names, action_index(rule["action"]), row)
		action.item_selected.connect(func(index: int) -> void: rule["action"] = index_action(index))
		add_button("Tirar", func() -> void:
			draft_rules.remove_at(i)
			draw_sheet(monster_id), row)
	add_button("+ Regra", func() -> void:
		draft_rules.append({"attribute": Routine.Attribute.FATIGUE, "threshold": 60, "action": Routine.REST})
		draw_sheet(monster_id))
	add_button("Salvar rotina", func() -> void: on_save_routine(monster_id))


## Option index of an action: the stats first, then rest.
func action_index(action: int) -> int:
	return Monster.STAT_COUNT if action == Routine.REST else action


func index_action(index: int) -> int:
	return Routine.REST if index == Monster.STAT_COUNT else index


func on_save_routine(monster_id: int) -> void:
	refusal = game.set_routine(monster_id, draft_steps, draft_rules)
	if refusal == "":
		save_now()
	draw_sheet(monster_id)


func on_rename_in_sheet(monster_id: int, new_name: String) -> void:
	refusal = game.rename(monster_id, new_name)
	if refusal == "":
		save_now()
	draw_sheet(monster_id)


# --- Word notebook (vault/Palavra.md, Caderno de palavras) ---

func show_words() -> void:
	clear_content()
	add_label(SCREENS["words"], 28)
	add_label("Dinheiro: %d   Estudo: %d" % [game.money, game.rules.word_study_price])
	show_refusal()
	var row := HBoxContainer.new()
	content.add_child(row)
	var field := LineEdit.new()
	field.placeholder_text = "palavra"
	field.max_length = WordEffect.MAX_LETTERS
	field.custom_minimum_size.x = 160
	row.add_child(field)
	var study := add_button("Estudar", func() -> void: on_study_word(field.text, show_words), row)
	study.disabled = true
	field.text_changed.connect(func(text: String) -> void: study.disabled = game.study_refusal(text) != "")
	if game.notebook.is_empty():
		add_label("O caderno está vazio. Use ou estude uma palavra.")
	var words: Array = game.notebook.keys()
	words.sort()
	for word: String in words:
		add_label("\"%s\" — %s — usos: %d" % [word, word_effect_text(game.notebook_effect(word)), game.notebook[word]])
	add_button("Voltar", show_week)
	field.grab_focus()


# --- Calendar and entry (vault/Fluxo de telas.md, vault/Batalha.md) ---

func show_calendar() -> void:
	clear_content()
	add_label(SCREENS["calendar"], 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	for edition: Dictionary in game.calendar:
		var level: TournamentLevel = game.rules.tournament_levels[edition["level"]]
		var row := HBoxContainer.new()
		content.add_child(row)
		var text := "Semana %d — %s — raça predominante %s, terceiro oponente %s — taxa %d — prêmio %d / %d" % [
			edition["week"], level.name, game.rules.breed_by_id(edition["breed"]).name,
			game.rules.breed_by_id(edition["third_breed"]).name, level.entry_fee, level.champion_prize, level.runner_up_prize]
		var entry := game.entry_of(edition["week"], edition["level"])
		if not entry.is_empty():
			text += " — inscrito: %s (%s)" % [game.monster_of(entry["monster"]).name, STRATEGY_NAMES[entry["strategy"]]]
		add_label(text, 16, row)
		add_button("Inscrição" if not entry.is_empty() else "Inscrever",
			show_entry.bind(edition["week"], edition["level"]), row)
	add_button("Voltar", show_week).grab_focus()


## Breed and types of the 3 opponents, stat range, monster, strategy and fee. The stats of each
## opponent stay hidden (vault/Batalha.md, Oponentes). monster_id, when in the ranch, is the
## monster the picker shows first (a pending item gives it).
func show_entry(edition_week: int, level_index: int, monster_id := 0) -> void:
	var edition := game.edition_of(edition_week, level_index)
	if edition.is_empty():
		show_calendar()
		return
	var level: TournamentLevel = game.rules.tournament_levels[level_index]
	clear_content()
	add_label("Inscrição: %s, semana %d" % [level.name, edition_week], 28)
	add_label("Dinheiro: %d   Taxa: %d   Prêmio: campeão %d, vice %d" % [game.money, level.entry_fee,
		level.champion_prize, level.runner_up_prize])
	show_refusal()
	add_label("Oponentes", 22)
	for breed_id: String in [edition["breed"], edition["breed"], edition["third_breed"]]:
		var breed := game.rules.breed_by_id(breed_id)
		add_label("%s — golpes %s e %s; fraco a %s, resiste a %s" % [breed.name, DAMAGE_TYPE_NAMES[breed.primary_type],
			DAMAGE_TYPE_NAMES[breed.secondary_type], DAMAGE_TYPE_NAMES[breed.weakness], DAMAGE_TYPE_NAMES[breed.resistance]])
	var stat_range := game.level_stat_range(level_index)
	add_label("Soma dos stats dos oponentes: %d a %d" % [stat_range[0], stat_range[1]])

	var entry := game.entry_of(edition_week, level_index)
	if not entry.is_empty():
		var entered := game.monster_of(entry["monster"])
		add_label("Inscrito: %s" % entered.name, 22)
		add_obedience(entered)
		var strategy := add_options(STRATEGY_NAMES, entry["strategy"], content)
		add_button("Mudar estratégia", func() -> void:
			on_entry_command(game.set_entry_strategy(edition_week, level_index, strategy.selected as Battle.Strategy),
				edition_week, level_index))
		add_button("Cancelar inscrição (devolve %d)" % entry["fee"], func() -> void:
			on_entry_command(game.cancel_entry(edition_week, level_index), edition_week, level_index))
	elif game.monsters.is_empty():
		add_label("Você não tem monstro para inscrever.")
	else:
		add_label("Monstro", 22)
		var names: Array[String] = []
		for monster in game.monsters:
			names.append("%s (%s)" % [monster.name, game.rules.tournament_levels[monster.level].name])
		var first := maxi(game.monsters.find(game.monster_of(monster_id)), 0)
		var picker := add_options(names, first, content)
		var obedience_box := VBoxContainer.new()
		content.add_child(obedience_box)
		add_obedience(game.monsters[first], obedience_box)
		var strategy := add_options(STRATEGY_NAMES, game.monsters[first].last_strategy, content)
		# The last strategy of the monster is the suggestion (vault/Batalha.md, Estratégia).
		picker.item_selected.connect(func(index: int) -> void:
			strategy.selected = game.monsters[index].last_strategy
			for child in obedience_box.get_children():
				child.queue_free()
			add_obedience(game.monsters[index], obedience_box))
		add_button("Inscrever (taxa %d)" % level.entry_fee, func() -> void:
			on_entry_command(game.enter_tournament(game.monsters[picker.selected].id, edition_week, level_index,
				strategy.selected as Battle.Strategy), edition_week, level_index))
	add_button("Voltar", show_calendar).grab_focus()


func on_entry_command(result: String, edition_week: int, level_index: int) -> void:
	refusal = result
	if refusal == "":
		save_now()
	show_entry(edition_week, level_index)


# --- Breeding (vault/Procriação.md) ---

## The possible pairs, with the letters of the 2 parents side by side and the aspects.
## A blocked pair shows the reason; a free pair has "Conceber nesta semana".
func show_breeding() -> void:
	clear_content()
	add_label(SCREENS["breeding"], 28)
	show_refusal()
	var pairs := game.breeding_pairs()
	if pairs.is_empty():
		add_label("Nenhum par no rancho: o par precisa de 1 macho e 1 fêmea da mesma raça.")
	for pair: Dictionary in pairs:
		var mother := game.monster_of(pair["mother"])
		var father := game.monster_of(pair["father"])
		var card := PanelContainer.new()
		content.add_child(card)
		var box := VBoxContainer.new()
		card.add_child(box)
		add_label("%s (mãe) x %s (pai) — %s" % [mother.name, father.name, mother.breed.name], 20, box)
		var letters := PackedStringArray()
		for i in Monster.STAT_COUNT:
			letters.append("%s %s/%s" % [STAT_SHORT_NAMES[i], Monster.grade(mother.growth_rates[i]),
				Monster.grade(father.growth_rates[i])])
		add_label("Taxas (mãe/pai): " + "  ".join(letters), 16, box)
		for parent: Monster in [mother, father]:
			var row := HBoxContainer.new()
			box.add_child(row)
			add_label("Aspectos de %s:" % parent.name, 16, row)
			for aspect in parent.aspects:
				add_label(aspect.name, 16, row).add_theme_color_override("font_color", aspect.color)
		if pair["marked"]:
			add_label("Concepção marcada nesta semana.", 16, box).add_theme_color_override("font_color", Color.GOLD)
			add_button("Desmarcar", func() -> void:
				on_breeding_command(game.unmark_conception(mother.id, father.id)), box)
		elif pair["blocked"] != "":
			add_label("Bloqueado: " + pair["blocked"], 16, box).add_theme_color_override("font_color", Color.ORANGE)
		else:
			add_button("Conceber nesta semana", func() -> void:
				on_breeding_command(game.mark_conception(mother.id, father.id)), box)
	add_button("Voltar", show_week).grab_focus()


func on_breeding_command(result: String) -> void:
	refusal = result
	if refusal == "":
		save_now()
	show_breeding()


# --- Save (vault/Save.md) ---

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


# --- Memorial ---

## The records of the dead monsters, newest first. A record has no effect on the game.
func show_memorial() -> void:
	clear_content()
	add_label(SCREENS["memorial"], 28)
	if game.memorial.is_empty():
		add_label("Nenhum monstro morreu ainda.")
	for i in range(game.memorial.size() - 1, -1, -1):
		var record := game.memorial[i]
		add_label(record["name"], 22)
		add_memorial_lines(record, content)
	add_button("Voltar", show_week).grab_focus()


# --- Slots and sale ---

## Buy the next slot, and sell monsters to free a slot (vault/Progressão.md, Rancho and Venda).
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
	add_label("Monstros", 22)
	if game.monsters.is_empty():
		add_label("Você não tem monstros.")
	for monster in game.monsters:
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("%s — %s, %s, nível %s" % [monster.name, monster.breed.name, PHASE_NAMES[game.rules.phase_of(monster.age)],
			game.rules.tournament_levels[monster.level].name], 16, row)
		add_button("Vender por %d" % game.monster_sale_price(monster), on_sell_monster.bind(monster.id, show_slots), row)
	add_button("Voltar", show_week).grab_focus()


func on_buy_slot() -> void:
	refusal = game.buy_slot()
	if refusal == "":
		save_now()
	show_slots()


## The sale cannot be undone, so it asks first. then redraws the screen that sent it.
func on_sell_monster(monster_id: int, then: Callable) -> void:
	var monster := game.monster_of(monster_id)
	var text := "Vender %s por %d? O monstro sai do rancho e não entra no memorial." % [monster.name,
		game.monster_sale_price(monster)]
	if game.entries.any(func(entry: Dictionary) -> bool: return entry["monster"] == monster_id):
		text += " As inscrições dele são canceladas, e as taxas voltam."
	var warning := game.sale_warning(monster_id)
	if warning != "":
		text += " Atenção: " + warning
	confirm(text, func() -> void:
		refusal = game.sell_monster(monster_id)
		if refusal == "":
			save_now()
		then.call())


## After a sale from the sheet, the monster is gone and the Week screen opens.
func redraw_sheet(monster_id: int) -> void:
	if game.monster_of(monster_id) == null:
		show_week()
	else:
		draw_sheet(monster_id)


# --- Other screens (empty for now) ---

func show_screen(screen: String) -> void:
	if screen == "shop":
		show_shop()
		return
	if screen == "eggs":
		show_eggs()
		return
	if screen == "incubation":
		show_incubation()
		return
	if screen == "words":
		show_words()
		return
	if screen == "calendar":
		show_calendar()
		return
	if screen == "game":
		show_game_screen()
		return
	if screen == "memorial":
		show_memorial()
		return
	if screen == "breeding":
		show_breeding()
		return
	if screen == "slots":
		show_slots()
		return
	clear_content()
	add_label(SCREENS[screen], 28)
	add_label("Esta tela ainda está vazia.")
	add_button("Voltar", show_week).grab_focus()
