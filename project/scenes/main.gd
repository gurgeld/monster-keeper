## Prototype screens of the redesign with dragons: the Week screen and the "Mais" menu
## (vault/Fluxo de telas.md). The UI is built in code because it is temporary. It has no game rules.
extends Control

const RULES_PATH := "res://data/rules.tres"
## Screen ID → title, in the order of the "Mais" menu.
const SCREENS := {
	"championship": "Campeonato",
	"imperial": "Torneio Imperial",
	"friendly": "Amistoso",
	"shop": "Loja",
	"eggs": "Ovos",
	"notebook": "Caderno de palavras",
	"slots": "Vagas e venda",
	"breeding": "Procriação",
	"memorial": "Memorial",
	"game": "Jogo",
}
## In the order of TrainingRules.Stat.
const STAT_NAMES: Array[String] = ["Golpe", "Mordida", "Fogo", "Velocidade", "Precisão", "Inteligência"]
## In the order of the genome letters a, b, c.
const RESISTANCE_NAMES: Array[String] = ["Res. Golpe", "Res. Mordida", "Res. Fogo"]
## In the order of TrainingRules.Training: the name of the stat of each training, and "Geral".
var TRAINING_NAMES: Array[String] = _training_names()
## In the order of Routine.Attribute.
const ATTRIBUTE_NAMES: Array[String] = ["Fadiga", "Tensão"]
## Index = StateRules FATIGUE, TENSION, MOTIVATION, HUNGER.
const STATE_NAMES: Array[String] = ["Fadiga", "Tensão", "Motivação", "Fome"]
## In the order of Dragon.Meal.
const MEAL_NAMES: Array[String] = ["Pobre", "Normal", "Rica"]
## Index = Duelist.STRIKE, BITE, FIRE, then FREE or OPEN.
const FOCUS_NAMES: Array[String] = ["Golpe", "Mordida", "Fogo", "Livre"]
const GUARD_NAMES: Array[String] = ["Golpe", "Mordida", "Fogo", "Aberta"]
## Key = FightRules result seen from the dragon.
const RESULT_NAMES := {FightRules.X_WINS: "vitória", FightRules.DRAW: "empate", FightRules.Y_WINS: "derrota"}
const SEX_NAMES := {Dragon.Sex.MALE: "Macho", Dragon.Sex.FEMALE: "Fêmea"}

const EXPORT_FILE_NAME := "monster-keeper-save.json"
## All font sizes are 2× the sizes of the prototype, and the button height too (vault/llm/Fluxo de telas.md, v0.4).
const FONT_SCALE := 2
const BUTTON_MIN_HEIGHT := 32 * FONT_SCALE

var game: Game
## The last week report. It goes in the save, so it shows again when the player comes back.
var last_report := {}
## Text of the last refused command, shown on the screen that sent it.
var refusal := ""
## Result of the last command that has news for the player (e.g. the base of a word), shown once.
var result_text := ""
var store := SaveStore.new()
## A message about the save, shown once on the Week screen.
var notice := ""
## Why the save could not open. Empty when a game is open.
var blocked_reason := ""
## The pair chosen on the Breeding screen. 0 is no dragon.
var breeding_father_id := 0
var breeding_mother_id := 0
## The kingdom the Championship screen shows. -1 is the kingdom of the player.
var championship_kingdom := -1
## Keeps the JavaScript callback of the file upload alive while the browser waits.
var file_callback: JavaScriptObject

@onready var content: VBoxContainer = $Margin/Scroll/Content


func _ready() -> void:
	theme = Theme.new()
	theme.default_font_size = 16 * FONT_SCALE
	add_version_label()
	var result := store.read()
	if not result["found"]:
		start_new_game()
		return
	# An old save does not open: the game starts a new game (spec #78). The store kept a copy.
	if result["status"] == SaveFormat.Status.CANNOT_MIGRATE:
		notice = "%s O jogo começou uma partida nova e guardou uma cópia do save antigo (%s)." % [result["error"],
			SaveStore.PRE_MIGRATION_FILE % result["from_version"]]
		start_new_game()
		return
	if result["status"] != SaveFormat.Status.OK:
		show_blocked(result["error"])
		return
	load_save(result["data"])
	if result["used_backup"]:
		notice = "O save principal estava com defeito. O jogo abriu a cópia anterior."
	show_week()


## "v0.4": the version in the project settings (application/config/version).
static func version_text() -> String:
	return "v%s" % ProjectSettings.get_setting("application/config/version")


## "Fadiga 40 → 52 — Tensão …": each state attribute at the start of the week and before the match of
## the week, the value the fight uses (vault/llm/Treino semanal.md, Ordem da semana (v0.5)).
static func state_change_text(state: Array, match_state: Array) -> String:
	var parts: Array[String] = []
	for i in STATE_NAMES.size():
		parts.append("%s %d → %d" % [STATE_NAMES[i], state[i], match_state[i]])
	return " — ".join(parts)


## The version in the bottom-right corner. It is not in the content, so it stays on every screen.
func add_version_label() -> void:
	var label := Label.new()
	label.text = version_text()
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 8)
	label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


func clear_content() -> void:
	for child in content.get_children():
		child.queue_free()


func add_label(text: String, font_size := 16, parent: Node = content) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size * FONT_SCALE)
	# With the 2× font, a long line wraps instead of going out of the screen.
	if parent is VBoxContainer:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label


## A label in a row with a button: it takes the free width and wraps, so the button stays on the screen.
func add_wrapping_label(text: String, row: HBoxContainer) -> Label:
	var label := add_label(text, 16, row)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


