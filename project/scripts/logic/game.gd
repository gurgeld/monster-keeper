## One play session, version 3 (vault/Protótipo jogável.md). The game has no end.
## The UI only calls commands and reads the state.
class_name Game
extends RefCounted

## Weeks in the grid of the monster sheet (vault/Fluxo de telas.md, Ficha do monstro).
const GRID_WEEKS := 12
## The action of a monster with an entry this week (Routine.REST and Monster.Stat are the others).
const TOURNAMENT := -2
## The action of the 2 parents in the week of a marked conception.
const CONCEPTION := -3
## The 6 fights of a tournament: everyone against everyone. Fighter 0 is the monster of the player.
const ROUND_ROBIN: Array[Array] = [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]

var rules: GameRules
## Every roll gets its own seed from this one (vault/Aleatoriedade determinística.md).
var game_seed: int
var week := 1
var money: int
var slots: int
## The next fixed ID for a monster or an egg.
var next_entity_id := 1
## Eggs the player can buy. A bought egg leaves this list (vault/llm/Economia.md).
var shop: Array[Egg] = []
## The week in which the shop changes its eggs.
var shop_refresh_week: int
## Stored eggs: no limit, no time limit, no slot (vault/llm/Ovo.md).
var eggs: Array[Egg] = []
## Eggs in incubation. Each one uses a slot until it hatches (vault/llm/Ovo.md).
var incubations: Array[Incubation] = []
## Living monsters. Each one uses a slot.
var monsters: Array[Monster] = []
## Word notebook: normalized word -> number of uses (vault/llm/Palavra.md, vault/llm/Save.md).
var notebook: Dictionary[String, int] = {}
## The next tournament editions, in order of week and level. Only the weeks the Calendar shows
## (vault/llm/Save.md). Each edition: {"week", "level", "breed": predominant breed ID, "third_breed"}.
var calendar: Array[Dictionary] = []
## Tournament entries: {"week", "level", "monster": ID, "strategy": Battle.Strategy, "fee": money paid}.
## 1 monster per edition, and 1 edition per monster per week (vault/llm/Batalha.md, Inscrição).
var entries: Array[Dictionary] = []
## Records of the dead monsters, oldest first: {"id", "name", "breed" (ID), "stats", "wins",
## "titles"}. A record has no effect on the game (vault/Treino semanal.md, Tempo de vida).
var memorial: Array[Dictionary] = []
## Conceptions marked for the week to play: {"mother": ID, "father": ID}. The week runs them,
## then the list is empty (vault/llm/Procriação.md).
var conceptions: Array[Dictionary] = []


func _init(game_rules: GameRules, new_game_seed: int) -> void:
	rules = game_rules
	game_seed = new_game_seed
	money = rules.starting_money
	slots = rules.starting_slots
	_refresh_shop()
	_refresh_calendar()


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
	# 1. Decide each monster's action, with the values of the start of the week.
	# A tournament entry comes first, then a marked conception, then the routine.
	# The list does not move in a tournament or conception week.
	var decided: Array[int] = []
	for monster in monsters:
		if _entry_this_week(monster.id):
			decided.append(TOURNAMENT)
		elif not _conception_of(monster.id).is_empty():
			decided.append(CONCEPTION)
		else:
			decided.append(monster.routine.take_action(monster.fatigue, monster.stress))
	# 2. Run the actions, then the conceptions and the tournaments of the week.
	report["actions"] = _run_actions(decided)
	report["conceptions"] = _run_conceptions()
	report["tournaments"] = _run_tournaments()
	# 3. Age:
	_advance_ages(report)
	# 4. Breeding:
	_advance_breeding(report)
	# 5. Incubation:
	report["births"] = _advance_incubations()
	# 6. World:
	week += 1
	_refresh_calendar()
	report["shop_refreshed"] = week >= shop_refresh_week
	if report["shop_refreshed"]:
		_refresh_shop()
	report["free_egg"] = _free_egg_is_due()
	if report["free_egg"]:
		_give_free_egg()
	# 7. Report (the save comes with the save store).
	return report


## Plays weeks until an alert of the fixed list, the limit of weeks, or a ranch with no monster and
## no egg in incubation (vault/Fluxo de telas.md, Avançar até um aviso). It plays at least 1 week.
## Returns the reports of the weeks in one report: lists are joined, and "week" is the first week.
## It also has "last_week", "weeks", "alerts" (see week_alerts) and "stop": "alert", "limit" or "empty_ranch".
func advance_until_alert() -> Dictionary:
	var total := {}
	for i in rules.advance_until_alert_weeks:
		var start := {}
		for monster in monsters:
			start[monster.id] = [monster.fatigue, monster.stress]
		var report := advance_week()
		_add_to_report(total, report)
		total["last_week"] = report["week"]
		total["weeks"] = i + 1
		total["alerts"] = week_alerts(report, start)
		if not total["alerts"].is_empty():
			total["stop"] = "alert"
			return total
		if monsters.is_empty() and incubations.is_empty():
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


## The alerts of the fixed list after a week (vault/Fluxo de telas.md, Avançar até um aviso).
## start has the [fatigue, stress] of each monster ID at the start of the week: the fatigue and
## stress alerts come only in the week the value gets to the limit. Each alert: {"kind", "text"}.
## Computed now, never saved.
func week_alerts(report: Dictionary, start: Dictionary) -> Array[Dictionary]:
	var alerts: Array[Dictionary] = []
	for monster_id: int in report["births"]:
		alerts.append({"kind": "hatch", "text": "Um ovo chocou: %s." % monster_of(monster_id).name})
	for egg_id: int in report["gestation_eggs"]:
		alerts.append({"kind": "gestation_egg", "text": "Um ovo saiu da gestação (ovo %d)." % egg_id})
	for result: Dictionary in report["tournaments"]:
		var level_name := rules.tournament_levels[result["level"]].name
		alerts.append({"kind": "tournament_result", "text": "Resultado do torneio %s: %dº lugar." % [level_name, result["place"] + 1]})
		if result["level_up"]:
			alerts.append({"kind": "level_up", "text": "Um monstro subiu de nível no %s." % level_name})
	for change: Dictionary in report["phase_changes"]:
		alerts.append({"kind": "phase_change", "text": "%s mudou de fase de idade." % monster_of(change["monster"]).name})
	for monster_id: int in report["life_warnings"]:
		alerts.append({"kind": "life_warning",
			"text": "%s tem só %d semanas de vida." % [monster_of(monster_id).name, rules.life_warning_weeks]})
	for record: Dictionary in report["deaths"]:
		alerts.append({"kind": "death", "text": "%s morreu." % record["name"]})
	for monster in monsters:
		var before: Array = start.get(monster.id, [0, 0])
		if monster.fatigue >= rules.alert_fatigue and before[0] < rules.alert_fatigue:
			alerts.append({"kind": "fatigue", "text": "%s tem fadiga %d." % [monster.name, monster.fatigue]})
		if monster.stress >= rules.alert_stress and before[1] < rules.alert_stress:
			alerts.append({"kind": "stress", "text": "%s tem estresse %d." % [monster.name, monster.stress]})
		for edition in _open_editions_of(monster, week + 1, week + 1):
			alerts.append({"kind": "tournament_next_week", "text": "%s na próxima semana sem inscrição de %s." % [
				rules.tournament_levels[edition["level"]].name, monster.name]})
	if not incubations.is_empty():
		alerts.append({"kind": "incubation_week", "text": "Semana de incubação: você pode ajustar."})
	return alerts


