## The short word and the level (bom / atenção / perigo) of a state attribute, for the state bars
## (spec #115, Palavras de estado). It reads the limits of the rules and changes no rule.
class_name StateWords
extends RefCounted

## Motivação at or below this value is "Rebelde". No rule has this limit: it only shows the way to
## the refusal at refusal_motivation (−100).
const REBEL_MOTIVATION := -50


## Returns {"word": String, "kind": Components.Kind}. attribute = StateRules FATIGUE, TENSION,
## MOTIVATION or HUNGER. The word agrees with the sex of the dragon.
static func describe(attribute: int, value: int, sex: Dragon.Sex, rules: GameRules) -> Dictionary:
	var fight := rules.state_rules.fight_threshold
	var female := sex == Dragon.Sex.FEMALE
	match attribute:
		StateRules.FATIGUE:
			return _level(value, fight, rules.alert_fatigue, "Bem", "Cansada" if female else "Cansado",
				"Exausta" if female else "Exausto")
		StateRules.TENSION:
			return _level(value, fight, rules.alert_tension, "Bem", "Tensa" if female else "Tenso",
				"Muito tensa" if female else "Muito tenso")
		StateRules.HUNGER:
			return _level(value, fight, rules.state_rules.alert_hunger, "Satisfeita" if female else "Satisfeito",
				"Com fome", "Faminta" if female else "Faminto")
	if value > 0:
		return {"word": "Animada" if female else "Animado", "kind": Components.Kind.GOOD}
	if value > REBEL_MOTIVATION:
		return {"word": "Desanimada" if female else "Desanimado", "kind": Components.Kind.WARNING}
	return {"word": "Rebelde", "kind": Components.Kind.DANGER}


## Below warning: good; from warning: warning; from danger: danger.
static func _level(value: int, warning: int, danger: int, good_word: String, warning_word: String,
		danger_word: String) -> Dictionary:
	if value >= danger:
		return {"word": danger_word, "kind": Components.Kind.DANGER}
	if value >= warning:
		return {"word": warning_word, "kind": Components.Kind.WARNING}
	return {"word": good_word, "kind": Components.Kind.GOOD}


## The change from the start of the week to the match of the week: "▲12", "▼6", or "" with no change.
static func change_text(start: int, match_value: int) -> String:
	if match_value > start:
		return "▲%d" % (match_value - start)
	if match_value < start:
		return "▼%d" % (start - match_value)
	return ""
