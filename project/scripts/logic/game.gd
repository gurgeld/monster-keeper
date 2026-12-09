## One play session with dragons (spec #65). The game has no end.
## The UI only calls commands and reads the state.
## For now dragons only rest or conceive: training, tournaments and the Encantamento come back
## in later tickets.
class_name Game
extends RefCounted

var rules: GameRules
## Every roll gets its own seed from this one (vault/Aleatoriedade determinística.md).
var game_seed: int
var week := 1
var money: int
var slots: int
## The next fixed ID for a dragon or an egg.
var next_entity_id := 1
## Eggs the player can buy. A bought egg leaves this list (vault/llm/Economia.md).
var shop: Array[Egg] = []
## The week in which the shop changes its eggs.
var shop_refresh_week: int
## Stored eggs: no limit, no time limit, no slot (vault/llm/Ovo.md).
var eggs: Array[Egg] = []
## Eggs in incubation. Each one uses a slot until it hatches (vault/llm/Ovo.md).
var incubations: Array[Egg] = []
## Living dragons. Each one uses a slot.
var dragons: Array[Dragon] = []
## Conceptions marked for the week the player will pass: [father ID, mother ID] each.
## A mark ends when the week passes (vault/llm/Procriação.md).
var conceptions: Array[Array] = []
## Records of the dead dragons: {"id", "name", "stats", "wins", "titles"}. A sold dragon does not
## enter (vault/llm/Progressão.md, Venda). The memorial has no effect on the game.
var memorial: Array[Dictionary] = []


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


## Plays the whole week in the fixed order of vault/Treino semanal.md and returns the report:
## {"week", "births", "phase_changes", "last_weeks", "deaths" (each a list of dragon IDs), "ranch_eggs" (egg IDs),
## "shop_refreshed", "free_egg"}.
func advance_week() -> Dictionary:
	var report := {"week": week}
	# 1 and 2. Actions: a marked conception, else the dragon rests, and a rest changes nothing yet.
	_do_conceptions()
	# 3. Age:
	_advance_ages(report)
	# 4. Breeding:
	report["ranch_eggs"] = _advance_gestations()
	# 5. Incubation:
	report["births"] = _advance_incubations()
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


## Plays weeks until an alert, the limit of weeks, or a ranch with no dragon and no egg in
## incubation (vault/Fluxo de telas.md, Avançar até um aviso). It plays at least 1 week.
## Returns the reports of the weeks in one report: lists are joined, and "week" is the first week.
## It also has "last_week", "weeks", "alerts" (see week_alerts) and "stop": "alert", "limit" or "empty_ranch".
func advance_until_alert() -> Dictionary:
	var total := {}
	for i in rules.advance_until_alert_weeks:
		var report := advance_week()
		_add_to_report(total, report)
		total["last_week"] = report["week"]
		total["weeks"] = i + 1
		total["alerts"] = week_alerts(report)
		if not total["alerts"].is_empty():
			total["stop"] = "alert"
			return total
		if dragons.is_empty() and incubations.is_empty():
			total["stop"] = "empty_ranch"
			return total
	total["stop"] = "limit"
	return total


static func _add_to_report(total: Dictionary, report: Dictionary) -> void:
	for key: String in report:
		if not total.has(key):
			total[key] = report[key].duplicate() if report[key] is Array else report[key]
		elif report[key] is Array:
			total[key].append_array(report[key])
		elif report[key] is bool:
			total[key] = total[key] or report[key]


## The alerts after a week. Each alert: {"kind", "text"}. Computed now, never saved.
func week_alerts(report: Dictionary) -> Array[Dictionary]:
	var alerts: Array[Dictionary] = []
	for dragon_id: int in report["births"]:
		alerts.append({"kind": "hatch", "text": "Um ovo chocou: %s." % dragon_of(dragon_id).name})
	for dragon_id: int in report["phase_changes"]:
		var dragon := dragon_of(dragon_id)
		alerts.append({"kind": "phase", "text": "%s entrou na fase %s." % [dragon.name,
			rules.phase_names[rules.phase_of(dragon.age)]]})
	for dragon_id: int in report["last_weeks"]:
		alerts.append({"kind": "last_weeks", "text": "Faltam %d semanas de vida para %s." % [rules.last_weeks_alert,
			dragon_of(dragon_id).name]})
	for i in report["ranch_eggs"].size():
		alerts.append({"kind": "ranch_egg", "text": "Um ovo do rancho foi para os ovos guardados."})
	for dragon_id: int in report["deaths"]:
		alerts.append({"kind": "death", "text": "%s morreu." % memorial_of(dragon_id)["name"]})
	return alerts


