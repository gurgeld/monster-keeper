## An egg: a sex, a father and a mother, and the genome they give (vault/llm/Ovo.md).
## Every roll of an egg comes from its own seed, so the egg is the same in any week.
class_name Egg
extends RefCounted

## Fixed ID in the game. 0 while the egg is in the shop.
var id := 0
var sex := Dragon.Sex.MALE
## Rolled when the egg appears: Game.event_seed of its origin.
var egg_seed := 0
## Where the egg comes from: "shop", "free", "ranch" or "starting" (later also "tournament").
var origin := ""
## Genomes of the 2 parents. The player sees only their bonus and power. null for a starting egg.
var father: Genome
var mother: Genome
## Created by the breeding rule when the player gets the egg (null in the shop).
## Hidden from the player until the hatch.
var genome: Genome
## Shop price. The sale price comes from it (vault/llm/Economia.md).
var price := 0
## Weeks of incubation left. 0 for an egg that is not in incubation.
var weeks_left := 0
## The word cast at the start of the incubation and its base, or "" (vault/llm/Encantamento.md).
var enchantment_word := ""
var enchantment_base := ""


## An egg with 2 fictitious parents of this rarity and a 50/50 sex. No genome yet.
static func from_fictitious_parents(rarity: EggRarity, new_seed: int, egg_origin: String) -> Egg:
	var egg := Egg.new()
	egg.egg_seed = new_seed
	egg.origin = egg_origin
	egg.sex = egg._rng("sex").randi_range(0, 1) as Dragon.Sex
	egg.father = EggGenerator.generate(rarity, egg.roll_seed("father"))
	egg.mother = EggGenerator.generate(rarity, egg.roll_seed("mother"))
	return egg


## A starting egg: a fixed genome, no parents and always a female (vault/llm/Ovo.md, Ovo inicial).
static func from_fixed_genome(fixed: Genome, new_seed: int) -> Egg:
	var egg := Egg.new()
	egg.egg_seed = new_seed
	egg.origin = "starting"
	egg.sex = Dragon.Sex.FEMALE
	egg.genome = fixed
	return egg


## The egg of a conception in the ranch: a 50/50 sex and copies of the genomes of the parents,
## so the death or sale of a parent changes nothing (vault/llm/Procriação.md).
static func from_ranch_parents(father_genome: Genome, mother_genome: Genome, new_seed: int) -> Egg:
	var egg := Egg.new()
	egg.egg_seed = new_seed
	egg.origin = "ranch"
	egg.sex = egg._rng("sex").randi_range(0, 1) as Dragon.Sex
	egg.father = Genome.parse(father_genome.to_text())
	egg.mother = Genome.parse(mother_genome.to_text())
	egg.conceive()
	return egg


## The seed of one roll of this egg. kind is a fixed text, for example "sex".
func roll_seed(kind: String) -> int:
	return Game.event_seed(egg_seed, 0, 0, kind)


## Creates the genome from the parents (vault/llm/Procriação.md).
func conceive() -> void:
	genome = Breeding.child_genome(father, mother, roll_seed("breeding"))


func mean_parent_power() -> float:
	return (father.power() + mother.power()) / 2.0


## The newborn: the genome of the egg, each trainable stat from stat_min to stat_max, and a name
## from the list (vault/llm/Ovo.md, Genoma, sexo e stats do ovo).
func hatch(stat_min: int, stat_max: int, names: Array[String]) -> Dragon:
	var dragon := Dragon.new()
	dragon.id = id
	dragon.sex = sex
	dragon.genome = genome
	var rng := _rng("initial_stats")
	for i in TrainingRules.Stat.size():
		dragon.stats.append(rng.randi_range(stat_min, stat_max))
	dragon.name = names[_rng("name").randi_range(0, names.size() - 1)]
	return dragon


func _rng(kind: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = roll_seed(kind)
	return rng


## A copy of the egg for the save. Genomes go as canonical text; the seed as text, because
## JSON numbers are floats and lose digits (vault/llm/Save.md).
func to_dict() -> Dictionary:
	return {
		"id": id,
		"sex": sex,
		"seed": str(egg_seed),
		"origin": origin,
		"father": father.to_text() if father != null else null,
		"mother": mother.to_text() if mother != null else null,
		"genome": genome.to_text() if genome != null else null,
		"price": price,
		"weeks_left": weeks_left,
		"enchantment_word": enchantment_word,
		"enchantment_base": enchantment_base,
	}


static func from_dict(data: Dictionary) -> Egg:
	var egg := Egg.new()
	egg.id = int(data["id"])
	egg.sex = int(data["sex"]) as Dragon.Sex
	egg.egg_seed = String(data["seed"]).to_int()
	egg.origin = data["origin"]
	if data["father"] != null:
		egg.father = Genome.parse(data["father"])
		egg.mother = Genome.parse(data["mother"])
	if data["genome"] != null:
		egg.genome = Genome.parse(data["genome"])
	egg.price = int(data["price"])
	egg.weeks_left = int(data["weeks_left"])
	egg.enchantment_word = data.get("enchantment_word", "")
	egg.enchantment_base = data.get("enchantment_base", "")
	return egg