func add_button(text: String, on_pressed: Callable, parent: Node = content) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = BUTTON_MIN_HEIGHT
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
	add_label(Calendar.text(game.week), 28)
	show_save_warnings()
	add_label("Dinheiro: %d   Vagas: %d   Prestígio: %d" % [game.money, game.slots, game.prestige])

	if not last_report.is_empty():
		add_label("O que aconteceu", 22)
		# A report read from the save has floats, not ints.
		var last_week := int(last_report.get("last_week", last_report["week"]))
		if last_week == int(last_report["week"]):
			add_label("A semana %d passou." % last_week)
		else:
			add_label("As semanas %d a %d passaram." % [int(last_report["week"]), last_week])
		for dragon_id: Variant in last_report.get("births", []):
			add_birth_card(int(dragon_id))
		add_report_actions(last_report.get("actions", []))
		for limit: Dictionary in last_report.get("limits", []):
			add_label("%s chegou a %s %d." % [dragon_name(int(limit["dragon"])), ATTRIBUTE_NAMES[int(limit["attribute"])],
				int(limit["value"])]).add_theme_color_override("font_color", Color.ORANGE)
		for limit: Dictionary in last_report.get("hunger_limits", []):
			add_label("%s chegou a Fome %d. Com Fome %d, o dragão morre." % [dragon_name(int(limit["dragon"])),
				int(limit["value"]), game.rules.state_rules.starvation_hunger]) \
				.add_theme_color_override("font_color", Color.ORANGE)
		for dragon_id: Variant in last_report.get("refusals", []):
			add_label("%s estava com Motivação %d no início da semana e recusou a ação: descansou."
				% [dragon_name(int(dragon_id)), game.rules.state_rules.refusal_motivation]) \
				.add_theme_color_override("font_color", Color.ORANGE)
		for dragon_id: Variant in last_report.get("meal_falls", []):
			add_label("Sem dinheiro para a refeição de %s: ficou sem comida nesta semana." % dragon_name(int(dragon_id))) \
				.add_theme_color_override("font_color", Color.ORANGE)
		var admin_fee := int(last_report.get("admin_fee", 0))
		if admin_fee > 0:
			add_label("Gasto administrativo: %d." % admin_fee)
		for match: Dictionary in last_report.get("championship_matches", []):
			add_label("Campeonato: %s." % match_text(match))
		for end: Dictionary in last_report.get("championship_end", []):
			add_season_end_card(end)
		for match: Dictionary in last_report.get("imperial_matches", []):
			add_label("Torneio Imperial (%s): %s." % [IMPERIAL_MATCH_NAMES[int(match["match"])], imperial_match_text(match)])
		for end: Dictionary in last_report.get("imperial_end", []):
			add_imperial_end_card(end)
		for result: Dictionary in last_report.get("friendlies", []):
			add_label(friendly_result_text(result))
		var prestige_change := int(last_report.get("prestige_change", 0))
		if prestige_change != 0:
			add_label("Prestígio: %+d (agora %d)." % [prestige_change, game.prestige])
		for dragon_id: Variant in last_report.get("deaths", []):
			add_death_card(int(dragon_id))
		var ranch_eggs: int = last_report.get("ranch_eggs", []).size()
		if ranch_eggs > 0:
			add_label("%d ovo(s) do rancho foram para os ovos guardados." % ranch_eggs)
		add_report_stop(last_report)
		if last_report.get("shop_refreshed", false):
			add_label("A loja trocou os ovos.")
		if last_report.get("free_egg", false):
			add_label("Sem dragão, sem ovo e sem dinheiro: você recebeu um ovo grátis.")

	add_label("Pendências", 22)
	for item: Dictionary in game.pending():
		var row := HBoxContainer.new()
		content.add_child(row)
		var label := add_wrapping_label(item["text"], row)
		if item.get("highlight", false):
			label.add_theme_color_override("font_color", Color.GOLD)
		add_button(item["button"], open_pending.bind(item), row)

	if not game.dragons.is_empty():
		add_label("Dragões", 22)
	for dragon in game.dragons:
		var row := HBoxContainer.new()
		content.add_child(row)
		var plan := game.week_plan(dragon.id)
		var played: String = action_name(plan["match"]) + " + " if plan["match"] != 0 else ""
		add_wrapping_label("%s (%s) — %s — Vitalidade %d — esta semana: %s%s — %s" % [dragon.name, SEX_NAMES[dragon.sex],
			power_text(dragon.genome), roundi(dragon.vitality()), played, action_name(plan["action"]),
			state_change_text(plan["state"], plan["match_state"])], row)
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


## Opens the screen of a pending item. The routine items open the sheet of the dragon.
func open_pending(item: Dictionary) -> void:
	if item["screen"] == "sheet":
		show_sheet(item["dragon"])
	else:
		show_screen(item["screen"])


## The actions of the week with the gain of each stat, in a closed section the player can open
## (vault/llm/Fluxo de telas.md). A report read from the save has floats, not ints.
func add_report_actions(actions: Array) -> void:
	if actions.is_empty():
		return
	var lines := VBoxContainer.new()
	lines.visible = false
	var toggle := Button.new()
	toggle.text = "Ações da semana (%d) ▸" % actions.size()
	toggle.custom_minimum_size.y = BUTTON_MIN_HEIGHT
	toggle.pressed.connect(func() -> void:
		lines.visible = not lines.visible
		toggle.text = "Ações da semana (%d) %s" % [actions.size(), "▾" if lines.visible else "▸"])
	content.add_child(toggle)
	content.add_child(lines)
	for entry: Dictionary in actions:
		var action := int(entry["action"])
		var text := "descansou"
		if action == Game.CONCEPTION:
			text = "concebeu"
		elif action == Game.TOURNAMENT:
			text = "jogou a partida do Campeonato"
		elif action == Game.FRIENDLY:
			text = "lutou no Amistoso"
		elif action == Routine.WORK:
			text = "trabalhou: +%d de dinheiro" % int(entry["money"])
		elif action != Routine.REST:
			var gains := PackedStringArray()
			for stat in STAT_NAMES.size():
				if int(entry["gains"][stat]) > 0:
					gains.append("%s +%d" % [STAT_NAMES[stat], int(entry["gains"][stat])])
			text = "treino %s: %s" % [TRAINING_NAMES[action], ", ".join(gains) if not gains.is_empty() else "sem ganho"]
		add_label("%s: %s" % [dragon_name(int(entry["dragon"])), text], 16, lines)


## The name of a dragon, or a text when it left the ranch.
func dragon_name(dragon_id: int) -> String:
	var dragon := game.dragon_of(dragon_id)
	return dragon.name if dragon else "Dragão %d" % dragon_id


