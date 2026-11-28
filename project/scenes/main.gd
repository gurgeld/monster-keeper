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
const SEX_NAMES := {Monster.Sex.MALE: "Macho", Monster.Sex.FEMALE: "Fêmea"}
## Screens that the "Mais" menu does not show (vault/Fluxo de telas.md).
const NOT_IN_MENU: Array[String] = ["incubation"]
const MUSIC_NAMES: Array[String] = ["Ninar", "Marcha", "Tambores", "Harpa"]
const TEMPERATURE_NAMES: Array[String] = ["Muito frio", "Frio", "Morno", "Quente", "Muito quente"]
const HUMIDITY_NAMES: Array[String] = ["Muito seco", "Seco", "Médio", "Úmido", "Muito úmido"]
const ASPECT_ORIGINS: Array[String] = ["incubação", "mãe", "pai"]
const UNDEFINED_COLOR := Color.GRAY

var game: Game
var last_report := {}
## Text of the last refused command, shown on the screen that sent it.
var refusal := ""

@onready var content: VBoxContainer = $Margin/Scroll/Content


func _ready() -> void:
	# The game seed is rolled with no choice by the player.
	game = Game.new(load(RULES_PATH) as GameRules, randi())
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
	add_label("Dinheiro: %d   Vagas: %d" % [game.money, game.slots])

	if not last_report.is_empty():
		add_label("O que aconteceu", 22)
		add_label("A semana %d passou." % last_report["week"])
		if last_report["shop_refreshed"]:
			add_label("A loja trocou os ovos.")
		if last_report["free_egg"]:
			add_label("Sem monstro, sem ovo e sem dinheiro: você recebeu um ovo grátis.")
		for monster_id: int in last_report["births"]:
			add_birth_card(monster_id)

	add_label("Pendências", 22)
	for item: Dictionary in game.pending():
		var row := HBoxContainer.new()
		content.add_child(row)
		var label := add_label(item["text"], 16, row)
		if item.get("highlight", false):
			label.add_theme_color_override("font_color", Color.GOLD)
		add_button(SCREENS[item["screen"]], show_screen.bind(item["screen"]), row)

	add_button("Passar 1 semana", on_advance_week).grab_focus()

	add_label("Mais", 22)
	var more := HFlowContainer.new()
	content.add_child(more)
	for screen: String in SCREENS:
		if not screen in NOT_IN_MENU:
			add_button(SCREENS[screen], show_screen.bind(screen), more)


func on_advance_week() -> void:
	last_report = game.advance_week()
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
	show_shop()


func on_sell_egg(egg_id: int) -> void:
	refusal = game.sell_egg(egg_id)
	show_eggs()


# --- Incubation and birth ---

## First step of the incubation: cast the word (vault/Fluxo de telas.md, Incubação).
## The word study comes with the word notebook, so only "Lançar sem estudar" exists for now.
func show_cast_word(egg_id: int) -> void:
	clear_content()
	add_label("Lançar a palavra", 28)
	add_label("Digite uma palavra de 3 a 7 letras. Ela não muda depois.")
	show_refusal()
	var field := LineEdit.new()
	field.placeholder_text = "palavra"
	field.max_length = 7
	content.add_child(field)
	add_label("Efeito desconhecido.")
	add_button("Lançar sem estudar", func() -> void: on_cast_word(egg_id, field.text))
	add_button("Voltar", show_eggs)
	field.grab_focus()


func on_cast_word(egg_id: int, word: String) -> void:
	refusal = game.start_incubation(egg_id, word)
	if refusal == "":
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


func on_rename(monster_id: int, new_name: String) -> void:
	refusal = game.rename(monster_id, new_name)
	show_week()
	show_refusal()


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
	clear_content()
	add_label(SCREENS[screen], 28)
	add_label("Esta tela ainda está vazia.")
	add_button("Voltar", show_week).grab_focus()
