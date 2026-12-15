## The Campeonato Real of the 4 kingdoms, simulated with Rivais only (vault/llm/Campeonato.md,
## vault/llm/Rivais.md). Pure rules: the results come from the fights and the seed of each event.
class_name Championship
extends RefCounted

## The fixed routine of a Rival: the 6 stat trainings in order, with no Geral.
const RIVAL_TRAININGS: Array[int] = [TrainingRules.Training.GOLPE, TrainingRules.Training.MORDIDA,
	TrainingRules.Training.FOGO, TrainingRules.Training.VELOCIDADE, TrainingRules.Training.PRECISAO,
	TrainingRules.Training.INTELIGENCIA]
## The ID of the player in the divisions, the tables and the results. The IDs of the Rivais start at 1.
const PLAYER := 0
## The rolls of a new name before the fallback with a number.
const NAME_ROLLS := 100

var game_rules: GameRules
var rules: ChampionshipRules
var game_seed: int
## The year of the season of the tables. The hidden seasons of the new game are the years before 1.
var year := 0
var next_rival_id := 1
## ID -> Rival. Every Rival of the divisions, and the ones that left at the end of the season
## (they stay for the tables and the results until the next season starts).
var rivals := {}
## [kingdom][division] -> Rival IDs. The members of the season of the tables until its end, then
## the members of the next season.
var divisions: Array = []
## [kingdom][division] -> Rival IDs in the order of the labels: index 0 is C1.
var tables: Array = []
## The matches of the season: {"week" (of the year), "kingdom", "division", "a", "b" (Rival IDs),
## "result" (FightRules: 1 a wins, 0 draw, -1 b wins)}. A match of the player lost by W.O. also has
## "walkover": true.
var results: Array[Dictionary] = []
## The Vitalidade of the dragon of the player in its last match: the tie break of the player.
var player_vitality := 0.0
## The season the player cannot enter, after the exclusion (2 last of C). 0 is none.
var player_banned_season := 0
## [division] -> IDs of the kingdom of the player in the order of the places of the season that ended.
## The chain of vacancies uses it when the player loses the position (vault/llm/Campeonato.md).
var previous_ranking: Array = []


func _init(rules_of_game: GameRules, seed_of_game: int) -> void:
	game_rules = rules_of_game
	rules = rules_of_game.championship_rules
	game_seed = seed_of_game


## The world of the new game: 24 new Rivais in each kingdom, then the hidden seasons, then the start
## of the season of year 1 (vault/llm/Rivais.md, Mundo inicial).
func create_world() -> void:
	divisions = []
	for kingdom in rules.kingdom_names.size():
		divisions.append([])
		for division in rules.division_names.size():
			var ids: Array[int] = []
			for i in rules.competitors_per_division:
				ids.append(new_rival().id)
			divisions[kingdom].append(ids)
	for season in rules.hidden_seasons:
		start_season(season + 1 - rules.hidden_seasons)
		for week in rules.match_weeks():
			play_week(week)
		end_season()
	start_season(1)


## A new Rival: a genome of the shop rarity, stats of the hatch range, the entry weeks of training
## and a career (vault/llm/Rivais.md, Rival novo).
func new_rival() -> Rival:
	var rival := Rival.new()
	rival.id = next_rival_id
	next_rival_id += 1
	var rival_seed := Game.event_seed(game_seed, 0, rival.id, "rival")
	rival.genome = EggGenerator.generate(rules.rival_rarity, Game.event_seed(rival_seed, 0, 0, "genome"))
	var rng := RandomNumberGenerator.new()
	rng.seed = Game.event_seed(rival_seed, 0, 0, "stats")
	for stat in TrainingRules.Stat.size():
		rival.stats.append(rng.randi_range(game_rules.initial_stat_min, game_rules.initial_stat_max))
	_train(rival, rng.randi_range(rules.entry_weeks_min, rules.entry_weeks_max))
	rival.career = rng.randi_range(rules.career_min, rules.career_max)
	rival.name = _new_name(rival_seed)
	rival.temperament = Rival.roll_temperament(game_seed, rival.id)
	rivals[rival.id] = rival
	return rival


## Syllables of the list, with the seed of the Rival; a name already in the world rolls again. After
## NAME_ROLLS rolls, the first name gets the smallest free number ("Ka 2").
func _new_name(rival_seed: int) -> String:
	var used := {}
	for rival: Rival in rivals.values():
		used[rival.name] = true
	var first := ""
	for attempt in NAME_ROLLS:
		var rng := RandomNumberGenerator.new()
		rng.seed = Game.event_seed(rival_seed, 0, attempt, "name")
		var name := ""
		for i in rng.randi_range(rules.name_syllables_min, rules.name_syllables_max):
			name += rules.name_syllables[rng.randi_range(0, rules.name_syllables.size() - 1)]
		name = name.capitalize()
		if not used.has(name):
			return name
		if attempt == 0:
			first = name
	var number := 2
	while used.has("%s %d" % [first, number]):
		number += 1
	return "%s %d" % [first, number]


