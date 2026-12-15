## A dragon of the world that competes in the Campeonato (vault/llm/Rivais.md). It has no state
## attributes, does not age, does not eat and does not breed.
class_name Rival
extends RefCounted

## Fixed ID in the Campeonato (its own count, not the IDs of the ranch).
var id := 0
## Unique in the world.
var name := ""
var genome: Genome
## The 6 trainable stats, in the order of TrainingRules.Stat.
var stats: Array[int] = []
## Seasons it plays before it retires.
var career := 0
## Seasons it finished.
var seasons := 0
## The last fights and the counts of the season (vault/llm/Batalha.md, Histórico das escolhas).
var history := FightHistory.new()


## The values a fight uses, with the fixed age of a Rival and Fadiga and Tensão 0.
func duelist(age: int) -> Duelist:
	var resistances: Array[float] = []
	for index in Genome.RESISTANCE_COUNT:
		resistances.append(genome.bonus(index))
	var duelist := Duelist.new(stats.duplicate(), resistances, age)
	duelist.name = name
	duelist.history = history
	return duelist


func bonus() -> Array[float]:
	var result: Array[float] = []
	for stat in TrainingRules.Stat.size():
		result.append(genome.bonus(Genome.RESISTANCE_COUNT + stat))
	return result


func to_dict() -> Dictionary:
	return {"id": id, "name": name, "genome": genome.to_text(), "stats": stats.duplicate(), "career": career,
		"seasons": seasons, "history": history.to_dict()}


static func from_dict(data: Dictionary) -> Rival:
	var rival := Rival.new()
	rival.id = int(data["id"])
	rival.name = data["name"]
	rival.genome = Genome.parse(data["genome"])
	rival.stats.assign(data["stats"].map(func(value: Variant) -> int: return int(value)))
	rival.career = int(data["career"])
	rival.seasons = int(data["seasons"])
	rival.history = FightHistory.from_dict(data["history"])
	return rival
