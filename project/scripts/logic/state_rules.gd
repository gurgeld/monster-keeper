## Rules of the state attributes: Fadiga, Tensão, Motivação and Fome (vault/llm/Atributos de estado.md).
## Pure rules: no state, no randomness. The values live only in data/state_rules.tres.
class_name StateRules
extends Resource

## The effect of the action of the week. A rest and a conception have no effect of their own.
enum Action { NONE, TRAINING, MATCH, WORK }
## Indexes of the 4 values of week_state.
enum { FATIGUE, TENSION, MOTIVATION, HUNGER }
## The meal of week_state of a dragon with no meal in the week: no change of the Fome.
const NO_MEAL := -1

@export_group("Actions")
## Effect on [Fadiga, Tensão, Fome], index = Action.
@export var action_fatigue: Array[int] = [0, 26, 30, 15]
@export var action_tension: Array[int] = [0, 10, 12, 5]
@export var action_hunger: Array[int] = [0, 5, 7, 5]

@export_group("Natural decay")
## Each week: Fadiga −fatigue_decay, Tensão −tension_decay, Fome +hunger_rise, and the Motivação
## walks motivation_decay toward 0 without passing 0.
@export var fatigue_decay: int = 19
@export var tension_decay: int = 8
@export var hunger_rise: int = 5
@export var motivation_decay: int = 4

@export_group("Meal")
## Index = Dragon.Meal: pobre, normal, rica.
@export var meal_hunger: Array[int] = [-6, -11, -16]
@export var meal_costs: Array[int] = [2, 5, 10]

@export_group("Extremes")
## With this Fome or more at the end of the week, the dragon dies.
@export var starvation_hunger: int = 100
## The alert of the Fome, only in the week the value gets there.
@export var alert_hunger: int = 80
## With this Motivação or less, the dragon refuses every action.
@export var refusal_motivation: int = -100

@export_group("Fight")
## Above the threshold, the loss grows in line up to the max loss at 100.
@export var fight_threshold: int = 50
@export var fatigue_max_loss: float = 0.2
@export var tension_max_loss: float = 0.3

@export_group("Match result")
@export var win_motivation: int = 6
@export var loss_motivation: int = -6
## Added to the first win of the dragon against that opponent.
@export var first_win_motivation: int = 3
## Added to a win against an opponent that won the last encounter.
@export var revenge_motivation: int = 6
## Added to a defeat against an opponent that lost the last encounter.
@export var upset_motivation: int = -6


## The account of the week: value + effect of the match (when played_match) + effect of the action +
## effect of the meal (only the Fome) + natural decay. The values go in the range only at the end.
## state = [Fadiga, Tensão, Motivação, Fome]; motivation_change is the change of the results of the
## matches of the week.
func week_state(state: Array, action: Action, meal: int, motivation_change := 0, played_match := false) -> Array[int]:
	var value := _with_match(state, motivation_change, played_match)
	value[MOTIVATION] -= clampi(value[MOTIVATION], -motivation_decay, motivation_decay)
	value[FATIGUE] += action_fatigue[action] - fatigue_decay
	value[TENSION] += action_tension[action] - tension_decay
	value[HUNGER] += action_hunger[action] + (meal_hunger[meal] if meal != NO_MEAL else 0) + hunger_rise
	return _in_range(value)


## The values after the match of the week, in the range: the routine decides the action with them, and
## the gain of the training uses them (vault/llm/Treino semanal.md, Ordem da semana (v0.4)).
## state = [Fadiga, Tensão, Motivação, Fome].
func after_match(state: Array, motivation_change: int) -> Array[int]:
	return _in_range(_with_match(state, motivation_change, true))


## The values + the change of the Motivação + the effect of the match (when played_match), not in the range.
func _with_match(state: Array, motivation_change: int, played_match: bool) -> Array[int]:
	var effect := Action.MATCH if played_match else Action.NONE
	return [state[FATIGUE] + action_fatigue[effect], state[TENSION] + action_tension[effect],
		state[MOTIVATION] + motivation_change, state[HUNGER] + action_hunger[effect]]


static func _in_range(value: Array[int]) -> Array[int]:
	return [
		clampi(value[FATIGUE], 0, Dragon.MAX_FATIGUE),
		clampi(value[TENSION], 0, Dragon.MAX_TENSION),
		clampi(value[MOTIVATION], Dragon.MIN_MOTIVATION, Dragon.MAX_MOTIVATION),
		clampi(value[HUNGER], Dragon.MIN_HUNGER, Dragon.MAX_HUNGER),
	]


## The stats of the dragon of the player for a fight, with the Fadiga and the Tensão of the start of
## the week: Precisão and Velocidade lose up to fatigue_max_loss, Inteligência up to tension_max_loss.
func fight_stats(stats: Array[int], fatigue: int, tension: int) -> Array[int]:
	var result := stats.duplicate()
	var fatigue_loss := fatigue_max_loss * maxi(0, fatigue - fight_threshold) / (100.0 - fight_threshold)
	var tension_loss := tension_max_loss * maxi(0, tension - fight_threshold) / (100.0 - fight_threshold)
	for stat: int in [Duelist.SPEED, Duelist.PRECISION]:
		result[stat] = roundi(stats[stat] * (1.0 - fatigue_loss))
	result[Duelist.INTELLIGENCE] = roundi(stats[Duelist.INTELLIGENCE] * (1.0 - tension_loss))
	return result


## The change of the Motivação after a match. result is a FightRules result seen from the dragon
## (X_WINS = the dragon won). encounter is Dragon.encounter_with(opponent) before this match.
## The bonuses add up.
func match_motivation(result: int, encounter: Dictionary) -> int:
	if result == FightRules.DRAW:
		return 0
	var last: int = encounter.get("last", FightRules.DRAW)
	if result == FightRules.X_WINS:
		var change := win_motivation
		if not encounter.get("won", false):
			change += first_win_motivation
		if last == FightRules.Y_WINS:
			change += revenge_motivation
		return change
	return loss_motivation + (upset_motivation if last == FightRules.X_WINS else 0)


## A dragon that refuses rests by force, and a marked match is a defeat by W.O.
func refuses_action(motivation: int) -> bool:
	return motivation <= refusal_motivation
