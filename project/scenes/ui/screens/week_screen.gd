## The Week screen: the report of the last week, the pending items, the dragons and the "Mais" menu
## (vault/Fluxo de telas.md).
class_name WeekScreen
extends Screen

## The time of the fade of the report cards, in seconds. The fade does not block the input.
const FADE_SECONDS := 0.2
## The order of the report cards: the important first (spec #115, story 14). The closed actions of the
## week come after all of them.
const KIND_ORDER: Array[Components.Kind] = [Components.Kind.DANGER, Components.Kind.WARNING, Components.Kind.GOOD,
	Components.Kind.NEUTRAL]
## The rank of the actions of the week: after every kind of KIND_ORDER.
const ACTIONS_RANK := 4

## The cards of the report. They fade in when the Week opens after the player passes weeks.
var report_box: VBoxContainer
var fade_report := false


func open() -> void:
	clear_content()
	add_label(Calendar.text(game.week), 28)
	show_refusal()
	show_save_warnings()
	if game.week == 1 and last_report.is_empty():
		add_welcome_card()

	if not last_report.is_empty():
		Components.set_hint(add_label("O que aconteceu", 22), ["Relatório da semana"])
		# A report read from the save has floats, not ints.
		var last_week := int(last_report.get("last_week", last_report["week"]))
		if last_week == int(last_report["week"]):
			add_label("A semana %d passou." % last_week)
		else:
			add_label("As semanas %d a %d passaram." % [int(last_report["week"]), last_week])
		report_box = VBoxContainer.new()
		content.add_child(report_box)
		for dragon_id: Variant in last_report.get("births", []):
			add_birth_card(int(dragon_id))
		add_report_actions(last_report.get("actions", []))
		for limit: Dictionary in last_report.get("limits", []):
			add_report_line("limits", limit, "%s chegou a %s %d." % [dragon_name(int(limit["dragon"])),
				ATTRIBUTE_NAMES[int(limit["attribute"])], int(limit["value"])])
		for limit: Dictionary in last_report.get("hunger_limits", []):
			add_report_line("hunger_limits", limit, "%s chegou a Fome %d. Com Fome %d, o dragão morre." % [
				dragon_name(int(limit["dragon"])), int(limit["value"]), game.rules.state_rules.starvation_hunger])
		for dragon_id: Variant in last_report.get("refusals", []):
			add_report_line("refusals", dragon_id, "%s estava com Motivação %d no início da semana e recusou a ação: descansou."
				% [dragon_name(int(dragon_id)), game.rules.state_rules.refusal_motivation])
		for dragon_id: Variant in last_report.get("meal_falls", []):
			add_report_line("meal_falls", dragon_id,
				"Sem dinheiro para a refeição de %s: ficou sem comida nesta semana." % dragon_name(int(dragon_id)))
		var admin_fee := int(last_report.get("admin_fee", 0))
		if admin_fee > 0:
			Components.set_hint(add_report_line("admin_fee", admin_fee, "Gasto administrativo: %d." % admin_fee),
				["Gasto administrativo"])
		for match: Dictionary in last_report.get("championship_matches", []):
			add_report_line("championship_matches", match, "Campeonato: %s." % match_text(match))
		for end: Dictionary in last_report.get("championship_end", []):
			add_season_end_card(end)
		for match: Dictionary in last_report.get("imperial_matches", []):
			add_report_line("imperial_matches", match, "Torneio Imperial (%s): %s." % [
				IMPERIAL_MATCH_NAMES[int(match["match"])], imperial_match_text(match)])
		for end: Dictionary in last_report.get("imperial_end", []):
			add_imperial_end_card(end)
		for result: Dictionary in last_report.get("friendlies", []):
			add_report_line("friendlies", result, friendly_result_text(result))
		var prestige_change := int(last_report.get("prestige_change", 0))
		if prestige_change != 0:
			Components.set_hint(add_report_line("prestige_change", prestige_change, "Prestígio: %+d (agora %d)." % [prestige_change, game.prestige]),
				["Prestígio"])
		for dragon_id: Variant in last_report.get("deaths", []):
			add_death_card(int(dragon_id))
		var ranch_eggs: int = last_report.get("ranch_eggs", []).size()
		if ranch_eggs > 0:
			add_report_line("ranch_eggs", ranch_eggs, "%d ovo(s) do rancho foram para os ovos guardados." % ranch_eggs)
		add_report_stop(last_report)
		if last_report.get("shop_refreshed", false):
			add_report_line("shop_refreshed", true, "A loja trocou os ovos.")
		if last_report.get("free_egg", false):
			add_report_line("free_egg", true, "Sem dragão, sem ovo e sem dinheiro: você recebeu um ovo grátis.")
		sort_report()
		if fade_report:
			fade_report = false
			fade_in(report_box)

	Components.set_hint(add_label("Pendências", 22), ["Pendência"])
	for item: Dictionary in game.pending():
		var label := Components.label_button_row(content, item["text"], item["button"], open_pending.bind(item))
		if item.get("highlight", false):
			label.theme_type_variation = &"WarningLabel"

	if not game.dragons.is_empty():
		add_label("Dragões", 22)
	for dragon in game.dragons:
		add_dragon_card(dragon)

	var buttons := HBoxContainer.new()
	content.add_child(buttons)
	Components.primary_button(buttons, "Passar 1 semana", on_advance_week).grab_focus()
	Components.primary_button(buttons, "Avançar até um aviso", on_advance_until_alert)

	add_label("Mais", 22)
	for group: String in MORE_GROUPS:
		add_label(group, 18)
		var more := HFlowContainer.new()
		content.add_child(more)
		for screen: String in MORE_GROUPS[group]:
			add_button(SCREENS[screen], show_screen.bind(screen), more)


