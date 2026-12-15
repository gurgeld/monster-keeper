## The screen of a Rival: its Poder, Vitalidade, stats and resistances (vault/llm/Rivais.md).
class_name RivalScreen
extends Screen


func open(id: int) -> void:
	var rival: Rival = game.championship.rivals[id]
	clear_content()
	add_label(rival.name, 28)
	var box := Components.card(content)
	Components.term(box, "Temperamento: %s" % RivalChoice.NAMES[rival.temperament], "Temperamento")
	add_rival_summary(rival, box)
	add_history(rival.name, rival.history, box)
	# The Campeonato opens again in the kingdom it showed.
	add_button("Voltar", show_screen.bind("championship")).grab_focus()
