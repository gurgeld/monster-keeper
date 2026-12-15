## Balance simulation for changes-v3 (Campeonato, Rivais, atributos de estado novos).
## Run: cd project && godot --headless --path . --script ../etc/sim/v3_balance.gd
## Uses the game's own logic classes (Genome, EggGenerator, TrainingRules, FightRules).
extends SceneTree

# ---- Parameters under test ----
var ENTRY_WEEKS_MIN := 20          # training weeks of a new Rival when it enters Division C
var ENTRY_WEEKS_MAX := 60
var SEASON_WEEKS := 20             # training weeks a Rival gains at the start of each season
const CAREER_MIN := 4
const CAREER_MAX := 6
const BURN_IN := 20
const SAMPLED_SEASONS := 40
const PLAYERS := 200
const FATIGUE_REST_AT := 50          # player policy: rest when Fadiga >= this
const FILHOTE_WEEKS := 15            # ages 0-14: the dragon always rests
const BALANCE := preload("res://data/fight_balance.tres")  # Livre and Aberta

var rules: GameRules
var tr: TrainingRules
var rng := RandomNumberGenerator.new()
var rival_rarity: EggRarity
var avg_stat := {}
const PRIZES := [[6000, 3000, 1500], [3000, 1500, 800], [1500, 750, 400]]
const PRESTIGE := [40, 20, 10]
const OPP := [0, 1, 2, 4, 5, 6]      # fixed routine of a Rival (no Geral)


func _init() -> void:
	rules = load("res://data/rules.tres")
	tr = rules.training_rules
	rng.seed = 12345
	var args := OS.get_cmdline_user_args()
	if args.size() == 3:
		ENTRY_WEEKS_MIN = int(args[0]); ENTRY_WEEKS_MAX = int(args[1]); SEASON_WEEKS = int(args[2])
	print("entrada %d-%d semanas, +%d por temporada" % [ENTRY_WEEKS_MIN, ENTRY_WEEKS_MAX, SEASON_WEEKS])
	rival_rarity = rules.shop_rarity
	var world := _steady_world()
	_print_world(world)
	var tiers := {"loja": rules.shop_rarity, "ovo_premio_C": load("res://data/rarities/championship_egg_c.tres"),
		"ovo_premio_A": load("res://data/rarities/championship_egg_a.tres")}
	for tier: String in tiers:
		_measure_player(tier, tiers[tier], world)
	quit()


# ---------- Rivals ----------

func _new_rival(weeks: int) -> Dictionary:
	var genome := EggGenerator.generate(rival_rarity, rng.randi())
	var stats: Array[int] = []
	for i in 6:
		stats.append(rng.randi_range(rules.initial_stat_min, rules.initial_stat_max))
	var career := rng.randi_range(CAREER_MIN, CAREER_MAX)
	var rival := {"genome": genome, "stats": stats, "career": career, "played": 0}
	_train_rival(rival, weeks)
	return rival


func _bonus(genome: Genome) -> Array[float]:
	var b: Array[float] = []
	for s in 6:
		b.append(genome.bonus(Genome.RESISTANCE_COUNT + s))
	return b


func _train_rival(rival: Dictionary, weeks: int) -> void:
	var b := _bonus(rival.genome)
	for i in weeks:
		var g := tr.gains(OPP[i % 6], rival.stats, b, 1.0, 1.0)
		for s in 6:
			rival.stats[s] += g[s]


func _duelist(stats: Array[int], genome: Genome, age: int) -> Duelist:
	var res: Array[float] = []
	for i in 3:
		res.append(genome.bonus(i))
	return Duelist.new(stats.duplicate(), res, age)


func _rival_duelist(r: Dictionary) -> Duelist:
	return _duelist(r.stats, r.genome, 75)