## The card of a dragon: name, sex, Poder, Vitalidade, the action of the week, the Ficha button and
## the bars of the state attributes.
func add_dragon_card(dragon: Dragon) -> void:
	var plan := game.week_plan(dragon.id)
	var box := Components.card(content)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 24)
	box.add_child(header)
	add_label(dragon.name, 20, header)
	add_label(SEX_NAMES[dragon.sex], 16, header)
	Components.set_hint(add_label(power_text(dragon.genome), 16, header), ["Poder"])
	Components.term(header, "Vitalidade %d" % roundi(dragon.vitality()), "Vitalidade")
	var played: String = action_name(plan["match"]) + " + " if plan["match"] != 0 else ""
	Components.label_button_row(box, "Esta semana: %s%s" % [played, action_name(plan["action"])], "Ficha",
		show_sheet.bind(dragon.id))
	add_state_bars(dragon, plan, box)


## Opens the screen of a pending item. The routine items open the sheet of the dragon.
func open_pending(item: Dictionary) -> void:
	if item["screen"] == "sheet":
		show_sheet(item["dragon"])
	else:
		show_screen(item["screen"])


## The actions of the week with the gain of each stat, in a closed section the player can open
## (vault/llm/Fluxo de telas.md). A report read from the save has floats, not ints.
func add_report_actions(actions: Array) -> void:
	if actions.is_empty():
		return
	var box := report_card(ReportKind.of("actions", actions))
	box.get_parent().set_meta(&"report_rank", ACTIONS_RANK)
	var lines := VBoxContainer.new()
	lines.visible = false
	var toggle := Button.new()
	toggle.text = "Ações da semana (%d) ▸" % actions.size()
	toggle.custom_minimum_size.y = Components.BUTTON_MIN_HEIGHT
	toggle.pressed.connect(func() -> void:
		lines.visible = not lines.visible
		toggle.text = "Ações da semana (%d) %s" % [actions.size(), "▾" if lines.visible else "▸"])
	box.add_child(toggle)
	box.add_child(lines)
	for entry: Dictionary in actions:
		var action := int(entry["action"])
		var text := "descansou"
		if action == Game.CONCEPTION:
			text = "concebeu"
		elif action == Game.TOURNAMENT:
			text = "jogou a partida do Campeonato"
		elif action == Game.FRIENDLY:
			text = "lutou no Amistoso"
		elif action == Routine.WORK:
			text = "trabalhou: +%d de dinheiro" % int(entry["money"])
		elif action != Routine.REST:
			var gains := PackedStringArray()
			for stat in STAT_NAMES.size():
				if int(entry["gains"][stat]) > 0:
					gains.append("%s +%d" % [STAT_NAMES[stat], int(entry["gains"][stat])])
			text = "treino %s: %s" % [TRAINING_NAMES[action], ", ".join(gains) if not gains.is_empty() else "sem ganho"]
		add_label("%s: %s" % [dragon_name(int(entry["dragon"])), text], 16, lines)


