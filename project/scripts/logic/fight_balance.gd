## Balance values of the fight. The values live only in data/fight_balance.tres.
class_name FightBalance
extends Resource

## Draw if the 2 Rounds2die differ by less than this fraction of their mean.
@export var draw_band: float
## Guarda: the resistance to the guarded attack × guarded_resistance; the 2 others × other_resistance.
@export var guarded_resistance: float
@export var other_resistance: float
## The fights that stay in the recent list of a FightHistory.
@export var history_size := 5
## The fights of the opponent that the Estudioso and the Esperto study (RivalChoice).
@export var rival_last_fights := 3
