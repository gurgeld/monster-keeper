## One play session with dragons (spec #65). The game has no end.
## The UI only calls commands and reads the state.
class_name Game
extends RefCounted

## The action of a dragon with a marked conception: no gain and no change of Fadiga or Tensão
## (vault/llm/Procriação.md). The other actions are Routine actions.
const CONCEPTION := -2
## Only in reports of saves from before v0.4, when a match was the action of the week: a match of the
## Campeonato or of the Torneio Imperial, and an Amistoso. Now the match comes after the action
## (vault/llm/Treino semanal.md, Ordem da semana (v0.5)).
const TOURNAMENT := -3
const FRIENDLY := -4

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
## Caderno de palavras: normalized word -> {"base", "uses"}. A studied word has 0 uses
## (vault/llm/Encantamento.md).
var notebook := {}
## The entry in the Campeonato: {"season" (year), "dragon": ID, "fee": money paid}, or {} with no entry.
## "dragon" is 0 after the death of the dragon, until the player chooses a substitute
## (vault/llm/Campeonato.md, Inscrição). The entry ends after the matches of week 39.
var championship_entry := {}
## Conceptions marked for the week the player will pass: [father ID, mother ID] each.
## A mark ends when the week passes (vault/llm/Procriação.md).
var conceptions: Array[Array] = []
## Records of the dead dragons: {"id", "name", "stats", "wins", "placements"}. A sold dragon does not
## enter (vault/llm/Progressão.md, Venda). The memorial has no effect on the game.
var memorial: Array[Dictionary] = []
## The Campeonato of the 4 kingdoms and its Rivais. Empty until create_world.
var championship: Championship
## The Torneio Imperial of this year, or of the next year after the end of the season (week 39).
var imperial: Imperial
## The player in the Torneio Imperial: {"year", "dragon": ID}, or {} when the player is not in it.
## "dragon" is 0 after the death of the dragon, until the player chooses a substitute. It starts at the
## qualification (week 39) and ends after the last match of the player (vault/llm/Torneio Imperial.md).
var imperial_entry := {}
## The marks for the next Amistoso: {"dragon": ID, "bet": money paid, "rival": Rival ID}. "rival" comes
## at the start of the week of the Amistoso. They run when that week passes (vault/llm/Amistoso.md).
var friendlies: Array[Dictionary] = []
## Saved routines: {"name", "steps", "rules", "meal_rules", "default_meal"} each. A template is a copy: it is not linked to
## any dragon (vault/llm/Treino semanal.md, Rotina salva). No limit.
var templates: Array[Dictionary] = []
## The prestige of the player, 0 to rules.max_prestige (vault/llm/Prestígio.md).
var prestige := 0


func _init(game_rules: GameRules, new_game_seed: int) -> void:
	rules = game_rules
	game_seed = new_game_seed
	money = rules.starting_money
	slots = rules.starting_slots
	championship = Championship.new(rules, game_seed)
	imperial = Imperial.new(championship)
	_refresh_shop()


## A new game: the world of the Rivais and the starting dragon in the ranch (vault/llm/Ovo.md, Dragão inicial).
static func start(game_rules: GameRules, new_game_seed: int) -> Game:
	var game := Game.new(game_rules, new_game_seed)
	game.create_world()
	game.dragons.append(starting_dragon(game_rules, game.new_entity_id()))
	return game


## The starting dragon with this ID. Its state attributes are 0 and its routine is the one of a new dragon.
static func starting_dragon(game_rules: GameRules, dragon_id: int) -> Dragon:
	var dragon := Dragon.new()
	dragon.id = dragon_id
	dragon.name = game_rules.starting_dragon_name
	dragon.sex = Dragon.Sex.FEMALE
	dragon.genome = Genome.parse(game_rules.starting_dragon_genome)
	dragon.stats = game_rules.starting_dragon_stats.duplicate()
	dragon.age = game_rules.starting_dragon_age
	return dragon


## The world of the Rivais for a new game: the hidden seasons, then the season of year 1
## (vault/llm/Rivais.md, Mundo inicial). Apart from _init, so a game from a save does not make it again.
func create_world() -> void:
	championship.create_world()
	imperial = Imperial.of_year_1(championship)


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
## {"week", "actions": [{"dragon", "action", "gains"}], "limits": [{"dragon", "attribute", "value"}],
## "births", "phase_changes", "last_weeks", "deaths", "meal_falls", "refusals" (each a list of dragon IDs),
## "hunger_limits": [{"dragon", "value"}], "ranch_eggs" (egg IDs), "championship_matches" (see
## _play_championship_week), "championship_end" (see _end_championship_season), "imperial_matches" (see
## _play_imperial_week), "imperial_end" (see _end_imperial_participation), "prestige_change", "shop_refreshed",
## "free_egg", "admin_fee" (money paid)}.
## "limits" has each Fadiga or Tensão (a Routine.Attribute) that got to its alert value this week.
func advance_week() -> Dictionary:
	var report := {"week": week}
	var start_prestige := prestige
	var start := {}
	for dragon in dragons:
		start[dragon.id] = [dragon.fatigue, dragon.tension, dragon.hunger]
	# The order of the week (vault/llm/Treino semanal.md, Ordem da semana (v0.5)): the action from Monday
	# to Saturday, the match on Sunday.
	# 1. Start of the week: a dragon with a Motivação of refusal rests (vault/llm/Atributos de estado.md,
	# Motivação). Then each dragon's action, with the values of the start of the week: the refusal, then
	# a marked conception, then the routine. The conception does not move the routine.
	report["refusals"] = _refuse_actions()
	var decided: Array[int] = []
	for dragon in dragons:
		decided.append(_decide_week(dragon, report["refusals"].has(dragon.id), true))
	# 2. Monday to Saturday: the actions (the gain uses the values of the start of the week), then the meal
	# and the natural decay give the values before the match.
	var starts := {}
	for dragon in dragons:
		var state: Array[int] = [dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger]
		starts[dragon.id] = state
	report["actions"] = _run_actions(decided, starts)
	_do_conceptions()
	_prepare_for_matches(report["actions"])
	# 3. Sunday: the matches, with the values before the match. A dragon with a Motivação of refusal now
	# loses by W.O. A dragon that fought has a key in motivation_changes; a W.O. has none.
	var walkovers := _sunday_walkovers()
	var motivation_changes := {}
	report["friendlies"] = _run_friendlies(motivation_changes)
	var week_of_year: int = Calendar.date(week)["week_of_year"]
	report["championship_matches"] = _play_championship_week(week_of_year, walkovers, motivation_changes)
	report["imperial_matches"] = _play_imperial_week(week_of_year, walkovers, motivation_changes)
	report["imperial_end"] = _end_imperial_participation()
	report["championship_end"] = []
	if week_of_year == rules.championship_rules.last_match_week():
		report["championship_end"] = _end_championship_season()
	# 5. Age:
	_advance_ages(report)
	# 6. Breeding:
	report["ranch_eggs"] = _advance_gestations()
	# 7. Incubation:
	report["births"] = _advance_incubations()
	# 8. World: the payment of the meals and the effects of the matches, then the death by hunger.
	report["meal_falls"] = _feed_dragons(report["actions"], motivation_changes, starts)
	report["admin_fee"] = _charge_admin_fee(week_of_year)
	report["deaths"].append_array(_starve())
	report["limits"] = _limits_reached(start)
	report["hunger_limits"] = _hunger_limits_reached(start)
	report["prestige_change"] = prestige - start_prestige
	week += 1
	if Calendar.date(week)["week_of_year"] == 1:
		championship.start_season(Calendar.date(week)["year"], imperial.rival_ids())
		for dragon in dragons:
			dragon.history.restart_counts()
	if week_of_year == rules.championship_rules.entry_last_week:
		championship.close_entries(championship_entry.get("season", -1) == championship.year)
	report["shop_refreshed"] = week >= shop_refresh_week
	if report["shop_refreshed"]:
		_refresh_shop()
	report["free_egg"] = _free_egg_is_due()
	if report["free_egg"]:
		_give_free_egg()
	if is_friendly_week():
		for friendly: Dictionary in friendlies.duplicate():
			_choose_friendly_opponent(friendly)
	# 9. Report (the save comes with the save store).
	return report


