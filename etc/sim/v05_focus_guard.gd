## Prototype of Foco and Guarda (v0.5), before the implementation in the game
## (vault/llm/Batalha.md, "Foco e Guarda" and "Simulação antes da implementação").
## Run: cd project && godot --headless --path . --script ../etc/sim/v05_focus_guard.gd
## The Foco and Guarda math lives only here. Everything else uses the game's logic classes:
## Championship.new_rival and its training (formula of v0.5), FightRules (hit, Vitalidade, result).
extends SceneTree

const PAIRS := 3000
const EXTRA_WEEKS_MAX := 100     # extra training weeks of a pair, the same for both dragons
const AGE := 75                  # age factor 1, like a Rival
const STRONGER := 1.2            # criterion 4: 20% more in all stats
const DEFAULT_GUARDED := 0.8
## Focus 0..2 = Golpe, Mordida, Fogo; 3 = Livre. Guard 0..2 = the same attacks; 3 = Aberta.
const FREE := 3
const OPEN := 3
const NAMES := ["Golpe", "Mordida", "Fogo", "Livre"]
const GUARD_NAMES := ["Golpe", "Mordida", "Fogo", "Aberta"]

var draw_band: float
var pairs: Array = []     # [dragon Duelist, Rival Duelist]


func _init() -> void:
	var rules: GameRules = load("res://data/rules.tres")
	draw_band = rules.fight_balance.draw_band
	var championship := Championship.new(rules, 110)
	var rng := RandomNumberGenerator.new()
	rng.seed = 110
	for p in PAIRS:
		var extra := rng.randi_range(0, EXTRA_WEEKS_MAX)
		var pair := []
		for k in 2:
			var rival := championship.new_rival()
			championship.rivals = {}   # the names do not matter here; keeps new_rival fast
			championship._train(rival, extra)
			pair.append(rival.duelist(AGE))
		pairs.append(pair)
	_print_strength()

	var default := _measure(DEFAULT_GUARDED)
	print("\n== Multiplicadores %.2f e %.2f ==" % [DEFAULT_GUARDED, _other(DEFAULT_GUARDED)])
	_print_report(default)
	if _passes(default):
		print("\nTodos os critérios passam com os valores iniciais.")
		quit()
		return

	print("\n== Busca: Guarda a (a + 2b = 3) ==")
	var best_a := -1.0
	var least_miss := INF
	var guarded := 0.5
	while guarded < 0.999:
		var m := _measure(guarded)
		var miss := _miss(m)
		print("a %.2f b %.3f | C1 min %5.1f%% | C2 %+5.1f | C3 %+5.1f | C4 min %5.1f%% | %s" % [guarded,
			_other(guarded), m.c1_min, m.c2, m.c3, m.c4_min, "PASSA" if miss == 0.0 else "falha (%.1f)" % miss])
		# Ties go to the value closest to the default.
		if miss < least_miss or (miss == least_miss and absf(guarded - DEFAULT_GUARDED) < absf(best_a - DEFAULT_GUARDED)):
			least_miss = miss
			best_a = guarded
		guarded = snappedf(guarded + 0.02, 0.01)
	print("\n== Melhor par: %.2f e %.3f (%s) ==" % [best_a, _other(best_a), "passa" if least_miss == 0.0 else "nenhum par passa"])
	_print_report(_measure(best_a))
	quit()


## The multiplier of the 2 other resistances, so the 3 multipliers sum 3.
func _other(guarded: float) -> float:
	return (3.0 - guarded) / 2.0


# ---------- Fight with Foco and Guarda ----------

## Chance of each attack: the Foco (or, if Livre, every attack with the highest stat of the
## attacker) gets (1 + 2i)/3, the others (1 - i)/3, with i = min(1; Int/1000).
func _chances(attacker: Duelist, focus: int) -> Array[float]:
	var i := minf(1.0, attacker.stats[Duelist.INTELLIGENCE] / 1000.0)
	var highest: int = attacker.stats.slice(0, 3).max()
	var chances: Array[float] = []
	for attack in 3:
		var focused := attack == focus if focus != FREE else attacker.stats[attack] == highest
		chances.append((1.0 + 2.0 * i) / 3.0 if focused else (1.0 - i) / 3.0)
	return chances