## Points of each of the 8 in a double round robin (fights are deterministic: 2 × the same result).
func _season_points(duelists: Array) -> Array[float]:
	var pts: Array[float] = []
	pts.resize(duelists.size())
	pts.fill(0.0)
	for i in duelists.size():
		for j in range(i + 1, duelists.size()):
			var r := FightRules.fight(duelists[i], duelists[j], BALANCE)
			if r == 1: pts[i] += 6
			elif r == -1: pts[j] += 6
			else:
				pts[i] += 2; pts[j] += 2
	return pts


func _ranked(div: Array) -> Array:
	var ds := div.map(func(r): return _rival_duelist(r))
	var pts := _season_points(ds)
	var idx := range(div.size())
	idx.sort_custom(func(a, b):
		if pts[a] != pts[b]: return pts[a] > pts[b]
		return FightRules.vitality(ds[a]) > FightRules.vitality(ds[b]))
	return idx.map(func(i): return div[i])


## One kingdom. Returns snapshots of the 3 divisions at the start of each sampled season.
func _steady_world() -> Array:
	var divs := [[], [], []]   # A, B, C
	for d in 3:
		for i in 8:
			divs[d].append(_new_rival(rng.randi_range(ENTRY_WEEKS_MIN, ENTRY_WEEKS_MAX)))
	var snaps := []
	for season in BURN_IN + SAMPLED_SEASONS:
		if season >= BURN_IN:
			snaps.append(divs.map(func(dv): return dv.map(func(r): return {"stats": r.stats.duplicate(), "genome": r.genome})))
		var A := _ranked(divs[0]); var B := _ranked(divs[1]); var C := _ranked(divs[2])
		var nA := A.slice(0, 6) + B.slice(0, 2)
		var nB := A.slice(6, 8) + B.slice(2, 6) + C.slice(0, 2)
		var nC := B.slice(6, 8) + C.slice(2, 6)
		var candB := B.slice(2, 6); var candC := C.slice(2, 6)
		for r in A + B + C:
			r.played += 1
		var keep := func(r): return r.played < r.career
		nA = nA.filter(keep); nB = nB.filter(keep); nC = nC.filter(keep)
		for r in candB.filter(keep):
			if nA.size() < 8 and nB.has(r):
				nB.erase(r); nA.append(r)
		for r in candC.filter(keep):
			if nB.size() < 8 and nC.has(r):
				nC.erase(r); nB.append(r)
		while nA.size() < 8:   # rare: not enough candidates
			nA.append(_new_rival(rng.randi_range(ENTRY_WEEKS_MIN, ENTRY_WEEKS_MAX)))
		while nB.size() < 8:
			nB.append(_new_rival(rng.randi_range(ENTRY_WEEKS_MIN, ENTRY_WEEKS_MAX)))
		while nC.size() < 8:
			nC.append(_new_rival(rng.randi_range(ENTRY_WEEKS_MIN, ENTRY_WEEKS_MAX)))
		for r in nA + nB + nC:
			_train_rival(r, SEASON_WEEKS)
		# New ones already got their entry weeks; the extra season weeks shift them a little.
		divs = [nA, nB, nC]
	return snaps


func _print_world(snaps: Array) -> void:
	print("== Rivais em regime (média do stat médio, min-max) ==")
	for d in 3:
		var avgs: Array[float] = []
		for snap in snaps:
			for r in snap[d]:
				var t := 0
				for s: int in r.stats: t += s
				avgs.append(t / 6.0)
		avgs.sort()
		var mean := 0.0
		for a in avgs: mean += a
		print("Div %s: stat médio %.0f (p10 %.0f, p90 %.0f)" % ["ABC"[d], mean / avgs.size(),
			avgs[int(avgs.size() * 0.1)], avgs[int(avgs.size() * 0.9)]])


# ---------- Player ----------

