## One egg in incubation: the word and the values of the scale (vault/Personalidade.md).
class_name Incubation
extends RefCounted

## Temperature and humidity go from 0 to GRID_SIZE - 1. They start in the middle.
const GRID_SIZE := 5
const MUSIC_COUNT := 4

var egg: Egg
## Normalized word, cast at the start. It cannot change (vault/Palavra.md).
var word: String
## Word strength fixed at the start: wear ^ (previous uses).
var word_strength: float
## Weeks that passed in incubation.
var weeks_done := 0
var music: int
var temperature := 2
var humidity := 2
## The player can make 1 adjustment per week.
var adjusted := false
## Aspect ID of the values of the last week that passed. "" = Indefinido.
## Empty until the first week passes (weeks_done == 0).
var last_result := ""


func to_dict() -> Dictionary:
	return {
		"egg": egg.to_dict(),
		"word": word,
		"word_strength": Monster._floats_to_text([word_strength])[0],
		"weeks_done": weeks_done,
		"music": music,
		"temperature": temperature,
		"humidity": humidity,
		"adjusted": adjusted,
		"last_result": last_result,
	}


static func from_dict(data: Dictionary, rules: GameRules) -> Incubation:
	var incubation := Incubation.new()
	incubation.egg = Egg.from_dict(data["egg"], rules)
	incubation.word = data["word"]
	incubation.word_strength = Monster._text_to_floats([data["word_strength"]])[0]
	incubation.weeks_done = int(data["weeks_done"])
	incubation.music = int(data["music"])
	incubation.temperature = int(data["temperature"])
	incubation.humidity = int(data["humidity"])
	incubation.adjusted = bool(data["adjusted"])
	incubation.last_result = data["last_result"]
	return incubation
