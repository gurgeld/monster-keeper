## Design data for a tournament level (vault/llm/Batalha.md, Torneio; vault/llm/Economia.md, Torneios;
## vault/llm/Procriação.md, Limite da linhagem). The index in GameRules.tournament_levels is the level
## of a dragon: 0 Regional, 1 Nacional, 2 Mundial.
class_name TournamentLevel
extends Resource

@export var id: String = ""
@export var name: String = ""
## An edition happens in each week that is a multiple of this number.
@export var interval_weeks: int = 4
## Each opponent gets a number of training weeks in this range.
@export var training_weeks_min: int = 5
@export var training_weeks_max: int = 25
## Rarity of the genome of each opponent (vault/llm/Batalha.md, Oponentes).
@export var opponent_rarity: EggRarity
## Rarity of the fictitious parents of the egg of the champion (vault/llm/Batalha.md, Prêmio).
@export var egg_rarity: EggRarity
@export var entry_fee: int = 0
@export var champion_prize: int = 0
@export var runner_up_prize: int = 0
## Sale price of a dragon of this level (vault/llm/Economia.md, Venda).
@export var dragon_sale_price: int = 100
