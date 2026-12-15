## The choice of the Foco and the Guarda of a Rival by its temperament (vault/llm/Rivais.md,
## Temperamento). Pure rule: the seed of the choice gives the only randomness.
class_name RivalChoice
extends RefCounted

## Temperaments, 25% each.
enum { STUBBORN, STUDIOUS, CLEVER, UNPREDICTABLE }
const NAMES: Array[String] = ["Teimoso", "Estudioso", "Esperto", "Imprevisível"]
## The fights of the opponent that the Estudioso and the Esperto study.
const LAST_FIGHTS := 3


## [Foco, Guarda] of me against opponent. opponent_fights is the history of the opponent until the
## week before, the newest first (FightHistory.recent).
static func choose(temperament: int, me: Duelist, opponent: Duelist, opponent_fights: Array[Dictionary],
		choice_seed: int) -> Array[int]:
	if temperament == UNPREDICTABLE:
		var rng := RandomNumberGenerator.new()
		rng.seed = choice_seed
		return [rng.randi_range(Duelist.STRIKE, Duelist.FIRE), rng.randi_range(Duelist.STRIKE, Duelist.FIRE)]
	var stubborn_guard := _highest(opponent.stats)
	if temperament == STUBBORN:
		return [_highest(me.stats), stubborn_guard]
	var last := opponent_fights.slice(0, LAST_FIGHTS)
	var guard := _most_used_focus(last) if not last.is_empty() else stubborn_guard
	var by_damage := _by_damage(me, opponent)
	var focus := by_damage[0]
	if temperament == CLEVER and last.filter(func(fight: Dictionary) -> bool: return fight["guard"] == focus).size() >= 2:
		focus = by_damage[1]
	return [focus, guard]


## Golpe, Mordida, Fogo from the highest damage of me against the resistances of the opponent without
## its Guarda (FightRules.attack_damages with Guarda Aberta). A tie keeps the order Golpe, Mordida, Fogo.
static func _by_damage(me: Duelist, opponent: Duelist) -> Array[int]:
	var damages: Array[int] = []
	for attack: int in [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE]:
		damages.append(roundi(me.stats[attack] * opponent.resistances[attack] / 10.0))
	var order: Array[int] = [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE]
	order.sort_custom(func(a: int, b: int) -> bool: return damages[a] > damages[b] or (damages[a] == damages[b] and a < b))
	return order


## The Foco used most in these fights. A Livre fight counts 1 for each attack with the highest chance.
## A tie goes to the tied attack used last; in the same fight, to the first in the order Golpe, Mordida, Fogo.
static func _most_used_focus(fights: Array[Dictionary]) -> int:
	var counts := [0, 0, 0]
	for fight in fights:
		for attack: int in _attacks_of(fight):
			counts[attack] += 1
	var most: int = counts.max()
	for fight in fights:
		for attack: int in [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE]:
			if counts[attack] == most and _attacks_of(fight).has(attack):
				return attack
	return Duelist.STRIKE


static func _attacks_of(fight: Dictionary) -> Array:
	return fight["attacks"] if fight["focus"] == Duelist.FREE else [fight["focus"]]


## The attack with the highest value. A tie goes to the first in the order Golpe, Mordida, Fogo.
static func _highest(values: Array) -> int:
	var best := Duelist.STRIKE
	for attack: int in [Duelist.BITE, Duelist.FIRE]:
		if values[attack] > values[best]:
			best = attack
	return best