## Weeks of the fixed routine with Fator geral 1.
func _train(rival: Rival, weeks: int) -> void:
	var bonus := rival.bonus()
	for i in weeks:
		var gains := game_rules.training_rules.gains(RIVAL_TRAININGS[i % RIVAL_TRAININGS.size()], rival.stats, bonus, 1.0, 1.0)
		for stat in gains.size():
			rival.stats[stat] += gains[stat]


## Week 1 of a year: the Rivais that left go away (except the kept ones: the Rivais of the Torneio
## Imperial), the counts of the history restart, each Rival trains, and the seed draws the labels.
func start_season(new_year: int, kept: Array[int] = []) -> void:
	year = new_year
	var members := {}
	for id in kept:
		members[id] = true
	for kingdom: Array in divisions:
		for ids: Array in kingdom:
			for id: int in ids:
				members[id] = true
	for id: int in rivals.keys():
		if not members.has(id):
			rivals.erase(id)
		else:
			rivals[id].history.restart_counts()
	tables = []
	for kingdom in divisions.size():
		tables.append([])
		for division in divisions[kingdom].size():
			for id: int in divisions[kingdom][division]:
				if id != PLAYER:
					_train(rivals[id], rules.season_training_weeks)
			tables[kingdom].append(_labelled(divisions[kingdom][division],
				Game.event_seed(game_seed, year, kingdom * rules.division_names.size() + division, "championship_labels")))
	results.clear()


## The IDs in a shuffled order (Fisher–Yates with the seed).
static func _labelled(ids: Array, labels_seed: int) -> Array[int]:
	var order: Array[int] = []
	order.assign(ids)
	var rng := RandomNumberGenerator.new()
	rng.seed = labels_seed
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := order[i]
		order[i] = order[j]
		order[j] = swap
	return order


## The matches of this week of the year in every kingdom and division. player is the dragon of the
## player in its match, or null: then the player loses by W.O. Returns the new results.
func play_week(week_of_year: int, player: Duelist = null) -> Array[Dictionary]:
	var played: Array[Dictionary] = []
	for pair: Array in rules.pairs_of_week(week_of_year):
		for kingdom in tables.size():
			for division in tables[kingdom].size():
				var a: int = tables[kingdom][division][pair[0]]
				var b: int = tables[kingdom][division][pair[1]]
				var bout := {"week": week_of_year, "kingdom": kingdom, "division": division, "a": a, "b": b}
				if (a == PLAYER or b == PLAYER) and player == null:
					bout["result"] = FightRules.Y_WINS if a == PLAYER else FightRules.X_WINS
					bout["walkover"] = true
				else:
					var x := player if a == PLAYER else _duelist(a)
					var y := player if b == PLAYER else _duelist(b)
					bout["result"] = fight(a, x, b, y, absolute_week(year, week_of_year), "championship_choice")
				played.append(bout)
	results.append_array(played)
	return played


## One fight of a and b (x and y their Duelists): the Rivais choose Foco and Guarda, then the fight
## goes in the history of both. choice_kind is the kind of the seed of the choice (Game.event_seed).
func fight(a: int, x: Duelist, b: int, y: Duelist, week_id: int, choice_kind: String) -> int:
	if a != PLAYER:
		rivals[a].choose(x, y, week_id, Game.event_seed(game_seed, week_id, a, choice_kind), game_rules.fight_balance)
	if b != PLAYER:
		rivals[b].choose(y, x, week_id, Game.event_seed(game_seed, week_id, b, choice_kind), game_rules.fight_balance)
	var result := FightRules.fight(x, y, game_rules.fight_balance)
	FightHistory.record(x, y, result, week_id, game_rules.fight_balance)
	return result


func _duelist(id: int) -> Duelist:
	return rivals[id].duelist(rules.rival_age)


## The absolute week of a week of the year (Calendar): the hidden seasons give weeks below 1.
static func absolute_week(year_of_week: int, week_of_year: int) -> int:
	return (year_of_week - 1) * Calendar.WEEKS_PER_YEAR + week_of_year


func _vitality(id: int) -> float:
	return player_vitality if id == PLAYER else FightRules.vitality(_duelist(id))


## The division of the player in the divisions (the next season after week 39), or -1 with no position.
func player_division() -> int:
	if divisions.size() <= rules.player_kingdom:
		return -1
	for division in divisions[rules.player_kingdom].size():
		if divisions[rules.player_kingdom][division].has(PLAYER):
			return division
	return -1


