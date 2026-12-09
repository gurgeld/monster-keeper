# Run with: godot --headless --path project --script res://tests/test_runner.gd
extends SceneTree

const BREED_PATHS: Array[String] = [
	"res://data/breeds/tatuco.tres",
	"res://data/breeds/vulpi.tres",
	"res://data/breeds/runoxa.tres",
]
const RULES_PATH := "res://data/rules.tres"
const SEEDS_TO_CHECK := 200
const EPSILON := 0.0001

var passed := 0
var failed := 0


func _initialize() -> void:
	var tests: Array[String] = [
		"test_breeds_follow_balance_rules",
		"test_parents_alleles_vary_within_10_percent",
		"test_same_egg_seed_gives_same_egg_and_monster",
		"test_child_gets_one_allele_from_each_parent",
		"test_initial_stats_vary_within_10_percent",
		"test_egg_price_follows_quality",
		"test_word_validation",
		"test_same_word_gives_same_effect",
		"test_word_depends_on_save_seed",
		"test_word_effect_rules",
		"test_word_sum_distribution",
		"test_training_gain_uses_growth_rate",
		"test_fatigue_reduces_gain",
		"test_fatigue_stays_between_0_and_100",
		"test_stats_cap_at_999",
		"test_grade_letters",
		"test_breed_battle_data_follows_rules",
		"test_same_fight_seed_gives_same_result_and_log",
		"test_battle_life_is_stat_plus_90",
		"test_fight_log_names_the_skill_used",
		"test_type_multipliers",
		"test_guard_cancels_weakness",
		"test_skipped_action_counts_for_cooldown",
		"test_battle_stops_at_600_ticks",
		"test_10_percent_stronger_wins_mirror",
		"test_favored_breed_wins_with_equal_training",
		"test_most_fights_last_9_to_30_actions",
		"test_new_game_starts_at_week_1",
		"test_advance_week_has_no_end",
		"test_first_pending_is_buy_an_egg",
		"test_entity_ids_are_unique",
		"test_event_seed",
		"test_same_seed_and_commands_give_same_state",
		"test_save_round_trip",
		"test_aspect_data",
		"test_fictitious_parent_aspects_never_repeat_or_oppose",
		"test_shop_has_5_eggs_and_refreshes_every_4_weeks",
		"test_same_seed_gives_same_shop",
		"test_shop_eggs_use_shop_allele_range",
		"test_buy_egg",
		"test_buy_egg_refused_without_money",
		"test_sell_egg_gives_20_percent",
		"test_sell_last_egg_without_monster_is_refused",
		"test_pending_buy_egg_turns_off_with_an_egg",
		"test_free_egg_only_in_design_condition",
		"test_start_incubation",
		"test_start_incubation_refused_without_free_slot",
		"test_start_incubation_refused_with_invalid_word",
		"test_sell_incubating_egg_is_refused",
		"test_adjust_incubation_once_per_week",
		"test_egg_hatches_after_4_weeks",
		"test_only_week_4_decides_incubation_aspect",
		"test_music_pair_is_fixed_per_game",
		"test_word_wear_reduces_strength_by_25_percent",
		"test_study_word_costs_100_and_adds_it_to_the_notebook",
		"test_study_word_refused_with_invalid_word_or_low_money",
		"test_study_known_word_is_refused_without_cost",
		"test_notebook_strength_follows_wear",
		"test_hatched_aspects_never_repeat_or_oppose",
		"test_rename_and_name_roll",
		"test_pending_incubate_and_adjust",
		"test_no_free_egg_with_incubation_or_monster",
		"test_old_save_migrates_to_current_version",
		"test_newer_save_is_refused",
		"test_invalid_save_is_detected",
		"test_store_with_no_save",
		"test_store_keeps_the_previous_save_as_backup",
		"test_store_uses_backup_when_main_is_invalid",
		"test_store_does_not_change_a_newer_save",
		"test_store_copies_the_original_before_migration",
		"test_store_blocks_a_save_that_cannot_migrate",
		"test_store_does_not_back_up_an_invalid_main_file",
		"test_new_monster_starts_with_rest",
		"test_first_true_rule_wins_and_list_does_not_move",
		"test_list_restarts_when_it_changes",
		"test_routine_over_limits_is_refused",
		"test_training_gain_follows_rate_fatigue_aspects_and_phase",
		"test_phase_training_factor",
		"test_routine_training_uses_the_formula",
		"test_fatigue_and_stress_follow_aspects_and_limits",
		"test_grid_shows_the_routine_plan",
		"test_grid_previews_a_draft_routine",
		"test_editions_fall_on_multiples_of_4_8_and_12",
		"test_entry_follows_the_rules_and_cancel_refunds_the_fee",
		"test_cancel_entries_of_a_monster_refunds_every_fee",
		"test_level_stat_range_follows_the_vault_table",
		"test_tournament_uses_the_week_action_adds_20_fatigue_and_no_stat_gain",
		"test_champion_gets_prize_egg_and_level_only_at_current_level",
		"test_runner_up_gets_the_runner_up_prize",
		"test_tie_break_uses_life_then_seed",
		"test_obedience_follows_the_formula_with_its_parts",
		"test_grid_shows_tournaments_with_entry",
		"test_phase_changes_at_weeks_41_and_111",
		"test_old_stats_fall_2_percent_every_4_weeks_from_114",
		"test_unlocked_skill_is_not_lost_in_the_decline",
		"test_warning_when_8_weeks_of_life_are_left",
		"test_monster_dies_in_week_156_and_goes_to_the_memorial",
		"test_grid_shows_phase_changes_and_death",
		"test_death_cancels_future_entries_and_gives_the_fees_back",
		"test_conception_gives_an_egg_after_9_weeks",
		"test_each_block_refuses_the_conception_with_its_reason",
		"test_conception_uses_the_action_of_both_parents_and_adds_no_fatigue",
		"test_mother_waits_3_weeks_after_the_egg_and_father_has_no_wait",
		"test_child_gets_one_allele_from_each_real_parent_and_no_repeated_or_opposite_aspect",
		"test_egg_comes_out_after_the_father_dies_in_the_gestation",
		"test_grid_shows_the_conception_and_the_gestation",
		"test_slots_cost_1000_2000_4000_and_the_7th_is_refused",
		"test_sale_price_follows_the_level_and_is_half_when_old",
		"test_sale_that_leaves_no_monster_and_no_egg_is_refused",
		"test_selling_an_entered_monster_cancels_the_entry_and_gives_the_fee_back",
		"test_selling_a_pregnant_mother_warns_and_loses_the_egg",
		"test_egg_comes_out_after_the_father_is_sold_in_the_gestation",
		"test_selling_a_parent_removes_the_marked_conception",
		"test_pending_routine_only_rests_turns_on_and_off",
		"test_pending_fatigue_80_without_fatigue_rule_turns_on_and_off",
		"test_pending_tournament_at_the_monster_level_turns_on_and_off",
		"test_pending_pair_ready_to_breed_turns_on_and_off",
		"test_pending_buttons_of_shop_eggs_and_incubation",
		"test_week_passes_with_every_pending_item_open",
		"test_advance_until_alert_stops_at_hatch_and_incubation_week",
		"test_advance_until_alert_stops_when_the_egg_leaves_the_gestation",
		"test_advance_until_alert_stops_before_a_tournament_with_no_entry",
		"test_advance_until_alert_stops_at_tournament_result_and_level_up",
		"test_advance_until_alert_stops_at_phase_change_life_warning_and_death",
		"test_advance_until_alert_stops_at_fatigue_80_and_stress_70",
		"test_advance_until_alert_stops_at_60_weeks",
		"test_advance_until_alert_stops_when_the_ranch_is_empty",
		"test_full_cycle_from_shop_to_memorial",
		"test_fight_hit_chance_stays_between_36_and_98_percent",
		"test_fight_damage_and_chances_follow_the_spreadsheet",
		"test_fight_tie_on_the_highest_damage_gives_both_the_highest_chance",
		"test_age_factor_follows_the_curve_points",
		"test_vitality_is_the_mean_of_6_stats_times_age_factor",
		"test_rounds_to_die_follows_the_spreadsheet_and_the_order_of_size",
		"test_fight_result_draws_inside_the_5_percent_band",
		"test_fight_margin",
		"test_tournament_plays_15_fights_and_gives_2_1_0_points",
		"test_tournament_tie_break_1_head_to_head",
		"test_tournament_tie_break_2_margin_sum",
		"test_tournament_tie_break_3_edition_seed",
		"test_genome_text_is_canonical_and_has_no_repeated_gene",
		"test_genome_alpha_and_beta_halves",
		"test_genetic_bonus_of_trainable_stats_and_resistances",
		"test_power_of_a_genome",
		"test_breeding_joins_the_halves_of_the_combination",
		"test_breeding_combinations_follow_16_8_4_percent",
		"test_same_breeding_seed_gives_same_child",
		"test_gene_count_probabilities_follow_the_spreadsheet",
		"test_egg_generator_gene_counts_follow_the_rarity",
		"test_egg_generator_letters_do_not_repeat_in_a_grade",
		"test_same_egg_generator_seed_gives_same_genome",
		"test_training_gain_note_example",
		"test_seven_trainings_each_sum_200_percent",
		"test_training_general_factor",
		"test_training_gain_never_negative",
		"test_training_gain_stops_at_999",
		"test_enchantment_word_normalization",
		"test_enchantment_hash_follows_the_spreadsheet",
		"test_enchantment_key_comes_from_the_game_seed",
		"test_enchantment_base_table",
		"test_enchantment_base_grades_follow_the_weights",
		"test_enchantment_exact_gene_enters",
		"test_enchantment_exact_gene_already_present_uses_its_group",
		"test_enchantment_group_base",
		"test_enchantment_gen_base",
		"test_enchantment_full_group_uses_any_free_letter",
		"test_enchantment_full_grade_changes_nothing",
		"test_same_enchantment_seed_gives_same_gene",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + label)


func load_breeds() -> Array[Breed]:
	var breeds: Array[Breed] = []
	for path: String in BREED_PATHS:
		breeds.append(load(path) as Breed)
	return breeds


func load_rules() -> GameRules:
	return load(RULES_PATH) as GameRules


## An egg with shop parents. The same breed and seed always give the same egg.
func make_egg(breed: Breed, egg_seed: int) -> Egg:
	var rules := load_rules()
	var rng := RandomNumberGenerator.new()
	rng.seed = egg_seed
	return Egg.from_random_parents(breed, rng, rules.shop_allele_min, rules.shop_allele_max, rules.aspects)


func is_within(value: float, base: float, variation: float) -> bool:
	return value >= base * (1.0 - variation) - EPSILON and value <= base * (1.0 + variation) + EPSILON


# --- Breeds (vault/llm/Raças.md) ---

func test_breeds_follow_balance_rules() -> bool:
	for breed: Breed in load_breeds():
		check(breed.growth_rates.size() == Monster.STAT_COUNT, "%s has 6 growth rates" % breed.name)
		check(breed.initial_stats.size() == Monster.STAT_COUNT, "%s has 6 initial stats" % breed.name)
		var rate_sum := 0.0
		for rate: float in breed.growth_rates:
			rate_sum += rate
		var stat_sum := 0
		for stat: int in breed.initial_stats:
			stat_sum += stat
		check(is_equal_approx(rate_sum, 6.0), "%s growth rates sum to 6.0 (got %s)" % [breed.name, rate_sum])
		check(stat_sum == 300, "%s initial stats sum to 300 (got %s)" % [breed.name, stat_sum])
	return true


# --- Eggs and genetics (vault/llm/Ovo.md, vault/llm/Procriação.md) ---

func test_parents_alleles_vary_within_10_percent() -> bool:
	for breed: Breed in load_breeds():
		var all_ok := true
		for seed_value in SEEDS_TO_CHECK:
			var egg := make_egg(breed, seed_value)
			for parent: Monster in [egg.father, egg.mother]:
				for i in Monster.STAT_COUNT:
					var base: float = breed.growth_rates[i]
					var a: float = parent.alleles_a[i]
					var b: float = parent.alleles_b[i]
					if not is_within(a, base, 0.1) or not is_within(b, base, 0.1):
						all_ok = false
					if absf(parent.growth_rates[i] - (a + b) / 2.0) > EPSILON:
						all_ok = false
		check(all_ok, "%s parent alleles stay within base ±10%% and rate is their mean" % breed.name)
	return true


func test_same_egg_seed_gives_same_egg_and_monster() -> bool:
	var breed: Breed = load_breeds()[0]
	var effect := WordEffect.from_word("fogo", 99)
	var egg_a := make_egg(breed, 12345)
	var egg_b := make_egg(breed, 12345)
	check(egg_a.father.alleles_a == egg_b.father.alleles_a, "same seed, same father")
	check(egg_a.sex == egg_b.sex, "same seed, same sex")
	check(egg_a.father.aspects == egg_b.father.aspects, "same seed, same father aspects")
	var child_a := egg_a.hatch(effect, 7)
	var child_b := egg_b.hatch(effect, 7)
	check(child_a.breed == breed, "child keeps the egg breed")
	check(child_a.growth_rates == child_b.growth_rates, "same seed, same child growth rates")
	check(child_a.stats == child_b.stats, "same seed, same child stats")
	check(make_egg(breed, 1).father.alleles_a
		!= make_egg(breed, 2).father.alleles_a, "different seeds, different parents")
	return true


func test_child_gets_one_allele_from_each_parent() -> bool:
	var breed: Breed = load_breeds()[1]
	var effect := WordEffect.from_word("vento", 7)
	var all_ok := true
	for seed_value in SEEDS_TO_CHECK:
		var egg := make_egg(breed, seed_value)
		var child := egg.hatch(effect, seed_value)
		for i in Monster.STAT_COUNT:
			var from_father: Array[float] = [egg.father.alleles_a[i], egg.father.alleles_b[i]]
			var from_mother: Array[float] = [egg.mother.alleles_a[i], egg.mother.alleles_b[i]]
			if not (child.alleles_a[i] in from_father and child.alleles_b[i] in from_mother):
				all_ok = false
			var expected := (child.alleles_a[i] + child.alleles_b[i]) / 2.0 + effect.modifier(i)
			if absf(child.growth_rates[i] - expected) > EPSILON:
				all_ok = false
	check(all_ok, "child alleles come from parents; rate = allele mean + word modifier")
	return true


func test_initial_stats_vary_within_10_percent() -> bool:
	var effect := WordEffect.from_word("terra", 1)
	for breed: Breed in load_breeds():
		var all_ok := true
		for seed_value in SEEDS_TO_CHECK:
			var monster := make_egg(breed, seed_value).hatch(effect, seed_value)
			for i in Monster.STAT_COUNT:
				var base: int = breed.initial_stats[i]
				var stat: int = monster.stats[i]
				if stat < roundi(base * 0.9) or stat > roundi(base * 1.1):
					all_ok = false
		check(all_ok, "%s initial stats stay within base ±10%%" % breed.name)
	return true


func test_egg_price_follows_quality() -> bool:
	var rules := load_rules()
	check(rules.egg_price(6.0) == 650, "quality 6.0 costs 650")
	check(rules.egg_price(6.1) == 780, "quality 6.1 costs 780 (775 rounded to tens)")
	check(rules.egg_price(5.8) == 400, "quality 5.8 costs 400")
	check(rules.egg_price(5.0) == 400, "price never goes below 400")
	check(rules.egg_price(7.0) == 900, "price never goes above 900")
	for egg: Egg in new_game(5).shop:
		check(egg.price == rules.egg_price(egg.expected_quality()), "shop egg price uses its quality")
	return true


# --- Word (vault/llm/Palavra.md) ---

func test_word_validation() -> bool:
	check(not WordEffect.is_valid("ab"), "2 letters is too short")
	check(WordEffect.is_valid("abc"), "3 letters is valid")
	check(WordEffect.is_valid("abcdefg"), "7 letters is valid")
	check(not WordEffect.is_valid("abcdefgh"), "8 letters is too long")
	check(not WordEffect.is_valid("ab1"), "digits are not letters")
	check(not WordEffect.is_valid("a b c"), "spaces are not letters")
	check(WordEffect.is_valid("Ação"), "accented letters are valid")
	check(WordEffect.MIN_LETTERS == 3 and WordEffect.MAX_LETTERS == 7, "the screens read the word limits from WordEffect")
	var game := game_with_eggs(5, 1)
	check(game.start_incubation(game.eggs[0].id, "ab") == game.study_refusal("ab")
		and WordEffect.refusal_text() == "Palavra inválida: use de 3 a 7 letras, sem espaço e sem número.",
		"incubation and study refuse an invalid word with the same text")
	return true


func test_same_word_gives_same_effect() -> bool:
	var a := WordEffect.from_word("fogo", 42)
	var b := WordEffect.from_word("FOGO", 42)
	check(a.plus_stat == b.plus_stat and a.plus_points == b.plus_points
		and a.minus_stat == b.minus_stat and a.minus_points == b.minus_points,
		"same word in the same save gives the same effect, ignoring case")
	return true


func test_word_depends_on_save_seed() -> bool:
	var differs := false
	for word: String in ["fogo", "agua", "terra", "vento", "luz"]:
		var a := WordEffect.from_word(word, 1)
		var b := WordEffect.from_word(word, 2)
		if a.plus_stat != b.plus_stat or a.minus_stat != b.minus_stat:
			differs = true
	check(differs, "the same word gives other effects in another save")
	return true


func make_words(count: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var words: Array[String] = []
	for i in count:
		var word := ""
		for j in rng.randi_range(3, 7):
			word += char(rng.randi_range(97, 122))
		words.append(word)
	return words


func test_word_effect_rules() -> bool:
	var all_ok := true
	for word: String in make_words(500):
		var e := WordEffect.from_word(word, 77)
		var total := e.plus_points - e.minus_points
		if e.plus_stat == e.minus_stat:
			all_ok = false
		if e.minus_points < 1 or e.minus_points > 3:
			all_ok = false
		if total < 0 or total > 3 or e.plus_points > 4:
			all_ok = false
		if absf(e.modifier(e.plus_stat) - e.plus_points * 0.05) > EPSILON:
			all_ok = false
		if absf(e.modifier(e.minus_stat) + e.minus_points * 0.05) > EPSILON:
			all_ok = false
	check(all_ok, "every word: 2 different stats, minus 1-3, sum 0-3, plus up to 4, 1 point = 0.05")
	return true


func test_word_sum_distribution() -> bool:
	var counts: Array[int] = [0, 0, 0, 0]
	var words := make_words(4000)
	for word: String in words:
		var e := WordEffect.from_word(word, 77)
		counts[e.plus_points - e.minus_points] += 1
	var zero_share := counts[0] / float(words.size())
	check(zero_share > 0.76 and zero_share < 0.84, "about 80%% of words sum to 0 (got %.3f)" % zero_share)
	check(counts[1] > counts[2] and counts[2] > counts[3], "better sums are rarer (%s)" % [counts])
	check(counts[3] > 0, "sum +3 exists")
	return true


# --- Training (vault/Treino semanal.md) ---

# A monster with known values, so the expected numbers are easy to compute.
func make_test_monster() -> Monster:
	var monster := Monster.new()
	monster.growth_rates.assign([1.0, 1.5, 0.5, 1.0, 1.0, 1.0])
	monster.stats.assign([100, 100, 100, 100, 100, 100])
	return monster


func test_training_gain_uses_growth_rate() -> bool:
	var monster := make_test_monster()
	check(monster.train(Monster.Stat.POWER, load_rules()) == 15, "gain = 10 × 1.5 with no fatigue")
	check(monster.stats[Monster.Stat.POWER] == 115, "POWER goes from 100 to 115")
	check(monster.stats[Monster.Stat.LIFE] == 100, "training POWER does not change LIFE")
	return true


func test_fatigue_reduces_gain() -> bool:
	var monster := make_test_monster()
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.fatigue == 20, "one training adds 20 fatigue")
	check(monster.train(Monster.Stat.LIFE, load_rules()) == 9, "fatigue 20 gives gain 10 × 0.9")
	monster.fatigue = 100
	check(monster.train(Monster.Stat.LIFE, load_rules()) == 5, "fatigue 100 gives gain 10 × 0.5")
	monster.rest(load_rules())
	check(monster.fatigue == 60, "rest removes 40 fatigue")
	return true


func test_fatigue_stays_between_0_and_100() -> bool:
	var monster := make_test_monster()
	for i in 10:
		monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.fatigue == 100, "fatigue stops at 100")
	for i in 5:
		monster.rest(load_rules())
	check(monster.fatigue == 0, "fatigue stops at 0")
	return true


func test_stats_cap_at_999() -> bool:
	var monster := make_test_monster()
	monster.stats[Monster.Stat.LIFE] = 995
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.stats[Monster.Stat.LIFE] == 999, "stat stops at 999")
	return true


func test_grade_letters() -> bool:
	check(Monster.grade(0.39) == "F", "0.39 is F")
	check(Monster.grade(0.499) == "F", "just below 0.5 is F")
	check(Monster.grade(0.5) == "E", "0.5 is E")
	check(Monster.grade(0.699) == "E", "just below 0.7 is E")
	check(Monster.grade(0.7) == "D", "0.7 is D")
	check(Monster.grade(0.899) == "D", "just below 0.9 is D")
	check(Monster.grade(0.9) == "C", "0.9 is C")
	check(Monster.grade(1.0) == "C", "1.0 is C")
	check(Monster.grade(1.099) == "C", "just below 1.1 is C")
	check(Monster.grade(1.1) == "B", "1.1 is B")
	check(Monster.grade(1.299) == "B", "just below 1.3 is B")
	check(Monster.grade(1.3) == "A", "1.3 is A")
	check(Monster.grade(1.499) == "A", "just below 1.5 is A")
	check(Monster.grade(1.5) == "S", "1.5 is S")
	check(Monster.grade(1.82) == "S", "1.82 is S")
	return true


# --- Battle (vault/llm/Batalha.md) ---

const BATTLE_RULES_PATH := "res://data/battle_rules.tres"


## A fighter after some weeks of training split evenly (vault/llm/Batalha.md, "Números da luta").
func make_fighter(breed: Breed, weeks: float, multiplier := 1.0,
		strategy: Battle.Strategy = Battle.Strategy.BALANCED, obedience := 100) -> Fighter:
	var stats: Array[int] = []
	for i in Monster.STAT_COUNT:
		var value: float = (breed.initial_stats[i] + breed.growth_rates[i] * weeks) * multiplier
		stats.append(mini(roundi(value), Monster.MAX_STAT))
	return Fighter.create(breed, stats, breed.skills_unlocked_by(stats), obedience, strategy)