## Decisions the player can make now. None of them blocks the week (vault/Fluxo de telas.md).
## Each item: "text", "button" (the text of the button), "screen" (the ID of the screen the button
## opens) and "highlight" (an item that matters more). A routine item also has "monster" (ID).
## Computed now, never saved.
func pending() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if eggs.is_empty() and monsters.is_empty() and incubations.is_empty():
		items.append(_pending_item("Compre um ovo na loja", "Loja", "shop"))
	if not eggs.is_empty() and free_slots() > 0:
		items.append(_pending_item("Ovo guardado e vaga livre", "Incubar", "eggs"))
	for incubation in incubations:
		if incubation.adjusted:
			continue
		# The last week decides the aspect, so its item is highlighted.
		var last_week := incubation.weeks_done == rules.incubation_weeks - 1
		var text := "Incubação sem ajuste nesta semana"
		if last_week:
			text = "Última semana de incubação: este ajuste decide o aspecto"
		items.append(_pending_item(text, "Ajustar", "incubation", last_week))
	for monster in monsters:
		var routine := monster.routine
		if routine.rules.is_empty() and routine.steps.all(func(step: int) -> bool: return step == Routine.REST):
			items.append(_pending_item("%s só descansa" % monster.name, "Rotina", "sheet", false, {"monster": monster.id}))
		if monster.fatigue >= rules.pending_fatigue and not routine.rules.any(func(rule: Dictionary) -> bool:
				return rule["attribute"] == Routine.Attribute.FATIGUE):
			items.append(_pending_item("%s tem fadiga %d e nenhuma regra de fadiga" % [monster.name, monster.fatigue],
				"Rotina", "sheet", false, {"monster": monster.id}))
		for edition in _open_editions_of(monster, week, week + 1):
			items.append(_pending_item("%s na semana %d sem inscrição de %s" % [
				rules.tournament_levels[edition["level"]].name, edition["week"], monster.name], "Inscrever", "entry",
				false, {"monster": monster.id, "week": edition["week"], "level": edition["level"]}))
	# A marked pair is a decision already made.
	var ready := breeding_pairs().filter(func(pair: Dictionary) -> bool: return pair["blocked"] == "" and not pair["marked"])
	if not ready.is_empty():
		items.append(_pending_item("Par pronto para procriar" if ready.size() == 1
			else "%d pares prontos para procriar" % ready.size(), "Procriação", "breeding"))
	return items


## The editions from first_week to last_week at the level of the monster that have no entry,
## in weeks with no entry of the monster.
func _open_editions_of(monster: Monster, first_week: int, last_week: int) -> Array[Dictionary]:
	var open: Array[Dictionary] = []
	for edition in calendar:
		if edition["week"] < first_week or edition["week"] > last_week or edition["level"] != monster.level:
			continue
		if entry_of(edition["week"], edition["level"]).is_empty() and not entries.any(
				func(entry: Dictionary) -> bool: return entry["week"] == edition["week"] and entry["monster"] == monster.id):
			open.append(edition)
	return open


func _pending_item(text: String, button: String, screen: String, highlight := false, extra := {}) -> Dictionary:
	var item := {"text": text, "button": button, "screen": screen, "highlight": highlight}
	item.merge(extra)
	return item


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
	if incubations.any(func(incubation: Incubation) -> bool: return incubation.egg.id == egg_id):
		return "Você não pode vender um ovo em incubação."
	var index := eggs.find_custom(func(egg: Egg) -> bool: return egg.id == egg_id)
	if index == -1:
		return "Este ovo não está guardado."
	if eggs.size() == 1 and monsters.is_empty() and incubations.is_empty():
		return "Você não pode vender o último ovo quando não tem monstro."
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


## The sale price depends only on the level, and the old phase halves it (vault/llm/Economia.md, Venda).
func monster_sale_price(monster: Monster) -> int:
	var price := rules.tournament_levels[monster.level].monster_sale_price
	if rules.phase_of(monster.age) == rules.phase_last_weeks.size():
		price = roundi(price * rules.old_monster_sale_share)
	return price


## Sells a living monster for the price of its level. The monster leaves the ranch and does not go
## to the memorial; its entries are cancelled and the fees go back (vault/llm/Progressão.md, Venda).
## Returns "" on success, or the reason for the refusal.
func sell_monster(monster_id: int) -> String:
	var monster := monster_of(monster_id)
	if monster == null:
		return "Este monstro não está no rancho."
	# The free egg must not become a source of money (vault/llm/Progressão.md, Venda).
	if monsters.size() == 1 and eggs.is_empty() and incubations.is_empty():
		return "Você não pode vender o último monstro quando não tem ovo."
	money += monster_sale_price(monster)
	monsters.erase(monster)
	cancel_entries_of(monster_id)
	# A marked conception needs both parents. An egg already conceived keeps its copy of the
	# father; the egg of a sold mother is lost with her (vault/llm/Procriação.md).
	conceptions.erase(_conception_of(monster_id))
	return ""


## A warning the sale screen shows before the player confirms, or "".
func sale_warning(monster_id: int) -> String:
	var monster := monster_of(monster_id)
	if monster != null and monster.gestation_left > 0:
		return "%s está grávida: o ovo se perde com a venda." % monster.name
	return ""


func free_slots() -> int:
	return slots - monsters.size() - incubations.size()


## Starts the incubation of a stored egg and casts the word on it.
## Returns "" on success, or the reason for the refusal.
func start_incubation(egg_id: int, word: String) -> String:
	var index := eggs.find_custom(func(egg: Egg) -> bool: return egg.id == egg_id)
	if index == -1:
		return "Este ovo não está guardado."
	if free_slots() <= 0:
		return "Sem vaga livre: o ovo em incubação usa 1 vaga."
	if not WordEffect.is_valid(word):
		return WordEffect.refusal_text()
	var incubation := Incubation.new()
	incubation.egg = eggs[index]
	incubation.word = WordEffect.normalize(word)
	incubation.temperature = rules.incubation_start_temperature
	incubation.humidity = rules.incubation_start_humidity
	# Each use multiplies the strength for the next eggs by the wear (vault/llm/Palavra.md, Desgaste).
	var uses: int = notebook.get(incubation.word, 0)
	incubation.word_strength = pow(rules.word_wear, uses)
	notebook[incubation.word] = uses + 1
	# The egg seed rolls the first music (vault/llm/Personalidade.md, Tempo e ajustes).
	var rng := RandomNumberGenerator.new()
	rng.seed = event_seed(game_seed, 0, egg_id, "incubation_music")
	incubation.music = rng.randi_range(0, rules.incubation_music_count() - 1)
	eggs.remove_at(index)
	incubations.append(incubation)
	return ""


