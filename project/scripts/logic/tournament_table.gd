## Round-robin table of 6 dragons, from vault/llm/Batalha.md ("Torneio",
## "Formato"). Pure rules: the order comes only from the bouts and the seed.
class_name TournamentTable
extends RefCounted

const POINTS := {FightRules.X_WINS: 2, FightRules.DRAW: 1, FightRules.Y_WINS: 0}


## Every dragon fights every other once. A bout is {a, b, r_a, r_b}: the 2
## indexes in duelists and their Rounds2die. Returns the bouts and the standings.
static func play(duelists: Array[Duelist], edition_seed: int, draw_band: float) -> Dictionary:
	var bouts: Array[Dictionary] = []
	for a in duelists.size():
		for b in range(a + 1, duelists.size()):
			bouts.append({
				"a": a,
				"b": b,
				"r_a": FightRules.rounds_to_die(duelists[a], duelists[b]),
				"r_b": FightRules.rounds_to_die(duelists[b], duelists[a]),
			})
	var table := standings(bouts, edition_seed, draw_band)
	table["bouts"] = bouts
	return table


## Points (win 2, draw 1, loss 0), margin sums and the ranking (indexes, first
## place first). Tie break: head to head, then margin sum, then seed_number.
static func standings(bouts: Array[Dictionary], edition_seed: int, draw_band: float) -> Dictionary:
	var count: int = bouts[-1]["b"] + 1
	var points: Array[int] = []
	points.resize(count)
	var margin_sums: Array[float] = []
	margin_sums.resize(count)
	for bout: Dictionary in bouts:
		var result := FightRules.result(bout["r_a"], bout["r_b"], draw_band)
		points[bout["a"]] += POINTS[result]
		points[bout["b"]] += POINTS[-result]
		margin_sums[bout["a"]] += FightRules.margin(bout["r_a"], bout["r_b"])
		margin_sums[bout["b"]] += FightRules.margin(bout["r_b"], bout["r_a"])

	# Head to head: points won only against the dragons with the same points.
	var head_to_head: Array[int] = []
	head_to_head.resize(count)
	for bout: Dictionary in bouts:
		if points[bout["a"]] == points[bout["b"]]:
			var result := FightRules.result(bout["r_a"], bout["r_b"], draw_band)
			head_to_head[bout["a"]] += POINTS[result]
			head_to_head[bout["b"]] += POINTS[-result]

	var ranking: Array[int] = []
	ranking.assign(range(count))
	ranking.sort_custom(func(x: int, y: int) -> bool:
		if points[x] != points[y]:
			return points[x] > points[y]
		if head_to_head[x] != head_to_head[y]:
			return head_to_head[x] > head_to_head[y]
		if margin_sums[x] != margin_sums[y]:
			return margin_sums[x] > margin_sums[y]
		return seed_number(edition_seed, x) > seed_number(edition_seed, y))
	return {"ranking": ranking, "points": points, "margin_sums": margin_sums}


## The number of the dragon at this index for the last tie break; the largest goes first.
static func seed_number(edition_seed: int, index: int) -> int:
	return Game.event_seed(edition_seed, 0, index, "tournament_tie_break")