func test_breed_battle_data_follows_rules() -> bool:
	for breed: Breed in load_breeds():
		check(breed.skills.size() == 4, "%s has 4 skills" % breed.name)
		var types := [breed.resistance, breed.neutral, breed.weakness]
		check(types.has(BattleSkill.DamageType.CUTTING) and types.has(BattleSkill.DamageType.PIERCING)
			and types.has(BattleSkill.DamageType.IMPACT), "%s has 1 resistance, 1 neutral, 1 weakness" % breed.name)
		check(breed.secondary_type == breed.weakness, "%s secondary type is its own weakness" % breed.name)
		var expected_types := [breed.primary_type, breed.primary_type, breed.secondary_type, breed.primary_type]
		var all_ok := true
		for i in breed.skills.size():
			if breed.skills[i].damage_type != expected_types[i]:
				all_ok = false
		check(all_ok, "%s skills use primary, primary, secondary, primary" % breed.name)
		check(breed.skills[0].cooldown == 0 and breed.skills[0].unlock_min == 0, "%s basic skill is free" % breed.name)
		check(breed.skills[2].scale_stat == Monster.Stat.POWER, "%s cover skill scales with Força" % breed.name)
		check(breed.skills[3].scale_stat == Monster.Stat.SKILL, "%s precise skill scales with Precisão" % breed.name)
	return true


func test_same_fight_seed_gives_same_result_and_log() -> bool:
	var rules := battle_rules()
	var breeds := load_breeds()
	var a := make_fighter(breeds[0], 50, 1.0, Battle.Strategy.ATTACK, 30)
	var b := make_fighter(breeds[2], 50)
	var first := Battle.fight(a, b, 777, rules)
	var second := Battle.fight(a, b, 777, rules)
	check(first.winner == second.winner, "same seed, same winner")
	check(first.life_percent == second.life_percent, "same seed, same life left")
	check(first.actions == second.actions, "same seed, same number of actions")
	check(first.events == second.events and first.events.size() > 0, "same seed, same log")
	var differs := false
	for seed_value in range(1, 20):
		if Battle.fight(a, b, seed_value, rules).events != first.events:
			differs = true
	check(differs, "other seeds give other fights")
	return true


func battle_rules() -> BattleRules:
	return load(BATTLE_RULES_PATH)


func fighter_with_stats(breed: Breed, stats: Array[int],
		strategy: Battle.Strategy = Battle.Strategy.BALANCED, obedience := 100) -> Fighter:
	var all_skills: Array[int] = []
	for i in breed.skills.size():
		all_skills.append(i)
	return Fighter.create(breed, stats, all_skills, obedience, strategy)


## The fight log on the Week screen shows event["skill"] as the skill name.
func test_fight_log_names_the_skill_used() -> bool:
	var breeds := load_breeds()
	var fighters: Array[Fighter] = [make_fighter(breeds[0], 150), make_fighter(breeds[2], 150)]
	var result := Battle.fight(fighters[0], fighters[1], 777, battle_rules())
	var names_ok := true
	var used := {}
	for event: Dictionary in result.events:
		if event["kind"] != "hit" and event["kind"] != "miss":
			continue
		var fighter := fighters[event["actor"]]
		var unlocked := fighter.unlocked_skills.map(func(index: int) -> String: return fighter.breed.skills[index].name)
		if not (event["skill"] is String and event["skill"] in unlocked):
			names_ok = false
		used[event["skill"]] = true
	check(names_ok, "each hit and miss names an unlocked skill of the actor")
	check(used.size() > 2, "the log names more than the first skill of each breed")
	return true


func test_battle_life_is_stat_plus_90() -> bool:
	var breeds := load_breeds()
	var stats: Array[int] = [100, 60, 20, 60, 40, 80]
	var result := Battle.fight(fighter_with_stats(breeds[0], stats), make_fighter(breeds[1], 0), 3, battle_rules())
	check(result.max_life[0] == 190, "Life 100 gives 190 in battle (got %d)" % result.max_life[0])
	check(result.max_life[1] == 135, "Vulpi base Life 45 gives 135 in battle (got %d)" % result.max_life[1])
	return true


## Skill name -> set of multipliers seen in hits by the first fighter.
func multipliers_seen(attacker: Fighter, target: Fighter, after_target_acts := false) -> Dictionary:
	var seen := {}
	for seed_value in 30:
		var target_acted := false
		for entry: Dictionary in Battle.fight(attacker, target, seed_value, battle_rules()).events:
			if entry.actor == 1:
				target_acted = true
			elif entry.kind == "hit" and (target_acted or not after_target_acts):
				if not seen.has(entry.skill):
					seen[entry.skill] = {}
				seen[entry.skill][entry.multiplier] = true
	return seen


func test_type_multipliers() -> bool:
	var breeds := load_breeds()
	var tatuco := make_fighter(breeds[0], 100)
	# Tatuço uses cutting (Garrada, Rolo blindado, Lâmina de placa) and impact (Cabeçada).
	var against_runoxa := multipliers_seen(tatuco, make_fighter(breeds[2], 100))
	check(against_runoxa.get("Garrada", {}).keys() == [1.5], "cutting on Runoxa is weakness ×1.5")
	check(against_runoxa.get("Cabeçada", {}).keys() == [1.0], "impact on Runoxa is neutral ×1.0")
	var mirror := multipliers_seen(tatuco, make_fighter(breeds[0], 100))
	check(mirror.get("Garrada", {}).keys() == [0.5], "cutting on Tatuço is resisted ×0.5")
	check(mirror.get("Cabeçada", {}).keys() == [1.5], "impact on Tatuço is weakness ×1.5")
	return true


func test_guard_cancels_weakness() -> bool:
	var breeds := load_breeds()
	var tatuco := make_fighter(breeds[0], 100)
	var guarding := make_fighter(breeds[0], 100, 1.0, Battle.Strategy.GUARD)
	var seen := multipliers_seen(tatuco, guarding, true)
	check(seen.get("Cabeçada", {}).keys() == [1.0], "Guard turns weakness ×1.5 into ×1.0")
	check(seen.get("Garrada", {}).keys() == [0.5], "Guard keeps resistance ×0.5")
	return true


## A breed with one basic skill that is almost never drawn and one strong skill
## with cooldown 1 that is drawn whenever it is ready.
func make_cooldown_breed() -> Breed:
	var breed := Breed.new()
	breed.name = "Test"
	var basic := BattleSkill.new()
	basic.name = "basic"
	basic.weight = 0.000001
	basic.power = 10
	var strong := BattleSkill.new()
	strong.name = "strong"
	strong.cooldown = 1
	strong.weight = 1000000
	strong.power = 10
	breed.skills.assign([basic, strong])
	return breed


func test_skipped_action_counts_for_cooldown() -> bool:
	var breed := make_cooldown_breed()
	var stats: Array[int] = [999, 50, 0, 999, 50, 999]
	var disobedient := fighter_with_stats(breed, stats, Battle.Strategy.BALANCED, 0)
	var target := fighter_with_stats(breed, stats)
	var turns: Array[String] = []
	for seed_value in 20:
		for entry: Dictionary in Battle.fight(disobedient, target, seed_value, battle_rules()).events:
			if entry.actor == 0:
				turns.append("skip" if entry.kind == "skip" else entry.skill)
		turns.append("end")
	var strong_after_skip := false
	var strong_twice := false
	for i in turns.size() - 2:
		if turns[i] == "strong" and turns[i + 1] == "skip" and turns[i + 2] == "strong":
			strong_after_skip = true
		if turns[i] == "strong" and turns[i + 1] == "strong":
			strong_twice = true
	check(strong_after_skip, "strong skill is ready again right after a skipped turn")
	check(not strong_twice, "cooldown 1 still blocks the next turn")
	var skip_share := turns.count("skip") / float(turns.size() - turns.count("end"))
	check(skip_share > 0.2 and skip_share < 0.3, "obedience 0 skips about 25%% (got %.3f)" % skip_share)
	return true


func test_battle_stops_at_600_ticks() -> bool:
	# Both skills scale with Força 1: every hit does 1 damage, so nobody falls.
	var breed := make_cooldown_breed()
	var wall: Array[int] = [999, 1, 0, 999, 0, 999]
	var weaker_wall: Array[int] = [900, 1, 0, 999, 0, 999]
	var result := Battle.fight(fighter_with_stats(breed, wall), fighter_with_stats(breed, weaker_wall),
		5, battle_rules())
	check(result.timed_out and result.ticks == 600, "fight stops at the 600 tick limit")
	var expected := 0 if result.life_percent[0] > result.life_percent[1] else 1
	check(result.winner == expected, "at the limit, the higher Life %% wins")
	return true


func win_share(a: Fighter, b: Fighter, fights: int) -> float:
	var wins := 0
	for seed_value in fights:
		if Battle.fight(a, b, seed_value, battle_rules()).winner == 0:
			wins += 1
	return wins / float(fights)


# Statistical tests use fixed seeds and wide margins. Reference numbers:
# vault/llm/Batalha.md, "Por quê sem sistema de sorte" and "Por quê manter ×1,5 e ×0,5".
func test_10_percent_stronger_wins_mirror() -> bool:
	for breed: Breed in load_breeds():
		var share := win_share(make_fighter(breed, 50, 1.1), make_fighter(breed, 50), 200)
		check(share > 0.7, "%s with +10%% wins the mirror (got %.2f)" % [breed.name, share])
	return true


func test_favored_breed_wins_with_equal_training() -> bool:
	var breeds := load_breeds()
	# Tatuço > Runoxa > Vulpi > Tatuço (vault/llm/Raças.md).
	for pair: Array[int] in [[0, 2], [2, 1], [1, 0]] as Array[Array]:
		var winner := breeds[pair[0]]
		var loser := breeds[pair[1]]
		var share := win_share(make_fighter(winner, 50), make_fighter(loser, 50), 200)
		check(share > 0.7, "%s beats %s (got %.2f)" % [winner.name, loser.name, share])
	return true


func test_most_fights_last_9_to_30_actions() -> bool:
	var inside := 0
	var total := 0
	for a: Breed in load_breeds():
		for b: Breed in load_breeds():
			for weeks: int in [50, 100]:
				for seed_value in 50:
					var actions := Battle.fight(make_fighter(a, weeks), make_fighter(b, weeks),
						seed_value, battle_rules()).actions
					total += 1
					if actions >= 9 and actions <= 30:
						inside += 1
	var share := inside / float(total)
	check(share > 0.6, "most fights last 9 to 30 actions (got %.2f)" % share)
	return true


# --- Game, version 3 (vault/Protótipo jogável.md, vault/Treino semanal.md) ---

func new_game(game_seed: int) -> Game:
	return Game.new(load_rules(), game_seed)


func test_new_game_starts_at_week_1() -> bool:
	var game := new_game(1)
	check(game.week == 1, "new game starts at week 1")
	check(game.money == 1000, "new game starts with 1000 money")
	check(game.slots == 3, "new game starts with 3 slots")
	return true


func test_advance_week_has_no_end() -> bool:
	var game := new_game(1)
	var report := game.advance_week()
	check(game.week == 2, "advancing a week adds 1 to the week")
	check(report["week"] == 1, "the report tells which week was played")
	for i in 60:
		game.advance_week()
	check(game.week == 62, "the game goes on after week 52")
	return true


func test_first_pending_is_buy_an_egg() -> bool:
	var pending := new_game(1).pending()
	check(pending.size() == 1, "a new game has 1 pending item")
	check(pending[0]["text"] == "Compre um ovo na loja", "the pending item is to buy an egg")
	check(pending[0]["screen"] == "shop", "the pending item opens the shop")
	return true


func test_entity_ids_are_unique() -> bool:
	var game := new_game(1)
	var ids := {}
	for i in 20:
		ids[game.new_entity_id()] = true
	check(ids.size() == 20, "20 new entities get 20 different IDs")
	return true


func test_event_seed() -> bool:
	var base := Game.event_seed(42, 5, 7, "hatch")
	check(base == Game.event_seed(42, 5, 7, "hatch"), "same inputs give the same seed")
	check(base != Game.event_seed(43, 5, 7, "hatch"), "another game seed gives another seed")
	check(base != Game.event_seed(42, 6, 7, "hatch"), "another week gives another seed")
	check(base != Game.event_seed(42, 5, 8, "hatch"), "another entity ID gives another seed")
	check(base != Game.event_seed(42, 5, 7, "shop"), "another roll kind gives another seed")
	# Swapped numbers must not collide (e.g. week 5 / ID 7 and week 7 / ID 5).
	check(base != Game.event_seed(42, 7, 5, "hatch"), "swapping week and ID gives another seed")
	return true


## Runs the same commands on a game: some weeks, with new entities, purchases, sales,
## incubations and adjustments on the way.
func play_weeks(game: Game, weeks: int) -> void:
	for i in weeks:
		if i % 3 == 0:
			game.new_entity_id()
		if i % 4 == 1:
			game.money += 4000
			for j in 4:
				game.buy_egg(0)
		if i % 4 == 2:
			game.sell_egg(game.eggs[0].id)
		if i == 0:
			game.study_word("nevo")
		if i % 2 == 1 and not game.eggs.is_empty():
			game.start_incubation(game.eggs[0].id, "lumo")
		for incubation: Incubation in game.incubations:
			game.adjust_incubation(incubation.egg.id, i % 4, i % 5, (i + 2) % 5)
		if i % 3 == 2:
			for monster: Monster in game.monsters:
				game.set_routine(monster.id, [Monster.Stat.POWER, Monster.Stat.SPEED, i % 6],
					[{"attribute": Routine.Attribute.FATIGUE, "threshold": 60, "action": Routine.REST}])
		# Each monster tries the Regional editions; the game refuses the ones it cannot enter.
		for monster: Monster in game.monsters:
			for edition: Dictionary in game.calendar:
				if edition["level"] == 0:
					game.enter_tournament(monster.id, edition["week"], 0, (i % 3) as Battle.Strategy)
		game.advance_week()


func test_same_seed_and_commands_give_same_state() -> bool:
	var a := new_game(2024)
	var b := new_game(2024)
	play_weeks(a, 10)
	play_weeks(b, 10)
	check(a.to_dict() == b.to_dict(), "same seed and commands give the same state after 10 weeks")
	return true


func test_save_round_trip() -> bool:
	# Above 2^53: a JSON number would lose the last digits, the text must not.
	var big_seed := 9007199254740993
	var original := new_game(big_seed)
	play_weeks(original, 5)
	check(not original.eggs.is_empty(), "the saved game has eggs")
	check(not original.incubations.is_empty() and original.incubations[0].weeks_done > 0,
		"the saved game has an egg in incubation")
	check(not original.monsters.is_empty(), "the saved game has a monster")
	check(original.notebook.get("lumo", 0) >= 2, "the saved game has word uses in the notebook")
	check(original.notebook.get("nevo", -1) == 0, "the saved game has a studied word with 0 uses")
	check(original.monsters[0].word_strength == 1.0 and original.incubations[0].word_strength == 0.75,
		"the saved game has word strengths")
	var monster: Monster = original.monsters[0]
	original.set_routine(monster.id, [Monster.Stat.POWER, Monster.Stat.SPEED],
		[{"attribute": Routine.Attribute.STRESS, "threshold": 70, "action": Routine.REST}])
	monster.fatigue = 70
	monster.age = 9
	monster.level = NATIONAL
	monster.wins = 4
	monster.titles = 1
	monster.last_strategy = Battle.Strategy.GUARD
	original.money += 1000
	check(original.enter_tournament(monster.id, 16, NATIONAL, Battle.Strategy.ATTACK) == "", "the saved game has an entry")
	# A copy in its last week of life dies in this week, so the memorial has a record.
	var old_monster := Monster.from_dict(monster.to_dict(), load_rules())
	old_monster.id = original.new_entity_id()
	old_monster.age = original.rules.lifespan_weeks
	original.monsters.append(old_monster)
	# A prime pair conceives in this week, a second female gets a mark after it, and a monster
	# is in recovery.
	var parent_ids: Array[int] = []
	for sex: Monster.Sex in [Monster.Sex.FEMALE, Monster.Sex.MALE, Monster.Sex.FEMALE]:
		var parent := Monster.from_dict(monster.to_dict(), load_rules())
		parent.id = original.new_entity_id()
		parent.sex = sex
		parent.age = 60
		parent.level = 0
		original.monsters.append(parent)
		parent_ids.append(parent.id)
	check(original.mark_conception(parent_ids[0], parent_ids[1]) == "", "the pair conceives")
	original.advance_week()
	check(original.memorial.size() == 1, "the saved game has a record in the memorial")
	var mother := original.monster_of(parent_ids[0])
	check(mother.gestation_left == 8 and mother.gestation_egg != null, "the saved game has a pregnant mother")
	check(original.mark_conception(parent_ids[2], parent_ids[1]) == "",
		"the saved game has a marked conception")
	monster.recovery_left = 2
	check(monster.stress > 0 and monster.routine.next_step == 1 and monster.routine.rules.size() == 1,
		"the saved game has a routine on the way, stress and age")
	original.money += original.next_slot_price()
	check(original.buy_slot() == "" and original.slots == 4, "the saved game has a bought slot")
	# full_precision keeps every digit of the alleles.
	var json := JSON.stringify(original.to_dict(), "", true, true)
	var loaded := Game.from_dict(JSON.parse_string(json), load_rules())
	check(loaded.game_seed == big_seed, "the game seed survives the JSON as text")
	check(loaded.to_dict() == original.to_dict(), "to_dict -> JSON -> from_dict gives the same state")
	check(loaded.incubations.size() == original.incubations.size()
		and loaded.incubations[0].last_result == original.incubations[0].last_result,
		"the incubation state survives the save")
	check(loaded.monsters.size() == original.monsters.size() and loaded.monsters[0].name == original.monsters[0].name,
		"the monsters survive the save")
	var loaded_monster: Monster = loaded.monsters[0]
	check(loaded_monster.stress == monster.stress and loaded_monster.age == 10 and loaded_monster.routine.next_step == 1
		and loaded_monster.routine.steps == monster.routine.steps
		and loaded_monster.routine.rules == monster.routine.rules,
		"the routine, stress and age survive the save")
	check(not loaded_monster.unlocked_skills.is_empty() and loaded_monster.unlocked_skills == monster.unlocked_skills,
		"the unlocked skills survive the save")
	check(loaded.notebook == original.notebook, "the notebook survives the save")
	check(not loaded.calendar.is_empty() and loaded.calendar == original.calendar, "the calendar survives the save")
	check(loaded.entries.size() == 1 and loaded.entries == original.entries, "the entries survive the save")
	check(loaded_monster.level == NATIONAL and loaded_monster.wins == 4 and loaded_monster.titles == 1
		and loaded_monster.last_strategy == Battle.Strategy.GUARD, "level, wins, titles and last strategy survive the save")
	check(loaded.memorial == original.memorial, "the memorial survives the save")
	var loaded_mother := loaded.monster_of(mother.id)
	check(loaded_mother.gestation_left == 8 and loaded_mother.gestation_egg.id == mother.gestation_egg.id
		and loaded_mother.gestation_egg.father.alleles_a == mother.gestation_egg.father.alleles_a,
		"the gestation and its egg survive the save")
	check(loaded.monster_of(monster.id).recovery_left == 2, "the recovery survives the save")
	check(loaded.conceptions.size() == 1 and loaded.conceptions == original.conceptions,
		"the marked conceptions survive the save")
	check(loaded.slots == 4 and loaded.next_slot_price() == 2000, "the bought slots survive the save")
	play_weeks(original, 5)
	play_weeks(loaded, 5)
	check(loaded.to_dict() == original.to_dict(), "the weeks after loading give the same result")
	check(loaded.new_entity_id() == original.new_entity_id(), "the ID counter survives the save")
	return true


# --- Aspects (vault/llm/Personalidade.md) ---

func test_aspect_data() -> bool:
	var aspects := load_rules().aspects
	check(aspects.size() == 8, "there are 8 aspects")
	var ids := {}
	for aspect: Aspect in aspects:
		ids[aspect.id] = aspect
	check(ids.size() == 8, "aspect IDs are unique")
	for aspect: Aspect in aspects:
		if aspect.opposite_id != "":
			var opposite: Aspect = ids.get(aspect.opposite_id)
			check(opposite != null and opposite.opposite_id == aspect.id,
				"%s and its opposite point to each other" % aspect.name)
	check(ids["esforcado"].opposite_id == "preguicoso", "Esforçado is the opposite of Preguiçoso")
	check(ids["robusto"].opposite_id == "" and ids["sensivel"].opposite_id == "", "Robusto and Sensível have no opposite")
	check(ids["esforcado"].training_gain == 0.1 and ids["esforcado"].training_fatigue_added == 5,
		"Esforçado: training +10%, +5 fatigue")
	check(ids["leal"].obedience == 15 and ids["rebelde"].obedience == -15, "Leal +15, Rebelde -15 obedience")
	check(aspects.all(func(aspect: Aspect) -> bool: return aspect.benefit != "" and aspect.cost != ""),
		"every aspect has a benefit and a cost text for the monster sheet")
	return true


func test_fictitious_parent_aspects_never_repeat_or_oppose() -> bool:
	var all_ok := true
	var seen := {}
	for breed: Breed in load_breeds():
		for seed_value in SEEDS_TO_CHECK:
			var egg := make_egg(breed, seed_value)
			for parent: Monster in [egg.father, egg.mother]:
				if parent.aspects.size() != 3:
					all_ok = false
				for aspect: Aspect in parent.aspects:
					seen[aspect.id] = true
					for other: Aspect in parent.aspects:
						if other != aspect and (other.id == aspect.id or other.id == aspect.opposite_id):
							all_ok = false
	check(all_ok, "every fictitious parent has 3 aspects, none repeated, none opposite")
	check(seen.size() == 8, "all 8 aspects appear in parents")
	return true


# --- Shop and eggs (vault/llm/Ovo.md, vault/llm/Economia.md) ---

func shop_dicts(game: Game) -> Array:
	return game.shop.map(func(egg: Egg) -> Dictionary: return egg.to_dict())


func test_shop_has_5_eggs_and_refreshes_every_4_weeks() -> bool:
	var game := new_game(3)
	check(game.shop.size() == 5, "the shop shows 5 eggs")
	check(game.shop_refresh_week == 5, "the first refresh is in week 5")
	var first := shop_dicts(game)
	var refreshed: Array[bool] = []
	for i in 3:
		refreshed.append(game.advance_week()["shop_refreshed"])
	check(shop_dicts(game) == first, "the shop keeps its eggs in weeks 2 to 4")
	check(refreshed == [false, false, false], "the report has no refresh in weeks 2 to 4")
	check(game.advance_week()["shop_refreshed"], "the report tells the shop refreshed in week 5")
	check(game.shop.size() == 5 and shop_dicts(game) != first, "week 5 has 5 new eggs")
	check(game.shop_refresh_week == 9, "the next refresh is in week 9")
	return true


