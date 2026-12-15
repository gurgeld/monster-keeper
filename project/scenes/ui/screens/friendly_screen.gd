## The Amistoso: the marks for the next Amistoso, and the mark of a dragon and a bet. The player sees
## the opponent (the probable one before the week of the Amistoso) and all its stats before the
## confirmation (vault/llm/Amistoso.md).
class_name FriendlyScreen
extends Screen


## dragon_id, when in the ranch, is the dragon the picker shows.
func open(dragon_id := 0) -> void:
	clear_content()
	add_label(SCREENS["friendly"], 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	var in_week := game.is_friendly_week()
	if game.next_friendly_week() == 0:
		add_label("Não há semana de Amistoso no calendário.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Próximo Amistoso: %s%s." % [Calendar.text(game.next_friendly_week()), " (esta semana)" if in_week else ""])
	add_label("Vitória: recebe o dobro da aposta. Empate: recebe a aposta de volta. Derrota: perde a aposta.")
	if not in_week:
		add_label("O oponente é escolhido no início da semana do Amistoso. Você pode cancelar até a semana anterior.")
	for friendly: Dictionary in game.friendlies:
		var box := Components.card(content)
		var row := HBoxContainer.new()
		box.add_child(row)
		var rival: Rival = game.championship.rivals[friendly["rival"]] if friendly.has("rival") \
			else game.friendly_opponent(friendly["dragon"])
		var opponent := "nenhum Rival no Reino do Leste"
		if rival != null:
			opponent = ("" if friendly.has("rival") else "oponente provável ") + "%s (Vitalidade %d, %s)" % [rival.name,
				rival_vitality(rival), power_text(rival.genome)]
		Components.set_hint(add_wrapping_label("%s contra %s — aposta %d" % [dragon_name(friendly["dragon"]), opponent,
			friendly["bet"]], row), ["Vitalidade", "Rounds2die", "Poder"])
		if not in_week:
			add_button("Cancelar", func() -> void:
				refusal = game.cancel_friendly(friendly["dragon"])
				if refusal == "":
					save_now()
				open(dragon_id), row)
		if rival != null:
			Components.set_hint(add_label(rival_stats_text(rival), 14, box), ["Stat"])
			Components.set_hint(add_label(resistance_text(rival.genome), 14, box), ["Resistência"])
		add_fight_choice(friendly["dragon"], open.bind(dragon_id), box)
		if rival != null:
			add_histories(friendly["dragon"], rival, box)
	var free := game.dragons.filter(func(dragon: Dragon) -> bool: return game.friendly_of(dragon.id).is_empty())
	if free.is_empty():
		add_label("Nenhum dragão livre para o Amistoso.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Novo Amistoso", 22)
	var names: Array[String] = []
	for dragon: Dragon in free:
		names.append(dragon_with_vitality(dragon))
	var index := maxi(free.find(game.dragon_of(dragon_id)), 0)
	var dragon: Dragon = free[index]
	var box := Components.card(content)
	var picker := add_options(names, index, box)
	picker.item_selected.connect(func(selected: int) -> void: open(free[selected].id))
	Components.set_hint(add_label(dragon_stats_text(dragon.stats), 14, box), ["Stat"])
	Components.set_hint(add_label(resistance_text(dragon.genome), 14, box), ["Resistência"])
	add_fight_choice(dragon.id, open.bind(dragon.id))
	var rival := game.friendly_opponent(dragon.id)
	if rival == null:
		add_label("O Reino do Leste não tem Rival para o Amistoso.")
		add_button("Voltar", show_week).grab_focus()
		return
	box = Components.card(content)
	add_label("%s: %s" % ["Oponente" if in_week else "Oponente provável", rival.name], 20, box)
	add_rival_summary(rival, box)
	add_histories(dragon.id, rival)
	var row := HBoxContainer.new()
	content.add_child(row)
	add_label("Aposta:", 16, row)
	var bet := SpinBox.new()
	bet.min_value = 1
	bet.max_value = maxi(game.money, 1)
	row.add_child(bet)
	Components.primary_button(row, "Marcar e pagar", func() -> void:
		refusal = game.enter_friendly(dragon.id, int(bet.value))
		if refusal == "":
			save_now()
		open(dragon.id))
	add_button("Voltar", show_week).grab_focus()


func dragon_stats_text(stats: Array[int]) -> String:
	var parts := PackedStringArray()
	for stat in STAT_NAMES.size():
		parts.append("%s %d" % [STAT_NAMES[stat], stats[stat]])
	return "  ".join(parts)