## The name of the dragon and its Vitalidade, for the dragon pickers.
func dragon_with_vitality(dragon: Dragon) -> String:
	return "%s (Vitalidade %d)" % [dragon.name, roundi(dragon.vitality())]


func action_name(action: int) -> String:
	if action == Game.CONCEPTION:
		return "Conceber"
	if action == Game.TOURNAMENT:
		return "Partida de competição"
	if action == Game.FRIENDLY:
		return "Amistoso"
	if action == Routine.WORK:
		return "Trabalhar"
	return "Descansar" if action == Routine.REST else "Treino %s" % TRAINING_NAMES[action]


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
		if egg.enchantment_word != "":
			add_label("Encantamento: %s (base %s)" % [egg.enchantment_word, egg.enchantment_base])
	if game.eggs.is_empty():
		add_label("Você não tem ovos guardados.")
	else:
		add_label("Ao incubar, você pode lançar 1 palavra de 5 letras (%d). Depois não dá mais." % game.rules.enchantment_cast_price)
	for egg in game.eggs:
		add_egg(egg, "Ovo %s" % SEX_NAMES[egg.sex])
		var row := HBoxContainer.new()
		content.add_child(row)
		var field := add_word_field(row)
		add_button("Estudar (%d)" % game.rules.enchantment_study_price,
			func() -> void: on_study_word(field.text, show_eggs), row)
		add_button("Incubar", func() -> void: on_start_incubation(egg.id, field.text), row).disabled = game.free_slots() <= 0
		add_button("Vender por %d" % game.rules.egg_sale_price(egg.price), on_sell_egg.bind(egg.id), row)
	add_button("Voltar", show_week).grab_focus()


## Shows the refusal (or the result) of the last command once.
func show_refusal() -> void:
	if refusal != "":
		add_label(refusal).add_theme_color_override("font_color", Color.ORANGE_RED)
		refusal = ""
	if result_text != "":
		add_label(result_text).add_theme_color_override("font_color", Color.LIGHT_GREEN)
		result_text = ""


## An egg with the bonus of each stat and the power of its 2 parents. The genome of the egg and
## the genes of the parents stay hidden (vault/llm/Ovo.md, O que o jogador vê).
func add_egg(egg: Egg, title: String) -> void:
	add_label(title, 20)
	if egg.father == null:
		add_label("Pai: —   Mãe: —")
		return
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


func on_start_incubation(egg_id: int, word: String) -> void:
	refusal = game.start_incubation(egg_id, word.strip_edges())
	if refusal == "":
		save_now()
		if word.strip_edges() != "":
			result_text = base_text(word)
	show_eggs()


# --- Encantamento (vault/llm/Encantamento.md) ---

func add_word_field(parent: Node) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = "Palavra (opcional)"
	field.max_length = 12
	field.custom_minimum_size.x = 160
	parent.add_child(field)
	return field


## "Base de MACAS: 1atq" for a word in the notebook.
func base_text(word: String) -> String:
	var normalized := EnchantmentRules.normalize_word(word.strip_edges())
	return "Base de %s: %s" % [normalized, game.notebook[normalized]["base"]]


## Studies a word, then redraws the screen that sent it.
func on_study_word(word: String, then: Callable) -> void:
	refusal = game.study_word(word.strip_edges())
	if refusal == "":
		save_now()
		result_text = base_text(word)
	then.call()


