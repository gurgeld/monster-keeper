## The save file as text: version check, migration and validation (vault/llm/Save.md).
## It does not touch files, so it is testable with no disk and no UI.
class_name SaveFormat
extends RefCounted

## NEWER and CANNOT_MIGRATE block the save: the game does not open it and does not change it.
## INVALID is a broken file: the store tries the backup.
enum Status { OK, NEWER, INVALID, CANNOT_MIGRATE }

const CURRENT_VERSION := 2
## Version 1 is the old design (monsters with breeds). It cannot become a dragon save
## (vault/llm/Save.md, Migração impossível).
const OLD_DESIGN_TEXT := "Este save é do design antigo (monstros com raças) e não abre nesta versão do jogo."


## migrations()[i] takes a save from version i + 1 to version i + 2. A step that cannot
## migrate returns a String with the reason (or null).
## Add one function here each time CURRENT_VERSION goes up.
static func migrations() -> Array[Callable]:
	return [func(_data: Dictionary) -> Variant: return OLD_DESIGN_TEXT]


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


## Godot's JSON keeps only 16 digits of a float, so a float can change after a load.
## The save keeps the 64 bits of each float as text instead (vault/llm/Save.md).
static func floats_to_text(values: Array[float]) -> Array[String]:
	var bytes := PackedByteArray()
	bytes.resize(8)
	var texts: Array[String] = []
	for value in values:
		bytes.encode_double(0, value)
		texts.append(str(bytes.decode_s64(0)))
	return texts


static func text_to_floats(texts: Array) -> Array[float]:
	var bytes := PackedByteArray()
	bytes.resize(8)
	var values: Array[float] = []
	for text: String in texts:
		bytes.encode_s64(0, text.to_int())
		values.append(bytes.decode_double(0))
	return values