func test_same_seed_gives_same_shop() -> bool:
	var a := new_game(77)
	var b := new_game(77)
	check(shop_dicts(a) == shop_dicts(b), "same seed gives the same shop")
	check(shop_dicts(a) != shop_dicts(new_game(78)), "another seed gives another shop")
	for i in 8:
		a.advance_week()
		b.advance_week()
	check(shop_dicts(a) == shop_dicts(b), "same seed gives the same shop after refreshes")
	var breeds := {}
	var sexes := {}
	for game_seed in 40:
		for egg: Egg in new_game(game_seed).shop:
			breeds[egg.breed.id] = true
			sexes[egg.sex] = true
	check(breeds.size() == 3, "the shop rolls every breed")
	check(sexes.size() == 2, "the shop rolls both sexes")
	return true


func test_shop_eggs_use_shop_allele_range() -> bool:
	var all_ok := true
	for game_seed in 40:
		for egg: Egg in new_game(game_seed).shop:
			for parent: Monster in [egg.father, egg.mother]:
				for i in Monster.STAT_COUNT:
					var base: float = egg.breed.growth_rates[i]
					if not is_within(parent.alleles_a[i], base, 0.1) or not is_within(parent.alleles_b[i], base, 0.1):
						all_ok = false
			if egg.father.sex != Monster.Sex.MALE or egg.mother.sex != Monster.Sex.FEMALE:
				all_ok = false
	check(all_ok, "shop parents have alleles within base ±10%, a male father and a female mother")
	return true


func test_buy_egg() -> bool:
	var game := new_game(4)
	var egg: Egg = game.shop[2]
	var price := egg.price
	check(game.buy_egg(2) == "", "buying with enough money succeeds")
	check(game.money == 1000 - price, "buying takes the price")
	check(game.eggs == [egg], "the bought egg is stored")
	check(egg.id > 0, "the bought egg gets an ID")
	check(game.shop.size() == 4 and not egg in game.shop, "the bought egg leaves the shop")
	check(game.buy_egg(9) != "", "buying an egg that is not in the shop is refused")
	return true


func test_buy_egg_refused_without_money() -> bool:
	var game := new_game(4)
	game.money = game.shop[0].price - 1
	var reason := game.buy_egg(0)
	check(reason != "", "buying without enough money is refused with a reason")
	check(game.money == game.shop[0].price - 1 and game.eggs.is_empty() and game.shop.size() == 5,
		"a refused purchase changes nothing")
	return true


func test_sell_egg_gives_20_percent() -> bool:
	var game := new_game(4)
	game.money = 5000
	game.buy_egg(0)
	game.buy_egg(0)
	var egg: Egg = game.eggs[0]
	var money_before := game.money
	check(game.sell_egg(egg.id) == "", "selling a stored egg succeeds")
	check(game.money == money_before + roundi(egg.price * 0.2), "selling gives 20% of the shop price")
	check(game.eggs.size() == 1 and not egg in game.eggs, "the sold egg leaves the stored eggs")
	check(game.sell_egg(egg.id) != "", "selling an egg that is not stored is refused")
	check(load_rules().egg_sale_price(400) == 80 and load_rules().egg_sale_price(900) == 180, "sale prices go from 80 to 180")
	return true


func test_sell_last_egg_without_monster_is_refused() -> bool:
	var game := new_game(4)
	game.buy_egg(0)
	var money_before := game.money
	check(game.sell_egg(game.eggs[0].id) != "", "selling the last egg with no monster is refused")
	check(game.eggs.size() == 1 and game.money == money_before, "a refused sale changes nothing")
	return true


func test_pending_buy_egg_turns_off_with_an_egg() -> bool:
	var game := new_game(4)
	game.buy_egg(0)
	check(game.pending().all(func(item: Dictionary) -> bool: return item["screen"] != "shop"),
		"with an egg, there is no buy-an-egg pending item")
	return true


func cheapest_price(game: Game) -> int:
	var cheapest := 100000
	for egg: Egg in game.shop:
		cheapest = mini(cheapest, egg.price)
	return cheapest


func test_free_egg_only_in_design_condition() -> bool:
	var rules := load_rules()
	# No monster, no egg, money below the cheapest egg: 1 free egg.
	var poor := new_game(6)
	poor.money = 0
	var report := poor.advance_week()
	check(poor.eggs.size() == 1 and report["free_egg"], "a player with nothing gets 1 free egg")
	var free_egg: Egg = poor.eggs[0]
	check(free_egg.id > 0, "the free egg gets an ID")
	var all_low := true
	for parent: Monster in [free_egg.father, free_egg.mother]:
		for i in Monster.STAT_COUNT:
			var base: float = free_egg.breed.growth_rates[i]
			for allele: float in [parent.alleles_a[i], parent.alleles_b[i]]:
				if allele < base * (1.0 + rules.free_egg_allele_min) - EPSILON or allele > base + EPSILON:
					all_low = false
	check(all_low, "free egg alleles are base -10% to 0%")
	check(poor.advance_week()["free_egg"] == false and poor.eggs.size() == 1, "with the free egg, no second free egg")

	# Money equal to the cheapest egg: no free egg.
	var exact := new_game(6)
	exact.money = cheapest_price(exact)
	check(exact.advance_week()["free_egg"] == false and exact.eggs.is_empty(), "money for the cheapest egg: no free egg")

	# Money just below the cheapest egg: free egg.
	var almost := new_game(6)
	almost.money = cheapest_price(almost) - 1
	check(almost.advance_week()["free_egg"] and almost.eggs.size() == 1, "1 less than the cheapest egg: free egg")

	# A stored egg and no money: no free egg.
	var with_egg := new_game(6)
	with_egg.buy_egg(0)
	with_egg.money = 0
	check(with_egg.advance_week()["free_egg"] == false and with_egg.eggs.size() == 1, "with a stored egg: no free egg")

	# A new game has money: no free egg.
	check(new_game(6).advance_week()["free_egg"] == false, "a new game gets no free egg")

	# An empty shop: the free egg follows the lowest price an egg can have.
	var empty_shop := new_game(6)
	empty_shop.shop.clear()
	empty_shop.money = rules.egg_min_price
	check(empty_shop.advance_week()["free_egg"] == false and empty_shop.eggs.is_empty(),
		"empty shop and money for the lowest egg price: no free egg")
	empty_shop.money = rules.egg_min_price - 1
	check(empty_shop.advance_week()["free_egg"] and empty_shop.eggs.size() == 1,
		"empty shop and 1 less than the lowest egg price: free egg")

	# The same seed gives the same free egg.
	var again := new_game(6)
	again.money = 0
	again.advance_week()
	check(again.eggs[0].to_dict() == free_egg.to_dict(), "the same seed gives the same free egg")
	return true


# --- Incubation and hatch (vault/llm/Personalidade.md, vault/llm/Palavra.md, vault/Fluxo de telas.md) ---

## A game with this many stored eggs and the money it had before the purchases.
func game_with_eggs(game_seed: int, count: int) -> Game:
	var game := new_game(game_seed)
	game.money += 10000
	for i in count:
		game.buy_egg(0)
	game.money -= 10000
	return game


func test_start_incubation() -> bool:
	var game := game_with_eggs(7, 2)
	var egg: Egg = game.eggs[0]
	check(game.start_incubation(egg.id, " Fogo ") == "", "a stored egg with a free slot starts its incubation")
	check(game.eggs.size() == 1 and not game.eggs.has(egg), "the incubated egg leaves the stored eggs")
	check(game.incubations.size() == 1 and game.incubations[0].egg == egg, "the egg is in incubation")
	check(game.incubations[0].word == "fogo", "the incubation keeps the normalized word")
	check(game.free_slots() == 2, "the egg in incubation uses 1 of the 3 slots")
	check(game.start_incubation(egg.id, "fogo") != "", "an egg already in incubation cannot start again")
	return true


func test_start_incubation_refused_without_free_slot() -> bool:
	var game := game_with_eggs(7, 4)
	for i in 3:
		check(game.start_incubation(game.eggs[0].id, "fogo") == "", "incubation %d of 3 starts" % (i + 1))
	var refusal := game.start_incubation(game.eggs[0].id, "fogo")
	check(refusal != "", "with no free slot, the incubation is refused with a reason")
	check(game.eggs.size() == 1 and game.incubations.size() == 3, "a refused incubation changes nothing")
	return true


func test_start_incubation_refused_with_invalid_word() -> bool:
	var game := game_with_eggs(7, 1)
	for word: String in ["ab", "abcdefgh", "fo go", "abc1"]:
		check(game.start_incubation(game.eggs[0].id, word) != "", "the word '%s' is refused" % word)
	check(game.incubations.is_empty() and game.eggs.size() == 1, "a refused word changes nothing")
	return true


func test_sell_incubating_egg_is_refused() -> bool:
	var game := game_with_eggs(7, 2)
	var egg_id: int = game.eggs[0].id
	game.start_incubation(egg_id, "fogo")
	var money_before := game.money
	check(game.sell_egg(egg_id) != "", "selling an egg in incubation is refused")
	check(game.incubations.size() == 1 and game.money == money_before, "a refused sale changes nothing")
	check(game.sell_egg(game.eggs[0].id) == "", "with an egg in incubation, the last stored egg can be sold")
	return true


func test_adjust_incubation_once_per_week() -> bool:
	var game := game_with_eggs(7, 1)
	var egg_id: int = game.eggs[0].id
	game.start_incubation(egg_id, "fogo")
	var incubation: Incubation = game.incubations[0]
	check(game.rules.incubation_grid_size == 5 and game.rules.incubation_music_count() == 4,
		"the scale has 5 values and 4 musics in the data")
	check(game.rules.incubation_start_temperature == 2 and game.rules.incubation_start_humidity == 2,
		"the start values are in the data")
	check(game.rules.incubation_zone_radius == 1, "each zone is the center and its direct neighbors, in the data")
	check(incubation.temperature == 2 and incubation.humidity == 2, "temperature and humidity start in the middle")
	check(game.adjust_incubation(egg_id, 1, 0, 4) == "", "the first adjustment of the week is accepted")
	check(incubation.music == 1 and incubation.temperature == 0 and incubation.humidity == 4, "the adjustment changes the values")
	check(game.adjust_incubation(egg_id, 2, 2, 2) != "", "a second adjustment in the same week is refused")
	check(incubation.music == 1, "a refused adjustment changes nothing")
	check(game.adjust_incubation(egg_id, 4, 0, 0) != "" and game.adjust_incubation(egg_id, 0, 5, 0) != "",
		"values out of the scale are refused")
	game.advance_week()
	check(game.adjust_incubation(egg_id, 2, 2, 2) == "", "a new week allows a new adjustment")
	check(game.adjust_incubation(999, 0, 0, 0) != "", "an egg not in incubation cannot be adjusted")
	return true


func test_egg_hatches_after_4_weeks() -> bool:
	var game := game_with_eggs(7, 1)
	var egg: Egg = game.eggs[0]
	game.start_incubation(egg.id, "fogo")
	for week in 3:
		game.adjust_incubation(egg.id, week, week, 4 - week)
		var report := game.advance_week()
		check(report["births"].is_empty() and game.incubations.size() == 1, "week %d of incubation: no hatch" % (week + 1))
		var result: String = game.incubations[0].last_result
		check(result == "" or game.rules.aspect_by_id(result) != null, "week %d shows an aspect or Indefinido" % (week + 1))
	var report := game.advance_week()
	check(report["births"].size() == 1, "after the 4th week the egg hatches and the report has the birth")
	check(game.incubations.is_empty() and game.monsters.size() == 1, "the egg leaves incubation and the monster is in the ranch")
	var monster: Monster = game.monsters[0]
	check(report["births"][0] == monster.id and monster.id == egg.id, "the monster keeps the ID of its egg")
	check(monster.breed == egg.breed and monster.sex == egg.sex, "the monster has the breed and sex of the egg")
	check(monster.name != "" and game.rules.monster_names.has(monster.name), "the monster gets a name from the data")
	check(monster.word == "fogo" and monster.word_strength == 1.0, "the monster keeps the word and its strength")
	check(monster.aspects.size() == 3, "the monster has 3 aspects")
	check(monster.aspects[1] in egg.mother.aspects and monster.aspects[2] in egg.father.aspects,
		"aspect 2 comes from the mother, aspect 3 from the father")
	var alleles_ok := true
	for i in Monster.STAT_COUNT:
		if not (monster.alleles_a[i] in [egg.father.alleles_a[i], egg.father.alleles_b[i]]
				and monster.alleles_b[i] in [egg.mother.alleles_a[i], egg.mother.alleles_b[i]]):
			alleles_ok = false
	check(alleles_ok, "the monster gets 1 allele from each parent in each stat")
	check(game.free_slots() == 2, "the monster uses the slot of its egg")
	return true


## Incubates the first stored egg with one adjustment per week ([music, temperature, humidity])
## and plays the 4 weeks. Returns the new monster.
func incubate_and_hatch(game: Game, word: String, adjustments: Array) -> Monster:
	var egg_id: int = game.eggs[0].id
	game.start_incubation(egg_id, word)
	for values: Array in adjustments:
		game.adjust_incubation(egg_id, values[0], values[1], values[2])
		game.advance_week()
	return game.monsters[-1]


func test_only_week_4_decides_incubation_aspect() -> bool:
	var final_week := [1, 3, 1]
	var a := incubate_and_hatch(game_with_eggs(11, 1), "fogo", [[0, 0, 0], [2, 4, 4], [3, 1, 2], final_week])
	var b := incubate_and_hatch(game_with_eggs(11, 1), "fogo", [[3, 2, 2], [0, 0, 4], [1, 4, 0], final_week])
	check(a.aspects[0] == b.aspects[0], "different weeks 1 to 3 with the same week 4 give the same incubation aspect")
	var game := game_with_eggs(11, 1)
	var pair := game.music_pair(1)
	check(a.aspects[0] in pair, "the incubation aspect is in the pair of the week 4 music")
	var c := incubate_and_hatch(game_with_eggs(11, 1), "fogo", [final_week, final_week, final_week, [2, 3, 1]])
	check(c.aspects[0] in game.music_pair(2) and not c.aspects[0] in pair,
		"weeks 1 to 3 equal to the old week 4 do not decide: week 4 with another music gives another pair")
	return true


func test_music_pair_is_fixed_per_game() -> bool:
	var game := game_with_eggs(12, 1)
	var pairs := []
	var aspect_ids := {}
	for music in game.rules.incubation_music_count():
		var pair := game.music_pair(music)
		pairs.append(pair)
		for aspect: Aspect in pair:
			aspect_ids[aspect.id] = true
	check(aspect_ids.size() == 8, "the 4 musics lead to 4 different pairs with all 8 aspects")
	for i in 10:
		game.advance_week()
	var same := true
	for music in game.rules.incubation_music_count():
		if game.music_pair(music) != pairs[music]:
			same = false
	check(same, "the link music -> pair does not change during the game")
	var loaded := Game.from_dict(JSON.parse_string(JSON.stringify(game.to_dict())), load_rules())
	check(loaded.music_pair(0) == pairs[0], "the link music -> pair survives the save")
	var changed := false
	for game_seed in range(13, 33):
		if new_game(game_seed).music_pair(0) != pairs[0]:
			changed = true
	check(changed, "another game seed gives another link music -> pair")
	return true


func test_word_wear_reduces_strength_by_25_percent() -> bool:
	var game := game_with_eggs(14, 3)
	game.slots = 6
	var week_values := [[0, 2, 2], [0, 2, 2], [0, 2, 2], [0, 2, 2]]
	var first := incubate_and_hatch(game, "Lumo", week_values)
	var first_rates := first.growth_rates.duplicate()
	var second := incubate_and_hatch(game, "lumo", week_values)
	var third := incubate_and_hatch(game, "LUMO", week_values)
	check(first.word_strength == 1.0, "the first use has full strength")
	check(is_equal_approx(second.word_strength, 0.75), "the second use has strength 0.75")
	check(is_equal_approx(third.word_strength, 0.5625), "the third use has strength 0.5625")
	check(game.notebook["lumo"] == 3, "the notebook counts 3 uses of the normalized word")
	check(first.word_strength == 1.0 and first.growth_rates == first_rates, "later uses do not change a monster already born")
	var effect := WordEffect.from_word("lumo", game.game_seed)
	var all_ok := true
	for monster: Monster in [first, second, third]:
		var plus := effect.plus_stat
		var mean := (monster.alleles_a[plus] + monster.alleles_b[plus]) / 2.0
		if absf(monster.growth_rates[plus] - mean - effect.plus_points * 0.05 * monster.word_strength) > EPSILON:
			all_ok = false
	check(all_ok, "the strength multiplies the word modifier")
	return true


func test_hatched_aspects_never_repeat_or_oppose() -> bool:
	var all_ok := true
	var incubation_seen := {}
	for game_seed in 100:
		var game := game_with_eggs(game_seed, 1)
		var monster := incubate_and_hatch(game, "fogo", [[0, 0, 0], [0, 0, 0], [0, 0, 0], [game_seed % 4, game_seed % 5, (game_seed / 5) % 5]])
		incubation_seen[monster.aspects[0].id] = true
		if monster.aspects.size() != 3:
			all_ok = false
		for aspect: Aspect in monster.aspects:
			for other: Aspect in monster.aspects:
				if other != aspect and (other.id == aspect.id or other.id == aspect.opposite_id):
					all_ok = false
	check(all_ok, "in 100 seeds, the 3 hatched aspects are never repeated or opposite")
	check(incubation_seen.size() == 8, "all 8 aspects can come from the incubation")
	return true


func test_rename_and_name_roll() -> bool:
	var week_values := [[0, 2, 2], [0, 2, 2], [0, 2, 2], [0, 2, 2]]
	var game := game_with_eggs(15, 1)
	var monster := incubate_and_hatch(game, "fogo", week_values)
	var again := incubate_and_hatch(game_with_eggs(15, 1), "fogo", week_values)
	check(monster.name == again.name, "the same seed gives the same rolled name")
	check(game.rename(monster.id, "  Rex ") == "" and monster.name == "Rex", "rename changes the name")
	check(game.rename(monster.id, "   ") != "" and monster.name == "Rex", "an empty name is refused")
	check(game.rename(999, "Rex") != "", "renaming a monster not in the ranch is refused")
	return true


func test_pending_incubate_and_adjust() -> bool:
	var game := game_with_eggs(16, 1)
	var screens := func() -> Array: return game.pending().map(func(item: Dictionary) -> String: return item["screen"])
	check("eggs" in screens.call(), "a stored egg and a free slot give the pending item Incubar")
	var egg_id: int = game.eggs[0].id
	game.start_incubation(egg_id, "fogo")
	check(not "eggs" in screens.call(), "with no stored egg, no pending item Incubar")
	check("incubation" in screens.call(), "an incubation with no adjustment this week gives the pending item Ajustar")
	game.adjust_incubation(egg_id, 0, 2, 2)
	check(not "incubation" in screens.call(), "after the adjustment, no pending item Ajustar")
	for i in 3:
		game.advance_week()
	var item: Dictionary = game.pending().filter(func(p: Dictionary) -> bool: return p["screen"] == "incubation")[0]
	check(item.get("highlight", false), "the pending item of the 4th week is highlighted")
	game.advance_week()
	check(not "incubation" in screens.call(), "after the hatch, no pending item Ajustar")
	return true


func test_no_free_egg_with_incubation_or_monster() -> bool:
	var game := game_with_eggs(17, 1)
	game.start_incubation(game.eggs[0].id, "fogo")
	game.money = 0
	for i in 6:
		if game.advance_week()["free_egg"]:
			check(false, "no free egg with an egg in incubation or a monster")
	check(game.monsters.size() == 1 and game.eggs.is_empty(), "the player has 1 monster and no free egg")
	return true


# --- Word notebook and study (vault/llm/Palavra.md) ---

func test_study_word_costs_100_and_adds_it_to_the_notebook() -> bool:
	var game := new_game(21)
	check(game.eggs.is_empty() and game.monsters.is_empty(), "the game has no egg and no monster")
	check(game.notebook_effect("fogo") == null, "a word out of the notebook has no known effect")
	check(game.study_word(" Fogo ") == "", "the player studies a word with no egg and no monster")
	check(game.money == 900, "the study costs 100")
	check(game.week == 1, "the study does not pass the week")
	check(game.notebook.get("fogo", -1) == 0, "the studied word is in the notebook with 0 uses")
	var effect := game.notebook_effect("FOGO")
	var expected := WordEffect.from_word("fogo", game.game_seed)
	check(effect != null and effect.plus_stat == expected.plus_stat and effect.minus_stat == expected.minus_stat
		and effect.plus_points == expected.plus_points and effect.minus_points == expected.minus_points,
		"the notebook shows the effect of the studied word")
	check(effect != null and effect.strength == 1.0, "a studied word has full strength")
	return true


func test_study_word_refused_with_invalid_word_or_low_money() -> bool:
	var game := new_game(22)
	var before := game.to_dict()
	for word: String in ["ab", "abcdefgh", "fo go", "abc1", ""]:
		check(game.study_refusal(word) != "", "the study of \"%s\" is refused" % word)
		check(game.study_word(word) != "", "study_word refuses \"%s\"" % word)
	check(game.to_dict() == before, "a refused study with an invalid word does not change the state")
	game.money = 99
	before = game.to_dict()
	check(game.study_refusal("fogo") != "", "the study is refused with less than 100")
	check(game.study_word("fogo") != "", "study_word refuses with less than 100")
	check(game.to_dict() == before, "a refused study with less than 100 does not change the state")
	game.money = 100
	check(game.study_refusal("fogo") == "" and game.study_word("fogo") == "", "the study works with exactly 100")
	check(game.money == 0, "the money never goes below 0")
	return true


func test_study_known_word_is_refused_without_cost() -> bool:
	var game := game_with_eggs(23, 1)
	game.money = 1000
	check(game.study_word("fogo") == "", "the first study works")
	var before := game.to_dict()
	check(game.study_word("FOGO") != "", "a word already in the notebook is not studied again")
	check(game.to_dict() == before, "the second study costs nothing and changes nothing")
	game.start_incubation(game.eggs[0].id, "lumo")
	before = game.to_dict()
	check(game.study_refusal("lumo") != "" and game.study_word("lumo") != "", "a used word is not studied")
	check(game.to_dict() == before, "the refused study of a used word changes nothing")
	return true


func test_notebook_strength_follows_wear() -> bool:
	var game := game_with_eggs(24, 3)
	game.slots = 6
	game.money = 1000
	check(game.study_word("lumo") == "", "the player studies the word before the first use")
	check(game.notebook_effect("lumo").strength == 1.0, "the study does not count as a use")
	var week_values := [[0, 2, 2], [0, 2, 2], [0, 2, 2], [0, 2, 2]]
	var expected := [0.75, 0.5625, 0.421875]
	var shown_ok := true
	for i in 3:
		var monster := incubate_and_hatch(game, "lumo", week_values)
		if i == 0 and monster.word_strength != 1.0:
			shown_ok = false
		if not is_equal_approx(game.notebook_effect("lumo").strength, expected[i]):
			shown_ok = false
	check(shown_ok, "the notebook strength goes down by 25% after each use")
	check(game.notebook["lumo"] == 3, "the notebook counts the 3 uses")
	var effect := game.notebook_effect("lumo")
	check(is_equal_approx(effect.modifier(effect.plus_stat), effect.plus_points * 0.05 * 0.421875),
		"the effect in the notebook uses the current strength")
	return true

