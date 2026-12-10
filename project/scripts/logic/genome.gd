## The set of genes of a dragon (vault/llm/Genoma.md). A gene is a grade (0–2) and a letter (a–i),
## written as 2 characters (ex.: `1h`). The genes are always in the canonical order: grade, then letter.
class_name Genome
extends RefCounted

## a b c: Res. Golpe, Res. Mordida, Res. Fogo. d–i: Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência.
const LETTERS := "abcdefghi"
const RESISTANCE_COUNT := 3
## Intensity of a gene of grade 0, 1, 2.
const INTENSITIES: Array[float] = [0.1, 0.2, 0.4]
const POWER_POINTS: Array[int] = [1, 2, 4]

## Each gene is the code grade × 9 + letter index, sorted. The sort gives the canonical order.
var _codes: Array[int] = []


static func parse(text: String) -> Genome:
	var genome := Genome.new()
	for i in range(0, text.length(), 2):
		genome._add(int(text[i]) * LETTERS.length() + LETTERS.find(text[i + 1]))
	return genome


## True when parse can read the text: pairs of a grade (0–2) and a letter (a–i).
static func is_valid_text(text: Variant) -> bool:
	if not text is String or text.length() % 2 != 0:
		return false
	for i in range(0, text.length(), 2):
		if not text[i] in "012" or not LETTERS.contains(text[i + 1]):
			return false
	return true


func to_text() -> String:
	var text := ""
	for code: int in _codes:
		text += "%d%s" % [code / LETTERS.length(), LETTERS[code % LETTERS.length()]]
	return text


func size() -> int:
	return _codes.size()


## The first ⌈n/2⌉ genes (vault/llm/Genoma.md, Metades α e β).
func alpha() -> Genome:
	return _slice(0, ceili(size() / 2.0))


## The genes after alpha. With 1 gene, beta = alpha.
func beta() -> Genome:
	if size() == 1:
		return alpha()
	return _slice(ceili(size() / 2.0), size())


## The genes of the 2 genomes as a set: a gene in both counts 1 time.
func union(other: Genome) -> Genome:
	var genome := Genome.new()
	for code: int in _codes + other._codes:
		genome._add(code)
	return genome


## The multiplier of the stat of a letter (index in LETTERS). Letters a–c are the resistances:
## 1/(1+sum), the multiplier of the damage taken. The others: 1+sum, the multiplier of training.
func bonus(letter: int) -> float:
	var sum := 0.0
	for code: int in _codes:
		if code % LETTERS.length() == letter:
			sum += INTENSITIES[code / LETTERS.length()]
	if letter < RESISTANCE_COUNT:
		return 1.0 / (1.0 + sum)
	return 1.0 + sum


## (n0 + 2·n1 + 4·n2) / 63. The full genome of 27 genes is 100%.
func power() -> float:
	var points := 0
	for code: int in _codes:
		points += POWER_POINTS[code / LETTERS.length()]
	return points / 63.0


func _slice(from: int, to: int) -> Genome:
	var genome := Genome.new()
	genome._codes = _codes.slice(from, to)
	return genome


func _add(code: int) -> void:
	if not _codes.has(code):
		_codes.append(code)
		_codes.sort()
