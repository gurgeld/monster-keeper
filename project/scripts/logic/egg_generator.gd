## The genome of a fictitious parent (vault/llm/Ovo.md, Gerador de Ovo).
class_name EggGenerator
extends RefCounted

const MAX_GENES_PER_GRADE := 9


## The probability of 0 to 9 genes of a grade: normal density(n − 4.5; mean; deviation), normalized.
static func count_probabilities(rarity: EggRarity, grade: int) -> Array[float]:
	var mean: float = rarity.means[grade]
	var deviation: float = rarity.deviations[grade]
	var densities: Array[float] = []
	var total := 0.0
	for n in MAX_GENES_PER_GRADE + 1:
		var z := (n - MAX_GENES_PER_GRADE / 2.0 - mean) / deviation
		# The factor 1/(deviation·√2π) of the density cancels in the normalization.
		densities.append(exp(-z * z / 2.0))
		total += densities[-1]
	for n in densities.size():
		densities[n] /= total
	return densities


## For each grade, rolls the gene count, then the letters without repetition in the grade.
static func generate(rarity: EggRarity, roll_seed: int) -> Genome:
	var rng := RandomNumberGenerator.new()
	rng.seed = roll_seed
	var text := ""
	for grade in Genome.INTENSITIES.size():
		var count := _roll_count(count_probabilities(rarity, grade), rng.randf())
		var letters := Genome.LETTERS
		for i in count:
			var index := rng.randi_range(0, letters.length() - 1)
			text += "%d%s" % [grade, letters[index]]
			letters = letters.erase(index, 1)
	return Genome.parse(text)


## Inverse CDF, as the spreadsheet (E4): the number of cumulative sums below the roll.
static func _roll_count(probabilities: Array[float], roll: float) -> int:
	var cumulative := 0.0
	var count := 0
	for p: float in probabilities:
		cumulative += p
		if cumulative < roll:
			count += 1
	return mini(count, MAX_GENES_PER_GRADE)