## True when the player has a label in the tables of the season.
func player_in_tables() -> bool:
	return tables.size() > rules.player_kingdom and tables[rules.player_kingdom].any(
		func(ids: Array) -> bool: return ids.has(PLAYER))


## The click that passes the last week of the window (vault/llm/Campeonato.md, A posição do jogador).
## With an entry and no position, the player takes the label of the newest Rival of C, who leaves.
## With a position and no entry, the player loses it: the chain of vacancies fills it.
func close_entries(entered: bool) -> void:
	var kingdom := rules.player_kingdom
	if divisions.size() <= kingdom:
		return
	var division := player_division()
	var last := rules.division_names.size() - 1
	if entered and division == -1:
		var newest: int = divisions[kingdom][last].max()
		_replace(kingdom, last, newest, PLAYER)
		rivals.erase(newest)
	elif not entered and division != -1:
		var vacancy := PLAYER
		for below in range(division + 1, last + 1):
			var candidates: Array = previous_ranking[below] if below < previous_ranking.size() else []
			var index := candidates.find_custom(func(id: int) -> bool: return divisions[kingdom][below].has(id))
			if index == -1:
				break
			_replace(kingdom, below - 1, vacancy, candidates[index])
			vacancy = candidates[index]
			division = below
		var rival := new_rival()
		_replace(kingdom, division, vacancy, rival.id)
		_train(rival, rules.season_training_weeks)


## Puts new_id in the place of old_id in the division and in its table (same label).
func _replace(kingdom: int, division: int, old_id: int, new_id: int) -> void:
	divisions[kingdom][division][divisions[kingdom][division].find(old_id)] = new_id
	var table: Array = tables[kingdom][division]
	if table.has(old_id):
		table[table.find(old_id)] = new_id


## The table of a division in the order of the places: {"rival", "label" (0 = C1), "points", "wins",
## "draws", "losses", "vitality"}. Tie break: Vitalidade, then the seed (vault/llm/Campeonato.md).
func standings(kingdom: int, division: int) -> Array[Dictionary]:
	var ids: Array = tables[kingdom][division]
	var rows := {}
	for label in ids.size():
		rows[ids[label]] = {"rival": ids[label], "label": label, "points": 0, "wins": 0, "draws": 0, "losses": 0,
			"vitality": _vitality(ids[label]),
			"seed": Game.event_seed(game_seed, year, ids[label], "championship_tie_break")}
	for bout: Dictionary in results:
		if bout["kingdom"] != kingdom or bout["division"] != division:
			continue
		_add_result(rows[bout["a"]], bout["result"])
		_add_result(rows[bout["b"]], -bout["result"])
	var table: Array[Dictionary] = []
	table.assign(rows.values())
	table.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if x["points"] != y["points"]:
			return x["points"] > y["points"]
		if x["vitality"] != y["vitality"]:
			return x["vitality"] > y["vitality"]
		return x["seed"] > y["seed"])
	for row in table:
		row.erase("seed")
	return table


func _add_result(row: Dictionary, result: int) -> void:
	match result:
		FightRules.X_WINS:
			row["wins"] += 1
			row["points"] += rules.win_points
		FightRules.DRAW:
			row["draws"] += 1
			row["points"] += rules.draw_points
		_:
			row["losses"] += 1


## After the matches of the last week: up and down, exclusion, retirement and the chain of
## vacancies, then new Rivais in C (vault/llm/Campeonato.md, Fim da temporada). The player follows the
## rules of a Rival, with no career. Returns the place of the player: {"division", "place" (0 = 1st)},
## or {} when the player was not in the season.
func end_season() -> Dictionary:
	var player := {}
	var size := rules.competitors_per_division
	var up := rules.promoted_count
	for kingdom in tables.size():
		var count: int = tables[kingdom].size()
		var ranked := []
		for division in count:
			ranked.append(standings(kingdom, division).map(func(row: Dictionary) -> int: return row["rival"]))
			if ranked[division].has(PLAYER):
				player = {"division": division, "place": ranked[division].find(PLAYER)}
		if kingdom == rules.player_kingdom:
			previous_ranking = ranked.duplicate(true)
		var next := []
		for division in count:
			next.append([])
		for division in count:
			for place in size:
				var id: int = ranked[division][place]
				if id != PLAYER:
					rivals[id].seasons += 1
				if division > 0 and place < up:
					next[division - 1].append(id)
				elif division < count - 1 and place >= size - up:
					next[division + 1].append(id)
				elif division < count - 1 or place < size - rules.excluded_count:
					next[division].append(id)
				elif id == PLAYER:
					player_banned_season = year + 1
		for division in count:
			next[division] = next[division].filter(func(id: int) -> bool:
				return id == PLAYER or rivals[id].seasons < rivals[id].career)
		# A vacancy takes the best placed of the division below that is still there, A first, then B.
		for division in count - 1:
			for id: int in ranked[division + 1]:
				if next[division].size() >= size:
					break
				if next[division + 1].has(id):
					next[division + 1].erase(id)
					next[division].append(id)
		# The vacancies left get new Rivais. Only in C, unless the division below had too few
		# competitors (a fallback of vault/llm/Simulação do Campeonato.md).
		for division in count:
			while next[division].size() < size:
				next[division].append(new_rival().id)
		for division in count:
			divisions[kingdom][division].assign(next[division])
	return player


