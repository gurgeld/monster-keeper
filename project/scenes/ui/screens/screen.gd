## The base of every screen. A screen draws itself in the content of the frame (Main) with its
## open(...) function; the frame calls it with Main.open_screen. The texts and the sections that
## more than 1 screen uses are here. The game, the report and the messages stay in the frame.
class_name Screen
extends RefCounted

## Group title → screen IDs, in the order of the "Mais" menu.
const MORE_GROUPS := {
	"Competir": ["championship", "imperial", "friendly"],
	"Rancho": ["shop", "eggs", "breeding", "slots"],
	"Registros": ["notebook", "memorial", "game"],
}
## Screen ID → title.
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
## Index = match of the Imperial.
const IMPERIAL_MATCH_NAMES: Array[String] = ["Quartas 1", "Quartas 2", "Quartas 3", "Quartas 4", "Semifinal 1",
	"Semifinal 2", "Disputa do 3º", "Final"]

var main: Main
var game: Game:
	get:
		return main.game
var content: VBoxContainer:
	get:
		return main.content
var last_report: Dictionary:
	get:
		return main.last_report
	set(value):
		main.last_report = value
var refusal: String:
	get:
		return main.refusal
	set(value):
		main.refusal = value
var result_text: String:
	get:
		return main.result_text
	set(value):
		main.result_text = value
var notice: String:
	get:
		return main.notice
	set(value):
		main.notice = value


func _init(frame: Main) -> void:
	main = frame


# --- Navigation and save ---

func clear_content() -> void:
	main.clear_content()


func save_now() -> void:
	main.save_now()


func show_week() -> void:
	main.open_screen("week")


func show_sheet(dragon_id: int) -> void:
	main.open_screen("sheet", [dragon_id])


func show_screen(screen: String) -> void:
	main.open_screen(screen)


# --- Components in the content ---

func add_label(text: String, font_size := 16, parent: Node = content) -> Label:
	return Components.label(parent, text, font_size)


func add_wrapping_label(text: String, row: HBoxContainer) -> Label:
	return Components.wrapping_label(row, text)


func add_button(text: String, on_pressed: Callable, parent: Node = content) -> Button:
	return Components.button(parent, text, on_pressed)


func add_options(names: Array[String], selected: int, parent: Node) -> OptionButton:
	return Components.options(parent, names, selected)


# --- Texts ---

## "Fadiga 40 → 52 — Tensão …": each state attribute at the start of the week and before the match of
## the week, the value the fight uses (vault/llm/Treino semanal.md, Ordem da semana (v0.5)).
static func state_change_text(state: Array, match_state: Array) -> String:
	var parts: Array[String] = []
	for i in STATE_NAMES.size():
		parts.append("%s %d → %d" % [STATE_NAMES[i], state[i], match_state[i]])
	return " — ".join(parts)


## The 4 state attributes of a dragon as bars: the value at the start of the week, the word, the colour
## of the level and the change until the match of the week. plan = game.week_plan(dragon.id).
func add_state_bars(dragon: Dragon, plan: Dictionary, parent: Node = content) -> void:
	var ranges := [[0, Dragon.MAX_FATIGUE], [0, Dragon.MAX_TENSION], [Dragon.MIN_MOTIVATION, Dragon.MAX_MOTIVATION],
		[Dragon.MIN_HUNGER, Dragon.MAX_HUNGER]]
	for i in STATE_NAMES.size():
		var value := int(plan["state"][i])
		var state := StateWords.describe(i, value, dragon.sex, game.rules)
		var bar := Components.state_bar(parent, "%s %d · %s" % [STATE_NAMES[i], value, state["word"]], value, ranges[i][0],
			ranges[i][1], state["kind"], StateWords.change_text(value, int(plan["match_state"][i])))
		Components.set_hint(bar, [STATE_NAMES[i]])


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


## The genes with a space between them, or a text for an empty genome.
func genome_display(genome: Genome) -> String:
	var text := genome.to_text()
	if text == "":
		return "nenhum gene"
	var genes := PackedStringArray()
	for i in range(0, text.length(), 2):
		genes.append(text.substr(i, 2))
	return " ".join(genes)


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


