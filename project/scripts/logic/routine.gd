## The routine of one dragon: a list of steps that repeats, and rules that can change
## the action of a week (vault/Treino semanal.md, Semana e rotina).
class_name Routine
extends RefCounted

## An action is a TrainingRules.Training, REST or WORK. WORK is −5: Game uses −2 to −4.
const REST := -1
const WORK := -5
enum Attribute { FATIGUE, TENSION }
## How a rule compares the attribute with its value.
enum Comparator { LE, LT, EQ, GE, GT }
## In the order of Comparator.
const COMPARATOR_TEXTS: Array[String] = ["<=", "<", "=", ">=", ">"]
## The top value of a rule: Fadiga and Tensão go from 0 to 100.
const MAX_THRESHOLD := 100

## A new dragon only rests, so nothing happens without a decision of the player.
var steps: Array[int] = [REST]
## Each rule: {"attribute": Attribute, "comparator": Comparator, "threshold": int, "action": int}.
## "If the attribute is (comparator) threshold, do the action."
var rules: Array[Dictionary] = []
## Index of the next step of the list.
var next_step := 0


## The action of the week with these start-of-week values. The first true rule decides;
## with no true rule, the next step of the list. Does not move the list.
func action_for(fatigue: int, tension: int) -> int:
	var rule := _true_rule(fatigue, tension)
	return rule["action"] if not rule.is_empty() else steps[next_step]


## Decides the action of the week and moves the list when the list decided it.
func take_action(fatigue: int, tension: int) -> int:
	var rule := _true_rule(fatigue, tension)
	if not rule.is_empty():
		return rule["action"]
	var action := steps[next_step]
	next_step = (next_step + 1) % steps.size()
	return action


## The actions of the list for the next weeks, with no rules.
func plan(weeks: int) -> Array[int]:
	var actions: Array[int] = []
	for i in weeks:
		actions.append(steps[(next_step + i) % steps.size()])
	return actions


func _true_rule(fatigue: int, tension: int) -> Dictionary:
	for rule in rules:
		var value := fatigue if rule["attribute"] == Attribute.FATIGUE else tension
		if _compare(value, rule["comparator"], rule["threshold"]):
			return rule
	return {}


static func _compare(value: int, comparator: int, threshold: int) -> bool:
	match comparator:
		Comparator.LE:
			return value <= threshold
		Comparator.LT:
			return value < threshold
		Comparator.EQ:
			return value == threshold
		Comparator.GE:
			return value >= threshold
		_:
			return value > threshold


## Returns "" if the list and the rules make a valid routine, or the reason for the refusal.
static func error(new_steps: Array[int], new_rules: Array[Dictionary], max_steps: int, max_rules: int) -> String:
	if new_steps.is_empty():
		return "A lista precisa de pelo menos 1 passo."
	if new_steps.size() > max_steps:
		return "A lista pode ter no máximo %d passos." % max_steps
	if new_rules.size() > max_rules:
		return "A rotina pode ter no máximo %d regras." % max_rules
	if not new_steps.all(_is_action):
		return "Um passo da lista não é um treino, um descanso nem um trabalho."
	for rule in new_rules:
		if not (rule.get("attribute") is int and rule["attribute"] in Attribute.values()):
			return "Uma regra precisa ler a Fadiga ou a Tensão."
		if not (rule.get("comparator") is int and rule["comparator"] in Comparator.values()):
			return "Uma regra precisa de um comparador: <=, <, =, >= ou >."
		if not (rule.get("threshold") is int and rule["threshold"] >= 0 and rule["threshold"] <= MAX_THRESHOLD):
			return "O valor de uma regra precisa ir de 0 a %d." % MAX_THRESHOLD
		if not _is_action(rule.get("action")):
			return "A ação de uma regra não é um treino, um descanso nem um trabalho."
	return ""


static func _is_action(action: Variant) -> bool:
	return action is int and (action == REST or action == WORK or (action >= 0 and action < TrainingRules.Training.size()))


func to_dict() -> Dictionary:
	return {"steps": steps.duplicate(), "rules": rules.duplicate(true), "next_step": next_step}


static func from_dict(data: Dictionary) -> Routine:
	var routine := Routine.new()
	routine.steps.assign(data["steps"].map(func(step: Variant) -> int: return int(step)))
	routine.rules.assign(data["rules"].map(func(rule: Dictionary) -> Dictionary:
		return {"attribute": int(rule["attribute"]), "comparator": int(rule["comparator"]), "threshold": int(rule["threshold"]), "action": int(rule["action"])}))
	routine.next_step = int(data["next_step"])
	return routine
