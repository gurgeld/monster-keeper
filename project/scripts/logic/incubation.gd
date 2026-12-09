## One egg in incubation: the word and the values of the scale (vault/llm/Personalidade.md).
class_name Incubation
extends RefCounted

var egg: Egg
## Normalized word, cast at the start. It cannot change (vault/llm/Palavra.md).
var word: String
## Word strength fixed at the start: wear ^ (previous uses).
var word_strength: float
## Weeks that passed in incubation.
var weeks_done := 0
var music: int
## From 0 to GameRules.incubation_grid_size - 1.
var temperature: int
var humidity: int
## The player can make 1 adjustment per week.
var adjusted := false
## Aspect ID of the values of the last week that passed. "" = Indefinido.
## Empty until the first week passes (weeks_done == 0).
var last_result := ""


func to_dict() -> Dictionary:
	return {
		"egg": egg.to_dict(),
		"word": word,
		"word_strength": SaveFormat.floats_to_text([word_strength])[0],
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
	incubation.word_strength = SaveFormat.text_to_floats([data["word_strength"]])[0]
	incubation.weeks_done = int(data["weeks_done"])
	incubation.music = int(data["music"])
	incubation.temperature = int(data["temperature"])
	incubation.humidity = int(data["humidity"])
	incubation.adjusted = bool(data["adjusted"])
	incubation.last_result = data["last_result"]
	return incubation