## Dano Médio with the Foco of the attacker and the Guarda of the defender.
func _average_damage(attacker: Duelist, defender: Duelist, focus: int, guard: int, guarded: float) -> float:
	var chances := _chances(attacker, focus)
	var weighted := 0.0
	var chance_sum := 0.0
	for attack in 3:
		var multiplier := 1.0
		if guard != OPEN:
			multiplier = guarded if attack == guard else _other(guarded)
		var damage := roundi(attacker.stats[attack] * defender.resistances[attack] * multiplier / 10.0)
		weighted += damage * chances[attack]
		chance_sum += chances[attack]
	var hit := FightRules.hit_chance(attacker.stats[Duelist.PRECISION], defender.stats[Duelist.SPEED])
	return weighted / chance_sum * hit


func _rounds(vitality: float, damage: float) -> float:
	return FightRules.NO_DAMAGE_ROUNDS if damage <= 0.0 else vitality / damage


## Score of the dragon for each of its 16 choices (row) against each of the 16 choices of the
## Rival (column): 1 win, 0.5 draw, 0 loss. Choice = focus * 4 + guard.
func _matrix(dragon: Duelist, rival: Duelist, guarded: float) -> Array:
	var on_dragon := []   # [rival focus][dragon guard]
	var on_rival := []    # [dragon focus][rival guard]
	for focus in 4:
		on_dragon.append([])
		on_rival.append([])
		for guard in 4:
			on_dragon[focus].append(_average_damage(rival, dragon, focus, guard, guarded))
			on_rival[focus].append(_average_damage(dragon, rival, focus, guard, guarded))
	var dragon_vitality := FightRules.vitality(dragon)
	var rival_vitality := FightRules.vitality(rival)
	var rows := []
	for d in 16:
		var row: Array[float] = []
		for r in 16:
			var mine := _rounds(dragon_vitality, on_dragon[r / 4][d % 4])
			var theirs := _rounds(rival_vitality, on_rival[d / 4][r % 4])
			row.append((FightRules.result(mine, theirs, draw_band) + 1) / 2.0)
		rows.append(row)
	return rows


# ---------- Criteria ----------

## A fight is one pair and one choice of the Rival (uniform among the 16).
func _measure(guarded: float) -> Dictionary:
	var best_count: Array[int] = []
	best_count.resize(16)
	best_count.fill(0)
	var best_count_open: Array[int] = []   # only the fights where the choice changes the result
	best_count_open.resize(16)
	best_count_open.fill(0)
	var open_fights := 0
	var free_score := 0.0
	var random_score := 0.0
	var best_score := 0.0
	var free_wins := 0.0
	var random_wins := 0.0
	var best_wins := 0.0
	var free_random_guard := 0.0    # Livre and a random Guarda
	var random_focus_open := 0.0    # a random Foco and Aberta
	var strong_wins: Array[float] = []
	strong_wins.resize(16)
	strong_wins.fill(0.0)
	for pair: Array in pairs:
		var m := _matrix(pair[0], pair[1], guarded)
		var strong := _matrix(_scaled(pair[0]), pair[1], guarded)
		for r in 16:
			var best := 0.0
			var worst := 1.0
			var sum := 0.0
			for d in 16:
				best = maxf(best, m[d][r])
				worst = minf(worst, m[d][r])
				sum += m[d][r]
				random_wins += 1.0 if m[d][r] == 1.0 else 0.0
				strong_wins[d] += 1.0 if strong[d][r] == 1.0 else 0.0
			for d in 16:
				if m[d][r] == best:
					best_count[d] += 1
					if worst < best:
						best_count_open[d] += 1
			if worst < best:
				open_fights += 1
			free_score += m[15][r]
			for k in 4:
				free_random_guard += m[FREE * 4 + k][r] / 4.0
				random_focus_open += m[k * 4 + OPEN][r] / 4.0
			free_wins += 1.0 if m[15][r] == 1.0 else 0.0
			random_score += sum / 16.0
			best_score += best
			best_wins += 1.0 if best == 1.0 else 0.0
	var fights := pairs.size() * 16.0
	var c1: Array[float] = []
	var c1_open: Array[float] = []
	for d in 16:
		c1.append(100.0 * best_count[d] / fights)
		c1_open.append(100.0 * best_count_open[d] / maxf(1.0, open_fights))
	var c4: Array[float] = []
	for d in 16:
		c4.append(100.0 * strong_wins[d] / fights)
	return {"c1": c1, "c1_min": c1.min(), "c1_open": c1_open, "open_share": 100.0 * open_fights / fights,
		"free": 100.0 * free_score / fights, "random": 100.0 * random_score / fights,
		"best": 100.0 * best_score / fights,
		"c2": 100.0 * (random_score - free_score) / fights,
		"c2_guard": 100.0 * (free_random_guard - free_score) / fights,
		"c2_focus": 100.0 * (random_focus_open - free_score) / fights, "c3": 100.0 * (best_score - free_score) / fights,
		"free_wins": 100.0 * free_wins / fights, "random_wins": 100.0 * random_wins / (fights * 16.0),
		"best_wins": 100.0 * best_wins / fights, "c4": c4, "c4_min": c4.min()}