## The effect of a word in the notebook, with its current strength: wear ^ (uses).
## Returns null for a word out of the notebook (its effect is not known).
func notebook_effect(word: String) -> WordEffect:
	var normalized := WordEffect.normalize(word)
	if not notebook.has(normalized):
		return null
	var effect := WordEffect.from_word(normalized, game_seed)
	effect.strength = pow(rules.word_wear, notebook[normalized])
	return effect


## Returns "" if the player can study this word now, or the reason for the refusal.
func study_refusal(word: String) -> String:
	if not WordEffect.is_valid(word):
		return WordEffect.refusal_text()
	if notebook.has(WordEffect.normalize(word)):
		return "Esta palavra já está no caderno."
	if money < rules.word_study_price:
		return "Dinheiro insuficiente: o estudo custa %d e você tem %d." % [rules.word_study_price, money]
	return ""


## Pays to learn the effect of a word. The study is not a use, and the week does not pass
## (vault/llm/Palavra.md, Estudo de palavras). Returns "" on success, or the reason for the refusal.
func study_word(word: String) -> String:
	var refusal := study_refusal(word)
	if refusal != "":
		return refusal
	money -= rules.word_study_price
	notebook[WordEffect.normalize(word)] = 0
	return ""


## Makes the 1 adjustment of the week. music goes from 0 to 3; temperature and humidity
## from 0 to 4. Returns "" on success, or the reason for the refusal.
func adjust_incubation(egg_id: int, music: int, temperature: int, humidity: int) -> String:
	var incubation := _incubation_of(egg_id)
	if incubation == null:
		return "Este ovo não está em incubação."
	if incubation.adjusted:
		return "Você já fez o ajuste desta semana."
	if music < 0 or music >= rules.incubation_music_count() \
			or temperature < 0 or temperature >= rules.incubation_grid_size \
			or humidity < 0 or humidity >= rules.incubation_grid_size:
		return "Valor fora da escala."
	incubation.music = music
	incubation.temperature = temperature
	incubation.humidity = humidity
	incubation.adjusted = true
	return ""


## Gives a new name to a monster. Returns "" on success, or the reason for the refusal.
func rename(monster_id: int, new_name: String) -> String:
	var index := monsters.find_custom(func(monster: Monster) -> bool: return monster.id == monster_id)
	if index == -1:
		return "Este monstro não está no rancho."
	if new_name.strip_edges() == "":
		return "O nome não pode ficar vazio."
	monsters[index].name = new_name.strip_edges()
	return ""


## Replaces the routine of a monster. steps are Monster.Stat values or Routine.REST; each rule is
## {"attribute": Routine.Attribute, "threshold": int, "action": int}. A new list starts again at
## step 1. Returns "" on success, or the reason for the refusal.
func set_routine(monster_id: int, steps: Array[int], routine_rules: Array[Dictionary]) -> String:
	var monster := monster_of(monster_id)
	if monster == null:
		return "Este monstro não está no rancho."
	var error := Routine.error(steps, routine_rules, rules.routine_max_steps, rules.routine_max_rules)
	if error != "":
		return error
	var routine := monster.routine
	if routine.steps != steps:
		routine.steps = steps.duplicate()
		routine.next_step = 0
	routine.rules = routine_rules.duplicate(true)
	return ""


## The edition of this week and level, or {} when the calendar does not have it.
func edition_of(edition_week: int, level: int) -> Dictionary:
	for edition in calendar:
		if edition["week"] == edition_week and edition["level"] == level:
			return edition
	return {}


## The entry of this edition, or {} when no monster is in it.
func entry_of(edition_week: int, level: int) -> Dictionary:
	for entry in entries:
		if entry["week"] == edition_week and entry["level"] == level:
			return entry
	return {}


## The stats of an opponent: the breed base plus its rates × the training weeks, with the training
## divided equally (vault/llm/Batalha.md, Oponentes). No alleles and no word.
func opponent_stats(breed: Breed, training_weeks: int) -> Array[int]:
	var stats: Array[int] = []
	for i in Monster.STAT_COUNT:
		stats.append(mini(breed.initial_stats[i] + roundi(training_weeks * breed.growth_rates[i]), Monster.MAX_STAT))
	return stats


## [lowest, highest] stat sum of the opponents of a level, for the entry screen.
func level_stat_range(level: int) -> Array[int]:
	var level_data := rules.tournament_levels[level]
	var lowest := Monster.MAX_STAT * Monster.STAT_COUNT
	var highest := 0
	for breed in rules.breeds:
		lowest = mini(lowest, _sum(opponent_stats(breed, level_data.training_weeks_min)))
		highest = maxi(highest, _sum(opponent_stats(breed, level_data.training_weeks_max)))
	return [lowest, highest]


static func _sum(values: Array[int]) -> int:
	var total := 0
	for value in values:
		total += value
	return total


## Enters a monster in an edition of the calendar, at its level or below, and pays the fee.
## Returns "" on success, or the reason for the refusal.
func enter_tournament(monster_id: int, edition_week: int, level: int, strategy: Battle.Strategy) -> String:
	var monster := monster_of(monster_id)
	if monster == null:
		return "Este monstro não está no rancho."
	if edition_of(edition_week, level).is_empty():
		return "Esta edição não está no calendário."
	var level_data := rules.tournament_levels[level]
	if level > monster.level:
		return "Nível acima do monstro: %s está no %s." % [monster.name, rules.tournament_levels[monster.level].name]
	if not entry_of(edition_week, level).is_empty():
		return "Esta edição já tem um monstro inscrito."
	if entries.any(func(entry: Dictionary) -> bool: return entry["week"] == edition_week and entry["monster"] == monster_id):
		return "Este monstro já está inscrito em um torneio nesta semana."
	# The monster has 1 action per week (vault/Treino semanal.md, Semana de concepção).
	if edition_week == week and not _conception_of(monster_id).is_empty():
		return "Este monstro tem uma concepção marcada nesta semana."
	if money < level_data.entry_fee:
		return "Dinheiro insuficiente: a taxa é %d e você tem %d." % [level_data.entry_fee, money]
	money -= level_data.entry_fee
	entries.append({"week": edition_week, "level": level, "monster": monster_id,
		"strategy": strategy, "fee": level_data.entry_fee})
	return ""


