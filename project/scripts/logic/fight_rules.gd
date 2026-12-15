## Fight by calculation, from vault/llm/Batalha.md ("Cálculo da luta",
## "Vencedor e empate", "Vitalidade"). Pure rules: no state, no randomness.
class_name FightRules
extends RefCounted


## Chance that the attacker hits: its Precision against the Speed of the defender.
static func hit_chance(precision: int, speed: int) -> float:
	var difference := float(precision - speed) / speed
	if precision >= speed:
		return minf(0.98, 0.594 + 0.386 * difference)
	return maxf(0.36, 0.594 + 0.468 * difference)



## Damage of Golpe, Mordida, Fogo: ROUND(attack × resistance of the defender / 10). The Guarda of
## the defender multiplies its resistances.
static func attack_damages(attacker: Duelist, defender: Duelist, balance: FightBalance) -> Array[int]:
	var damages: Array[int] = []
	for attack: int in [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE]:
		var multiplier := 1.0
		if defender.guard != Duelist.OPEN:
			multiplier = balance.guarded_resistance if attack == defender.guard else balance.other_resistance
		damages.append(damage(attacker, defender, attack, multiplier))
	return damages


## Damage of one attack against the resistance of the defender, × the multiplier of its Guarda.
static func damage(attacker: Duelist, defender: Duelist, attack: int, multiplier := 1.0) -> int:
	return roundi(attacker.stats[attack] * defender.resistances[attack] * multiplier / 10.0)


## Chance of each attack. The attack of the Foco gets the highest chance. With Livre, every attack
## with the highest stat gets it, so with a tie the sum is above 1 (the mean divides by it).
## i = min(1; Int / 1000): the stats have no cap, and the lower chance must not go below 0.
static func attack_chances(attacker: Duelist) -> Array[float]:
	var attacks := attacker.stats.slice(Duelist.STRIKE, Duelist.FIRE + 1)
	var highest: int = attacks.max()
	var i := minf(1.0, attacker.stats[Duelist.INTELLIGENCE] / 1000.0)
	var chances: Array[float] = []
	for attack in attacks.size():
		var focused: bool = attack == attacker.focus if attacker.focus != Duelist.FREE else attacks[attack] == highest
		chances.append((1.0 + 2.0 * i) / 3.0 if focused else (1.0 - i) / 3.0)
	return chances


## Dano Médio: mean of the damages weighted by the chances, × hit chance.
static func average_damage(attacker: Duelist, defender: Duelist, balance: FightBalance) -> float:
	var damages := attack_damages(attacker, defender, balance)
	var chances := attack_chances(attacker)
	var weighted := 0.0
	var chance_sum := 0.0
	for i in damages.size():
		weighted += damages[i] * chances[i]
		chance_sum += chances[i]
	var hit := hit_chance(attacker.stats[Duelist.PRECISION], defender.stats[Duelist.SPEED])
	return weighted / chance_sum * hit



## Curve of the tab Vitalidade, in parts of 50 weeks (u goes from 0 to 1 in each part).
static func age_factor(weeks: int) -> float:
	if weeks <= 0 or weeks > 300:
		return 0.0
	if weeks <= 50:
		return 1.0 - pow((50.0 - weeks) / 50.0, 2)
	if weeks <= 100:
		return 1.0
	# Start of the part of 50 weeks: 100, 150, 200 or 250.
	var start := 100 + (weeks - 101) / 50 * 50
	var u := (weeks - start) / 50.0
	if weeks <= 150:
		return 1.0 - 0.05 * u * u
	if weeks <= 200:
		return 0.95 - 0.05 * u - 0.05 * u * u
	if weeks <= 250:
		return 0.85 - 0.15 * u - 0.05 * u * u
	return 0.65 - 0.25 * u - 0.4 * u * u


## Mean of the 6 trainable stats × age factor. Resistances do not count.
static func vitality(duelist: Duelist) -> float:
	var total := 0
	for stat: int in duelist.stats:
		total += stat
	return total / 6.0 * age_factor(duelist.age_weeks)


## Rounds2die of a duelist that takes no damage (average damage 0). A finite value, not INF, so
## the result stays valid: the duelist wins against any duelist that takes damage, and 2 such
## duelists draw.
const NO_DAMAGE_ROUNDS := 1000000.0


## Rounds the duelist lasts: its Vitality ÷ the average damage of the opponent.
static func rounds_to_die(duelist: Duelist, opponent: Duelist, balance: FightBalance) -> float:
	var damage := average_damage(opponent, duelist, balance)
	if damage <= 0.0:
		return NO_DAMAGE_ROUNDS
	return vitality(duelist) / damage



enum { Y_WINS = -1, DRAW = 0, X_WINS = 1 }


## The highest Rounds2die wins. Draw if the values are equal (also 0 and 0)
## or differ by less than draw_band × their mean.
static func result(r_x: float, r_y: float, draw_band: float) -> int:
	if r_x == r_y or absf(r_x - r_y) < draw_band * (r_x + r_y) / 2.0:
		return DRAW
	return X_WINS if r_x > r_y else Y_WINS


## Each duelist fights with its Foco and its Guarda.
static func fight(x: Duelist, y: Duelist, balance: FightBalance) -> int:
	return result(rounds_to_die(x, y, balance), rounds_to_die(y, x, balance), balance.draw_band)