static func _training_names() -> Array[String]:
	var names: Array[String] = []
	for training: String in TrainingRules.Training.keys():
		names.append(STAT_NAMES[TrainingRules.Stat[training]] if TrainingRules.Stat.has(training) else "Geral")
	return names


## For example "Campeonato do ano 2: 1º lugar na Divisão C".
func placement_text(placement: Dictionary) -> String:
	if placement["competition"] == "imperial":
		return "Torneio Imperial do ano %d: %s" % [int(placement["year"]), Game.imperial_place_text(int(placement["place"]))]
	return "Campeonato do ano %d: %dº lugar na Divisão %s" % [int(placement["year"]), int(placement["place"]) + 1,
		game.rules.championship_rules.division_names[int(placement["division"])]]


## The gestation or the recovery of a mother, or "".
func breeding_state_text(dragon: Dragon) -> String:
	if dragon.gestation_week > 0:
		return "Grávida: semana %d de %d da gestação." % [dragon.gestation_week, game.rules.gestation_weeks]
	if dragon.recovery_weeks > 0:
		return "Recuperação: faltam %d semana(s)." % dragon.recovery_weeks
	return ""


func rival_vitality(rival: Rival) -> int:
	return roundi(FightRules.vitality(rival.duelist(game.rules.championship_rules.rival_age)))


func rival_stats_text(rival: Rival) -> String:
	var parts := PackedStringArray()
	for stat in STAT_NAMES.size():
		parts.append("%s %d" % [STAT_NAMES[stat], rival.stats[stat]])
	return "  ".join(parts)


## The name of a Rival, or the player with the entered dragon.
func competitor_name(id: int) -> String:
	if id != Championship.PLAYER:
		return game.championship.rivals[id].name
	var dragon_id: int = game.championship_entry.get("dragon", 0)
	return "Você (%s)" % dragon_name(dragon_id) if dragon_id != 0 else "Você"


## The name of a Rival with its kingdom, or the player with its dragon.
func imperial_competitor_name(id: int) -> String:
	if id == Championship.PLAYER:
		var dragon_id: int = game.imperial_entry.get("dragon", 0)
		return "Você (%s)" % dragon_name(dragon_id) if dragon_id != 0 else "Você"
	var rival: Rival = game.championship.rivals.get(id)
	return rival.name if rival else "Rival %d" % id


func counts_text(names: Array[String], counts: Array[int]) -> String:
	var parts := PackedStringArray()
	for index in names.size():
		parts.append("%s %d" % [names[index], counts[index]])
	return ", ".join(parts)


# --- Sections ---

## Shows the refusal (or the result) of the last command once.
func show_refusal() -> void:
	if refusal != "":
		add_label(refusal).theme_type_variation = &"WarningLabel"
		refusal = ""
	if result_text != "":
		add_label(result_text).theme_type_variation = &"GoodLabel"
		result_text = ""


func show_save_warnings() -> void:
	if not OS.is_userfs_persistent():
		add_warning("Atenção: este navegador pode não guardar o save (ex.: aba anônima). Use Exportar na tela Jogo.")
	if notice != "":
		add_warning(notice)
		notice = ""


## A save warning (save com defeito, save antigo…) in a warning card.
func add_warning(text: String) -> void:
	Components.kind_label(Components.card(content, Components.Kind.WARNING), text, Components.Kind.WARNING)


## An egg with the bonus of each stat and the power of its 2 parents. The genome of the egg and
## the genes of the parents stay hidden (vault/llm/Ovo.md, O que o jogador vê).
func add_egg(egg: Egg, title: String, parent: Node = content) -> void:
	add_label(title, 20, parent)
	if egg.father == null:
		add_label("Pai: —   Mãe: —", 16, parent)
		return
	for genome: Genome in [egg.father, egg.mother]:
		var role := "Pai" if genome == egg.father else "Mãe"
		add_label("%s: %s — %s" % [role, power_text(genome), bonus_text(genome)], 16, parent)
		add_label("      %s" % resistance_text(genome), 16, parent)


