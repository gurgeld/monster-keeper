## General design numbers for a play session (vault/llm/Economia.md, vault/llm/Ovo.md, vault/llm/Progressão.md).
class_name GameRules
extends Resource

@export var starting_money: int = 1000
@export var starting_slots: int = 3
## The price of each slot after the starting ones, in order. The last one is the maximum
## (vault/llm/Economia.md, Vagas).
@export var slot_prices: Array[int] = []
@export var breeds: Array[Breed] = []
@export var aspects: Array[Aspect] = []

@export_group("Shop")
@export var shop_size: int = 5
@export var shop_refresh_weeks: int = 4
## Fictitious parent alleles: breed base × (1 + a factor in this range).
@export var shop_allele_min: float = -0.1
@export var shop_allele_max: float = 0.1
@export var free_egg_allele_min: float = -0.1
@export var free_egg_allele_max: float = 0.0

@export_group("Egg price")
## Price = base + (quality − 6.0) × per_quality, rounded to tens, then limited.
@export var egg_base_price: int = 650
@export var egg_price_per_quality: float = 1250.0
@export var egg_min_price: int = 400
@export var egg_max_price: int = 900
## A stored egg sells for this share of its shop price.
@export var egg_sale_share: float = 0.2
## In the old phase, a monster sells for this share of the price of its level (vault/llm/Economia.md, Venda).
@export var old_monster_sale_share: float = 0.5


@export_group("Incubation and word")
@export var incubation_weeks: int = 4
## Each use of a word multiplies its strength for the next eggs by this number (vault/llm/Palavra.md).
@export var word_wear: float = 0.75
## The price to learn the effect of a word without an egg (vault/llm/Palavra.md, Estudo de palavras).
@export var word_study_price: int = 100
## Aspect IDs of the 4 pairs of the scale, 2 by 2. The game seed links each music to 1 pair
## (vault/llm/Personalidade.md, Balança).
@export var incubation_pairs: Array[String] = []
## Temperature and humidity go from 0 to grid size − 1. They start in the middle.
@export var incubation_grid_size: int = 5
@export var incubation_start_temperature: int = 2
@export var incubation_start_humidity: int = 2
## A zone of the egg profile is its center and the cells up to this grid distance
## (vault/llm/Personalidade.md, Perfil do ovo).
@export var incubation_zone_radius: int = 1
## Names for the roll at the hatch (vault/Fluxo de telas.md, Nascimento).
@export var monster_names: Array[String] = []

@export_group("Routine and age")
## Limits of a routine (vault/Treino semanal.md, Semana e rotina).
@export var routine_max_steps: int = 8
@export var routine_max_rules: int = 3
## Last week of life of each phase but the last: young, prime (vault/Treino semanal.md, Tempo de vida).
@export var phase_last_weeks: Array[int] = [40, 110]
## Training factor of each phase: young, prime, old.
@export var phase_training_factors: Array[float] = [1.25, 1.0, 0.5]
## The monster dies at the end of this week of life.
@export var lifespan_weeks: int = 156
## The report warns when this number of weeks of life is left (vault/Fluxo de telas.md, avisos).
@export var life_warning_weeks: int = 8
## Old-age decline: from this week of life, every interval weeks, each stat loses this share.
@export var decline_first_week: int = 114
@export var decline_interval_weeks: int = 4
@export var decline_share: float = 0.02

@export_group("Stress")
## Training with this fatigue or more, before the training, adds stress
## (vault/Atributos de estado.md, Estresse).
@export var stress_fatigue_limit: int = 60
@export var stress_from_hard_training: int = 10
@export var stress_removed_by_rest: int = 10

@export_group("Pending items and alerts")
## Pending item "fadiga 80 ou mais sem regra de fadiga" (vault/Fluxo de telas.md, Pendências).
@export var pending_fatigue: int = 80
## Alerts "fadiga 80 ou mais" and "estresse 70 ou mais" (vault/Fluxo de telas.md, Avançar até um aviso).
@export var alert_fatigue: int = 80
@export var alert_stress: int = 70
## The most weeks of 1 click of "Avançar até um aviso".
@export var advance_until_alert_weeks: int = 60

@export_group("Breeding")
## Weeks of pregnancy, from the week of the conception. Then the egg goes to the stored eggs
## (vault/llm/Procriação.md, Concepção, gestação e recuperação).
@export var gestation_weeks: int = 9
## Weeks after the egg in which the mother cannot conceive. The father has no wait.
@export var recovery_weeks: int = 3

@export_group("Tournament")
## Index = level of a monster: Regional, Nacional, Mundial (vault/llm/Progressão.md, Níveis).
@export var tournament_levels: Array[TournamentLevel] = []
@export var battle_rules: BattleRules
## The calendar keeps the editions of this many weeks, from the week to play (vault/llm/Save.md).
@export var calendar_weeks: int = 12
## Added at the end of the tournament, with no stat gain (vault/Treino semanal.md, Semana de torneio).
@export var tournament_fatigue: int = 20
## Stress change of each fight, before the aspects (vault/Atributos de estado.md, Estresse).
@export var stress_after_win: int = -10
@export var stress_after_loss: int = 15

@export_group("Obedience")
## Obedience = base + Intelligence ÷ divisor (up to max) − young − stress ÷ divisor
## − (fatigue − limit) ÷ divisor above the limit, + aspects (vault/Atributos de estado.md, Obediência).
@export var obedience_base: int = 40
@export var obedience_intelligence_divisor: float = 5.0
@export var obedience_intelligence_max: float = 40.0
@export var obedience_young: int = -10
@export var obedience_stress_divisor: float = 4.0
@export var obedience_fatigue_limit: int = 60
@export var obedience_fatigue_divisor: float = 2.0
## Obedience goes from 0 to this. The opponents always have it (vault/llm/Batalha.md, Oponentes).
@export var obedience_max: int = 100


func egg_price(quality: float) -> int:
	var raw := roundi(egg_base_price + (quality - 6.0) * egg_price_per_quality)
	return clampi(roundi(raw / 10.0) * 10, egg_min_price, egg_max_price)


func egg_sale_price(shop_price: int) -> int:
	return roundi(shop_price * egg_sale_share)


## Phase index for a week of life: 0 young, 1 prime, 2 old.
func phase_of(age: int) -> int:
	for phase in phase_last_weeks.size():
		if age <= phase_last_weeks[phase]:
			return phase
	return phase_last_weeks.size()


## Each music links to 1 pair of incubation_pairs.
func incubation_music_count() -> int:
	@warning_ignore("integer_division")
	return incubation_pairs.size() / 2


func phase_training_factor(age: int) -> float:
	return phase_training_factors[phase_of(age)]


func breed_by_id(breed_id: String) -> Breed:
	for breed in breeds:
		if breed.id == breed_id:
			return breed
	return null


func aspect_by_id(aspect_id: String) -> Aspect:
	for aspect in aspects:
		if aspect.id == aspect_id:
			return aspect
	return null