## Changes the strategy of an entry. Returns "" on success, or the reason for the refusal.
func set_entry_strategy(edition_week: int, level: int, strategy: Battle.Strategy) -> String:
	var entry := entry_of(edition_week, level)
	if entry.is_empty():
		return "Esta edição não tem monstro inscrito."
	entry["strategy"] = strategy
	return ""


## Cancels an entry and gives the fee back. Returns "" on success, or the reason for the refusal.
func cancel_entry(edition_week: int, level: int) -> String:
	var entry := entry_of(edition_week, level)
	if entry.is_empty():
		return "Esta edição não tem monstro inscrito."
	money += entry["fee"]
	entries.erase(entry)
	return ""


## Cancels every entry of a monster and gives the fees back (death, sale). Returns the money given back.
func cancel_entries_of(monster_id: int) -> int:
	var refund := 0
	for entry: Dictionary in entries.filter(func(entry: Dictionary) -> bool: return entry["monster"] == monster_id):
		refund += entry["fee"]
		entries.erase(entry)
	money += refund
	return refund


## Returns "" if this pair can conceive in the week to play, or the reason it cannot
## (vault/llm/Procriação.md). The mark of this same pair does not block it.
func conception_refusal(mother_id: int, father_id: int) -> String:
	var mother := monster_of(mother_id)
	var father := monster_of(father_id)
	if mother == null or father == null:
		return "Este monstro não está no rancho."
	if mother.sex != Monster.Sex.FEMALE or father.sex != Monster.Sex.MALE:
		return "O par precisa de 1 fêmea (a mãe) e 1 macho (o pai)."
	if mother.breed != father.breed:
		return "Os 2 pais precisam ser da mesma raça."
	for parent: Monster in [mother, father]:
		if rules.phase_of(parent.age) == 0:
			return "%s é jovem: só procria na fase auge ou velho." % parent.name
	if mother.gestation_left > 0:
		return "%s já está grávida." % mother.name
	if mother.recovery_left > 0:
		return "%s está em recuperação depois do ovo: falta%s %d semana%s." % [mother.name,
			"m" if mother.recovery_left > 1 else "", mother.recovery_left, "s" if mother.recovery_left > 1 else ""]
	if rules.lifespan_weeks - mother.age < rules.gestation_weeks:
		return "%s não tem %d semanas de vida restantes para a gestação." % [mother.name, rules.gestation_weeks]
	for parent: Monster in [mother, father]:
		if _entry_this_week(parent.id):
			return "%s tem inscrição no torneio nesta semana." % parent.name
	for conception in conceptions:
		if conception["mother"] == mother_id and conception["father"] == father_id:
			continue
		for parent: Monster in [mother, father]:
			if parent.id in conception.values():
				return "%s já tem uma concepção marcada nesta semana." % parent.name
	return ""


## Marks "Conceber nesta semana" for a pair. Returns "" on success, or the reason for the refusal.
func mark_conception(mother_id: int, father_id: int) -> String:
	if conceptions.has({"mother": mother_id, "father": father_id}):
		return "Este par já tem a concepção marcada nesta semana."
	var refusal := conception_refusal(mother_id, father_id)
	if refusal != "":
		return refusal
	conceptions.append({"mother": mother_id, "father": father_id})
	return ""


## Removes the mark of a pair. Returns "" on success, or the reason for the refusal.
func unmark_conception(mother_id: int, father_id: int) -> String:
	var conception := {"mother": mother_id, "father": father_id}
	if not conceptions.has(conception):
		return "Este par não tem concepção marcada nesta semana."
	conceptions.erase(conception)
	return ""


## The possible pairs of the ranch: same breed, 1 female and 1 male. Each one:
## {"mother": ID, "father": ID, "blocked": reason or "", "marked": bool} (vault/Fluxo de telas.md).
func breeding_pairs() -> Array[Dictionary]:
	var pairs: Array[Dictionary] = []
	for mother in monsters:
		if mother.sex != Monster.Sex.FEMALE:
			continue
		for father in monsters:
			if father.sex == Monster.Sex.MALE and father.breed == mother.breed:
				pairs.append({"mother": mother.id, "father": father.id,
					"blocked": conception_refusal(mother.id, father.id),
					"marked": conceptions.has({"mother": mother.id, "father": father.id})})
	return pairs


## The marked conception of a parent in the week to play, or {}.
func _conception_of(monster_id: int) -> Dictionary:
	for conception in conceptions:
		if monster_id in conception.values():
			return conception
	return {}


## The action the monster does next week with its current values (rules first, then the list).
func next_action(monster: Monster) -> int:
	if _entry_this_week(monster.id):
		return TOURNAMENT
	if not _conception_of(monster.id).is_empty():
		return CONCEPTION
	return monster.routine.action_for(monster.fatigue, monster.stress)


func _entry_this_week(monster_id: int) -> bool:
	return entries.any(func(entry: Dictionary) -> bool: return entry["week"] == week and entry["monster"] == monster_id)


## The next 12 weeks of a monster, from the next week to play. Each entry is a Dictionary with
## "week", "routine" (the planned action of the list; rules are not in the plan, because they
## can change the action at once), "phase_change" (the phase that starts in that week, or -1) and
## "death" (true in the last week of life; the grid ends there), "conception" (true in the week to
## play when the conception is marked) and "gestation" (the gestation week of the mother, 1 to 9, or 0).
## Empty for a monster not in the ranch (vault/Fluxo de telas.md, Ficha).
## draft_steps, when not empty, is a list the player edits and did not save yet: the grid shows it
## as set_routine would start it, with no change to the routine.
func monster_grid(monster_id: int, draft_steps: Array[int] = []) -> Array[Dictionary]:
	var grid: Array[Dictionary] = []
	var monster := monster_of(monster_id)
	if monster == null:
		return grid
	var routine := monster.routine
	if not draft_steps.is_empty() and draft_steps != routine.steps:
		# A new list starts again at step 1 (set_routine).
		routine = Routine.new()
		routine.steps = draft_steps.duplicate()
	var plan := routine.plan(GRID_WEEKS)
	var conceives := not _conception_of(monster_id).is_empty()
	# The gestation week of the week to play: the conception week is week 1.
	var gestation_now := 0
	if monster.gestation_left > 0:
		gestation_now = rules.gestation_weeks - monster.gestation_left + 1
	elif conceives and monster.sex == Monster.Sex.FEMALE:
		gestation_now = 1
	# "tournament" is the level of an entry, or -1. The list does not move in a tournament or
	# conception week, so "routine" there is the step that waits.
	var step := 0
	for i in mini(GRID_WEEKS, rules.lifespan_weeks - monster.age + 1):
		var age := monster.age + i
		var phase := rules.phase_of(age)
		var tournament := -1
		for entry in entries:
			if entry["week"] == week + i and entry["monster"] == monster_id:
				tournament = entry["level"]
		grid.append({"week": week + i, "routine": plan[step], "tournament": tournament,
			"phase_change": phase if phase != rules.phase_of(age - 1) else -1,
			"death": age == rules.lifespan_weeks, "conception": conceives and i == 0,
			"gestation": gestation_now + i if gestation_now > 0 and gestation_now + i <= rules.gestation_weeks else 0})
		if tournament == -1 and not (conceives and i == 0):
			step += 1
	return grid


