## The sheet of a dragon: its state, its routine, its genome, stats and history
## (vault/Fluxo de telas.md, Ficha).
class_name SheetScreen
extends Screen

## The routine the player edits on the sheet. It goes to the game only with "Salvar rotina".
var draft_steps: Array[int] = []
var draft_rules: Array[Dictionary] = []
var draft_meal_rules: Array[Dictionary] = []
var draft_default_meal: int = Dragon.Meal.NORMAL

## The weeks of the grid of the sheet (vault/llm/Fluxo de telas.md, Ficha do monstro).
const GRID_WEEKS := 12
## The width of the right column (grid and routine) for 1 of the left column.
const RIGHT_COLUMN_RATIO := 1.25


## The plan of the next GRID_WEEKS weeks of a dragon with these steps of the list: [{"week" (absolute), "age" (week
## of life at the start of the week), "action", "events": texts of the matches with entry, the gestation, the phase
## changes and the death}]. Only the list: the rules can change the action in the week, so the grid shows only the
## plan. A changed list starts again at step 1, as Game.set_routine does. The grid ends in the week of the death.
static func week_grid(game: Game, dragon: Dragon, steps: Array[int]) -> Array[Dictionary]:
	var rules := game.rules
	var next_step := dragon.routine.next_step if steps == dragon.routine.steps else 0
	var conceives := not game.conception_of(dragon.id).is_empty()
	var gestation := dragon.gestation_week
	if conceives and game.conception_of(dragon.id)[1] == dragon.id:
		gestation = 1
	var friendly_week := game.next_friendly_week() if not game.friendly_of(dragon.id).is_empty() else 0
	var year: int = Calendar.date(game.week)["year"]
	var grid: Array[Dictionary] = []
	for i in GRID_WEEKS:
		var week := game.week + i
		var age := dragon.age + i
		var action: int
		if rules.is_filhote(age):
			action = Routine.REST
		elif i == 0 and conceives:
			action = Game.CONCEPTION
		else:
			action = steps[next_step]
			next_step = (next_step + 1) % steps.size()
		var events: Array[String] = []
		if Calendar.date(week)["year"] == year and game.competes_this_week(dragon.id, week):
			events.append("Partida de competição")
		if week == friendly_week:
			events.append("Amistoso")
		if gestation > 0 and gestation + i <= rules.gestation_weeks:
			events.append("Gestação %d/%d" % [gestation + i, rules.gestation_weeks])
			if gestation + i == rules.gestation_weeks:
				events.append("Ovo")
		if age + 1 >= rules.life_weeks:
			events.append("Morte")
		elif rules.phase_of(age + 1) != rules.phase_of(age):
			events.append("Fase: %s" % rules.phase_names[rules.phase_of(age + 1)])
		grid.append({"week": week, "age": age, "action": action, "events": events})
		if age + 1 >= rules.life_weeks:
			break
	return grid