# --- Save format (vault/llm/Save.md) ---

## Two fake migrations: version 1 had no slots, version 2 called money "cash".
func fake_migrations() -> Array[Callable]:
	return [
		func(data: Dictionary) -> Dictionary:
			data["game"]["slots"] = 3
			return data,
		func(data: Dictionary) -> Dictionary:
			data["game"]["money"] = data["game"]["cash"]
			data["game"].erase("cash")
			return data,
	]


func test_old_save_migrates_to_current_version() -> bool:
	var old_save := {
		"save_version": 1,
		"game": {"game_seed": "42", "week": 7, "cash": 500, "next_entity_id": 4,
			"shop": [], "shop_refresh_week": 9, "eggs": [],
			"incubations": [], "monsters": [], "notebook": {}, "calendar": [], "entries": [], "memorial": [],
			"conceptions": []},
		"report": {},
	}
	var result := SaveFormat.parse(JSON.stringify(old_save), 3, fake_migrations())
	check(result["status"] == SaveFormat.Status.OK, "a version 1 save opens in a version 3 game")
	check(result["from_version"] == 1, "the result tells the version of the file")
	var data: Dictionary = result["data"]
	check(data["save_version"] == 3, "the migrated save has the current version")
	check(int(data["game"]["slots"]) == 3, "migration 1 -> 2 ran")
	check(int(data["game"]["money"]) == 500 and not data["game"].has("cash"), "migration 2 -> 3 ran after it")
	return true


func test_newer_save_is_refused() -> bool:
	var newer := {"save_version": 4, "game": {"game_seed": "42"}}
	var result := SaveFormat.parse(JSON.stringify(newer), 3, fake_migrations())
	check(result["status"] == SaveFormat.Status.NEWER, "a version 4 save does not open in a version 3 game")
	check(result["data"].is_empty(), "a refused save gives no data to load")
	check(result["error"] != "", "a refused save tells the reason")
	return true


func test_invalid_save_is_detected() -> bool:
	var good := {
		"save_version": 1,
		"game": new_game(42).to_dict(),
		"report": {},
	}
	check(SaveFormat.parse(JSON.stringify(good))["status"] == SaveFormat.Status.OK, "a good save is valid")

	var bad_texts := {
		"not JSON": "isto não é json {",
		"JSON that is not an object": "[1, 2, 3]",
		"no version": JSON.stringify({"game": good["game"], "report": {}}),
		"version 0": JSON.stringify({"save_version": 0, "game": good["game"], "report": {}}),
		"no game": JSON.stringify({"save_version": 1, "report": {}}),
		"no report": JSON.stringify({"save_version": 1, "game": good["game"]}),
	}
	var no_week: Dictionary = good["game"].duplicate()
	no_week.erase("week")
	bad_texts["game with no week"] = JSON.stringify({"save_version": 1, "game": no_week, "report": {}})
	var text_money: Dictionary = good["game"].duplicate()
	text_money["money"] = "muito"
	bad_texts["money as text"] = JSON.stringify({"save_version": 1, "game": text_money, "report": {}})
	var bad_seed: Dictionary = good["game"].duplicate()
	bad_seed["game_seed"] = "abc"
	bad_texts["seed that is not a number"] = JSON.stringify({"save_version": 1, "game": bad_seed, "report": {}})
	var no_shop_week: Dictionary = good["game"].duplicate()
	no_shop_week.erase("shop_refresh_week")
	bad_texts["game with no shop refresh week"] = JSON.stringify({"save_version": 1, "game": no_shop_week, "report": {}})
	var bad_notebook: Dictionary = good["game"].duplicate()
	bad_notebook["notebook"] = {"fogo": "muitos"}
	bad_texts["notebook with uses as text"] = JSON.stringify({"save_version": 1, "game": bad_notebook, "report": {}})
	var no_shop: Dictionary = good["game"].duplicate()
	no_shop.erase("shop")
	bad_texts["game with no shop"] = JSON.stringify({"save_version": 1, "game": no_shop, "report": {}})
	var eggs_not_list: Dictionary = good["game"].duplicate()
	eggs_not_list["eggs"] = "nenhum"
	bad_texts["eggs that are not a list"] = JSON.stringify({"save_version": 1, "game": eggs_not_list, "report": {}})
	var broken_egg: Dictionary = good["game"].duplicate(true)
	broken_egg["shop"][0].erase("mother")
	bad_texts["shop egg with no mother"] = JSON.stringify({"save_version": 1, "game": broken_egg, "report": {}})
	var egg_not_object: Dictionary = good["game"].duplicate(true)
	egg_not_object["eggs"] = [7]
	bad_texts["egg that is not an object"] = JSON.stringify({"save_version": 1, "game": egg_not_object, "report": {}})
	var with_monster := game_with_monster(42).to_dict()
	check(Game.dict_error(with_monster) == "", "a game with a monster is valid")
	var no_routine: Dictionary = with_monster.duplicate(true)
	no_routine["monsters"][0].erase("routine")
	bad_texts["monster with no routine"] = JSON.stringify({"save_version": 1, "game": no_routine, "report": {}})
	var text_stress: Dictionary = with_monster.duplicate(true)
	text_stress["monsters"][0]["stress"] = "alto"
	bad_texts["stress as text"] = JSON.stringify({"save_version": 1, "game": text_stress, "report": {}})
	var no_level: Dictionary = with_monster.duplicate(true)
	no_level["monsters"][0].erase("level")
	bad_texts["monster with no level"] = JSON.stringify({"save_version": 1, "game": no_level, "report": {}})
	var no_calendar: Dictionary = with_monster.duplicate(true)
	no_calendar.erase("calendar")
	bad_texts["game with no calendar"] = JSON.stringify({"save_version": 1, "game": no_calendar, "report": {}})
	var bad_edition: Dictionary = with_monster.duplicate(true)
	bad_edition["calendar"][0]["breed"] = 3
	bad_texts["edition with a breed that is not an ID"] = JSON.stringify({"save_version": 1, "game": bad_edition, "report": {}})
	var bad_entry: Dictionary = with_monster.duplicate(true)
	bad_entry["entries"] = [{"week": 8, "level": 0, "monster": "Bolota", "strategy": 0, "fee": 0}]
	bad_texts["entry with a monster that is not an ID"] = JSON.stringify({"save_version": 1, "game": bad_entry, "report": {}})
	var bad_memorial: Dictionary = good["game"].duplicate()
	bad_memorial["memorial"] = [{"id": 3, "name": "Bolota", "breed": "tatuco", "stats": ["alto"], "wins": 0, "titles": 0}]
	bad_texts["memorial record with stats as text"] = JSON.stringify({"save_version": 1, "game": bad_memorial, "report": {}})
	var no_memorial: Dictionary = good["game"].duplicate()
	no_memorial.erase("memorial")
	bad_texts["game with no memorial"] = JSON.stringify({"save_version": 1, "game": no_memorial, "report": {}})
	var no_skills: Dictionary = with_monster.duplicate(true)
	no_skills["monsters"][0].erase("unlocked_skills")
	bad_texts["monster with no unlocked skills"] = JSON.stringify({"save_version": 1, "game": no_skills, "report": {}})
	var no_gestation: Dictionary = with_monster.duplicate(true)
	no_gestation["monsters"][0].erase("gestation_left")
	bad_texts["monster with no gestation"] = JSON.stringify({"save_version": 1, "game": no_gestation, "report": {}})
	var broken_gestation_egg: Dictionary = with_monster.duplicate(true)
	broken_gestation_egg["monsters"][0]["gestation_egg"] = {"id": 9}
	bad_texts["gestation egg with no parents"] = JSON.stringify({"save_version": 1, "game": broken_gestation_egg, "report": {}})
	var bad_conception: Dictionary = good["game"].duplicate()
	bad_conception["conceptions"] = [{"mother": "Bolota", "father": 2}]
	bad_texts["conception with a mother that is not an ID"] = JSON.stringify({"save_version": 1, "game": bad_conception, "report": {}})

	var good_report := report_with_tournament()
	check(good_report["tournaments"].size() == 1, "the test report has the tournament")
	check(SaveFormat.parse(JSON.stringify(SaveFormat.make(new_game(42), good_report)))["status"] == SaveFormat.Status.OK,
		"a save with a week report that has a tournament is valid")
	var alert_report := game_with_monster(42).advance_until_alert()
	check(SaveFormat.parse(JSON.stringify(SaveFormat.make(new_game(42), alert_report)))["status"] == SaveFormat.Status.OK,
		"a save with the report of Avançar até um aviso is valid")
	var bad_reports := {
		"report with only the week": {"week": 3},
		"report with births as text": _report_with(good_report, "births", "nenhum"),
		"report with free egg as text": _report_with(good_report, "free_egg", "sim"),
		"report with a tournament that is not an object": _report_with(good_report, "tournaments", [7]),
		"report with an action with no monster": _report_with(good_report, "actions", [{"action": 0, "gain": 3}]),
		"report with a death with no name": _report_with(good_report, "deaths", [{"id": 3}]),
		"report with an alert with no text": _report_with(alert_report, "alerts", [{"kind": "death"}]),
	}
	var no_table: Dictionary = good_report.duplicate(true)
	no_table["tournaments"][0].erase("table")
	bad_reports["tournament with no table"] = no_table
	var bad_event: Dictionary = good_report.duplicate(true)
	bad_event["tournaments"][0]["fights"][0]["events"] = [{"kind": "hit", "actor": 0}]
	bad_reports["fight event with no skill"] = bad_event
	for label: String in bad_reports:
		bad_texts[label] = JSON.stringify({"save_version": 1, "game": good["game"], "report": bad_reports[label]})

	for label: String in bad_texts:
		var result := SaveFormat.parse(bad_texts[label])
		check(result["status"] == SaveFormat.Status.INVALID, "invalid save: %s" % label)
		check(result["error"] != "", "invalid save tells the reason: %s" % label)
	return true


## The report of the week of a Regional with the monster of the player.
func report_with_tournament() -> Dictionary:
	var game := game_with_monster(38)
	game.enter_tournament(game.monsters[0].id, 8, REGIONAL, Battle.Strategy.BALANCED)
	var report := {}
	while game.week <= 8:
		report = game.advance_week()
	return report


func _report_with(report: Dictionary, key: String, value: Variant) -> Dictionary:
	var copy := report.duplicate(true)
	copy[key] = value
	return copy


# --- Save store, with files in a test folder (vault/llm/Save.md) ---

const TEST_SAVE_DIR := "user://test_saves/"


## A store in an empty test folder.
func empty_store(current_version := SaveFormat.CURRENT_VERSION,
		steps: Array[Callable] = SaveFormat.migrations()) -> SaveStore:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE_DIR)
	for file: String in DirAccess.get_files_at(TEST_SAVE_DIR):
		DirAccess.remove_absolute(TEST_SAVE_DIR + file)
	return SaveStore.new(TEST_SAVE_DIR, current_version, steps)


func save_of_week(week: int) -> Dictionary:
	var game := new_game(42)
	game.week = week - 1
	var report := game.advance_week()
	return SaveFormat.make(game, report)


func test_store_with_no_save() -> bool:
	var result := empty_store().read()
	check(result["found"] == false, "an empty folder has no save")
	return true


func test_store_keeps_the_previous_save_as_backup() -> bool:
	var store := empty_store()
	store.write(save_of_week(2))
	store.write(save_of_week(3))
	var result := store.read()
	check(result["found"] and result["status"] == SaveFormat.Status.OK, "the written save opens")
	check(int(result["data"]["game"]["week"]) == 3, "the main file has the last save")
	check(result["used_backup"] == false, "a good main file does not use the backup")
	var backup: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_DIR + SaveStore.BACKUP_FILE))
	check(int(backup["game"]["week"]) == 2, "the backup has the save before it")
	check(int(result["data"]["report"]["week"]) == 2, "the unseen report is in the save")
	return true


func test_store_uses_backup_when_main_is_invalid() -> bool:
	var store := empty_store()
	store.write(save_of_week(2))
	store.write(save_of_week(3))
	var main := FileAccess.open(TEST_SAVE_DIR + SaveStore.MAIN_FILE, FileAccess.WRITE)
	main.store_string("{\"save_version\": 1, \"ga")  # The tab closed in the middle of the write.
	main.close()
	var result := store.read()
	check(result["status"] == SaveFormat.Status.OK, "an invalid main file opens the backup")
	check(result["used_backup"] == true, "the result tells that the backup was used")
	check(int(result["data"]["game"]["week"]) == 2, "the data comes from the backup")
	return true


func test_store_does_not_change_a_newer_save() -> bool:
	var store := empty_store()
	store.write(save_of_week(2))
	var newer_text := JSON.stringify({"save_version": 99, "game": {}, "report": {}})
	var main := FileAccess.open(TEST_SAVE_DIR + SaveStore.MAIN_FILE, FileAccess.WRITE)
	main.store_string(newer_text)
	main.close()
	var result := store.read()
	check(result["status"] == SaveFormat.Status.NEWER, "a newer main file is refused")
	check(result["used_backup"] == false, "a newer main file does not fall back to the older backup")
	check(FileAccess.get_file_as_string(TEST_SAVE_DIR + SaveStore.MAIN_FILE) == newer_text,
		"the newer save stays the same")
	check(store.raw_text() == newer_text, "the newer save can still be exported")
	return true


func test_store_copies_the_original_before_migration() -> bool:
	var store := empty_store(3, fake_migrations())
	var old_text := JSON.stringify({
		"save_version": 1,
		"game": {"game_seed": "42", "week": 7, "cash": 500, "next_entity_id": 4,
			"shop": [], "shop_refresh_week": 9, "eggs": [],
			"incubations": [], "monsters": [], "notebook": {}, "calendar": [], "entries": [], "memorial": [],
			"conceptions": []},
		"report": {},
	})
	var main := FileAccess.open(TEST_SAVE_DIR + SaveStore.MAIN_FILE, FileAccess.WRITE)
	main.store_string(old_text)
	main.close()
	var result := store.read()
	check(result["status"] == SaveFormat.Status.OK and result["data"]["save_version"] == 3,
		"the old save opens at the current version")
	check(FileAccess.get_file_as_string(TEST_SAVE_DIR + "save.v1.json") == old_text,
		"a copy of the original is kept before the migration")
	return true


func test_store_blocks_a_save_that_cannot_migrate() -> bool:
	var broken_step: Array[Callable] = [func(_data: Dictionary) -> Variant: return null]
	var store := empty_store(2, broken_step)
	var good_backup := save_of_week(2)
	good_backup["save_version"] = 2
	store.write(good_backup)
	var old_text := JSON.stringify(save_of_week(5))  # Version 1: needs the broken step.
	var main := FileAccess.open(TEST_SAVE_DIR + SaveStore.MAIN_FILE, FileAccess.WRITE)
	main.store_string(old_text)
	main.close()
	var result := store.read()
	check(result["status"] == SaveFormat.Status.CANNOT_MIGRATE, "a failed migration blocks the save")
	check(result["used_backup"] == false, "a failed migration does not fall back to the backup")
	check(FileAccess.get_file_as_string(TEST_SAVE_DIR + SaveStore.MAIN_FILE) == old_text,
		"the save that cannot migrate stays the same")
	return true


func test_store_does_not_back_up_an_invalid_main_file() -> bool:
	var store := empty_store()
	store.write(save_of_week(2))
	store.write(save_of_week(3))
	var main := FileAccess.open(TEST_SAVE_DIR + SaveStore.MAIN_FILE, FileAccess.WRITE)
	main.store_string("{\"save_version\": 1, \"ga")
	main.close()
	store.write(save_of_week(4))
	var backup: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_DIR + SaveStore.BACKUP_FILE))
	check(backup is Dictionary and int(backup["game"]["week"]) == 2,
		"writing over an invalid main file keeps the good backup")
	check(int(store.read()["data"]["game"]["week"]) == 4, "the new save is in the main file")
	return true


# --- Routine, training and monster sheet (vault/Treino semanal.md, vault/Atributos de estado.md) ---

const REST := Routine.REST


## A game with 1 hatched monster with known growth rates (1.0) and no aspects.
func game_with_monster(game_seed: int) -> Game:
	var game := game_with_eggs(game_seed, 1)
	var monster := incubate_and_hatch(game, "fogo", [[0, 2, 2], [0, 2, 2], [0, 2, 2], [0, 2, 2]])
	monster.growth_rates.assign([1.0, 1.0, 1.0, 1.0, 1.0, 1.0])
	monster.aspects.clear()
	return game


func fatigue_rule(threshold: int, action: int) -> Dictionary:
	return {"attribute": Routine.Attribute.FATIGUE, "threshold": threshold, "action": action}


func stress_rule(threshold: int, action: int) -> Dictionary:
	return {"attribute": Routine.Attribute.STRESS, "threshold": threshold, "action": action}


func aspect_list(ids: Array) -> Array[Aspect]:
	var rules := load_rules()
	var list: Array[Aspect] = []
	for aspect_id: String in ids:
		list.append(rules.aspect_by_id(aspect_id))
	return list


func test_new_monster_starts_with_rest() -> bool:
	var game := game_with_eggs(21, 1)
	var monster := incubate_and_hatch(game, "fogo", [[0, 2, 2], [0, 2, 2], [0, 2, 2], [0, 2, 2]])
	check(monster.routine.steps == [REST] and monster.routine.rules.is_empty(), "a new monster has the routine 'rest'")
	check(monster.stress == 0 and monster.fatigue == 0 and monster.age == 1, "a new monster has no stress, no fatigue, age 1")
	check(game.next_action(monster) == REST, "the next action of a new monster is rest")
	var stats := monster.stats.duplicate()
	var report := game.advance_week()
	check(monster.stats == stats, "a week of rest does not change the stats")
	check(report["actions"].size() == 1 and report["actions"][0]["monster"] == monster.id
		and report["actions"][0]["action"] == REST, "the report shows the rest")
	return true


func test_first_true_rule_wins_and_list_does_not_move() -> bool:
	var game := game_with_monster(22)
	var monster: Monster = game.monsters[0]
	var power := Monster.Stat.POWER
	var speed := Monster.Stat.SPEED
	check(game.set_routine(monster.id, [power, speed],
		[stress_rule(50, Monster.Stat.LIFE), fatigue_rule(60, REST), fatigue_rule(65, Monster.Stat.DEFENSE)]) == "",
		"a routine with 2 steps and 3 rules is accepted")
	monster.fatigue = 70
	check(game.next_action(monster) == REST, "the first true rule decides, not a later true rule")
	var stats := monster.stats.duplicate()
	var report := game.advance_week()
	check(report["actions"][0]["action"] == REST and monster.stats == stats and monster.fatigue == 30,
		"the monster rests in the week of the rule")
	check(game.next_action(monster) == power, "the list did not move in the week of the rule")
	report = game.advance_week()
	check(report["actions"][0]["action"] == power and report["actions"][0]["gain"] > 0,
		"with no true rule, the monster trains the first step and the report shows the gain")
	check(game.next_action(monster) == speed, "then the list moves to the next step")
	check(game.advance_week()["actions"][0]["action"] == speed and monster.routine.plan(1) == [power],
		"the list repeats")
	return true


func test_list_restarts_when_it_changes() -> bool:
	var game := game_with_monster(23)
	var monster: Monster = game.monsters[0]
	var steps: Array[int] = [Monster.Stat.POWER, Monster.Stat.SPEED, Monster.Stat.LIFE]
	game.set_routine(monster.id, steps, [])
	game.advance_week()
	check(game.next_action(monster) == Monster.Stat.SPEED, "after 1 week the list is at step 2")
	game.set_routine(monster.id, steps.duplicate(), [fatigue_rule(90, REST)])
	check(game.next_action(monster) == Monster.Stat.SPEED, "a change of the rules only does not restart the list")
	game.set_routine(monster.id, [Monster.Stat.SPEED, Monster.Stat.POWER, Monster.Stat.LIFE], [])
	check(game.next_action(monster) == Monster.Stat.SPEED and monster.routine.next_step == 0,
		"a new list starts again at step 1")
	return true


func test_routine_over_limits_is_refused() -> bool:
	var game := game_with_monster(24)
	var monster: Monster = game.monsters[0]
	var eight: Array[int] = [0, 1, 2, 3, 4, 5, REST, 0]
	var three: Array[Dictionary] = [fatigue_rule(60, REST), stress_rule(70, REST), fatigue_rule(90, REST)]
	check(game.set_routine(monster.id, eight, three) == "", "8 steps and 3 rules are accepted")
	check(Routine.MAX_THRESHOLD == 100, "the screens read the top rule value from Routine")
	var nine := eight.duplicate()
	nine.append(1)
	var four := three.duplicate()
	four.append(fatigue_rule(10, REST))
	var bad := {
		"9 steps": [nine, []],
		"4 rules": [[0], four],
		"no step": [[], []],
		"unknown action in the list": [[6], []],
		"unknown action in a rule": [[0], [fatigue_rule(60, 7)]],
		"threshold above 100": [[0], [fatigue_rule(101, REST)]],
		"unknown attribute": [[0], [{"attribute": 5, "threshold": 60, "action": REST}]],
		"rule with no threshold": [[0], [{"attribute": Routine.Attribute.FATIGUE, "action": REST}]],
	}
	for label: String in bad:
		var steps: Array[int] = []
		steps.assign(bad[label][0])
		var rules: Array[Dictionary] = []
		rules.assign(bad[label][1])
		check(game.set_routine(monster.id, steps, rules) != "", "a routine with %s is refused" % label)
	check(monster.routine.steps == eight and monster.routine.rules.size() == 3, "a refused routine changes nothing")
	check(game.set_routine(999, [0], []) != "", "a routine for a monster not in the ranch is refused")
	return true


func test_training_gain_follows_rate_fatigue_aspects_and_phase() -> bool:
	var monster := make_test_monster()
	monster.aspects = aspect_list(["esforcado", "rebelde"])
	# 10 × 1.0 × 1.0 × (1 + 0.1 + 0.1) × 1.25 = 15
	check(monster.train(Monster.Stat.LIFE, load_rules(), 1.25) == 15, "gain = 10 × rate × fatigue × (1 + aspects) × phase")
	monster.fatigue = 40
	# 10 × 1.0 × 0.8 × 1.2 × 0.5 = 4.8
	check(monster.train(Monster.Stat.LIFE, load_rules(), 0.5) == 5, "the fatigue factor and the old phase reduce the gain")
	monster.aspects = aspect_list(["leal", "calmo"])
	monster.fatigue = 0
	# 10 × 1.0 × 1.0 × (1 − 0.05 − 0.05) × 1.25 = 11.25 → 11
	check(monster.train(Monster.Stat.LIFE, load_rules(), 1.25) == 11, "aspects with a cost reduce the gain")
	return true