func monster_of(monster_id: int) -> Monster:
	for monster in monsters:
		if monster.id == monster_id:
			return monster
	return null


## Runs the decided action of each monster. Returns one entry per monster:
## {"monster": id, "action": action, "gain": stat points (0 for rest)}.
func _run_actions(decided: Array[int]) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	for i in monsters.size():
		var monster := monsters[i]
		var gain := 0
		if decided[i] == TOURNAMENT or decided[i] == CONCEPTION:
			pass # These run after the other actions, with no stat gain. The conception adds no fatigue.
		elif decided[i] == Routine.REST:
			monster.rest(rules)
		else:
			gain = monster.train(decided[i] as Monster.Stat, rules, rules.phase_training_factor(monster.age))
		monster.unlock_skills()
		actions.append({"monster": monster.id, "action": decided[i], "gain": gain})
	return actions


## The parts of the obedience sum, for the sheet: {"text": pt-BR name, "value": float}.
## Computed now, never saved (vault/Atributos de estado.md, Obediência).
func obedience_parts(monster: Monster) -> Array[Dictionary]:
	var parts: Array[Dictionary] = [{"text": "Base", "value": float(rules.obedience_base)}]
	var intelligence := minf(monster.stats[Monster.Stat.INTELLIGENCE] / rules.obedience_intelligence_divisor,
		rules.obedience_intelligence_max)
	if intelligence != 0.0:
		parts.append({"text": "Inteligência", "value": intelligence})
	if rules.phase_of(monster.age) == 0:
		parts.append({"text": "Fase jovem", "value": float(rules.obedience_young)})
	for aspect in monster.aspects:
		if aspect.obedience != 0:
			parts.append({"text": aspect.name, "value": float(aspect.obedience)})
	if monster.stress > 0:
		parts.append({"text": "Estresse", "value": -monster.stress / rules.obedience_stress_divisor})
	if monster.fatigue > rules.obedience_fatigue_limit:
		parts.append({"text": "Fadiga",
			"value": -(monster.fatigue - rules.obedience_fatigue_limit) / rules.obedience_fatigue_divisor})
	return parts


## 0 to the obedience limit, rounded.
func obedience(monster: Monster) -> int:
	var total := 0.0
	for part in obedience_parts(monster):
		total += part["value"]
	return clampi(roundi(total), 0, rules.obedience_max)


## True when the obedience is below the skip threshold: in a fight, the monster can skip its action
## (vault/llm/Batalha.md, Estratégia e obediência).
func may_skip_orders(monster: Monster) -> bool:
	return obedience(monster) < rules.battle_rules.skip_threshold


## Runs the tournaments of this week that have an entry. The entries go away.
func _run_tournaments() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for entry: Dictionary in entries.filter(func(entry: Dictionary) -> bool: return entry["week"] == week):
		entries.erase(entry)
		var monster := monster_of(entry["monster"])
		if monster != null:
			results.append(_run_tournament(entry, monster))
	return results


## 4 monsters, everyone against everyone, 1 point per win (vault/llm/Batalha.md, Torneio).
## The 3 fights of the player use the state of the start of the tournament; fatigue, stress,
## prizes and the level change come at the end.
func _run_tournament(entry: Dictionary, monster: Monster) -> Dictionary:
	var level: int = entry["level"]
	var level_data := rules.tournament_levels[level]
	var edition := edition_of(week, level)
	var strategy := int(entry["strategy"]) as Battle.Strategy
	var fighters: Array[Fighter] = [Fighter.create(monster.breed, monster.stats.duplicate(),
		monster.unlocked_skills.duplicate(), obedience(monster), strategy)]
	var opponent_breeds: Array[String] = [edition["breed"], edition["breed"], edition["third_breed"]]
	for i in opponent_breeds.size():
		var breed := rules.breed_by_id(opponent_breeds[i])
		var rng := RandomNumberGenerator.new()
		rng.seed = event_seed(game_seed, week, level, "tournament_opponent_%d" % i)
		var stats := opponent_stats(breed, rng.randi_range(level_data.training_weeks_min, level_data.training_weeks_max))
		# Opponents have no obedience rule (they always obey) and always use the balanced strategy.
		fighters.append(Fighter.create(breed, stats, breed.skills_unlocked_by(stats), rules.obedience_max,
			Battle.Strategy.BALANCED))

	var points: Array[int] = [0, 0, 0, 0]
	var life: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var fights: Array[Dictionary] = []
	var stress_total := 0
	for k in ROUND_ROBIN.size():
		var a: int = ROUND_ROBIN[k][0]
		var b: int = ROUND_ROBIN[k][1]
		var result := Battle.fight(fighters[a], fighters[b],
			event_seed(game_seed, week, level, "tournament_fight_%d" % k), rules.battle_rules)
		var winner := a if result.winner == 0 else b
		points[winner] += 1
		life[a] += result.life_percent[0]
		life[b] += result.life_percent[1]
		if a == 0:
			var won := winner == 0
			stress_total += monster.stress_change(rules.stress_after_win if won else rules.stress_after_loss)
			fights.append({"opponent": b, "breed": fighters[b].breed.id, "won": won,
				"life_percent": result.life_percent.duplicate(), "actions": result.actions,
				"events": result.events.duplicate(true)})

	var order := standings(points, life, event_seed(game_seed, week, level, "tournament_tie_break"))
	var table: Array[Dictionary] = []
	for i in order:
		table.append({"fighter": i, "breed": fighters[i].breed.id, "points": points[i], "life": life[i]})
	var place := order.find(0)

	monster.wins += points[0]
	monster.fatigue = clampi(monster.fatigue + rules.tournament_fatigue, 0, Monster.MAX_FATIGUE)
	monster.stress = clampi(monster.stress + stress_total, 0, Monster.MAX_STRESS)
	monster.last_strategy = strategy
	var prize := 0
	var egg_id := 0
	var level_up := false
	if place == 0:
		prize = level_data.champion_prize
		monster.titles += 1
		# Only at its current level: the prize egg and the next level (vault/llm/Batalha.md, Prêmio).
		if level == monster.level:
			egg_id = _give_prize_egg(monster, level_data)
			if monster.level < rules.tournament_levels.size() - 1:
				monster.level += 1
				level_up = true
	elif place == 1:
		prize = level_data.runner_up_prize
	money += prize
	return {"week": week, "level": level, "monster": monster.id, "breed": monster.breed.id, "strategy": strategy,
		"obedience": fighters[0].obedience, "place": place, "table": table, "fights": fights,
		"prize": prize, "egg": egg_id, "level_up": level_up, "stress_change": stress_total}