## Why "Avançar até um aviso" stopped: the alerts, the limit of weeks or the empty ranch.
func add_report_stop(report: Dictionary) -> void:
	match report.get("stop", ""):
		"alert":
			# The Avisos stay together, in the place of the most important one.
			var alerts := VBoxContainer.new()
			report_box.add_child(alerts)
			add_label("Avisos", 20, alerts)
			var rank := KIND_ORDER.size()
			for alert: Dictionary in report["alerts"]:
				add_report_line("alerts", alert, alert["text"], alerts)
				rank = mini(rank, KIND_ORDER.find(ReportKind.of("alerts", alert)))
			alerts.set_meta(&"report_rank", rank)
		"limit":
			add_report_line("stop", "limit", "Nenhum aviso em %d semanas." % int(report["weeks"]))
		"empty_ranch":
			add_report_line("stop", "empty_ranch", "O rancho ficou sem dragão e sem ovo em incubação.")


## 1 item of the report in a card with the colour of its kind (ReportKind).
func add_report_line(key: String, entry: Variant, text: String, parent: Node = report_box) -> Label:
	var kind := ReportKind.of(key, entry, game.rules.championship_rules)
	return Components.kind_label(report_card(kind, parent), text, kind)


## A card of the report. Its kind gives its place in the report (sort_report). Returns its column.
func report_card(kind: Components.Kind, parent: Node = report_box) -> VBoxContainer:
	var box := Components.card(parent, kind)
	box.get_parent().set_meta(&"report_rank", KIND_ORDER.find(kind))
	return box


## Puts the cards of the report in the order of KIND_ORDER. Inside a kind, the cards keep their order.
func sort_report() -> void:
	var cards := report_box.get_children()
	var order := {}
	for i in cards.size():
		order[cards[i]] = cards[i].get_meta(&"report_rank") * cards.size() + i
	cards.sort_custom(func(a: Node, b: Node) -> bool: return order[a] < order[b])
	for i in cards.size():
		report_box.move_child(cards[i], i)


## A short fade from transparent. It changes only the look: the cards take clicks at once.
func fade_in(node: CanvasItem) -> void:
	node.modulate.a = 0.0
	node.create_tween().tween_property(node, "modulate:a", 1.0, FADE_SECONDS)


func on_advance_week() -> void:
	last_report = game.advance_week()
	fade_report = true
	# Save before the report shows: if the tab closes now, the report shows on return.
	save_now()
	show_week()


func on_advance_until_alert() -> void:
	last_report = game.advance_until_alert()
	fade_report = true
	# Save before the report shows, as after 1 week.
	save_now()
	show_week()


## The cycle of the game in 3 sentences, for a new game. It goes when the first week passes:
## then the game has a report and the week is not 1. The save does not keep it.
func add_welcome_card() -> void:
	var box := Components.card(content, Components.Kind.GOOD)
	add_label("Bem-vindo ao rancho!", 24, box)
	var dragon := game.rules.starting_dragon_name
	add_label("Cuide da %s: na Ficha, escolha a rotina de treino, descanso e refeição." % dragon, 16, box)
	add_label("Depois de treinar, inscreva %s no Campeonato: as lutas dão prêmios e Prestígio." % dragon, 16, box)
	add_label("Com o dinheiro, compre ovos na Loja ou faça a Procriação, para criar dragões mais fortes.", 16, box)


# --- Cards of the report (vault/Fluxo de telas.md, Nascimento and O que aconteceu) ---

## Big birth card: name, sex, genome and initial stats. The genome shows now for the first time.
func add_birth_card(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		return
	var box := report_card(ReportKind.of("births", dragon_id))
	add_label("Nasceu %s! (%s)" % [dragon.name, SEX_NAMES[dragon.sex]], 24, box)
	var name_row := HBoxContainer.new()
	box.add_child(name_row)
	var field := LineEdit.new()
	field.text = dragon.name
	field.custom_minimum_size.x = 160
	name_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename(dragon.id, field.text, show_week), name_row)
	add_label("Genoma: %s — %s" % [genome_display(dragon.genome), power_text(dragon.genome)], 16, box)
	var stats := PackedStringArray()
	for stat in STAT_NAMES.size():
		stats.append("%s %d" % [STAT_NAMES[stat], dragon.stats[stat]])
	add_label("  ".join(stats), 16, box)