func test_phase_training_factor() -> bool:
	var rules := load_rules()
	check(rules.routine_max_steps == 8 and rules.routine_max_rules == 3, "the routine limits are in the data")
	check(rules.phase_training_factor(1) == 1.25 and rules.phase_training_factor(40) == 1.25, "young: weeks 1 to 40, ×1.25")
	check(rules.phase_training_factor(41) == 1.0 and rules.phase_training_factor(110) == 1.0, "prime: weeks 41 to 110, ×1.0")
	check(rules.phase_training_factor(111) == 0.5 and rules.phase_training_factor(156) == 0.5, "old: weeks 111 to 156, ×0.5")
	return true


func test_routine_training_uses_the_formula() -> bool:
	var game := game_with_monster(25)
	var monster: Monster = game.monsters[0]
	monster.aspects = aspect_list(["calmo", "robusto", "sensivel"])
	game.set_routine(monster.id, [Monster.Stat.INTELLIGENCE], [])
	var before := monster.stats[Monster.Stat.INTELLIGENCE]
	var report := game.advance_week()
	# Young monster: 10 × 1.0 × 1.0 × 0.95 × 1.25 = 11.875 → 12
	check(report["actions"][0]["gain"] == 12 and monster.stats[Monster.Stat.INTELLIGENCE] == before + 12,
		"the routine training uses rate, fatigue, aspects and the young phase")
	check(monster.fatigue == 15, "Robusto adds 5 fatigue less on each training")
	monster.aspects = aspect_list(["robusto"])
	monster.age = 50
	monster.fatigue = 0
	report = game.advance_week()
	# Prime: 10 × 1.0 × 1.0 × 1.0 × 1.0 = 10
	check(report["actions"][0]["gain"] == 10, "a monster in the prime phase trains with ×1.0")
	return true


func test_fatigue_and_stress_follow_aspects_and_limits() -> bool:
	var rules := load_rules()
	check(rules.stress_fatigue_limit == 60 and rules.stress_from_hard_training == 10
		and rules.stress_removed_by_rest == 10, "the stress rules are in the data")
	var monster := make_test_monster()
	monster.fatigue = 59
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.stress == 0, "training with fatigue below 60 adds no stress")
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.stress == 10, "training with fatigue 60 or more before the training adds 10 stress")
	monster.rest(load_rules())
	check(monster.stress == 0, "rest removes 10 stress")
	for i in 3:
		monster.rest(load_rules())
	check(monster.stress == 0 and monster.fatigue == 0, "stress and fatigue stop at 0")

	monster.aspects = aspect_list(["calmo"])
	monster.fatigue = 60
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.stress == 5, "Calmo: stress goes up 50% slower")
	monster.aspects = aspect_list(["sensivel"])
	monster.fatigue = 60
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.stress == 20, "Sensível: stress goes up 50% faster")
	monster.rest(load_rules())
	check(monster.stress == 5, "Sensível: stress goes down 50% faster")
	monster.aspects = aspect_list(["calmo"])
	monster.change_stress(15)
	check(monster.stress == 13, "Calmo: +15 becomes +8 (0.5 rounds up)")
	for i in 20:
		monster.fatigue = 100
		monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.stress == 100, "stress stops at 100")

	monster.aspects = aspect_list(["preguicoso"])
	monster.fatigue = 60
	monster.rest(load_rules())
	check(monster.fatigue == 5, "Preguiçoso: rest removes 15 fatigue more")
	monster.aspects = aspect_list(["robusto"])
	monster.fatigue = 60
	monster.rest(load_rules())
	check(monster.fatigue == 30, "Robusto: rest removes 10 fatigue less")
	monster.aspects = aspect_list(["esforcado"])
	monster.fatigue = 90
	monster.train(Monster.Stat.LIFE, load_rules())
	check(monster.fatigue == 100, "Esforçado: training adds 25, and fatigue stops at 100")
	return true


func test_grid_shows_the_routine_plan() -> bool:
	var game := game_with_monster(26)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER, REST, Monster.Stat.SPEED], [fatigue_rule(0, Monster.Stat.LIFE)])
	game.advance_week()
	var grid := game.monster_grid(monster.id)
	check(grid.size() == 12, "the grid has 12 weeks")
	check(grid[0]["week"] == game.week and grid[11]["week"] == game.week + 11, "the grid starts at the next week to play")
	var actions := grid.map(func(entry: Dictionary) -> int: return entry["routine"])
	check(actions.slice(0, 4) == [Monster.Stat.POWER, REST, Monster.Stat.SPEED, Monster.Stat.POWER],
		"the grid shows only the plan of the list: the rule decided week 1, so the list did not move")
	game.set_routine(monster.id, [Monster.Stat.DEFENSE], [])
	check(game.monster_grid(monster.id).all(func(entry: Dictionary) -> bool: return entry["routine"] == Monster.Stat.DEFENSE),
		"the grid changes at once when the routine changes")
	check(game.monster_grid(999).is_empty(), "no grid for a monster not in the ranch")
	return true


func test_grid_previews_a_draft_routine() -> bool:
	var game := game_with_monster(26)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER, Monster.Stat.SPEED], [])
	game.advance_week()
	var draft: Array[int] = [Monster.Stat.DEFENSE, REST]
	var actions := game.monster_grid(monster.id, draft).map(func(entry: Dictionary) -> int: return entry["routine"])
	check(actions.slice(0, 3) == [Monster.Stat.DEFENSE, REST, Monster.Stat.DEFENSE],
		"a new draft list shows from its step 1, as Salvar rotina would start it")
	check(monster.routine.steps == [Monster.Stat.POWER, Monster.Stat.SPEED] and monster.routine.next_step == 1,
		"the preview does not change the routine")
	var same: Array[int] = [Monster.Stat.POWER, Monster.Stat.SPEED]
	actions = game.monster_grid(monster.id, same).map(func(entry: Dictionary) -> int: return entry["routine"])
	check(actions.slice(0, 2) == [Monster.Stat.SPEED, Monster.Stat.POWER],
		"a draft equal to the current list keeps the next step")
	return true


# --- Tournaments (vault/llm/Batalha.md, Torneio; vault/llm/Progressão.md, Níveis) ---
const REGIONAL := 0
const NATIONAL := 1
const WORLD := 2


## Week and level of each edition in the calendar, in order.
func edition_keys(game: Game) -> Array:
	return game.calendar.map(func(edition: Dictionary) -> Array: return [edition["week"], edition["level"]])


func test_editions_fall_on_multiples_of_4_8_and_12() -> bool:
	var game := new_game(31)
	check(edition_keys(game) == [[4, REGIONAL], [8, REGIONAL], [8, NATIONAL], [12, REGIONAL], [12, WORLD]],
		"a new game shows the editions of the next 12 weeks: Regional 4, 8, 12, Nacional 8, Mundial 12")
	for i in 20:
		game.advance_week()
	check(edition_keys(game) == [[24, REGIONAL], [24, NATIONAL], [24, WORLD], [28, REGIONAL], [32, REGIONAL], [32, NATIONAL]],
		"in week 21 the calendar shows weeks 21 to 32, with the 3 levels in week 24")
	for edition: Dictionary in game.calendar:
		check(game.rules.breed_by_id(edition["breed"]) != null and game.rules.breed_by_id(edition["third_breed"]) != null,
			"each edition has a predominant breed and a third opponent")
	var same := new_game(31)
	for i in 20:
		same.advance_week()
	check(same.calendar == game.calendar, "the same seed gives the same editions")
	var breeds_seen := {}
	for game_seed in 20:
		for edition: Dictionary in new_game(game_seed).calendar:
			breeds_seen[edition["breed"]] = true
	check(breeds_seen.size() == 3, "the seed rolls the predominant breed among all breeds")
	return true


func test_entry_follows_the_rules_and_cancel_refunds_the_fee() -> bool:
	var game := game_with_monster(32)
	var monster: Monster = game.monsters[0]
	var balanced := Battle.Strategy.BALANCED
	check(monster.level == REGIONAL, "a new monster is in the Regional level")
	check(game.enter_tournament(monster.id, 8, NATIONAL, balanced) != "", "an entry above the level of the monster is refused")
	check(game.entries.is_empty(), "a refused entry changes nothing")
	check(game.enter_tournament(monster.id, 9, REGIONAL, balanced) != "", "an entry in a week with no edition is refused")
	check(game.enter_tournament(999, 8, REGIONAL, balanced) != "", "an entry of a monster not in the ranch is refused")
	check(game.enter_tournament(monster.id, 8, REGIONAL, balanced) == "", "an entry at the level of the monster is accepted")
	check(game.enter_tournament(monster.id, 8, REGIONAL, balanced) != "", "the same monster cannot enter the same week twice")

	monster.level = NATIONAL
	var fee: int = game.rules.tournament_levels[NATIONAL].entry_fee
	check(game.enter_tournament(monster.id, 8, NATIONAL, balanced) != "",
		"a monster cannot enter 2 levels in the same week")
	check(game.cancel_entry(8, REGIONAL) == "" and game.entries.is_empty(), "the player can cancel an entry")
	game.money = fee - 1
	check(game.enter_tournament(monster.id, 8, NATIONAL, balanced) != "" and game.money == fee - 1,
		"an entry with less money than the fee is refused")
	game.money = 1000
	check(game.enter_tournament(monster.id, 8, NATIONAL, Battle.Strategy.ATTACK) == "", "the Nacional entry is accepted")
	check(game.money == 1000 - fee, "the Nacional entry costs the fee")
	check(game.enter_tournament(monster.id, 8, REGIONAL, balanced) != "", "the monster is already in an edition of this week")
	check(game.set_entry_strategy(8, NATIONAL, Battle.Strategy.GUARD) == ""
		and game.entry_of(8, NATIONAL)["strategy"] == Battle.Strategy.GUARD, "the player can change the strategy of an entry")
	check(game.cancel_entry(8, NATIONAL) == "" and game.money == 1000, "cancel before the week gives the fee back")
	check(game.cancel_entry(8, NATIONAL) != "", "cancel of an edition with no entry is refused")
	check(game.set_entry_strategy(8, NATIONAL, balanced) != "", "a strategy change with no entry is refused")
	return true


func test_cancel_entries_of_a_monster_refunds_every_fee() -> bool:
	var game := game_with_monster(33)
	var monster: Monster = game.monsters[0]
	monster.level = WORLD
	game.money = 2000
	game.enter_tournament(monster.id, 16, REGIONAL, Battle.Strategy.BALANCED)
	game.enter_tournament(monster.id, 8, NATIONAL, Battle.Strategy.BALANCED)
	game.enter_tournament(monster.id, 12, WORLD, Battle.Strategy.BALANCED)
	check(game.entries.size() == 3, "the monster has 3 entries")
	var fees: int = game.rules.tournament_levels[NATIONAL].entry_fee + game.rules.tournament_levels[WORLD].entry_fee
	check(game.money == 2000 - fees, "the entries cost the fees")
	game.cancel_entries_of(monster.id)
	check(game.entries.is_empty() and game.money == 2000, "cancelling all entries of a monster gives every fee back")
	return true


func test_level_stat_range_follows_the_vault_table() -> bool:
	var game := new_game(34)
	# vault/llm/Batalha.md, Oponentes: Regional 330 to 450, Nacional 540 to 690, Mundial 780 to 960.
	var expected := [[330, 450], [540, 690], [780, 960]]
	for level in 3:
		var stat_range := game.level_stat_range(level)
		check(absi(stat_range[0] - expected[level][0]) <= 30 and absi(stat_range[1] - expected[level][1]) <= 30,
			"the stat range of level %d is near the vault table: %s" % [level, stat_range])
	var tatuco := game.rules.breed_by_id("tatuco")
	var stats := game.opponent_stats(tatuco, 10)
	check(stats[Monster.Stat.DEFENSE] == tatuco.initial_stats[Monster.Stat.DEFENSE] + roundi(10 * tatuco.growth_rates[Monster.Stat.DEFENSE]),
		"an opponent gets 1 × the breed rate per stat per training week")
	return true


## Plays weeks until the week to play is edition_week.
func advance_to(game: Game, edition_week: int) -> void:
	while game.week < edition_week:
		game.advance_week()


func set_all_stats(monster: Monster, value: int) -> void:
	for i in Monster.STAT_COUNT:
		monster.stats[i] = value


func test_tournament_uses_the_week_action_adds_20_fatigue_and_no_stat_gain() -> bool:
	var game := game_with_monster(35)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER, Monster.Stat.SPEED], [fatigue_rule(0, Monster.Stat.LIFE)])
	check(game.enter_tournament(monster.id, 8, REGIONAL, Battle.Strategy.ATTACK) == "", "the monster enters the Regional of week 8")
	advance_to(game, 8)
	check(game.next_action(monster) == Game.TOURNAMENT, "the entry decides the action of the week, before the rules")
	var stats := monster.stats.duplicate()
	var fatigue := monster.fatigue
	var next_step := monster.routine.next_step
	var report := game.advance_week()
	check(monster.stats == stats, "the tournament gives no stat gain")
	check(monster.fatigue == mini(fatigue + 20, 100), "the tournament adds 20 fatigue")
	check(monster.routine.next_step == next_step, "the list does not move in the tournament week")
	check(report["actions"][0]["action"] == Game.TOURNAMENT and report["actions"][0]["gain"] == 0,
		"the report shows the tournament as the action of the week")
	check(report["tournaments"].size() == 1, "the report has the tournament result")
	var result: Dictionary = report["tournaments"][0]
	check(result["table"].size() == 4, "the table has 4 monsters")
	check(result["fights"].size() == 3, "the report has the 3 fights of the monster of the player")
	var points := 0
	for row: Dictionary in result["table"]:
		points += row["points"]
	check(points == 6, "the 6 fights give 6 points in the table")
	check(result["fights"].all(func(fight: Dictionary) -> bool: return not fight["events"].is_empty()),
		"each fight of the player has its log")
	check(monster.wins == result["table"].filter(func(row: Dictionary) -> bool: return row["fighter"] == 0)[0]["points"],
		"the wins of the monster count its fights won")
	check(monster.last_strategy == Battle.Strategy.ATTACK, "the monster keeps the last strategy used")
	check(game.entries.is_empty(), "the entry goes away after the tournament")
	check(JSON.parse_string(JSON.stringify(report)) is Dictionary, "the report can go in the JSON save")
	return true


func test_champion_gets_prize_egg_and_level_only_at_current_level() -> bool:
	var game := game_with_monster(36)
	var monster: Monster = game.monsters[0]
	set_all_stats(monster, 999)
	game.enter_tournament(monster.id, 8, REGIONAL, Battle.Strategy.BALANCED)
	advance_to(game, 8)
	monster.stress = 50
	var money := game.money
	var eggs := game.eggs.size()
	var result: Dictionary = game.advance_week()["tournaments"][0]
	var prize: int = game.rules.tournament_levels[REGIONAL].champion_prize
	check(result["place"] == 0 and game.money == money + prize, "the champion gets the champion prize")
	check(monster.titles == 1 and monster.wins == 3, "the champion gets 1 title and 3 wins")
	check(monster.stress == 20, "3 wins remove 30 stress at the end of the tournament")
	check(game.eggs.size() == eggs + 1 and game.eggs.back().breed == monster.breed and game.eggs.back().id == result["egg"],
		"the champion at its level gets an egg of its breed")
	var egg: Egg = game.eggs.back()
	var level_data: TournamentLevel = game.rules.tournament_levels[REGIONAL]
	var alleles_ok := true
	for parent: Monster in [egg.father, egg.mother]:
		for i in Monster.STAT_COUNT:
			for allele: float in [parent.alleles_a[i], parent.alleles_b[i]]:
				var factor := allele / egg.breed.growth_rates[i] - 1.0
				if factor < level_data.egg_allele_min - EPSILON or factor > level_data.egg_allele_max + EPSILON:
					alleles_ok = false
	check(alleles_ok, "the prize egg uses the allele range of the level")
	check(monster.level == NATIONAL and result["level_up"], "the champion at its level goes up 1 level")

	game.enter_tournament(monster.id, 12, REGIONAL, Battle.Strategy.BALANCED)
	advance_to(game, 12)
	money = game.money
	eggs = game.eggs.size()
	result = game.advance_week()["tournaments"][0]
	check(result["place"] == 0 and game.money == money + prize, "the champion below its level gets the money")
	check(game.eggs.size() == eggs and result["egg"] == 0, "the champion below its level gets no egg")
	check(monster.level == NATIONAL and not result["level_up"], "the champion below its level does not go up")
	return true


func test_runner_up_gets_the_runner_up_prize() -> bool:
	var prize: int = load_rules().tournament_levels[REGIONAL].runner_up_prize
	var found := false
	for game_seed in range(40, 80):
		var game := game_with_monster(game_seed)
		var monster: Monster = game.monsters[0]
		set_all_stats(monster, 75)
		game.enter_tournament(monster.id, 8, REGIONAL, Battle.Strategy.BALANCED)
		advance_to(game, 8)
		var money := game.money
		var eggs := game.eggs.size()
		var result: Dictionary = game.advance_week()["tournaments"][0]
		if result["place"] == 1:
			found = true
			check(game.money == money + prize and game.eggs.size() == eggs and monster.level == REGIONAL,
				"the runner-up gets the runner-up prize, no egg and no level")
			break
		if result["place"] > 1:
			check(game.money == money, "3rd and 4th places get no prize")
	check(found, "some seed gives a runner-up")
	return true


func test_tie_break_uses_life_then_seed() -> bool:
	check(Game.standings([2, 1, 2, 1], [120.0, 90.0, 150.0, 30.0], 7) == [2, 0, 1, 3],
		"more points first, then more life left")
	var orders := {}
	for tie_seed in 20:
		var order := Game.standings([1, 1, 2, 2], [50.0, 50.0, 80.0, 80.0], tie_seed)
		check(order == Game.standings([1, 1, 2, 2], [50.0, 50.0, 80.0, 80.0], tie_seed), "the same seed gives the same order")
		check(order.slice(0, 2).has(2) and order.slice(0, 2).has(3), "the tie on points and life stays inside the same places")
		orders[order] = true
	check(orders.size() > 1, "with equal points and life, the seed decides")
	return true


func test_obedience_follows_the_formula_with_its_parts() -> bool:
	var game := game_with_monster(37)
	var monster: Monster = game.monsters[0]
	monster.stats[Monster.Stat.INTELLIGENCE] = 50
	monster.age = 10
	monster.aspects = aspect_list(["leal"])
	monster.stress = 40
	monster.fatigue = 80
	# 40 + 50 ÷ 5 − 10 (young) + 15 (Leal) − 40 ÷ 4 − (80 − 60) ÷ 2 = 35 (vault/Atributos de estado.md).
	check(game.obedience(monster) == 35, "obedience follows the formula of the vault")
	var texts := game.obedience_parts(monster).map(func(part: Dictionary) -> String: return part["text"])
	check(texts == ["Base", "Inteligência", "Fase jovem", "Leal", "Estresse", "Fadiga"], "the sheet gets each part of the sum")
	monster.stats[Monster.Stat.INTELLIGENCE] = 900
	monster.age = 50
	monster.aspects.clear()
	monster.stress = 0
	monster.fatigue = 0
	check(game.obedience(monster) == 80, "Intelligence adds at most 40")
	check(game.rules.obedience_max == 100, "the obedience limit is in the data")
	check(not game.may_skip_orders(monster), "obedience 80 obeys every order")
	monster.stats[Monster.Stat.INTELLIGENCE] = 50
	monster.stress = 8
	# 40 + 10 − 2 = 48: below 50, the monster can skip its action (vault/llm/Batalha.md).
	check(game.obedience(monster) == 48 and game.may_skip_orders(monster), "below 50 the monster can skip its action")
	monster.stress = 0
	check(game.obedience(monster) == 50 and not game.may_skip_orders(monster), "obedience 50 obeys every order")
	return true


func test_grid_shows_tournaments_with_entry() -> bool:
	var game := game_with_monster(38)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER, Monster.Stat.SPEED], [])
	game.enter_tournament(monster.id, 8, REGIONAL, Battle.Strategy.BALANCED)
	var grid := game.monster_grid(monster.id)
	var week_8: Dictionary = grid.filter(func(entry: Dictionary) -> bool: return entry["week"] == 8)[0]
	check(week_8["tournament"] == REGIONAL, "the grid shows the tournament with entry")
	check(grid.filter(func(entry: Dictionary) -> bool: return entry["tournament"] != -1).size() == 1,
		"the other weeks have no tournament")
	var plan := grid.filter(func(entry: Dictionary) -> bool: return entry["tournament"] == -1) \
		.map(func(entry: Dictionary) -> int: return entry["routine"])
	check(plan.slice(0, 4) == [Monster.Stat.POWER, Monster.Stat.SPEED, Monster.Stat.POWER, Monster.Stat.SPEED],
		"the list does not move in the tournament week")
	return true


# --- Age, death and memorial (vault/Treino semanal.md, Tempo de vida) ---

func test_phase_changes_at_weeks_41_and_111() -> bool:
	var game := game_with_monster(30)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER], [])
	monster.age = 39
	var report := game.advance_week()
	check(monster.age == 40 and report["phase_changes"].is_empty(), "week 40 of life is still young")
	monster.fatigue = 0
	report = game.advance_week()
	check(monster.age == 41 and report["phase_changes"] == [{"monster": monster.id, "phase": 1}],
		"the prime phase starts in week 41 of life")
	monster.fatigue = 0
	report = game.advance_week()
	# 10 × 1.0 × 1.0 × 1.0 × 1.0 = 10 (young would give 12.5 → 13)
	check(report["actions"][0]["gain"] == 10, "in week 41 the training uses the prime factor")
	monster.age = 110
	monster.fatigue = 0
	report = game.advance_week()
	check(report["actions"][0]["gain"] == 10 and monster.age == 111
		and report["phase_changes"] == [{"monster": monster.id, "phase": 2}],
		"week 110 trains as prime, and the old phase starts in week 111")
	monster.fatigue = 0
	report = game.advance_week()
	check(report["actions"][0]["gain"] == 5, "in week 111 the training uses the old factor")
	return true


func test_old_stats_fall_2_percent_every_4_weeks_from_114() -> bool:
	var game := game_with_monster(31)
	var monster: Monster = game.monsters[0]
	monster.stats.assign([500, 999, 20, 26, 100, 250])
	monster.age = 112
	game.advance_week()
	check(monster.age == 113 and monster.stats == [500, 999, 20, 26, 100, 250], "no decline before week 114")
	game.advance_week()
	# 2% rounded: 10, 19.98 → 20, 0.4 → 0, 0.52 → 1, 2, 5.
	check(monster.age == 114 and monster.stats == [490, 979, 20, 25, 98, 245],
		"in week 114 each stat loses 2%, rounded")
	for i in 3:
		game.advance_week()
	check(monster.age == 117 and monster.stats == [490, 979, 20, 25, 98, 245], "no decline in weeks 115 to 117")
	game.advance_week()
	check(monster.age == 118 and monster.stats == [480, 959, 20, 24, 96, 240], "the next decline is in week 118 (0.5 rounds up)")
	return true


