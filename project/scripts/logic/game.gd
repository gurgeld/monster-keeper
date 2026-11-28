## One play session, version 3 (vault/Protótipo jogável.md). The game has no end.
## The UI only calls commands and reads the state.
class_name Game
extends RefCounted

var rules: GameRules
## Every roll gets its own seed from this one (vault/Aleatoriedade determinística.md).
var game_seed: int
var week := 1
var money: int
var slots: int
## The next fixed ID for a monster or an egg.
var next_entity_id := 1
## Eggs the player can buy. A bought egg leaves this list (vault/Economia.md).
var shop: Array[Egg] = []
## The week in which the shop changes its eggs.
var shop_refresh_week: int
## Stored eggs: no limit, no time limit, no slot (vault/Ovo.md).
var eggs: Array[Egg] = []


func _init(game_rules: GameRules, new_game_seed: int) -> void:
	rules = game_rules
	game_seed = new_game_seed
	money = rules.starting_money
	slots = rules.starting_slots
	_refresh_shop()


## The seed of one roll. Each roll makes its own RandomNumberGenerator with it,
## so one roll never changes another, and no generator goes in the save.
## kind is a fixed text, for example "hatch" or "shop".
static func event_seed(seed_of_game: int, roll_week: int, entity_id: int, kind: String) -> int:
	# MD5 does not change between engine versions, so old saves keep their results.
	# 15 hex digits = 60 bits, always a positive int.
	var text := "%d:%d:%d:%s" % [seed_of_game, roll_week, entity_id, kind]
	return text.md5_text().substr(0, 15).hex_to_int()


func new_entity_id() -> int:
	next_entity_id += 1
	return next_entity_id - 1


## Plays the whole week in the fixed order of vault/Treino semanal.md and returns the report.
func advance_week() -> Dictionary:
	var report := {"week": week}
	# 1. Decide each monster's action. 2. Run the actions. 3. Age. 4. Breeding.
	# 5. Incubation. (These steps come with monsters and eggs.)
	# 6. World:
	week += 1
	report["shop_refreshed"] = week >= shop_refresh_week
	if report["shop_refreshed"]:
		_refresh_shop()
	report["free_egg"] = _free_egg_is_due()
	if report["free_egg"]:
		_give_free_egg()
	# 7. Report (the save comes with the save store).
	return report


## Decisions the player can make now. None of them blocks the week (vault/Fluxo de telas.md).
## screen is the ID of the screen the button opens.
func pending() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	# Monsters come with the hatch, so "no monster" is always true for now.
	if eggs.is_empty():
		items.append({"text": "Compre um ovo na loja", "screen": "shop"})
	return items


## Buys the egg at this position in the shop. Returns "" on success, or the reason for the refusal.
func buy_egg(shop_index: int) -> String:
	if shop_index < 0 or shop_index >= shop.size():
		return "Este ovo não está mais na loja."
	var egg := shop[shop_index]
	if money < egg.price:
		return "Dinheiro insuficiente: o ovo custa %d e você tem %d." % [egg.price, money]
	money -= egg.price
	egg.id = new_entity_id()
	shop.remove_at(shop_index)
	eggs.append(egg)
	return ""


## Sells a stored egg for a share of its shop price. Returns "" on success, or the reason for the refusal.
func sell_egg(egg_id: int) -> String:
	var index := eggs.find_custom(func(egg: Egg) -> bool: return egg.id == egg_id)
	if index == -1:
		return "Este ovo não está guardado."
	# Monsters come with the hatch, so the last egg is always the last thing the player has.
	if eggs.size() == 1:
		return "Você não pode vender o último ovo quando não tem monstro."
	money += rules.egg_sale_price(eggs[index].price)
	eggs.remove_at(index)
	return ""


## Rolls an egg of a random breed with fictitious parents.
func _roll_egg(egg_seed: int, allele_min: float, allele_max: float) -> Egg:
	var rng := RandomNumberGenerator.new()
	rng.seed = egg_seed
	var breed := rules.breeds[rng.randi_range(0, rules.breeds.size() - 1)]
	var egg := Egg.from_random_parents(breed, rng, allele_min, allele_max, rules.aspects)
	egg.price = rules.egg_price(egg.expected_quality())
	return egg


## Replaces every egg in the shop. Each position has its own seed.
func _refresh_shop() -> void:
	shop.clear()
	for position in rules.shop_size:
		var egg_seed := event_seed(game_seed, week, position, "shop")
		shop.append(_roll_egg(egg_seed, rules.shop_allele_min, rules.shop_allele_max))
	shop_refresh_week = week + rules.shop_refresh_weeks


## No monster, no egg, and less money than the cheapest egg in the shop (vault/Economia.md).
## Monsters come with the hatch, so "no monster" is always true for now.
func _free_egg_is_due() -> bool:
	if not eggs.is_empty():
		return false
	for egg in shop:
		if money >= egg.price:
			return false
	return true


func _give_free_egg() -> void:
	var egg_id := new_entity_id()
	var egg := _roll_egg(event_seed(game_seed, week, egg_id, "free_egg"),
		rules.free_egg_allele_min, rules.free_egg_allele_max)
	egg.id = egg_id
	eggs.append(egg)


## A copy of the state with no design data. The seed is text, because JSON numbers
## are floats and lose digits of a 64-bit seed.
func to_dict() -> Dictionary:
	return {
		"game_seed": str(game_seed),
		"week": week,
		"money": money,
		"slots": slots,
		"next_entity_id": next_entity_id,
		"shop": shop.map(func(egg: Egg) -> Dictionary: return egg.to_dict()),
		"shop_refresh_week": shop_refresh_week,
		"eggs": eggs.map(func(egg: Egg) -> Dictionary: return egg.to_dict()),
	}


## Returns "" if from_dict can read data, or the reason it cannot.
## Keep it in step with to_dict and from_dict.
static func dict_error(data: Dictionary) -> String:
	if not (data.get("game_seed") is String and String(data["game_seed"]).is_valid_int()):
		return "A seed da partida não é um número em texto."
	for key: String in ["week", "money", "slots", "next_entity_id", "shop_refresh_week"]:
		if not _is_whole_number(data.get(key)):
			return "O campo \"%s\" não é um número inteiro." % key
	for key: String in ["shop", "eggs"]:
		if not data.get(key) is Array:
			return "O campo \"%s\" não é uma lista." % key
		for egg: Variant in data[key]:
			if not egg is Dictionary or not egg.get("father") is Dictionary or not egg.get("mother") is Dictionary:
				return "Um ovo em \"%s\" está incompleto." % key
	return ""


static func _is_whole_number(value: Variant) -> bool:
	return value is int or (value is float and value == floorf(value))


static func from_dict(data: Dictionary, game_rules: GameRules) -> Game:
	var game := Game.new(game_rules, String(data["game_seed"]).to_int())
	game.week = int(data["week"])
	game.money = int(data["money"])
	game.slots = int(data["slots"])
	game.next_entity_id = int(data["next_entity_id"])
	game.shop.assign(data["shop"].map(func(egg: Dictionary) -> Egg: return Egg.from_dict(egg, game_rules)))
	game.shop_refresh_week = int(data["shop_refresh_week"])
	game.eggs.assign(data["eggs"].map(func(egg: Dictionary) -> Egg: return Egg.from_dict(egg, game_rules)))
	return game