func _scaled(duelist: Duelist) -> Duelist:
	var stats: Array[int] = []
	for value: int in duelist.stats:
		stats.append(roundi(value * STRONGER))
	return Duelist.new(stats, duelist.resistances, duelist.age_weeks)


func _passes(m: Dictionary) -> bool:
	return _miss(m) == 0.0


## How far the measures are from the criteria (0 = all pass), in points.
func _miss(m: Dictionary) -> float:
	return maxf(0.0, 5.0 - m.c1_min) + maxf(0.0, absf(m.c2) - 2.0) \
		+ maxf(0.0, 10.0 - m.c3) + maxf(0.0, m.c3 - 25.0) + maxf(0.0, 85.0 - m.c4_min)


func _print_strength() -> void:
	var means: Array[float] = []
	for pair: Array in pairs:
		for duelist: Duelist in pair:
			var total := 0
			for value: int in duelist.stats:
				total += value
			means.append(total / 6.0)
	means.sort()
	print("%d pares (dragão e Rival do mesmo sorteio: Rival novo + 0 a %d semanas iguais)" % [pairs.size(), EXTRA_WEEKS_MAX])
	print("stat médio: p10 %.0f, mediana %.0f, p90 %.0f" % [means[int(means.size() * 0.1)],
		means[means.size() / 2], means[int(means.size() * 0.9)]])


func _print_report(m: Dictionary) -> void:
	print("Pontos = % de vitórias + metade dos empates. Uma luta = 1 par e 1 escolha do Rival (16, uniforme).")
	print("C1 (cada combinação é a melhor em >= 5%%): mínimo %.1f%% (pass: %s)" % [m.c1_min, m.c1_min >= 5.0])
	for d in 16:
		print("   %-7s + %-7s melhor em %5.1f%% das lutas (%5.1f%% das lutas em que a escolha muda o resultado); com +20%%: vence %5.1f%%" % [
			NAMES[d / 4], GUARD_NAMES[d % 4], m.c1[d], m.c1_open[d], m.c4[d]])
	print("   a escolha muda o resultado em %.1f%% das lutas" % m.open_share)
	print("C2 (aleatória - Livre/Aberta, ±2): %+.1f pontos (aleatória %.1f, Livre/Aberta %.1f) (pass: %s)" % [m.c2,
		m.random, m.free, absf(m.c2) <= 2.0])
	print("   só a Guarda aleatória (Foco Livre): %+.1f; só o Foco aleatório (Guarda Aberta): %+.1f" % [m.c2_guard, m.c2_focus])
	print("C3 (melhor resposta - Livre/Aberta, +10 a +25): %+.1f pontos (melhor resposta %.1f) (pass: %s)" % [m.c3,
		m.best, m.c3 >= 10.0 and m.c3 <= 25.0])
	print("   só vitórias: Livre/Aberta %.1f%%, aleatória %.1f%%, melhor resposta %.1f%%" % [m.free_wins,
		m.random_wins, m.best_wins])
	print("C4 (+20%% em todos os stats, vence >= 85%% com qualquer escolha): mínimo %.1f%% (pass: %s)" % [m.c4_min,
		m.c4_min >= 85.0])
