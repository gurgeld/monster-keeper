## The save files on disk: the only part of the game that writes them (vault/llm/Save.md).
## On the web, user:// is in the browser's IndexedDB (vault/Exportação web.md).
class_name SaveStore
extends RefCounted

const MAIN_FILE := "save.json"
## The save before the last write. It is used when the main file is invalid,
## for example when the tab closed during the write.
const BACKUP_FILE := "save.backup.json"
## A copy of a save before its migration. %d is the version of the copy.
const PRE_MIGRATION_FILE := "save.v%d.json"

var dir: String
var current_version: int
var steps: Array[Callable]


func _init(save_dir := "user://", version := SaveFormat.CURRENT_VERSION,
		migration_steps: Array[Callable] = SaveFormat.migrations()) -> void:
	dir = save_dir
	current_version = version
	steps = migration_steps


## First the main file becomes the backup, then the new save becomes the main file.
## A broken main file does not become the backup: the good backup stays.
func write(data: Dictionary) -> Error:
	var main_text := _read_text(MAIN_FILE)
	if main_text != "" and _parse(main_text)["status"] != SaveFormat.Status.INVALID:
		DirAccess.remove_absolute(dir + BACKUP_FILE)
		DirAccess.rename_absolute(dir + MAIN_FILE, dir + BACKUP_FILE)
	var file := FileAccess.open(dir + MAIN_FILE, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	# Closing the file starts the copy to IndexedDB on the web.
	file.close()
	return OK


## The SaveFormat.parse result, plus "found" (false if there is no save) and
## "used_backup" (true if the main file was invalid and the backup opened).
## It never changes the main file or the backup.
func read() -> Dictionary:
	var main_text := _read_text(MAIN_FILE)
	var backup_text := _read_text(BACKUP_FILE)
	if main_text == "" and backup_text == "":
		return {"found": false, "used_backup": false}

	var result := _parse(main_text)
	result["used_backup"] = false
	# Only a broken main file falls back. A blocked one (newer, or cannot migrate)
	# must not fall back to the older backup:
	# the next write would put the older save over it.
	if result["status"] == SaveFormat.Status.INVALID and backup_text != "":
		var backup_result := _parse(backup_text)
		if backup_result["status"] == SaveFormat.Status.OK:
			result = backup_result
			result["used_backup"] = true
			main_text = backup_text

	# A save that cannot migrate is copied too: the game starts a new game over it (spec #78).
	if result["status"] in [SaveFormat.Status.OK, SaveFormat.Status.CANNOT_MIGRATE] \
			and result["from_version"] < current_version:
		var copy := FileAccess.open(dir + PRE_MIGRATION_FILE % result["from_version"], FileAccess.WRITE)
		if copy != null:
			copy.store_string(main_text)
			copy.close()
	result["found"] = true
	return result


## The text of the main file (or of the backup, if there is no main file), for Export.
func raw_text() -> String:
	var text := _read_text(MAIN_FILE)
	return text if text != "" else _read_text(BACKUP_FILE)


func _parse(text: String) -> Dictionary:
	return SaveFormat.parse(text, current_version, steps)


func _read_text(file_name: String) -> String:
	if not FileAccess.file_exists(dir + file_name):
		return ""
	return FileAccess.get_file_as_string(dir + file_name)
