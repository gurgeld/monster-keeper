## The child genome of 2 parents (vault/llm/Procriação.md, Herança do genoma). No mutation.
class_name Breeding
extends RefCounted

## In the table order of the note. "WHOLE" is the complete genome ("o").
enum Combination {
	X_ALPHA_Y_ALPHA, X_ALPHA_Y_BETA, X_BETA_Y_ALPHA, X_BETA_Y_BETA,
	X_WHOLE_Y_ALPHA, X_WHOLE_Y_BETA, X_ALPHA_Y_WHOLE, X_BETA_Y_WHOLE,
	X_WHOLE_Y_WHOLE,
}
enum Part { ALPHA, BETA, WHOLE }

## Fixed rule (red cells of the spreadsheet), in percent, in the order of Combination.
const WEIGHTS: Array[int] = [16, 16, 16, 16, 8, 8, 8, 8, 4]
## The part of X and the part of Y of each combination.
const PARTS := [
	[Part.ALPHA, Part.ALPHA], [Part.ALPHA, Part.BETA], [Part.BETA, Part.ALPHA], [Part.BETA, Part.BETA],
	[Part.WHOLE, Part.ALPHA], [Part.WHOLE, Part.BETA], [Part.ALPHA, Part.WHOLE], [Part.BETA, Part.WHOLE],
	[Part.WHOLE, Part.WHOLE],
]


static func child_genome(father: Genome, mother: Genome, roll_seed: int) -> Genome:
	return combine(father, mother, roll_combination(roll_seed))


static func roll_combination(roll_seed: int) -> Combination:
	var rng := RandomNumberGenerator.new()
	rng.seed = roll_seed
	var roll := rng.randi_range(0, 99)
	for combination in WEIGHTS.size():
		roll -= WEIGHTS[combination]
		if roll < 0:
			return combination as Combination
	return Combination.X_WHOLE_Y_WHOLE


static func combine(father: Genome, mother: Genome, combination: Combination) -> Genome:
	return _part(father, PARTS[combination][0]).union(_part(mother, PARTS[combination][1]))


static func _part(genome: Genome, part: Part) -> Genome:
	match part:
		Part.ALPHA:
			return genome.alpha()
		Part.BETA:
			return genome.beta()
	return genome