## The match, the action and the state of this dragon in the week to play, as advance_week decides them:
## {"match": TOURNAMENT, FRIENDLY or 0 (no match), "action", "state" (the [Fadiga, Tensão, Motivação, Fome] of
## the start of the week), "match_state" (the values before the match: the fight uses them)}. The routine
## reads the values of the start of the week. A dragon with a Motivação of refusal on Sunday has no match: it
## loses its match by W.O. The match_state has the meal the routine chooses, also when the money cannot pay it.
func week_plan(dragon_id: int) -> Dictionary:
	var dragon := dragon_of(dragon_id)
	var state: Array[int] = [dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger]
	var action := _decide_week(dragon, rules.state_rules.refuses_action(dragon.motivation), false)
	var match_state := rules.state_rules.before_match(state, _state_action(action),
		dragon.routine.meal_for(dragon.hunger))
	var refused := rules.state_rules.refuses_action(match_state[StateRules.MOTIVATION])
	var competition := 0
	if not refused and competes_this_week(dragon_id):
		competition = TOURNAMENT
	elif not refused and is_friendly_week() and not friendly_of(dragon_id).is_empty():
		competition = FRIENDLY
	return {"match": competition, "action": action, "state": state, "match_state": match_state}


## The action of the week of a dragon, with the values of the start of the week (vault/llm/Treino
## semanal.md, Ordem da semana (v0.5)): the refusal, then a marked conception, then the routine. The
## conception does not move the routine; move_list moves it when the list decides.
func _decide_week(dragon: Dragon, refused: bool, move_list: bool) -> int:
	# The Filhote always rests, and its list does not move (vault/llm/Treino semanal.md).
	if refused or rules.is_filhote(dragon.age):
		return Routine.REST
	if not conception_of(dragon.id).is_empty():
		return CONCEPTION
	if move_list:
		return dragon.routine.take_action(dragon.fatigue, dragon.tension)
	return dragon.routine.action_for(dragon.fatigue, dragon.tension)


## The effect on the state attributes of an action of the week (a Routine action or CONCEPTION).
static func _state_action(action: int) -> StateRules.Action:
	if action == Routine.WORK:
		return StateRules.Action.WORK
	if action >= 0:
		return StateRules.Action.TRAINING
	return StateRules.Action.NONE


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
		elif key in ["prestige_change", "admin_fee"]:
			total[key] += report[key]


## The alerts after a week. Each alert: {"kind", "text"}. Computed now, never saved.
func week_alerts(report: Dictionary) -> Array[Dictionary]:
	var alerts: Array[Dictionary] = []
	for dragon_id: int in report["births"]:
		alerts.append({"kind": "hatch", "text": "Um ovo chocou: %s." % dragon_of(dragon_id).name})
	for limit: Dictionary in report["limits"]:
		var dragon := dragon_of(limit["dragon"])
		if dragon == null:
			continue
		if limit["attribute"] == Routine.Attribute.FATIGUE:
			alerts.append({"kind": "fatigue", "text": "%s tem Fadiga %d." % [dragon.name, limit["value"]]})
		else:
			alerts.append({"kind": "tension", "text": "%s tem Tensão %d." % [dragon.name, limit["value"]]})
	for limit: Dictionary in report["hunger_limits"]:
		alerts.append({"kind": "hunger", "text": "%s tem Fome %d." % [dragon_of(limit["dragon"]).name, limit["value"]]})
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
	for end: Dictionary in report["championship_end"]:
		alerts.append({"kind": "championship_end", "text": "Fim da temporada %d do Campeonato: %dº lugar na Divisão %s." % [
			end["year"], end["place"] + 1, rules.championship_rules.division_names[end["division"]]]})
	for end: Dictionary in report["imperial_end"]:
		alerts.append({"kind": "imperial_end", "text": "Fim do Torneio Imperial do ano %d: %s." % [end["year"],
			imperial_place_text(end["place"])]})
	if not imperial_match().is_empty():
		alerts.append({"kind": "imperial_match", "text": "Partida do Torneio Imperial nesta semana contra %s." %
			championship.rivals[imperial_match()["opponent"]].name})
	var match := championship_match()
	if not match.is_empty():
		alerts.append({"kind": "championship_match", "text": "Partida do Campeonato nesta semana contra %s." %
			championship.rivals[match["opponent"]].name})
	if Calendar.date(week)["week_of_year"] == rules.championship_rules.entry_last_week and _can_enter_championship():
		alerts.append({"kind": "championship_window", "text": "A inscrição do Campeonato fecha nesta semana."})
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
	for dragon in dragons:
		var routine := dragon.routine
		if routine.rules.is_empty() and routine.steps.all(func(step: int) -> bool: return step == Routine.REST):
			items.append({"text": "%s só descansa" % dragon.name, "button": "Rotina", "screen": "sheet",
				"highlight": false, "dragon": dragon.id})
		if dragon.fatigue >= rules.pending_fatigue and not routine.rules.any(func(rule: Dictionary) -> bool:
				return rule["attribute"] == Routine.Attribute.FATIGUE):
			items.append({"text": "%s tem Fadiga %d e nenhuma regra de Fadiga" % [dragon.name, dragon.fatigue],
				"button": "Rotina", "screen": "sheet", "highlight": false, "dragon": dragon.id})
	if _can_enter_championship():
		items.append({"text": "Inscrição do Campeonato aberta até a semana %d (taxa %d)" % [
			rules.championship_rules.entry_last_week, championship_fee()], "button": "Inscrever", "screen": "championship",
			"highlight": false})
	if championship_entry.get("dragon", -1) == 0:
		items.append({"text": "O dragão inscrito no Campeonato morreu", "button": "Escolher substituto",
			"screen": "championship", "highlight": true})
	if imperial_entry.get("dragon", -1) == 0:
		items.append({"text": "O dragão classificado para o Torneio Imperial morreu", "button": "Escolher substituto",
			"screen": "imperial", "highlight": true})
	if not imperial_match().is_empty():
		items.append({"text": "Partida do Torneio Imperial nesta semana contra %s" %
			championship.rivals[imperial_match()["opponent"]].name, "button": "Torneio Imperial", "screen": "imperial",
			"highlight": false})
	var match := championship_match()
	if not match.is_empty():
		items.append({"text": "Partida do Campeonato nesta semana contra %s" % championship.rivals[match["opponent"]].name,
			"button": "Campeonato", "screen": "championship", "highlight": false})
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


## The sale price comes from the Poder and the Vitalidade (vault/llm/Economia.md, Venda).
func dragon_sale_price(dragon: Dragon) -> int:
	return rules.dragon_sale_price(dragon.power(), dragon.vitality())


