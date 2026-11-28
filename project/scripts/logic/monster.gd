## A monster: its breed, its genes, its growth rates and its current stats.
class_name Monster
extends Resource

enum Stat { LIFE, POWER, INTELLIGENCE, SKILL, SPEED, DEFENSE }
enum Sex { MALE, FEMALE }
const STAT_COUNT := 6
## Training rules (vault/Treino semanal.md).
const TRAINING_BASE_GAIN := 10.0
const FATIGUE_PER_TRAINING := 20
const FATIGUE_RECOVERED_BY_REST := 40
const MAX_FATIGUE := 100
const MAX_STAT := 999
## Stress rules (vault/Atributos de estado.md, Estresse).
const STRESS_FATIGUE_LIMIT := 60
const STRESS_FROM_HARD_TRAINING := 10
const STRESS_REMOVED_BY_REST := 10
const MAX_STRESS := 100

## Fixed ID in the game (the ID of its egg). 0 for fictitious parents.
@export var id: int = 0
## Rolled at the hatch. The player can change it (vault/Fluxo de telas.md, Nascimento).
@export var name: String = ""
@export var breed: Breed
@export var sex: Sex = Sex.MALE
## Two alleles per stat (vault/Procriação.md). Hidden from the player.
@export var alleles_a: Array[float] = []
@export var alleles_b: Array[float] = []
## Final growth rates: allele mean plus the word modifier.
@export var growth_rates: Array[float] = []
@export var stats: Array[int] = []
@export var fatigue: int = 0
## 3 different aspects, none opposite to another (vault/Personalidade.md).
## A hatched monster keeps the origin in the order: incubation, mother, father.
@export var aspects: Array[Aspect] = []
## Normalized word cast on the egg, and its strength at the cast. The strength never changes
## after the hatch (vault/Palavra.md, Desgaste). "" for fictitious parents.
@export var word: String = ""
@export var word_strength: float = 1.0
## 0 to 100. Starts at 0 and is not inherited (vault/Atributos de estado.md).
@export var stress: int = 0
## Weeks of life. A newborn is in week 1 (vault/Treino semanal.md, Tempo de vida).
@export var age: int = 1
## Indexes of the breed skills the monster unlocked. A skill never locks again, even if the stat
## falls in old age (vault/Raças.md, Habilidade liberada).
@export var unlocked_skills: Array[int] = []
var routine := Routine.new()
## Index in GameRules.tournament_levels. Every monster starts in the Regional (vault/Progressão.md, Níveis).
@export var level: int = 0
## Fights won and tournaments won (vault/Treino semanal.md, Tempo de vida).
@export var wins: int = 0
@export var titles: int = 0
## The game suggests it at the next entry (vault/Batalha.md, Estratégia).
@export var last_strategy: Battle.Strategy = Battle.Strategy.BALANCED
## Only for a mother (vault/Procriação.md): the gestation weeks left, with the week to play
## (0 = not pregnant), the egg fixed at the conception, and the recovery weeks left after the egg.
@export var gestation_left: int = 0
var gestation_egg: Egg = null
@export var recovery_left: int = 0


## Trains one stat and returns how much it went up (vault/Treino semanal.md, Números das fases).
## phase_factor comes from the age phase. The fatigue before the training sets the gain and the stress.
func train(stat: Stat, phase_factor := 1.0) -> int:
	var fatigue_factor := 1.0 - fatigue / 200.0
	var aspect_factor := 1.0
	var fatigue_added := FATIGUE_PER_TRAINING
	for aspect in aspects:
		aspect_factor += aspect.training_gain
		fatigue_added += aspect.training_fatigue_added
	var gain := roundi(TRAINING_BASE_GAIN * growth_rates[stat] * fatigue_factor * aspect_factor * phase_factor)
	var old_value := stats[stat]
	stats[stat] = mini(old_value + gain, MAX_STAT)
	if fatigue >= STRESS_FATIGUE_LIMIT:
		change_stress(STRESS_FROM_HARD_TRAINING)
	fatigue = clampi(fatigue + fatigue_added, 0, MAX_FATIGUE)
	return stats[stat] - old_value


func rest() -> void:
	var removed := FATIGUE_RECOVERED_BY_REST
	for aspect in aspects:
		removed += aspect.rest_fatigue_removed
	fatigue = clampi(fatigue - removed, 0, MAX_FATIGUE)
	change_stress(-STRESS_REMOVED_BY_REST)


