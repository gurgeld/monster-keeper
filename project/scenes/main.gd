## Prototype screens, version 3: the Week screen and the "Mais" menu (vault/Fluxo de telas.md).
## The UI is built in code because it is temporary. It has no game rules.
extends Control

const RULES_PATH := "res://data/rules.tres"
## Screen ID → title. The screens are empty for now.
const SCREENS := {
	"shop": "Loja",
	"eggs": "Ovos",
	"calendar": "Calendário",
	"breeding": "Procriação",
	"words": "Caderno de palavras",
	"slots": "Vagas e venda",
	"memorial": "Memorial",
	"game": "Jogo",
}
const STAT_SHORT_NAMES: Array[String] = ["Vid", "For", "Int", "Pre", "Vel", "Def"]
const SEX_NAMES := {Monster.Sex.MALE: "Macho", Monster.Sex.FEMALE: "Fêmea"}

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

	add_label("Pendências", 22)
	for item: Dictionary in game.pending():
		var row := HBoxContainer.new()
		content.add_child(row)
		add_label(item["text"], 16, row)
		add_button(SCREENS[item["screen"]], show_screen.bind(item["screen"]), row)

	add_button("Passar 1 semana", on_advance_week).grab_focus()

	add_label("Mais", 22)
	var more := HFlowContainer.new()
	content.add_child(more)
	for screen: String in SCREENS:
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
	if game.eggs.is_empty():
		add_label("Você não tem ovos guardados.")
	for egg in game.eggs:
		add_egg(egg, "%s %s" % [egg.breed.name, SEX_NAMES[egg.sex]])
		add_button("Vender por %d" % game.rules.egg_sale_price(egg.price), on_sell_egg.bind(egg.id))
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


# --- Other screens (empty for now) ---

func show_screen(screen: String) -> void:
	if screen == "shop":
		show_shop()
		return
	if screen == "eggs":
		show_eggs()
		return
	clear_content()
	add_label(SCREENS[screen], 28)
	add_label("Esta tela ainda está vazia.")
	add_button("Voltar", show_week).grab_focus()
