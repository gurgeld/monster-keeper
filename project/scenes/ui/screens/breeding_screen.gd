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
		add_label("Concepção marcada nesta semana: %s e %s." % [game.dragon_of(pair[0]).name,
			game.dragon_of(pair[1]).name]).add_theme_color_override("font_color", Color.GOLD)
	var father := add_parent_choice("Pai", Dragon.Sex.MALE, father_id)
	var mother := add_parent_choice("Mãe", Dragon.Sex.FEMALE, mother_id)
	father_id = father.id if father != null else 0
	mother_id = mother.id if mother != null else 0
	if father != null and mother != null:
		var block := game.breeding_block(father.id, mother.id)
		if block == "":
			add_button("Conceber nesta semana", on_conceive.bind(father.id, mother.id))
		else:
			add_label(block).add_theme_color_override("font_color", Color.ORANGE)
	add_button("Voltar", show_week).grab_focus()


## A list of the living dragons of one sex and the full data of the chosen one. Returns the
## chosen dragon, or null when there is none of that sex.
func add_parent_choice(role: String, sex: Dragon.Sex, chosen_id: int) -> Dragon:
	add_label(role, 22)
	var options := game.dragons.filter(func(dragon: Dragon) -> bool: return dragon.sex == sex)
	if options.is_empty():
		add_label("Nenhum dragão %s no rancho." % SEX_NAMES[sex].to_lower())
		return null
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = Components.BUTTON_MIN_HEIGHT
	content.add_child(picker)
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
	add_label("Genoma: %s — %s" % [genome_display(chosen.genome), power_text(chosen.genome)])
	add_label(bonus_text(chosen.genome))
	add_label(resistance_text(chosen.genome))
	var state := breeding_state_text(chosen)
	if state != "":
		add_label(state)
	return chosen


func on_conceive(father: int, mother: int) -> void:
	refusal = game.conceive(father, mother)
	if refusal == "":
		save_now()
	open()
