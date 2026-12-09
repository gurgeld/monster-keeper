## General design numbers for a play session (vault/llm/Economia.md, vault/llm/Ovo.md, vault/llm/Progressão.md).
## Many of them are provisional parameters of the redesign with dragons (spec #65): only tunable, not balanced.
class_name GameRules
extends Resource

@export var starting_money: int = 1000
@export var starting_slots: int = 3
## The price of each slot after the starting ones, in order. The last one is the maximum
## (vault/llm/Economia.md, Vagas).
@export var slot_prices: Array[int] = []

@export_group("Shop")
@export var shop_size: int = 5
@export var shop_refresh_weeks: int = 4
## Rarity of the fictitious parents of each egg origin (vault/llm/Ovo.md, Raridade).
@export var shop_rarity: EggRarity
@export var free_egg_rarity: EggRarity

@export_group("Egg price")
## Price = linear from min to max by the mean power of the 2 parents, rounded to tens.
@export var egg_min_price: int = 400
@export var egg_max_price: int = 900
## A stored egg sells for this share of its shop price.
@export var egg_sale_share: float = 0.2
## In the Velhice, a dragon sells for this share of the price of its level (vault/llm/Economia.md, Venda).
@export var old_dragon_sale_share: float = 0.5

@export_group("Incubation and hatch")
@export var incubation_weeks: int = 4
## Each trainable stat of a newborn is rolled in this range (vault/llm/Ovo.md).
@export var initial_stat_min: int = 10
@export var initial_stat_max: int = 30
## Names for the roll at the hatch (vault/Fluxo de telas.md, Nascimento).
@export var dragon_names: Array[String] = []

@export_group("Age")
## The dragon dies in this week of life, after its action (vault/llm/Vida do dragão.md).
@export var life_weeks: int = 300
## Last week of life of each phase but the last: Filhote, Auge (vault/llm/Vida do dragão.md).
@export var phase_last_weeks: Array[int] = [50, 100]
@export var phase_names: Array[String] = ["Filhote", "Auge", "Velhice"]
## The alert "faltam N semanas de vida" comes once, when this many weeks of life are left.
@export var last_weeks_alert: int = 8

@export_group("Breeding")
## The father and the mother need this many weeks of life or more (vault/llm/Vida do dragão.md).
@export var breeding_min_age: int = 51
## The last week of life in which a mother can conceive. The week of the conception is week
## age + 1 of life, so the egg comes before the death (vault/llm/Vida do dragão.md).
@export var mother_last_conception_week: int = 291
## The week of the conception is week 1 (vault/llm/Procriação.md).
@export var gestation_weeks: int = 9
## Weeks after the egg in which the mother cannot conceive.
@export var recovery_weeks: int = 3

@export_group("Alerts")
## The most weeks of 1 click of "Avançar até um aviso".
@export var advance_until_alert_weeks: int = 60

@export_group("Tournament")
## Index = level of a dragon: Regional, Nacional, Mundial (vault/llm/Progressão.md, Níveis).
@export var tournament_levels: Array[TournamentLevel] = []


## mean_power goes from 0 (no gene) to 1 (27 genes).
func egg_price(mean_power: float) -> int:
	var raw := lerpf(egg_min_price, egg_max_price, mean_power)
	return clampi(roundi(raw / 10.0) * 10, egg_min_price, egg_max_price)


func egg_sale_price(shop_price: int) -> int:
	return roundi(shop_price * egg_sale_share)


## Phase index for a week of life: 0 Filhote, 1 Auge, 2 Velhice.
func phase_of(age: int) -> int:
	for phase in phase_last_weeks.size():
		if age <= phase_last_weeks[phase]:
			return phase
	return phase_last_weeks.size()