## Decisions the player can make now. None of them blocks the week (vault/Fluxo de telas.md).
## Each item: "text", "button" (the text of the button), "screen" (the ID of the screen the button
## opens) and "highlight" (an item that matters more). Computed now, never saved.
func pending() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if eggs.is_empty() and dragons.is_empty() and incubations.is_empty():
		items.append({"text": "Compre um ovo na loja", "button": "Loja", "screen": "shop", "highlight": false})
	if not eggs.is_empty() and free_slots() > 0:
		items.append({"text": "Ovo guardado e vaga livre", "button": "Incubar", "screen": "eggs", "highlight": false})
	if _has_ready_pair():
		items.append({"text": "Par pronto para procriar", "button": "Procriação", "screen": "breeding", "highlight": false})
	return items


func _has_ready_pair() -> bool:
	for father in dragons:
		for mother in dragons:
			if breeding_block(father.id, mother.id) == "":
				return true
	return false


## Buys the egg at this position in the shop. The egg gets its ID and its genome now.
## Returns "" on success, or the reason for the refusal.
func buy_egg(shop_index: int) -> String:
	if shop_index < 0 or shop_index >= shop.size():
		return "Este ovo não está mais na loja."
	var egg := shop[shop_index]
	if money < egg.price:
		return "Dinheiro insuficiente: o ovo custa %d e você tem %d." % [egg.price, money]
	money -= egg.price
	egg.id = new_entity_id()
	egg.conceive()
	shop.remove_at(shop_index)
	eggs.append(egg)
	return ""


## Sells a stored egg for a share of its shop price. Returns "" on success, or the reason for the refusal.
func sell_egg(egg_id: int) -> String:
	if incubations.any(func(egg: Egg) -> bool: return egg.id == egg_id):
		return "Você não pode vender um ovo em incubação."
	var index := eggs.find_custom(func(egg: Egg) -> bool: return egg.id == egg_id)
	if index == -1:
		return "Este ovo não está guardado."
	if eggs.size() == 1 and dragons.is_empty() and incubations.is_empty():
		return "Você não pode vender o último ovo quando não tem dragão."
	money += rules.egg_sale_price(eggs[index].price)
	eggs.remove_at(index)
	return ""


## The price of the next slot, or -1 when the ranch has the maximum number of slots.
func next_slot_price() -> int:
	var index := slots - rules.starting_slots
	return rules.slot_prices[index] if index < rules.slot_prices.size() else -1


## Buys 1 slot. It does not use an action or a week (vault/llm/Progressão.md, Rancho).
## Returns "" on success, or the reason for the refusal.
func buy_slot() -> String:
	var price := next_slot_price()
	if price == -1:
		return "O rancho já tem o máximo de %d vagas." % slots
	if money < price:
		return "Dinheiro insuficiente: a vaga custa %d e você tem %d." % [price, money]
	money -= price
	slots += 1
	return ""


## The sale price depends only on the level, and the Velhice halves it (vault/llm/Economia.md, Venda).
func dragon_sale_price(dragon: Dragon) -> int:
	var price := rules.tournament_levels[dragon.level].dragon_sale_price
	if rules.phase_of(dragon.age) == rules.phase_last_weeks.size():
		price = roundi(price * rules.old_dragon_sale_share)
	return price


