## The definitions of the terms the UI shows, for the hints (tooltips). The text is a copy of
## vault/llm/Glossário.md without the "Ver [[...]]" at the end: the exported game does not read the
## vault. When a term of the Glossário changes, change res://data/glossary.tres too.
class_name Glossary
extends Resource

const PATH := "res://data/glossary.tres"

## Term, as the UI writes it → definition.
@export var terms: Dictionary[String, String] = {}


## The definition of a term, or "" if the Glossário does not have it.
static func definition(term: String) -> String:
	return (load(PATH) as Glossary).terms.get(term, "")
