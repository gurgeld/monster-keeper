## The history of the fights of a dragon of the ranch or a Rival (vault/llm/Batalha.md, Histórico das
## escolhas): the last fights and the count of each Foco and Guarda in the season. A defeat by W.O. does
## not go in it.
class_name FightHistory
extends RefCounted

## The last fights, the newest first: {"opponent" (name), "focus", "guard", "attacks" (the attacks with
## the highest chance: the Foco, or with Livre the attacks with the highest stat), "result" (FightRules,
## seen from this dragon)}.
var recent: Array[Dictionary] = []
## Fights of the season with each Foco (STRIKE, BITE, FIRE, FREE) and each Guarda (STRIKE, BITE, FIRE, OPEN).
var focus_counts: Array[int] = [0, 0, 0, 0]
var guard_counts: Array[int] = [0, 0, 0, 0]
## The absolute week of the last fight, and the fights of that week at the start of recent. Not in the
## save: a week plays in one call.
var _week := 0
var _fights_in_week := 0


## Puts the fight of x against y in the 2 histories. result is the FightRules result seen from x.
## week is the absolute week of the fight. balance.history_size fights stay in recent.
static func record(x: Duelist, y: Duelist, result: int, week: int, balance: FightBalance) -> void:
	x.history._add(y.name, x, result, week, balance.history_size)
	y.history._add(x.name, y, -result, week, balance.history_size)


## The last fights before this absolute week, the newest first: a choice of this week does not see the
## fights of this week (vault/llm/Rivais.md, Temperamento).
func before_week(week: int) -> Array[Dictionary]:
	return recent.slice(_fights_in_week) if week == _week else recent


## Week 1: the counts of the season restart. The last fights stay.
func restart_counts() -> void:
	focus_counts.fill(0)
	guard_counts.fill(0)


func _add(opponent: String, duelist: Duelist, result: int, week: int, size: int) -> void:
	if week != _week:
		_week = week
		_fights_in_week = 0
	_fights_in_week += 1
	var chances := FightRules.attack_chances(duelist)
	var highest: float = chances.max()
	var attacks := []
	for attack in chances.size():
		if chances[attack] == highest:
			attacks.append(attack)
	recent.push_front({"opponent": opponent, "focus": duelist.focus, "guard": duelist.guard, "attacks": attacks,
		"result": result})
	recent.resize(mini(recent.size(), size))
	focus_counts[duelist.focus] += 1
	guard_counts[duelist.guard] += 1


func to_dict() -> Dictionary:
	return {"recent": recent.duplicate(true), "focus_counts": focus_counts.duplicate(),
		"guard_counts": guard_counts.duplicate()}


## True if from_dict can read data.
static func is_valid(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["focus_counts", "guard_counts"]:
		if not (Game._is_list_of(data.get(key), Game._is_whole_number) and data[key].size() == 4):
			return false
	return Game._is_list_of(data.get("recent"), func(fight: Variant) -> bool:
		return Game._has_whole_numbers(fight, ["focus", "guard", "result"]) and fight.get("opponent") is String \
			and Duelist.is_valid_choice(int(fight["focus"]), int(fight["guard"])) \
			and Game._is_list_of(fight.get("attacks"), Game._is_whole_number))


static func from_dict(data: Dictionary) -> FightHistory:
	var history := FightHistory.new()
	for fight: Dictionary in data["recent"]:
		history.recent.append({"opponent": fight["opponent"], "focus": int(fight["focus"]), "guard": int(fight["guard"]),
			"attacks": fight["attacks"].map(func(attack: Variant) -> int: return int(attack)), "result": int(fight["result"])})
	history.focus_counts.assign(data["focus_counts"].map(func(count: Variant) -> int: return int(count)))
	history.guard_counts.assign(data["guard_counts"].map(func(count: Variant) -> int: return int(count)))
	return history
