## The save file as text: version check, migration and validation (vault/llm/Save.md).
## It does not touch files, so it is testable with no disk and no UI.
class_name SaveFormat
extends RefCounted

## NEWER and CANNOT_MIGRATE block the save: the game does not open it and does not change it.
## INVALID is a broken file: the store tries the backup.
enum Status { OK, NEWER, INVALID, CANNOT_MIGRATE }

const CURRENT_VERSION := 11
## Version 1 is the old design (monsters with breeds). It cannot become a dragon save
## (vault/llm/Save.md, Migração impossível).
const OLD_DESIGN_TEXT := "Este save é do design antigo e não abre nesta versão do jogo."
## Version 2 is from before the December changes (spec #78): old saves stop working.
const BEFORE_DECEMBER_TEXT := "Este save é de antes das mudanças de dezembro e não abre nesta versão do jogo."


## migrations()[i] takes a save from version i + 1 to version i + 2. A step that cannot
## migrate returns a String with the reason (or null).
## Add one function here each time CURRENT_VERSION goes up.
static func migrations() -> Array[Callable]:
	return [func(_data: Dictionary) -> Variant: return OLD_DESIGN_TEXT,
		func(_data: Dictionary) -> Variant: return BEFORE_DECEMBER_TEXT,
		_add_starting_egg_choice,
		_rules_at_least,
		_meal_in_the_routine,
		_friendly_marks,
		_starting_dragon,
		_free_and_open,
		_empty_history,
		_rival_temperament]


## 3 -> 4: a save from before the starting egg does not show the choice (vault/llm/Ovo.md, Ovo inicial).
static func _add_starting_egg_choice(data: Dictionary) -> Variant:
	if data.get("game") is Dictionary:
		data["game"]["starting_egg_chosen"] = true
	return data


## 4 -> 5: a routine rule had no comparator and meant "N or more" (v0.4, issue #96).
static func _rules_at_least(data: Dictionary) -> Variant:
	var game: Variant = data.get("game")
	if not game is Dictionary:
		return data
	var routines: Array = []
	for dragon: Variant in game.get("dragons", []):
		if dragon is Dictionary and dragon.get("routine") is Dictionary:
			routines.append(dragon["routine"])
	routines.append_array(game.get("templates", []))
	for routine: Variant in routines:
		if routine is Dictionary and routine.get("rules") is Array:
			for rule: Variant in routine["rules"]:
				if rule is Dictionary and not rule.has("comparator"):
					rule["comparator"] = Routine.Comparator.GE
	return data


## 5 -> 6: the meal of a dragon becomes the "senão" of its routine, with no meal rules; a template gets
## "senão: Refeição normal" (v0.4, issue #97).
static func _meal_in_the_routine(data: Dictionary) -> Variant:
	var game: Variant = data.get("game")
	if not game is Dictionary:
		return data
	for dragon: Variant in game.get("dragons", []):
		if dragon is Dictionary and dragon.get("routine") is Dictionary:
			dragon["routine"]["meal_rules"] = []
			dragon["routine"]["default_meal"] = dragon.get("meal", Dragon.Meal.NORMAL)
			dragon.erase("meal")
	for template: Variant in game.get("templates", []):
		if template is Dictionary:
			template["meal_rules"] = []
			template["default_meal"] = Dragon.Meal.NORMAL
	return data


## 6 -> 7: a mark for the Amistoso can come before its week, with no "rival" yet (v0.4, issue #100).
## A version 6 Amistoso is confirmed in its week with its opponent: it stays as it is.
static func _friendly_marks(data: Dictionary) -> Variant:
	return data


## 7 -> 8: the starting dragon takes the place of the choice of the starting egg (v0.5, issue #104,
## vault/llm/Ovo.md, Dragão inicial). A save still waiting for the choice gets the starting dragon.
static func _starting_dragon(data: Dictionary) -> Variant:
	var game: Variant = data.get("game")
	if not game is Dictionary:
		return data
	if game.get("starting_egg_chosen", true) == false and game.get("dragons") is Array \
			and Game._is_whole_number(game.get("next_entity_id")):
		# The Ignis of v0.5, frozen here: a later change of data/rules.tres must not change an old migration.
		var rules := GameRules.new()
		rules.starting_dragon_name = "Ignis"
		rules.starting_dragon_genome = "0a0h1e1h"
		rules.starting_dragon_stats = [175, 199, 175, 175, 203, 175] as Array[int]
		rules.starting_dragon_age = 50
		var dragon_id := int(game["next_entity_id"])
		game["dragons"].append(Game.starting_dragon(rules, dragon_id).to_dict())
		game["next_entity_id"] = dragon_id + 1
	game.erase("starting_egg_chosen")
	return data


