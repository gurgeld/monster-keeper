## The date of an absolute week: year, week of the year, month and season (vault/llm/Calendário.md).
## Only for the display: no game rule changes with the month or the season.
class_name Calendar
extends RefCounted

enum Season { SPRING, SUMMER, AUTUMN, WINTER }
const SEASON_NAMES: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
const WEEKS_PER_YEAR := 52
const WEEKS_PER_MONTH := 4
const WEEKS_PER_SEASON := 13


## Week 1 is week 1 of year 1, month 1 and spring.
static func date(week: int) -> Dictionary:
	var week_of_year := (week - 1) % WEEKS_PER_YEAR + 1
	return {
		"year": (week - 1) / WEEKS_PER_YEAR + 1,
		"week_of_year": week_of_year,
		"month": (week_of_year - 1) / WEEKS_PER_MONTH + 1,
		"season": (week_of_year - 1) / WEEKS_PER_SEASON,
	}


## For example "Ano 2 · Mês 3 · Semana 10 · Primavera".
static func text(week: int) -> String:
	var d := date(week)
	return "Ano %d · Mês %d · Semana %d · %s" % [d["year"], d["month"], d["week_of_year"], SEASON_NAMES[d["season"]]]