func test_unlocked_skill_is_not_lost_in_the_decline() -> bool:
	var game := game_with_monster(32)
	var monster: Monster = game.monsters[0]
	check(monster.unlocked_skills == [0], "a newborn has only the basic skill")
	var top := 0
	for i in monster.breed.skills.size():
		if monster.breed.skills[i].unlock_min > monster.breed.skills[top].unlock_min:
			top = i
	var skill := monster.breed.skills[top]
	monster.stats[skill.scale_stat] = skill.unlock_min - 1
	game.advance_week()
	check(not top in monster.unlocked_skills, "a stat below the minimum does not unlock the skill")
	monster.stats[skill.scale_stat] = skill.unlock_min
	monster.age = 113
	game.advance_week()
	check(monster.age == 114 and monster.stats[skill.scale_stat] < skill.unlock_min,
		"the stat reached the minimum, and the decline took it below the minimum again")
	check(top in monster.unlocked_skills, "the skill unlocked by the training stays after the decline")
	return true


func test_warning_when_8_weeks_of_life_are_left() -> bool:
	var game := game_with_monster(33)
	var monster: Monster = game.monsters[0]
	monster.age = 147
	var report := game.advance_week()
	check(monster.age == 148 and report["life_warnings"] == [monster.id],
		"the report warns in week 148 of life: 8 weeks are left (149 to 156)")
	report = game.advance_week()
	check(report["life_warnings"].is_empty(), "the warning comes only once")
	return true


func test_monster_dies_in_week_156_and_goes_to_the_memorial() -> bool:
	var game := game_with_monster(34)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER], [])
	monster.age = 155
	var report := game.advance_week()
	check(game.monsters.size() == 1 and monster.age == 156 and report["deaths"].is_empty(),
		"the monster is alive in week 156 of life")
	game.money = 0
	var power_before := monster.stats[Monster.Stat.POWER]
	report = game.advance_week()
	check(report["actions"].size() == 1 and monster.stats[Monster.Stat.POWER] > power_before,
		"the monster does the action of its last week")
	check(game.monsters.is_empty() and game.free_slots() == game.slots, "the dead monster leaves its slot")
	var record := {"id": monster.id, "name": monster.name, "breed": monster.breed.id,
		"stats": monster.stats, "wins": 0, "titles": 0}
	check(report["deaths"] == [record], "the report has the death with the record")
	check(game.memorial == [record], "the memorial has the record: name, breed, final stats, wins and titles")
	check(report["free_egg"] and game.eggs.size() == 1,
		"with no monster, no egg and no money after the death, the free egg comes")
	return true


func test_death_cancels_future_entries_and_gives_the_fees_back() -> bool:
	var game := game_with_monster(39)
	var monster: Monster = game.monsters[0]
	monster.level = WORLD
	monster.wins = 7
	monster.titles = 2
	game.money = 1000
	game.enter_tournament(monster.id, 8, NATIONAL, Battle.Strategy.BALANCED)
	game.enter_tournament(monster.id, 12, WORLD, Battle.Strategy.BALANCED)
	var fees: int = game.rules.tournament_levels[NATIONAL].entry_fee + game.rules.tournament_levels[WORLD].entry_fee
	check(game.money == 1000 - fees, "the 2 entries cost the fees")
	monster.age = game.rules.lifespan_weeks
	var report := game.advance_week()
	check(game.monsters.is_empty() and report["deaths"].size() == 1, "the monster dies")
	check(game.entries.is_empty(), "the death cancels the future entries")
	check(game.money == 1000, "the death gives the fees back")
	check(game.memorial[0]["wins"] == 7 and game.memorial[0]["titles"] == 2, "the memorial keeps the wins and titles")
	return true


func test_grid_shows_phase_changes_and_death() -> bool:
	var game := game_with_monster(35)
	var monster: Monster = game.monsters[0]
	monster.age = 38
	var grid := game.monster_grid(monster.id)
	var changes := grid.map(func(entry: Dictionary) -> int: return entry["phase_change"])
	check(changes == [-1, -1, -1, 1, -1, -1, -1, -1, -1, -1, -1, -1],
		"the grid marks the prime phase in the week of life 41 (3 weeks after week 38)")
	check(grid.all(func(entry: Dictionary) -> bool: return not entry["death"]), "a young monster has no death in the grid")
	monster.age = 150
	grid = game.monster_grid(monster.id)
	check(grid.size() == 7 and grid[6]["death"] and grid[6]["week"] == game.week + 6,
		"the grid ends with the death in the week of life 156")
	check(grid.slice(0, 6).all(func(entry: Dictionary) -> bool: return not entry["death"]),
		"only the last week of life has the death")
	monster.age = 109
	check(game.monster_grid(monster.id)[2]["phase_change"] == 2, "the grid marks the old phase in week 111")
	return true


# --- Breeding (vault/llm/Procriação.md) ---

## A game with a male and a female of the same breed in the prime phase. They come from the
## fictitious parents of a shop egg, so each seed gives other alleles and aspects.
func game_with_pair(game_seed: int) -> Game:
	var game := new_game(game_seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = game_seed
	var breed: Breed = game.rules.breeds[game_seed % game.rules.breeds.size()]
	var egg := Egg.from_random_parents(breed, rng, -0.1, 0.1, game.rules.aspects)
	for parent: Monster in [egg.father, egg.mother]:
		parent.id = game.new_entity_id()
		parent.name = "Pai" if parent.sex == Monster.Sex.MALE else "Mãe"
		parent.stats.assign(breed.initial_stats)
		parent.age = 50
		parent.unlock_skills()
		game.monsters.append(parent)
	return game


func father_of(game: Game) -> Monster:
	return game.monsters[0]


func mother_of(game: Game) -> Monster:
	return game.monsters[1]


func test_conception_gives_an_egg_after_9_weeks() -> bool:
	var game := game_with_pair(1)
	var mother := mother_of(game)
	var father := father_of(game)
	check(game.mark_conception(mother.id, father.id) == "", "a prime pair can conceive")
	for i in 8:
		var week_report := game.advance_week()
		check(week_report["gestation_eggs"].is_empty(), "no egg before the end of the gestation (week %d)" % (i + 1))
	check(game.eggs.is_empty() and mother.gestation_left == 1, "the mother is in the last week of the gestation")
	var report := game.advance_week()
	check(game.eggs.size() == 1 and report["gestation_eggs"] == [game.eggs[0].id],
		"after 9 weeks the egg goes to the stored eggs")
	var egg: Egg = game.eggs[0]
	check(egg.breed == mother.breed and egg.mother.alleles_a == mother.alleles_a
		and egg.father.alleles_b == father.alleles_b, "the egg has the breed and a copy of the parents")
	check(egg.price == game.rules.egg_price(egg.expected_quality()), "the egg has a price from the parents' rates")
	check(mother.gestation_left == 0 and mother.gestation_egg == null, "the mother is not pregnant after the egg")
	return true


func blocked_reason(game: Game) -> String:
	return game.breeding_pairs()[0]["blocked"]


func test_each_block_refuses_the_conception_with_its_reason() -> bool:
	var game := game_with_pair(2)
	var mother := mother_of(game)
	var father := father_of(game)
	var pairs := game.breeding_pairs()
	check(pairs.size() == 1 and pairs[0]["mother"] == mother.id and pairs[0]["father"] == father.id
		and pairs[0]["blocked"] == "" and not pairs[0]["marked"], "the ranch has 1 free pair")

	father.age = 40
	var young := "Pai é jovem: só procria na fase auge ou velho."
	check(blocked_reason(game) == young and game.mark_conception(mother.id, father.id) == young,
		"a young parent blocks the pair")
	father.age = 41
	check(blocked_reason(game) == "", "a parent in the prime phase can breed")

	mother.age = 148
	var no_life := "Mãe não tem 9 semanas de vida restantes para a gestação."
	check(blocked_reason(game) == no_life and game.mark_conception(mother.id, father.id) == no_life,
		"a mother with less than 9 weeks of life is blocked")
	mother.age = 147
	check(blocked_reason(game) == "", "a mother in week 147 of life can conceive")
	mother.age = 50

	game.week = 4
	game.money = 1000
	game.enter_tournament(father.id, 4, 0, Battle.Strategy.BALANCED)
	var entry := "Pai tem inscrição no torneio nesta semana."
	check(blocked_reason(game) == entry and game.mark_conception(mother.id, father.id) == entry,
		"a tournament entry in the same week blocks the pair")
	game.cancel_entry(4, 0)

	check(game.mark_conception(mother.id, father.id) == "", "the free pair conceives")
	check(game.breeding_pairs()[0]["marked"], "the pair shows the mark")
	check(game.enter_tournament(father.id, 4, 0, Battle.Strategy.BALANCED)
		== "Este monstro tem uma concepção marcada nesta semana.",
		"a parent with a marked conception cannot enter a tournament in the same week")
	check(game.unmark_conception(mother.id, father.id) == "" and not game.breeding_pairs()[0]["marked"],
		"the player can remove the mark")
	check(game.unmark_conception(mother.id, father.id) == "Este par não tem concepção marcada nesta semana.",
		"removing a mark that does not exist is refused")
	game.mark_conception(mother.id, father.id)
	game.advance_week()
	var pregnant := "Mãe já está grávida."
	check(blocked_reason(game) == pregnant and game.mark_conception(mother.id, father.id) == pregnant,
		"a pregnant mother is blocked")
	for i in 8:
		game.advance_week()
	var recovery := "Mãe está em recuperação depois do ovo: faltam 3 semanas."
	check(blocked_reason(game) == recovery and game.mark_conception(mother.id, father.id) == recovery,
		"a mother in recovery is blocked")
	check(game.mark_conception(father.id, mother.id) == "O par precisa de 1 fêmea (a mãe) e 1 macho (o pai).",
		"a pair with the sexes swapped is refused")
	return true


func test_conception_uses_the_action_of_both_parents_and_adds_no_fatigue() -> bool:
	var game := game_with_pair(3)
	var mother := mother_of(game)
	var father := father_of(game)
	for parent: Monster in [mother, father]:
		game.set_routine(parent.id, [Monster.Stat.POWER, Monster.Stat.SPEED], [])
		parent.fatigue = 30
		parent.stress = 20
	game.mark_conception(mother.id, father.id)
	check(game.next_action(mother) == Game.CONCEPTION and game.next_action(father) == Game.CONCEPTION,
		"the next action of both parents is the conception")
	var stats_before := [mother.stats.duplicate(), father.stats.duplicate()]
	var report := game.advance_week()
	check(report["actions"].all(func(entry: Dictionary) -> bool:
		return entry["action"] == Game.CONCEPTION and entry["gain"] == 0), "the 2 parents spend the week action on the conception")
	check(report["conceptions"] == [{"mother": mother.id, "father": father.id, "egg": mother.gestation_egg.id}],
		"the report has the conception")
	check(mother.fatigue == 30 and father.fatigue == 30 and mother.stress == 20 and father.stress == 20,
		"the conception adds no fatigue and no stress")
	check([mother.stats, father.stats] == stats_before, "the conception gives no stat gain")
	check(mother.routine.next_step == 0 and father.routine.next_step == 0, "the list does not move in the conception week")
	check(game.conceptions.is_empty(), "the mark ends with the week")
	report = game.advance_week()
	check(report["actions"].all(func(entry: Dictionary) -> bool: return entry["action"] == Monster.Stat.POWER),
		"the pregnant mother and the father follow the routine the next week")
	return true


func test_mother_waits_3_weeks_after_the_egg_and_father_has_no_wait() -> bool:
	var game := game_with_pair(4)
	var mother := mother_of(game)
	var father := father_of(game)
	var second := Monster.from_dict(mother.to_dict(), game.rules)
	second.id = game.new_entity_id()
	second.name = "Segunda"
	game.monsters.append(second)
	game.mark_conception(mother.id, father.id)
	game.advance_week()
	check(game.mark_conception(second.id, father.id) == "", "the father can conceive again the next week")
	for i in 8:
		game.advance_week()
	check(game.eggs.size() == 1, "the egg of the first mother is out")
	var weeks_blocked := 0
	while game.conception_refusal(mother.id, father.id) != "" and weeks_blocked < 10:
		weeks_blocked += 1
		game.advance_week()
	check(weeks_blocked == 3, "the mother waits 3 weeks after the egg (waited %d)" % weeks_blocked)
	check(game.eggs.size() == 2, "the egg of the second mother is out too")
	return true


## Conceives, waits for the egg, incubates it and returns the child.
func breed_child(game: Game, game_seed: int) -> Monster:
	game.mark_conception(mother_of(game).id, father_of(game).id)
	for i in game.rules.gestation_weeks:
		game.advance_week()
	return incubate_and_hatch(game, "fogo", [[0, 0, 0], [0, 0, 0], [0, 0, 0],
		[game_seed % 4, game_seed % 5, (game_seed / 5) % 5]])


func test_child_gets_one_allele_from_each_real_parent_and_no_repeated_or_opposite_aspect() -> bool:
	var alleles_ok := true
	var aspects_ok := true
	var stats_ok := true
	var sides_seen := {}
	for game_seed in 40:
		var game := game_with_pair(game_seed)
		var mother := mother_of(game)
		var father := father_of(game)
		var child := breed_child(game, game_seed)
		for i in Monster.STAT_COUNT:
			var from_father := father.alleles_a[i] if child.alleles_a[i] == father.alleles_a[i] else father.alleles_b[i]
			var from_mother := mother.alleles_a[i] if child.alleles_b[i] == mother.alleles_a[i] else mother.alleles_b[i]
			if child.alleles_a[i] != from_father or child.alleles_b[i] != from_mother:
				alleles_ok = false
			sides_seen[child.alleles_a[i] == father.alleles_a[i]] = true
			if not is_within(child.stats[i], child.breed.initial_stats[i], 0.1):
				stats_ok = false
		if not (child.aspects.size() == 3 and child.aspects[1] in mother.aspects and child.aspects[2] in father.aspects):
			aspects_ok = false
		for aspect: Aspect in child.aspects:
			for other: Aspect in child.aspects:
				if other != aspect and (other.id == aspect.id or other.id == aspect.opposite_id):
					aspects_ok = false
	check(alleles_ok, "in 40 seeds, the child gets 1 allele of the father and 1 of the mother in each stat")
	check(sides_seen.size() == 2, "both alleles of a parent can pass to the child")
	check(stats_ok, "in 40 seeds, the initial stats of the child are the breed base ±10%")
	check(aspects_ok, "in 40 seeds, the child gets 1 aspect of the mother and 1 of the father, never repeated or opposite")
	return true


func test_egg_comes_out_after_the_father_dies_in_the_gestation() -> bool:
	var game := game_with_pair(5)
	var mother := mother_of(game)
	var father := father_of(game)
	var father_alleles := father.alleles_a.duplicate()
	game.mark_conception(mother.id, father.id)
	game.advance_week()
	father.age = game.rules.lifespan_weeks
	game.advance_week()
	check(game.monster_of(father.id) == null, "the father died in the gestation")
	for i in 7:
		game.advance_week()
	check(game.eggs.size() == 1 and game.eggs[0].father.alleles_a == father_alleles,
		"the egg comes out with the copy of the dead father")
	return true


func test_grid_shows_the_conception_and_the_gestation() -> bool:
	var game := game_with_pair(6)
	var mother := mother_of(game)
	var father := father_of(game)
	game.set_routine(mother.id, [Monster.Stat.POWER, Monster.Stat.SPEED], [])
	game.mark_conception(mother.id, father.id)
	var grid := game.monster_grid(mother.id)
	check(grid[0]["conception"] and not grid[1]["conception"] and game.monster_grid(father.id)[0]["conception"],
		"the grid of both parents marks the conception in the week to play")
	check(grid.map(func(entry: Dictionary) -> int: return entry["gestation"]) == [1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 0, 0],
		"the grid of the mother shows the 9 gestation weeks")
	check(game.monster_grid(father.id).all(func(entry: Dictionary) -> bool: return entry["gestation"] == 0),
		"the father has no gestation")
	check(grid[1]["routine"] == Monster.Stat.POWER, "the list does not move in the conception week of the grid")
	game.advance_week()
	check(game.monster_grid(mother.id)[0]["gestation"] == 2 and not game.monster_grid(mother.id)[0]["conception"],
		"the next week shows the second gestation week")
	return true


# --- Slots and monster sale (vault/llm/Economia.md, Vagas and Venda; vault/llm/Progressão.md, Rancho) ---

func test_slots_cost_1000_2000_4000_and_the_7th_is_refused() -> bool:
	var game := new_game(40)
	check(game.slots == 3, "the game starts with 3 slots")
	game.money = 999
	check(game.buy_slot() != "" and game.slots == 3 and game.money == 999, "a slot with too little money is refused")
	game.money = 7000
	check(game.next_slot_price() == 1000, "the 4th slot costs 1000")
	check(game.buy_slot() == "" and game.slots == 4 and game.money == 6000, "the 4th slot is bought for 1000")
	check(game.buy_slot() == "" and game.slots == 5 and game.money == 4000, "the 5th slot is bought for 2000")
	check(game.buy_slot() == "" and game.slots == 6 and game.money == 0, "the 6th slot is bought for 4000")
	game.money = 100000
	check(game.next_slot_price() == -1, "there is no 7th slot to buy")
	check(game.buy_slot() != "" and game.slots == 6 and game.money == 100000, "the 7th slot is refused")
	return true


func test_sale_price_follows_the_level_and_is_half_when_old() -> bool:
	var game := game_with_monster(41)
	var monster: Monster = game.monsters[0]
	var prices := []
	for level: int in [REGIONAL, NATIONAL, WORLD]:
		monster.level = level
		prices.append(game.monster_sale_price(monster))
	check(prices == [100, 300, 800], "the sale price is 100, 300 and 800 by level")
	monster.age = 110
	check(game.monster_sale_price(monster) == 800, "the last week of the prime phase has the full price")
	monster.age = 111
	check(game.monster_sale_price(monster) == 400, "the old phase has half the price")
	monster.level = REGIONAL
	check(game.monster_sale_price(monster) == 50, "an old Regional monster sells for 50")
	return true


func test_sale_that_leaves_no_monster_and_no_egg_is_refused() -> bool:
	var game := game_with_monster(42)
	var monster: Monster = game.monsters[0]
	check(game.eggs.is_empty() and game.incubations.is_empty(), "the ranch has only the monster")
	var money := game.money
	check(game.sell_monster(monster.id) != "" and game.monsters.size() == 1 and game.money == money,
		"the sale of the last monster with no egg is refused")
	check(game.sell_monster(999) != "", "the sale of a monster not in the ranch is refused")
	game.money += 1000
	game.buy_egg(0)
	money = game.money
	check(game.sell_monster(monster.id) == "", "with a stored egg, the sale is accepted")
	check(game.monsters.is_empty() and game.money == money + 100, "the monster leaves the ranch for its price")
	check(game.memorial.is_empty(), "a sold monster does not go to the memorial")
	check(game.free_slots() == game.slots, "the sale frees the slot")

	var other := game_with_monster(43)
	other.money += 1000
	other.buy_egg(0)
	check(other.start_incubation(other.eggs[0].id, "lumo") == "", "the other ranch has an egg in incubation")
	check(other.sell_monster(other.monsters[0].id) == "", "an egg in incubation counts as an egg for the sale")
	return true


func test_selling_an_entered_monster_cancels_the_entry_and_gives_the_fee_back() -> bool:
	var game := game_with_monster(44)
	var monster: Monster = game.monsters[0]
	monster.level = NATIONAL
	game.money = 2000
	game.buy_egg(0)
	game.enter_tournament(monster.id, 8, NATIONAL, Battle.Strategy.BALANCED)
	check(game.entries.size() == 1, "the monster has an entry")
	var money := game.money
	var fee: int = game.rules.tournament_levels[NATIONAL].entry_fee
	check(game.sell_monster(monster.id) == "", "the entered monster is sold")
	check(game.entries.is_empty(), "the sale cancels the entry")
	check(game.money == money + fee + 300, "the sale gives the fee back and the Nacional price")
	return true


func test_selling_a_pregnant_mother_warns_and_loses_the_egg() -> bool:
	var game := game_with_pair(7)
	var mother := mother_of(game)
	var father := father_of(game)
	check(game.sale_warning(mother.id) == "", "a mother that is not pregnant has no warning")
	game.mark_conception(mother.id, father.id)
	game.advance_week()
	check(game.sale_warning(mother.id) == "Mãe está grávida: o ovo se perde com a venda.",
		"selling a pregnant mother warns that the egg is lost")
	check(game.sale_warning(father.id) == "", "selling the father has no warning")
	check(game.sell_monster(mother.id) == "", "the pregnant mother is sold")
	for i in 8:
		game.advance_week()
	check(game.eggs.is_empty(), "the egg of the sold mother never comes out")
	return true


func test_egg_comes_out_after_the_father_is_sold_in_the_gestation() -> bool:
	var game := game_with_pair(8)
	var mother := mother_of(game)
	var father := father_of(game)
	var father_alleles := father.alleles_b.duplicate()
	game.mark_conception(mother.id, father.id)
	game.advance_week()
	check(game.sell_monster(father.id) == "", "the father is sold in the gestation")
	for i in 8:
		game.advance_week()
	check(game.eggs.size() == 1 and game.eggs[0].father.alleles_b == father_alleles,
		"the egg comes out with the copy of the sold father")
	return true


func test_selling_a_parent_removes_the_marked_conception() -> bool:
	var game := game_with_pair(9)
	var mother := mother_of(game)
	var father := father_of(game)
	game.mark_conception(mother.id, father.id)
	check(game.sell_monster(father.id) == "", "a parent with a marked conception is sold")
	check(game.conceptions.is_empty() and game.next_action(mother) == Routine.REST,
		"the mark goes away, and the other parent follows the routine")
	return true


# --- Pending items and "Avançar até um aviso" (vault/Fluxo de telas.md) ---

## The pending items with this button text.
func pending_with(game: Game, button: String) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	items.assign(game.pending().filter(func(item: Dictionary) -> bool: return item["button"] == button))
	return items


func test_pending_routine_only_rests_turns_on_and_off() -> bool:
	var game := game_with_monster(60)
	var monster: Monster = game.monsters[0]
	var items := pending_with(game, "Rotina")
	check(items.size() == 1 and items[0]["monster"] == monster.id and items[0]["screen"] == "sheet",
		"a new monster only rests: 1 pending item Rotina that opens its sheet")
	game.set_routine(monster.id, [Routine.REST], [fatigue_rule(90, Routine.REST)])
	check(pending_with(game, "Rotina").is_empty(), "a routine with a rule does not only rest")
	game.set_routine(monster.id, [Routine.REST, Monster.Stat.POWER], [])
	check(pending_with(game, "Rotina").is_empty(), "a routine with a training does not only rest")
	return true


func test_pending_fatigue_80_without_fatigue_rule_turns_on_and_off() -> bool:
	var game := game_with_monster(61)
	var monster: Monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER], [])
	monster.fatigue = 79
	check(pending_with(game, "Rotina").is_empty(), "fatigue 79 gives no pending item")
	monster.fatigue = 80
	var items := pending_with(game, "Rotina")
	check(items.size() == 1 and items[0]["monster"] == monster.id, "fatigue 80 with no fatigue rule gives a pending item Rotina")
	game.set_routine(monster.id, [Monster.Stat.POWER], [stress_rule(50, Routine.REST)])
	check(pending_with(game, "Rotina").size() == 1, "a stress rule is not a fatigue rule")
	game.set_routine(monster.id, [Monster.Stat.POWER], [fatigue_rule(90, Routine.REST)])
	check(pending_with(game, "Rotina").is_empty(), "a fatigue rule turns the pending item off")
	return true


