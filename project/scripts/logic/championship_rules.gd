## Design data of the Campeonato Real and of the Rivais (vault/llm/Campeonato.md, vault/llm/Rivais.md).
## The numbers are initial: they come from vault/llm/Simulação do Campeonato.md.
class_name ChampionshipRules
extends Resource

@export_group("Format")
## The kingdoms of the world, in a fixed order.
@export var kingdom_names: Array[String] = []
## The index of the kingdom of the player in kingdom_names.
@export var player_kingdom: int = 2
## The divisions of each kingdom, the strongest first.
@export var division_names: Array[String] = []
@export var competitors_per_division: int = 8
## The rounds, in order. A round is a list of label numbers (1 = C1): each 2 numbers are 1 match.
@export var rounds: Array[PackedInt32Array] = []
## The week of the year of the first match. Each later match is match_week_interval weeks after.
@export var first_match_week: int = 13
@export var match_week_interval: int = 2
## How many times the list of rounds repeats in a season.
@export var legs: int = 2
@export var win_points: int = 3
@export var draw_points: int = 1
## The first ones of B and C go up, and as many of the last ones of A and B go down.
@export var promoted_count: int = 2
## The last ones of C leave the Campeonato.
@export var excluded_count: int = 2

@export_group("Player")
## The window of the entries: from this week of a year to this week of the next year (vault/llm/Campeonato.md,
## Inscrição). In year 1 it starts in week 1.
@export var entry_first_week: int = 40
@export var entry_last_week: int = 12
## Index = division: the fee of the entry, paid with the entry.
@export var entry_fees: Array[int] = []
## Index = division: the money of the 1st, the 2nd and the 3rd.
@export var prizes: Array[PackedInt32Array] = []
## Index = division: the rarity of the fictitious parents of the egg of the 1st.
@export var winner_egg_rarities: Array[EggRarity] = []

@export_group("Imperial")
## The quarters of the Torneio Imperial, in order: [kingdom, place, kingdom, place] each (place 0 = 1st of A)
## (vault/llm/Torneio Imperial.md, Chaves).
@export var imperial_quarters: Array[PackedInt32Array] = []
## Index = match: the week of the year of the 4 quarters, the 2 semifinals, the dispute of the 3rd and the final.
@export var imperial_weeks: Array[int] = []
## The money of the 1st, the 2nd and the 3rd.
@export var imperial_prizes: PackedInt32Array = []
## The rarity of the fictitious parents of the egg of the 1st.
@export var imperial_winner_egg_rarity: EggRarity

@export_group("Rivals")
## Rarity of the genome of a new Rival: the shop rarity.
@export var rival_rarity: EggRarity
## Training weeks of a new Rival, rolled in this range.
@export var entry_weeks_min: int = 20
@export var entry_weeks_max: int = 45
## Training weeks of each Rival in week 1 of each year.
@export var season_training_weeks: int = 10
## Seasons a Rival plays before it retires, rolled in this range.
@export var career_min: int = 4
@export var career_max: int = 6
## Seasons played with no player before year 1, to make the world of the new game.
@export var hidden_seasons: int = 20
## The age of a Rival in a fight: any age of the Jovem adulto gives the age factor 1.
@export var rival_age: int = 75
## A name of a Rival is this many syllables of the list.
@export var name_syllables: Array[String] = []
@export var name_syllables_min: int = 2
@export var name_syllables_max: int = 3


## The weeks of the year with a match, in order.
func match_weeks() -> Array[int]:
	var weeks: Array[int] = []
	for i in rounds.size() * legs:
		weeks.append(first_match_week + i * match_week_interval)
	return weeks


## The matches of a week of the year: [label index, label index] each (0 = C1). Empty with no match.
func pairs_of_week(week_of_year: int) -> Array[Array]:
	var pairs: Array[Array] = []
	var index := match_weeks().find(week_of_year)
	if index == -1:
		return pairs
	var labels := rounds[index % rounds.size()]
	for i in range(0, labels.size(), 2):
		pairs.append([labels[i] - 1, labels[i + 1] - 1])
	return pairs


func last_match_week() -> int:
	return match_weeks()[-1]
