## Design data for a personality aspect. Values come from vault/llm/Personalidade.md
## and vault/Atributos de estado.md. An effect of 0 means "no effect".
class_name Aspect
extends Resource

## Fixed ID for the save, for example "esforcado".
@export var id: String = ""
@export var name: String = ""
## ID of the opposite aspect, or "" when it has none.
@export var opposite_id: String = ""
## Short texts the monster sheet shows (vault/llm/Personalidade.md, Lista de aspectos).
@export var benefit: String = ""
@export var cost: String = ""
## Color the incubation shows for this aspect.
@export var color: Color = Color.GRAY
## Change to the training gain (0.1 = +10%).
@export var training_gain: float = 0.0
## Fatigue added by each training, on top of the normal fatigue.
@export var training_fatigue_added: int = 0
## Fatigue removed by each rest, on top of the normal rest.
@export var rest_fatigue_removed: int = 0
## Change to each stress increase (0.5 = +50%).
@export var stress_up: float = 0.0
## Change to each stress decrease (0.5 = +50%).
@export var stress_down: float = 0.0
## Points added to obedience.
@export var obedience: int = 0