func test_pending_tournament_at_the_monster_level_turns_on_and_off() -> bool:
	var game := game_with_monster(62)
	var monster: Monster = game.monsters[0]
	advance_to(game, 6)
	check(pending_with(game, "Inscrever").is_empty(), "no pending item 2 weeks before the Regional of week 8")
	advance_to(game, 7)
	var items := pending_with(game, "Inscrever")
	check(items.size() == 1 and items[0]["screen"] == "entry" and items[0]["week"] == 8 and items[0]["level"] == 0
		and items[0]["monster"] == monster.id, "the Regional of next week, with no entry, gives a pending item Inscrever")
	game.enter_tournament(monster.id, 8, 0, Battle.Strategy.BALANCED)
	check(pending_with(game, "Inscrever").is_empty(), "the entry turns the pending item off")
	game.cancel_entry(8, 0)
	advance_to(game, 8)
	check(pending_with(game, "Inscrever").size() == 1, "the Regional of this week, with no entry, gives the pending item")
	monster.level = 1
	advance_to(game, 11)
	check(pending_with(game, "Inscrever").is_empty(), "only editions of the monster level count: no Nacional in week 12")
	advance_to(game, 15)
	check(pending_with(game, "Inscrever").size() == 1, "the Nacional of week 16 counts for a Nacional monster")
	return true


func test_pending_pair_ready_to_breed_turns_on_and_off() -> bool:
	var game := game_with_pair(63)
	var mother := mother_of(game)
	var father := father_of(game)
	var items := pending_with(game, "Procriação")
	check(items.size() == 1 and items[0]["screen"] == "breeding", "a prime pair with no block gives a pending item Procriação")
	game.mark_conception(mother.id, father.id)
	check(pending_with(game, "Procriação").is_empty(), "a marked conception turns the pending item off")
	game.advance_week()
	check(pending_with(game, "Procriação").is_empty(), "a pregnant mother turns the pending item off")
	var young := game_with_pair(63)
	mother_of(young).age = 40
	check(pending_with(young, "Procriação").is_empty(), "a young parent turns the pending item off")
	return true


func test_pending_buttons_of_shop_eggs_and_incubation() -> bool:
	var game := new_game(64)
	check(pending_with(game, "Loja").size() == 1, "no monster and no egg gives the button Loja")
	game.buy_egg(0)
	check(pending_with(game, "Incubar").size() == 1 and pending_with(game, "Incubar")[0]["screen"] == "eggs",
		"a stored egg and a free slot give the button Incubar")
	game.start_incubation(game.eggs[0].id, "fogo")
	check(pending_with(game, "Ajustar").size() == 1 and not pending_with(game, "Ajustar")[0]["highlight"],
		"an incubation with no adjustment gives the button Ajustar, not highlighted before the 4th week")
	return true


func test_week_passes_with_every_pending_item_open() -> bool:
	var game := game_with_pair(65)
	game.money += 5000
	game.buy_slot()
	game.buy_egg(0)
	game.buy_egg(0)
	game.start_incubation(game.eggs[0].id, "fogo")
	advance_to(game, 3)
	father_of(game).fatigue = 90
	var buttons := game.pending().map(func(item: Dictionary) -> String: return item["button"])
	for button: String in ["Incubar", "Ajustar", "Rotina", "Inscrever", "Procriação"]:
		check(button in buttons, "the pending item %s is open" % button)
	game.advance_week()
	check(game.week == 4, "the week passes with the pending items open")
	return true


func alert_kinds(report: Dictionary) -> Array:
	return report.get("alerts", []).map(func(alert: Dictionary) -> String: return alert["kind"])


## Clicks "Avançar até um aviso" until an alert of this kind. Each click must stop at an alert.
## Returns the report of the click with the alert, or {}.
func advance_until_kind(game: Game, kind: String) -> Dictionary:
	for i in 30:
		var report := game.advance_until_alert()
		if report["stop"] != "alert":
			check(false, "a click stopped with no alert (%s) before the alert %s" % [report["stop"], kind])
			return {}
		if kind in alert_kinds(report):
			return report
	return {}


func test_advance_until_alert_stops_at_hatch_and_incubation_week() -> bool:
	var game := game_with_eggs(70, 1)
	game.start_incubation(game.eggs[0].id, "fogo")
	var report := game.advance_until_alert()
	check(report["stop"] == "alert" and report["weeks"] == 1 and "incubation_week" in alert_kinds(report),
		"in the incubation, each week stops with the alert of the adjustment")
	report = advance_until_kind(game, "hatch")
	check(report.get("last_week") == 4 and report["births"].size() == 1, "the click stops in week 4, when the egg hatches")
	check(not "incubation_week" in alert_kinds(report), "after the hatch, no incubation week alert")
	return true


func test_advance_until_alert_stops_when_the_egg_leaves_the_gestation() -> bool:
	var game := game_with_pair(71)
	game.mark_conception(mother_of(game).id, father_of(game).id)
	var report := advance_until_kind(game, "gestation_egg")
	check(report.get("last_week") == 9 and report["gestation_eggs"].size() == 1, "the click stops in week 9, with the egg")
	return true


func test_advance_until_alert_stops_before_a_tournament_with_no_entry() -> bool:
	var game := game_with_pair(72)
	var report := game.advance_until_alert()
	check(report["stop"] == "alert" and report["last_week"] == 2 and "tournament_next_week" in alert_kinds(report),
		"the click stops after week 2: the Regional of week 4 is next week and has no entry")
	game.enter_tournament(father_of(game).id, 4, 0, Battle.Strategy.BALANCED)
	game.enter_tournament(mother_of(game).id, 8, 0, Battle.Strategy.BALANCED)
	report = game.advance_until_alert()
	check(report["last_week"] == 4 and "tournament_result" in alert_kinds(report)
		and not "tournament_next_week" in alert_kinds(report), "with the entries, the next stop is the tournament result")
	return true


func test_advance_until_alert_stops_at_tournament_result_and_level_up() -> bool:
	var game := game_with_monster(73)
	var monster: Monster = game.monsters[0]
	set_all_stats(monster, 999)
	monster.unlock_skills()
	game.enter_tournament(monster.id, 8, 0, Battle.Strategy.BALANCED)
	var report := game.advance_until_alert()
	check(report["last_week"] == 8 and "tournament_result" in alert_kinds(report) and "level_up" in alert_kinds(report),
		"the click stops in week 8 with the result and the level change")
	return true


func test_advance_until_alert_stops_at_phase_change_life_warning_and_death() -> bool:
	var game := game_with_pair(74)
	father_of(game).age = 108
	var report := advance_until_kind(game, "phase_change")
	check(report.get("last_week") == 3, "the click stops in week 3, when the monster gets to week 111 of life")
	game = game_with_pair(74)
	father_of(game).age = 145
	report = advance_until_kind(game, "life_warning")
	check(report.get("last_week") == 3, "the click stops in week 3, when 8 weeks of life are left")
	game = game_with_pair(74)
	mother_of(game).age = 154
	report = advance_until_kind(game, "death")
	check(report.get("last_week") == 3 and report["deaths"].size() == 1, "the click stops in week 3, when the monster dies")
	return true


func test_advance_until_alert_stops_at_fatigue_80_and_stress_70() -> bool:
	var game := game_with_monster(75)
	var monster: Monster = game.monsters[0]
	var first_week := game.week
	game.set_routine(monster.id, [Monster.Stat.POWER], [])
	monster.fatigue = 70
	var report := game.advance_until_alert()
	check(report["last_week"] == first_week and "fatigue" in alert_kinds(report), "the click stops when the fatigue gets to 80")
	check(not "stress" in alert_kinds(report), "the stress did not get to 70")
	game = game_with_monster(75)
	monster = game.monsters[0]
	game.set_routine(monster.id, [Monster.Stat.POWER], [])
	monster.fatigue = 100
	monster.stress = 65
	report = game.advance_until_alert()
	check(report["last_week"] == first_week and "stress" in alert_kinds(report), "the click stops when the stress gets to 70")
	check(not "fatigue" in alert_kinds(report), "a fatigue that was already 80 or more is not a new alert")
	return true


func test_advance_until_alert_stops_at_60_weeks() -> bool:
	# With the data of the game, a monster always has a tournament alert in 12 weeks or less.
	# These rules have no edition in 60 weeks, so no alert comes.
	var rules := load_rules().duplicate(true) as GameRules
	for level: TournamentLevel in rules.tournament_levels:
		level.interval_weeks = 1000
	var game := Game.new(rules, 76)
	var rng := RandomNumberGenerator.new()
	rng.seed = 76
	var egg := Egg.from_random_parents(rules.breeds[0], rng, -0.1, 0.1, rules.aspects)
	var monster := egg.father
	monster.id = game.new_entity_id()
	monster.stats.assign(rules.breeds[0].initial_stats)
	monster.age = 45
	game.monsters.append(monster)
	var report := game.advance_until_alert()
	check(report["stop"] == "limit" and report["weeks"] == 60 and report["week"] == 1 and report["last_week"] == 60
		and game.week == 61, "with no alert, the click stops after 60 weeks")
	check(report["actions"].size() == 60, "the report has the actions of the 60 weeks")
	return true


func test_advance_until_alert_stops_when_the_ranch_is_empty() -> bool:
	var game := game_with_eggs(77, 1)
	var report := game.advance_until_alert()
	check(report["stop"] == "empty_ranch" and report["weeks"] == 1 and alert_kinds(report).is_empty(),
		"with no monster and no egg in incubation, the click stops after 1 week")
	return true


## The first seed from 1 whose first shop has a male and a female egg of the same breed.
## Returns [seed, female index, male index].
func seed_with_shop_pair() -> Array:
	for game_seed in range(1, 500):
		var shop := new_game(game_seed).shop
		for i in shop.size():
			for j in shop.size():
				if shop[i].breed == shop[j].breed and shop[i].sex == Monster.Sex.FEMALE and shop[j].sex == Monster.Sex.MALE:
					return [game_seed, i, j]
	return []


## Clicks "Avançar até um aviso" until the condition is true. Returns false after too many clicks.
func click_until(game: Game, condition: Callable) -> bool:
	for i in 100:
		if condition.call():
			return true
		game.advance_until_alert()
	return condition.call()


func test_full_cycle_from_shop_to_memorial() -> bool:
	var found := seed_with_shop_pair()
	var game := new_game(found[0])
	game.money += 10000
	# Buy the higher index first: a bought egg leaves the shop list.
	for index: int in [maxi(found[1], found[2]), mini(found[1], found[2])]:
		check(game.buy_egg(index) == "", "buy an egg of the pair")
	for egg: Egg in game.eggs.duplicate():
		check(game.start_incubation(egg.id, "fogo") == "", "start the incubation of an egg of the pair")
	check(click_until(game, func() -> bool:
		for incubation: Incubation in game.incubations:
			game.adjust_incubation(incubation.egg.id, 1, 2, 2)
		return game.monsters.size() == 2), "the 2 eggs hatch")
	check(game.week == 5 and game.incubations.is_empty(), "the eggs hatch after 4 weeks")
	var mother: Monster = game.monsters.filter(func(m: Monster) -> bool: return m.sex == Monster.Sex.FEMALE)[0]
	var father: Monster = game.monsters.filter(func(m: Monster) -> bool: return m.sex == Monster.Sex.MALE)[0]
	var power_at_hatch := mother.stats[Monster.Stat.POWER]
	for monster: Monster in [mother, father]:
		var steps: Array[int] = [Monster.Stat.POWER, Monster.Stat.SPEED, Routine.REST]
		var routine_rules: Array[Dictionary] = [fatigue_rule(60, Routine.REST)]
		check(game.set_routine(monster.id, steps, routine_rules) == "", "set a training routine")

	check(click_until(game, func() -> bool: return game.week == 7), "the click stops before the Regional of week 8")
	check(game.enter_tournament(mother.id, 8, 0, Battle.Strategy.ATTACK) == "", "enter the mother in the Regional")
	var report := game.advance_until_alert()
	check(report["tournaments"].size() == 1 and report["tournaments"][0]["monster"] == mother.id,
		"the tournament runs and its result stops the click")
	check(mother.stats[Monster.Stat.POWER] > power_at_hatch, "the routine trained the mother")

	check(click_until(game, func() -> bool: return game.rules.phase_of(mother.age) > 0 and game.rules.phase_of(father.age) > 0),
		"the pair gets to the prime phase")
	check(game.mark_conception(mother.id, father.id) == "", "the prime pair conceives")
	var stored := game.eggs.size()
	check(click_until(game, func() -> bool: return game.eggs.size() > stored), "the egg leaves the gestation")
	var child: Egg = game.eggs[-1]
	check(child.breed == mother.breed and child.mother.alleles_a == mother.alleles_a, "the egg is a child of the pair")

	check(click_until(game, func() -> bool: return game.monsters.is_empty()), "the 2 monsters die of old age")
	var ids := game.memorial.map(func(record: Dictionary) -> int: return record["id"])
	check(game.memorial.size() == 2 and mother.id in ids and father.id in ids, "the 2 monsters go to the memorial")
	check(game.memorial.any(func(record: Dictionary) -> bool: return record["wins"] == mother.wins and record["id"] == mother.id),
		"the memorial keeps the wins of the mother")
	check(game.eggs.has(child), "the child egg stays in the stored eggs after the death of the parents")
	return true


# --- Fight and tournament rules (vault/llm/Batalha.md) ---

func test_fight_hit_chance_stays_between_36_and_98_percent() -> bool:
	check(is_equal_approx(FightRules.hit_chance(300, 300), 0.594), "Precision = Speed gives 59.4%")
	check(is_equal_approx(FightRules.hit_chance(598, 366), 0.594 + 0.386 * 232.0 / 366.0), "spreadsheet example: about 83.9%")
	check(is_equal_approx(FightRules.hit_chance(600, 300), 0.98), "Precision = 2 × Speed gives the cap 98%")
	check(is_equal_approx(FightRules.hit_chance(900, 300), 0.98), "Precision above 2 × Speed stays at 98%")
	check(is_equal_approx(FightRules.hit_chance(400, 500), 0.594 - 0.468 * 0.2), "Precision below Speed lowers the chance")
	check(is_equal_approx(FightRules.hit_chance(150, 300), 0.36), "Precision = Speed / 2 gives the floor 36%")
	check(is_equal_approx(FightRules.hit_chance(10, 300), 0.36), "Precision far below Speed stays at 36%")
	return true


## The 2 dragons of the spreadsheet tab Batalha (age 100).
func spreadsheet_duelists() -> Array[Duelist]:
	var x := Duelist.new([508, 508, 598, 281, 598, 598], [0.75, 1.0, 0.5], 100)
	var y := Duelist.new([796, 366, 938, 366, 508, 508], [0.5, 0.75, 1.0], 100)
	return [x, y]


func test_fight_damage_and_chances_follow_the_spreadsheet() -> bool:
	var pair := spreadsheet_duelists()
	check(FightRules.attack_damages(pair[0], pair[1]) == [25, 38, 60], "X damages: ROUND(attack × resistance / 10)")
	check(FightRules.attack_damages(pair[1], pair[0]) == [60, 37, 47], "Y damages: ROUND(attack × resistance / 10)")
	var chances := FightRules.attack_chances([25, 38, 60], 598)
	check(is_equal_approx(chances[2], 0.732) and is_equal_approx(chances[0], 0.134) and is_equal_approx(chances[1], 0.134),
		"Intelligence 598: highest damage 73.2%, others 13.4%")
	check(FightRules.attack_chances([10, 20, 30], 1000) == [0.0, 0.0, 1.0], "Intelligence 1000 always uses the best attack")
	check(absf(FightRules.average_damage(pair[0], pair[1]) - 43.9148) < 0.001, "X average damage ≈ 43.915")
	check(absf(FightRules.average_damage(pair[1], pair[0]) - 49.0014) < 0.001, "Y average damage ≈ 49.001")
	return true


func test_fight_tie_on_the_highest_damage_gives_both_the_highest_chance() -> bool:
	check(FightRules.attack_chances([30, 30, 10], 500) == [2.0 / 3.0, 2.0 / 3.0, 1.0 / 6.0],
		"2 attacks with the highest damage both get the highest chance")
	# Precision 2 × Speed: hit 98%. Weighted mean divides by the sum of chances:
	# (30 × 2/3 + 30 × 2/3 + 10 × 1/6) / (3/2) = 27.78.
	var attacker := Duelist.new([300, 300, 100, 100, 200, 500], [1.0, 1.0, 1.0], 100)
	var defender := Duelist.new([100, 100, 100, 100, 100, 100], [1.0, 1.0, 1.0], 100)
	check(absf(FightRules.average_damage(attacker, defender) - 27.7778 * 0.98) < 0.001,
		"average damage stays a weighted mean with the tie")
	return true


func test_age_factor_follows_the_curve_points() -> bool:
	var points := {0: 0.0, 25: 0.75, 50: 1.0, 75: 1.0, 100: 1.0, 150: 0.95, 200: 0.85, 250: 0.65, 300: 0.0, 301: 0.0, 400: 0.0}
	for week: int in points:
		check(is_equal_approx(FightRules.age_factor(week), points[week]), "age factor of week %d is %s" % [week, points[week]])
	check(is_equal_approx(FightRules.age_factor(1), 1.0 - pow(49.0 / 50.0, 2)), "week 1 is about 0.04")
	check(is_equal_approx(FightRules.age_factor(125), 1.0 - 0.05 * 0.25), "week 125: 1 − 0.05u² with u = 0.5")
	check(is_equal_approx(FightRules.age_factor(275), 0.65 - 0.125 - 0.1), "week 275: 0.65 − 0.25u − 0.4u² with u = 0.5")
	return true


func test_vitality_is_the_mean_of_6_stats_times_age_factor() -> bool:
	var pair := spreadsheet_duelists()
	check(is_equal_approx(FightRules.vitality(pair[0]), 3091.0 / 6.0), "spreadsheet X: mean 515.17 × 1")
	var young := Duelist.new([100, 200, 300, 400, 500, 600], [0.1, 0.1, 0.1], 25)
	check(is_equal_approx(FightRules.vitality(young), 350.0 * 0.75), "resistances do not count; week 25 gives × 0.75")
	return true


func test_rounds_to_die_follows_the_spreadsheet_and_the_order_of_size() -> bool:
	var pair := spreadsheet_duelists()
	check(absf(FightRules.rounds_to_die(pair[0], pair[1]) - 10.5133) < 0.001, "spreadsheet X: 515.17 ÷ 49.00 ≈ 10.51")
	check(absf(FightRules.rounds_to_die(pair[1], pair[0]) - 13.2150) < 0.001, "spreadsheet Y: 580.33 ÷ 43.91 ≈ 13.21")
	# Batalha.md "Ordem de grandeza": 6 equal stats, age factor 1.
	for stat: int in [100, 500, 900]:
		var stats: Array[int] = [stat, stat, stat, stat, stat, stat]
		var full := Duelist.new(stats, [1.0, 1.0, 1.0], 75)
		var lowest := Duelist.new(stats, [1.0 / 1.7, 1.0 / 1.7, 1.0 / 1.7], 75)
		var r_full := FightRules.rounds_to_die(full, full)
		var r_lowest := FightRules.rounds_to_die(lowest, lowest)
		check(r_full > 16.0 and r_full < 18.0, "stats %d, resistance 100%%: Rounds2die ≈ 17 (%.2f)" % [stat, r_full])
		check(r_lowest > 27.0 and r_lowest < 30.0, "stats %d, resistance ≈ 59%%: Rounds2die ≈ 28 (%.2f)" % [stat, r_lowest])
	return true


func test_fight_result_draws_inside_the_5_percent_band() -> bool:
	var band := (load("res://data/fight_balance.tres") as FightBalance).draw_band
	check(is_equal_approx(band, 0.05), "the draw band in the data starts at 5%")
	check(FightRules.result(13.2, 10.5, band) == FightRules.X_WINS, "the highest Rounds2die wins")
	check(FightRules.result(10.5, 13.2, band) == FightRules.Y_WINS, "the highest Rounds2die wins (Y)")
	# Mean 10: the band is 0.5.
	check(FightRules.result(10.24, 9.76, band) == FightRules.DRAW, "difference 0.48 < 5% of the mean 10: draw")
	check(FightRules.result(10.26, 9.74, band) == FightRules.X_WINS, "difference 0.52 ≥ 5% of the mean 10: win")
	check(FightRules.result(0.0, 0.0, band) == FightRules.DRAW, "0 and 0 is a draw")
	check(FightRules.result(7.0, 7.0, 0.0) == FightRules.DRAW, "equal values are a draw, also with band 0")
	var pair := spreadsheet_duelists()
	check(FightRules.fight(pair[0], pair[1], band) == FightRules.Y_WINS, "spreadsheet: Y lasts 13.2 rounds, X 10.5: Y wins")
	return true


func test_fight_margin() -> bool:
	check(is_equal_approx(FightRules.margin(12.0, 8.0), 0.4), "(12 − 8) ÷ 10 = 0.4")
	check(is_equal_approx(FightRules.margin(8.0, 12.0), -0.4), "the loser gets the negative margin")
	check(FightRules.margin(5.0, 5.0) == 0.0, "equal values give margin 0")
	check(FightRules.margin(0.0, 0.0) == 0.0, "0 and 0 give margin 0")
	return true


## The 15 bouts of a table of 6. Every pair draws with 10 and 10, except the
## pairs in "changes" ("a-b": [r_a, r_b]).
func make_bouts(changes: Dictionary) -> Array[Dictionary]:
	var bouts: Array[Dictionary] = []
	for a in 6:
		for b in range(a + 1, 6):
			var r: Array = changes.get("%d-%d" % [a, b], [10.0, 10.0])
			bouts.append({"a": a, "b": b, "r_a": r[0], "r_b": r[1]})
	return bouts