## Order of the fighters in the table: more points, then more life left in %, then the seed.
static func standings(points: Array[int], life: Array[float], tie_seed: int) -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.seed = tie_seed
	var rolls: Array[float] = []
	var order: Array[int] = []
	for i in points.size():
		rolls.append(rng.randf())
		order.append(i)
	order.sort_custom(func(x: int, y: int) -> bool:
		if points[x] != points[y]:
			return points[x] > points[y]
		if life[x] != life[y]:
			return life[x] > life[y]
		return rolls[x] > rolls[y])
	return order


## An egg of the breed of the champion, from fictitious parents with the allele range of the level.
func _give_prize_egg(monster: Monster, level_data: TournamentLevel) -> int:
	var egg_id := new_entity_id()
	var rng := RandomNumberGenerator.new()
	rng.seed = event_seed(game_seed, week, egg_id, "tournament_egg")
	var egg := Egg.from_random_parents(monster.breed, rng, level_data.egg_allele_min, level_data.egg_allele_max, rules.aspects)
	egg.price = rules.egg_price(egg.expected_quality())
	egg.id = egg_id
	eggs.append(egg)
	return egg_id


## Each monster gets 1 week older (vault/Treino semanal.md, Tempo de vida). Adds to the report:
## "phase_changes" [{"monster": id, "phase": new phase}], "life_warnings" [id] and
## "deaths" [memorial record]. A monster in its last week of life did its action, then dies here.
func _advance_ages(report: Dictionary) -> void:
	var phase_changes: Array[Dictionary] = []
	var life_warnings: Array[int] = []
	var deaths: Array[Dictionary] = []
	for monster: Monster in monsters.duplicate():
		if monster.age >= rules.lifespan_weeks:
			deaths.append(_process_death(monster))
			continue
		monster.age += 1
		var phase := rules.phase_of(monster.age)
		if phase != rules.phase_of(monster.age - 1):
			phase_changes.append({"monster": monster.id, "phase": phase})
		if monster.age >= rules.decline_first_week \
				and (monster.age - rules.decline_first_week) % rules.decline_interval_weeks == 0:
			for i in Monster.STAT_COUNT:
				monster.stats[i] -= roundi(monster.stats[i] * rules.decline_share)
		if rules.lifespan_weeks - monster.age == rules.life_warning_weeks:
			life_warnings.append(monster.id)
	report["phase_changes"] = phase_changes
	report["life_warnings"] = life_warnings
	report["deaths"] = deaths


## The only place where a monster dies: it leaves the ranch (and its slot) and its record goes
## to the memorial. Returns the record. Anything else a death must undo goes here too.
func _process_death(monster: Monster) -> Dictionary:
	monsters.erase(monster)
	# Future entries are cancelled, and the fees go back (vault/Treino semanal.md, Ordem dentro da semana).
	cancel_entries_of(monster.id)
	var record := {"id": monster.id, "name": monster.name, "breed": monster.breed.id,
		"stats": monster.stats.duplicate(), "wins": monster.wins, "titles": monster.titles}
	memorial.append(record)
	return record


## Runs the marked conceptions. The conception always works. It fixes the egg: its ID (so its
## seed) and a copy of the parents, so a later death or sale of a parent does not change it
## (vault/llm/Procriação.md). Returns [{"mother", "father", "egg"}] (IDs).
func _run_conceptions() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for conception in conceptions:
		var mother := monster_of(conception["mother"])
		var father := monster_of(conception["father"])
		var egg := Egg.new()
		egg.id = new_entity_id()
		egg.breed = mother.breed
		var rng := RandomNumberGenerator.new()
		rng.seed = event_seed(game_seed, week, egg.id, "conception")
		egg.sex = rng.randi_range(0, 1) as Monster.Sex
		egg.father = Monster.from_dict(father.to_dict(), rules)
		egg.mother = Monster.from_dict(mother.to_dict(), rules)
		egg.price = rules.egg_price(egg.expected_quality())
		mother.gestation_egg = egg
		mother.gestation_left = rules.gestation_weeks
		results.append({"mother": mother.id, "father": father.id, "egg": egg.id})
	conceptions.clear()
	return results


## The gestation and the recovery move 1 week. The week of the conception is the first week of
## the gestation. Adds to the report: "gestation_eggs" [egg ID] and "recoveries" [mother ID].
func _advance_breeding(report: Dictionary) -> void:
	var gestation_eggs: Array[int] = []
	var recoveries: Array[int] = []
	for monster in monsters:
		if monster.gestation_left > 0:
			monster.gestation_left -= 1
			if monster.gestation_left == 0:
				eggs.append(monster.gestation_egg)
				gestation_eggs.append(monster.gestation_egg.id)
				monster.gestation_egg = null
				monster.recovery_left = rules.recovery_weeks
		elif monster.recovery_left > 0:
			monster.recovery_left -= 1
			if monster.recovery_left == 0:
				recoveries.append(monster.id)
	report["gestation_eggs"] = gestation_eggs
	report["recoveries"] = recoveries


## The word effect of a monster, with the strength it got at the cast.
func word_effect_of(monster: Monster) -> WordEffect:
	var effect := WordEffect.from_word(monster.word, game_seed)
	effect.strength = monster.word_strength
	return effect


## The 2 aspects that a music leads to. The game seed rolls this link once per game.
## The player does not see it (vault/llm/Personalidade.md, Balança): only for tests and logic.
func music_pair(music: int) -> Array[Aspect]:
	var order: Array[int] = []
	for i in rules.incubation_music_count():
		order.append(i)
	# A shuffle with our own generator: Array.shuffle() uses the global one.
	var rng := RandomNumberGenerator.new()
	rng.seed = event_seed(game_seed, 0, 0, "music_pairs")
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := order[i]
		order[i] = order[j]
		order[j] = swap
	var pair_index := order[music]
	var pair: Array[Aspect] = [
		rules.aspect_by_id(rules.incubation_pairs[pair_index * 2]),
		rules.aspect_by_id(rules.incubation_pairs[pair_index * 2 + 1]),
	]
	return pair


## Moves each incubation 1 week. After the last week, the egg hatches.
## Returns the IDs of the new monsters.
func _advance_incubations() -> Array[int]:
	var births: Array[int] = []
	for incubation: Incubation in incubations.duplicate():
		incubation.weeks_done += 1
		incubation.adjusted = false
		var result := _incubation_result(incubation)
		if incubation.weeks_done < rules.incubation_weeks:
			# Weeks 1 to 3 are tests: they only show the result (vault/llm/Personalidade.md).
			incubation.last_result = result
			continue
		incubations.erase(incubation)
		var monster := _hatch(incubation, result)
		monsters.append(monster)
		births.append(monster.id)
	return births


