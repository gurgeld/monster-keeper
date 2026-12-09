## The values of a dragon that a fight uses: the 6 trainable stats, the 3
## resistances and the age. Plain values, so the fight rules do not depend on
## the dragon or the genome.
class_name Duelist
extends RefCounted

## Indexes of stats.
const STRIKE := 0
const BITE := 1
const FIRE := 2
const SPEED := 3
const PRECISION := 4
const INTELLIGENCE := 5

## Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência.
var stats: Array[int] = []
## Damage multiplier received from Golpe, Mordida, Fogo (smaller is better).
var resistances: Array[float] = []
var age_weeks: int


func _init(stats_: Array[int], resistances_: Array[float], age_weeks_: int) -> void:
	stats = stats_
	resistances = resistances_
	age_weeks = age_weeks_
