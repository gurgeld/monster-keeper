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
## Foco with no attack, and Guarda with no attack (vault/llm/Batalha.md, Foco e Guarda).
const FREE := 3
const OPEN := 3

## Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência.
var stats: Array[int] = []
## Damage multiplier received from Golpe, Mordida, Fogo (smaller is better).
var resistances: Array[float] = []
var age_weeks: int
## The choice for the fight: Foco (STRIKE, BITE, FIRE or FREE) and Guarda (STRIKE, BITE, FIRE or OPEN).
var focus := FREE
var guard := OPEN
## The name and the history of the dragon: the fight goes in it (vault/llm/Batalha.md, Histórico das escolhas).
var name := ""
var history: FightHistory


## True when focus is a Foco and guard a Guarda of the lists.
static func is_valid_choice(focus_: int, guard_: int) -> bool:
	return focus_ in range(STRIKE, FREE + 1) and guard_ in range(STRIKE, OPEN + 1)


func _init(stats_: Array[int], resistances_: Array[float], age_weeks_: int) -> void:
	stats = stats_
	resistances = resistances_
	age_weeks = age_weeks_