## Big death card: the memorial record of the dragon (vault/Fluxo de telas.md, O que aconteceu).
func add_death_card(dragon_id: int) -> void:
	var record := game.memorial_of(dragon_id)
	if record.is_empty():
		return
	var box := report_card(ReportKind.of("deaths", dragon_id))
	add_label("%s morreu na semana %d de vida." % [record["name"], game.rules.life_weeks], 24, box)
	add_memorial_record(record, box)


## The place, the prize and the egg of the player at the end of the season.
func add_season_end_card(end: Dictionary) -> void:
	var box := report_card(ReportKind.of("championship_end", end, game.rules.championship_rules))
	add_label("Fim da temporada %d do Campeonato: %dº lugar na Divisão %s" % [int(end["year"]), int(end["place"]) + 1,
		game.rules.championship_rules.division_names[int(end["division"])]], 24, box)
	var prize := "Prêmio: %d" % int(end["prize"]) if int(end["prize"]) > 0 else "Sem prêmio."
	if int(end["egg"]) > 0:
		prize += " e um ovo (nos ovos guardados)"
	add_label(prize, 16, box)


## The place, the prize and the egg of the player at the end of the participation.
func add_imperial_end_card(end: Dictionary) -> void:
	var box := report_card(ReportKind.of("imperial_end", end))
	add_label("Torneio Imperial do ano %d: %s" % [int(end["year"]), Game.imperial_place_text(int(end["place"]))], 24, box)
	var prize := "Prêmio: %d" % int(end["prize"]) if int(end["prize"]) > 0 else "Sem prêmio."
	if int(end["egg"]) > 0:
		prize += " e um ovo (nos ovos guardados)"
	add_label(prize, 16, box)


# --- Lines of the report ---

## A match of the player in the week report, for example "Faísca vence Bodari" or "derrota por W.O.".
func match_text(match: Dictionary) -> String:
	var opponent: String = game.championship.rivals[int(match["opponent"])].name \
		if game.championship.rivals.has(int(match["opponent"])) else "Rival %d" % int(match["opponent"])
	if match["walkover"]:
		return "derrota por W.O. contra %s" % opponent
	var dragon := dragon_name(int(match["dragon"]))
	match int(match["result"]):
		FightRules.X_WINS:
			return "%s vence %s" % [dragon, opponent]
		FightRules.Y_WINS:
			return "%s perde para %s" % [dragon, opponent]
	return "%s empata com %s" % [dragon, opponent]


## A match of the player in the week report. A report read from the save has floats, not ints.
func imperial_match_text(match: Dictionary) -> String:
	var opponent := imperial_competitor_name(int(match["opponent"]))
	if match["walkover"]:
		return "derrota por W.O. contra %s" % opponent
	var dragon := dragon_name(int(match["dragon"]))
	if int(match["result"]) == FightRules.DRAW:
		return "%s empata com %s e %s no desempate" % [dragon, opponent, "vence" if match["won"] else "perde"]
	return "%s vence %s" % [dragon, opponent] if match["won"] else "%s perde para %s" % [dragon, opponent]


## A report read from the save has floats, not ints.
func friendly_result_text(result: Dictionary) -> String:
	var rival: Rival = game.championship.rivals.get(int(result["rival"]))
	var text := "Amistoso de %s contra %s: " % [dragon_name(int(result["dragon"])), rival.name if rival else "um Rival"]
	if result["walkover"]:
		return text + "derrota por W.O. Perdeu a aposta de %d." % int(result["bet"])
	match int(result["result"]):
		FightRules.X_WINS:
			return text + "vitória. Recebeu %d." % int(result["payout"])
		FightRules.DRAW:
			return text + "empate. A aposta de %d voltou." % int(result["bet"])
	return text + "derrota. Perdeu a aposta de %d." % int(result["bet"])
