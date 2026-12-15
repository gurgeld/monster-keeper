## A dragon of the ranch (vault/llm/Genoma.md, vault/llm/Stats.md). Resistances, bonus and power
## come from the genome: they are computed, never saved.
class_name Dragon
extends RefCounted

enum Sex { MALE, FEMALE }
## The meal of the week: the routine chooses it (vault/llm/Atributos de estado.md, Fome).
enum Meal { POOR, NORMAL, RICH }
## Ranges of the state attributes (vault/llm/Atributos de estado.md).
const MAX_FATIGUE := 100
const MAX_TENSION := 100
const MIN_MOTIVATION := -100
const MAX_MOTIVATION := 100
const MIN_HUNGER := -100
const MAX_HUNGER := 100

## Fixed ID in the game (the ID of its egg).
var id := 0
## Rolled at the hatch. The player can change it (vault/Fluxo de telas.md, Nascimento).
var name := ""
var sex := Sex.MALE
var genome: Genome
## The 6 trainable stats, in the order of TrainingRules.Stat.
var stats: Array[int] = []
## Weeks of life. A newborn is in week 0 (vault/llm/Vida do dragão.md).
var age := 0
## For now a dragon only rests (vault/Treino semanal.md, Semana e rotina).
var routine := Routine.new()
## State attributes: integers, 0 at birth (vault/llm/Atributos de estado.md).
var fatigue := 0
var tension := 0
var motivation := 0
## Positive = hungry, negative = well fed.
var hunger := 0
## The history of the matches: opponent ID -> {"won": a win ever, "last": FightRules result of the
## last match, seen from this dragon} (vault/llm/Atributos de estado.md, Motivação).
var encounters := {}
var wins := 0
## The places of the dragon in the competitions: {"competition" ("championship"), "year", "division",
## "place" (0 = 1st)} each. The memorial shows them.
var placements: Array[Dictionary] = []
## The Foco and the Guarda of the next fight (Duelist.STRIKE, BITE, FIRE, or FREE and OPEN). The player
## changes them; with no change, the dragon repeats the choice of its last fight (vault/llm/Batalha.md).
var focus := Duelist.FREE
var guard := Duelist.OPEN
## The last fights and the counts of the season (vault/llm/Batalha.md, Histórico das escolhas).
var history := FightHistory.new()
## Only a mother: the week of the gestation (1 to 9), or 0 with no gestation (vault/llm/Procriação.md).
var gestation_week := 0
## Only a mother: the egg of the gestation, fixed at the conception. null with no gestation.
var pregnancy: Egg
## Only a mother: weeks after the egg in which she cannot conceive.
var recovery_weeks := 0


## Genetic bonus of a trainable stat: the multiplier of its training (1.3 = 130%).
func bonus(stat: TrainingRules.Stat) -> float:
	return genome.bonus(Genome.RESISTANCE_COUNT + stat)


## The multiplier of the damage taken: 0 Res. Golpe, 1 Res. Mordida, 2 Res. Fogo.
func resistance(index: int) -> float:
	return genome.bonus(index)


func power() -> float:
	return genome.power()


## Fadiga, Tensão, Motivação and Fome from a state array of StateRules (StateRules.FATIGUE...).
func set_state(state: Array) -> void:
	fatigue = state[StateRules.FATIGUE]
	tension = state[StateRules.TENSION]
	motivation = state[StateRules.MOTIVATION]
	hunger = state[StateRules.HUNGER]


## The values a fight uses: stats, resistances and age (vault/llm/Batalha.md).
func duelist() -> Duelist:
	var resistances: Array[float] = []
	for index in Genome.RESISTANCE_COUNT:
		resistances.append(resistance(index))
	var duelist := Duelist.new(stats.duplicate(), resistances, age)
	duelist.focus = focus
	duelist.guard = guard
	duelist.name = name
	duelist.history = history
	return duelist


## Mean of the 6 trainable stats × age factor (vault/llm/Batalha.md, Vitalidade).
func vitality() -> float:
	return FightRules.vitality(duelist())


## The history of the matches against this opponent, or {} with no match yet.
func encounter_with(opponent_id: int) -> Dictionary:
	return encounters.get(opponent_id, {})


## result is a FightRules result seen from this dragon.
func record_encounter(opponent_id: int, result: int) -> void:
	var won: bool = encounter_with(opponent_id).get("won", false)
	encounters[opponent_id] = {"won": won or result == FightRules.X_WINS, "last": result}


## A copy of the dragon for the save. The genome goes as canonical text (vault/llm/Save.md).
func to_dict() -> Dictionary:
	return {
		"id": id,
		"name": name,
		"sex": sex,
		"genome": genome.to_text(),
		"stats": stats.duplicate(),
		"age": age,
		"fatigue": fatigue,
		"tension": tension,
		"motivation": motivation,
		"hunger": hunger,
		"encounters": encounters.keys().map(func(opponent: int) -> Dictionary:
			return {"opponent": opponent, "won": encounters[opponent]["won"], "last": encounters[opponent]["last"]}),
		"routine": routine.to_dict(),
		"wins": wins,
		"placements": placements.duplicate(true),
		"gestation_week": gestation_week,
		"pregnancy": pregnancy.to_dict() if pregnancy != null else null,
		"recovery_weeks": recovery_weeks,
		"focus": focus,
		"guard": guard,
		"history": history.to_dict(),
	}


static func from_dict(data: Dictionary) -> Dragon:
	var dragon := Dragon.new()
	dragon.id = int(data["id"])
	dragon.name = data["name"]
	dragon.sex = int(data["sex"]) as Sex
	dragon.genome = Genome.parse(data["genome"])
	dragon.stats.assign(data["stats"].map(func(value: Variant) -> int: return int(value)))
	dragon.age = int(data["age"])
	dragon.fatigue = int(data["fatigue"])
	dragon.tension = int(data["tension"])
	dragon.motivation = int(data["motivation"])
	dragon.hunger = int(data["hunger"])
	for encounter: Dictionary in data["encounters"]:
		dragon.encounters[int(encounter["opponent"])] = {"won": encounter["won"], "last": int(encounter["last"])}
	dragon.routine = Routine.from_dict(data["routine"])
	dragon.wins = int(data["wins"])
	dragon.placements.assign(placements_from(data["placements"]))
	# A save from before the breeding has no gestation and no recovery.
	dragon.gestation_week = int(data.get("gestation_week", 0))
	if data.get("pregnancy") != null:
		dragon.pregnancy = Egg.from_dict(data["pregnancy"])
	dragon.recovery_weeks = int(data.get("recovery_weeks", 0))
	dragon.focus = int(data["focus"])
	dragon.guard = int(data["guard"])
	dragon.history = FightHistory.from_dict(data["history"])
	return dragon


## The placements of a save, with whole numbers.
static func placements_from(list: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for placement: Dictionary in list:
		result.append({"competition": placement["competition"], "year": int(placement["year"]),
			"division": int(placement["division"]), "place": int(placement["place"])})
	return result


static func is_placement(placement: Variant) -> bool:
	return Game._has_whole_numbers(placement, ["year", "division", "place"]) and placement.get("competition") is String
