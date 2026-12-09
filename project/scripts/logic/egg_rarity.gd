## The rarity of an egg origin: mean and deviation of the gene count curve of each grade
## (vault/llm/Ovo.md, Raridade). Balance data, not a fixed rule.
class_name EggRarity
extends Resource

## Index = grade (0, 1, 2).
@export var means: Array[float] = [0.0, 0.0, 0.0]
@export var deviations: Array[float] = [1.0, 1.0, 1.0]
