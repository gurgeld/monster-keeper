## The frame of the screens (vault/Fluxo de telas.md): the shared state (the game, the save, the
## report of the last week) and the screen in the content. Each screen is a script in
## scenes/ui/screens; the common pieces are in scenes/ui/components.gd. The UI is built in code.
## It has no game rules.
class_name Main
extends Control

const RULES_PATH := "res://data/rules.tres"
## Screen ID → script. The "Mais" menu is Screen.SCREENS.
var screen_scripts := {
	"week": WeekScreen,
	"sheet": SheetScreen,
	"rival": RivalScreen,
	"championship": ChampionshipScreen,
	"imperial": ImperialScreen,
	"friendly": FriendlyScreen,
	"shop": ShopScreen,
	"eggs": EggsScreen,
	"notebook": NotebookScreen,
	"slots": SlotsScreen,
	"breeding": BreedingScreen,
	"memorial": MemorialScreen,
	"game": GameScreen,
}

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
## Screen ID → Screen. One of each, made when it first opens, so a screen keeps its choices
## (e.g. the kingdom of the Campeonato) between visits.
var screens := {}

@onready var content: VBoxContainer = $Margin/Scroll/Content


func _ready() -> void:
	theme = Theme.new()
	theme.default_font_size = 16 * Components.FONT_SCALE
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
		(screen("game") as GameScreen).show_blocked(result["error"])
		return
	load_save(result["data"])
	if result["used_backup"]:
		notice = "O save principal estava com defeito. O jogo abriu a cópia anterior."
	open_screen("week")


## "v0.4": the version in the project settings (application/config/version).
static func version_text() -> String:
	return "v%s" % ProjectSettings.get_setting("application/config/version")


## The version in the bottom-right corner. It is not in the content, so it stays on every screen.
func add_version_label() -> void:
	var label := Label.new()
	label.text = version_text()
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 8)
	label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


## Opens a screen by its ID with the arguments of its open function: the sheet and the Rival take
## [id], the Campeonato takes an optional [kingdom] and the Amistoso an optional [dragon_id].
func open_screen(screen_id: String, args := []) -> void:
	screen(screen_id).callv("open", args)


func screen(screen_id: String) -> Screen:
	if not screens.has(screen_id):
		screens[screen_id] = screen_scripts[screen_id].new(self)
	return screens[screen_id]


func clear_content() -> void:
	for child in content.get_children():
		child.queue_free()


# --- Save (vault/llm/Save.md) ---

func start_new_game() -> void:
	# The game seed is rolled with no choice by the player.
	game = Game.start(load(RULES_PATH) as GameRules, randi())
	last_report = {}
	save_now()
	open_screen("week")


func load_save(data: Dictionary) -> void:
	game = Game.from_dict(data["game"], load(RULES_PATH) as GameRules)
	last_report = data["report"]


## Call after each week and each immediate action. There is no save button.
func save_now() -> void:
	var error := store.write(SaveFormat.make(game, last_report))
	if error != OK:
		notice = "O jogo não conseguiu salvar (erro %d)." % error