## Final stats, wins and placements of a dead dragon.
func add_memorial_record(record: Dictionary, parent: Node) -> void:
	var stats := PackedStringArray()
	for stat in STAT_NAMES.size():
		stats.append("%s %d" % [STAT_NAMES[stat], int(record["stats"][stat])])
	add_label("  ".join(stats), 16, parent)
	add_label("Vitórias %d" % int(record["wins"]), 16, parent)
	for placement: Dictionary in record["placements"]:
		add_label(placement_text(placement), 16, parent)


## The Poder, the Vitalidade, the stats and the resistances of a Rival, with their hints.
func add_rival_summary(rival: Rival, parent: Node = content) -> void:
	Components.set_hint(add_label("%s — Vitalidade %d" % [power_text(rival.genome), rival_vitality(rival)], 16, parent),
		["Poder", "Vitalidade", "Rounds2die"])
	Components.set_hint(add_label(rival_stats_text(rival), 14, parent), ["Stat"])
	Components.set_hint(add_label(resistance_text(rival.genome), 14, parent), ["Resistência"])


## The Foco and the Guarda of the next fights of the dragon (vault/llm/Batalha.md, Foco e Guarda),
## in a card. The player can change them until the click that passes the week of the fight.
func add_fight_choice(dragon_id: int, redraw: Callable, parent: Node = content) -> void:
	var dragon := game.dragon_of(dragon_id)
	var box := Components.card(parent)
	Components.set_hint(add_label("Foco e Guarda de %s" % dragon.name, 20, box), ["Foco", "Guarda", "Rounds2die"])
	var row := HBoxContainer.new()
	box.add_child(row)
	Components.term(row, "Foco:", "Foco")
	var focus := add_options(FOCUS_NAMES, dragon.focus, row)
	Components.term(row, "Guarda:", "Guarda")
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
	Components.term(parent, "Histórico de %s" % title, "Histórico", 20)
	if history.recent.is_empty():
		add_label("Nenhuma luta.", 14, parent)
	for fight: Dictionary in history.recent:
		add_label("Contra %s: Foco %s, Guarda %s — %s" % [fight["opponent"], FOCUS_NAMES[fight["focus"]],
			GUARD_NAMES[fight["guard"]], RESULT_NAMES[fight["result"]]], 14, parent)
	Components.term(parent, "Na temporada — Foco: %s" % counts_text(FOCUS_NAMES, history.focus_counts), "Foco", 14)
	Components.term(parent, "Guarda: %s" % counts_text(GUARD_NAMES, history.guard_counts), "Guarda", 14)


## The history of the dragon and the one of its opponent, side by side in 2 panels of the same width
## (vault/llm/Batalha.md).
func add_histories(dragon_id: int, rival: Rival, parent: Node = content) -> void:
	var dragon := game.dragon_of(dragon_id)
	var row := HBoxContainer.new()
	parent.add_child(row)
	for side: Array in [[dragon.name, dragon.history], [rival.name, rival.history]]:
		var box := Components.card(row)
		box.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_history(side[0], side[1], box)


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


# --- Commands of more than 1 screen ---

## Renames, then redraws the screen that sent the command (with the refusal, if any).
func on_rename(dragon_id: int, new_name: String, then: Callable) -> void:
	refusal = game.rename(dragon_id, new_name)
	if refusal == "":
		save_now()
	then.call()
	show_refusal()


## The sale cannot be undone, so it asks first. then redraws the screen that sent it.
func on_sell_dragon(dragon_id: int, then: Callable) -> void:
	var dragon := game.dragon_of(dragon_id)
	var text := "Vender %s por %d? O dragão sai do rancho." % [dragon.name, game.dragon_sale_price(dragon)]
	if game.sale_warning(dragon_id) != "":
		text += " " + game.sale_warning(dragon_id)
	Components.confirm(main, text,
		func() -> void:
			refusal = game.sell_dragon(dragon_id)
			if refusal == "":
				save_now()
			then.call(), "Vender")