## Adds a stress change from any source. The aspects multiply the size of the change:
## stress_up for a rise, stress_down for a fall. The size is rounded (0.5 goes up).
func change_stress(change: int) -> void:
	stress = clampi(stress + stress_change(change), 0, MAX_STRESS)


## The size of a stress change after the aspects, with no limit applied.
func stress_change(change: int) -> int:
	var factor := 1.0
	for aspect in aspects:
		factor += aspect.stress_up if change > 0 else aspect.stress_down
	return signi(change) * roundi(absi(change) * factor)


## Adds the skills that the current stats unlock.
func unlock_skills() -> void:
	for index in breed.skills_unlocked_by(stats):
		if not index in unlocked_skills:
			unlocked_skills.append(index)
	unlocked_skills.sort()


## Letter shown to the player for a growth rate (vault/Stats.md).
static func grade(rate: float) -> String:
	if rate < 0.5:
		return "F"
	if rate < 0.7:
		return "E"
	if rate < 0.9:
		return "D"
	if rate < 1.1:
		return "C"
	if rate < 1.3:
		return "B"
	if rate < 1.5:
		return "A"
	return "S"


## A copy of the monster for the save. Breed and aspects go as IDs (vault/Save.md).
func to_dict() -> Dictionary:
	return {
		"id": id,
		"name": name,
		"breed": breed.id,
		"sex": sex,
		"alleles_a": _floats_to_text(alleles_a),
		"alleles_b": _floats_to_text(alleles_b),
		"growth_rates": _floats_to_text(growth_rates),
		"stats": stats.duplicate(),
		"fatigue": fatigue,
		"aspects": aspects.map(func(aspect: Aspect) -> String: return aspect.id),
		"word": word,
		"word_strength": _floats_to_text([word_strength])[0],
		"stress": stress,
		"age": age,
		"routine": routine.to_dict(),
		"level": level,
		"wins": wins,
		"titles": titles,
		"last_strategy": last_strategy,
		"unlocked_skills": unlocked_skills.duplicate(),
		"gestation_left": gestation_left,
		"gestation_egg": gestation_egg.to_dict() if gestation_egg != null else null,
		"recovery_left": recovery_left,
	}


static func from_dict(data: Dictionary, rules: GameRules) -> Monster:
	var monster := Monster.new()
	monster.id = int(data["id"])
	monster.name = data["name"]
	monster.breed = rules.breed_by_id(data["breed"])
	monster.sex = int(data["sex"]) as Sex
	monster.alleles_a = _text_to_floats(data["alleles_a"])
	monster.alleles_b = _text_to_floats(data["alleles_b"])
	monster.growth_rates = _text_to_floats(data["growth_rates"])
	monster.stats.assign(data["stats"].map(func(value: Variant) -> int: return int(value)))
	monster.fatigue = int(data["fatigue"])
	monster.aspects.assign(data["aspects"].map(func(aspect_id: String) -> Aspect: return rules.aspect_by_id(aspect_id)))
	monster.word = data["word"]
	monster.word_strength = _text_to_floats([data["word_strength"]])[0]
	monster.stress = int(data["stress"])
	monster.age = int(data["age"])
	monster.routine = Routine.from_dict(data["routine"])
	monster.level = int(data["level"])
	monster.wins = int(data["wins"])
	monster.titles = int(data["titles"])
	monster.last_strategy = int(data["last_strategy"]) as Battle.Strategy
	monster.unlocked_skills.assign(data["unlocked_skills"].map(func(index: Variant) -> int: return int(index)))
	monster.gestation_left = int(data["gestation_left"])
	if data["gestation_egg"] != null:
		monster.gestation_egg = Egg.from_dict(data["gestation_egg"], rules)
	monster.recovery_left = int(data["recovery_left"])
	return monster


## Godot's JSON keeps only 16 digits of a float, so a float can change after a load.
## The save keeps the 64 bits of each float as text instead (vault/Save.md).
static func _floats_to_text(values: Array[float]) -> Array[String]:
	var bytes := PackedByteArray()
	bytes.resize(8)
	var texts: Array[String] = []
	for value in values:
		bytes.encode_double(0, value)
		texts.append(str(bytes.decode_s64(0)))
	return texts


static func _text_to_floats(texts: Array) -> Array[float]:
	var bytes := PackedByteArray()
	bytes.resize(8)
	var values: Array[float] = []
	for text: String in texts:
		bytes.encode_s64(0, text.to_int())
		values.append(bytes.decode_double(0))
	return values