## 8 -> 9: a dragon fights with Livre and Aberta until the player chooses (v0.5, issue #111).
static func _free_and_open(data: Dictionary) -> Variant:
	var game: Variant = data.get("game")
	if not game is Dictionary:
		return data
	for dragon: Variant in game.get("dragons", []):
		if dragon is Dictionary:
			dragon["focus"] = Duelist.FREE
			dragon["guard"] = Duelist.OPEN
	return data


## 9 -> 10: every dragon and Rival gets an empty history of fights (v0.5, issue #112).
static func _empty_history(data: Dictionary) -> Variant:
	var game: Variant = data.get("game")
	if not game is Dictionary:
		return data
	var owners: Array = game.get("dragons", []).duplicate()
	if game.get("championship") is Dictionary:
		owners.append_array(game["championship"].get("rivals", []))
	for owner: Variant in owners:
		if owner is Dictionary:
			owner["history"] = FightHistory.new().to_dict()
	return data


## 10 -> 11: each Rival gets the temperament of its seed, as at birth (v0.5, issue #113).
static func _rival_temperament(data: Dictionary) -> Variant:
	var game: Variant = data.get("game")
	if not (game is Dictionary and game.get("championship") is Dictionary and Game._is_number_text(game.get("game_seed"))):
		return data
	for rival: Variant in game["championship"].get("rivals", []):
		if rival is Dictionary and Game._is_whole_number(rival.get("id")):
			rival["temperament"] = Rival.roll_temperament(String(game["game_seed"]).to_int(), int(rival["id"]))
	return data


## The save of a game: the state and the week report the player did not see yet.
static func make(game: Game, report: Dictionary) -> Dictionary:
	return {"save_version": CURRENT_VERSION, "game": game.to_dict(), "report": report}


## Returns {"status": Status, "data": Dictionary, "from_version": int, "error": String}.
## data is at current_version only when status is OK.
static func parse(text: String, current_version := CURRENT_VERSION,
		steps: Array[Callable] = migrations()) -> Dictionary:
	# JSON.parse (not parse_string) does not print an engine error for bad text.
	var json := JSON.new()
	var data: Variant = json.data if json.parse(text) == OK else null
	if not data is Dictionary:
		return _result(Status.INVALID, {}, 0, "O arquivo não é um save.")
	var version: Variant = data.get("save_version")
	if not (version is float or version is int) or int(version) < 1 or int(version) != version:
		return _result(Status.INVALID, {}, 0, "O save não tem uma versão válida.")
	var from_version := int(version)
	if from_version > current_version:
		return _result(Status.NEWER, {}, from_version,
			"Este save é de uma versão mais nova do jogo (%d)." % from_version)
	for v: int in range(from_version, current_version):
		data = steps[v - 1].call(data)
		if not data is Dictionary:
			return _result(Status.CANNOT_MIGRATE, {}, from_version, data if data is String
				else "Não foi possível levar o save da versão %d para a %d." % [v, v + 1])
	data["save_version"] = current_version
	var error := ""
	if not data.get("game") is Dictionary or not data.get("report") is Dictionary:
		error = "O save não tem a partida ou o relatório."
	else:
		error = Game.dict_error(data["game"])
		if error == "":
			error = Game.report_error(data["report"])
	if error == "":
		return _result(Status.OK, data, from_version, "")
	# An old save that is invalid after the migration is blocked, not treated as a broken file.
	var status := Status.CANNOT_MIGRATE if from_version < current_version else Status.INVALID
	return _result(status, {}, from_version, error)


static func _result(status: Status, data: Dictionary, from_version: int, error: String) -> Dictionary:
	return {"status": status, "data": data, "from_version": from_version, "error": error}