func test_tournament_plays_15_fights_and_gives_2_1_0_points() -> bool:
	# Dragon i beats every dragon after it, except 4 and 5, which draw.
	var changes := {}
	for a in 6:
		for b in range(a + 1, 6):
			changes["%d-%d" % [a, b]] = [20.0, 10.0]
	changes["4-5"] = [10.0, 10.0]
	var table := TournamentTable.standings(make_bouts(changes), 1, 0.05)
	check(table["points"] == [10, 8, 6, 4, 1, 1], "win 2, draw 1, loss 0")
	check(table["ranking"].slice(0, 4) == [0, 1, 2, 3], "more points go first")

	var duelists: Array[Duelist] = []
	for stat: int in [100, 300, 500, 700, 900, 200]:
		duelists.append(Duelist.new([stat, stat, stat, stat, stat, stat], [1.0, 1.0, 1.0], 75))
	var played := TournamentTable.play(duelists, 1, 0.05)
	check(played["bouts"].size() == 15, "6 dragons play 15 fights")
	for i in 6:
		var fights: int = played["bouts"].filter(func(bout: Dictionary) -> bool: return bout["a"] == i or bout["b"] == i).size()
		check(fights == 5, "dragon %d fights 5 times" % i)
	var total := 0
	for points: int in played["points"]:
		total += points
	check(total == 30, "15 fights give 30 points")
	check(played["ranking"] == [4, 3, 2, 1, 5, 0], "the strongest dragon goes first")
	return true


func test_tournament_tie_break_1_head_to_head() -> bool:
	# 0 beats 1 by a small margin and loses to 4; 1 beats 3 by a large margin.
	# 0 and 1 end with 5 points; the margin sum of 1 is larger, but 0 beat 1.
	var changes := {"0-1": [11.0, 10.0], "0-4": [10.0, 11.0], "1-3": [100.0, 10.0]}
	var table := TournamentTable.standings(make_bouts(changes), 1, 0.05)
	check(table["points"][0] == 5 and table["points"][1] == 5, "0 and 1 have the same points")
	check(table["margin_sums"][1] > table["margin_sums"][0], "1 has the larger margin sum")
	check(table["ranking"][0] == 4, "4 has the most points")
	check(table["ranking"].find(0) < table["ranking"].find(1), "head to head puts 0 before 1")
	return true


func test_tournament_tie_break_2_margin_sum() -> bool:
	# 0 and 1 draw (1 is a bit better, inside the band). 0 beats 2 by a large
	# margin; 1 beats 3 by a small margin. Same points, same head to head.
	var changes := {"0-1": [10.0, 10.4], "0-2": [100.0, 10.0], "1-3": [11.0, 10.0]}
	var table := TournamentTable.standings(make_bouts(changes), 1, 0.05)
	check(table["points"][0] == 6 and table["points"][1] == 6, "0 and 1 have the same points")
	var expected_0 := FightRules.margin(10.0, 10.4) + 90.0 / 55.0
	check(is_equal_approx(table["margin_sums"][0], expected_0), "the margin sum counts every fight, draws too")
	check(table["ranking"].slice(0, 2) == [0, 1], "the larger margin sum puts 0 before 1")
	return true


func test_tournament_tie_break_3_edition_seed() -> bool:
	# Every fight is a draw with equal values: points, head to head and margins are equal.
	var bouts := make_bouts({})
	var orders := {}
	for edition_seed in [1, 2, 3, 4, 5]:
		var ranking: Array = TournamentTable.standings(bouts, edition_seed, 0.05)["ranking"]
		var numbers := ranking.map(func(i: int) -> int: return TournamentTable.seed_number(edition_seed, i))
		var sorted_numbers := numbers.duplicate()
		sorted_numbers.sort()
		sorted_numbers.reverse()
		check(numbers == sorted_numbers, "seed %d: the largest number goes first" % edition_seed)
		check(ranking == TournamentTable.standings(bouts, edition_seed, 0.05)["ranking"], "the same seed gives the same order")
		orders[ranking] = true
	check(orders.size() > 1, "other seeds give other orders")
	return true


# --- Genome, breeding and egg generator (vault/llm/Genoma.md, Procriação.md, Ovo.md) ---

func test_genome_text_is_canonical_and_has_no_repeated_gene() -> bool:
	var genome := Genome.parse("2h0f2c0h0a0f")
	check(genome.to_text() == "0a0f0h2c2h", "genome text is in canonical order (got %s)" % genome.to_text())
	check(genome.size() == 5, "a repeated gene counts 1 time")
	check(Genome.parse("").to_text() == "" and Genome.parse("").size() == 0, "empty genome")
	return true


func test_genome_alpha_and_beta_halves() -> bool:
	var genome := Genome.parse("0a0f0h2c2h")
	check(genome.alpha().to_text() == "0a0f0h", "alpha of 0a0f0h2c2h is 0a0f0h")
	check(genome.beta().to_text() == "2c2h", "beta of 0a0f0h2c2h is 2c2h")
	var one := Genome.parse("1d")
	check(one.alpha().to_text() == "1d" and one.beta().to_text() == "1d", "with 1 gene, beta = alpha")
	var empty := Genome.parse("")
	check(empty.alpha().size() == 0 and empty.beta().size() == 0, "an empty genome has empty halves")
	return true


func test_genetic_bonus_of_trainable_stats_and_resistances() -> bool:
	var empty := Genome.parse("")
	for letter in Genome.LETTERS.length():
		check(is_equal_approx(empty.bonus(letter), 1.0), "no genes give a bonus of 100%% (letter %d)" % letter)
	var genome := Genome.parse("0d1d2d0e1e0c1c2c0a")
	check(is_equal_approx(genome.bonus(Genome.LETTERS.find("d")), 1.7), "Golpe 10+20+40% gives 170%")
	check(is_equal_approx(genome.bonus(Genome.LETTERS.find("e")), 1.3), "Mordida 10+20% gives 130%")
	check(is_equal_approx(genome.bonus(Genome.LETTERS.find("f")), 1.0), "Fogo without genes gives 100%")
	check(absf(genome.bonus(Genome.LETTERS.find("c")) - 0.5882) < EPSILON,
		"Res. Fogo 10+20+40% gives 1/1.7 = about 59%")
	check(absf(genome.bonus(Genome.LETTERS.find("a")) - 0.9091) < EPSILON, "Res. Golpe 10% gives 1/1.1")
	return true


func test_power_of_a_genome() -> bool:
	check(is_equal_approx(Genome.parse("").power(), 0.0), "an empty genome has power 0%")
	check(is_equal_approx(Genome.parse("0a1a2a").power(), 7.0 / 63.0), "0a1a2a has power 7/63")
	var full := ""
	for grade in 3:
		for letter in Genome.LETTERS:
			full += "%d%s" % [grade, letter]
	check(Genome.parse(full).size() == 27, "the full genome has 27 genes")
	check(is_equal_approx(Genome.parse(full).power(), 1.0), "a genome of 27 genes has power 100%")
	return true


func test_breeding_joins_the_halves_of_the_combination() -> bool:
	var x := Genome.parse("0a0f0h2c2h")
	var y := Genome.parse("0f0i1a1d")
	var child := Breeding.combine(x, y, Breeding.Combination.X_BETA_Y_ALPHA)
	check(child.to_text() == "0f0i2c2h", "the note example: Xβ + Yα = 0f0i2c2h (got %s)" % child.to_text())
	check(Breeding.combine(x, y, Breeding.Combination.X_WHOLE_Y_ALPHA).to_text() == "0a0f0h0i2c2h",
		"a gene in the 2 parts counts 1 time")
	var full := ""
	for grade in 3:
		for letter in Genome.LETTERS:
			full += "%d%s" % [grade, letter]
	var all_ok := true
	for combination in Breeding.Combination.size():
		if Breeding.combine(Genome.parse(full), Genome.parse(full), combination).size() > 27:
			all_ok = false
	check(all_ok, "the child never has more than 27 genes")
	check(Breeding.combine(Genome.parse(""), Genome.parse(""), Breeding.Combination.X_WHOLE_Y_WHOLE).size() == 0,
		"parents without genes give a child without genes")
	return true


func test_breeding_combinations_follow_16_8_4_percent() -> bool:
	# Table order of vault/llm/Procriação.md: 4 × α/β pairs, 4 × with 1 whole genome, both whole.
	var expected: Array[float] = [0.16, 0.16, 0.16, 0.16, 0.08, 0.08, 0.08, 0.08, 0.04]
	var counts: Array[int] = []
	counts.resize(expected.size())
	counts.fill(0)
	var rolls := 20000
	for seed_value in rolls:
		counts[Breeding.roll_combination(seed_value)] += 1
	for i in expected.size():
		var share := counts[i] / float(rolls)
		check(absf(share - expected[i]) < 0.01, "combination %d comes out near %s (got %s)" % [i, expected[i], share])
	return true


func test_same_breeding_seed_gives_same_child() -> bool:
	var x := Genome.parse("0a0b0c1d1e2f")
	var y := Genome.parse("0g0h1i2a2b")
	var all_ok := true
	var children := {}
	for seed_value in 200:
		var child := Breeding.child_genome(x, y, seed_value)
		if child.to_text() != Breeding.child_genome(x, y, seed_value).to_text():
			all_ok = false
		children[child.to_text()] = true
	check(all_ok, "the same seed gives the same child")
	check(children.size() > 1, "other seeds give other children")
	return true


const SHOP_RARITY_PATH := "res://data/rarities/shop.tres"


func genes_of_grade(genome: Genome, grade: int) -> int:
	var text := genome.to_text()
	var count := 0
	for i in range(0, text.length(), 2):
		if int(text[i]) == grade:
			count += 1
	return count


func test_gene_count_probabilities_follow_the_spreadsheet() -> bool:
	var rarity := load(SHOP_RARITY_PATH) as EggRarity
	# Values of the spreadsheet tab "Gerador de Ovo" (K4:M13) with the shop rarity.
	var expected := [
		{0: 0.004, 1: 0.054, 2: 0.242, 3: 0.399, 4: 0.242, 5: 0.054, 6: 0.004, 7: 0.0},
		{0: 0.054, 1: 0.243, 2: 0.401, 3: 0.243, 4: 0.054, 5: 0.004, 6: 0.0},
		{0: 1.0, 1: 0.0},
	]
	for grade in 3:
		var probabilities := EggGenerator.count_probabilities(rarity, grade)
		check(probabilities.size() == 10, "grade %d has probabilities for 0 to 9 genes" % grade)
		var total := 0.0
		for p: float in probabilities:
			total += p
		check(is_equal_approx(total, 1.0), "grade %d probabilities sum to 100%%" % grade)
		for n: int in expected[grade]:
			check(absf(probabilities[n] - expected[grade][n]) < 0.001,
				"grade %d, %d genes: %s (got %s)" % [grade, n, expected[grade][n], probabilities[n]])
	return true


func test_egg_generator_gene_counts_follow_the_rarity() -> bool:
	var rarity := load(SHOP_RARITY_PATH) as EggRarity
	var rolls := 5000
	for grade in 3:
		var counts: Array[int] = []
		counts.resize(10)
		counts.fill(0)
		for seed_value in rolls:
			counts[genes_of_grade(EggGenerator.generate(rarity, seed_value), grade)] += 1
		var probabilities := EggGenerator.count_probabilities(rarity, grade)
		var all_ok := true
		for n in 10:
			if absf(counts[n] / float(rolls) - probabilities[n]) > 0.02:
				all_ok = false
		check(all_ok, "grade %d gene counts follow the rarity curve (got %s)" % [grade, counts])
	return true


func test_egg_generator_letters_do_not_repeat_in_a_grade() -> bool:
	# Mean 4.5 with a small deviation: always 9 genes in each grade.
	var rarity := EggRarity.new()
	rarity.means = [4.5, 4.5, 4.5]
	rarity.deviations = [0.1, 0.1, 0.1]
	var all_ok := true
	for seed_value in 100:
		if EggGenerator.generate(rarity, seed_value).size() != 27:
			all_ok = false
	check(all_ok, "9 genes in each grade use the 9 letters: 27 genes, no letter repeats")
	return true


func test_same_egg_generator_seed_gives_same_genome() -> bool:
	var rarity := load(SHOP_RARITY_PATH) as EggRarity
	var all_ok := true
	var genomes := {}
	for seed_value in 200:
		var text := EggGenerator.generate(rarity, seed_value).to_text()
		if text != EggGenerator.generate(rarity, seed_value).to_text():
			all_ok = false
		genomes[text] = true
	check(all_ok, "the same seed gives the same genome")
	check(genomes.size() > 100, "other seeds give other genomes")
	return true


# --- Training gain (vault/llm/Treino semanal.md) ---

const TRAINING_RULES_PATH := "res://data/training_rules.tres"


func training_rules() -> TrainingRules:
	return load(TRAINING_RULES_PATH) as TrainingRules


func test_training_gain_note_example() -> bool:
	var rules := training_rules()
	var points: Array[int] = [100, 10, 10, 50, 10, 20]
	var bonus: Array[float] = [1.3, 1.0, 1.0, 1.0, 1.0, 1.1]
	var gains := rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 28, "Golpe 100 pts, bonus 130% gains 28")
	check(gains[TrainingRules.Stat.VELOCIDADE] == 18, "Velocidade 50 pts, bonus 100% gains 18")
	check(gains[TrainingRules.Stat.INTELIGENCIA] == 13, "Inteligência 20 pts, bonus 110% gains 13")
	check(gains[TrainingRules.Stat.MORDIDA] == 0, "Golpe training gives nothing to Mordida")
	return true


func test_seven_trainings_each_sum_200_percent() -> bool:
	var rules := training_rules()
	check(rules.modifiers.size() == 7, "there are 7 trainings")
	for training in rules.modifiers.size():
		var row := rules.modifiers[training]
		check(row.size() == 6, "training %d has one Modificador per stat" % training)
		var total := 0.0
		for value in row:
			check(value >= 0.0, "training %d has no negative Modificador" % training)
			total += value
		# The spreadsheet uses 0.333 and 0.667, so Geral sums 199.8%.
		check(absf(total - 2.0) < 0.005, "training %d sums 200%%" % training)
	return true


func test_training_general_factor() -> bool:
	var rules := training_rules()
	check(absf(rules.general_factor(0, 0, 0, 0) - 1.0) < EPSILON, "neutral state gives 100%")
	# Spreadsheet example: Fadiga 40%, Tensão 10%, Motivação 30%, Fome −20%.
	# 0.79 × 1.1 × 1.0666… = 0.926933… (× 100 × 130% gives the M ≈ 120.5 of the spreadsheet)
	check(absf(rules.general_factor(40, 10, 30, -20) - 0.926933) < 0.00001, "spreadsheet example")
	check(absf(rules.general_factor(100, 100, 0, 0) - 0.1) < EPSILON, "Fadiga and Tensão 100 leave 10%")
	check(rules.general_factor(100, 100, -100, 100) > 0.0, "worst state is still positive")
	return true


func test_training_gain_never_negative() -> bool:
	var rules := training_rules()
	var points: Array[int] = [999, 999, 999, 999, 999, 999]
	var bonus: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
	var worst := rules.general_factor(100, 100, -100, 100)
	for training in TrainingRules.Training.size():
		for gain in rules.gains(training, points, bonus, worst):
			check(gain >= 0, "training %d gives no negative gain" % training)
	return true


func test_training_gain_stops_at_999() -> bool:
	var rules := training_rules()
	var points: Array[int] = [995, 10, 10, 10, 10, 10]
	var bonus: Array[float] = [1.7, 1.0, 1.0, 1.0, 1.0, 1.0]
	var gains := rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 4, "995 pts gains only 4: the excess is lost")
	points[TrainingRules.Stat.GOLPE] = 999
	gains = rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 0, "999 pts gains nothing")
	return true


# --- Enchantment (vault/llm/Encantamento.md) ---

const ENCHANTMENT_RULES_PATH := "res://data/enchantment_rules.tres"


func enchantment_rules() -> EnchantmentRules:
	return load(ENCHANTMENT_RULES_PATH) as EnchantmentRules


func test_enchantment_word_normalization() -> bool:
	check(EnchantmentRules.normalize_word("maçãs") == "MACAS", "maçãs = MACAS")
	check(EnchantmentRules.normalize_word("Filha") == "FILHA", "lower case becomes upper case")
	check(EnchantmentRules.normalize_word("ÉÀÔÜÍ") == "EAOUI", "accents are removed")
	for word: String in ["FILH4", "FI HA", "FIL-A", "FILH", "FILHAS", "", " FILHA", "ÆBCDE"]:
		check(EnchantmentRules.normalize_word(word) == "", "'%s' is refused" % word)
	return true


func test_enchantment_hash_follows_the_spreadsheet() -> bool:
	# Word + key pairs of the research (etc/research/planilha.md, Encantamento K4).
	check(absf(EnchantmentRules.word_hash("FILHA", 771446360) - 0.12768159) < 1e-7, "FILHA + 771446360 = 12.77%")
	check(absf(EnchantmentRules.word_hash("XFEWA", 746434082) - 0.01973576) < 1e-7, "XFEWA + 746434082 = 1.97%")
	var values := {}
	var all_in_range := true
	for first in 26:
		for second in 26:
			for third in 26:
				var word := String.chr(65 + first) + String.chr(65 + second) + String.chr(65 + third) + "AA"
				var value := EnchantmentRules.word_hash(word, 771446360)
				values[value] = true
				if value < 0.0 or value >= 1.0:
					all_in_range = false
	check(values.size() == 26 * 26 * 26, "different words give different numbers (permutation)")
	check(all_in_range, "the number is in [0, 1)")
	return true


func test_enchantment_key_comes_from_the_game_seed() -> bool:
	var keys := {}
	var all_ok := true
	for game_seed in 200:
		var key := EnchantmentRules.key(game_seed)
		if key < 100000000 or key > 999999999 or key != EnchantmentRules.key(game_seed):
			all_ok = false
		keys[key] = true
	check(all_ok, "the key has 9 digits and the same game seed gives the same key")
	check(keys.size() > 190, "other game seeds give other keys")
	return true


func test_enchantment_base_table() -> bool:
	var rules := enchantment_rules()
	check(rules.bases.size() == 39 and rules.weights.size() == 39, "the table has 39 bases")
	var total := 0
	for weight in rules.weights:
		total += weight
	check(total == 351, "the weights sum 351 (got %d)" % total)
	check(rules.base(0.12768159) == "0gen", "the spreadsheet example: 12.77% gives 0gen")
	check(rules.base(0.0) == "0gen", "0 gives the first base")
	check(rules.base(81.5 / 351.0) == "0res", "just after 81/351 comes 0res")
	check(rules.base(0.9999) == "2i", "near 1 gives the last base")
	return true


func test_enchantment_base_grades_follow_the_weights() -> bool:
	var rules := enchantment_rules()
	var counts: Array[int] = [0, 0, 0]
	var words := 20000
	for i in words:
		var word := ""
		var n := i * 593
		for position in 5:
			word += String.chr(65 + n % 26)
			n /= 26
		counts[int(rules.base(EnchantmentRules.word_hash(word, EnchantmentRules.key(7)))[0])] += 1
	# Weights per grade: 81 + 3×27 + 9×9 = 243, 27 + 3×9 + 9×3 = 81, 9 + 3×3 + 9×1 = 27.
	# Note: Encantamento.md says 66.7/25.6/7.7%, but the weights give 69.2/23.1/7.7%.
	var expected: Array[float] = [243.0 / 351.0, 81.0 / 351.0, 27.0 / 351.0]
	for grade in 3:
		var share := counts[grade] / float(words)
		check(absf(share - expected[grade]) < 0.01, "grade %d comes out near %s (got %s)" % [grade, expected[grade], share])
	return true


## The genes that the base adds to the genome with seeds 0 to 99 (1 text per different result).
func enchantment_added_genes(genome_text: String, base: String) -> Dictionary:
	var genome := Genome.parse(genome_text)
	var added := {}
	for seed_value in 100:
		var result := EnchantmentRules.apply(genome, base, seed_value)
		var text := result.to_text()
		for i in range(0, text.length(), 2):
			if not genome_text.contains(text.substr(i, 2)):
				added[text.substr(i, 2)] = true
		if result.size() != genome.size() + 1:
			added["size %d" % result.size()] = true
	return added


func test_enchantment_exact_gene_enters() -> bool:
	var result := EnchantmentRules.apply(Genome.parse("0f0i1a1d1f2c2h"), "0c", 1)
	check(result.to_text() == "0c0f0i1a1d1f2c2h", "the spreadsheet example: + 0c in canonical order (got %s)" % result.to_text())
	return true


func test_enchantment_exact_gene_already_present_uses_its_group() -> bool:
	var added := enchantment_added_genes("1a", "1a")
	check(added.keys().all(func(gene: String) -> bool: return gene in ["1b", "1c"]) and added.size() == 2,
		"1a on a genome with 1a adds 1b or 1c (got %s)" % [added.keys()])
	return true


func test_enchantment_group_base() -> bool:
	var added := enchantment_added_genes("0f0i1a1d2c2h", "1atq")
	check(added.keys().all(func(gene: String) -> bool: return gene in ["1e", "1f"]) and added.size() == 2,
		"1atq adds a free letter of d, e, f in grade 1 (got %s)" % [added.keys()])
	return true


func test_enchantment_gen_base() -> bool:
	var added := enchantment_added_genes("0f0i1a1d2c2h", "1gen")
	var free := ["1b", "1c", "1e", "1f", "1g", "1h", "1i"]
	check(added.keys().all(func(gene: String) -> bool: return gene in free) and added.size() > 4,
		"1gen adds any free letter of grade 1 (got %s)" % [added.keys()])
	check(added.has("1f"), "1gen can give the spreadsheet example 0f0i1a1d1f2c2h")
	return true


func test_enchantment_full_group_uses_any_free_letter() -> bool:
	var free := ["1d", "1e", "1f", "1g", "1h", "1i"]
	var by_group := enchantment_added_genes("1a1b1c", "1res")
	check(by_group.keys().all(func(gene: String) -> bool: return gene in free) and by_group.size() > 3,
		"1res with a full group adds any free letter of grade 1 (got %s)" % [by_group.keys()])
	var by_letter := enchantment_added_genes("1a1b1c", "1b")
	check(by_letter.keys().all(func(gene: String) -> bool: return gene in free) and by_letter.size() > 3,
		"1b with a full group adds any free letter of grade 1 (got %s)" % [by_letter.keys()])
	return true


func test_enchantment_full_grade_changes_nothing() -> bool:
	var text := "0a0b0c0d0e0f0g0h0i1a"
	for base: String in ["0gen", "0atq", "0e"]:
		check(EnchantmentRules.apply(Genome.parse(text), base, 3).to_text() == text,
			"%s on a full grade 0 changes nothing" % base)
	return true


func test_same_enchantment_seed_gives_same_gene() -> bool:
	var genome := Genome.parse("0f0i1a1d2c2h")
	var all_ok := true
	for seed_value in 50:
		if EnchantmentRules.apply(genome, "0gen", seed_value).to_text() != EnchantmentRules.apply(genome, "0gen", seed_value).to_text():
			all_ok = false
	check(all_ok, "the same seed gives the same gene")
	check(genome.to_text() == "0f0i1a1d2c2h", "apply does not change the given genome")
	return true