## Sells a living dragon for its sale price. The dragon leaves the ranch
## (vault/llm/Progressão.md, Venda). Returns "" on success, or the reason for the refusal.
func sell_dragon(dragon_id: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	# The free egg must not become a source of money (vault/llm/Progressão.md, Venda).
	if dragons.size() == 1 and eggs.is_empty() and incubations.is_empty():
		return "Você não pode vender o último dragão quando não tem ovo."
	if championship_entry.get("dragon", 0) == dragon_id:
		return "%s está inscrito no Campeonato: troque o dragão na janela de inscrição ou espere o fim da temporada." % dragon.name
	if imperial_entry.get("dragon", 0) == dragon_id:
		return "%s está classificado para o Torneio Imperial: ele não pode ser vendido até o fim da participação." % dragon.name
	money += dragon_sale_price(dragon)
	# The mark ends, and the egg of a pregnant mother is lost (vault/llm/Procriação.md).
	conceptions.erase(conception_of(dragon_id))
	var friendly := friendly_of(dragon_id)
	if not friendly.is_empty():
		money += friendly["bet"]
		friendlies.erase(friendly)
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
## A word (optional) is the Encantamento of the egg: it puts 1 gene in the genome, and it is the
## only time to cast one (vault/llm/Encantamento.md). Returns "" on success, or the reason for the refusal.
func start_incubation(egg_id: int, word := "") -> String:
	var index := eggs.find_custom(func(egg: Egg) -> bool: return egg.id == egg_id)
	if index == -1:
		return "Este ovo não está guardado."
	if free_slots() <= 0:
		return "Sem vaga livre: o ovo em incubação usa 1 vaga."
	var egg := eggs[index]
	if word != "":
		var normalized := EnchantmentRules.normalize_word(word)
		if normalized == "":
			return _invalid_word_text()
		if money < rules.enchantment_cast_price:
			return "Dinheiro insuficiente: o Encantamento custa %d e você tem %d." % [rules.enchantment_cast_price, money]
		money -= rules.enchantment_cast_price
		var base := _note_word(normalized)
		notebook[normalized]["uses"] += 1
		egg.enchantment_word = normalized
		egg.enchantment_base = base
		egg.genome = EnchantmentRules.apply(egg.genome, base, egg.roll_seed("enchantment"))
	egg.weeks_left = rules.incubation_weeks
	eggs.remove_at(index)
	incubations.append(egg)
	return ""


## Pays to see the base of a word with no egg. The word goes in the notebook with 0 uses
## (vault/llm/Encantamento.md, Custo). Returns "" on success, or the reason for the refusal.
func study_word(word: String) -> String:
	var normalized := EnchantmentRules.normalize_word(word)
	if normalized == "":
		return _invalid_word_text()
	if notebook.has(normalized):
		return "A palavra %s já está no caderno." % normalized
	if money < rules.enchantment_study_price:
		return "Dinheiro insuficiente: o estudo custa %d e você tem %d." % [rules.enchantment_study_price, money]
	money -= rules.enchantment_study_price
	_note_word(normalized)
	return ""


static func _invalid_word_text() -> String:
	return "A palavra precisa ter exatamente %d letras, sem números, espaços ou símbolos." % EnchantmentRules.WORD_LENGTH


## Puts a normalized word in the notebook (0 uses) if it is not there yet. Returns its base.
## The key comes from the game seed, so it does not go in the save.
func _note_word(normalized: String) -> String:
	if not notebook.has(normalized):
		var roll := EnchantmentRules.word_hash(normalized, EnchantmentRules.key(game_seed))
		notebook[normalized] = {"base": rules.enchantment_rules.base(roll), "uses": 0}
	return notebook[normalized]["base"]


## Gives a new name to a dragon. Returns "" on success, or the reason for the refusal.
func rename(dragon_id: int, new_name: String) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	if new_name.strip_edges() == "":
		return "O nome não pode ficar vazio."
	dragon.name = new_name.strip_edges()
	return ""


## The Foco (Duelist.STRIKE, BITE, FIRE or FREE) and the Guarda (STRIKE, BITE, FIRE or OPEN) of the next
## fights of a dragon, until the player changes them. Returns "" on success, or the reason for the refusal.
func set_fight_choice(dragon_id: int, focus: int, guard: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	if focus < Duelist.STRIKE or focus > Duelist.FREE or guard < Duelist.STRIKE or guard > Duelist.OPEN:
		return "Escolha um Foco e uma Guarda da lista."
	dragon.focus = focus
	dragon.guard = guard
	return ""


## Replaces the routine of a dragon. steps are TrainingRules.Training values, Routine.REST or Routine.WORK; each rule
## is {"attribute": Routine.Attribute, "comparator": Routine.Comparator, "threshold": int, "action": int}. A new list starts again at
## step 1; new rules alone keep the step. Returns "" on success, or the reason for the refusal.
func set_routine(dragon_id: int, steps: Array[int], routine_rules: Array[Dictionary]) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	var error := Routine.error(steps, routine_rules, rules.routine_max_steps, rules.routine_max_rules)
	if error != "":
		return error
	var routine := dragon.routine
	if routine.steps != steps:
		routine.steps = steps.duplicate()
		routine.next_step = 0
	routine.rules = routine_rules.duplicate(true)
	return ""


## Replaces the meal rules and the "senão" of the routine of a dragon (each rule is {"comparator":
## Routine.Comparator, "threshold": int, "meal": Dragon.Meal}). Returns "" on success, or the reason for the refusal.
func set_meal_routine(dragon_id: int, meal_rules: Array[Dictionary], default_meal: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	var error := Routine.meal_error(meal_rules, default_meal, rules.routine_max_meal_rules)
	if error != "":
		return error
	dragon.routine.meal_rules = meal_rules.duplicate(true)
	dragon.routine.default_meal = default_meal
	return ""


## Saves the list, the rules, the meal rules and the "senão" of a dragon as a new template. Returns "" on success, or the
## reason for the refusal.
func save_template(dragon_id: int, template_name: String) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	if template_name.strip_edges() == "":
		return "O nome não pode ficar vazio."
	templates.append({"name": template_name.strip_edges(), "steps": dragon.routine.steps.duplicate(),
		"rules": dragon.routine.rules.duplicate(true), "meal_rules": dragon.routine.meal_rules.duplicate(true),
		"default_meal": dragon.routine.default_meal})
	return ""


## Copies the list, the rules, the meal rules and the "senão" of a template to a dragon. The list always starts again at step 1.
## Returns "" on success, or the reason for the refusal.
func apply_template(index: int, dragon_id: int) -> String:
	if index < 0 or index >= templates.size():
		return "Este modelo não existe."
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	dragon.routine.steps = templates[index]["steps"].duplicate()
	dragon.routine.rules = templates[index]["rules"].duplicate(true)
	dragon.routine.meal_rules = templates[index]["meal_rules"].duplicate(true)
	dragon.routine.default_meal = templates[index]["default_meal"]
	dragon.routine.next_step = 0
	return ""


## Returns "" on success, or the reason for the refusal.
func rename_template(index: int, new_name: String) -> String:
	if index < 0 or index >= templates.size():
		return "Este modelo não existe."
	if new_name.strip_edges() == "":
		return "O nome não pode ficar vazio."
	templates[index]["name"] = new_name.strip_edges()
	return ""


## The dragons keep their routines. Returns "" on success, or the reason for the refusal.
func delete_template(index: int) -> String:
	if index < 0 or index >= templates.size():
		return "Este modelo não existe."
	templates.remove_at(index)
	return ""


## True from week entry_first_week of a year to the click that passes week entry_last_week of the next
## year. In year 1 the window starts in week 1 (vault/llm/Campeonato.md, Inscrição).
func championship_window_open() -> bool:
	var week_of_year: int = Calendar.date(week)["week_of_year"]
	return week_of_year >= rules.championship_rules.entry_first_week or week_of_year <= rules.championship_rules.entry_last_week


## The season of the open window: the next year from week entry_first_week.
func _window_season() -> int:
	var date := Calendar.date(week)
	return date["year"] + 1 if date["week_of_year"] >= rules.championship_rules.entry_first_week else date["year"]


## The fee of the division of the player. With no position, the player enters in C.
func championship_fee() -> int:
	var fees := rules.championship_rules.entry_fees
	var division := championship.player_division()
	return fees[division if division != -1 else fees.size() - 1]


## Returns "" if the player can make a new entry now, or the reason it cannot.
func championship_entry_block() -> String:
	if championship.divisions.is_empty():
		return "O Campeonato ainda não começou."
	if not championship_window_open():
		return "A inscrição do Campeonato está fechada: ela abre na semana %d e fecha depois da semana %d." % [
			rules.championship_rules.entry_first_week, rules.championship_rules.entry_last_week]
	if championship.player_banned_season == _window_season():
		return "Você ficou nos 2 últimos da Divisão C: não pode se inscrever na temporada %d." % _window_season()
	return ""


## An open window with no entry and a dragon to enter: a pending item and an alert.
func _can_enter_championship() -> bool:
	return championship_entry.is_empty() and not dragons.is_empty() and championship_entry_block() == ""


## Enters a dragon in the Campeonato, or changes the entered dragon. 1 dragon per season. A new entry
## pays the fee; a change in the window, or a substitute after a death, costs nothing.
## Returns "" on success, or the reason for the refusal.
func enter_championship(dragon_id: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	if rules.is_filhote(dragon.age):
		return _filhote_refusal(dragon)
	if championship_entry.get("dragon", -1) == 0:
		# 1 competition per week (vault/llm/Amistoso.md).
		if not friendly_of(dragon_id).is_empty() and not _player_pair(next_friendly_week()).is_empty():
			return "%s está marcado para o próximo Amistoso, numa semana com partida." % dragon.name
		championship_entry["dragon"] = dragon_id
		return ""
	var block := championship_entry_block()
	if block != "":
		return block
	if not championship_entry.is_empty():
		championship_entry["dragon"] = dragon_id
		return ""
	var fee := championship_fee()
	if money < fee:
		return "Dinheiro insuficiente: a taxa é %d e você tem %d." % [fee, money]
	money -= fee
	championship_entry = {"season": _window_season(), "dragon": dragon_id, "fee": fee}
	return ""


## Cancels the entry in the window and gives the fee back. Returns "" on success, or the reason for the refusal.
func cancel_championship_entry() -> String:
	if championship_entry.is_empty():
		return "Você não tem inscrição no Campeonato."
	if not championship_window_open():
		return "Fora da janela de inscrição, a inscrição não pode ser cancelada."
	money += championship_entry["fee"]
	championship_entry = {}
	return ""


## The entered dragon of the season of the tables, or null (no entry, or dead with no substitute).
func _championship_dragon() -> Dragon:
	if championship_entry.get("season", -1) != championship.year:
		return null
	return dragon_of(championship_entry["dragon"])


## The labels [a, b] of the match of the player in the week to play (or in at_week of this season), or []
## with no match.
func _player_pair(at_week := week) -> Array:
	var division := championship.player_division()
	if championship_entry.get("season", -1) != championship.year or division == -1 or not championship.player_in_tables():
		return []
	var table: Array = championship.tables[rules.championship_rules.player_kingdom][division]
	for pair: Array in rules.championship_rules.pairs_of_week(Calendar.date(at_week)["week_of_year"]):
		if table[pair[0]] == Championship.PLAYER or table[pair[1]] == Championship.PLAYER:
			return [table[pair[0]], table[pair[1]]]
	return []


## The match of the player in the week to play: {"opponent": Rival ID}, or {} with no match.
func championship_match() -> Dictionary:
	var pair := _player_pair()
	if pair.is_empty():
		return {}
	return {"opponent": pair[1] if pair[0] == Championship.PLAYER else pair[0]}


## True when the dragon has a competition in the week to play (or in at_week, as the schedule is now). It
## comes before the action of the week, and the dragon cannot have another one (vault/llm/Campeonato.md,
## A semana de partida).
func competes_this_week(dragon_id: int, at_week := week) -> bool:
	var dragon := _championship_dragon()
	if dragon != null and dragon.id == dragon_id and not _player_pair(at_week).is_empty():
		return true
	dragon = _imperial_dragon()
	return dragon != null and dragon.id == dragon_id and not imperial_match(at_week).is_empty()


## The matches of the Campeonato in this week. The entered dragon fights with the state attributes before
## the match; a W.O. (in refusals), or no dragon, is a defeat by W.O. A fight changes the Motivação
## (in motivation_changes, by dragon ID) and the history of encounters. Returns the match of the player:
## [{"week" (of the year), "dragon" (0 = none), "opponent" (Rival ID), "result" (seen from the player),
## "walkover"}], or [].
func _play_championship_week(week_of_year: int, refusals: Array, motivation_changes: Dictionary) -> Array[Dictionary]:
	var has_match := not championship_match().is_empty()
	var dragon := _championship_dragon()
	var player: Duelist = null
	if has_match and dragon == null and week_of_year == rules.championship_rules.last_match_week():
		# The tie break uses the Vitalidade of week 39: with no living dragon, there is none.
		championship.player_vitality = 0.0
	if has_match and dragon != null:
		championship.player_vitality = dragon.vitality()
		if not refusals.has(dragon.id):
			player = dragon.duelist()
			player.stats = rules.state_rules.fight_stats(player.stats, dragon.fatigue, dragon.tension)
	var matches: Array[Dictionary] = []
	for bout: Dictionary in championship.play_week(week_of_year, player):
		if bout["a"] != Championship.PLAYER and bout["b"] != Championship.PLAYER:
			continue
		var opponent: int = bout["b"] if bout["a"] == Championship.PLAYER else bout["a"]
		var result: int = bout["result"] if bout["a"] == Championship.PLAYER else -bout["result"]
		var walkover: bool = bout.get("walkover", false)
		add_match_prestige("championship_" + rules.championship_rules.division_names[
			championship.player_division()].to_lower(), result)
		if not walkover:
			motivation_changes[dragon.id] = motivation_changes.get(dragon.id, 0) \
				+ rules.state_rules.match_motivation(result, dragon.encounter_with(opponent))
			dragon.record_encounter(opponent, result)
			if result == FightRules.X_WINS:
				dragon.wins += 1
		matches.append({"week": week_of_year, "dragon": dragon.id if dragon != null else 0, "opponent": opponent,
			"result": result, "walkover": walkover})
	return matches


## After the matches of week 39: the end of the season, then the prize of the player, the egg of the 1st
## and the placement of the dragon. The entry ends. Returns [{"year", "division", "place" (0 = 1st),
## "prize", "egg" (ID or 0), "dragon" (0 = none)}], or [] when the player was not in the season.
func _end_championship_season() -> Array[Dictionary]:
	var dragon := _championship_dragon()
	_qualify_for_imperial(dragon)
	var place := championship.end_season()
	if championship_entry.get("season", -1) == championship.year:
		championship_entry = {}
	if place.is_empty():
		return []
	var championship_rules := rules.championship_rules
	var prizes: PackedInt32Array = championship_rules.prizes[place["division"]]
	var prize: int = prizes[place["place"]] if place["place"] < prizes.size() else 0
	money += prize
	var egg_id := 0
	if place["place"] == 0:
		egg_id = new_entity_id()
		var egg := _roll_egg(championship_rules.winner_egg_rarities[place["division"]],
			event_seed(game_seed, week, egg_id, "championship_egg"), "championship")
		egg.id = egg_id
		egg.conceive()
		eggs.append(egg)
	if dragon != null:
		dragon.placements.append({"competition": "championship", "year": championship.year,
			"division": place["division"], "place": place["place"]})
	return [{"year": championship.year, "division": place["division"], "place": place["place"], "prize": prize,
		"egg": egg_id, "dragon": dragon.id if dragon != null else 0}]


## After the matches of week 39, before the end of the season: the Imperial of the next year. A player
## in the 2 first of A goes to it with the entered dragon (0 when it died with no substitute).
func _qualify_for_imperial(dragon: Dragon) -> void:
	imperial = Imperial.of_season(championship)
	if imperial.is_complete() and imperial.qualified.any(func(ids: Array) -> bool: return ids.has(Championship.PLAYER)):
		imperial_entry = {"year": imperial.year, "dragon": dragon.id if dragon != null else 0}


## The dragon of the player in the Imperial, or null (not in it, or dead with no substitute).
func _imperial_dragon() -> Dragon:
	return dragon_of(imperial_entry["dragon"]) if not imperial_entry.is_empty() else null


## The match of the player in the Imperial in the week to play (or in at_week, as the bracket is now):
## {"match" (0 to 7), "opponent": Rival ID}, or {} with no match.
func imperial_match(at_week := week) -> Dictionary:
	var date := Calendar.date(at_week)
	if imperial_entry.get("year", -1) != date["year"] or imperial.year != date["year"]:
		return {}
	for match: Dictionary in imperial.matches_of_week(date["week_of_year"]):
		if match["a"] == Championship.PLAYER or match["b"] == Championship.PLAYER:
			return {"match": match["match"], "opponent": match["b"] if match["a"] == Championship.PLAYER else match["a"]}
	return {}


## The refusal of a Filhote in a competition (vault/llm/Vida do dragão.md, Fases de idade).
func _filhote_refusal(dragon: Dragon) -> String:
	return "%s é filhote (semana %d de vida): o filhote não luta." % [dragon.name, dragon.age]


## For example "3º lugar" or "eliminado nas quartas".
static func imperial_place_text(place: int) -> String:
	return "eliminado nas quartas" if place == Imperial.QUARTERS_PLACE else "%dº lugar" % (place + 1)


## Chooses the dragon that plays the Imperial after the death of the qualified dragon: any living
## dragon, with no cost. Returns "" on success, or the reason for the refusal.
func choose_imperial_substitute(dragon_id: int) -> String:
	if imperial_entry.get("dragon", -1) != 0:
		return "O Torneio Imperial não precisa de um substituto."
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	if rules.is_filhote(dragon.age):
		return _filhote_refusal(dragon)
	# 1 competition per week (vault/llm/Amistoso.md).
	if not imperial_match(next_friendly_week()).is_empty() and not friendly_of(dragon_id).is_empty():
		return "%s está marcado para o próximo Amistoso, numa semana com partida." % dragon.name
	imperial_entry["dragon"] = dragon_id
	return ""


## The matches of the Imperial in this week. As in the Campeonato, the dragon of the player fights with
## the state attributes before the match; a W.O. (in refusals), or no dragon, is a defeat by W.O. Returns
## the matches of the player, the one place with the result of each match of the player:
## [{"week" (of the year), "match" (0 to 7), "dragon" (0 = none), "opponent" (Rival ID), "result" (FightRules,
## seen from the player), "won" (a draw goes to the Vitalidade, then the seed), "walkover"}], or [].
func _play_imperial_week(week_of_year: int, refusals: Array, motivation_changes: Dictionary) -> Array[Dictionary]:
	if imperial.year != Calendar.date(week)["year"]:
		return []
	var dragon: Dragon = null
	var player: Duelist = null
	var vitality := 0.0
	if not imperial_match().is_empty():
		dragon = _imperial_dragon()
	if dragon != null:
		vitality = dragon.vitality()
		if not refusals.has(dragon.id):
			player = dragon.duelist()
			player.stats = rules.state_rules.fight_stats(player.stats, dragon.fatigue, dragon.tension)
	var matches: Array[Dictionary] = []
	for bout: Dictionary in imperial.play_week(week_of_year, player, vitality):
		if bout["a"] != Championship.PLAYER and bout["b"] != Championship.PLAYER:
			continue
		var opponent: int = bout["b"] if bout["a"] == Championship.PLAYER else bout["a"]
		var result: int = bout["result"] if bout["a"] == Championship.PLAYER else -bout["result"]
		var walkover: bool = bout.get("walkover", false)
		# The prestige follows the fight: a draw won by the Vitalidade or the seed changes nothing.
		add_match_prestige("imperial", result)
		if not walkover:
			motivation_changes[dragon.id] = motivation_changes.get(dragon.id, 0) \
				+ rules.state_rules.match_motivation(result, dragon.encounter_with(opponent))
			dragon.record_encounter(opponent, result)
			if result == FightRules.X_WINS:
				dragon.wins += 1
		matches.append({"week": week_of_year, "match": bout["match"], "dragon": dragon.id if dragon != null else 0,
			"opponent": opponent, "result": result, "won": bout["winner"] == Championship.PLAYER, "walkover": walkover})
	return matches


## When the last match of the player is played: the prize, the egg of the 1st and the placement of the
## dragon. The participation ends. Returns [{"year", "place" (0 = 1st, Imperial.QUARTERS_PLACE = out in the
## quarters), "prize", "egg" (ID or 0), "dragon" (0 = none)}], or [].
func _end_imperial_participation() -> Array[Dictionary]:
	if imperial_entry.get("year", -1) != imperial.year:
		return []
	var place := imperial.place_of(Championship.PLAYER)
	if place == -1:
		return []
	var dragon := _imperial_dragon()
	var prizes := rules.championship_rules.imperial_prizes
	var prize: int = prizes[place] if place < prizes.size() else 0
	money += prize
	var egg_id := 0
	if place == 0:
		egg_id = new_entity_id()
		var egg := _roll_egg(rules.championship_rules.imperial_winner_egg_rarity,
			event_seed(game_seed, week, egg_id, "imperial_egg"), "imperial")
		egg.id = egg_id
		egg.conceive()
		eggs.append(egg)
	if dragon != null:
		# The Imperial has no division: 0.
		dragon.placements.append({"competition": "imperial", "year": imperial.year, "division": 0, "place": place})
	imperial_entry = {}
	return [{"year": imperial.year, "place": place, "prize": prize, "egg": egg_id, "dragon": dragon.id if dragon != null else 0}]


## The prestige of 1 match of a dragon of the player: a win adds the value of the competition, a defeat
## (also by W.O.) takes it, a draw changes nothing (vault/llm/Prestígio.md). competition is a key of
## rules.prestige_values; result is FightRules, seen from the player.
func add_match_prestige(competition: String, result: int) -> void:
	prestige = clampi(prestige + result * rules.prestige_values[competition], 0, rules.max_prestige)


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


## True when the week to play has an Amistoso (vault/llm/Amistoso.md).
func is_friendly_week() -> bool:
	return rules.friendly_weeks.has(Calendar.date(week)["week_of_year"])


## The absolute week of the next Amistoso: this week, or a later one. 0 when friendly_weeks has no
## valid week of the year.
func next_friendly_week() -> int:
	for next in range(week, week + Calendar.WEEKS_PER_YEAR):
		if rules.friendly_weeks.has(Calendar.date(next)["week_of_year"]):
			return next
	return 0


## The opponent of this dragon in the next Amistoso, with the values of now: the Rival of the Reino do
## Leste with the smallest |V_R − V_J| ÷ V_J + |MR_R − MR_J| ÷ MR_J (V = Vitalidade, MR = mean of the 3
## resistances). The seed of the week of the Amistoso decides a tie. null with no Rival. Before that week
## it is the probable opponent; the opponent is chosen at the start of the week.
func friendly_opponent(dragon_id: int) -> Rival:
	var dragon := dragon_of(dragon_id)
	var kingdom := rules.championship_rules.player_kingdom
	if dragon == null or championship.divisions.size() <= kingdom:
		return null
	var player := dragon.duelist()
	var vitality := FightRules.vitality(player)
	var resistance := _mean(player.resistances)
	var tie_seed := event_seed(game_seed, next_friendly_week(), dragon_id, "friendly_opponent")
	var best: Rival = null
	var best_distance := 0.0
	var best_tie := 0
	for ids: Array in championship.divisions[kingdom]:
		for id: int in ids:
			if id == Championship.PLAYER:
				continue
			var rival: Rival = championship.rivals[id]
			var duelist := rival.duelist(rules.championship_rules.rival_age)
			var distance := absf(FightRules.vitality(duelist) - vitality) / vitality \
				+ absf(_mean(duelist.resistances) - resistance) / resistance
			var tie := event_seed(tie_seed, 0, id, "tie")
			if best == null or distance < best_distance or (distance == best_distance and tie > best_tie):
				best = rival
				best_distance = distance
				best_tie = tie
	return best


## Marks a dragon for the next Amistoso (not for a later one), and pays the bet now. In the week of the
## Amistoso the opponent is chosen now. Returns "" on success, or the reason for the refusal.
func enter_friendly(dragon_id: int, bet: int) -> String:
	var dragon := dragon_of(dragon_id)
	if dragon == null:
		return "Este dragão não está no rancho."
	# 1 competition per dragon per week (vault/llm/Amistoso.md). The match is not the action of the
	# week, so a conception can come with it (vault/llm/Treino semanal.md, Ordem da semana (v0.5)).
	if next_friendly_week() == 0:
		return "Não há semana de Amistoso no calendário."
	var friendly_age := dragon.age + next_friendly_week() - week
	if rules.is_filhote(friendly_age):
		return "%s ainda é filhote na semana do Amistoso (semana %d de vida): o filhote não luta." % [dragon.name, friendly_age]
	if not friendly_of(dragon_id).is_empty():
		return "Este dragão já está marcado para o próximo Amistoso."
	if competes_this_week(dragon_id, next_friendly_week()):
		return "Este dragão tem uma partida de competição na semana do próximo Amistoso."
	if bet < 1 or bet > money:
		return "A aposta vai de 1 até todo o seu dinheiro (%d)." % money
	if friendly_opponent(dragon_id) == null:
		return "O Reino do Leste não tem Rival para o Amistoso."
	money -= bet
	friendlies.append({"dragon": dragon_id, "bet": bet})
	if is_friendly_week():
		_choose_friendly_opponent(friendlies[-1])
	return ""


## Cancels the mark of this dragon and gives the bet back. The player can cancel until the click that
## passes the week before the Amistoso. Returns "" on success, or the reason for the refusal.
func cancel_friendly(dragon_id: int) -> String:
	var friendly := friendly_of(dragon_id)
	if friendly.is_empty():
		return "Este dragão não está marcado para o Amistoso."
	if is_friendly_week():
		return "O prazo para cancelar acabou: ele vai até a semana anterior ao Amistoso."
	money += friendly["bet"]
	friendlies.erase(friendly)
	return ""


## With no opponent (no Rival in the Leste), the mark ends and the bet comes back.
func _choose_friendly_opponent(friendly: Dictionary) -> void:
	if friendly.has("rival"):
		return
	var rival := friendly_opponent(friendly["dragon"])
	if rival == null:
		money += friendly["bet"]
		friendlies.erase(friendly)
		return
	friendly["rival"] = rival.id


## The mark of this dragon for the next Amistoso, or {}.
func friendly_of(dragon_id: int) -> Dictionary:
	for friendly in friendlies:
		if friendly["dragon"] == dragon_id:
			return friendly
	return {}


## Plays the Amistosos of the week. The dragon fights with the Fadiga and the Tensão before the match;
## the Rival has no state attributes. A win pays double the bet, a draw gives it back. The
## change of the Motivação goes in the account of the week (in motivation_changes, by dragon ID). A dragon with a Motivação of refusal on
## Sunday loses by W.O.: no fight, and the bet is lost. Returns one result per Amistoso:
## {"dragon", "rival", "bet", "result" (FightRules, seen from the dragon), "payout", "walkover"}.
func _run_friendlies(motivation_changes: Dictionary) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	if not is_friendly_week():
		return results
	for friendly in friendlies:
		if friendly.get("walkover", false):
			results.append({"dragon": friendly["dragon"], "rival": friendly["rival"], "bet": friendly["bet"],
				"result": FightRules.Y_WINS, "payout": 0, "walkover": true})
			add_match_prestige("friendly", FightRules.Y_WINS)
			continue
		var dragon := dragon_of(friendly["dragon"])
		var player := dragon.duelist()
		player.stats = rules.state_rules.fight_stats(player.stats, dragon.fatigue, dragon.tension)
		var rival: Rival = championship.rivals[friendly["rival"]]
		var opponent := rival.duelist(rules.championship_rules.rival_age)
		rival.choose(opponent, player, week, event_seed(game_seed, week, rival.id, "friendly_choice"))
		var result := FightRules.fight(player, opponent, rules.fight_balance)
		FightHistory.record(player, opponent, result, week)
		motivation_changes[dragon.id] = motivation_changes.get(dragon.id, 0) \
			+ rules.state_rules.match_motivation(result, dragon.encounter_with(rival.id))
		dragon.record_encounter(rival.id, result)
		var payout: int = {FightRules.X_WINS: 2, FightRules.DRAW: 1, FightRules.Y_WINS: 0}[result] * friendly["bet"]
		money += payout
		add_match_prestige("friendly", result)
		results.append({"dragon": dragon.id, "rival": rival.id, "bet": friendly["bet"], "result": result,
			"payout": payout, "walkover": false})
	friendlies.clear()
	return results


static func _mean(values: Array[float]) -> float:
	var total := 0.0
	for value in values:
		total += value
	return total / values.size()


## Runs the decided action of each dragon (in the order of dragons). The gain uses states: the
## [Fadiga, Tensão, Motivação, Fome] of the start of the week, by dragon ID. Returns one entry per dragon:
## {"dragon", "action", "gains"}; a rest has 6 zero gains. A work has 6 zero gains and "money", the money it gave.
func _run_actions(decided: Array[int], states: Dictionary) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for i in dragons.size():
		var dragon := dragons[i]
		var gains: Array[int] = [0, 0, 0, 0, 0, 0]
		if decided[i] >= 0:
			gains = _training_gains(dragon, decided[i], states[dragon.id])
		for stat in gains.size():
			dragon.stats[stat] += gains[stat]
		entries.append({"dragon": dragon.id, "action": decided[i], "gains": gains})
		if decided[i] == Routine.WORK:
			money += rules.work_money
			entries[-1]["money"] = rules.work_money
	return entries


func _training_gains(dragon: Dragon, training: int, state: Array[int]) -> Array[int]:
	var bonus: Array[float] = []
	for stat in TrainingRules.Stat.size():
		bonus.append(dragon.bonus(stat))
	var factor := rules.training_rules.general_factor(state[StateRules.FATIGUE], state[StateRules.TENSION],
		state[StateRules.MOTIVATION], state[StateRules.HUNGER])
	return rules.training_rules.gains(training, dragon.stats, bonus, factor, FightRules.age_factor(dragon.age))


## The Fadiga and Tensão that got to the alert value in this week. start has the [Fadiga, Tensão, Fome]
## of each dragon ID at the start of the week. A dragon born this week has no start.
func _limits_reached(start: Dictionary) -> Array[Dictionary]:
	var limits: Array[Dictionary] = []
	for dragon in dragons:
		if not start.has(dragon.id):
			continue
		if dragon.fatigue >= rules.alert_fatigue and start[dragon.id][0] < rules.alert_fatigue:
			limits.append({"dragon": dragon.id, "attribute": Routine.Attribute.FATIGUE, "value": dragon.fatigue})
		if dragon.tension >= rules.alert_tension and start[dragon.id][1] < rules.alert_tension:
			limits.append({"dragon": dragon.id, "attribute": Routine.Attribute.TENSION, "value": dragon.tension})
	return limits


## The Fome that got to the alert value in this week: {"dragon", "value"} each.
func _hunger_limits_reached(start: Dictionary) -> Array[Dictionary]:
	var limits: Array[Dictionary] = []
	var alert := rules.state_rules.alert_hunger
	for dragon in dragons:
		if start.has(dragon.id) and dragon.hunger >= alert and start[dragon.id][2] < alert:
			limits.append({"dragon": dragon.id, "value": dragon.hunger})
	return limits


## At the start of the week, a dragon with a Motivação of refusal rests by force: its conception mark
## of this week ends (vault/llm/Atributos de estado.md, Motivação). Returns the IDs of the dragons that refuse.
func _refuse_actions() -> Array[int]:
	var refusals: Array[int] = []
	for dragon in dragons:
		if not rules.state_rules.refuses_action(dragon.motivation):
			continue
		refusals.append(dragon.id)
		conceptions.erase(conception_of(dragon.id))
	return refusals


## Monday to Saturday: each dragon that had an action this week gets the values before the match, with
## the meal its routine chooses with the Fome of the start of the week (vault/llm/Atributos de estado.md,
## A conta da semana). The payment of the meal comes at the end of the week (see _feed_dragons).
func _prepare_for_matches(actions: Array) -> void:
	for entry: Dictionary in actions:
		var dragon := dragon_of(entry["dragon"])
		var state := rules.state_rules.before_match([dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger],
			_state_action(entry["action"]), dragon.routine.meal_for(dragon.hunger))
		dragon.fatigue = state[StateRules.FATIGUE]
		dragon.tension = state[StateRules.TENSION]
		dragon.motivation = state[StateRules.MOTIVATION]
		dragon.hunger = state[StateRules.HUNGER]


## On Sunday, a dragon with a Motivação of refusal loses its match or Amistoso of this week by W.O., with
## no fight and no bet back. Returns the IDs of these dragons.
func _sunday_walkovers() -> Array[int]:
	var walkovers: Array[int] = []
	for dragon in dragons:
		if not rules.state_rules.refuses_action(dragon.motivation):
			continue
		walkovers.append(dragon.id)
		if is_friendly_week() and not friendly_of(dragon.id).is_empty():
			friendly_of(dragon.id)["walkover"] = true
	return walkovers


## Each dragon that had an action this week pays its meal, in the order of the actions, and then the
## effects of its matches enter its state attributes (vault/llm/Atributos de estado.md). The routine
## chose the meal with the Fome of the start of the week (starts, by dragon ID, as in _run_actions).
## A dragon whose meal the money cannot pay has no meal in this week: it pays nothing, and its Fome
## has no meal (decision of Daniel, v0.4); the money never goes below 0. motivation_changes has the change
## of the matches of the week by dragon ID; a dragon with a key fought a match. Returns the IDs of the
## dragons whose meal was not paid.
func _feed_dragons(actions: Array, motivation_changes: Dictionary, starts: Dictionary) -> Array[int]:
	var state_rules := rules.state_rules
	var falls: Array[int] = []
	for entry: Dictionary in actions:
		var dragon := dragon_of(entry["dragon"])
		if dragon == null:
			continue
		var start: Array = starts[dragon.id]
		var meal := dragon.routine.meal_for(start[StateRules.HUNGER])
		var cost := state_rules.meal_costs[meal]
		if money < cost:
			falls.append(dragon.id)
			dragon.hunger = state_rules.before_match(start, _state_action(entry["action"]), StateRules.NO_MEAL)[StateRules.HUNGER]
			cost = 0
		money -= cost
		if motivation_changes.has(dragon.id):
			var state := state_rules.after_match([dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger],
				motivation_changes[dragon.id])
			dragon.fatigue = state[StateRules.FATIGUE]
			dragon.tension = state[StateRules.TENSION]
			dragon.motivation = state[StateRules.MOTIVATION]
			dragon.hunger = state[StateRules.HUNGER]
	return falls


## In the first week of each month, after the meals, the game charges the gasto administrativo. With
## too little money it charges what there is: the money never goes below 0 (vault/llm/Economia.md).
## Returns the money paid.
func _charge_admin_fee(week_of_year: int) -> int:
	if (week_of_year - 1) % Calendar.WEEKS_PER_MONTH != 0:
		return 0
	var fee := mini(rules.admin_fee, money)
	money -= fee
	return fee


## A dragon with the Fome of starvation at the end of the week dies. Returns the IDs of the dead.
func _starve() -> Array[int]:
	var deaths: Array[int] = []
	for dragon: Dragon in dragons.duplicate():
		if dragon.hunger >= rules.state_rules.starvation_hunger:
			_bury(dragon)
			deaths.append(dragon.id)
	return deaths


## The dragon goes to the memorial and leaves the ranch. Its entry in the Campeonato waits for a
## substitute, with no fee back (vault/llm/Campeonato.md, Inscrição). Its bet of the Amistoso comes back.
func _bury(dragon: Dragon) -> void:
	memorial.append({"id": dragon.id, "name": dragon.name, "stats": dragon.stats.duplicate(),
		"wins": dragon.wins, "placements": dragon.placements.duplicate(true)})
	if championship_entry.get("dragon", 0) == dragon.id:
		championship_entry["dragon"] = 0
	if imperial_entry.get("dragon", 0) == dragon.id:
		imperial_entry["dragon"] = 0
	# The mark for the Amistoso ends, and the bet comes back (vault/llm/Amistoso.md).
	var friendly := friendly_of(dragon.id)
	if not friendly.is_empty():
		money += friendly["bet"]
		friendlies.erase(friendly)
	dragons.erase(dragon)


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
		_bury(dragon)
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


## Replaces every egg in the shop, with the rarity of the prestige of now. Each position has its own seed.
func _refresh_shop() -> void:
	shop.clear()
	var rarity := rules.shop_rarity_at(prestige)
	for position in rules.shop_size:
		shop.append(_roll_egg(rarity, event_seed(game_seed, week, position, "shop"), "shop"))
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
		"notebook": notebook.duplicate(true),
		"memorial": memorial.duplicate(true),
		"conceptions": conceptions.duplicate(true),
		"championship_entry": championship_entry.duplicate(),
		"friendlies": friendlies.duplicate(true),
		"championship": championship.to_dict(),
		"imperial": imperial.to_dict(),
		"imperial_entry": imperial_entry.duplicate(),
		"templates": templates.duplicate(true),
		"prestige": prestige,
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
	var words: Variant = data.get("notebook", {})
	if not (words is Dictionary and words.values().all(func(entry: Variant) -> bool:
			return entry is Dictionary and entry.get("base") is String and _is_whole_number(entry.get("uses")))):
		return "O caderno de palavras está incompleto."
	# A save from before the memorial has no "memorial": it reads as an empty memorial.
	if not _is_list_of(data.get("memorial", []), _is_memorial_record):
		return "O campo \"memorial\" não é uma lista de registros completos."
	# A save from before the breeding has no "conceptions".
	if not _is_list_of(data.get("conceptions", []), _is_conception):
		return "O campo \"conceptions\" não é uma lista de pares."
	# A version 3 save from before the Campeonato has no "championship_entry".
	var entry: Variant = data.get("championship_entry", {})
	if not (entry is Dictionary and (entry.is_empty() or _has_whole_numbers(entry, ["season", "dragon", "fee"]))):
		return "A inscrição do Campeonato está incompleta."
	# A game dict with no "friendlies" (as the old saves of the migration tests) has no Amistoso.
	# A mark has no "rival" before the week of the Amistoso.
	if not _is_list_of(data.get("friendlies", []), func(friendly: Variant) -> bool:
			return _has_whole_numbers(friendly, ["dragon", "bet"]) and _is_whole_number(friendly.get("rival", 0)) \
				and friendly.get("walkover", false) is bool):
		return "O campo \"friendlies\" não é uma lista de Amistosos completos."
	if not _is_list_of(data.get("templates"), func(template: Variant) -> bool:
			return template is Dictionary and template.get("name") is String and _is_routine_lists(template)):
		return "O campo \"templates\" não é uma lista de modelos completos."
	var imperial_entry: Variant = data.get("imperial_entry", {})
	if not (imperial_entry is Dictionary and (imperial_entry.is_empty() or _has_whole_numbers(imperial_entry, ["year", "dragon"]))):
		return "A participação no Torneio Imperial está incompleta."
	# A game dict with no "prestige" (as the old saves of the migration tests) has prestige 0.
	if not _is_whole_number(data.get("prestige", 0)):
		return "O prestígio não é um número inteiro."
	# A game dict with no "championship" (as the old saves of the migration tests) reads as an empty one.
	if data.has("championship"):
		var error := Championship.dict_error(data["championship"])
		if error != "":
			return error
	if data.has("imperial"):
		return Imperial.dict_error(data["imperial"])
	return ""


static func _is_conception(pair: Variant) -> bool:
	return _is_list_of(pair, _is_whole_number) and pair.size() == 2


static func _is_memorial_record(record: Variant) -> bool:
	return _has_whole_numbers(record, ["id", "wins"]) and record.get("name") is String \
		and _is_list_of(record.get("placements"), Dragon.is_placement) \
		and _is_list_of(record.get("stats"), _is_whole_number) and record["stats"].size() == TrainingRules.Stat.size()


static func _is_egg(egg: Variant) -> bool:
	if not (_has_whole_numbers(egg, ["id", "sex", "price", "weeks_left"]) and _is_number_text(egg.get("seed"))
			and egg.get("origin") is String):
		return false
	if not (egg.get("enchantment_word", "") is String and egg.get("enchantment_base", "") is String):
		return false
	# A starting egg has no parents, only a genome.
	if egg.get("father") == null and egg.get("mother") == null:
		return Genome.is_valid_text(egg.get("genome"))
	return Genome.is_valid_text(egg.get("father")) and Genome.is_valid_text(egg.get("mother")) \
		and (egg.get("genome") == null or Genome.is_valid_text(egg.get("genome")))


static func _is_dragon(dragon: Variant) -> bool:
	if not (_has_whole_numbers(dragon, ["id", "sex", "age", "wins", "fatigue", "tension",
			"motivation", "hunger"]) and dragon.get("name") is String
			and Genome.is_valid_text(dragon.get("genome")) and _is_list_of(dragon.get("placements"), Dragon.is_placement)):
		return false
	if not _is_list_of(dragon.get("encounters"), func(encounter: Variant) -> bool:
			return _has_whole_numbers(encounter, ["opponent", "last"]) and encounter.get("won") is bool):
		return false
	if not (_is_list_of(dragon.get("stats"), _is_whole_number) and dragon["stats"].size() == TrainingRules.Stat.size()):
		return false
	if not (_is_whole_number(dragon.get("gestation_week", 0)) and _is_whole_number(dragon.get("recovery_weeks", 0))):
		return false
	if dragon.get("pregnancy") != null and not _is_egg(dragon["pregnancy"]):
		return false
	if not (_has_whole_numbers(dragon, ["focus", "guard"]) and int(dragon["focus"]) in range(Duelist.FREE + 1)
			and int(dragon["guard"]) in range(Duelist.OPEN + 1)):
		return false
	if not FightHistory.is_valid(dragon.get("history")):
		return false
	var routine: Variant = dragon.get("routine")
	return routine is Dictionary and _is_routine_lists(routine) and _is_whole_number(routine.get("next_step"))


## A routine or a template has a list with at least 1 step, rules, meal rules and a "senão".
static func _is_routine_lists(routine: Dictionary) -> bool:
	return routine.get("steps") is Array and not routine["steps"].is_empty() and routine.get("rules") is Array \
		and routine.get("meal_rules") is Array and _is_whole_number(routine.get("default_meal")) \
		and int(routine["default_meal"]) in Dragon.Meal.values()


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
	if not _is_list_of(report.get("actions"), func(entry: Variant) -> bool:
			return _has_whole_numbers(entry, ["dragon", "action"]) and _is_list_of(entry.get("gains"), _is_whole_number)):
		return "O relatório não tem as ações da semana."
	if not _is_list_of(report.get("limits"), func(limit: Variant) -> bool:
			return _has_whole_numbers(limit, ["dragon", "attribute", "value"])):
		return "O relatório não tem os limites de Fadiga e Tensão."
	# A version 3 report from before the state attributes or the competitions has none of the lists below.
	if not _is_list_of(report.get("hunger_limits", []), func(limit: Variant) -> bool:
			return _has_whole_numbers(limit, ["dragon", "value"])):
		return "O relatório não tem os limites de Fome."
	if not (_is_list_of(report.get("meal_falls", []), _is_whole_number) and _is_list_of(report.get("refusals", []), _is_whole_number)):
		return "O relatório não tem as refeições sem dinheiro ou as recusas."
	# A report from before the end of life or the breeding has none of these lists.
	for key: String in ["phase_changes", "last_weeks", "deaths", "ranch_eggs"]:
		if not _is_list_of(report.get(key, []), _is_whole_number):
			return "O campo \"%s\" do relatório não é uma lista de dragões." % key
	if not _is_list_of(report.get("championship_matches", []), func(match: Variant) -> bool:
			return _has_whole_numbers(match, ["week", "dragon", "opponent", "result"]) and match.get("walkover") is bool):
		return "O relatório não tem as partidas do Campeonato."
	if not _is_list_of(report.get("championship_end", []), func(end: Variant) -> bool:
			return _has_whole_numbers(end, ["year", "division", "place", "prize", "egg", "dragon"])):
		return "O relatório não tem o fim da temporada do Campeonato."
	if not _is_list_of(report.get("imperial_matches", []), func(match: Variant) -> bool:
			return _has_whole_numbers(match, ["week", "match", "dragon", "opponent", "result"]) \
				and match.get("won") is bool and match.get("walkover") is bool):
		return "O relatório não tem as partidas do Torneio Imperial."
	if not _is_list_of(report.get("imperial_end", []), func(end: Variant) -> bool:
			return _has_whole_numbers(end, ["year", "place", "prize", "egg", "dragon"])):
		return "O relatório não tem o fim da participação no Torneio Imperial."
	if not _is_list_of(report.get("friendlies", []), func(result: Variant) -> bool:
			return _has_whole_numbers(result, ["dragon", "rival", "bet", "result", "payout"]) \
				and result.get("walkover") is bool):
		return "O relatório não tem os resultados de Amistoso completos."
	if not _is_whole_number(report.get("prestige_change", 0)):
		return "A mudança de prestígio do relatório não é um número inteiro."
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
	for word: String in data.get("notebook", {}):
		game.notebook[word] = {"base": data["notebook"][word]["base"], "uses": int(data["notebook"][word]["uses"])}
	for record: Dictionary in data.get("memorial", []):
		game.memorial.append({"id": int(record["id"]), "name": record["name"],
			"stats": record["stats"].map(func(value: Variant) -> int: return int(value)),
			"wins": int(record["wins"]), "placements": Dragon.placements_from(record["placements"])})
	for pair: Array in data.get("conceptions", []):
		game.conceptions.append([int(pair[0]), int(pair[1])])
	var entry: Dictionary = data.get("championship_entry", {})
	if not entry.is_empty():
		game.championship_entry = {"season": int(entry["season"]), "dragon": int(entry["dragon"]), "fee": int(entry["fee"])}
	for friendly: Dictionary in data.get("friendlies", []):
		game.friendlies.append({"dragon": int(friendly["dragon"]), "bet": int(friendly["bet"])})
		if friendly.has("rival"):
			game.friendlies[-1]["rival"] = int(friendly["rival"])
		if friendly.has("walkover"):
			game.friendlies[-1]["walkover"] = friendly["walkover"]
	for template: Dictionary in data["templates"]:
		var routine := Routine.from_dict({"steps": template["steps"], "rules": template["rules"], "next_step": 0,
			"meal_rules": template["meal_rules"], "default_meal": template["default_meal"]})
		game.templates.append({"name": template["name"], "steps": routine.steps, "rules": routine.rules,
			"meal_rules": routine.meal_rules, "default_meal": routine.default_meal})
	game.prestige = int(data.get("prestige", 0))
	if data.has("championship"):
		game.championship = Championship.from_dict(data["championship"], game_rules, game.game_seed)
	game.imperial = Imperial.new(game.championship)
	if data.has("imperial"):
		game.imperial = Imperial.from_dict(data["imperial"], game.championship)
	var imperial_entry: Dictionary = data.get("imperial_entry", {})
	if not imperial_entry.is_empty():
		game.imperial_entry = {"year": int(imperial_entry["year"]), "dragon": int(imperial_entry["dragon"])}
	return game