## Aspect ID that the current values give, or "" (Indefinido) outside the 2 zones of the egg profile.
func _incubation_result(incubation: Incubation) -> String:
	var pair := music_pair(incubation.music)
	var zones := _egg_profile(incubation.egg.id)
	var cell := Vector2i(incubation.temperature, incubation.humidity)
	for side in 2:
		if _grid_distance(cell, zones[side]) <= rules.incubation_zone_radius:
			return pair[side].id
	return ""


## The egg profile: the center of the zone of each side of the pair. Each zone is the center and the
## cells up to the zone radius, so centers at distance 2 × radius + 1 or more never share a cell
## (vault/llm/Personalidade.md, Perfil do ovo).
func _egg_profile(egg_id: int) -> Array[Vector2i]:
	var rng := RandomNumberGenerator.new()
	rng.seed = event_seed(game_seed, 0, egg_id, "incubation_profile")
	var size := rules.incubation_grid_size
	var first := Vector2i(rng.randi_range(0, size - 1), rng.randi_range(0, size - 1))
	var options: Array[Vector2i] = []
	for x in size:
		for y in size:
			if _grid_distance(Vector2i(x, y), first) > 2 * rules.incubation_zone_radius:
				options.append(Vector2i(x, y))
	var second := options[rng.randi_range(0, options.size() - 1)]
	# A coin decides which side gets the first center, so no side is rarer by rule.
	var zones: Array[Vector2i] = [first, second]
	if rng.randi_range(0, 1) == 1:
		zones.reverse()
	return zones


static func _grid_distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## The newborn: genes from Egg.hatch, then 3 aspects (incubation, mother, father), a name
## and the word with the strength fixed at the cast.
func _hatch(incubation: Incubation, result: String) -> Monster:
	var egg := incubation.egg
	var effect := WordEffect.from_word(incubation.word, game_seed)
	effect.strength = incubation.word_strength
	var monster := egg.hatch(effect, event_seed(game_seed, week, egg.id, "hatch"))
	monster.id = egg.id
	monster.word = incubation.word
	monster.word_strength = incubation.word_strength
	var rng := RandomNumberGenerator.new()
	rng.seed = event_seed(game_seed, week, egg.id, "hatch_aspects")
	# Indefinido in the last week: the egg seed rolls 1 aspect of the pair of the music.
	var incubation_aspect := rules.aspect_by_id(result) if result != "" \
		else music_pair(incubation.music)[rng.randi_range(0, 1)]
	var chosen: Array[Aspect] = [incubation_aspect]
	for parent: Monster in [egg.mother, egg.father]:
		var allowed := parent.aspects.filter(func(aspect: Aspect) -> bool:
			return not chosen.any(func(other: Aspect) -> bool:
				return other.id == aspect.id or other.opposite_id == aspect.id))
		chosen.append(allowed[rng.randi_range(0, allowed.size() - 1)])
	monster.aspects.assign(chosen)
	monster.unlock_skills()
	var name_rng := RandomNumberGenerator.new()
	name_rng.seed = event_seed(game_seed, 0, egg.id, "name")
	monster.name = rules.monster_names[name_rng.randi_range(0, rules.monster_names.size() - 1)]
	return monster


func _incubation_of(egg_id: int) -> Incubation:
	for incubation in incubations:
		if incubation.egg.id == egg_id:
			return incubation
	return null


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


## Drops the past editions and adds the editions of the next weeks. An edition happens in each
## week that is a multiple of the level interval (vault/llm/Batalha.md, Calendário). Its seed rolls
## the predominant breed and the third opponent.
func _refresh_calendar() -> void:
	calendar.assign(calendar.filter(func(edition: Dictionary) -> bool: return edition["week"] >= week))
	var last_kept: int = calendar.back()["week"] if not calendar.is_empty() else week - 1
	for edition_week in range(last_kept + 1, week + rules.calendar_weeks):
		for level in rules.tournament_levels.size():
			if edition_week % rules.tournament_levels[level].interval_weeks != 0:
				continue
			var rng := RandomNumberGenerator.new()
			rng.seed = event_seed(game_seed, edition_week, level, "tournament_breeds")
			calendar.append({
				"week": edition_week,
				"level": level,
				"breed": rules.breeds[rng.randi_range(0, rules.breeds.size() - 1)].id,
				"third_breed": rules.breeds[rng.randi_range(0, rules.breeds.size() - 1)].id,
			})


## No monster, no egg, and less money than the cheapest egg in the shop (vault/llm/Economia.md).
## An egg in incubation counts as an egg. An empty shop uses the lowest price an egg can have.
func _free_egg_is_due() -> bool:
	if not eggs.is_empty() or not monsters.is_empty() or not incubations.is_empty():
		return false
	var cheapest := rules.egg_min_price
	if not shop.is_empty():
		cheapest = shop.map(func(egg: Egg) -> int: return egg.price).min()
	return money < cheapest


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
		"incubations": incubations.map(func(incubation: Incubation) -> Dictionary: return incubation.to_dict()),
		"monsters": monsters.map(func(monster: Monster) -> Dictionary: return monster.to_dict()),
		"notebook": notebook.duplicate(),
		"calendar": calendar.duplicate(true),
		"entries": entries.duplicate(true),
		"memorial": memorial.duplicate(true),
		"conceptions": conceptions.duplicate(true),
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
	if not data.get("incubations") is Array:
		return "O campo \"incubations\" não é uma lista."
	for incubation: Variant in data["incubations"]:
		if not incubation is Dictionary or not incubation.get("egg") is Dictionary:
			return "Um ovo em incubação está incompleto."
	if not data.get("monsters") is Array or not data["monsters"].all(func(m: Variant) -> bool: return m is Dictionary):
		return "O campo \"monsters\" não é uma lista de monstros."
	for monster: Dictionary in data["monsters"]:
		if not (_is_whole_number(monster.get("stress")) and _is_whole_number(monster.get("age"))):
			return "Um monstro não tem estresse ou idade."
		if not (monster.get("unlocked_skills") is Array and monster["unlocked_skills"].all(_is_whole_number)):
			return "Um monstro não tem a lista de habilidades liberadas."
		var routine: Variant = monster.get("routine")
		if not (routine is Dictionary and routine.get("steps") is Array and not routine["steps"].is_empty()
				and routine.get("rules") is Array and _is_whole_number(routine.get("next_step"))):
			return "Um monstro não tem uma rotina completa."
		for key: String in ["level", "wins", "titles", "last_strategy"]:
			if not _is_whole_number(monster.get(key)):
				return "Um monstro não tem nível, vitórias, títulos ou última estratégia."
		var egg: Variant = monster.get("gestation_egg", 0)
		if not (_is_whole_number(monster.get("gestation_left")) and _is_whole_number(monster.get("recovery_left"))
				and (egg == null or (egg is Dictionary and egg.get("father") is Dictionary
					and egg.get("mother") is Dictionary))):
			return "Um monstro não tem gestação ou recuperação completa."
	if not data.get("notebook") is Dictionary or not data["notebook"].values().all(_is_whole_number):
		return "O campo \"notebook\" não é um caderno."
	if not data.get("calendar") is Array or not data["calendar"].all(_is_edition):
		return "O campo \"calendar\" não é uma lista de edições."
	if not data.get("entries") is Array or not data["entries"].all(_is_entry):
		return "O campo \"entries\" não é uma lista de inscrições."
	if not data.get("memorial") is Array:
		return "O campo \"memorial\" não é uma lista."
	if not data["memorial"].all(_is_memorial_record):
		return "Um registro do memorial está incompleto."
	if not data.get("conceptions") is Array or not data["conceptions"].all(_is_conception):
		return "O campo \"conceptions\" não é uma lista de concepções."
	return ""