## Every word cast or studied, with its base and uses. The player can also study a word here.
func show_notebook() -> void:
	clear_content()
	add_label("Caderno de palavras", 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	if game.notebook.is_empty():
		add_label("Nenhuma palavra ainda. Lance uma palavra ao incubar um ovo, ou estude uma aqui.")
	for word: String in game.notebook:
		add_label("%s — base %s — %d uso(s)" % [word, game.notebook[word]["base"], game.notebook[word]["uses"]])
	var row := HBoxContainer.new()
	content.add_child(row)
	var field := add_word_field(row)
	field.placeholder_text = "Palavra"
	add_button("Estudar (%d)" % game.rules.enchantment_study_price,
		func() -> void: on_study_word(field.text, show_notebook), row)
	add_button("Voltar", show_week).grab_focus()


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


## Final stats, wins and placements of a dead dragon.
func add_memorial_record(record: Dictionary, parent: Node) -> void:
	var stats := PackedStringArray()
	for stat in STAT_NAMES.size():
		stats.append("%s %d" % [STAT_NAMES[stat], int(record["stats"][stat])])
	add_label("  ".join(stats), 16, parent)
	add_label("Vitórias %d" % int(record["wins"]), 16, parent)
	for placement: Dictionary in record["placements"]:
		add_label(placement_text(placement), 16, parent)


## For example "Campeonato do ano 2: 1º lugar na Divisão C".
func placement_text(placement: Dictionary) -> String:
	if placement["competition"] == "imperial":
		return "Torneio Imperial do ano %d: %s" % [int(placement["year"]), Game.imperial_place_text(int(placement["place"]))]
	return "Campeonato do ano %d: %dº lugar na Divisão %s" % [int(placement["year"]), int(placement["place"]) + 1,
		game.rules.championship_rules.division_names[int(placement["division"])]]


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


## The routine the player edits on the sheet. It goes to the game only with "Salvar rotina".
var draft_steps: Array[int] = []
var draft_rules: Array[Dictionary] = []
var draft_meal_rules: Array[Dictionary] = []
var draft_default_meal: int = Dragon.Meal.NORMAL


## Opens the sheet with a draft equal to the current routine.
func show_sheet(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		show_week()
		return
	draft_steps = dragon.routine.steps.duplicate()
	draft_rules = dragon.routine.rules.duplicate(true)
	draft_meal_rules = dragon.routine.meal_rules.duplicate(true)
	draft_default_meal = dragon.routine.default_meal
	draw_sheet(dragon_id)


func draw_sheet(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		show_week()
		return
	clear_content()
	add_label(dragon.name, 28)
	add_label("%s — %s, semana %d de vida — vitórias %d" % [SEX_NAMES[dragon.sex],
		game.rules.phase_names[game.rules.phase_of(dragon.age)], dragon.age, dragon.wins])
	for placement: Dictionary in dragon.placements:
		add_label(placement_text(placement))
	var breeding := breeding_state_text(dragon)
	if breeding != "":
		add_label(breeding)
	show_refusal()

	add_label("Estado", 22)
	var plan := game.week_plan(dragon_id)
	add_label("Esta semana: %s. O efeito em cada atributo de estado (a partida usa o 2º valor):" % action_name(plan["action"]))
	add_label(state_change_text(plan["state"], plan["match_state"]))
	add_routine_editor(dragon_id)

	add_label("Genoma", 22)
	add_label("%s — %s" % [genome_display(dragon.genome), power_text(dragon.genome)])

	add_label("Stats", 22)
	add_label("Vitalidade %d (média dos 6 stats × fator de idade %d%%)" % [roundi(dragon.vitality()),
		roundi(FightRules.age_factor(dragon.age) * 100)])
	for stat in STAT_NAMES.size():
		add_label("%s %d — Bônus %d%%" % [STAT_NAMES[stat], dragon.stats[stat], roundi(dragon.bonus(stat) * 100)])
	add_label("Resistências", 22)
	add_label(resistance_text(dragon.genome))
	add_history(dragon.name, dragon.history)

	var name_row := HBoxContainer.new()
	content.add_child(name_row)
	var field := LineEdit.new()
	field.text = dragon.name
	field.custom_minimum_size.x = 160
	name_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename(dragon_id, field.text, draw_sheet.bind(dragon_id)), name_row)
	add_button("Vender por %d" % game.dragon_sale_price(dragon), on_sell_dragon.bind(dragon_id, draw_sheet.bind(dragon_id)))
	add_button("Voltar", show_week).grab_focus()


func add_options(names: Array[String], selected: int, parent: Node) -> OptionButton:
	var options := OptionButton.new()
	options.custom_minimum_size.y = BUTTON_MIN_HEIGHT
	for option_name in names:
		options.add_item(option_name)
	options.select(selected)
	parent.add_child(options)
	return options


## The Foco and the Guarda of the next fights of the dragon (vault/llm/Batalha.md, Foco e Guarda).
## The player can change them until the click that passes the week of the fight.
func add_fight_choice(dragon_id: int, redraw: Callable) -> void:
	var dragon := game.dragon_of(dragon_id)
	var row := HBoxContainer.new()
	content.add_child(row)
	add_label("Foco de %s:" % dragon.name, 16, row)
	var focus := add_options(FOCUS_NAMES, dragon.focus, row)
	add_label("Guarda:", 16, row)
	var guard := add_options(GUARD_NAMES, dragon.guard, row)
	var on_change := func(_index: int) -> void:
		refusal = game.set_fight_choice(dragon_id, focus.selected, guard.selected)
		if refusal == "":
			save_now()
		redraw.call()
	focus.item_selected.connect(on_change)
	guard.item_selected.connect(on_change)


## The last fights and the counts of the season of a dragon or a Rival (vault/llm/Batalha.md,
## Histórico das escolhas).
func add_history(title: String, history: FightHistory, parent: Node = content) -> void:
	add_label("Histórico de %s" % title, 20, parent)
	if history.recent.is_empty():
		add_label("Nenhuma luta.", 14, parent)
	for fight: Dictionary in history.recent:
		add_label("Contra %s: Foco %s, Guarda %s — %s" % [fight["opponent"], FOCUS_NAMES[fight["focus"]],
			GUARD_NAMES[fight["guard"]], RESULT_NAMES[fight["result"]]], 14, parent)
	add_label("Na temporada — Foco: %s" % counts_text(FOCUS_NAMES, history.focus_counts), 14, parent)
	add_label("Guarda: %s" % counts_text(GUARD_NAMES, history.guard_counts), 14, parent)


func counts_text(names: Array[String], counts: Array[int]) -> String:
	var parts := PackedStringArray()
	for index in names.size():
		parts.append("%s %d" % [names[index], counts[index]])
	return ", ".join(parts)


## The history of the dragon and the one of its opponent, side by side (vault/llm/Batalha.md).
func add_histories(dragon_id: int, rival: Rival) -> void:
	var dragon := game.dragon_of(dragon_id)
	var row := HBoxContainer.new()
	content.add_child(row)
	for side: Array in [[dragon.name, dragon.history], [rival.name, rival.history]]:
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(box)
		add_history(side[0], side[1], box)


## The list (up to 8 steps), the rules (up to 3) on Fadiga or Tensão, and the meal rules (up to 3) on
## Fome with the "senão". The game refuses an invalid routine (vault/llm/Treino semanal.md, Semana e rotina).
func add_routine_editor(dragon_id: int) -> void:
	add_label("Rotina", 22)
	add_label("Lista (repete):")
	var action_names: Array[String] = []
	for training in TRAINING_NAMES.size():
		action_names.append(action_name(training))
	action_names.append(action_name(Routine.REST))
	action_names.append(action_name(Routine.WORK))
	for i in draft_steps.size():
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("%d." % (i + 1), 16, row)
		add_options(action_names, action_index(draft_steps[i]), row).item_selected.connect(
			func(index: int) -> void: draft_steps[i] = index_action(index))
		add_button("Tirar", func() -> void:
			draft_steps.remove_at(i)
			draw_sheet(dragon_id), row)
	add_button("+ Passo", func() -> void:
		draft_steps.append(Routine.REST)
		draw_sheet(dragon_id))

	add_label("Regras (a primeira verdadeira decide):")
	for i in draft_rules.size():
		var rule := draft_rules[i]
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("Se", 16, row)
		add_options(ATTRIBUTE_NAMES, rule["attribute"], row).item_selected.connect(
			func(index: int) -> void: rule["attribute"] = index)
		add_options(Routine.COMPARATOR_TEXTS, rule["comparator"], row).item_selected.connect(
			func(index: int) -> void: rule["comparator"] = index)
		var threshold := SpinBox.new()
		threshold.max_value = Routine.MAX_THRESHOLD
		threshold.value = rule["threshold"]
		threshold.value_changed.connect(func(value: float) -> void: rule["threshold"] = int(value))
		row.add_child(threshold)
		add_label(":", 16, row)
		add_options(action_names, action_index(rule["action"]), row).item_selected.connect(
			func(index: int) -> void: rule["action"] = index_action(index))
		add_button("Tirar", func() -> void:
			draft_rules.remove_at(i)
			draw_sheet(dragon_id), row)
	add_button("+ Regra", func() -> void:
		draft_rules.append(game.rules.new_routine_rule())
		draw_sheet(dragon_id))

	add_label("Refeição (a primeira regra verdadeira decide, com a Fome depois da partida):")
	var meal_names: Array[String] = []
	for meal in MEAL_NAMES.size():
		meal_names.append("%s (%d por semana)" % [MEAL_NAMES[meal], game.rules.state_rules.meal_costs[meal]])
	for i in draft_meal_rules.size():
		var rule := draft_meal_rules[i]
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label("Se a Fome for", 16, row)
		add_options(Routine.COMPARATOR_TEXTS, rule["comparator"], row).item_selected.connect(
			func(index: int) -> void: rule["comparator"] = index)
		var threshold := SpinBox.new()
		threshold.min_value = Dragon.MIN_HUNGER
		threshold.max_value = Dragon.MAX_HUNGER
		threshold.value = rule["threshold"]
		threshold.value_changed.connect(func(value: float) -> void: rule["threshold"] = int(value))
		row.add_child(threshold)
		add_label(":", 16, row)
		add_options(meal_names, rule["meal"], row).item_selected.connect(
			func(index: int) -> void: rule["meal"] = index)
		add_button("Tirar", func() -> void:
			draft_meal_rules.remove_at(i)
			draw_sheet(dragon_id), row)
	var else_row := HBoxContainer.new()
	content.add_child(else_row)
	add_label("Senão:", 16, else_row)
	add_options(meal_names, draft_default_meal, else_row).item_selected.connect(
		func(index: int) -> void: draft_default_meal = index)
	add_button("+ Regra de refeição", func() -> void:
		draft_meal_rules.append(game.rules.new_meal_rule())
		draw_sheet(dragon_id))
	add_button("Salvar rotina", func() -> void: on_save_routine(dragon_id))
	add_template_editor(dragon_id)


## Saved routines: a copy of the list, the rules and the meal, with a name (vault/llm/Treino semanal.md, Rotina salva).
func add_template_editor(dragon_id: int) -> void:
	add_label("Modelos de rotina", 22)
	add_label("O modelo guarda a rotina salva do dragão. Aplicar um modelo copia a lista, as regras e a refeição, e a lista recomeça do passo 1.").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var save_row := HBoxContainer.new()
	content.add_child(save_row)
	var name_field := LineEdit.new()
	name_field.placeholder_text = "Nome do modelo"
	name_field.custom_minimum_size.x = 160
	save_row.add_child(name_field)
	add_button("Salvar como modelo", func() -> void:
		on_template_command(dragon_id, game.save_template(dragon_id, name_field.text), draw_sheet), save_row)
	for i in game.templates.size():
		var row := HBoxContainer.new()
		content.add_child(row)
		var field := LineEdit.new()
		field.text = game.templates[i]["name"]
		field.custom_minimum_size.x = 160
		row.add_child(field)
		add_button("Aplicar", func() -> void: on_template_command(dragon_id, game.apply_template(i, dragon_id), show_sheet), row)
		add_button("Renomear", func() -> void: on_template_command(dragon_id, game.rename_template(i, field.text), draw_sheet), row)
		add_button("Apagar", func() -> void: on_template_command(dragon_id, game.delete_template(i), draw_sheet), row)


## Saves after a template command, then redraws the sheet. Only "Aplicar" uses show_sheet, which
## resets the draft to the new routine; the others keep the draft the player is editing.
func on_template_command(dragon_id: int, result: String, redraw: Callable) -> void:
	refusal = result
	if refusal == "":
		save_now()
	redraw.call(dragon_id)


static func _training_names() -> Array[String]:
	var names: Array[String] = []
	for training: String in TrainingRules.Training.keys():
		names.append(STAT_NAMES[TrainingRules.Stat[training]] if TrainingRules.Stat.has(training) else "Geral")
	return names


## Option index of an action: the 7 trainings first, then rest, then work.
func action_index(action: int) -> int:
	if action == Routine.WORK:
		return TRAINING_NAMES.size() + 1
	return TRAINING_NAMES.size() if action == Routine.REST else action


func index_action(index: int) -> int:
	if index == TRAINING_NAMES.size() + 1:
		return Routine.WORK
	return Routine.REST if index == TRAINING_NAMES.size() else index


## Checks the meal first, so a refusal changes nothing.
func on_save_routine(dragon_id: int) -> void:
	refusal = Routine.meal_error(draft_meal_rules, draft_default_meal, game.rules.routine_max_meal_rules)
	if refusal == "":
		refusal = game.set_routine(dragon_id, draft_steps, draft_rules)
	if refusal == "":
		refusal = game.set_meal_routine(dragon_id, draft_meal_rules, draft_default_meal)
	if refusal == "":
		save_now()
	draw_sheet(dragon_id)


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
	picker.custom_minimum_size.y = BUTTON_MIN_HEIGHT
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
	game = Game.start(load(RULES_PATH) as GameRules, randi())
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
		add_label("%s — %s" % [dragon.name, game.rules.phase_names[game.rules.phase_of(dragon.age)]], 16, row)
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


## Opens any screen by its ID: the Week, the sheet [dragon_id], a Rival [rival_id] or a screen of the "Mais" menu.
func open_screen(screen: String, args := []) -> void:
	match screen:
		"week":
			show_week()
		"sheet":
			show_sheet(args[0])
		"rival":
			show_rival(args[0])
		_:
			show_screen(screen)


func show_screen(screen: String) -> void:
	match screen:
		"championship":
			show_championship()
		"imperial":
			show_imperial()
		"friendly":
			show_friendly()
		"shop":
			show_shop()
		"eggs":
			show_eggs()
		"notebook":
			show_notebook()
		"slots":
			show_slots()
		"breeding":
			show_breeding()
		"memorial":
			show_memorial()
		"game":
			show_game_screen()


# --- Championship (vault/llm/Campeonato.md, vault/llm/Rivais.md) ---

## The tables of the 3 divisions of a kingdom and the results of each week, with the stats of each Rival.
func show_championship(kingdom := championship_kingdom) -> void:
	var championship := game.championship
	var rules := championship.rules
	championship_kingdom = kingdom if kingdom >= 0 else rules.player_kingdom
	clear_content()
	add_label(SCREENS["championship"], 28)
	if championship.tables.is_empty():
		add_label("Esta partida não tem o mundo dos Rivais. Comece um novo jogo na tela Jogo.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Temporada do ano %d. Partidas nas semanas ímpares de %d a %d." % [championship.year,
		rules.match_weeks()[0], rules.last_match_week()])
	show_refusal()
	add_championship_entry()
	var kingdoms := HBoxContainer.new()
	content.add_child(kingdoms)
	for index in rules.kingdom_names.size():
		add_button("Reino do %s" % rules.kingdom_names[index], show_championship.bind(index), kingdoms) \
			.disabled = index == championship_kingdom
	for division in rules.division_names.size():
		add_label("Divisão %s" % rules.division_names[division], 22)
		var table := championship.standings(championship_kingdom, division)
		for place in table.size():
			var row: Dictionary = table[place]
			var line := HBoxContainer.new()
			content.add_child(line)
			var label := add_wrapping_label("%dº  C%d  %s — %d pts (%dV %dE %dD) — Vitalidade %d" % [place + 1,
				row["label"] + 1, competitor_name(row["rival"]), row["points"], row["wins"], row["draws"], row["losses"],
				roundi(row["vitality"])], line)
			if row["rival"] == Championship.PLAYER:
				label.add_theme_color_override("font_color", Color.GOLD)
			else:
				add_button("Ver Rival", show_rival.bind(row["rival"]), line)
				add_label("    %s — %s" % [power_text(championship.rivals[row["rival"]].genome),
					rival_stats_text(championship.rivals[row["rival"]])], 14)
				add_label("    %s" % resistance_text(championship.rivals[row["rival"]].genome), 14)
	add_label("Resultados", 22)
	var any := false
	for week in rules.match_weeks():
		var bouts := championship.results.filter(func(bout: Dictionary) -> bool:
			return bout["week"] == week and bout["kingdom"] == championship_kingdom)
		if bouts.is_empty():
			continue
		any = true
		add_label("Semana %d" % week, 18)
		for bout: Dictionary in bouts:
			add_label("    Divisão %s: %s" % [rules.division_names[bout["division"]], bout_text(bout)])
	if not any:
		add_label("Nenhuma partida desta temporada ainda.")
	add_button("Voltar", show_week).grab_focus()


## The screen of a Rival: its Poder, Vitalidade, stats and resistances (vault/llm/Rivais.md).
func show_rival(id: int) -> void:
	var rival: Rival = game.championship.rivals[id]
	clear_content()
	add_label(rival.name, 28)
	add_label("%s — Vitalidade %d" % [power_text(rival.genome),
		roundi(FightRules.vitality(rival.duelist(game.rules.championship_rules.rival_age)))], 20)
	add_label(rival_stats_text(rival))
	add_label(resistance_text(rival.genome))
	add_label("Temperamento: %s" % RivalChoice.NAMES[rival.temperament])
	add_history(rival.name, rival.history)
	add_button("Voltar", show_championship.bind(championship_kingdom)).grab_focus()


func rival_stats_text(rival: Rival) -> String:
	var parts := PackedStringArray()
	for stat in STAT_NAMES.size():
		parts.append("%s %d" % [STAT_NAMES[stat], rival.stats[stat]])
	return "  ".join(parts)


## The entry of the player: the division, the window, the fee, the dragon, and the commands
## (vault/llm/Campeonato.md, A posição do jogador, Inscrição).
func add_championship_entry() -> void:
	var championship := game.championship
	var rules := championship.rules
	var division := championship.player_division()
	add_label("Sua inscrição", 22)
	add_label("Sua posição: %s. A janela de inscrição vai da semana %d à semana %d. Taxa: %d." % [
		"Divisão %s" % rules.division_names[division] if division != -1 else "nenhuma (a primeira inscrição é na Divisão C)",
		rules.entry_first_week, rules.entry_last_week, game.championship_fee()])
	var entry := game.championship_entry
	if not entry.is_empty():
		var dragon: String = dragon_name(entry["dragon"]) if entry["dragon"] != 0 else "nenhum (escolha um substituto)"
		add_label("Inscrito na temporada %d: %s (taxa paga %d)." % [entry["season"], dragon, entry["fee"]])
		if entry["dragon"] != 0:
			add_fight_choice(entry["dragon"], show_championship)
		if game.championship_window_open():
			add_button("Cancelar inscrição (devolve %d)" % entry["fee"], func() -> void:
				on_championship_command(game.cancel_championship_entry()))
	var match := game.championship_match()
	if not match.is_empty():
		add_label("Partida nesta semana contra %s." % competitor_name(match["opponent"]))
		if entry.get("dragon", 0) != 0:
			add_histories(entry["dragon"], championship.rivals[match["opponent"]])
	var can_pick: bool = entry.is_empty() or entry["dragon"] == 0 or game.championship_window_open()
	if not can_pick or game.dragons.is_empty():
		return
	var block := game.championship_entry_block()
	if entry.is_empty() and block != "":
		add_label(block)
		return
	var names: Array[String] = []
	for dragon in game.dragons:
		names.append(dragon_with_vitality(dragon))
	var picker := add_options(names, 0, content)
	var text := "Inscrever (taxa %d)" % game.championship_fee()
	if not entry.is_empty():
		text = "Escolher substituto" if entry["dragon"] == 0 else "Trocar o dragão"
	add_button(text, func() -> void:
		on_championship_command(game.enter_championship(game.dragons[picker.selected].id)))


func on_championship_command(result: String) -> void:
	refusal = result
	if refusal == "":
		save_now()
	show_championship()


## The name of a Rival, or the player with the entered dragon.
func competitor_name(id: int) -> String:
	if id != Championship.PLAYER:
		return game.championship.rivals[id].name
	var dragon_id: int = game.championship_entry.get("dragon", 0)
	return "Você (%s)" % dragon_name(dragon_id) if dragon_id != 0 else "Você"


## A match of the player in the week report, for example "Faísca vence Bodari" or "derrota por W.O.".
func match_text(match: Dictionary) -> String:
	var opponent: String = game.championship.rivals[int(match["opponent"])].name \
		if game.championship.rivals.has(int(match["opponent"])) else "Rival %d" % int(match["opponent"])
	if match["walkover"]:
		return "derrota por W.O. contra %s" % opponent
	var dragon := dragon_name(int(match["dragon"]))
	match int(match["result"]):
		FightRules.X_WINS:
			return "%s vence %s" % [dragon, opponent]
		FightRules.Y_WINS:
			return "%s perde para %s" % [dragon, opponent]
	return "%s empata com %s" % [dragon, opponent]


## The place, the prize and the egg of the player at the end of the season.
func add_season_end_card(end: Dictionary) -> void:
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	add_label("Fim da temporada %d do Campeonato: %dº lugar na Divisão %s" % [int(end["year"]), int(end["place"]) + 1,
		game.rules.championship_rules.division_names[int(end["division"])]], 24, box)
	var prize := "Prêmio: %d" % int(end["prize"]) if int(end["prize"]) > 0 else "Sem prêmio."
	if int(end["egg"]) > 0:
		prize += " e um ovo (nos ovos guardados)"
	add_label(prize, 16, box)


## "Fulano vence Beltrano" or "Fulano empata com Beltrano".
func bout_text(bout: Dictionary) -> String:
	var a := competitor_name(bout["a"])
	var b := competitor_name(bout["b"])
	if bout.get("walkover", false):
		return "%s vence por W.O." % (b if bout["a"] == Championship.PLAYER else a)
	match bout["result"]:
		FightRules.X_WINS:
			return "%s vence %s" % [a, b]
		FightRules.Y_WINS:
			return "%s vence %s" % [b, a]
	return "%s empata com %s" % [a, b]


# --- Torneio Imperial (vault/llm/Torneio Imperial.md) ---

## Index = match of the Imperial.
const IMPERIAL_MATCH_NAMES: Array[String] = ["Quartas 1", "Quartas 2", "Quartas 3", "Quartas 4", "Semifinal 1",
	"Semifinal 2", "Disputa do 3º", "Final"]


## The qualified, the matches with their results, and the dragon of the player.
func show_imperial() -> void:
	var imperial := game.imperial
	var rules := game.championship.rules
	clear_content()
	add_label(SCREENS["imperial"], 28)
	if not imperial.is_complete():
		add_label("Esta partida não tem o Torneio Imperial. Comece um novo jogo na tela Jogo.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Torneio Imperial do ano %d. Mata-mata entre os 2 primeiros da Divisão A de cada reino." % imperial.year)
	add_label("Prêmios: 1º %d e um ovo, 2º %d, 3º %d." % [rules.imperial_prizes[0], rules.imperial_prizes[1],
		rules.imperial_prizes[2]])
	show_refusal()
	add_imperial_entry()
	add_label("Classificados", 22)
	for kingdom in imperial.qualified.size():
		add_label("Reino do %s: 1º %s, 2º %s" % [rules.kingdom_names[kingdom], imperial_competitor_name(imperial.qualified[kingdom][0]),
			imperial_competitor_name(imperial.qualified[kingdom][1])])
	add_label("Chaves", 22)
	for match in rules.imperial_weeks.size():
		var sides := imperial.sides(match)
		var text := "a definir"
		if not sides.is_empty():
			text = "%s × %s" % [imperial_competitor_name(sides[0]), imperial_competitor_name(sides[1])]
		var result := imperial.result_of(match)
		if not result.is_empty():
			text += " — vence %s%s" % [imperial_competitor_name(result["winner"]),
				" por W.O." if result.get("walkover", false) else (" no desempate" if result["result"] == FightRules.DRAW else "")]
		add_label("Semana %d — %s: %s" % [rules.imperial_weeks[match], IMPERIAL_MATCH_NAMES[match], text])
	add_button("Voltar", show_week).grab_focus()


## The dragon of the player in the Imperial, and the choice of a substitute after a death.
func add_imperial_entry() -> void:
	var entry := game.imperial_entry
	if entry.is_empty():
		return
	add_label("Sua participação", 22)
	add_label("Dragão: %s." % (dragon_name(entry["dragon"]) if entry["dragon"] != 0 else "nenhum (escolha um substituto)"))
	if entry["dragon"] != 0:
		add_fight_choice(entry["dragon"], show_imperial)
	var match := game.imperial_match()
	if not match.is_empty():
		add_label("Partida nesta semana contra %s." % imperial_competitor_name(match["opponent"]))
		if entry["dragon"] != 0:
			add_histories(entry["dragon"], game.championship.rivals[match["opponent"]])
	if entry["dragon"] != 0 or game.dragons.is_empty():
		return
	var names: Array[String] = []
	for dragon in game.dragons:
		names.append(dragon_with_vitality(dragon))
	var picker := add_options(names, 0, content)
	add_button("Escolher substituto", func() -> void:
		refusal = game.choose_imperial_substitute(game.dragons[picker.selected].id)
		if refusal == "":
			save_now()
		show_imperial())


## The name of a Rival with its kingdom, or the player with its dragon.
func imperial_competitor_name(id: int) -> String:
	if id == Championship.PLAYER:
		var dragon_id: int = game.imperial_entry.get("dragon", 0)
		return "Você (%s)" % dragon_name(dragon_id) if dragon_id != 0 else "Você"
	var rival: Rival = game.championship.rivals.get(id)
	return rival.name if rival else "Rival %d" % id


## A match of the player in the week report. A report read from the save has floats, not ints.
func imperial_match_text(match: Dictionary) -> String:
	var opponent := imperial_competitor_name(int(match["opponent"]))
	if match["walkover"]:
		return "derrota por W.O. contra %s" % opponent
	var dragon := dragon_name(int(match["dragon"]))
	if int(match["result"]) == FightRules.DRAW:
		return "%s empata com %s e %s no desempate" % [dragon, opponent, "vence" if match["won"] else "perde"]
	return "%s vence %s" % [dragon, opponent] if match["won"] else "%s perde para %s" % [dragon, opponent]


## The place, the prize and the egg of the player at the end of the participation.
func add_imperial_end_card(end: Dictionary) -> void:
	var card := PanelContainer.new()
	content.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	add_label("Torneio Imperial do ano %d: %s" % [int(end["year"]), Game.imperial_place_text(int(end["place"]))], 24, box)
	var prize := "Prêmio: %d" % int(end["prize"]) if int(end["prize"]) > 0 else "Sem prêmio."
	if int(end["egg"]) > 0:
		prize += " e um ovo (nos ovos guardados)"
	add_label(prize, 16, box)


# --- Amistoso (vault/llm/Amistoso.md) ---

## The marks for the next Amistoso, and the mark of a dragon and a bet. The player sees the opponent
## (the probable one before the week of the Amistoso) and all its stats before the confirmation.
## dragon_id, when in the ranch, is the dragon the picker shows.
func show_friendly(dragon_id := 0) -> void:
	clear_content()
	add_label(SCREENS["friendly"], 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	var in_week := game.is_friendly_week()
	if game.next_friendly_week() == 0:
		add_label("Não há semana de Amistoso no calendário.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Próximo Amistoso: %s%s." % [Calendar.text(game.next_friendly_week()), " (esta semana)" if in_week else ""])
	add_label("Vitória: recebe o dobro da aposta. Empate: recebe a aposta de volta. Derrota: perde a aposta.")
	if not in_week:
		add_label("O oponente é escolhido no início da semana do Amistoso. Você pode cancelar até a semana anterior.")
	for friendly: Dictionary in game.friendlies:
		var row := HBoxContainer.new()
		content.add_child(row)
		var rival: Rival = game.championship.rivals[friendly["rival"]] if friendly.has("rival") \
			else game.friendly_opponent(friendly["dragon"])
		var opponent := "nenhum Rival no Reino do Leste"
		if rival != null:
			opponent = ("" if friendly.has("rival") else "oponente provável ") + "%s (Vitalidade %d, %s)" % [rival.name,
				roundi(FightRules.vitality(rival.duelist(game.rules.championship_rules.rival_age))), power_text(rival.genome)]
		add_wrapping_label("%s contra %s — aposta %d" % [dragon_name(friendly["dragon"]), opponent, friendly["bet"]], row)
		if not in_week:
			add_button("Cancelar", func() -> void:
				refusal = game.cancel_friendly(friendly["dragon"])
				if refusal == "":
					save_now()
				show_friendly(dragon_id), row)
		if rival != null:
			add_label("    %s" % rival_stats_text(rival), 14)
			add_label("    %s" % resistance_text(rival.genome), 14)
		add_fight_choice(friendly["dragon"], show_friendly.bind(dragon_id))
		if rival != null:
			add_histories(friendly["dragon"], rival)
	var free := game.dragons.filter(func(dragon: Dragon) -> bool: return game.friendly_of(dragon.id).is_empty())
	if free.is_empty():
		add_label("Nenhum dragão livre para o Amistoso.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Novo Amistoso", 22)
	var names: Array[String] = []
	for dragon: Dragon in free:
		names.append(dragon_with_vitality(dragon))
	var index := maxi(free.find(game.dragon_of(dragon_id)), 0)
	var dragon: Dragon = free[index]
	var picker := add_options(names, index, content)
	picker.item_selected.connect(func(selected: int) -> void: show_friendly(free[selected].id))
	add_label("    %s" % dragon_stats_text(dragon.stats), 14)
	add_label("    %s" % resistance_text(dragon.genome), 14)
	add_fight_choice(dragon.id, show_friendly.bind(dragon.id))
	var rival := game.friendly_opponent(dragon.id)
	if rival == null:
		add_label("O Reino do Leste não tem Rival para o Amistoso.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("%s: %s — Vitalidade %d — %s" % ["Oponente" if in_week else "Oponente provável", rival.name,
		roundi(FightRules.vitality(rival.duelist(game.rules.championship_rules.rival_age))), power_text(rival.genome)], 20)
	add_label("    %s" % rival_stats_text(rival), 14)
	add_label("    %s" % resistance_text(rival.genome), 14)
	add_histories(dragon.id, rival)
	var row := HBoxContainer.new()
	content.add_child(row)
	add_label("Aposta:", 16, row)
	var bet := SpinBox.new()
	bet.min_value = 1
	bet.max_value = maxi(game.money, 1)
	row.add_child(bet)
	add_button("Marcar e pagar", func() -> void:
		refusal = game.enter_friendly(dragon.id, int(bet.value))
		if refusal == "":
			save_now()
		show_friendly(dragon.id), row)
	add_button("Voltar", show_week).grab_focus()


func dragon_stats_text(stats: Array[int]) -> String:
	var parts := PackedStringArray()
	for stat in STAT_NAMES.size():
		parts.append("%s %d" % [STAT_NAMES[stat], stats[stat]])
	return "  ".join(parts)


## A report read from the save has floats, not ints.
func friendly_result_text(result: Dictionary) -> String:
	var rival: Rival = game.championship.rivals.get(int(result["rival"]))
	var text := "Amistoso de %s contra %s: " % [dragon_name(int(result["dragon"])), rival.name if rival else "um Rival"]
	if result["walkover"]:
		return text + "derrota por W.O. Perdeu a aposta de %d." % int(result["bet"])
	match int(result["result"]):
		FightRules.X_WINS:
			return text + "vitória. Recebeu %d." % int(result["payout"])
		FightRules.DRAW:
			return text + "empate. A aposta de %d voltou." % int(result["bet"])
	return text + "derrota. Perdeu a aposta de %d." % int(result["bet"])
