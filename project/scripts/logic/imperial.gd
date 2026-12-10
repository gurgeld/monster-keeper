## The Torneio Imperial: a knockout of the 2 first of Divisão A of each kingdom (vault/llm/Torneio Imperial.md).
## Pure rules: the Rivais and the seed come from the Championship of the same world.
class_name Imperial
extends RefCounted

## The matches after the quarters (0 to 3): match -> its 2 sides, [earlier match, true for its winner
## or false for its loser] each. 4 and 5 are the semifinals, 6 the dispute of the 3rd, 7 the final.
const LATER_MATCHES := {4: [[0, true], [1, true]], 5: [[2, true], [3, true]], 6: [[4, false], [5, false]],
	7: [[4, true], [5, true]]}
const THIRD_PLACE := 6
const FINAL := 7
## The place of a loser of the quarters (the places 0 to 3 are the 1st to the 4th).
const QUARTERS_PLACE := 4

var championship: Championship
## The year of the matches. 0 is no Imperial.
var year := 0
## [kingdom] -> [ID of the 1st, ID of the 2nd]. Championship.PLAYER is the player.
var qualified: Array = []
## The played matches: {"match" (0 to 7), "week" (of the year), "a", "b", "result" (FightRules, seen
## from a), "winner"}. A match of the player lost by W.O. also has "walkover": true.
var results: Array[Dictionary] = []


func _init(world: Championship) -> void:
	championship = world


## Year 1 has no Campeonato before it: the 2 Rivais of A with most Vitalidade of each kingdom enter.
## A tie is decided by the seed.
static func of_year_1(world: Championship) -> Imperial:
	var imperial := Imperial.new(world)
	imperial.year = 1
	for kingdom in world.divisions.size():
		var ids: Array = world.divisions[kingdom][0].duplicate()
		var vitality := {}
		for id: int in ids:
			vitality[id] = FightRules.vitality(world.rivals[id].duelist(world.rules.rival_age))
		ids.sort_custom(func(x: int, y: int) -> bool:
			if vitality[x] != vitality[y]:
				return vitality[x] > vitality[y]
			return Game.event_seed(world.game_seed, 1, x, "imperial_qualification") \
				> Game.event_seed(world.game_seed, 1, y, "imperial_qualification"))
		imperial.qualified.append(_ints(ids.slice(0, 2)))
	return imperial


## The 2 sides [a, b] of a match, or [] while an earlier match is not played.
func sides(match: int) -> Array:
	if match < QUARTERS_PLACE:
		var quarter := championship.rules.imperial_quarters[match]
		return [qualified[quarter[0]][quarter[1]], qualified[quarter[2]][quarter[3]]]
	var result := []
	for side: Array in LATER_MATCHES[match]:
		var earlier := result_of(side[0])
		if earlier.is_empty():
			return []
		var winner: int = earlier["winner"]
		result.append(winner if side[1] else (earlier["b"] if winner == earlier["a"] else earlier["a"]))
	return result


## The result of a played match, or {}.
func result_of(match: int) -> Dictionary:
	for bout in results:
		if bout["match"] == match:
			return bout
	return {}


## The matches of this week of the year whose sides are known, in order: {"match", "a", "b"}.
func matches_of_week(week_of_year: int) -> Array[Dictionary]:
	var matches: Array[Dictionary] = []
	if qualified.is_empty():
		return matches
	var weeks := championship.rules.imperial_weeks
	for match in weeks.size():
		if weeks[match] == week_of_year and result_of(match).is_empty() and not sides(match).is_empty():
			matches.append({"match": match, "a": sides(match)[0], "b": sides(match)[1]})
	return matches


## Plays the matches of this week of the year. player is the dragon of the player, or null: then the
## player loses by W.O. player_vitality breaks a draw of the player. A draw goes to the side with more
## Vitalidade, then to the seed. Returns the new results.
func play_week(week_of_year: int, player: Duelist = null, player_vitality := 0.0) -> Array[Dictionary]:
	var played: Array[Dictionary] = []
	for match: Dictionary in matches_of_week(week_of_year):
		var a: int = match["a"]
		var b: int = match["b"]
		var bout := {"match": match["match"], "week": week_of_year, "a": a, "b": b}
		if (a == Championship.PLAYER or b == Championship.PLAYER) and player == null:
			bout["result"] = FightRules.Y_WINS if a == Championship.PLAYER else FightRules.X_WINS
			bout["walkover"] = true
		else:
			bout["result"] = FightRules.fight(player if a == Championship.PLAYER else _duelist(a),
				player if b == Championship.PLAYER else _duelist(b), championship.game_rules.fight_balance.draw_band)
		bout["winner"] = a if bout["result"] == FightRules.X_WINS else b
		if bout["result"] == FightRules.DRAW:
			var vitality_a := player_vitality if a == Championship.PLAYER else FightRules.vitality(_duelist(a))
			var vitality_b := player_vitality if b == Championship.PLAYER else FightRules.vitality(_duelist(b))
			if vitality_a != vitality_b:
				bout["winner"] = a if vitality_a > vitality_b else b
			else:
				bout["winner"] = a if Game.event_seed(championship.game_seed, year, match["match"], "imperial_tie_break") % 2 == 0 else b
		results.append(bout)
		played.append(bout)
	return played


func _duelist(id: int) -> Duelist:
	return championship.rivals[id].duelist(championship.rules.rival_age)


## The final place of a competitor: 0 to 3 for the 1st to the 4th, QUARTERS_PLACE for a loser of the
## quarters, or -1 while it still plays (or is not in this Imperial).
func place_of(id: int) -> int:
	for bout in results:
		if bout["a"] != id and bout["b"] != id:
			continue
		var won: bool = bout["winner"] == id
		if bout["match"] == FINAL:
			return 0 if won else 1
		if bout["match"] == THIRD_PLACE:
			return 2 if won else 3
		if bout["match"] < QUARTERS_PLACE and not won:
			return QUARTERS_PLACE
	return -1


static func _ints(ids: Array) -> Array[int]:
	var result: Array[int] = []
	result.assign(ids)
	return result
