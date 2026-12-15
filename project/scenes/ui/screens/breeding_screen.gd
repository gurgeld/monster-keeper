## Procriação: choose a pair, see the full genomes of the 2 parents and conceive in this week. The
## screen shows nothing about the child (vault/llm/Procriação.md, O que o jogador vê).
class_name BreedingScreen
extends Screen

## The chosen pair. 0 is no dragon. It stays between visits.
var father_id := 0
var mother_id := 0


func open() -> void:
	clear_content()
	add_label(SCREENS["breeding"], 28)
	add_label("A concepção usa a ação desta semana dos 2 pais e não tem custo. O ovo vem depois de %d semanas."
		% game.rules.gestation_weeks).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	show_refusal()
	for pair: Array in game.conceptions:
		Components.kind_label(Components.card(content, Components.Kind.GOOD), "Concepção marcada nesta semana: %s e %s."
			% [game.dragon_of(pair[0]).name, game.dragon_of(pair[1]).name], Components.Kind.GOOD)
	# The 2 parents side by side, to compare the pair.
	var pair_row := HBoxContainer.new()
	content.add_child(pair_row)
	var father := add_parent_choice("Pai", Dragon.Sex.MALE, father_id, parent_panel(pair_row))
	var mother := add_parent_choice("Mãe", Dragon.Sex.FEMALE, mother_id, parent_panel(pair_row))
	father_id = father.id if father != null else 0
	mother_id = mother.id if mother != null else 0
	if father != null and mother != null:
		var block := game.breeding_block(father.id, mother.id)
		if block == "":
			Components.primary_button(content, "Conceber nesta semana", on_conceive.bind(father.id, mother.id))
		else:
			Components.kind_label(Components.card(content, Components.Kind.WARNING), block, Components.Kind.WARNING)
	add_button("Voltar", show_week).grab_focus()


## A list of the living dragons of one sex and the full data of the chosen one. Returns the
## chosen dragon, or null when there is none of that sex.
func add_parent_choice(role: String, sex: Dragon.Sex, chosen_id: int, box: VBoxContainer) -> Dragon:
	add_label(role, 22, box)
	var options := game.dragons.filter(func(dragon: Dragon) -> bool: return dragon.sex == sex)
	if options.is_empty():
		add_label("Nenhum dragão %s no rancho." % SEX_NAMES[sex].to_lower(), 16, box)
		return null
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = Components.BUTTON_MIN_HEIGHT
	picker.clip_text = true
	box.add_child(picker)
	var chosen: Dragon = options[0]
	for i in options.size():
		var dragon: Dragon = options[i]
		picker.add_item("%s — semana %d de vida" % [dragon.name, dragon.age], dragon.id)
		if dragon.id == chosen_id:
			chosen = dragon
			picker.select(i)
	picker.item_selected.connect(func(index: int) -> void:
		if sex == Dragon.Sex.MALE:
			father_id = picker.get_item_id(index)
		else:
			mother_id = picker.get_item_id(index)
		open())
	add_label("Genoma: %s — %s" % [genome_display(chosen.genome), power_text(chosen.genome)], 16, box)
	add_label(bonus_text(chosen.genome), 16, box)
	add_label(resistance_text(chosen.genome), 16, box)
	var state := breeding_state_text(chosen)
	if state != "":
		add_label(state, 16, box)
	return chosen


## A card that takes half of the row, for one parent.
func parent_panel(row: HBoxContainer) -> VBoxContainer:
	var box := Components.card(row)
	box.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return box


func on_conceive(father: int, mother: int) -> void:
	refusal = game.conceive(father, mother)
	if refusal == "":
		save_now()
	open()
