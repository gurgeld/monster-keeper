## The kind of each item of the week report: good, warning, danger or neutral (spec #115). It gives the
## colour of the card of the item. It has no game rules: it only reads the report.
class_name ReportKind
extends RefCounted

const GOOD_KEYS: Array[String] = ["births", "ranch_eggs"]
const WARNING_KEYS: Array[String] = ["limits", "refusals", "meal_falls", "free_egg"]
const DANGER_KEYS: Array[String] = ["hunger_limits", "deaths"]
## The alerts of "Avançar até um aviso" of these kinds are a danger; the others are a warning.
const DANGER_ALERTS: Array[String] = ["hunger", "death"]


## The kind of 1 entry of the report: key = the key of the report, entry = 1 item of its list, or its value.
## Also "alerts" (1 alert) and "stop" (its value). A season end ("championship_end") needs the rules of the
## Campeonato: a title or a promotion is good, a relegation is a warning. A report read from the save has floats.
static func of(key: String, entry: Variant, rules: ChampionshipRules = null) -> Components.Kind:
	match key:
		"championship_end":
			assert(rules != null, "A season end needs the rules of the Campeonato.")
			var division := int(entry["division"])
			var place := int(entry["place"])
			if place == 0 or (division > 0 and place < rules.promoted_count):
				return Components.Kind.GOOD
			if division < rules.division_names.size() - 1 and place >= rules.competitors_per_division - rules.promoted_count:
				return Components.Kind.WARNING
			return Components.Kind.NEUTRAL
		"imperial_end":
			return Components.Kind.GOOD if int(entry["place"]) == 0 else Components.Kind.NEUTRAL
		"alerts":
			return Components.Kind.DANGER if entry["kind"] in DANGER_ALERTS else Components.Kind.WARNING
		"stop":
			return Components.Kind.WARNING if entry == "empty_ranch" else Components.Kind.NEUTRAL
		# The kind of a match follows its result. The game records a W.O. as a defeat of the player.
		"championship_matches", "friendlies":
			match int(entry["result"]):
				FightRules.X_WINS:
					return Components.Kind.GOOD
				FightRules.DRAW:
					return Components.Kind.NEUTRAL
			return Components.Kind.WARNING
		"imperial_matches":
			# A draw of the Imperial has a winner by the tiebreak.
			return Components.Kind.GOOD if entry["won"] else Components.Kind.WARNING
		"prestige_change":
			return Components.Kind.GOOD if entry > 0 else Components.Kind.WARNING
	if key in GOOD_KEYS:
		return Components.Kind.GOOD
	if key in WARNING_KEYS:
		return Components.Kind.WARNING
	if key in DANGER_KEYS:
		return Components.Kind.DANGER
	return Components.Kind.NEUTRAL