## Opens the sheet with a draft equal to the current routine.
func open(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		show_week()
		return
	draft_steps = dragon.routine.steps.duplicate()
	draft_rules = dragon.routine.rules.duplicate(true)
	draft_meal_rules = dragon.routine.meal_rules.duplicate(true)
	draft_default_meal = dragon.routine.default_meal
	draw(dragon_id)


## Draws the sheet and keeps the draft the player is editing: the summary, the state, the stats and the history
## on the left; the grid over the routine on the right, so a change of the routine shows at once above it
## (vault/llm/Fluxo de telas.md, Ficha do monstro). Renomear and Vender at the end.
func draw(dragon_id: int) -> void:
	var dragon := game.dragon_of(dragon_id)
	if dragon == null:
		show_week()
		return
	clear_content()
	show_refusal()
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	content.add_child(columns)
	var left := add_column(columns, "Left")
	var right := add_column(columns, "Right")
	# The grid needs more width than the state bars: its events wrap by word, not letter by letter.
	right.size_flags_stretch_ratio = RIGHT_COLUMN_RATIO

	add_label(dragon.name, 28, left)
	add_label("%s — %s, semana %d de vida — vitórias %d" % [SEX_NAMES[dragon.sex],
		game.rules.phase_names[game.rules.phase_of(dragon.age)], dragon.age, dragon.wins], 16, left)
	var values := HBoxContainer.new()
	values.add_theme_constant_override("separation", 24)
	left.add_child(values)
	Components.set_hint(add_label(power_text(dragon.genome), 16, values), ["Poder"])
	Components.term(values, "Vitalidade %d" % roundi(dragon.vitality()), "Vitalidade")
	for placement: Dictionary in dragon.placements:
		add_label(placement_text(placement), 16, left)
	var breeding := breeding_state_text(dragon)
	if breeding != "":
		Components.set_hint(add_label(breeding, 16, left), ["Gestação"])

	add_label("Estado", 22, left)
	var plan := game.week_plan(dragon_id)
	var played: String = action_name(plan["match"]) + " + " if plan["match"] != 0 else ""
	add_label("Esta semana: %s%s" % [played, action_name(plan["action"])], 16, left)
	add_state_bars(dragon, plan, left)

	add_label("Genoma", 22, left)
	add_label(genome_display(dragon.genome), 16, left)

	add_label("Stats", 22, left)
	Components.term(left, "Vitalidade %d (média dos 6 stats × fator de idade %d%%)" % [roundi(dragon.vitality()),
		roundi(FightRules.age_factor(dragon.age) * 100)], "Vitalidade")
	for stat in STAT_NAMES.size():
		add_label("%s %d — Bônus %d%%" % [STAT_NAMES[stat], dragon.stats[stat], roundi(dragon.bonus(stat) * 100)], 16, left)
	Components.term(left, "Resistências", "Resistência", 22)
	add_label(resistance_text(dragon.genome), 16, left)
	add_history(dragon.name, dragon.history, left)

	add_label("Próximas %d semanas" % GRID_WEEKS, 22, right)
	add_label("Só a lista da rotina: as regras podem mudar a ação na semana.", 14, right)
	var grid := GridContainer.new()
	grid.name = "Grid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	right.add_child(grid)
	fill_grid(grid, dragon)
	add_routine_editor(dragon_id, right, fill_grid.bind(grid, dragon))

	var end_row := HBoxContainer.new()
	content.add_child(end_row)
	var field := LineEdit.new()
	field.text = dragon.name
	field.custom_minimum_size.x = 320
	end_row.add_child(field)
	add_button("Renomear", func() -> void: on_rename(dragon_id, field.text, draw.bind(dragon_id)), end_row)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	end_row.add_child(spacer)
	Components.danger_button(end_row, "Vender por %d" % game.dragon_sale_price(dragon),
		on_sell_dragon.bind(dragon_id, draw.bind(dragon_id)))
	add_button("Voltar", show_week).grab_focus()


## A column of the sheet. The 2 columns share the width.
func add_column(columns: HBoxContainer, column_name: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.name = column_name
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(column)
	return column


## The rows of the grid with the list of the draft: the week of the year, the action and the events.
func fill_grid(grid: GridContainer, dragon: Dragon) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	for entry: Dictionary in week_grid(game, dragon, draft_steps):
		add_label("Semana %d" % Calendar.date(entry["week"])["week_of_year"], 16, grid)
		add_label(action_name(entry["action"]), 16, grid)
		var events := add_label(", ".join(entry["events"]), 16, grid)
		events.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		events.size_flags_horizontal = Control.SIZE_EXPAND_FILL


## The list (up to 8 steps), the rules (up to 3) on Fadiga or Tensão, and the meal rules (up to 3) on
## Fome with the "senão". The game refuses an invalid routine (vault/llm/Treino semanal.md, Semana e rotina).
func add_routine_editor(dragon_id: int, parent: Node, on_steps_changed: Callable) -> void:
	add_label("Rotina", 22, parent)
	add_label("Lista (repete):", 16, parent)
	var action_names: Array[String] = []
	for training in TRAINING_NAMES.size():
		action_names.append(action_name(training))
	action_names.append(action_name(Routine.REST))
	action_names.append(action_name(Routine.WORK))
	for i in draft_steps.size():
		var row := HFlowContainer.new()
		parent.add_child(row)
		add_label("%d." % (i + 1), 16, row)
		add_options(action_names, action_index(draft_steps[i]), row).item_selected.connect(
			func(index: int) -> void:
				draft_steps[i] = index_action(index)
				on_steps_changed.call())
		add_button("Tirar", func() -> void:
			draft_steps.remove_at(i)
			draw(dragon_id), row)
	add_button("+ Passo", func() -> void:
		draft_steps.append(Routine.REST)
		draw(dragon_id), parent)

	add_label("Regras (a primeira verdadeira decide):", 16, parent)
	for i in draft_rules.size():
		var rule := draft_rules[i]
		var row := HFlowContainer.new()
		parent.add_child(row)
		add_label("Se", 16, row)
		add_options(ATTRIBUTE_NAMES, rule["attribute"], row).item_selected.connect(
			func(index: int) -> void: rule["attribute"] = index)
		add_options(Routine.COMPARATOR_TEXTS, rule["comparator"], row).item_selected.connect(
			func(index: int) -> void: rule["comparator"] = index)
		var threshold := SpinBox.new()
		threshold.max_value = Routine.MAX_THRESHOLD
		threshold.value = rule["threshold"]
		threshold.value_changed.connect(func(value: float) -> void: rule["threshold"] = int(value))
		row.add_child(threshold)
		add_label(":", 16, row)
		add_options(action_names, action_index(rule["action"]), row).item_selected.connect(
			func(index: int) -> void: rule["action"] = index_action(index))
		add_button("Tirar", func() -> void:
			draft_rules.remove_at(i)
			draw(dragon_id), row)
	add_button("+ Regra", func() -> void:
		draft_rules.append(game.rules.new_routine_rule())
		draw(dragon_id), parent)

	add_label("Refeição (a primeira regra verdadeira decide, com a Fome depois da partida):", 16, parent)
	var meal_names: Array[String] = []
	for meal in MEAL_NAMES.size():
		meal_names.append("%s (%d por semana)" % [MEAL_NAMES[meal], game.rules.state_rules.meal_costs[meal]])
	for i in draft_meal_rules.size():
		var rule := draft_meal_rules[i]
		var row := HFlowContainer.new()
		parent.add_child(row)
		add_label("Se a Fome for", 16, row)
		add_options(Routine.COMPARATOR_TEXTS, rule["comparator"], row).item_selected.connect(
			func(index: int) -> void: rule["comparator"] = index)
		var threshold := SpinBox.new()
		threshold.min_value = Dragon.MIN_HUNGER
		threshold.max_value = Dragon.MAX_HUNGER
		threshold.value = rule["threshold"]
		threshold.value_changed.connect(func(value: float) -> void: rule["threshold"] = int(value))
		row.add_child(threshold)
		add_label(":", 16, row)
		add_options(meal_names, rule["meal"], row).item_selected.connect(
			func(index: int) -> void: rule["meal"] = index)
		add_button("Tirar", func() -> void:
			draft_meal_rules.remove_at(i)
			draw(dragon_id), row)
	var else_row := HFlowContainer.new()
	parent.add_child(else_row)
	add_label("Senão:", 16, else_row)
	add_options(meal_names, draft_default_meal, else_row).item_selected.connect(
		func(index: int) -> void: draft_default_meal = index)
	add_button("+ Regra de refeição", func() -> void:
		draft_meal_rules.append(game.rules.new_meal_rule())
		draw(dragon_id), parent)
	add_button("Salvar rotina", func() -> void: on_save_routine(dragon_id), parent)
	add_template_editor(dragon_id, parent)


## Saved routines: a copy of the list, the rules and the meal, with a name (vault/llm/Treino semanal.md, Rotina salva).
func add_template_editor(dragon_id: int, parent: Node) -> void:
	add_label("Modelos de rotina", 22, parent)
	add_label("O modelo guarda a rotina salva do dragão. Aplicar um modelo copia a lista, as regras e a refeição, e a lista recomeça do passo 1.", 16, parent).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var save_row := HFlowContainer.new()
	parent.add_child(save_row)
	var name_field := LineEdit.new()
	name_field.placeholder_text = "Nome do modelo"
	name_field.custom_minimum_size.x = 160
	save_row.add_child(name_field)
	add_button("Salvar como modelo", func() -> void:
		on_template_command(dragon_id, game.save_template(dragon_id, name_field.text), draw), save_row)
	for i in game.templates.size():
		var row := HFlowContainer.new()
		parent.add_child(row)
		var field := LineEdit.new()
		field.text = game.templates[i]["name"]
		field.custom_minimum_size.x = 160
		row.add_child(field)
		add_button("Aplicar", func() -> void: on_template_command(dragon_id, game.apply_template(i, dragon_id), open), row)
		add_button("Renomear", func() -> void: on_template_command(dragon_id, game.rename_template(i, field.text), draw), row)
		add_button("Apagar", func() -> void: on_template_command(dragon_id, game.delete_template(i), draw), row)


## Saves after a template command, then redraws the sheet. Only "Aplicar" uses open, which
## resets the draft to the new routine; the others keep the draft the player is editing.
func on_template_command(dragon_id: int, result: String, redraw: Callable) -> void:
	refusal = result
	if refusal == "":
		save_now()
	redraw.call(dragon_id)


## Option index of an action: the 7 trainings first, then rest, then work.
func action_index(action: int) -> int:
	if action == Routine.WORK:
		return TRAINING_NAMES.size() + 1
	return TRAINING_NAMES.size() if action == Routine.REST else action


func index_action(index: int) -> int:
	if index == TRAINING_NAMES.size() + 1:
		return Routine.WORK
	return Routine.REST if index == TRAINING_NAMES.size() else index


## Checks the meal first, so a refusal changes nothing.
func on_save_routine(dragon_id: int) -> void:
	refusal = Routine.meal_error(draft_meal_rules, draft_default_meal, game.rules.routine_max_meal_rules)
	if refusal == "":
		refusal = game.set_routine(dragon_id, draft_steps, draft_rules)
	if refusal == "":
		refusal = game.set_meal_routine(dragon_id, draft_meal_rules, draft_default_meal)
	if refusal == "":
		save_now()
	draw(dragon_id)