## A copy of the state for the save (vault/llm/Save.md).
func to_dict() -> Dictionary:
	var rival_list := []
	for rival: Rival in rivals.values():
		rival_list.append(rival.to_dict())
	return {"year": year, "next_rival_id": next_rival_id, "rivals": rival_list,
		"divisions": divisions.duplicate(true), "tables": tables.duplicate(true), "results": results.duplicate(true),
		"player_vitality": player_vitality, "player_banned_season": player_banned_season,
		"previous_ranking": previous_ranking.duplicate(true)}


## Returns "" if from_dict can read data, or the reason it cannot.
static func dict_error(data: Variant) -> String:
	if not (data is Dictionary and Game._has_whole_numbers(data, ["year", "next_rival_id", "player_banned_season"])
			and (data.get("player_vitality") is float or data.get("player_vitality") is int)):
		return "O Campeonato não tem o ano ou o próximo ID de Rival."
	if not Game._is_list_of(data.get("rivals"), _is_rival):
		return "O Campeonato não tem uma lista de Rivais completos."
	var ids := {PLAYER: true}
	for rival: Dictionary in data["rivals"]:
		ids[int(rival["id"])] = true
	# The ranking can have Rivais that left the world.
	if not Game._is_list_of(data.get("previous_ranking"), func(ids: Variant) -> bool:
			return Game._is_list_of(ids, Game._is_whole_number)):
		return "A colocação da temporada anterior do Campeonato não é uma lista."
	for key: String in ["divisions", "tables"]:
		if not Game._is_list_of(data.get(key), func(kingdom: Variant) -> bool:
				return Game._is_list_of(kingdom, func(division: Variant) -> bool:
					return Game._is_list_of(division, func(id: Variant) -> bool:
						return Game._is_whole_number(id) and ids.has(int(id))))):
			return "O campo \"%s\" do Campeonato não é uma lista de Rivais do mundo." % key
	if not data.get("results") is Array:
		return "Os resultados do Campeonato não são uma lista."
	for bout: Variant in data["results"]:
		if not (Game._has_whole_numbers(bout, ["week", "kingdom", "division", "a", "b", "result"])
				and ids.has(int(bout["a"])) and ids.has(int(bout["b"])) and bout.get("walkover", true) is bool):
			return "Os resultados do Campeonato estão incompletos."
	return ""


static func _is_rival(rival: Variant) -> bool:
	return Game._has_whole_numbers(rival, ["id", "career", "seasons"]) and rival.get("name") is String \
		and Genome.is_valid_text(rival.get("genome")) \
		and Game._is_list_of(rival.get("stats"), Game._is_whole_number) and rival["stats"].size() == TrainingRules.Stat.size() \
		and FightHistory.is_valid(rival.get("history")) \
		and Game._has_whole_numbers(rival, ["temperament"]) and int(rival["temperament"]) in range(RivalChoice.NAMES.size())


static func from_dict(data: Dictionary, rules_of_game: GameRules, seed_of_game: int) -> Championship:
	var championship := Championship.new(rules_of_game, seed_of_game)
	championship.year = int(data["year"])
	championship.next_rival_id = int(data["next_rival_id"])
	for rival_data: Dictionary in data["rivals"]:
		var rival := Rival.from_dict(rival_data)
		championship.rivals[rival.id] = rival
	championship.divisions = _int_ids(data["divisions"])
	championship.tables = _int_ids(data["tables"])
	championship.previous_ranking = _int_ids([data["previous_ranking"]])[0]
	championship.player_vitality = float(data["player_vitality"])
	championship.player_banned_season = int(data["player_banned_season"])
	for bout: Dictionary in data["results"]:
		championship.results.append({"week": int(bout["week"]), "kingdom": int(bout["kingdom"]),
			"division": int(bout["division"]), "a": int(bout["a"]), "b": int(bout["b"]), "result": int(bout["result"])})
		if bout.get("walkover", false):
			championship.results[-1]["walkover"] = true
	return championship


static func _int_ids(kingdoms: Array) -> Array:
	return kingdoms.map(func(kingdom: Array) -> Array:
		return kingdom.map(func(division: Array) -> Array[int]:
			var ids: Array[int] = []
			ids.assign(division.map(func(id: Variant) -> int: return int(id)))
			return ids))
