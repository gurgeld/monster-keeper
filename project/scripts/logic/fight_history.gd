## The history of the fights of a dragon of the ranch or a Rival (vault/llm/Batalha.md, Histórico das
## escolhas): the last fights and the count of each Foco and Guarda in the season. A defeat by W.O. does
## not go in it.
class_name FightHistory
extends RefCounted

## The fights that stay in recent.
const SIZE := 5

## The last fights, the newest first: {"opponent" (name), "focus", "guard", "attacks" (the attacks with
## the highest chance: the Foco, or with Livre the attacks with the highest stat), "result" (FightRules,
## seen from this dragon)}.
var recent: Array[Dictionary] = []
## Fights of the season with each Foco (STRIKE, BITE, FIRE, FREE) and each Guarda (STRIKE, BITE, FIRE, OPEN).
var focus_counts: Array[int] = [0, 0, 0, 0]
var guard_counts: Array[int] = [0, 0, 0, 0]


## Puts the fight of x against y in the 2 histories. result is the FightRules result seen from x.
static func record(x: Duelist, y: Duelist, result: int) -> void:
	x.history._add(y.name, x, result)
	y.history._add(x.name, y, -result)


## Week 1: the counts of the season restart. The last fights stay.
func restart_counts() -> void:
	focus_counts.fill(0)
	guard_counts.fill(0)


func _add(opponent: String, duelist: Duelist, result: int) -> void:
	var chances := FightRules.attack_chances(duelist)
	var highest: float = chances.max()
	var attacks := []
	for attack in chances.size():
		if chances[attack] == highest:
			attacks.append(attack)
	recent.push_front({"opponent": opponent, "focus": duelist.focus, "guard": duelist.guard, "attacks": attacks,
		"result": result})
	recent.resize(mini(recent.size(), SIZE))
	focus_counts[duelist.focus] += 1
	guard_counts[duelist.guard] += 1
