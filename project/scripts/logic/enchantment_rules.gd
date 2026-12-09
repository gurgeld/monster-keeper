## Enchantment rules (seam 2: pure, no state). The bases and weights live only in
## data/enchantment_rules.tres. Rules come from vault/llm/Encantamento.md.
class_name EnchantmentRules
extends Resource

const WORD_LENGTH := 5
## Upper case accented letters and the letter without the accent.
const ACCENTS := {
	"Á": "A", "À": "A", "Â": "A", "Ã": "A", "Ä": "A",
	"É": "E", "È": "E", "Ê": "E", "Ë": "E",
	"Í": "I", "Ì": "I", "Î": "I", "Ï": "I",
	"Ó": "O", "Ò": "O", "Ô": "O", "Õ": "O", "Ö": "O",
	"Ú": "U", "Ù": "U", "Û": "U", "Ü": "U",
	"Ç": "C", "Ñ": "N", "Ý": "Y",
}
const GROUPS := {"res": "abc", "atq": "def", "esp": "ghi", "gen": Genome.LETTERS}

## The bases: grade + target. The target is a letter (`1h`), a group (`res`, `atq`, `esp`) or `gen`.
@export var bases: PackedStringArray
## The weight of each base (same index). The chance of a base = weight / sum of the weights.
@export var weights: PackedInt32Array


## The word in upper case, without accents. Returns "" if the result is not 5 letters A–Z.
static func normalize_word(word: String) -> String:
	var result := ""
	for character in word.to_upper():
		result += ACCENTS.get(character, character)
	if RegEx.create_from_string("^[A-Z]{%d}$" % WORD_LENGTH).search(result) == null:
		return ""
	return result


## The 9-digit key of the hash. It comes from the game seed, so it does not go in the save.
static func key(game_seed: int) -> int:
	return 100000000 + Game.event_seed(game_seed, 0, 0, "enchantment_key") % 900000000


## The Feistel hash of the spreadsheet (Encantamento!K4): a number in [0, 1). For one key, it is a
## permutation of the 26^5 words. word must be normalized (normalize_word).
static func word_hash(word: String, hash_key: int) -> float:
	const LEFT_SIZE := 32 # 2^5
	const RIGHT_SIZE := 371293 # 13^5
	var x := 0
	for character in word:
		x = x * 26 + character.unicode_at(0) - 65
	# 6 keys of 4 digits that overlap: digits 1–4, 2–5, ..., 6–9.
	var digits := str(hash_key)
	var k: Array[int] = []
	for i in 6:
		k.append(int(digits.substr(i, 4)))
	var left_a := x / RIGHT_SIZE
	var right_a := x % RIGHT_SIZE
	var left_b := (left_a + (right_a * right_a + k[0]) % LEFT_SIZE) % LEFT_SIZE
	var right_b := (right_a + (left_b * k[1] + k[2]) % RIGHT_SIZE) % RIGHT_SIZE
	var left_c := (left_b + (right_b * k[3] + right_b * right_b) % LEFT_SIZE) % LEFT_SIZE
	var right_c := (right_b + (left_c * k[4] + k[5]) % RIGHT_SIZE) % RIGHT_SIZE
	return (left_c * RIGHT_SIZE + right_c) / float(LEFT_SIZE * RIGHT_SIZE)


## The base of a hash number. Inverse CDF, as the spreadsheet (L4): the base after the
## cumulative weights that are below the number.
func base(roll: float) -> String:
	var total := 0
	for weight in weights:
		total += weight
	var cumulative := 0
	var index := 0
	for weight in weights:
		cumulative += weight
		if cumulative < roll * total:
			index += 1
	return bases[mini(index, bases.size() - 1)]


## The genome with the gene of the base (vault/llm/Encantamento.md, Gene). roll_seed (the event
## seed of the egg) chooses the letter when the base does not give it. A base with a letter that
## the genome already has uses the group of the letter. A full group uses any free letter of the
## grade. A full grade changes nothing.
static func apply(genome: Genome, base_code: String, roll_seed: int) -> Genome:
	var grade := base_code[0]
	var target := base_code.substr(1)
	var present := genome.to_text()
	if target.length() == 1 and not _has(present, grade + target):
		return genome.union(Genome.parse(grade + target))
	var group: String = GROUPS.get(target, "")
	if group == "":
		for key_of_group: String in GROUPS:
			if GROUPS[key_of_group].contains(target):
				group = GROUPS[key_of_group]
				break
	var free := _free_letters(present, grade, group)
	if free == "":
		free = _free_letters(present, grade, Genome.LETTERS)
	if free == "":
		return genome
	var rng := RandomNumberGenerator.new()
	rng.seed = roll_seed
	return genome.union(Genome.parse(grade + free[rng.randi_range(0, free.length() - 1)]))


static func _has(genome_text: String, gene: String) -> bool:
	for i in range(0, genome_text.length(), 2):
		if genome_text.substr(i, 2) == gene:
			return true
	return false


static func _free_letters(genome_text: String, grade: String, letters: String) -> String:
	var free := ""
	for letter in letters:
		if not _has(genome_text, grade + letter):
			free += letter
	return free
