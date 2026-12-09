## An egg: a breed, a sex, a father and a mother (vault/llm/Ovo.md).
class_name Egg
extends RefCounted

## Newborn initial stats: breed base ±10% (vault/llm/Stats.md).
const INITIAL_STAT_VARIATION := 0.1
const PARENT_ASPECT_COUNT := 3

## Fixed ID in the game. 0 while the egg is in the shop.
var id := 0
var breed: Breed
var sex: Monster.Sex
var father: Monster
var mother: Monster
## Shop price. The sale price comes from it (vault/llm/Economia.md).
var price: int


## Creates an egg from two fictitious parents of the breed. Each allele is the breed base
## × (1 + a factor from allele_min to allele_max). rng is the generator of one roll.
static func from_random_parents(egg_breed: Breed, rng: RandomNumberGenerator,
		allele_min: float, allele_max: float, aspects: Array[Aspect]) -> Egg:
	var egg := Egg.new()
	egg.breed = egg_breed
	egg.sex = rng.randi_range(0, 1) as Monster.Sex
	egg.father = _random_parent(egg_breed, Monster.Sex.MALE, rng, allele_min, allele_max, aspects)
	egg.mother = _random_parent(egg_breed, Monster.Sex.FEMALE, rng, allele_min, allele_max, aspects)
	return egg


## Mean of the two parents' growth rate sums.
func expected_quality() -> float:
	var total := 0.0
	for i in Monster.STAT_COUNT:
		total += father.growth_rates[i] + mother.growth_rates[i]
	return total / 2.0


## Creates the newborn: one allele from each parent per stat, plus the word modifier.
func hatch(word_effect: WordEffect, hatch_seed: int) -> Monster:
	var rng := RandomNumberGenerator.new()
	rng.seed = hatch_seed
	var child := Monster.new()
	child.breed = breed
	child.sex = sex
	for i in Monster.STAT_COUNT:
		var a := father.alleles_a[i] if rng.randi() % 2 == 0 else father.alleles_b[i]
		var b := mother.alleles_a[i] if rng.randi() % 2 == 0 else mother.alleles_b[i]
		child.alleles_a.append(a)
		child.alleles_b.append(b)
		child.growth_rates.append((a + b) / 2.0 + word_effect.modifier(i))
	for i in Monster.STAT_COUNT:
		var variation := rng.randf_range(1.0 - INITIAL_STAT_VARIATION, 1.0 + INITIAL_STAT_VARIATION)
		child.stats.append(roundi(breed.initial_stats[i] * variation))
	return child


## A copy of the egg for the save, with copies of the parents (vault/llm/Save.md).
func to_dict() -> Dictionary:
	return {
		"id": id,
		"breed": breed.id,
		"sex": sex,
		"price": price,
		"father": father.to_dict(),
		"mother": mother.to_dict(),
	}


static func from_dict(data: Dictionary, rules: GameRules) -> Egg:
	var egg := Egg.new()
	egg.id = int(data["id"])
	egg.breed = rules.breed_by_id(data["breed"])
	egg.sex = int(data["sex"]) as Monster.Sex
	egg.price = int(data["price"])
	egg.father = Monster.from_dict(data["father"], rules)
	egg.mother = Monster.from_dict(data["mother"], rules)
	return egg


static func _random_parent(parent_breed: Breed, parent_sex: Monster.Sex, rng: RandomNumberGenerator,
		allele_min: float, allele_max: float, aspects: Array[Aspect]) -> Monster:
	var parent := Monster.new()
	parent.breed = parent_breed
	parent.sex = parent_sex
	for i in Monster.STAT_COUNT:
		var base: float = parent_breed.growth_rates[i]
		var a := base * (1.0 + rng.randf_range(allele_min, allele_max))
		var b := base * (1.0 + rng.randf_range(allele_min, allele_max))
		parent.alleles_a.append(a)
		parent.alleles_b.append(b)
		parent.growth_rates.append((a + b) / 2.0)
	parent.aspects = _random_aspects(rng, aspects)
	return parent


## 3 different aspects, none opposite to another. After each pick, the aspect and its
## opposite leave the pool, so the pool never runs out (8 aspects, at most 2 removed per pick).
static func _random_aspects(rng: RandomNumberGenerator, aspects: Array[Aspect]) -> Array[Aspect]:
	var pool := aspects.duplicate()
	var chosen: Array[Aspect] = []
	for i in PARENT_ASPECT_COUNT:
		var aspect: Aspect = pool[rng.randi_range(0, pool.size() - 1)]
		chosen.append(aspect)
		pool = pool.filter(func(other: Aspect) -> bool:
			return other.id != aspect.id and other.id != aspect.opposite_id)
	return chosen