## Weekly loop of a player dragon from hatch (week 5 of year 1). Returns, for each game year 2..6,
## the duelists at each of the 14 match weeks (state debuffs applied).
func _player_life(genome: Genome) -> Dictionary:
	var stats: Array[int] = []
	for i in 6:
		stats.append(rng.randi_range(rules.initial_stat_min, rules.initial_stat_max))
	var b := _bonus(genome)
	var F := 0; var T := 0; var H := 0
	var out := {}
	var step := 0
	for week in range(5, 300 + 5):
		var age := week - 5
		var year := (week - 1) / 52 + 1
		var wy := (week - 1) % 52 + 1
		var match_week := year >= 2 and wy >= 13 and wy <= 39 and wy % 2 == 1
		var dF := 0; var dT := 0; var dH := 0
		if match_week:
			var s := stats.duplicate()
			var fd := maxf(0.0, (F - 50) / 50.0) * 0.2
			var td := maxf(0.0, (T - 50) / 50.0) * 0.3
			s[3] = roundi(s[3] * (1 - fd)); s[4] = roundi(s[4] * (1 - fd)); s[5] = roundi(s[5] * (1 - td))
			if not out.has(year):
				out[year] = []
				var t := 0
				for v: int in stats: t += v
				avg_stat[year] = avg_stat.get(year, 0.0) + t / 6.0
			out[year].append(_duelist(s, genome, age))
			dF = 30; dT = 12; dH = 7
		else:
			var next_is_match := year >= 2 and wy >= 12 and wy <= 38 and wy % 2 == 0
			if age < FILHOTE_WEEKS or F >= FATIGUE_REST_AT or (next_is_match and F > 30):
				pass  # rest (a filhote always rests)
			else:
				var factor := tr.general_factor(F, T, 0, H)
				var g := tr.gains([0, 1, 2, 4, 5, 6][step % 6], stats, b, factor, FightRules.age_factor(age))
				step += 1
				for k in 6: stats[k] += g[k]
				dF = 26; dT = 10; dH = 5
		F = clampi(F + dF - 19, 0, 100)
		T = clampi(T + dT - 8, 0, 100)
		H = clampi(H + dH + 5 - 11, -100, 100)
	return out


func _measure_player(tier: String, rarity: EggRarity, snaps: Array) -> void:
	print("\n== Dragão do jogador, genética '%s' (pontos de 42 / colocação média de 8) ==" % tier)
	var sums := {}
	avg_stat = {}
	for p in PLAYERS:
		var father := EggGenerator.generate(rarity, rng.randi())
		var mother := EggGenerator.generate(rarity, rng.randi())
		var genome := Breeding.child_genome(father, mother, rng.randi())
		var life := _player_life(genome)
		for year in range(2, 7):
			if not life.has(year): continue
			for d in 3:
				var snap: Array = snaps[rng.randi_range(0, snaps.size() - 1)][d]
				var others := snap.slice(0, 7)
				var ods := others.map(func(r): return _rival_duelist(r))
				var opts := _season_points(ods)
				var mine := 0.0
				var prest := 0
				var k := 0
				for i in 7:
					for leg in 2:
						var r := FightRules.fight(life[year][k], ods[i], BALANCE)
						k += 1
						if r == 1:
							mine += 3; prest += PRESTIGE[d]
						elif r == 0:
							mine += 1; opts[i] += 1
						else:
							opts[i] += 3; prest -= PRESTIGE[d]
				var place := 1
				for o in opts:
					if o > mine: place += 1
				var key := "%d-%s" % [year, "ABC"[d]]
				if not sums.has(key): sums[key] = [0.0, 0.0, 0, 0.0, 0.0]
				sums[key][0] += mine; sums[key][1] += place; sums[key][2] += 1
				sums[key][3] += PRIZES[d][place - 1] if place <= 3 else 0
				sums[key][4] += prest
	for year in range(2, 7):
		var line := "ano %d (stat %3.0f):" % [year, avg_stat.get(year, 0.0) / PLAYERS]
		for d in 3:
			var key := "%d-%s" % [year, "ABC"[d]]
			if sums.has(key):
				var n: float = sums[key][2]
				line += "  Div %s %4.1f pts, %.1fº, prêmio %4.0f, prest %+4.0f" % ["ABC"[d], sums[key][0] / n, sums[key][1] / n, sums[key][3] / n, sums[key][4] / n]
		print(line)
