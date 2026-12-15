## Training gain rules (seam 2: pure, no state). The values live only in
## data/training_rules.tres. Rules come from vault/llm/Treino semanal.md
## ("Treinos" and "Ganho do treino").
class_name TrainingRules
extends Resource

## The 6 trainable stats, in the order of the points and bonus arrays.
enum Stat { GOLPE, MORDIDA, FOGO, VELOCIDADE, PRECISAO, INTELIGENCIA }
## The 7 trainings ("Treino 1" to "Treino 7" in the spreadsheet).
enum Training { GOLPE, MORDIDA, FOGO, GERAL, VELOCIDADE, PRECISAO, INTELIGENCIA }

## Modificador table: one row per Training, one value per Stat (fraction).
@export var modifiers: Array[PackedFloat64Array]
@export var base_gain: float
## Weights of the state attributes in the Fator geral.
@export var fatigue_weight: float
@export var tension_weight: float
@export var motivation_weight: float
@export var hunger_weight: float


## Fator geral, the same for the 6 stats. The state attributes are integers:
## Fadiga and Tensão 0..100, Motivação and Fome -100..100 (percent).
func general_factor(fatigue: int, tension: int, motivation: int, hunger: int) -> float:
	return (1.0 - (fatigue_weight * fatigue + tension_weight * tension) / 100.0) \
			* (1.0 + motivation_weight * motivation / 100.0) \
			* (1.0 - hunger_weight * hunger / 100.0)


## Points each stat gains from one training. points and bonus have one entry
## per Stat; bonus is the genetic multiplier (1.3 = 130%). age_factor is the
## one of the Vitalidade (FightRules.age_factor); the Rivais use 1.
func gains(training: Training, points: Array[int], bonus: Array[float],
		general_factor: float, age_factor: float) -> Array[int]:
	var result: Array[int] = []
	for stat in Stat.size():
		var raw := base_gain * general_factor * age_factor * bonus[stat] \
				* modifiers[training][stat] / pow(points[stat], 1.0 / 3.0)
		# The epsilon keeps an exact value (58) that the float math gives as
		# 57.999… from losing a point.
		result.append(floori(raw + 1e-6))
	return result