## Sells a living dragon for the price of its level. The dragon leaves the ranch
## (vault/llm/Progressão.md, Venda). Returns "" on success, or the reason for the refusal.
func sell_dragon(dragon_id: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	# The free egg must not become a source of money (vault/llm/Progressão.md, Venda).
	if dragons.size() == 1 and eggs.is_empty() and incubations.is_empty():
		return "Você não pode vender o último dragão quando não tem ovo."
	money += dragon_sale_price(dragon)
	# The mark ends, and the egg of a pregnant mother is lost (vault/llm/Procriação.md).
	conceptions.erase(conception_of(dragon_id))
	dragons.erase(dragon)
	return ""


## The warning of the sale confirmation, or "" with no warning.
func sale_warning(dragon_id: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null or dragon.gestation_week == 0:
		return ""
	return "%s está grávida: o ovo se perde com a venda." % dragon.name


func free_slots() -> int:
	return slots - dragons.size() - incubations.size()


## Starts the incubation of a stored egg: a wait with no controls (vault/llm/Ovo.md).
## Returns "" on success, or the reason for the refusal.
func start_incubation(egg_id: int) -> String:
	var index := eggs.find_custom(func(egg: Egg) -> bool: return egg.id == egg_id)
	if index == -1:
		return "Este ovo não está guardado."
	if free_slots() <= 0:
		return "Sem vaga livre: o ovo em incubação usa 1 vaga."
	var egg := eggs[index]
	egg.weeks_left = rules.incubation_weeks
	eggs.remove_at(index)
	incubations.append(egg)
	return ""


## Gives a new name to a dragon. Returns "" on success, or the reason for the refusal.
func rename(dragon_id: int, new_name: String) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	if new_name.strip_edges() == "":
		return "O nome não pode ficar vazio."
	dragon.name = new_name.strip_edges()
	return ""


## Returns "" if this pair can conceive in this week, or the reason it cannot
## (vault/llm/Procriação.md, Par and Idade). Relatives can breed.
func breeding_block(father_id: int, mother_id: int) -> String:
	var father := dragon_of(father_id)
	var mother := dragon_of(mother_id)
	if father == null or mother == null:
		return "Os 2 pais precisam estar vivos no rancho."
	if father.sex != Dragon.Sex.MALE or mother.sex != Dragon.Sex.FEMALE:
		return "O par precisa de 1 macho (o pai) e 1 fêmea (a mãe)."
	for parent: Dragon in [father, mother]:
		if parent.age < rules.breeding_min_age:
			return "%s tem %d semanas de vida; o mínimo é %d." % [parent.name, parent.age, rules.breeding_min_age]
	for parent: Dragon in [father, mother]:
		if not conception_of(parent.id).is_empty():
			return "%s já tem uma concepção marcada nesta semana." % parent.name
		# Hook for the tournament (#73): a dragon with an entry in this week cannot conceive.
	if mother.age + 1 > rules.mother_last_conception_week:
		return "%s passou da semana %d de vida, a última concepção da mãe." % [mother.name,
			rules.mother_last_conception_week]
	if mother.gestation_week > 0:
		return "%s está grávida (semana %d de %d)." % [mother.name, mother.gestation_week, rules.gestation_weeks]
	if mother.recovery_weeks > 0:
		return "%s está em recuperação: faltam %d semana(s)." % [mother.name, mother.recovery_weeks]
	return ""


## Marks a conception of this pair for the week the player will pass. It uses the action of the
## week of the 2 parents and costs nothing. Returns "" on success, or the reason for the refusal.
func conceive(father_id: int, mother_id: int) -> String:
	var block := breeding_block(father_id, mother_id)
	if block != "":
		return block
	conceptions.append([father_id, mother_id])
	return ""


## The marked conception [father ID, mother ID] of this dragon in this week, or [].
func conception_of(dragon_id: int) -> Array:
	for pair: Array in conceptions:
		if pair.has(dragon_id):
			return pair
	return []


func dragon_of(dragon_id: int) -> Dragon:
	for dragon in dragons:
		if dragon.id == dragon_id:
			return dragon
	return null


## Each dragon gets 1 week older. In week 300 of life the dragon dies: it goes to the memorial
## and leaves the ranch (vault/llm/Vida do dragão.md). Puts in the report the dragons that
## change phase, that have rules.last_weeks_alert weeks left, and that die.
func _advance_ages(report: Dictionary) -> void:
	var phase_changes: Array[int] = []
	var last_weeks: Array[int] = []
	var deaths: Array[int] = []
	for dragon: Dragon in dragons.duplicate():
		dragon.age += 1
		if rules.phase_of(dragon.age) != rules.phase_of(dragon.age - 1):
			phase_changes.append(dragon.id)
		if dragon.age == rules.life_weeks - rules.last_weeks_alert:
			last_weeks.append(dragon.id)
		if dragon.age < rules.life_weeks:
			continue
		memorial.append({"id": dragon.id, "name": dragon.name, "stats": dragon.stats.duplicate(),
			"wins": dragon.wins, "titles": dragon.titles})
		dragons.erase(dragon)
		deaths.append(dragon.id)
	report["phase_changes"] = phase_changes
	report["last_weeks"] = last_weeks
	report["deaths"] = deaths


## Each marked conception fixes the egg: its seed, its sex and copies of the parent genomes.
## The marks end with the week.
func _do_conceptions() -> void:
	for pair: Array in conceptions:
		var mother := dragon_of(pair[1])
		var egg := Egg.from_ranch_parents(dragon_of(pair[0]).genome, mother.genome,
			event_seed(game_seed, week, mother.id, "conception"))
		egg.id = new_entity_id()
		egg.price = rules.egg_price(egg.mean_parent_power())
		mother.pregnancy = egg
		mother.gestation_week = 1
	conceptions.clear()


## Moves each gestation and recovery 1 week. In the last week of the gestation, the egg goes to
## the stored eggs and the recovery starts. Returns the IDs of the new eggs.
func _advance_gestations() -> Array[int]:
	var new_eggs: Array[int] = []
	for mother in dragons:
		if mother.recovery_weeks > 0:
			mother.recovery_weeks -= 1
		if mother.gestation_week == 0:
			continue
		if mother.gestation_week < rules.gestation_weeks:
			mother.gestation_week += 1
			continue
		eggs.append(mother.pregnancy)
		new_eggs.append(mother.pregnancy.id)
		mother.pregnancy = null
		mother.gestation_week = 0
		mother.recovery_weeks = rules.recovery_weeks
	return new_eggs


## The memorial record of a dead dragon, or {} if there is none.
func memorial_of(dragon_id: int) -> Dictionary:
	for record in memorial:
		if record["id"] == dragon_id:
			return record
	return {}


## Moves each incubation 1 week. After the last week, the egg hatches and the dragon keeps
## its ID and its slot. Returns the IDs of the new dragons.
func _advance_incubations() -> Array[int]:
	var births: Array[int] = []
	for egg: Egg in incubations.duplicate():
		egg.weeks_left -= 1
		if egg.weeks_left > 0:
			continue
		incubations.erase(egg)
		dragons.append(egg.hatch(rules.initial_stat_min, rules.initial_stat_max, rules.dragon_names))
		births.append(egg.id)
	return births


## An egg of 2 fictitious parents with a price from their power.
func _roll_egg(rarity: EggRarity, egg_seed: int, origin: String) -> Egg:
	var egg := Egg.from_fictitious_parents(rarity, egg_seed, origin)
	egg.price = rules.egg_price(egg.mean_parent_power())
	return egg


## Replaces every egg in the shop. Each position has its own seed.
func _refresh_shop() -> void:
	shop.clear()
	for position in rules.shop_size:
		shop.append(_roll_egg(rules.shop_rarity, event_seed(game_seed, week, position, "shop"), "shop"))
	shop_refresh_week = week + rules.shop_refresh_weeks


## No dragon, no egg, and less money than the cheapest egg in the shop (vault/llm/Economia.md).
## An egg in incubation counts as an egg. An empty shop uses the lowest price an egg can have.
func _free_egg_is_due() -> bool:
	if not eggs.is_empty() or not dragons.is_empty() or not incubations.is_empty():
		return false
	var cheapest := rules.egg_min_price
	if not shop.is_empty():
		cheapest = shop.map(func(egg: Egg) -> int: return egg.price).min()
	return money < cheapest


func _give_free_egg() -> void:
	var egg_id := new_entity_id()
	var egg := _roll_egg(rules.free_egg_rarity, event_seed(game_seed, week, egg_id, "free_egg"), "free")
	egg.id = egg_id
	egg.conceive()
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
		"incubations": incubations.map(func(egg: Egg) -> Dictionary: return egg.to_dict()),
		"dragons": dragons.map(func(dragon: Dragon) -> Dictionary: return dragon.to_dict()),
		"memorial": memorial.duplicate(true),
		"conceptions": conceptions.duplicate(true),
	}


## Returns "" if from_dict can read data, or the reason it cannot.
## Keep it in step with to_dict and from_dict.
static func dict_error(data: Dictionary) -> String:
	if not _is_number_text(data.get("game_seed")):
		return "A seed da partida não é um número em texto."
	for key: String in ["week", "money", "slots", "next_entity_id", "shop_refresh_week"]:
		if not _is_whole_number(data.get(key)):
			return "O campo \"%s\" não é um número inteiro." % key
	for key: String in ["shop", "eggs", "incubations"]:
		if not data.get(key) is Array:
			return "O campo \"%s\" não é uma lista." % key
		if not data[key].all(_is_egg):
			return "Um ovo em \"%s\" está incompleto." % key
	if not _is_list_of(data.get("dragons"), _is_dragon):
		return "O campo \"dragons\" não é uma lista de dragões completos."
	# A save from before the memorial has no "memorial": it reads as an empty memorial.
	if not _is_list_of(data.get("memorial", []), _is_memorial_record):
		return "O campo \"memorial\" não é uma lista de registros completos."
	# A save from before the breeding has no "conceptions".
	if not _is_list_of(data.get("conceptions", []), _is_conception):
		return "O campo \"conceptions\" não é uma lista de pares."
	return ""


static func _is_conception(pair: Variant) -> bool:
	return _is_list_of(pair, _is_whole_number) and pair.size() == 2


static func _is_memorial_record(record: Variant) -> bool:
	return _has_whole_numbers(record, ["id", "wins", "titles"]) and record.get("name") is String \
		and _is_list_of(record.get("stats"), _is_whole_number) and record["stats"].size() == TrainingRules.Stat.size()


static func _is_egg(egg: Variant) -> bool:
	if not (_has_whole_numbers(egg, ["id", "sex", "price", "weeks_left"]) and _is_number_text(egg.get("seed"))
			and egg.get("origin") is String):
		return false
	return Genome.is_valid_text(egg.get("father")) and Genome.is_valid_text(egg.get("mother")) \
		and (egg.get("genome") == null or Genome.is_valid_text(egg.get("genome")))


static func _is_dragon(dragon: Variant) -> bool:
	if not (_has_whole_numbers(dragon, ["id", "sex", "age", "level", "wins", "titles"]) and dragon.get("name") is String
			and Genome.is_valid_text(dragon.get("genome"))):
		return false
	if not (_is_list_of(dragon.get("stats"), _is_whole_number) and dragon["stats"].size() == TrainingRules.Stat.size()):
		return false
	if not (_is_whole_number(dragon.get("gestation_week", 0)) and _is_whole_number(dragon.get("recovery_weeks", 0))):
		return false
	if dragon.get("pregnancy") != null and not _is_egg(dragon["pregnancy"]):
		return false
	var routine: Variant = dragon.get("routine")
	return routine is Dictionary and routine.get("steps") is Array and not routine["steps"].is_empty() \
		and routine.get("rules") is Array and _is_whole_number(routine.get("next_step"))


## Returns "" if the Week screen can show this report, or the reason it cannot. {} is a valid
## report: no week passed yet. Keep it in step with advance_week and advance_until_alert.
static func report_error(report: Dictionary) -> String:
	if report.is_empty():
		return ""
	if not (_is_whole_number(report.get("week")) and report.get("shop_refreshed") is bool
			and report.get("free_egg") is bool):
		return "O relatório não tem a semana, a troca da loja ou o ovo grátis."
	if not _is_list_of(report.get("births"), _is_whole_number):
		return "O relatório não tem a lista de nascimentos."
	# A report from before the end of life or the breeding has none of these lists.
	for key: String in ["phase_changes", "last_weeks", "deaths", "ranch_eggs"]:
		if not _is_list_of(report.get(key, []), _is_whole_number):
			return "O campo \"%s\" do relatório não é uma lista de dragões." % key
	if report.has("last_week") and not _is_whole_number(report["last_week"]):
		return "O relatório não tem a última semana."
	if report.has("stop") and not (report["stop"] is String and _is_whole_number(report.get("weeks"))
			and _is_list_of(report.get("alerts"), _is_alert)):
		return "O relatório não tem os avisos completos."
	return ""


static func _is_alert(alert: Variant) -> bool:
	return alert is Dictionary and alert.get("text") is String


static func _is_list_of(list: Variant, is_item: Callable) -> bool:
	return list is Array and list.all(is_item)


static func _has_whole_numbers(dict: Variant, keys: Array[String]) -> bool:
	return dict is Dictionary and keys.all(func(key: String) -> bool: return _is_whole_number(dict.get(key)))


static func _is_whole_number(value: Variant) -> bool:
	return value is int or (value is float and value == floorf(value))


static func _is_number_text(value: Variant) -> bool:
	return value is String and String(value).is_valid_int()


static func from_dict(data: Dictionary, game_rules: GameRules) -> Game:
	var game := Game.new(game_rules, String(data["game_seed"]).to_int())
	game.week = int(data["week"])
	game.money = int(data["money"])
	game.slots = int(data["slots"])
	game.next_entity_id = int(data["next_entity_id"])
	game.shop.assign(data["shop"].map(Egg.from_dict))
	game.shop_refresh_week = int(data["shop_refresh_week"])
	game.eggs.assign(data["eggs"].map(Egg.from_dict))
	game.incubations.assign(data["incubations"].map(Egg.from_dict))
	game.dragons.assign(data["dragons"].map(Dragon.from_dict))
	for record: Dictionary in data.get("memorial", []):
		game.memorial.append({"id": int(record["id"]), "name": record["name"],
			"stats": record["stats"].map(func(value: Variant) -> int: return int(value)),
			"wins": int(record["wins"]), "titles": int(record["titles"])})
	for pair: Array in data.get("conceptions", []):
		game.conceptions.append([int(pair[0]), int(pair[1])])
	return game
