## The Week screen: the report of the last week, the pending items, the dragons and the "Mais" menu
## (vault/Fluxo de telas.md).
class_name WeekScreen
extends Screen


func open() -> void:
	clear_content()
	add_label(Calendar.text(game.week), 28)
	show_save_warnings()

	if not last_report.is_empty():
		add_label("O que aconteceu", 22)
		# A report read from the save has floats, not ints.
		var last_week := int(last_report.get("last_week", last_report["week"]))
		if last_week == int(last_report["week"]):
			add_label("A semana %d passou." % last_week)
		else:
			add_label("As semanas %d a %d passaram." % [int(last_report["week"]), last_week])
		for dragon_id: Variant in last_report.get("births", []):
			add_birth_card(int(dragon_id))
		add_report_actions(last_report.get("actions", []))
		for limit: Dictionary in last_report.get("limits", []):
			add_label("%s chegou a %s %d." % [dragon_name(int(limit["dragon"])), ATTRIBUTE_NAMES[int(limit["attribute"])],
				int(limit["value"])]).theme_type_variation = &"WarningLabel"
		for limit: Dictionary in last_report.get("hunger_limits", []):
			add_label("%s chegou a Fome %d. Com Fome %d, o dragão morre." % [dragon_name(int(limit["dragon"])),
				int(limit["value"]), game.rules.state_rules.starvation_hunger]) \
				.theme_type_variation = &"WarningLabel"
		for dragon_id: Variant in last_report.get("refusals", []):
			add_label("%s estava com Motivação %d no início da semana e recusou a ação: descansou."
				% [dragon_name(int(dragon_id)), game.rules.state_rules.refusal_motivation]) \
				.theme_type_variation = &"WarningLabel"
		for dragon_id: Variant in last_report.get("meal_falls", []):
			add_label("Sem dinheiro para a refeição de %s: ficou sem comida nesta semana." % dragon_name(int(dragon_id))) \
				.theme_type_variation = &"WarningLabel"
		var admin_fee := int(last_report.get("admin_fee", 0))
		if admin_fee > 0:
			add_label("Gasto administrativo: %d." % admin_fee)
		for match: Dictionary in last_report.get("championship_matches", []):
			add_label("Campeonato: %s." % match_text(match))
		for end: Dictionary in last_report.get("championship_end", []):
			add_season_end_card(end)
		for match: Dictionary in last_report.get("imperial_matches", []):
			add_label("Torneio Imperial (%s): %s." % [IMPERIAL_MATCH_NAMES[int(match["match"])], imperial_match_text(match)])
		for end: Dictionary in last_report.get("imperial_end", []):
			add_imperial_end_card(end)
		for result: Dictionary in last_report.get("friendlies", []):
			add_label(friendly_result_text(result))
		var prestige_change := int(last_report.get("prestige_change", 0))
		if prestige_change != 0:
			add_label("Prestígio: %+d (agora %d)." % [prestige_change, game.prestige])
		for dragon_id: Variant in last_report.get("deaths", []):
			add_death_card(int(dragon_id))
		var ranch_eggs: int = last_report.get("ranch_eggs", []).size()
		if ranch_eggs > 0:
			add_label("%d ovo(s) do rancho foram para os ovos guardados." % ranch_eggs)
		add_report_stop(last_report)
		if last_report.get("shop_refreshed", false):
			add_label("A loja trocou os ovos.")
		if last_report.get("free_egg", false):
			add_label("Sem dragão, sem ovo e sem dinheiro: você recebeu um ovo grátis.")

	add_label("Pendências", 22)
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
	add_label(power_text(dragon.genome), 16, header)
	add_label("Vitalidade %d" % roundi(dragon.vitality()), 16, header)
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
	var lines := VBoxContainer.new()
	lines.visible = false
	var toggle := Button.new()
	toggle.text = "Ações da semana (%d) ▸" % actions.size()
	toggle.custom_minimum_size.y = Components.BUTTON_MIN_HEIGHT
	toggle.pressed.connect(func() -> void:
		lines.visible = not lines.visible
		toggle.text = "Ações da semana (%d) %s" % [actions.size(), "▾" if lines.visible else "▸"])
	content.add_child(toggle)
	content.add_child(lines)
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
			add_label("Avisos", 20)
			for alert: Dictionary in report["alerts"]:
				add_label(alert["text"]).theme_type_variation = &"WarningLabel"
		"limit":
			add_label("Nenhum aviso em %d semanas." % int(report["weeks"]))
		"empty_ranch":
			add_label("O rancho ficou sem dragão e sem ovo em incubação.")


func on_advance_week() -> void:
	last_report = game.advance_week()
	# Save before the report shows: if the tab closes now, the report shows on return.
	save_now()
	show_week()


func on_advance_until_alert() -> void:
	last_report = game.advance_until_alert()
	# Save before the report shows, as after 1 week.
	save_now()
	show_week()


# --- Cards of the report (vault/Fluxo de telas.md, Nascimento and O que aconteceu) ---

## Big birth card: name, sex, genome and initial stats. The genome shows now for the first time.
func add_birth_card(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		return
	var box := Components.card(content)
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
	var box := Components.card(content)
	add_label("%s morreu na semana %d de vida." % [record["name"], game.rules.life_weeks], 24, box)
	add_memorial_record(record, box)


## The place, the prize and the egg of the player at the end of the season.
func add_season_end_card(end: Dictionary) -> void:
	var box := Components.card(content)
	add_label("Fim da temporada %d do Campeonato: %dº lugar na Divisão %s" % [int(end["year"]), int(end["place"]) + 1,
		game.rules.championship_rules.division_names[int(end["division"])]], 24, box)
	var prize := "Prêmio: %d" % int(end["prize"]) if int(end["prize"]) > 0 else "Sem prêmio."
	if int(end["egg"]) > 0:
		prize += " e um ovo (nos ovos guardados)"
	add_label(prize, 16, box)


## The place, the prize and the egg of the player at the end of the participation.
func add_imperial_end_card(end: Dictionary) -> void:
	var box := Components.card(content)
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