## Returns "" if the Week screen can show this report, or the reason it cannot. {} is a valid
## report: no week passed yet. Keep it in step with advance_week and advance_until_alert.
static func report_error(report: Dictionary) -> String:
	if report.is_empty():
		return ""
	if not (_is_whole_number(report.get("week")) and report.get("shop_refreshed") is bool
			and report.get("free_egg") is bool):
		return "O relatório não tem a semana, a troca da loja ou o ovo grátis."
	if not (report.get("births") is Array and report["births"].all(_is_whole_number)):
		return "O relatório não tem a lista de nascimentos."
	for key: String in ["gestation_eggs", "recoveries", "life_warnings"]:
		if not _is_list_of(report.get(key, []), _is_whole_number):
			return "O campo \"%s\" do relatório não é uma lista de IDs." % key
	if report.has("last_week") and not _is_whole_number(report["last_week"]):
		return "O relatório não tem a última semana."
	if report.has("stop") and not (report["stop"] is String and _is_whole_number(report.get("weeks"))
			and _is_list_of(report.get("alerts"), _is_alert)):
		return "O relatório não tem os avisos completos."
	var lists := {
		"actions": _is_action,
		"conceptions": _is_conception,
		"phase_changes": _is_phase_change,
		"deaths": _is_memorial_record,
		"tournaments": _is_tournament_result,
	}
	for key: String in lists:
		if not _is_list_of(report.get(key, []), lists[key]):
			return "O campo \"%s\" do relatório está incompleto." % key
	return ""


## The fields of a tournament result that the Week screen reads (see _run_tournament).
static func _is_tournament_result(result: Variant) -> bool:
	if not _has_whole_numbers(result, ["monster", "level", "place", "strategy", "obedience", "prize", "egg"]):
		return false
	return result.get("breed") is String and result.get("level_up") is bool \
		and _is_list_of(result.get("table"), _is_table_row) and _is_list_of(result.get("fights"), _is_fight)


static func _is_table_row(row: Variant) -> bool:
	return _has_whole_numbers(row, ["fighter", "points"]) and row.get("breed") is String and _is_number(row.get("life"))


static func _is_fight(fight: Variant) -> bool:
	if not (_has_whole_numbers(fight, ["opponent"]) and fight.get("breed") is String and fight.get("won") is bool):
		return false
	return _is_list_of(fight.get("life_percent"), _is_number) and fight["life_percent"].size() == 2 \
		and _is_list_of(fight.get("events"), _is_fight_event)


static func _is_fight_event(event: Variant) -> bool:
	if not (_has_whole_numbers(event, ["actor"]) and event.get("kind") is String):
		return false
	if event["kind"] == "hit":
		return event.get("skill") is String and _has_whole_numbers(event, ["damage"])
	if event["kind"] == "miss":
		return event.get("skill") is String
	return true


static func _is_alert(alert: Variant) -> bool:
	return alert is Dictionary and alert.get("text") is String


static func _is_action(action: Variant) -> bool:
	return _has_whole_numbers(action, ["monster", "action", "gain"])


static func _is_phase_change(change: Variant) -> bool:
	return _has_whole_numbers(change, ["monster", "phase"])


static func _is_memorial_record(record: Variant) -> bool:
	return _has_whole_numbers(record, ["id", "wins", "titles"]) and record.get("name") is String \
		and record.get("breed") is String and _is_list_of(record.get("stats"), _is_whole_number)


static func _is_list_of(list: Variant, is_item: Callable) -> bool:
	return list is Array and list.all(is_item)


static func _has_whole_numbers(dict: Variant, keys: Array[String]) -> bool:
	return dict is Dictionary and keys.all(func(key: String) -> bool: return _is_whole_number(dict.get(key)))


static func _is_number(value: Variant) -> bool:
	return value is int or value is float


static func _is_conception(conception: Variant) -> bool:
	return conception is Dictionary and _is_whole_number(conception.get("mother")) \
		and _is_whole_number(conception.get("father"))


static func _is_edition(edition: Variant) -> bool:
	return edition is Dictionary and _is_whole_number(edition.get("week")) and _is_whole_number(edition.get("level")) \
		and edition.get("breed") is String and edition.get("third_breed") is String


static func _is_entry(entry: Variant) -> bool:
	if not entry is Dictionary:
		return false
	for key: String in ["week", "level", "monster", "strategy", "fee"]:
		if not _is_whole_number(entry.get(key)):
			return false
	return true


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
	game.incubations.assign(data["incubations"].map(func(incubation: Dictionary) -> Incubation:
		return Incubation.from_dict(incubation, game_rules)))
	game.monsters.assign(data["monsters"].map(func(monster: Dictionary) -> Monster:
		return Monster.from_dict(monster, game_rules)))
	for word: String in data["notebook"]:
		game.notebook[word] = int(data["notebook"][word])
	game.calendar.assign(data["calendar"].map(func(edition: Dictionary) -> Dictionary:
		return {"week": int(edition["week"]), "level": int(edition["level"]),
			"breed": edition["breed"], "third_breed": edition["third_breed"]}))
	game.entries.assign(data["entries"].map(func(entry: Dictionary) -> Dictionary:
		return {"week": int(entry["week"]), "level": int(entry["level"]), "monster": int(entry["monster"]),
			"strategy": int(entry["strategy"]), "fee": int(entry["fee"])}))
	for record: Dictionary in data["memorial"]:
		var stats: Array[int] = []
		stats.assign(record["stats"].map(func(value: Variant) -> int: return int(value)))
		game.memorial.append({"id": int(record["id"]), "name": record["name"], "breed": record["breed"],
			"stats": stats, "wins": int(record["wins"]), "titles": int(record["titles"])})
	game.conceptions.assign(data["conceptions"].map(func(conception: Dictionary) -> Dictionary:
		return {"mother": int(conception["mother"]), "father": int(conception["father"])}))
	return game
