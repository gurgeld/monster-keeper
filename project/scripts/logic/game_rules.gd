## General design numbers for a play session (vault/llm/Economia.md, vault/llm/Ovo.md, vault/llm/Progressão.md).
## Many of them are provisional parameters of the redesign with dragons (spec #65): only tunable, not balanced.
class_name GameRules
extends Resource

@export var starting_money: int = 1000
@export var starting_slots: int = 3
## The dragon of a new game, always the same female with no parents (vault/llm/Ovo.md, Dragão inicial).
@export var starting_dragon_name: String = ""
@export var starting_dragon_genome: String = ""
## The 6 trainable stats, in the order of TrainingRules.Stat.
@export var starting_dragon_stats: Array[int] = []
@export var starting_dragon_age: int = 0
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

@export_group("Dragon sale")
## Price = dragon_sale_power_weight × Poder + dragon_sale_vitality_weight × Vitalidade, rounded to
## tens (vault/llm/Economia.md, Venda). The Vitalidade has the age factor, so an old dragon sells for less.
@export var dragon_sale_power_weight: float = 2000.0
@export var dragon_sale_vitality_weight: float = 0.5

@export_group("Incubation and hatch")
@export var incubation_weeks: int = 4
## Each trainable stat of a newborn is rolled in this range (vault/llm/Ovo.md).
@export var initial_stat_min: int = 10
@export var initial_stat_max: int = 30
## Names for the roll at the hatch (vault/Fluxo de telas.md, Nascimento).
@export var dragon_names: Array[String] = []

@export_group("Training")
## The pure training rules: Modificador table and Fator geral (vault/llm/Treino semanal.md).
@export var training_rules: TrainingRules
## Limits of a routine (vault/llm/Treino semanal.md, Semana e rotina).
@export var routine_max_steps: int = 8
@export var routine_max_rules: int = 3
@export var routine_max_meal_rules: int = 3
## The money of 1 week of work (vault/llm/Treino semanal.md, Trabalho).
@export var work_money: int = 10
## A new rule of the routine editor: "Fadiga new_rule_fatigue ou mais: descansar".
@export var new_rule_fatigue: int = 80
## A new meal rule of the routine editor: "Fome new_meal_rule_hunger ou mais: new_meal_rule_meal".
@export var new_meal_rule_hunger: int = 0
@export var new_meal_rule_meal: Dragon.Meal = Dragon.Meal.RICH

@export_group("State attributes")
## The weekly account, the meal, the fight effect and the extremes (vault/llm/Atributos de estado.md).
@export var state_rules: StateRules
@export_group("Enchantment")
@export var enchantment_rules: EnchantmentRules
## Provisional prices (spec #65): cast a word on an egg, and study a word with no egg.
@export var enchantment_cast_price: int = 200
@export var enchantment_study_price: int = 100
## The gasto administrativo, charged in the first week of each month (vault/llm/Economia.md).
@export var admin_fee: int = 25

@export_group("Age")
## The dragon dies in this week of life, after its action (vault/llm/Vida do dragão.md).
@export var life_weeks: int = 300
## Last week of life of each phase but the last: Filhote, Jovem, Jovem adulto, Adulto (vault/llm/Vida do dragão.md).
@export var phase_last_weeks: Array[int] = [14, 50, 100, 200]
@export var phase_names: Array[String] = ["Filhote", "Jovem", "Jovem adulto", "Adulto", "Idoso"]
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
## Pending item "Fadiga 80 ou mais sem regra de Fadiga" (vault/llm/Fluxo de telas.md, Pendências).
@export var pending_fatigue: int = 80
## Alerts "Fadiga 80 ou mais" and "Tensão 70 ou mais", only in the week the value gets there
## (vault/llm/Fluxo de telas.md, Avançar até um aviso).
@export var alert_fatigue: int = 80
@export var alert_tension: int = 70
## The most weeks of 1 click of "Avançar até um aviso".
@export var advance_until_alert_weeks: int = 60

@export_group("Fight")
@export var fight_balance: FightBalance

@export_group("Championship")
## The Campeonato Real and the Rivais (vault/llm/Campeonato.md, vault/llm/Rivais.md).
@export var championship_rules: ChampionshipRules

@export_group("Friendly")
## The weeks of the year with an Amistoso (vault/llm/Amistoso.md).
@export var friendly_weeks: Array[int] = []

@export_group("Prestige")
## The prestige of the player stays in 0..max_prestige (vault/llm/Prestígio.md).
@export var max_prestige: int = 1000
## Competition -> the prestige a win adds and a defeat takes: "friendly", "championship_" + the division
## name in lower case, "imperial".
@export var prestige_values: Dictionary[String, int] = {}
## The shop rarity at max_prestige. At prestige 0 it is shop_rarity; in between, a straight line.
@export var top_shop_rarity: EggRarity


## The rarity of the shop eggs at this prestige: each mean and deviation in a straight line from
## shop_rarity (prestige 0) to top_shop_rarity (max_prestige) (vault/llm/Prestígio.md, Ovos da loja).
func shop_rarity_at(prestige: int) -> EggRarity:
	var weight := float(prestige) / max_prestige
	var rarity := EggRarity.new()
	for grade in shop_rarity.means.size():
		rarity.means[grade] = lerpf(shop_rarity.means[grade], top_shop_rarity.means[grade], weight)
		rarity.deviations[grade] = lerpf(shop_rarity.deviations[grade], top_shop_rarity.deviations[grade], weight)
	return rarity


## mean_power goes from 0 (no gene) to 1 (27 genes).
func egg_price(mean_power: float) -> int:
	var raw := lerpf(egg_min_price, egg_max_price, mean_power)
	return clampi(roundi(raw / 10.0) * 10, egg_min_price, egg_max_price)


func egg_sale_price(shop_price: int) -> int:
	return roundi(shop_price * egg_sale_share)


## power goes from 0 to 1 (Dragon.power()); vitality is Dragon.vitality().
func dragon_sale_price(power: float, vitality: float) -> int:
	return roundi((dragon_sale_power_weight * power + dragon_sale_vitality_weight * vitality) / 10.0) * 10


## The rule the routine editor adds with "+ Regra" (a new Dictionary each call).
func new_routine_rule() -> Dictionary:
	return {"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": new_rule_fatigue, "action": Routine.REST}


## The meal rule the routine editor adds with "+ Regra de refeição" (a new Dictionary each call).
func new_meal_rule() -> Dictionary:
	return {"comparator": Routine.Comparator.GE, "threshold": new_meal_rule_hunger, "meal": new_meal_rule_meal}


## Phase index for a week of life: 0 Filhote, 1 Jovem, 2 Jovem adulto, 3 Adulto, 4 Idoso.
func phase_of(age: int) -> int:
	for phase in phase_last_weeks.size():
		if age <= phase_last_weeks[phase]:
			return phase
	return phase_last_weeks.size()


## The Filhote does not train, work or fight (vault/llm/Vida do dragão.md, Fases de idade).
func is_filhote(age: int) -> bool:
	return phase_of(age) == 0
