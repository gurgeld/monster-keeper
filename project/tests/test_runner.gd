# Run with: godot --headless --path project --script res://tests/test_runner.gd
extends SceneTree

const RULES_PATH := "res://data/rules.tres"
const EPSILON := 0.0001

var passed := 0
var failed := 0


func _initialize() -> void:
	# The root enters the tree after _initialize: the scene tests need a node in the tree.
	await process_frame
	var tests: Array[String] = [
		"test_new_game_starts_at_week_1",
		"test_advance_week_has_no_end",
		"test_first_pending_is_buy_an_egg",
		"test_entity_ids_are_unique",
		"test_shop_has_5_eggs_and_refreshes_every_4_weeks",
		"test_same_seed_gives_same_shop",
		"test_shop_egg_has_sex_price_and_parents_but_no_genome_yet",
		"test_shop_parents_follow_the_shop_rarity",
		"test_egg_price_is_linear_in_the_mean_power_of_the_parents",
		"test_buy_egg",
		"test_bought_egg_gets_a_genome_from_its_parents",
		"test_egg_bought_in_another_week_gives_the_same_dragon",
		"test_buy_egg_refused_without_money",
		"test_sell_egg_gives_20_percent",
		"test_sell_last_egg_without_dragon_is_refused",
		"test_pending_buy_egg_turns_off_with_an_egg",
		"test_free_egg_only_in_design_condition",
		"test_free_egg_parents_are_weaker_than_shop_parents",
		"test_start_incubation",
		"test_start_incubation_refused_without_free_slot",
		"test_sell_incubating_egg_is_refused",
		"test_egg_hatches_after_4_weeks",
		"test_initial_stats_use_every_value_from_10_to_30",
		"test_dragon_shows_bonus_resistances_and_power",
		"test_dragons_only_rest_and_get_older",
		"test_dragon_dies_in_week_300_and_goes_to_the_memorial",
		"test_dragon_vitality_follows_the_age",
		"test_age_phases_are_5",
		"test_rename_and_name_roll",
		"test_pending_buttons_of_shop_and_eggs",
		"test_no_free_egg_with_incubation_or_dragon",
		"test_slots_cost_1000_2000_4000_and_the_7th_is_refused",
		"test_sale_price_follows_power_and_vitality",
		"test_old_dragon_sells_for_less_by_its_vitality",
		"test_sale_that_leaves_no_dragon_and_no_egg_is_refused",
		"test_advance_until_alert_stops_at_hatch",
		"test_advance_until_alert_stops_at_60_weeks",
		"test_advance_until_alert_stops_when_the_ranch_is_empty",
		"test_life_alerts_come_once_each_until_the_death",
		"test_breeding_pair_needs_a_living_male_and_female_of_51_weeks",
		"test_conception_gives_an_egg_in_the_9th_week",
		"test_conception_is_the_action_of_the_week_of_the_2_parents",
		"test_refusal_rests_before_the_routine_and_the_conception",
		"test_mother_waits_3_weeks_after_the_egg_and_father_does_not_wait",
		"test_1_conception_per_dragon_per_week",
		"test_mother_last_conception_is_in_week_291_of_life",
		"test_conception_fixes_the_egg_and_the_father_can_leave",
		"test_sale_of_a_pregnant_mother_loses_the_egg",
		"test_sale_of_a_parent_removes_the_mark",
		"test_save_keeps_conceptions_gestation_and_recovery",
		"test_pending_ready_pair",
		"test_ranch_egg_is_an_alert",
		"test_same_seed_and_commands_give_same_state",
		"test_save_round_trip",
		"test_invalid_save_is_detected",
		"test_full_cycle_from_shop_to_sale",
		"test_one_cycle_buy_hatch_train_fight_breed",
		"test_age_does_not_lower_the_stats",
		"test_training_week_follows_the_note_example",
		"test_training_gain_uses_the_age_factor", "test_training_gain_uses_the_state_of_the_start_of_the_week",
		"test_training_week_follows_the_account",
		"test_rest_has_only_the_natural_decay",
		"test_routine_rule_on_fatigue_decides_the_week",
		"test_routine_rule_comparators_at_the_limit",
		"test_routine_list_starts_again_only_when_the_list_changes",
		"test_filhote_always_rests_and_its_list_does_not_move",
		"test_invalid_routine_is_refused",
		"test_routine_template_copies_list_and_rules_and_starts_at_step_1",
		"test_routine_template_and_dragons_do_not_change_each_other",
		"test_routine_templates_are_renamed_and_deleted_with_no_limit",
		"test_save_keeps_the_routine_templates",
		"test_template_keeps_the_meal_rules",
		"test_version_3_routine_rules_migrate_to_at_least",
		"test_version_5_meal_becomes_the_else_of_the_routine",
		"test_new_routine_rule_is_rest_with_fatigue_80",
		"test_new_meal_rule_comes_from_the_rules_data",
		"test_meal_changes_the_hunger_every_week",
		"test_meal_costs_money_every_week",
		"test_unpaid_meal_means_no_meal_for_the_week",
		"test_first_true_meal_rule_chooses_the_meal",
		"test_invalid_meal_routine_is_refused",
		"test_admin_fee_is_charged_in_the_first_week_of_each_month",
		"test_admin_fee_comes_after_the_meals_and_never_makes_debt",
		"test_alerts_fatigue_80_and_tension_70_only_in_the_week_they_get_there",
		"test_pending_routine_items",
		"test_state_attributes_meal_encounters_and_routine_survive_the_save",
		"test_event_seed",
		"test_old_save_migrates_to_current_version",
		"test_save_of_the_old_design_cannot_migrate",
		"test_save_from_before_the_december_changes_cannot_migrate",
		"test_newer_save_is_refused",
		"test_store_with_no_save",
		"test_store_keeps_the_previous_save_as_backup",
		"test_store_uses_backup_when_main_is_invalid",
		"test_store_does_not_change_a_newer_save",
		"test_store_copies_the_original_before_migration",
		"test_store_blocks_a_save_that_cannot_migrate",
		"test_store_does_not_back_up_an_invalid_main_file",
		"test_fight_hit_chance_stays_between_36_and_98_percent",
		"test_fight_damage_and_chances_follow_the_spreadsheet",
		"test_focus_gets_the_highest_chance_and_free_follows_the_highest_stat",
		"test_fight_tie_on_the_highest_stat_keeps_a_weighted_mean",
		"test_age_factor_follows_the_curve_points",
		"test_vitality_is_the_mean_of_6_stats_times_age_factor",
		"test_rounds_to_die_follows_the_spreadsheet_and_the_order_of_size",
		"test_fight_result_draws_inside_the_5_percent_band",
		"test_fight_with_no_damage_stays_finite",
		"test_guard_multiplies_the_resistances_of_the_defender",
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
		"test_training_gain_survives_float_error_on_an_exact_value",
		"test_seven_trainings_each_sum_200_percent",
		"test_training_general_factor",
		"test_training_gain_never_negative",
		"test_training_gain_has_no_cap", "test_training_gain_can_be_zero",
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
		"test_cast_word_at_incubation_start",
		"test_cast_refused_without_money_or_with_invalid_word",
		"test_incubation_without_word_costs_nothing",
		"test_study_word_shows_base_and_does_not_count_as_use",
		"test_same_word_same_base_in_a_save_and_other_base_in_other_save",
		"test_word_has_no_use_limit",
		"test_enchanted_gene_shows_at_hatch_and_letter_comes_from_the_egg",
		"test_save_keeps_notebook_and_enchantment_but_not_the_key",
		"test_championship_rounds_play_each_pair_twice",
		"test_new_rival_has_unique_name_shop_genome_and_career_4_to_6",
		"test_championship_points_3_1_0_and_tie_break_by_vitality_then_seed",
		"test_season_plays_56_matches_per_division_and_the_stronger_wins",
		"test_end_of_season_moves_2_up_2_down_and_excludes_the_last_2_of_c",
		"test_vacancy_chain_with_1_and_2_retirements_in_a",
		"test_new_world_has_4_kingdoms_of_3_divisions_of_8_rivals_after_the_hidden_seasons",
		"test_game_plays_the_championship_in_the_weeks_of_the_note",
		"test_save_keeps_the_rivals_divisions_and_results",
		"test_championship_entry_in_the_window_pays_the_fee_of_the_division",
		"test_championship_match_changes_the_state_and_the_motivation",
		"test_dragon_fights_the_match_worse_with_fatigue_and_tension",
		"test_match_comes_after_the_action_of_the_week",
		"test_match_uses_the_state_after_the_action_of_the_week",
		"test_routine_rule_reads_the_fatigue_of_the_start_of_the_week",
		"test_meal_rule_reads_the_hunger_of_the_start_of_the_week",
		"test_dragon_plays_a_match_and_conceives_in_the_same_week",
		"test_refusal_and_a_dead_dragon_with_no_substitute_lose_by_walkover",
		"test_refusal_at_the_start_of_the_week_is_no_walkover_after_the_decay",
		"test_end_of_season_gives_the_prize_the_egg_and_the_placement",
		"test_entered_dragon_cannot_be_sold_until_week_39",
		"test_player_keeps_the_position_only_with_an_entry_in_each_season",
		"test_last_2_of_c_cannot_enter_the_next_season",
		"test_pending_and_alerts_of_the_championship",
		"test_save_keeps_the_entry_and_the_player_in_the_championship",
		"test_values_before_the_match_sum_the_action_the_meal_and_the_decay",
		"test_match_effects_enter_after_the_fight_and_are_clamped",
		"test_motivation_decays_4_to_0_without_passing_0",
		"test_fatigue_and_tension_above_50_lower_the_fight_stats",
		"test_match_result_changes_the_motivation",
		"test_dragon_keeps_the_history_of_encounters",
		"test_motivation_minus_100_refuses_every_action",
		"test_hunger_alert_at_80_and_death_at_100",
		"test_save_from_before_the_changes_of_december_cannot_migrate",
		"test_calendar_date_of_an_absolute_week",
		"test_friendly_weeks_follow_the_note",
		"test_friendly_opponent_is_the_east_rival_with_the_smallest_distance",
		"test_friendly_opponent_tie_is_decided_by_the_seed",
		"test_friendly_win_pays_double_and_counts_as_a_match",
		"test_friendly_draw_gives_the_bet_back_and_defeat_loses_it",
		"test_friendly_fight_uses_the_fatigue_before_the_match",
		"test_fight_choice_starts_free_and_open_and_stays_until_changed",
		"test_fight_choice_refuses_values_out_of_the_lists",
		"test_guard_of_the_player_changes_the_friendly_the_championship_and_the_imperial",
		"test_save_keeps_the_fight_choice",
		"test_version_8_save_gets_free_and_open",
		"test_friendly_goes_in_the_history_of_the_2_dragons",
		"test_championship_and_imperial_fights_go_in_the_history_also_between_rivals",
		"test_defeat_by_walkover_does_not_go_in_the_history",
		"test_history_keeps_5_fights_and_the_counts_restart_in_week_1",
		"test_save_keeps_the_history_of_the_dragons_and_the_rivals",
		"test_version_9_save_gets_an_empty_history",
		"test_stubborn_rival_focuses_its_highest_stat_and_guards_the_highest_stat_of_the_opponent",
		"test_studious_rival_focuses_the_highest_damage_and_guards_the_most_used_focus",
		"test_studious_rival_counts_each_attack_of_a_free_fight_and_breaks_a_tie_by_the_last",
		"test_clever_rival_focuses_the_2nd_damage_when_the_opponent_guards_the_1st",
		"test_unpredictable_rival_rolls_focus_and_guard_by_the_seed",
		"test_rival_gets_a_temperament_by_its_seed_at_birth",
		"test_rivals_choose_by_temperament_in_every_competition",
		"test_rival_chooses_with_the_history_until_the_week_before",
		"test_save_keeps_the_temperament_of_the_rivals",
		"test_version_10_save_gets_the_temperament_of_each_rival_by_its_seed",
		"test_friendly_entry_refusals",
		"test_refusal_turns_a_friendly_into_a_defeat_by_walkover",
		"test_1_competition_per_dragon_per_week",
		"test_rival_plays_the_friendly_and_the_championship_in_the_same_week",
		"test_sale_gives_the_bet_of_the_friendly_back",
		"test_save_keeps_the_friendlies_and_the_friendly_report",
		"test_friendly_is_marked_early_and_the_opponent_is_chosen_in_its_week",
		"test_refusal_before_the_week_of_the_friendly_is_no_walkover",
		"test_friendly_cancel_until_the_week_before_gives_the_bet_back",
		"test_death_before_the_friendly_gives_the_bet_back",
		"test_friendly_mark_is_refused_with_a_match_in_the_week_of_the_friendly",
		"test_filhote_is_refused_in_every_competition",
		"test_save_keeps_the_mark_and_a_confirmed_friendly_of_version_6_stays",
		"test_week_plan_shows_the_match_and_the_action_that_advance_week_plays",
		"test_week_plan_shows_the_state_the_match_uses",
		"test_no_valid_friendly_week_means_no_next_friendly",
		"test_no_opponent_in_the_week_of_the_friendly_cancels_the_mark",
		"test_imperial_of_year_1_has_the_2_rivals_of_a_with_most_vitality",
		"test_imperial_bracket_follows_the_weeks_and_the_matches_of_the_note",
		"test_imperial_draw_goes_to_more_vitality_then_the_seed",
		"test_championship_of_year_n_qualifies_for_the_imperial_of_year_n_plus_1",
		"test_player_in_the_2_first_of_a_goes_to_the_imperial_and_cannot_sell_the_dragon",
		"test_imperial_match_is_the_action_of_the_week_and_the_winner_gets_the_prize_and_the_egg",
		"test_imperial_3rd_place_gets_2500",
		"test_imperial_substitute_after_a_death_and_walkover_with_no_dragon",
		"test_imperial_dragon_has_1_competition_per_week",
		"test_mark_in_weeks_51_and_52_reads_the_matches_of_week_1_of_next_year",
		"test_save_keeps_the_imperial",
		"test_imperial_match_changes_the_prestige_by_80",
		"test_prestige_starts_at_0_and_a_match_adds_or_takes_the_value_of_the_competition",
		"test_prestige_stays_between_0_and_1000",
		"test_championship_match_changes_the_prestige_by_the_division",
		"test_friendly_changes_the_prestige_by_3",
		"test_save_keeps_the_prestige_and_its_change_in_the_report",
		"test_shop_rarity_is_a_straight_line_from_prestige_0_to_1000",
		"test_shop_refresh_uses_the_prestige_of_its_week",
		"test_version_3_save_from_before_the_competitions_opens",
		"test_rival_name_has_a_numbered_fallback_when_every_roll_is_taken",
		"test_competition_week_refusals_name_any_competition",
		"test_player_tie_break_uses_the_vitality_of_week_39",
		"test_new_game_starts_with_ignis",
		"test_ignis_can_breed_in_week_2",
		"test_save_keeps_ignis",
		"test_old_save_waiting_for_the_starting_egg_gets_ignis",
		"test_old_save_gets_the_ignis_of_v05_when_the_data_changes",
		"test_old_save_with_the_starting_egg_chosen_gets_no_ignis",
		"test_work_from_the_list_gives_money_and_no_stat",
		"test_work_from_a_rule_decides_the_week",
		"test_motivation_minus_100_refuses_the_work",
		"test_saved_routine_and_template_accept_the_work",
		"test_screens_show_the_version_of_the_project_settings",
		"test_report_items_have_a_kind_good_warning_danger_or_neutral",
		"test_report_kind_of_a_match_is_good_for_a_win_neutral_for_a_draw_and_warning_for_a_loss",
		"test_report_kind_of_an_end_is_good_for_a_title_or_a_promotion_and_warning_for_a_relegation",
		"test_report_kind_of_an_alert_keeps_the_colour_of_the_alert",
		"test_state_word_and_level_change_at_the_limits_of_the_state_rules",
		"test_state_words_agree_with_the_sex_of_the_dragon",
		"test_state_change_shows_as_an_arrow_with_the_difference",
		"test_main_scene_opens_every_screen_of_a_new_game",
		"test_main_scene_opens_every_screen_of_a_game_of_many_weeks",
		"test_main_scene_shows_the_report_after_the_week_buttons",
		"test_top_bar_follows_the_weeks_the_purchases_and_the_sales",
		"test_confirm_panel_cancel_does_nothing_and_the_danger_button_runs_the_action",
		"test_every_confirmation_of_the_screens_uses_the_confirm_panel",
		"test_glossary_gives_the_definition_of_a_known_term_only",
		"test_glossary_has_the_text_of_the_vault",
		"test_a_term_shows_its_definition_in_a_hint",
		"test_top_bar_terms_have_hints",
		"test_week_terms_have_hints",
		"test_welcome_card_shows_only_before_the_first_week",
		"test_week_grid_shows_the_plan_of_the_list_and_the_phase_changes",
		"test_week_grid_rests_the_filhote_and_ends_in_the_week_of_the_death",
		"test_week_grid_shows_the_conception_and_the_gestation",
		"test_week_grid_shows_the_entered_matches",
		"test_sheet_shows_2_columns_the_grid_over_the_routine_and_a_red_sale",
		"test_fight_preparation_shows_the_2_histories_side_by_side_in_equal_panels",
		"test_competition_terms_have_hints",
		"test_a_new_screen_opens_at_the_top_and_a_redraw_keeps_the_scroll",
		"test_rename_refusal_on_the_week_shows_at_the_top_once",
		"test_week_report_shows_the_important_items_first",
		"test_state_bar_has_the_colour_of_its_kind",
		"test_training_names_follow_the_trainings",
		"test_state_bar_can_shrink_so_the_sheet_has_room_for_the_grid",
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


func load_rules() -> GameRules:
	return load(RULES_PATH) as GameRules


# --- Game: dragons, shop, eggs, incubation and sale (vault/llm/Ovo.md, vault/llm/Genoma.md) ---


func new_game(game_seed: int) -> Game:
	return Game.new(load_rules(), game_seed)


## A game with this many stored eggs and the money it had before the purchases.
func game_with_eggs(game_seed: int, count: int) -> Game:
	var game := new_game(game_seed)
	game.money += 10000
	for i in count:
		game.buy_egg(0)
	game.money -= 10000
	return game


## Incubates the first stored egg and plays the 4 weeks. Returns the new dragon.
func hatch_first_egg(game: Game) -> Dragon:
	var egg_id: int = game.eggs[0].id
	game.start_incubation(egg_id)
	for i in 4:
		game.advance_week()
	return game.dragon_of(egg_id)


## A game with 1 hatched dragon, no egg, and the starting money minus the egg. The dragon is a Jovem
## (week 15 of life), so it can train, work and fight.
func game_with_dragon(game_seed: int) -> Game:
	var game := game_with_eggs(game_seed, 1)
	hatch_first_egg(game).age = 15
	return game


func test_new_game_starts_at_week_1() -> bool:
	var game := new_game(1)
	check(game.week == 1, "new game starts at week 1")
	check(game.money == 2000, "new game starts with 2000 money")
	check(game.slots == 3, "new game starts with 3 slots")
	check(game.dragons.is_empty() and game.eggs.is_empty(), "new game has no dragon and no egg")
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
	return true


func test_shop_egg_has_sex_price_and_parents_but_no_genome_yet() -> bool:
	var females := 0
	var eggs := 0
	var all_ok := true
	for game_seed in 100:
		for egg: Egg in new_game(game_seed).shop:
			eggs += 1
			if egg.sex == Dragon.Sex.FEMALE:
				females += 1
			if egg.genome != null or egg.father == null or egg.mother == null or egg.id != 0:
				all_ok = false
			if egg.price < 400 or egg.price > 900:
				all_ok = false
	check(all_ok, "a shop egg has 2 parents and a price from 400 to 900, and no ID and no genome yet")
	check(absf(females / float(eggs) - 0.5) < 0.05, "the egg sex is 50/50 (got %d of %d females)" % [females, eggs])
	return true


func test_shop_parents_follow_the_shop_rarity() -> bool:
	# Shop rarity of the spreadsheet: about 3 genes of grade 0, 2 of grade 1 and none of grade 2.
	var counts := [0, 0, 0]
	var parents := 0
	for game_seed in 100:
		for egg: Egg in new_game(game_seed).shop:
			for parent: Genome in [egg.father, egg.mother]:
				parents += 1
				for grade in 3:
					counts[grade] += genes_of_grade(parent, grade)
	check(absf(counts[0] / float(parents) - 3.0) < 0.2, "shop parents have about 3 genes of grade 0")
	check(absf(counts[1] / float(parents) - 2.0) < 0.2, "shop parents have about 2 genes of grade 1")
	check(counts[2] == 0, "shop parents have no gene of grade 2")
	return true


func test_egg_price_is_linear_in_the_mean_power_of_the_parents() -> bool:
	var rules := load_rules()
	check(rules.egg_price(0.0) == 400, "power 0% costs 400")
	check(rules.egg_price(1.0) == 900, "power 100% costs 900")
	check(rules.egg_price(0.5) == 650, "power 50% costs 650")
	# 400 + 500 × 7/63 = 455.6, rounded to tens.
	check(rules.egg_price(7.0 / 63.0) == 460, "power 11.1% costs 460")
	var egg: Egg = new_game(5).shop[0]
	check(egg.price == rules.egg_price((egg.father.power() + egg.mother.power()) / 2.0),
		"the shop egg price uses the mean power of its 2 parents")
	return true


func test_buy_egg() -> bool:
	var game := new_game(4)
	var egg: Egg = game.shop[2]
	var price := egg.price
	check(game.buy_egg(2) == "", "buying with enough money succeeds")
	check(game.money == 2000 - price, "buying takes the price")
	check(game.eggs == [egg], "the bought egg is stored")
	check(egg.id > 0, "the bought egg gets an ID")
	check(game.shop.size() == 4 and not egg in game.shop, "the bought egg leaves the shop")
	check(game.buy_egg(9) != "", "buying an egg that is not in the shop is refused")
	return true


func test_bought_egg_gets_a_genome_from_its_parents() -> bool:
	var all_ok := true
	var different := false
	for game_seed in 50:
		var game := new_game(game_seed)
		var egg: Egg = game.shop[0]
		game.buy_egg(0)
		var parents := egg.father.union(egg.mother).to_text()
		var text := egg.genome.to_text()
		if egg.genome.size() == 0:
			all_ok = false
		for i in range(0, text.length(), 2):
			if not text.substr(i, 2) in parents:
				all_ok = false
		if text != parents:
			different = true
	check(all_ok, "the genome of a bought egg has only genes of its parents, and at least 1")
	check(different, "the genome of a bought egg is not always every gene of the parents")
	return true


func test_egg_bought_in_another_week_gives_the_same_dragon() -> bool:
	var early := new_game(9)
	var late := new_game(9)
	early.buy_egg(1)
	late.new_entity_id()
	late.advance_week()
	late.advance_week()
	late.buy_egg(1)
	check(early.eggs[0].genome.to_text() == late.eggs[0].genome.to_text(),
		"the same shop egg gets the same genome in week 1 and week 3")
	var a := hatch_first_egg(early)
	var b := hatch_first_egg(late)
	check(a.stats == b.stats and a.name == b.name and a.sex == b.sex,
		"the same shop egg gives the same dragon in another week and with another ID")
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


func test_sell_last_egg_without_dragon_is_refused() -> bool:
	var game := new_game(4)
	game.buy_egg(0)
	var money_before := game.money
	check(game.sell_egg(game.eggs[0].id) != "", "selling the last egg with no dragon is refused")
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
	# No dragon, no egg, money below the cheapest egg: 1 free egg.
	var poor := new_game(6)
	poor.money = 0
	var report := poor.advance_week()
	check(poor.eggs.size() == 1 and report["free_egg"], "a player with nothing gets 1 free egg")
	var free_egg: Egg = poor.eggs[0]
	check(free_egg.id > 0 and free_egg.genome != null, "the free egg gets an ID and a genome")
	check(poor.advance_week()["free_egg"] == false and poor.eggs.size() == 1, "with the free egg, no second free egg")

	# Money equal to the cheapest egg after the gasto administrativo of week 1: no free egg.
	var exact := new_game(6)
	exact.money = cheapest_price(exact) + rules.admin_fee
	check(exact.advance_week()["free_egg"] == false and exact.eggs.is_empty(), "money for the cheapest egg: no free egg")

	# Money just below the cheapest egg: free egg.
	var almost := new_game(6)
	almost.money = cheapest_price(almost) + rules.admin_fee - 1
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
	empty_shop.money = rules.egg_min_price + rules.admin_fee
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


func test_free_egg_parents_are_weaker_than_shop_parents() -> bool:
	var free_power := 0.0
	var shop_power := 0.0
	for game_seed in 60:
		var game := new_game(game_seed)
		game.money = 0
		game.advance_week()
		var egg: Egg = game.eggs[0]
		free_power += egg.father.power() + egg.mother.power()
		var shop_egg: Egg = new_game(game_seed).shop[0]
		shop_power += shop_egg.father.power() + shop_egg.mother.power()
	check(free_power < shop_power * 0.8, "free egg parents have a lower power than shop parents")
	return true


func test_start_incubation() -> bool:
	var game := game_with_eggs(7, 2)
	var egg: Egg = game.eggs[0]
	check(game.start_incubation(egg.id) == "", "a stored egg with a free slot starts its incubation")
	check(game.eggs.size() == 1 and not game.eggs.has(egg), "the incubated egg leaves the stored eggs")
	check(game.incubations == [egg], "the egg is in incubation")
	check(egg.weeks_left == 4, "the incubation takes 4 weeks")
	check(game.free_slots() == 2, "the egg in incubation uses 1 of the 3 slots")
	check(game.start_incubation(egg.id) != "", "an egg already in incubation cannot start again")
	return true


func test_start_incubation_refused_without_free_slot() -> bool:
	var game := game_with_eggs(7, 4)
	for i in 3:
		check(game.start_incubation(game.eggs[0].id) == "", "incubation %d of 3 starts" % (i + 1))
	var refusal := game.start_incubation(game.eggs[0].id)
	check(refusal != "", "with no free slot, the incubation is refused with a reason")
	check(game.eggs.size() == 1 and game.incubations.size() == 3, "a refused incubation changes nothing")
	return true


func test_sell_incubating_egg_is_refused() -> bool:
	var game := game_with_eggs(7, 2)
	var egg_id: int = game.eggs[0].id
	game.start_incubation(egg_id)
	var money_before := game.money
	check(game.sell_egg(egg_id) != "", "selling an egg in incubation is refused")
	check(game.incubations.size() == 1 and game.money == money_before, "a refused sale changes nothing")
	check(game.sell_egg(game.eggs[0].id) == "", "with an egg in incubation, the last stored egg can be sold")
	return true


func test_egg_hatches_after_4_weeks() -> bool:
	var game := game_with_eggs(7, 1)
	var egg: Egg = game.eggs[0]
	game.start_incubation(egg.id)
	for week in 3:
		var report := game.advance_week()
		check(report["births"].is_empty() and game.incubations.size() == 1, "week %d of incubation: no hatch" % (week + 1))
	check(egg.weeks_left == 1, "1 week of incubation is left")
	var report := game.advance_week()
	check(report["births"].size() == 1, "after the 4th week the egg hatches and the report has the birth")
	check(game.incubations.is_empty() and game.dragons.size() == 1, "the egg leaves incubation and the dragon is in the ranch")
	var dragon: Dragon = game.dragons[0]
	check(report["births"][0] == dragon.id and dragon.id == egg.id, "the dragon keeps the ID of its egg")
	check(dragon.sex == egg.sex, "the dragon has the sex of the egg")
	check(dragon.genome.to_text() == egg.genome.to_text(), "the dragon has the genome of the egg")
	check(dragon.name != "" and game.rules.dragon_names.has(dragon.name), "the dragon gets a name from the data")
	check(dragon.stats.size() == 6 and dragon.stats.all(func(stat: int) -> bool: return stat >= 10 and stat <= 30),
		"each of the 6 trainable stats starts from 10 to 30")
	check(dragon.age == 0 and dragon.wins == 0 and dragon.placements.is_empty(),
		"the dragon starts with age 0, with no wins and no placements")
	check(dragon.routine.steps == [Routine.REST] and dragon.routine.rules.is_empty(), "a new dragon only rests")
	check(game.free_slots() == 2, "the dragon uses the slot of its egg")
	return true


func test_initial_stats_use_every_value_from_10_to_30() -> bool:
	var seen := {}
	for game_seed in 12:
		var game := game_with_dragon(game_seed)
		for stat: int in game.dragons[0].stats:
			seen[stat] = true
	var values := seen.keys()
	values.sort()
	check(values.min() == 10 and values.max() == 30, "the initial stats go from 10 to 30 (got %s)" % [values])
	check(values.size() >= 18, "the initial stats use most values from 10 to 30 (got %d)" % values.size())
	return true


func test_dragon_shows_bonus_resistances_and_power() -> bool:
	var dragon := Dragon.new()
	dragon.genome = Genome.parse("0a2a0d1d0i")
	check(is_equal_approx(dragon.bonus(TrainingRules.Stat.GOLPE), 1.3), "Golpe bonus: 0d + 1d = 130%")
	check(is_equal_approx(dragon.bonus(TrainingRules.Stat.INTELIGENCIA), 1.1), "Inteligência bonus: 0i = 110%")
	check(is_equal_approx(dragon.bonus(TrainingRules.Stat.FOGO), 1.0), "Fogo bonus with no gene: 100%")
	check(is_equal_approx(dragon.resistance(0), 1.0 / 1.5), "Res. Golpe: 0a + 2a = damage × 1/1.5")
	check(is_equal_approx(dragon.resistance(2), 1.0), "Res. Fogo with no gene: full damage")
	check(is_equal_approx(dragon.power(), 9.0 / 63.0), "power: (3 × 1 + 1 × 2 + 1 × 4) / 63")
	return true


func test_dragons_only_rest_and_get_older() -> bool:
	var game := game_with_dragon(8)
	var dragon: Dragon = game.dragons[0]
	var stats := dragon.stats.duplicate()
	for i in 10:
		game.advance_week()
	check(dragon.stats == stats, "a resting dragon keeps its stats")
	check(dragon.age == 25, "the dragon gets 1 week older each week")
	return true


func test_dragon_dies_in_week_300_and_goes_to_the_memorial() -> bool:
	var game := game_with_dragon(9)
	var dragon: Dragon = game.dragons[0]
	dragon.age = 298
	dragon.stats.assign([40, 50, 60, 70, 80, 90])
	dragon.wins = 7
	dragon.placements.assign([{"competition": "championship", "year": 2, "division": 1, "place": 3}])
	var report := game.advance_week()
	check(report["deaths"].is_empty() and game.dragons.size() == 1 and dragon.age == 299,
		"in week 299 of life the dragon is alive")
	report = game.advance_week()
	check(report["deaths"] == [dragon.id], "the report has the death in week 300 of life")
	check(game.dragons.is_empty() and game.free_slots() == game.slots, "the dead dragon leaves the ranch and frees its slot")
	check(game.memorial.size() == 1, "the memorial has 1 record")
	var record: Dictionary = game.memorial[0]
	check(record["id"] == dragon.id and record["name"] == dragon.name and record["stats"] == [40, 50, 60, 70, 80, 90]
		and record["wins"] == 7 and record["placements"] == dragon.placements, "the record has the name, final stats, wins and placements")
	return true


func test_dragon_vitality_follows_the_age() -> bool:
	var dragon := Dragon.new()
	dragon.genome = Genome.parse("0a")
	dragon.stats.assign([40, 50, 60, 70, 80, 90])
	var expected := {0: 0.0, 25: 65.0 * 0.75, 75: 65.0, 125: 65.0 * 0.9875, 300: 0.0}
	for age: int in expected:
		dragon.age = age
		check(is_equal_approx(dragon.vitality(), expected[age]), "Vitalidade in week %d is %s (got %s)" % [age, expected[age], dragon.vitality()])
	return true


func test_age_phases_are_5() -> bool:
	var rules := load_rules()
	var expected := {0: "Filhote", 14: "Filhote", 15: "Jovem", 50: "Jovem", 51: "Jovem adulto", 100: "Jovem adulto",
		101: "Adulto", 200: "Adulto", 201: "Idoso", 300: "Idoso"}
	for age: int in expected:
		check(rules.phase_names[rules.phase_of(age)] == expected[age],
			"week %d of life is in the phase %s (got %s)" % [age, expected[age], rules.phase_names[rules.phase_of(age)]])
	return true


func test_rename_and_name_roll() -> bool:
	var game := game_with_dragon(15)
	var dragon: Dragon = game.dragons[0]
	check(game.rules.dragon_names.has(dragon.name), "the hatch rolls a name from the list")
	check(game.rename(dragon.id, "  Rex ") == "" and dragon.name == "Rex", "rename changes the name")
	check(game.rename(dragon.id, "   ") != "" and dragon.name == "Rex", "an empty name is refused")
	check(game.rename(999, "Rex") != "", "renaming a dragon not in the ranch is refused")
	return true


func pending_with(game: Game, button: String) -> Array[Dictionary]:
	return game.pending().filter(func(item: Dictionary) -> bool: return item["button"] == button)


func test_pending_buttons_of_shop_and_eggs() -> bool:
	var game := new_game(64)
	check(pending_with(game, "Loja").size() == 1, "no dragon and no egg gives the button Loja")
	game.buy_egg(0)
	check(pending_with(game, "Incubar").size() == 1 and pending_with(game, "Incubar")[0]["screen"] == "eggs",
		"a stored egg and a free slot give the button Incubar")
	game.start_incubation(game.eggs[0].id)
	check(game.pending().is_empty(), "with the egg in incubation, there is no pending item")
	return true


func test_no_free_egg_with_incubation_or_dragon() -> bool:
	var game := game_with_eggs(17, 1)
	game.start_incubation(game.eggs[0].id)
	game.money = 0
	for i in 6:
		if game.advance_week()["free_egg"]:
			check(false, "no free egg with an egg in incubation or a dragon")
	check(game.dragons.size() == 1 and game.eggs.is_empty(), "the player has 1 dragon and no free egg")
	return true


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


func test_sale_price_follows_power_and_vitality() -> bool:
	var rules := load_rules()
	# The 2 examples of vault/llm/Economia.md, Venda.
	check(rules.dragon_sale_price(0.11, 540.0) == 490, "a shop dragon with 1 year of training sells for 490")
	check(rules.dragon_sale_price(0.42, 830.0) == 1260, "an Auge dragon of a Divisão A egg sells for about 1250")
	check(rules.dragon_sale_price(0.0, 0.0) == 0, "no power and no vitality sell for 0")
	check(rules.dragon_sale_price(0.1, 123.0) == 260, "the price is rounded to tens")
	return true


func test_old_dragon_sells_for_less_by_its_vitality() -> bool:
	var game := game_with_dragon(41)
	var dragon: Dragon = game.dragons[0]
	dragon.stats.assign([600, 600, 600, 600, 600, 600])
	dragon.age = 100
	var auge_price := game.dragon_sale_price(dragon)
	check(auge_price == roundi((2000.0 * dragon.power() + 300.0) / 10.0) * 10, "an Auge dragon sells by its full vitality")
	dragon.age = 280
	var old_price := game.dragon_sale_price(dragon)
	check(old_price < auge_price and old_price > auge_price / 2, "an old dragon sells for less, with no half-price rule")
	return true


func test_sale_that_leaves_no_dragon_and_no_egg_is_refused() -> bool:
	var game := game_with_dragon(42)
	var dragon: Dragon = game.dragons[0]
	check(game.eggs.is_empty() and game.incubations.is_empty(), "the ranch has only the dragon")
	var money := game.money
	check(game.sell_dragon(dragon.id) != "" and game.dragons.size() == 1 and game.money == money,
		"the sale of the last dragon with no egg is refused")
	check(game.sell_dragon(999) != "", "the sale of a dragon not in the ranch is refused")
	game.money += 1000
	game.buy_egg(0)
	money = game.money
	var price := game.dragon_sale_price(dragon)
	check(game.sell_dragon(dragon.id) == "", "with a stored egg, the sale is accepted")
	check(game.dragons.is_empty() and game.money == money + price, "the dragon leaves the ranch for its price")
	check(game.free_slots() == game.slots, "the sale frees the slot")

	var other := game_with_dragon(43)
	other.money += 1000
	other.buy_egg(0)
	check(other.start_incubation(other.eggs[0].id) == "", "the other ranch has an egg in incubation")
	check(other.sell_dragon(other.dragons[0].id) == "", "an egg in incubation counts as an egg for the sale")
	return true


func alert_kinds(report: Dictionary) -> Array:
	return report.get("alerts", []).map(func(alert: Dictionary) -> String: return alert["kind"])


func test_advance_until_alert_stops_at_hatch() -> bool:
	var game := game_with_eggs(70, 1)
	game.start_incubation(game.eggs[0].id)
	var report := game.advance_until_alert()
	check(report["stop"] == "alert" and alert_kinds(report) == ["hatch"] and report["weeks"] == 4,
		"the click stops at the hatch after 4 weeks")
	check(report["week"] == 1 and report["last_week"] == 4 and report["births"].size() == 1,
		"the report joins the 4 weeks and has the birth")
	return true


func test_advance_until_alert_stops_at_60_weeks() -> bool:
	var game := game_with_dragon(76)
	# In the Adulto, far from the next phase and the alert of the last weeks: no life alert in 60 weeks.
	game.dragons[0].age = 110
	var report := game.advance_until_alert()
	check(report["stop"] == "limit" and report["weeks"] == 60 and report["week"] == 5 and report["last_week"] == 64
		and game.week == 65, "with no alert, the click stops after 60 weeks")
	return true


func test_advance_until_alert_stops_when_the_ranch_is_empty() -> bool:
	var game := game_with_eggs(77, 1)
	var report := game.advance_until_alert()
	check(report["stop"] == "empty_ranch" and report["weeks"] == 1 and alert_kinds(report).is_empty(),
		"with no dragon and no egg in incubation, the click stops after 1 week")
	return true


func test_life_alerts_come_once_each_until_the_death() -> bool:
	var game := game_with_eggs(78, 1)
	hatch_first_egg(game)
	# Money for the meals of the whole life: with no meal, the dragon would starve first.
	game.money += 100000
	var dragon: Dragon = game.dragons[0]
	var name := dragon.name
	var stats := dragon.stats.duplicate()
	# Clicks of "Avançar até um aviso" until the dragon dies: [age after the click, alert kinds].
	var stops := []
	var texts := []
	for click in 10:
		var report := game.advance_until_alert()
		stops.append([dragon.age, alert_kinds(report)])
		for alert: Dictionary in report["alerts"]:
			texts.append(alert["text"])
		if not game.dragons.has(dragon):
			break
	check(stops == [[15, ["phase"]], [51, ["phase"]], [101, ["phase"]], [161, []], [201, ["phase"]], [261, []],
		[292, ["last_weeks"]], [300, ["death"]]],
		"alerts: Jovem at 15, Jovem adulto at 51, Adulto at 101, Idoso at 201, 8 weeks left at 292, death at 300, 1 time each (got %s)" % [stops])
	check(texts == ["%s entrou na fase Jovem." % name, "%s entrou na fase Jovem adulto." % name,
		"%s entrou na fase Adulto." % name, "%s entrou na fase Idoso." % name,
		"Faltam 8 semanas de vida para %s." % name, "%s morreu." % name], "alert texts (got %s)" % [texts])
	return true


## Runs the same commands on a game: some weeks, with new entities, purchases, sales,
## incubations, renames, slots and dragon sales on the way.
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
		if i % 2 == 1 and not game.eggs.is_empty():
			game.start_incubation(game.eggs[0].id)
		if i == 7:
			game.buy_slot()
			game.rename(game.dragons[0].id, "Rex")
		if i == 9:
			game.sell_dragon(game.dragons[-1].id)
		game.advance_week()


func test_same_seed_and_commands_give_same_state() -> bool:
	var a := new_game(2024)
	var b := new_game(2024)
	play_weeks(a, 12)
	play_weeks(b, 12)
	check(a.dragons.size() >= 2, "the game has dragons after 12 weeks")
	check(a.to_dict() == b.to_dict(), "same seed and commands give the same state after 12 weeks")
	check(a.to_dict() != new_game(2025).to_dict(), "another seed gives another state")
	return true


func test_save_round_trip() -> bool:
	# Above 2^53: a JSON number would lose the last digits, the text must not.
	var big_seed := 9007199254740993
	var original := new_game(big_seed)
	play_weeks(original, 10)
	check(not original.eggs.is_empty(), "the saved game has eggs")
	check(not original.incubations.is_empty() and original.incubations[0].weeks_left < 4,
		"the saved game has an egg in incubation")
	check(original.dragons.size() >= 2, "the saved game has dragons")
	check(original.slots == 4, "the saved game has a bought slot")
	var dragon: Dragon = original.dragons[0]
	dragon.wins = 4
	dragon.placements.assign([{"competition": "championship", "year": 1, "division": 2, "place": 0}])
	var json := JSON.stringify(SaveFormat.make(original, {}))
	var parsed := SaveFormat.parse(json)
	check(parsed["status"] == SaveFormat.Status.OK, "the save of the game opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.game_seed == big_seed, "the game seed survives the JSON as text")
	check(json.contains("\"genome\": \"%s\"" % dragon.genome.to_text()) or json.contains("\"genome\":\"%s\"" % dragon.genome.to_text()),
		"the genome goes in the save as canonical text")
	check(loaded.to_dict() == original.to_dict(), "to_dict -> JSON -> from_dict gives the same state")
	var loaded_dragon := loaded.dragon_of(dragon.id)
	check(loaded_dragon.name == "Rex" and loaded_dragon.genome.to_text() == dragon.genome.to_text()
		and loaded_dragon.stats == dragon.stats and loaded_dragon.age == dragon.age,
		"name, genome, stats and age survive the save")
	check(loaded_dragon.wins == 4 and loaded_dragon.placements == dragon.placements, "wins and placements survive the save")
	check(loaded.shop.size() == original.shop.size() and loaded.shop[0].genome == null, "the shop survives the save")
	original.memorial.append({"id": 99, "name": "Velho", "stats": [1, 2, 3, 4, 5, 6], "wins": 3,
		"placements": [{"competition": "championship", "year": 1, "division": 2, "place": 5}]})
	loaded = Game.from_dict(SaveFormat.parse(JSON.stringify(SaveFormat.make(original, {})))["data"]["game"], load_rules())
	check(loaded.memorial == original.memorial, "the memorial survives the save")
	play_weeks(original, 6)
	play_weeks(loaded, 6)
	check(loaded.to_dict() == original.to_dict(), "the weeks after loading give the same result")
	check(loaded.new_entity_id() == original.new_entity_id(), "the ID counter survives the save")
	return true


func test_invalid_save_is_detected() -> bool:
	var game := game_with_dragon(42)
	game.money += 1000
	game.buy_egg(0)
	var good := SaveFormat.make(game, {})
	check(SaveFormat.parse(JSON.stringify(good))["status"] == SaveFormat.Status.OK, "a good save is valid")
	var version := SaveFormat.CURRENT_VERSION
	var bad_texts := {
		"not JSON": "isto não é json {",
		"JSON that is not an object": "[1, 2, 3]",
		"no version": JSON.stringify({"game": good["game"], "report": {}}),
		"version 0": JSON.stringify({"save_version": 0, "game": good["game"], "report": {}}),
		"no game": JSON.stringify({"save_version": version, "report": {}}),
		"no report": JSON.stringify({"save_version": version, "game": good["game"]}),
	}
	var bad_games := {}
	var changes := {
		"game with no week": func(g: Dictionary) -> void: g.erase("week"),
		"money as text": func(g: Dictionary) -> void: g["money"] = "muito",
		"seed that is not a number": func(g: Dictionary) -> void: g["game_seed"] = "abc",
		"game with no shop refresh week": func(g: Dictionary) -> void: g.erase("shop_refresh_week"),
		"game with no shop": func(g: Dictionary) -> void: g.erase("shop"),
		"eggs that are not a list": func(g: Dictionary) -> void: g["eggs"] = "nenhum",
		"egg that is not an object": func(g: Dictionary) -> void: g["eggs"] = [7],
		"shop egg with no mother": func(g: Dictionary) -> void: g["shop"][0].erase("mother"),
		"egg with a broken genome": func(g: Dictionary) -> void: g["eggs"][0]["genome"] = "9z",
		"egg with a seed that is not text": func(g: Dictionary) -> void: g["eggs"][0]["seed"] = 5,
		"dragons that are not a list": func(g: Dictionary) -> void: g["dragons"] = {},
		"dragon with no routine": func(g: Dictionary) -> void: g["dragons"][0].erase("routine"),
		"dragon with no genome": func(g: Dictionary) -> void: g["dragons"][0].erase("genome"),
		"dragon with 5 stats": func(g: Dictionary) -> void: g["dragons"][0]["stats"].pop_back(),
		"dragon with no placements": func(g: Dictionary) -> void: g["dragons"][0].erase("placements"),
		"dragon with a name that is not text": func(g: Dictionary) -> void: g["dragons"][0]["name"] = 3,
		"notebook that is not an object": func(g: Dictionary) -> void: g["notebook"] = [],
		"notebook word with no uses": func(g: Dictionary) -> void: g["notebook"] = {"MACAS": {"base": "0gen"}},
		"memorial that is not a list": func(g: Dictionary) -> void: g["memorial"] = "ninguém",
		"memorial record with no stats": func(g: Dictionary) -> void: g["memorial"] = [{"id": 1, "name": "A", "wins": 0, "placements": []}],
	}
	for label: String in changes:
		var copy: Dictionary = good["game"].duplicate(true)
		changes[label].call(copy)
		bad_texts[label] = JSON.stringify({"save_version": version, "game": copy, "report": {}})
	var alert_report := game_with_dragon(42).advance_until_alert()
	check(SaveFormat.parse(JSON.stringify(SaveFormat.make(game, alert_report)))["status"] == SaveFormat.Status.OK,
		"a save with the report of Avançar até um aviso is valid")
	var bad_reports := {
		"report with only the week": {"week": 3},
		"report with births as text": _report_with(alert_report, "births", "nenhum"),
		"report with free egg as text": _report_with(alert_report, "free_egg", "sim"),
		"report with deaths as text": _report_with(alert_report, "deaths", "nenhuma"),
		"report with phase changes as text": _report_with(alert_report, "phase_changes", "nenhuma"),
		"report with an alert with no text": _report_with(alert_report, "alerts", [{"kind": "hatch"}]),
	}
	for label: String in bad_reports:
		bad_texts[label] = JSON.stringify({"save_version": version, "game": good["game"], "report": bad_reports[label]})
	for label: String in bad_texts:
		var result := SaveFormat.parse(bad_texts[label])
		check(result["status"] == SaveFormat.Status.INVALID, "invalid save: %s" % label)
		check(result["error"] != "", "invalid save tells the reason: %s" % label)
	return true


func _report_with(report: Dictionary, key: String, value: Variant) -> Dictionary:
	var copy := report.duplicate(true)
	copy[key] = value
	return copy


func test_full_cycle_from_shop_to_sale() -> bool:
	var game := new_game(31)
	game.money += 2000
	check(game.buy_egg(0) == "" and game.buy_egg(0) == "", "buy 2 eggs")
	for egg: Egg in game.eggs.duplicate():
		check(game.start_incubation(egg.id) == "", "start the incubation of an egg")
	var report := game.advance_until_alert()
	check(report["stop"] == "alert" and game.dragons.size() == 2 and game.week == 5, "the 2 eggs hatch after 4 weeks")
	var sold: Dragon = game.dragons[0]
	var money := game.money
	var price := game.dragon_sale_price(sold)
	check(price > 0, "a newborn dragon has a sale price")
	check(game.sell_dragon(sold.id) == "" and game.money == money + price, "sell 1 dragon for its price")
	check(game.dragons.size() == 1 and game.free_slots() == 2, "1 dragon stays in the ranch")
	return true


## One cycle of the game only through the commands of Game: buy 2 eggs, hatch, train, enter the
## Campeonato, breed (spec #65, ticket #76).
func test_one_cycle_buy_hatch_train_fight_breed() -> bool:
	var game := new_game(76)
	game.create_world()
	game.money += 5000
	for sex: Dragon.Sex in [Dragon.Sex.MALE, Dragon.Sex.FEMALE]:
		while not game.shop.any(func(egg: Egg) -> bool: return egg.sex == sex):
			game.advance_week()
		check(game.buy_egg(game.shop.find_custom(func(egg: Egg) -> bool: return egg.sex == sex)) == "",
			"buy an egg of each sex")
	for egg: Egg in game.eggs.duplicate():
		check(game.start_incubation(egg.id) == "", "start the incubation")
	for i in game.rules.incubation_weeks:
		game.advance_week()
	check(game.dragons.size() == 2 and game.eggs.is_empty(), "the 2 eggs hatch after 4 weeks")
	var father: Dragon = game.dragons.filter(func(d: Dragon) -> bool: return d.sex == Dragon.Sex.MALE)[0]
	var mother: Dragon = game.dragons.filter(func(d: Dragon) -> bool: return d.sex == Dragon.Sex.FEMALE)[0]

	# Past the Filhote, so the dragons can train and fight.
	father.age = 15
	mother.age = 15
	var stats := father.stats.duplicate()
	check(game.set_routine(father.id, [GOLPE_TRAINING] as Array[int], [] as Array[Dictionary]) == "", "set a training")
	game.advance_week()
	check(father.stats[0] > stats[0], "the training raises Golpe")

	check(game.enter_championship(father.id) == "", "enter the Campeonato")
	var result := {}
	while result.is_empty():
		var report := game.advance_week()
		if not report["championship_matches"].is_empty():
			result = report["championship_matches"][0]
	check(result["week"] == 13 and result["dragon"] == father.id, "the dragon plays the first match in week 13")

	while mother.age < game.rules.breeding_min_age:
		game.advance_week()
	check(game.conceive(father.id, mother.id) == "", "the pair conceives")
	for i in game.rules.gestation_weeks:
		game.advance_week()
	check(game.eggs.size() >= 1 and game.eggs.any(func(egg: Egg) -> bool: return egg.origin == "ranch"),
		"the ranch egg is in the stored eggs")
	return true


func test_age_does_not_lower_the_stats() -> bool:
	var old := game_with_example_dragon(77)
	old.dragons[0].age = 200
	var stats := old.dragons[0].stats.duplicate()
	old.set_routine(old.dragons[0].id, [Routine.REST] as Array[int], [] as Array[Dictionary])
	for i in 20:
		old.advance_week()
	check(old.dragons[0].stats == stats, "in Velhice the stats do not go down")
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
			"incubations": [], "dragons": [], "templates": [], "championship_entry": {}},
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


func test_save_of_the_old_design_cannot_migrate() -> bool:
	var old_design := {"save_version": 1, "game": {"game_seed": "42", "monsters": []}, "report": {}}
	var result := SaveFormat.parse(JSON.stringify(old_design))
	check(result["status"] == SaveFormat.Status.CANNOT_MIGRATE, "a save of the old design cannot migrate")
	check(result["data"].is_empty(), "a save that cannot migrate gives no data to load")
	check("design antigo" in result["error"], "the reason tells that the save is of the old design")
	return true


func test_save_from_before_the_december_changes_cannot_migrate() -> bool:
	var version_2 := SaveFormat.make(game_with_dragon(92), {})
	version_2["save_version"] = 2
	version_2["game"].erase("templates")
	var result := SaveFormat.parse(JSON.stringify(version_2))
	check(result["status"] == SaveFormat.Status.CANNOT_MIGRATE, "a version 2 save cannot migrate")
	check(result["error"] != "", "the reason tells why the save does not open")
	return true


func test_newer_save_is_refused() -> bool:
	var newer := {"save_version": 4, "game": {"game_seed": "42"}}
	var result := SaveFormat.parse(JSON.stringify(newer), 3, fake_migrations())
	check(result["status"] == SaveFormat.Status.NEWER, "a version 4 save does not open in a version 3 game")
	check(result["data"].is_empty(), "a refused save gives no data to load")
	check(result["error"] != "", "a refused save tells the reason")
	return true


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
			"incubations": [], "dragons": [], "templates": [], "championship_entry": {}},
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
	var old_save := save_of_week(5)
	old_save["save_version"] = 1  # Needs the broken step.
	var old_text := JSON.stringify(old_save)
	var main := FileAccess.open(TEST_SAVE_DIR + SaveStore.MAIN_FILE, FileAccess.WRITE)
	main.store_string(old_text)
	main.close()
	var result := store.read()
	check(result["status"] == SaveFormat.Status.CANNOT_MIGRATE, "a failed migration blocks the save")
	check(result["used_backup"] == false, "a failed migration does not fall back to the backup")
	check(FileAccess.get_file_as_string(TEST_SAVE_DIR + SaveStore.MAIN_FILE) == old_text,
		"the save that cannot migrate stays the same")
	check(FileAccess.get_file_as_string(TEST_SAVE_DIR + "save.v1.json") == old_text,
		"a copy of the save that cannot migrate is kept, so the game can start a new game over it")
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
	check(FightRules.attack_damages(pair[0], pair[1], fight_balance()) == [25, 38, 60], "X damages: ROUND(attack × resistance / 10)")
	check(FightRules.attack_damages(pair[1], pair[0], fight_balance()) == [60, 37, 47], "Y damages: ROUND(attack × resistance / 10)")
	var chances := FightRules.attack_chances(pair[0])
	check(is_equal_approx(chances[2], 0.732) and is_equal_approx(chances[0], 0.134) and is_equal_approx(chances[1], 0.134),
		"Intelligence 598, Livre: the highest stat (Fogo) 73.2%, others 13.4%")
	check(absf(FightRules.average_damage(pair[0], pair[1], fight_balance()) - 43.9148) < 0.001, "X average damage ≈ 43.915")
	# Livre (v0.5): Y gives the highest chance to Fogo (938), not to Golpe (the highest damage, 60).
	# i = 0.508: (60 × 0.164 + 37 × 0.164 + 47 × 0.672) × hit 90.58% ≈ 43.019.
	check(absf(FightRules.average_damage(pair[1], pair[0], fight_balance()) - 43.0193) < 0.001, "Y average damage ≈ 43.019")
	return true


func duelist_with(attacks: Array[int], intelligence: int, focus: int) -> Duelist:
	var stats: Array[int] = attacks.duplicate()
	stats.append_array([100, 100, intelligence])
	var duelist := Duelist.new(stats, [1.0, 1.0, 1.0], 100)
	duelist.focus = focus
	return duelist


func test_focus_gets_the_highest_chance_and_free_follows_the_highest_stat() -> bool:
	var chances := FightRules.attack_chances(duelist_with([508, 508, 598], 598, Duelist.BITE))
	check(is_equal_approx(chances[1], 0.732) and is_equal_approx(chances[0], 0.134) and is_equal_approx(chances[2], 0.134),
		"Foco Mordida: Mordida 73.2%%, also with a higher Fogo (got %s)" % [chances])
	check(FightRules.attack_chances(duelist_with([10, 20, 30], 1000, Duelist.STRIKE)) == [1.0, 0.0, 0.0],
		"Intelligence 1000 always uses the attack of the Foco")
	check(FightRules.attack_chances(duelist_with([10, 20, 30], 1500, Duelist.FREE)) == [0.0, 0.0, 1.0],
		"Intelligence above 1000 counts as 1000: the lower chance is 0, never negative")
	check(FightRules.attack_chances(duelist_with([300, 300, 100], 500, Duelist.FREE)) == [2.0 / 3.0, 2.0 / 3.0, 1.0 / 6.0],
		"Livre: 2 attacks with the highest stat both get the highest chance")
	return true


func test_fight_tie_on_the_highest_stat_keeps_a_weighted_mean() -> bool:
	# Precision 2 × Speed: hit 98%. Weighted mean divides by the sum of chances:
	# (30 × 2/3 + 30 × 2/3 + 10 × 1/6) / (3/2) = 27.78.
	var attacker := Duelist.new([300, 300, 100, 100, 200, 500], [1.0, 1.0, 1.0], 100)
	var defender := Duelist.new([100, 100, 100, 100, 100, 100], [1.0, 1.0, 1.0], 100)
	check(absf(FightRules.average_damage(attacker, defender, fight_balance()) - 27.7778 * 0.98) < 0.001,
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
	check(absf(FightRules.rounds_to_die(pair[0], pair[1], fight_balance()) - 11.9752) < 0.001, "spreadsheet X: 515.17 ÷ 43.02 ≈ 11.98")
	check(absf(FightRules.rounds_to_die(pair[1], pair[0], fight_balance()) - 13.2150) < 0.001, "spreadsheet Y: 580.33 ÷ 43.91 ≈ 13.21")
	# Batalha.md "Ordem de grandeza": 6 equal stats, age factor 1.
	for stat: int in [100, 500, 900]:
		var stats: Array[int] = [stat, stat, stat, stat, stat, stat]
		var full := Duelist.new(stats, [1.0, 1.0, 1.0], 75)
		var lowest := Duelist.new(stats, [1.0 / 1.7, 1.0 / 1.7, 1.0 / 1.7], 75)
		var r_full := FightRules.rounds_to_die(full, full, fight_balance())
		var r_lowest := FightRules.rounds_to_die(lowest, lowest, fight_balance())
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
	check(FightRules.fight(pair[0], pair[1], fight_balance()) == FightRules.Y_WINS, "spreadsheet: Y lasts 13.2 rounds, X 12.0: Y wins")
	return true


func test_fight_with_no_damage_stays_finite() -> bool:
	var stats: Array[int] = [100, 100, 100, 100, 100, 100]
	var normal := Duelist.new(stats, [1.0, 1.0, 1.0], 75)
	var untouchable := Duelist.new(stats, [0.0, 0.0, 0.0], 75)
	var r_untouchable := FightRules.rounds_to_die(untouchable, normal, fight_balance())
	check(is_finite(r_untouchable) and r_untouchable == FightRules.NO_DAMAGE_ROUNDS,
		"a dragon that takes no damage lasts NO_DAMAGE_ROUNDS, not INF (got %s)" % r_untouchable)
	check(FightRules.fight(untouchable, normal, fight_balance()) == FightRules.X_WINS, "the dragon that takes no damage wins")
	var r_both := FightRules.rounds_to_die(untouchable, untouchable, fight_balance())
	check(FightRules.result(r_both, r_both, 0.05) == FightRules.DRAW, "2 dragons that take no damage draw")
	return true


func fight_balance() -> FightBalance:
	return load("res://data/fight_balance.tres") as FightBalance


func test_guard_multiplies_the_resistances_of_the_defender() -> bool:
	var balance := fight_balance()
	check(is_equal_approx(balance.guarded_resistance, 0.8) and is_equal_approx(balance.other_resistance, 1.1),
		"the Guarda multipliers in the data are 0.8 and 1.1")
	var pair := spreadsheet_duelists()
	check(FightRules.attack_damages(pair[0], pair[1], balance) == [25, 38, 60], "Aberta: the resistances do not change")
	pair[1].guard = Duelist.FIRE
	# Fogo 598 × 1.0 × 0.8 = 47.8; Golpe 508 × 0.5 × 1.1 = 27.9; Mordida 508 × 0.75 × 1.1 = 41.9.
	check(FightRules.attack_damages(pair[0], pair[1], balance) == [28, 42, 48],
		"Guarda Fogo: Fogo × 0.8, Golpe and Mordida × 1.1 (got %s)" % [FightRules.attack_damages(pair[0], pair[1], balance)])
	pair[1].guard = Duelist.STRIKE
	check(FightRules.attack_damages(pair[0], pair[1], balance) == [20, 42, 66], "Guarda Golpe: Golpe × 0.8, the others × 1.1")
	return true


# --- Genome, breeding and egg generator (vault/llm/Genoma.md, vault/llm/Procriação.md, vault/llm/Ovo.md) ---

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


# --- Training and state attributes in the game (vault/llm/Treino semanal.md, vault/llm/Atributos de estado.md) ---

const GOLPE_TRAINING := TrainingRules.Training.GOLPE


## A game with 1 dragon that has the stats and genome of the note example: Golpe 100 (bonus 130%),
## Velocidade 50, Inteligência 20 (bonus 110%), the other stats 10. A young adult: age factor 1.
func game_with_example_dragon(game_seed: int) -> Game:
	var game := game_with_dragon(game_seed)
	var dragon: Dragon = game.dragons[0]
	dragon.age = 60
	dragon.genome = Genome.parse("0a2a0d1d0i")
	dragon.stats.assign([100, 10, 10, 50, 10, 20])
	return game


func test_training_week_follows_the_note_example() -> bool:
	var game := game_with_example_dragon(80)
	var dragon: Dragon = game.dragons[0]
	check(game.set_routine(dragon.id, [GOLPE_TRAINING], []) == "", "the routine can have a training")
	var report := game.advance_week()
	check(dragon.stats == [128, 10, 10, 68, 10, 33], "Golpe +28, Velocidade +18, Inteligência +13 (got %s)" % [dragon.stats])
	check(report["actions"] == [{"dragon": dragon.id, "action": GOLPE_TRAINING, "gains": [28, 0, 0, 18, 0, 13]}],
		"the report has the action and the gain of each stat (got %s)" % [report["actions"]])
	return true


func test_training_gain_uses_the_age_factor() -> bool:
	var gains := {}
	for age: int in [15, 60]:
		var game := game_with_example_dragon(82)
		var dragon: Dragon = game.dragons[0]
		dragon.age = age
		game.set_routine(dragon.id, [GOLPE_TRAINING], [])
		gains[age] = game.advance_week()["actions"][0]["gains"]
	check(gains[60] == [28, 0, 0, 18, 0, 13], "a young adult (factor 1) gains as the note example (got %s)" % [gains[60]])
	# Age 15: factor 1 − (35/50)² = 0.51. Golpe 28.01 × 0.51 = 14.28; Velocidade 18.1 × 0.51 = 9.23;
	# Inteligência 13.49 × 0.51 = 6.88.
	check(gains[15] == [14, 0, 0, 9, 0, 6], "a young dragon gains less (got %s)" % [gains[15]])
	return true


func test_training_gain_uses_the_state_of_the_start_of_the_week() -> bool:
	var game := game_with_example_dragon(81)
	var dragon: Dragon = game.dragons[0]
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	# Spreadsheet example: Fator geral 92.69%.
	dragon.fatigue = 40
	dragon.tension = 10
	dragon.motivation = 30
	dragon.hunger = -20
	var report := game.advance_week()
	check(report["actions"][0]["gains"] == [25, 0, 0, 16, 0, 12],
		"the gain uses the Fator geral of the start of the week (got %s)" % [report["actions"][0]["gains"]])
	check(dragon.fatigue == 47 and dragon.motivation == 26, "the Fadiga changes after the gain: 40 + 26 − 19")
	return true


func test_training_week_follows_the_account() -> bool:
	var game := game_with_dragon(82)
	var dragon: Dragon = game.dragons[0]
	check(dragon.fatigue == 0 and dragon.tension == 0 and dragon.motivation == 0 and dragon.hunger == 0,
		"a newborn has the 4 state attributes at 0")
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	var seen: Array = []
	for i in 3:
		game.advance_week()
		seen.append([dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger])
	check(seen == [[7, 2, 0, -1], [14, 4, 0, -2], [21, 6, 0, -3]],
		"1 training a week with the normal meal: Fadiga +7, Tensão +2, Fome −1 (got %s)" % [seen])
	return true


func test_rest_has_only_the_natural_decay() -> bool:
	var game := game_with_dragon(83)
	var dragon: Dragon = game.dragons[0]
	dragon.fatigue = 100
	dragon.tension = 30
	var seen: Array = []
	for i in 5:
		game.advance_week()
		seen.append([dragon.fatigue, dragon.tension])
	check(seen == [[81, 22], [62, 14], [43, 6], [24, 0], [5, 0]],
		"each rest: Fadiga −19, Tensão −8, stop at 0 (got %s)" % [seen])
	return true


func test_new_meal_rule_comes_from_the_rules_data() -> bool:
	var rules := (load(RULES_PATH) as GameRules).duplicate()
	check(rules.new_meal_rule() == {"comparator": Routine.Comparator.GE, "threshold": 0, "meal": Dragon.Meal.RICH},
		"a new meal rule is \"Fome 0 ou mais: rica\" (got %s)" % rules.new_meal_rule())
	rules.new_meal_rule_hunger = 40
	rules.new_meal_rule_meal = Dragon.Meal.NORMAL
	check(rules.new_meal_rule() == {"comparator": Routine.Comparator.GE, "threshold": 40, "meal": Dragon.Meal.NORMAL},
		"the threshold and the meal come from the rules data")
	check(Routine.meal_error([rules.new_meal_rule()] as Array[Dictionary], Dragon.Meal.NORMAL, 3) == "", "the new meal rule is valid")
	check(Routine.meal_error([{"comparator": Routine.Comparator.GE, "threshold": Dragon.MAX_HUNGER + 1, "meal": Dragon.Meal.RICH}]
		as Array[Dictionary], Dragon.Meal.NORMAL, 3) != "", "a threshold above the Fome range is refused")
	return true


func test_new_routine_rule_is_rest_with_fatigue_80() -> bool:
	var rules := load(RULES_PATH) as GameRules
	var rule := rules.new_routine_rule()
	check(rule == {"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 80, "action": Routine.REST},
		"a new rule is \"Fadiga 80 ou mais: descansar\" (got %s)" % rule)
	check(Routine.error([Routine.REST] as Array[int], [rule] as Array[Dictionary], 8, 3) == "", "the new rule is valid")
	rule["threshold"] = 50
	check(rules.new_routine_rule()["threshold"] == 80, "each call gives a new rule")
	return true


func actions_of(report: Dictionary) -> Array:
	return report["actions"].map(func(entry: Dictionary) -> int: return entry["action"])


func test_routine_rule_on_fatigue_decides_the_week() -> bool:
	var game := game_with_dragon(85)
	var dragon: Dragon = game.dragons[0]
	var rest_at_45: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 45, "action": Routine.REST}]
	game.set_routine(dragon.id, [GOLPE_TRAINING, TrainingRules.Training.FOGO], rest_at_45)
	dragon.fatigue = 31
	var seen: Array = []
	for i in 6:
		seen.append_array(actions_of(game.advance_week()))
	var fogo := TrainingRules.Training.FOGO
	# Fadiga at the start: 31, 38, 45 (rule), 26, 33, 40.
	check(seen == [GOLPE_TRAINING, fogo, Routine.REST, GOLPE_TRAINING, fogo, GOLPE_TRAINING],
		"a true rule decides the week and the list does not move (got %s)" % [seen])
	var tension_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": Routine.Comparator.GE, "threshold": 10, "action": fogo}]
	game.set_routine(dragon.id, [Routine.REST], tension_rule)
	dragon.tension = 10
	check(actions_of(game.advance_week()) == [fogo], "a rule can read the Tensão")
	return true


func test_routine_rule_comparators_at_the_limit() -> bool:
	var routine := Routine.new()
	routine.steps = [GOLPE_TRAINING] as Array[int]
	var fogo := TrainingRules.Training.FOGO
	# Expected rule result for the value N - 1, N and N + 1, with N = 50.
	var expected := {
		Routine.Comparator.LE: [true, true, false],
		Routine.Comparator.LT: [true, false, false],
		Routine.Comparator.EQ: [false, true, false],
		Routine.Comparator.GE: [false, true, true],
		Routine.Comparator.GT: [false, false, true],
	}
	for comparator: int in expected:
		routine.rules = [{"attribute": Routine.Attribute.TENSION, "comparator": comparator, "threshold": 50,
			"action": fogo}] as Array[Dictionary]
		var got: Array = [49, 50, 51].map(func(tension: int) -> bool: return routine.action_for(0, tension) == fogo)
		check(got == expected[comparator], "comparator %s at 49, 50, 51 (got %s)" % [
			Routine.COMPARATOR_TEXTS[comparator], got])
	return true


func test_routine_list_starts_again_only_when_the_list_changes() -> bool:
	var game := game_with_dragon(86)
	var dragon: Dragon = game.dragons[0]
	var mordida := TrainingRules.Training.MORDIDA
	var steps: Array[int] = [GOLPE_TRAINING, mordida, Routine.REST]
	game.set_routine(dragon.id, steps, [])
	game.advance_week()
	var new_rules: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 100, "action": Routine.REST}]
	game.set_routine(dragon.id, steps, new_rules)
	check(actions_of(game.advance_week()) == [mordida], "new rules alone keep the step of the list")
	game.set_routine(dragon.id, [GOLPE_TRAINING, mordida], new_rules)
	check(actions_of(game.advance_week()) == [GOLPE_TRAINING], "a new list starts again at step 1")
	return true


func test_filhote_always_rests_and_its_list_does_not_move() -> bool:
	var game := game_with_dragon(87)
	var dragon: Dragon = game.dragons[0]
	var mordida := TrainingRules.Training.MORDIDA
	var work_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 0, "action": Routine.WORK}]
	var steps: Array[int] = [GOLPE_TRAINING, mordida, Routine.REST]
	game.set_routine(dragon.id, steps, work_rule)
	dragon.age = 13
	check(game.week_plan(dragon.id)["action"] == Routine.REST, "the plan of a Filhote is rest, also with a rule that works")
	check(actions_of(game.advance_week()) == [Routine.REST], "a Filhote in week 13 of life rests, also with a rule that works")
	game.set_routine(dragon.id, steps, [])
	dragon.age = 13
	check(actions_of(game.advance_week()) == [Routine.REST], "a Filhote in week 13 of life rests")
	check(actions_of(game.advance_week()) == [Routine.REST], "a Filhote in week 14 of life rests")
	check(game.week_plan(dragon.id)["action"] == GOLPE_TRAINING, "the plan of the Jovem is step 1 of the list")
	check(actions_of(game.advance_week()) == [GOLPE_TRAINING], "the list did not move: in week 15 of life the Jovem does step 1")
	return true


func test_routine_template_copies_list_and_rules_and_starts_at_step_1() -> bool:
	var game := game_with_eggs(88, 2)
	hatch_first_egg(game)
	var source: Dragon = hatch_first_egg(game)
	var target: Dragon = game.dragons[0]
	# Past the Filhote, so the list of the target moves.
	target.age = 15
	var mordida := TrainingRules.Training.MORDIDA
	var steps: Array[int] = [GOLPE_TRAINING, mordida, Routine.REST]
	var fatigue_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 70, "action": Routine.REST}]
	game.set_routine(source.id, steps, fatigue_rule)
	check(game.save_template(source.id, "  Golpe e Mordida ") == "", "the player saves the routine of a dragon as a template")
	check(game.templates.size() == 1 and game.templates[0]["name"] == "Golpe e Mordida", "the template has the name")
	check(game.save_template(source.id, " ") != "", "a template with no name is refused")
	check(game.save_template(999, "X") != "", "a template of a dragon not in the ranch is refused")
	var target_steps: Array[int] = [Routine.REST, GOLPE_TRAINING]
	game.set_routine(target.id, target_steps, [])
	game.advance_week()
	check(target.routine.next_step == 1, "the target is in the middle of its list")
	check(game.apply_template(0, target.id) == "", "the player applies the template to another dragon")
	check(target.routine.steps == [GOLPE_TRAINING, mordida, Routine.REST] and target.routine.rules == fatigue_rule,
		"applying copies the list and the rules")
	check(target.routine.next_step == 0, "applying starts the list again at step 1")
	game.advance_week()
	game.set_routine(source.id, steps, fatigue_rule)
	source.routine.next_step = 2
	check(game.apply_template(0, source.id) == "" and source.routine.next_step == 0,
		"applying the same list also starts again at step 1")
	check(game.apply_template(1, target.id) != "", "an unknown template is refused")
	check(game.apply_template(0, 999) != "", "applying to a dragon not in the ranch is refused")
	return true


func test_routine_template_and_dragons_do_not_change_each_other() -> bool:
	var game := game_with_eggs(89, 2)
	hatch_first_egg(game)
	var source: Dragon = hatch_first_egg(game)
	var target: Dragon = game.dragons[0]
	var steps: Array[int] = [GOLPE_TRAINING, Routine.REST]
	var fatigue_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 70, "action": Routine.REST}]
	game.set_routine(source.id, steps, fatigue_rule)
	game.save_template(source.id, "Base")
	var tension_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": Routine.Comparator.GE, "threshold": 50, "action": Routine.REST}]
	game.set_routine(source.id, [Routine.REST], tension_rule)
	source.routine.rules[0]["threshold"] = 10
	check(game.templates[0]["steps"] == [GOLPE_TRAINING, Routine.REST] and game.templates[0]["rules"] == fatigue_rule,
		"editing the dragon after the save does not change the template")
	game.apply_template(0, target.id)
	game.templates[0]["steps"].append(GOLPE_TRAINING)
	game.templates[0]["rules"][0]["threshold"] = 20
	check(target.routine.steps == [GOLPE_TRAINING, Routine.REST] and target.routine.rules[0]["threshold"] == 70,
		"editing the template after the copy does not change the dragon")
	target.routine.rules[0]["threshold"] = 30
	check(game.templates[0]["rules"][0]["threshold"] == 20, "editing the dragon after the copy does not change the template")
	return true


func test_routine_templates_are_renamed_and_deleted_with_no_limit() -> bool:
	var game := game_with_dragon(90)
	var dragon: Dragon = game.dragons[0]
	for i in 20:
		game.save_template(dragon.id, "Modelo %d" % i)
	check(game.templates.size() == 20, "there is no limit of templates")
	check(game.rename_template(3, " Descanso ") == "" and game.templates[3]["name"] == "Descanso", "the player renames a template")
	check(game.rename_template(3, "") != "" and game.templates[3]["name"] == "Descanso", "an empty name is refused")
	check(game.rename_template(20, "X") != "", "renaming an unknown template is refused")
	check(game.delete_template(0) == "", "the player deletes a template")
	check(game.templates.size() == 19 and game.templates[0]["name"] == "Modelo 1", "the deleted template leaves the list")
	check(game.delete_template(19) != "" and game.delete_template(-1) != "", "deleting an unknown template is refused")
	return true


func test_save_keeps_the_routine_templates() -> bool:
	var game := game_with_dragon(91)
	var dragon: Dragon = game.dragons[0]
	var steps: Array[int] = [GOLPE_TRAINING, Routine.REST]
	var fatigue_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.LT, "threshold": 70, "action": Routine.REST}]
	game.set_routine(dragon.id, steps, fatigue_rule)
	game.save_template(dragon.id, "Golpe")
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with templates opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict(), "to_dict -> JSON -> from_dict gives the same templates")
	check(loaded.templates[0]["steps"] == steps and loaded.templates[0]["rules"] == fatigue_rule,
		"the loaded template has the list and the rules")
	var other: Dragon = loaded.dragons[0]
	other.routine.steps = [Routine.REST]
	check(loaded.apply_template(0, other.id) == "" and other.routine.steps == steps, "a loaded template applies")
	var bad := {
		"no templates": func(g: Dictionary) -> void: g.erase("templates"),
		"template with no name": func(g: Dictionary) -> void: g["templates"][0].erase("name"),
		"template with an empty list": func(g: Dictionary) -> void: g["templates"][0]["steps"] = [],
		"template with rules as text": func(g: Dictionary) -> void: g["templates"][0]["rules"] = "x",
	}
	for label: String in bad:
		var data: Dictionary = SaveFormat.make(game, {}).duplicate(true)
		bad[label].call(data["game"])
		check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "invalid save: %s" % label)
	return true


func test_template_keeps_the_meal_rules() -> bool:
	var game := game_with_dragon(95)
	game.money += 2000
	game.buy_egg(0)
	hatch_first_egg(game)
	var source: Dragon = game.dragons[0]
	var target: Dragon = game.dragons[1]
	var rich_at_30: Array[Dictionary] = [{"comparator": Routine.Comparator.GE, "threshold": 30, "meal": Dragon.Meal.RICH}]
	game.set_meal_routine(source.id, rich_at_30, Dragon.Meal.POOR)
	game.save_template(source.id, "Rica")
	game.set_meal_routine(source.id, [] as Array[Dictionary], Dragon.Meal.NORMAL)
	check(game.apply_template(0, target.id) == "", "the player applies the template")
	check(target.routine.meal_rules == rich_at_30 and target.routine.default_meal == Dragon.Meal.POOR,
		"the template copies the meal rules and the \"senão\"")
	target.routine.meal_rules[0]["threshold"] = 50
	check(game.templates[0]["meal_rules"] == rich_at_30, "the copy is not linked to the template")
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save opens (got %s)" % parsed["error"])
	if parsed["status"] != SaveFormat.Status.OK:
		return true
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict(), "to_dict -> JSON -> from_dict keeps the meal rules")
	check(loaded.templates[0]["meal_rules"] == rich_at_30 and loaded.templates[0]["default_meal"] == Dragon.Meal.POOR,
		"the loaded template has the meal rules and the \"senão\"")
	var bad := {
		"template with no meal rules": func(g: Dictionary) -> void: g["templates"][0].erase("meal_rules"),
	}
	for label: String in bad:
		var data: Dictionary = SaveFormat.make(game, {}).duplicate(true)
		bad[label].call(data["game"])
		check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "invalid save: %s" % label)
	return true


func test_version_3_routine_rules_migrate_to_at_least() -> bool:
	var game := game_with_dragon(92)
	var dragon: Dragon = game.dragons[0]
	var rule: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": Routine.Comparator.GE,
		"threshold": 60, "action": Routine.REST}]
	game.set_routine(dragon.id, [GOLPE_TRAINING] as Array[int], rule)
	game.save_template(dragon.id, "Tensão")
	var data: Dictionary = JSON.parse_string(JSON.stringify(SaveFormat.make(game, {})))
	data["save_version"] = 3
	data["game"]["dragons"][0]["routine"]["rules"][0].erase("comparator")
	data["game"]["templates"][0]["rules"][0].erase("comparator")
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 3 save with old rules opens (got %s)" % parsed["error"])
	if parsed["status"] != SaveFormat.Status.OK:
		return true
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.dragons[0].routine.rules == rule, "an old rule of a dragon becomes >= (got %s)" % [loaded.dragons[0].routine.rules])
	check(loaded.templates[0]["rules"] == rule, "an old rule of a template becomes >= (got %s)" % [loaded.templates[0]["rules"]])
	return true


func test_version_5_meal_becomes_the_else_of_the_routine() -> bool:
	var game := game_with_dragon(96)
	var dragon: Dragon = game.dragons[0]
	game.save_template(dragon.id, "Descanso")
	var data: Dictionary = JSON.parse_string(JSON.stringify(SaveFormat.make(game, {})))
	data["save_version"] = 5
	for routine: Dictionary in [data["game"]["dragons"][0]["routine"], data["game"]["templates"][0]]:
		routine.erase("meal_rules")
		routine.erase("default_meal")
	data["game"]["dragons"][0]["meal"] = Dragon.Meal.RICH
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 5 save opens (got %s)" % parsed["error"])
	if parsed["status"] != SaveFormat.Status.OK:
		return true
	check(not parsed["data"]["game"]["dragons"][0].has("meal"), "the dragon has no meal of its own")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	var routine := loaded.dragons[0].routine
	check(routine.default_meal == Dragon.Meal.RICH and routine.meal_rules.is_empty(),
		"the meal of the dragon becomes the \"senão\" of its routine, with no meal rules")
	check(loaded.templates[0]["default_meal"] == Dragon.Meal.NORMAL and loaded.templates[0]["meal_rules"].is_empty(),
		"a template gets \"senão: Refeição normal\" and no meal rules")
	return true


func test_invalid_routine_is_refused() -> bool:
	var game := game_with_dragon(87)
	var dragon: Dragon = game.dragons[0]
	var none: Array[Dictionary] = []
	var nine: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	var eight: Array[int] = [0, 1, 2, 3, 4, 5, 6, Routine.REST]
	var rule := {"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 50, "action": Routine.REST}
	var four_rules: Array[Dictionary] = [rule, rule, rule, rule]
	var three_rules: Array[Dictionary] = [rule, rule, rule]
	var motivation_rule: Array[Dictionary] = [{"attribute": 2, "comparator": Routine.Comparator.GE, "threshold": 50, "action": Routine.REST}]
	var high_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": Routine.Comparator.GE, "threshold": 101, "action": Routine.REST}]
	var unknown_comparator: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": 5, "threshold": 50, "action": Routine.REST}]
	var no_comparator: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "threshold": 50, "action": Routine.REST}]
	var empty: Array[int] = []
	var bad_step: Array[int] = [7]
	check(game.set_routine(dragon.id, eight, three_rules) == "", "8 steps (the 7 trainings and rest) and 3 rules are valid")
	for label: String in ["empty list", "9 steps", "4 rules", "rule on another attribute", "N above 100", "unknown training",
			"unknown comparator", "rule with no comparator"]:
		var result: String = {
			"empty list": func() -> String: return game.set_routine(dragon.id, empty, none),
			"9 steps": func() -> String: return game.set_routine(dragon.id, nine, none),
			"4 rules": func() -> String: return game.set_routine(dragon.id, eight, four_rules),
			"rule on another attribute": func() -> String: return game.set_routine(dragon.id, eight, motivation_rule),
			"N above 100": func() -> String: return game.set_routine(dragon.id, eight, high_rule),
			"unknown training": func() -> String: return game.set_routine(dragon.id, bad_step, none),
			"unknown comparator": func() -> String: return game.set_routine(dragon.id, eight, unknown_comparator),
			"rule with no comparator": func() -> String: return game.set_routine(dragon.id, eight, no_comparator),
		}[label].call()
		check(result != "", "invalid routine is refused: %s" % label)
	check(dragon.routine.steps == eight and dragon.routine.rules.size() == 3, "a refused routine changes nothing")
	check(game.set_routine(999, eight, none) != "", "a dragon not in the ranch is refused")
	return true


func test_meal_changes_the_hunger_every_week() -> bool:
	var game := game_with_example_dragon(88)
	game.money += 100000
	var dragon: Dragon = game.dragons[0]
	check(dragon.routine.default_meal == Dragon.Meal.NORMAL and dragon.routine.meal_rules.is_empty(),
		"a new dragon has \"senão: Refeição normal\" and no meal rules")
	check(game.set_meal_routine(dragon.id, [], Dragon.Meal.RICH) == "", "the meal changes with no week")
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	var first := game.advance_week()
	check(first["actions"][0]["gains"][TrainingRules.Stat.GOLPE] == 28, "the gain uses the Fome of the start of the week")
	var seen: Array = [dragon.hunger]
	for i in 3:
		game.advance_week()
		seen.append(dragon.hunger)
	check(seen == [-6, -12, -18, -24], "rica with 1 training a week: Fome 5 − 16 + 5 = −6 a week (got %s)" % [seen])
	game.set_meal_routine(dragon.id, [], Dragon.Meal.POOR)
	for i in 5:
		game.advance_week()
	check(dragon.hunger == -4, "pobre with 1 training a week: Fome 5 − 6 + 5 = +4 a week (got %d)" % dragon.hunger)
	check(game.set_meal_routine(dragon.id, [], 3) != "" and game.set_meal_routine(999, [], Dragon.Meal.POOR) != "",
		"an unknown meal or dragon is refused")
	return true


func test_meal_costs_money_every_week() -> bool:
	var game := game_with_dragon(89)
	var dragon: Dragon = game.dragons[0]
	var costs := game.rules.state_rules.meal_costs
	check(costs == [2, 5, 10], "pobre 2, normal 5, rica 10")
	for meal: int in [Dragon.Meal.POOR, Dragon.Meal.NORMAL, Dragon.Meal.RICH]:
		game.set_meal_routine(dragon.id, [], meal)
		var money := game.money
		var report := game.advance_week()
		check(game.money == money - costs[meal] - report["admin_fee"] and report["meal_falls"].is_empty(),
			"meal %d costs %d a week" % [meal, costs[meal]])
	return true


func test_unpaid_meal_means_no_meal_for_the_week() -> bool:
	var game := game_with_dragon(90)
	game.money += 2000
	game.buy_egg(0)
	hatch_first_egg(game)
	var first: Dragon = game.dragons[0]
	var second: Dragon = game.dragons[1]
	var costs := game.rules.state_rules.meal_costs
	game.set_meal_routine(first.id, [], Dragon.Meal.RICH)
	game.set_meal_routine(second.id, [], Dragon.Meal.RICH)
	game.money = costs[Dragon.Meal.RICH] + costs[Dragon.Meal.POOR]
	var hunger := first.hunger
	var report := game.advance_week()
	check(game.money + report["admin_fee"] == costs[Dragon.Meal.POOR],
		"the first dragon pays rica; the second has no meal and pays nothing")
	check(report["meal_falls"] == [second.id], "the report tells which dragon had no meal")
	check(first.hunger == hunger - 11 and second.hunger == 5,
		"the meal of the week changes the Fome; no meal changes nothing (got %d, %d)" % [first.hunger, second.hunger])
	game.money = 0
	report = game.advance_week()
	check(game.money == 0 and first.hunger == hunger - 11 + 5 and second.hunger == 10,
		"with no money, no dragon has a meal and the money never goes below 0")
	check(first.routine.default_meal == Dragon.Meal.RICH and second.routine.default_meal == Dragon.Meal.RICH,
		"no meal is only for the week: the routine does not change")
	check(report["meal_falls"] == [first.id, second.id], "the report tells every dragon with no meal")
	return true


func test_first_true_meal_rule_chooses_the_meal() -> bool:
	var routine := Routine.new()
	check(routine.meal_rules.is_empty() and routine.default_meal == Dragon.Meal.NORMAL,
		"a new routine has no meal rules and \"senão: Refeição normal\"")
	check(routine.meal_for(50) == Dragon.Meal.NORMAL, "with no rules, the \"senão\" decides")
	routine.meal_rules = [
		{"comparator": Routine.Comparator.LE, "threshold": -25, "meal": Dragon.Meal.POOR},
		{"comparator": Routine.Comparator.GE, "threshold": 30, "meal": Dragon.Meal.RICH},
		{"comparator": Routine.Comparator.GT, "threshold": -100, "meal": Dragon.Meal.NORMAL},
	]
	routine.default_meal = Dragon.Meal.RICH
	check(routine.meal_for(-25) == Dragon.Meal.POOR, "Fome −25 <= −25: pobre")
	check(routine.meal_for(30) == Dragon.Meal.RICH, "Fome 30 >= 30: rica")
	check(routine.meal_for(0) == Dragon.Meal.NORMAL, "Fome 0: only the third rule is true")
	check(routine.meal_for(-100) == Dragon.Meal.POOR, "Fome −100: the first true rule decides, in order")
	routine.meal_rules.remove_at(2)
	check(routine.meal_for(0) == Dragon.Meal.RICH, "with no true rule, the \"senão\" decides")
	return true


func test_invalid_meal_routine_is_refused() -> bool:
	var game := game_with_dragon(94)
	var dragon: Dragon = game.dragons[0]
	var low := {"comparator": Routine.Comparator.LE, "threshold": -100, "meal": Dragon.Meal.POOR}
	var high := {"comparator": Routine.Comparator.GE, "threshold": 100, "meal": Dragon.Meal.RICH}
	var three: Array[Dictionary] = [low, high, low]
	check(game.set_meal_routine(dragon.id, three, Dragon.Meal.POOR) == "", "3 meal rules, N from −100 to 100, are valid")
	check(dragon.routine.meal_rules == three and dragon.routine.default_meal == Dragon.Meal.POOR,
		"the routine has the new meal rules and \"senão\"")
	var four: Array[Dictionary] = [low, high, low, high]
	var below: Array[Dictionary] = [{"comparator": Routine.Comparator.LE, "threshold": -101, "meal": Dragon.Meal.POOR}]
	var above: Array[Dictionary] = [{"comparator": Routine.Comparator.GE, "threshold": 101, "meal": Dragon.Meal.POOR}]
	var no_comparator: Array[Dictionary] = [{"threshold": 0, "meal": Dragon.Meal.POOR}]
	var unknown_meal: Array[Dictionary] = [{"comparator": Routine.Comparator.GE, "threshold": 0, "meal": 3}]
	var none: Array[Dictionary] = []
	var refused := {
		"4 rules": func() -> String: return game.set_meal_routine(dragon.id, four, Dragon.Meal.NORMAL),
		"N below −100": func() -> String: return game.set_meal_routine(dragon.id, below, Dragon.Meal.NORMAL),
		"N above 100": func() -> String: return game.set_meal_routine(dragon.id, above, Dragon.Meal.NORMAL),
		"rule with no comparator": func() -> String: return game.set_meal_routine(dragon.id, no_comparator, Dragon.Meal.NORMAL),
		"rule with an unknown meal": func() -> String: return game.set_meal_routine(dragon.id, unknown_meal, Dragon.Meal.NORMAL),
		"unknown \"senão\"": func() -> String: return game.set_meal_routine(dragon.id, none, 3),
		"dragon not in the ranch": func() -> String: return game.set_meal_routine(999, none, Dragon.Meal.NORMAL),
	}
	for label: String in refused:
		check(refused[label].call() != "", "refused: %s" % label)
	check(dragon.routine.meal_rules == three and dragon.routine.default_meal == Dragon.Meal.POOR,
		"a refusal does not change the routine")
	return true


func test_admin_fee_is_charged_in_the_first_week_of_each_month() -> bool:
	var game := new_game(92)
	check(game.rules.admin_fee == 25, "the gasto administrativo is 25")
	var charged: Array[int] = []
	for i in 53:
		var money := game.money
		var report := game.advance_week()
		check(game.money == money - report["admin_fee"], "the money goes down by the fee of the report")
		if report["admin_fee"] > 0:
			check(report["admin_fee"] == 25, "the fee is 25 in week %d" % report["week"])
			charged.append(report["week"])
	check(charged == [1, 5, 9, 13, 17, 21, 25, 29, 33, 37, 41, 45, 49, 53],
		"weeks of the year 1, 5, 9, …, 49, and week 1 of year 2 (got %s)" % [charged])
	return true


func test_admin_fee_comes_after_the_meals_and_never_makes_debt() -> bool:
	var game := game_with_dragon(93)
	var dragon: Dragon = game.dragons[0]
	check(game.week == 5, "the dragon hatches before week 5, the first week of month 2")
	game.set_meal_routine(dragon.id, [], Dragon.Meal.RICH)
	game.money = 15
	var report := game.advance_week()
	check(report["meal_falls"].is_empty(), "the meal is paid first: rica, 10")
	check(report["admin_fee"] == 5 and game.money == 0, "the fee takes the 5 left, not 25, and the money stays 0")
	advance_to(game, 9)
	game.money = 0
	report = game.advance_week()
	check(report["admin_fee"] == 0 and game.money == 0, "with no money the fee is 0 and the money never goes below 0")
	var totals := game_with_dragon(93)
	totals.money = 1000
	# The Jovem of game_with_dragon: the click stops at the Jovem adulto, in week 51 of life.
	var total := totals.advance_until_alert()
	check(total["week"] == 5 and total["last_week"] == 40 and total["admin_fee"] == 9 * 25,
		"advancing weeks 5 to 40 adds 9 fees: weeks 5, 9, …, 37 (got %d in weeks %d to %d)"
		% [total["admin_fee"], total["week"], total["last_week"]])
	return true


func test_alerts_fatigue_80_and_tension_70_only_in_the_week_they_get_there() -> bool:
	var game := game_with_dragon(91)
	game.money += 100000
	var dragon: Dragon = game.dragons[0]
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	dragon.fatigue = 70
	var report := game.advance_until_alert()
	check(report["weeks"] == 2 and dragon.fatigue == 84 and alert_kinds(report) == ["fatigue"],
		"the click stops in the week the Fadiga gets to 80 (got %s)" % [alert_kinds(report)])
	check(report["alerts"][0]["text"].contains("Fadiga 84"), "the alert tells the Fadiga")
	dragon.tension = 66
	report = game.advance_until_alert()
	check(report["weeks"] == 2 and dragon.tension == 70 and alert_kinds(report) == ["tension"],
		"with Fadiga at 100 and no new Fadiga alert, the click stops when the Tensão gets to 70 (got %s)" % [alert_kinds(report)])
	check(report["alerts"][0]["text"].contains("Tensão 70"), "the alert tells the Tensão")
	report = game.advance_until_alert()
	check(not alert_kinds(report).has("fatigue") and not alert_kinds(report).has("tension") and report["weeks"] > 1,
		"a value that stays above the limit gives no new alert")
	for text: String in report["alerts"].map(func(alert: Dictionary) -> String: return alert["text"]) \
			+ game.pending().map(func(item: Dictionary) -> String: return item["text"]):
		check(not text.to_lower().contains("estresse"), "no text says Estresse")
	return true


func test_pending_routine_items() -> bool:
	var game := game_with_dragon(92)
	var dragon: Dragon = game.dragons[0]
	var items := pending_with(game, "Rotina")
	check(items.size() == 1 and items[0]["screen"] == "sheet" and items[0]["dragon"] == dragon.id
		and items[0]["text"].contains("só descansa"), "a dragon that only rests has a pending item")
	game.set_routine(dragon.id, [GOLPE_TRAINING, Routine.REST], [])
	check(pending_with(game, "Rotina").is_empty(), "a routine with a training has no pending item")
	dragon.fatigue = 80
	items = pending_with(game, "Rotina")
	check(items.size() == 1 and items[0]["text"].contains("Fadiga 80") and items[0]["dragon"] == dragon.id,
		"Fadiga 80 with no rule on the Fadiga is a pending item")
	var tension_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": Routine.Comparator.GE, "threshold": 50, "action": Routine.REST}]
	game.set_routine(dragon.id, [GOLPE_TRAINING], tension_rule)
	check(pending_with(game, "Rotina").size() == 1, "a rule on the Tensão does not remove it")
	var fatigue_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 90, "action": Routine.REST}]
	game.set_routine(dragon.id, [GOLPE_TRAINING], fatigue_rule)
	check(pending_with(game, "Rotina").is_empty(), "a rule on the Fadiga removes it")
	return true


func test_state_attributes_meal_encounters_and_routine_survive_the_save() -> bool:
	var game := game_with_dragon(93)
	var dragon: Dragon = game.dragons[0]
	var steps: Array[int] = [GOLPE_TRAINING, Routine.REST, Routine.REST]
	var fatigue_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 70, "action": Routine.REST}]
	game.set_routine(dragon.id, steps, fatigue_rule)
	game.set_meal_routine(dragon.id, [], Dragon.Meal.RICH)
	dragon.motivation = -18
	dragon.record_encounter(41, FightRules.X_WINS)
	dragon.record_encounter(41, FightRules.Y_WINS)
	dragon.record_encounter(42, FightRules.DRAW)
	var report := game.advance_week()
	var json := JSON.stringify(SaveFormat.make(game, report))
	var parsed := SaveFormat.parse(json)
	check(parsed["status"] == SaveFormat.Status.OK, "the save with state attributes and the week report opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict(), "to_dict -> JSON -> from_dict gives the same state")
	var copy := loaded.dragon_of(dragon.id)
	check(copy.fatigue == 7 and copy.tension == 2 and copy.motivation == -14 and copy.hunger == -6
		and copy.routine.default_meal == Dragon.Meal.RICH, "the 4 attributes and the meal survive the save")
	check(copy.encounter_with(41) == {"won": true, "last": FightRules.Y_WINS}
		and copy.encounter_with(42) == {"won": false, "last": FightRules.DRAW}, "the history of encounters survives the save")
	for i in 5:
		game.advance_week()
		loaded.advance_week()
	check(loaded.to_dict() == game.to_dict(), "the weeks after loading give the same result")
	var bad := {
		"dragon with no Fadiga": func(d: Dictionary) -> void: d.erase("fatigue"),
		"dragon with Tensão as text": func(d: Dictionary) -> void: d["tension"] = "alta",
		"dragon with no \"senão\"": func(d: Dictionary) -> void: d["routine"].erase("default_meal"),
		"dragon with an unknown \"senão\"": func(d: Dictionary) -> void: d["routine"]["default_meal"] = 5,
		"dragon with meal rules as text": func(d: Dictionary) -> void: d["routine"]["meal_rules"] = "x",
		"dragon with no encounters": func(d: Dictionary) -> void: d.erase("encounters"),
		"encounter with no opponent": func(d: Dictionary) -> void: d["encounters"][0].erase("opponent"),
		"encounter with a win as a number": func(d: Dictionary) -> void: d["encounters"][0]["won"] = 1,
	}
	for label: String in bad:
		var data: Dictionary = SaveFormat.make(game, {}).duplicate(true)
		bad[label].call(data["game"]["dragons"][0])
		check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "invalid save: %s" % label)
	var broken := report.duplicate(true)
	broken["actions"] = "nada"
	check(SaveFormat.parse(JSON.stringify(SaveFormat.make(game, broken)))["status"] == SaveFormat.Status.INVALID,
		"invalid save: report with actions as text")
	return true


# --- Training gain (vault/llm/Treino semanal.md) ---

const TRAINING_RULES_PATH := "res://data/training_rules.tres"


func training_rules() -> TrainingRules:
	return load(TRAINING_RULES_PATH) as TrainingRules


func test_training_gain_note_example() -> bool:
	var rules := training_rules()
	var points: Array[int] = [100, 10, 10, 50, 10, 20]
	var bonus: Array[float] = [1.3, 1.0, 1.0, 1.0, 1.0, 1.1]
	var gains := rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 28, "Golpe 100 pts, bonus 130% gains 28")
	check(gains[TrainingRules.Stat.VELOCIDADE] == 18, "Velocidade 50 pts, bonus 100% gains 18")
	check(gains[TrainingRules.Stat.INTELIGENCIA] == 13, "Inteligência 20 pts, bonus 110% gains 13 (rounded down)")
	check(gains[TrainingRules.Stat.MORDIDA] == 0, "Golpe training gives nothing to Mordida")
	return true


func test_training_gain_survives_float_error_on_an_exact_value() -> bool:
	var rules := training_rules()
	var points: Array[int] = [8, 10, 10, 10, 10, 10]
	var bonus: Array[float] = [1.16, 1.0, 1.0, 1.0, 1.0, 1.0]
	# 100 × 1.16 / ∛8 = 58 exactly, but the float math gives 57.99999999999999.
	var gains := rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 58, "Golpe 8 pts, bonus 116%% gains 58 (got %d)" % gains[0])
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
		for gain in rules.gains(training, points, bonus, worst, 1.0):
			check(gain >= 0, "training %d gives no negative gain" % training)
	return true


func test_training_gain_has_no_cap() -> bool:
	var rules := training_rules()
	var points: Array[int] = [995, 10, 10, 10, 10, 10]
	var bonus: Array[float] = [1.7, 1.0, 1.0, 1.0, 1.0, 1.0]
	# 100 × 1.7 / ∛995 = 17.06
	var gains := rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 17, "995 pts gains 17: the stat goes above 999 (got %d)" % gains[0])
	points[TrainingRules.Stat.GOLPE] = 1500
	gains = rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0, 1.0)
	check(gains[TrainingRules.Stat.GOLPE] == 14, "1500 pts still gains 14 (got %d)" % gains[0])
	return true


func test_training_gain_can_be_zero() -> bool:
	var rules := training_rules()
	var points: Array[int] = [100, 10, 10, 10, 10, 1000]
	var bonus: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
	# Golpe training: Inteligência 1000 with Modificador 33.3% gets 100 × 0.333 / 10 = 3.33, × 0.25 = 0.83.
	var gains := rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0, 0.25)
	check(gains[TrainingRules.Stat.INTELIGENCIA] == 0, "a small Modificador with a low age factor gains 0")
	check(gains[TrainingRules.Stat.GOLPE] == 5, "the age factor multiplies the gain: 21.54 × 0.25 rounds down to 5")
	gains = rules.gains(TrainingRules.Training.GOLPE, points, bonus, 1.0, 0.0)
	check(gains == [0, 0, 0, 0, 0, 0], "age factor 0 gains nothing")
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


# --- Breeding in the ranch, through the game (vault/llm/Procriação.md) ---

## A game with a male and a female of 60 weeks, and no egg. Returns [game, father, mother].
func game_with_pair(game_seed: int) -> Array:
	var game := game_with_eggs(game_seed, 2)
	hatch_first_egg(game)
	hatch_first_egg(game)
	var father: Dragon = game.dragons[0]
	var mother: Dragon = game.dragons[1]
	father.sex = Dragon.Sex.MALE
	mother.sex = Dragon.Sex.FEMALE
	father.age = 60
	mother.age = 60
	return [game, father, mother]


func test_breeding_pair_needs_a_living_male_and_female_of_51_weeks() -> bool:
	var pair := game_with_pair(31)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	check(game.breeding_block(father.id, mother.id) == "", "a male and a female of 60 weeks can breed")
	check(game.breeding_block(mother.id, father.id) != "", "the first dragon must be the male")
	mother.sex = Dragon.Sex.MALE
	check(game.breeding_block(father.id, mother.id) != "", "2 males cannot breed")
	mother.sex = Dragon.Sex.FEMALE
	father.age = 50
	check(game.breeding_block(father.id, mother.id) != "", "a father of 50 weeks cannot breed")
	father.age = 51
	mother.age = 50
	check(game.breeding_block(father.id, mother.id) != "", "a mother of 50 weeks cannot breed")
	mother.age = 51
	check(game.breeding_block(father.id, mother.id) == "", "a pair of 51 weeks can breed")
	father.age = 299
	check(game.breeding_block(father.id, mother.id) == "", "the father has no last week")
	check(game.breeding_block(999, mother.id) != "", "a dragon not in the ranch cannot breed")
	return true


func test_conception_gives_an_egg_in_the_9th_week() -> bool:
	var pair := game_with_pair(32)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	var conception_week := game.week
	check(game.conceive(father.id, mother.id) == "", "the pair conceives in this week")
	check(game.conception_of(father.id) == [father.id, mother.id] and game.conception_of(mother.id) == [father.id, mother.id],
		"the conception is marked on the 2 parents")
	for i in 8:
		var report := game.advance_week()
		check(report["ranch_eggs"].is_empty() and game.eggs.is_empty(), "no egg in week %d of the gestation" % (i + 1))
	check(mother.gestation_week == 9, "the mother is in week 9 of the gestation")
	var report := game.advance_week()
	check(game.week == conception_week + 9, "9 weeks passed")
	check(game.eggs.size() == 1 and report["ranch_eggs"] == [game.eggs[0].id], "the egg is stored in week 9")
	var egg: Egg = game.eggs[0]
	check(egg.origin == "ranch" and egg.genome != null, "the egg comes from the ranch and has its genome")
	check(egg.father.to_text() == father.genome.to_text() and egg.mother.to_text() == mother.genome.to_text(),
		"the egg has the genomes of the 2 parents")
	check(mother.gestation_week == 0, "the gestation ends with the egg")
	return true


func test_mother_waits_3_weeks_after_the_egg_and_father_does_not_wait() -> bool:
	var pair := game_with_pair(33)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	game.conceive(father.id, mother.id)
	game.advance_week()
	check(game.breeding_block(father.id, mother.id) != "", "a pregnant mother cannot conceive")
	for i in 8:
		game.advance_week()
	check(game.eggs.size() == 1, "the egg is stored")
	for i in 3:
		check(game.breeding_block(father.id, mother.id) != "", "the mother waits in week %d after the egg" % (i + 1))
		game.advance_week()
	check(game.breeding_block(father.id, mother.id) == "", "the mother can conceive in the 4th week after the egg")
	return true


func test_1_conception_per_dragon_per_week() -> bool:
	var pair := game_with_pair(34)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	game.money += 10000
	game.buy_egg(0)
	var second_mother := hatch_first_egg(game)
	second_mother.sex = Dragon.Sex.FEMALE
	second_mother.age = 60
	check(game.conceive(father.id, mother.id) == "", "the first conception is marked")
	check(game.conceive(father.id, mother.id) != "", "the same pair cannot conceive 2 times in a week")
	check(game.conceive(father.id, second_mother.id) != "", "a father with a conception cannot conceive again in the week")
	game.advance_week()
	check(game.conception_of(father.id).is_empty(), "the mark ends when the week passes")
	check(game.conceive(father.id, second_mother.id) == "", "the father conceives again in the next week")
	return true


func test_mother_last_conception_is_in_week_291_of_life() -> bool:
	var pair := game_with_pair(35)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	# The week the player passes is week age + 1 of life.
	mother.age = 291
	check(game.breeding_block(father.id, mother.id) != "", "a mother cannot conceive in week 292 of life")
	mother.age = 290
	check(game.conceive(father.id, mother.id) == "", "a mother conceives in week 291 of life")
	for i in 9:
		game.advance_week()
	check(game.eggs.size() == 1 and mother.age == 299 and game.dragon_of(mother.id) != null,
		"the egg comes in week 299 of life, before the death of the mother")
	return true


func test_conception_fixes_the_egg_and_the_father_can_leave() -> bool:
	var a: Array = game_with_pair(36)
	var b: Array = game_with_pair(36)
	for pair: Array in [a, b]:
		pair[0].conceive(pair[1].id, pair[2].id)
		pair[0].advance_week()
	# In game a the father is sold, in game b he dies.
	check(a[0].sell_dragon(a[1].id) == "", "the father can be sold during the gestation")
	b[1].age = 299
	for pair: Array in [a, b]:
		for i in 8:
			pair[0].advance_week()
	check(b[0].dragon_of(b[1].id) == null, "the father of game b died")
	check(a[0].eggs.size() == 1 and b[0].eggs.size() == 1, "the egg comes after the sale or the death of the father")
	check(a[0].eggs[0].to_dict() == b[0].eggs[0].to_dict(), "the egg is the same egg in the 2 games")
	check(a[0].eggs[0].father.to_text() == b[1].genome.to_text(), "the egg keeps the genome of the father")
	return true


func test_sale_of_a_pregnant_mother_loses_the_egg() -> bool:
	var pair := game_with_pair(37)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	check(game.sale_warning(mother.id) == "", "no warning for a mother with no gestation")
	game.conceive(father.id, mother.id)
	game.advance_week()
	check(game.sale_warning(father.id) == "", "no warning for the father")
	check(game.sale_warning(mother.id) != "", "a warning for a pregnant mother")
	check(game.sell_dragon(mother.id) == "", "the pregnant mother can be sold")
	for i in 10:
		game.advance_week()
	check(game.eggs.is_empty(), "the egg is lost")
	return true


func test_sale_of_a_parent_removes_the_mark() -> bool:
	var pair := game_with_pair(38)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	game.conceive(father.id, mother.id)
	game.sell_dragon(father.id)
	check(game.conception_of(mother.id).is_empty(), "the sale of the father removes the mark of the mother")
	game.advance_week()
	check(mother.gestation_week == 0, "the mother is not pregnant")
	return true


func save_and_load(game: Game) -> Game:
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save opens")
	return Game.from_dict(parsed["data"]["game"], load_rules())


func test_save_keeps_conceptions_gestation_and_recovery() -> bool:
	var pair := game_with_pair(39)
	var game: Game = pair[0]
	game.conceive(pair[1].id, pair[2].id)
	# Saves with the mark, in the gestation (week 1 and 5) and in the recovery.
	for weeks: int in [1, 4, 4, 1]:
		var loaded := save_and_load(game)
		check(loaded.to_dict() == game.to_dict(), "to_dict -> JSON -> from_dict gives the same state in week %d" % game.week)
		for i in weeks:
			game.advance_week()
			loaded.advance_week()
		check(loaded.to_dict() == game.to_dict(), "the weeks after loading give the same result in week %d" % game.week)
	var mother := game.dragon_of(pair[2].id)
	check(game.eggs.size() == 1 and mother.recovery_weeks == 2, "the last save was in the recovery")
	return true


func ready_pair_items(game: Game) -> Array[Dictionary]:
	return game.pending().filter(func(item: Dictionary) -> bool: return item["screen"] == "breeding")


func test_pending_ready_pair() -> bool:
	var pair := game_with_pair(40)
	var game: Game = pair[0]
	pair[2].age = 50
	check(ready_pair_items(game).is_empty(), "no ready pair with a mother of 50 weeks")
	pair[2].age = 51
	var items := ready_pair_items(game)
	check(items.size() == 1 and items[0]["text"] == "Par pronto para procriar" and items[0]["button"] == "Procriação",
		"a ready pair is a pending item that opens the breeding screen")
	game.conceive(pair[1].id, pair[2].id)
	check(ready_pair_items(game).is_empty(), "no ready pair after the conception is marked")
	return true


func test_ranch_egg_is_an_alert() -> bool:
	var pair := game_with_pair(41)
	var game: Game = pair[0]
	game.conceive(pair[1].id, pair[2].id)
	var report := game.advance_until_alert()
	check(report["stop"] == "alert" and report["weeks"] == 9, "advance until an alert stops at the egg")
	check(report["alerts"].any(func(alert: Dictionary) -> bool: return alert["kind"] == "ranch_egg"),
		"the alert tells of the egg of the ranch")
	check(Game.report_error(report) == "", "the Week screen can show the report")
	return true


# --- Game: Encantamento in the incubation (vault/llm/Encantamento.md) ---

func test_cast_word_at_incubation_start() -> bool:
	var game := game_with_eggs(42, 1)
	var egg: Egg = game.eggs[0]
	var genes_before := _genes_of(egg.genome)
	var money := game.money
	check(game.start_incubation(egg.id, "maçãs") == "", "the incubation starts with a word")
	check(game.money == money - game.rules.enchantment_cast_price, "the cast costs its price")
	check(game.notebook.keys() == ["MACAS"], "the normalized word goes in the notebook")
	var base: String = game.notebook["MACAS"]["base"]
	check(base == egg.enchantment_base, "the incubation keeps the base of the word")
	check(game.notebook["MACAS"]["uses"] == 1, "the cast counts as 1 use")
	var new_genes := _genes_of(egg.genome).filter(func(gene: String) -> bool: return not gene in genes_before)
	check(new_genes.size() == 1 and new_genes[0][0] == base[0], "the word puts 1 gene of the grade of the base in the egg")
	return true


func test_cast_refused_without_money_or_with_invalid_word() -> bool:
	var game := game_with_eggs(42, 1)
	var egg: Egg = game.eggs[0]
	var genome_text := egg.genome.to_text()
	game.money = game.rules.enchantment_cast_price - 1
	var refusal := game.start_incubation(egg.id, "MACAS")
	check(refusal.contains("Dinheiro insuficiente"), "without money, the cast is refused with a reason")
	for word: String in ["casa", "MAC4S", "ma as", "macas!", "macasx"]:
		game.money = 10000
		refusal = game.start_incubation(egg.id, word)
		check(refusal.contains("5 letras"), "the invalid word '%s' is refused with a clear reason" % word)
		check(game.money == 10000, "a refused word costs nothing: %s" % word)
	check(game.eggs == [egg] and game.incubations.is_empty(), "a refused cast does not start the incubation")
	check(game.notebook.is_empty() and egg.genome.to_text() == genome_text, "a refused cast changes nothing")
	return true


func test_incubation_without_word_costs_nothing() -> bool:
	var game := game_with_eggs(42, 1)
	var egg: Egg = game.eggs[0]
	var genome_text := egg.genome.to_text()
	var money := game.money
	check(game.start_incubation(egg.id) == "", "the word is optional")
	check(game.money == money and game.notebook.is_empty(), "no word, no cost and no notebook entry")
	check(egg.genome.to_text() == genome_text and egg.enchantment_base == "", "no word, no gene")
	check(game.start_incubation(egg.id, "MACAS") != "", "after the start, there is no way to cast a word")
	check(game.money == money and egg.genome.to_text() == genome_text, "a late cast changes nothing")
	return true


func test_study_word_shows_base_and_does_not_count_as_use() -> bool:
	var game := new_game(42)
	var money := game.money
	check(game.rules.enchantment_study_price == 100, "the study costs 100 (provisional)")
	check(game.study_word("Filha") == "", "a word can be studied with no egg")
	check(game.money == money - 100, "the study costs its price")
	check(game.notebook.has("FILHA") and game.notebook["FILHA"]["uses"] == 0, "a studied word is in the notebook with 0 uses")
	check(game.rules.enchantment_rules.bases.has(game.notebook["FILHA"]["base"]), "the study shows the base")
	check(game.study_word("filha") != "" and game.money == money - 100, "a word already in the notebook is not studied again")
	check(game.study_word("fil") != "" and game.money == money - 100, "an invalid word is refused at no cost")
	game.money = 99
	check(game.study_word("GATOS") != "" and not game.notebook.has("GATOS"), "without money, the study is refused")
	game.money = 10000
	game.buy_egg(0)
	check(game.start_incubation(game.eggs[0].id, "FILHA") == "", "a studied word can be cast")
	check(game.notebook["FILHA"]["uses"] == 1, "the cast after the study is the first use")
	return true


func test_same_word_same_base_in_a_save_and_other_base_in_other_save() -> bool:
	var game := game_with_eggs(42, 1)
	game.money += 1000
	game.study_word("PEDRA")
	check(game.start_incubation(game.eggs[0].id, "pedra") == "", "cast the studied word")
	check(game.incubations[0].enchantment_base == game.notebook["PEDRA"]["base"], "the cast gives the base of the study")
	var bases := {}
	for game_seed in 20:
		var other := new_game(game_seed)
		other.study_word("PEDRA")
		bases[other.notebook["PEDRA"]["base"]] = true
	check(bases.size() > 1, "other saves give other bases to the same word")
	return true


func test_word_has_no_use_limit() -> bool:
	var game := game_with_eggs(42, 3)
	game.money += 1000
	for egg: Egg in game.eggs.duplicate():
		check(game.start_incubation(egg.id, "PEDRA") == "", "the same word is cast on egg %d" % egg.id)
	check(game.notebook["PEDRA"]["uses"] == 3, "each cast counts as 1 use")
	check(game.notebook.size() == 1, "the notebook has the word once")
	return true


func test_enchanted_gene_shows_at_hatch_and_letter_comes_from_the_egg() -> bool:
	var game := game_with_eggs(42, 1)
	var plain := game_with_eggs(42, 1)
	game.start_incubation(game.eggs[0].id, "PEDRA")
	var egg_id: int = plain.eggs[0].id
	plain.start_incubation(egg_id)
	for i in 4:
		game.advance_week()
		plain.advance_week()
	var new_genes := _genes_of(game.dragon_of(egg_id).genome).filter(
		func(gene: String) -> bool: return not gene in _genes_of(plain.dragon_of(egg_id).genome))
	check(new_genes.size() == 1, "the dragon is born with the gene of the word")
	check(new_genes[0][0] == game.notebook["PEDRA"]["base"][0], "the gene has the grade of the base")
	# The letter comes from the seed of the egg: the same egg in another week gives the same gene.
	var later := game_with_eggs(42, 1)
	for i in 3:
		later.advance_week()
	later.money += 1000
	later.start_incubation(later.eggs[0].id, "PEDRA")
	check(later.incubations[0].genome.to_text() == game.dragon_of(egg_id).genome.to_text(),
		"the same egg and word give the same gene in another week")
	return true


func test_save_keeps_notebook_and_enchantment_but_not_the_key() -> bool:
	var game := game_with_eggs(42, 1)
	game.money += 1000
	game.study_word("GATOS")
	game.start_incubation(game.eggs[0].id, "PEDRA")
	var json := JSON.stringify(SaveFormat.make(game, {}))
	var parsed := SaveFormat.parse(json)
	check(parsed["status"] == SaveFormat.Status.OK, "the save with notebook and enchantment opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict(), "to_dict -> JSON -> from_dict gives the same state")
	check(loaded.notebook == game.notebook, "the notebook survives the save")
	check(loaded.incubations[0].enchantment_base == game.incubations[0].enchantment_base
		and loaded.incubations[0].enchantment_word == "PEDRA", "the Encantamento of the incubation survives the save")
	check(not json.contains(str(EnchantmentRules.key(42))), "the key does not go in the save")
	loaded.money += 1000
	loaded.study_word("RATOS")
	game.study_word("RATOS")
	check(loaded.notebook["RATOS"] == game.notebook["RATOS"], "after the load, a word gives the same base")
	return true


func _genes_of(genome: Genome) -> Array[String]:
	var text := genome.to_text()
	var genes: Array[String] = []
	for i in range(0, text.length(), 2):
		genes.append(text.substr(i, 2))
	return genes


# --- Tournament in the game (vault/llm/Batalha.md, Torneio) ---

## Plays weeks until the week before edition_week.
func advance_to(game: Game, edition_week: int) -> void:
	while game.week < edition_week:
		game.advance_week()


func test_conception_is_the_action_of_the_week_of_the_2_parents() -> bool:
	var a: Array = game_with_pair(42)
	var b: Array = game_with_pair(42)
	for pair: Array in [a, b]:
		for parent: Dragon in [pair[1], pair[2]]:
			pair[0].set_routine(parent.id, [TrainingRules.Training.GOLPE, TrainingRules.Training.FOGO] as Array[int], [] as Array[Dictionary])
			parent.fatigue = 20
	var father: Dragon = a[1]
	var stats := father.stats.duplicate()
	a[0].conceive(father.id, a[2].id)
	var report: Dictionary = a[0].advance_week()
	b[0].advance_week()
	var actions: Array = report["actions"].filter(func(entry: Dictionary) -> bool: return entry["action"] == Game.CONCEPTION)
	check(actions.size() == 2, "the report has the conception as the action of the 2 parents")
	check(father.stats == stats and father.fatigue == 1 and b[1].fatigue == 27,
		"the conception gives no gain and has no effect of its own: only the decay, 20 − 19")
	check(a[0].money == b[0].money, "the conception costs no money")
	check(father.routine.next_step == 0 and b[1].routine.next_step == 1, "the conception does not move the routine")
	return true


func test_refusal_rests_before_the_routine_and_the_conception() -> bool:
	var pair: Array = game_with_pair(43)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	game.set_routine(mother.id, [GOLPE_TRAINING], [])
	game.set_routine(father.id, [GOLPE_TRAINING], [])
	father.motivation = -100
	check(game.conceive(father.id, mother.id) == "", "a pair can mark a conception")
	var stats := father.stats.duplicate()
	var report := game.advance_week()
	check(report["refusals"] == [father.id], "the report tells the dragon that refused")
	var action_of := func(dragon: Dragon) -> int:
		return report["actions"].filter(func(entry: Dictionary) -> bool: return entry["dragon"] == dragon.id)[0]["action"]
	check(action_of.call(father) == Routine.REST, "the dragon that refuses rests, with priority over the conception")
	check(action_of.call(mother) == GOLPE_TRAINING, "the conception does not happen: the other parent follows its routine")
	check(father.stats == stats and father.routine.next_step == 0, "the forced rest gives no gain and does not move the routine")
	check(mother.gestation_week == 0, "the conception does not happen")
	check(father.motivation == -96, "the decay takes the dragon out of the refusal: −100 + 4")
	check(game.advance_week()["refusals"].is_empty(), "with −96, the dragon does not refuse")
	return true


## A game in week 5 with 1 dragon of age 75 (age factor 1) and these 6 stats.
func game_with_fighter(game_seed: int, stats: Array[int]) -> Game:
	var game := game_with_dragon(game_seed)
	var dragon: Dragon = game.dragons[0]
	dragon.stats.assign(stats)
	dragon.age = 75
	return game


func all_stats(value: int) -> Array[int]:
	var stats: Array[int] = []
	for i in 6:
		stats.append(value)
	return stats


# --- Championship and Rivals (vault/llm/Campeonato.md, vault/llm/Rivais.md) ---

func championship_rules() -> ChampionshipRules:
	return load_rules().championship_rules


func test_championship_rounds_play_each_pair_twice() -> bool:
	var rules := championship_rules()
	var weeks := rules.match_weeks()
	check(weeks == [13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39], "matches in the odd weeks 13 to 39 (got %s)" % [weeks])
	check(rules.pairs_of_week(13) == [[0, 1], [2, 3], [4, 5], [6, 7]], "week 13 is C1×C2, C3×C4, C5×C6, C7×C8")
	check(rules.pairs_of_week(19) == [[0, 4], [1, 2], [5, 6], [3, 7]], "week 19 is C1×C5, C2×C3, C6×C7, C4×C8")
	check(rules.pairs_of_week(33) == rules.pairs_of_week(19), "week 33 repeats week 19")
	check(rules.pairs_of_week(14).is_empty() and rules.pairs_of_week(41).is_empty() and rules.pairs_of_week(11).is_empty(),
		"no match out of the odd weeks 13 to 39")
	var count := {}
	var each_week_once := true
	for week in weeks:
		var seen := {}
		for pair: Array in rules.pairs_of_week(week):
			var key := "%d-%d" % [mini(pair[0], pair[1]), maxi(pair[0], pair[1])]
			count[key] = count.get(key, 0) + 1
			seen[pair[0]] = true
			seen[pair[1]] = true
		each_week_once = each_week_once and seen.size() == 8
	check(each_week_once, "each competitor plays once in each match week")
	check(count.size() == 28 and count.values().all(func(n: int) -> bool: return n == 2), "each pair plays 2 times")
	return true


func test_new_rival_has_unique_name_shop_genome_and_career_4_to_6() -> bool:
	var championship := Championship.new(load_rules(), 401)
	var names := {}
	var careers := {}
	var trained := true
	for i in 300:
		var rival := championship.new_rival()
		names[rival.name] = true
		careers[rival.career] = true
		trained = trained and rival.stats.size() == 6 and rival.stats.min() > 30 and rival.seasons == 0
	check(names.size() == 300, "each Rival has its own name (got %d names)" % names.size())
	check(careers.keys().all(func(c: int) -> bool: return c >= 4 and c <= 6) and careers.size() == 3,
		"the career is 4, 5 or 6 seasons (got %s)" % [careers.keys()])
	check(trained, "a new Rival trained its entry weeks: every stat is above the hatch range")
	var first: Rival = championship.rivals[1]
	check(first.name == first.name.capitalize() and first.name.length() >= 4, "the name is syllables, with a capital letter")
	var again := Championship.new(load_rules(), 401).new_rival()
	check(again.to_dict() == first.to_dict(), "the same seed gives the same Rival")
	check(Championship.new(load_rules(), 402).new_rival().to_dict() != first.to_dict(), "another seed gives another Rival")
	return true


## A championship of 1 kingdom whose Rivais have no gene and a fixed strength: in each division,
## the Rival at index i is stronger than the one at index i + 1, and A is stronger than B, B than C.
## careers: Rival index in the kingdom (0 to 23) -> career. The others never retire.
func graded_championship(careers := {}) -> Championship:
	var rules := load_rules().duplicate()
	rules.championship_rules = rules.championship_rules.duplicate()
	var kingdoms: Array[String] = ["Leste"]
	rules.championship_rules.kingdom_names = kingdoms
	var championship := Championship.new(rules, 403)
	championship.divisions = [[[], [], []]]
	for division in 3:
		for i in 8:
			var rival := championship.new_rival()
			rival.genome = Genome.parse("")
			var value := 900 - division * 300 - i * 30
			rival.stats.assign([value, value, value, value, value, value])
			# Teimosos with all stats equal: the 2 sides choose Golpe and Golpe, so the strength decides.
			rival.temperament = RivalChoice.STUBBORN
			rival.career = careers.get(division * 8 + i, 99)
			championship.divisions[0][division].append(rival.id)
	championship.start_season(1)
	return championship


func play_season(championship: Championship) -> void:
	for week in championship.rules.match_weeks():
		championship.play_week(week)


func test_championship_points_3_1_0_and_tie_break_by_vitality_then_seed() -> bool:
	var championship := graded_championship()
	var ids: Array = championship.tables[0][2]
	# 2 matches by hand: C1 beats C2, C3 and C4 draw.
	championship.results.assign([
		{"week": 13, "kingdom": 0, "division": 2, "a": ids[0], "b": ids[1], "result": FightRules.X_WINS},
		{"week": 13, "kingdom": 0, "division": 2, "a": ids[2], "b": ids[3], "result": FightRules.DRAW},
	])
	var table := championship.standings(0, 2)
	var points := {}
	for row in table:
		points[row["label"]] = [row["points"], row["wins"], row["draws"], row["losses"]]
	check(points[0] == [3, 1, 0, 0] and points[1] == [0, 0, 0, 1] and points[2] == [1, 0, 1, 0] and points[3] == [1, 0, 1, 0],
		"win 3, draw 1, loss 0 (got %s)" % [points])
	check(table[0]["label"] == 0, "the winner is 1st")
	var tied: Array = table.slice(1, 3).map(func(row: Dictionary) -> int: return row["rival"])
	var stronger: int = ids[2] if championship.rivals[ids[2]].stats[0] > championship.rivals[ids[3]].stats[0] else ids[3]
	check(tied[0] == stronger, "with the same points, the higher Vitalidade goes first")
	# Same points and same Vitalidade: the seed decides, the same way each time.
	for id: int in ids:
		championship.rivals[id].stats.assign([500, 500, 500, 500, 500, 500])
	championship.results.clear()
	var order: Array = championship.standings(0, 2).map(func(row: Dictionary) -> int: return row["rival"])
	var by_seed := ids.duplicate()
	by_seed.sort_custom(func(x: int, y: int) -> bool:
		return Game.event_seed(403, 1, x, "championship_tie_break") > Game.event_seed(403, 1, y, "championship_tie_break"))
	check(order == by_seed, "with the same points and Vitalidade, the seed of the season decides")
	championship.year = 2
	var other_year: Array = championship.standings(0, 2).map(func(row: Dictionary) -> int: return row["rival"])
	check(other_year != order, "another season gives another seed order")
	return true


func test_season_plays_56_matches_per_division_and_the_stronger_wins() -> bool:
	var championship := graded_championship()
	play_season(championship)
	check(championship.results.size() == 3 * 56, "56 matches in each division")
	for division in 3:
		var order: Array = championship.standings(0, division).map(func(row: Dictionary) -> int: return row["rival"])
		check(order == championship.divisions[0][division], "the table follows the strength in division %d" % division)
		check(championship.standings(0, division)[0]["points"] == 42, "the strongest wins its 14 matches")
	return true


func test_end_of_season_moves_2_up_2_down_and_excludes_the_last_2_of_c() -> bool:
	var championship := graded_championship()
	var a: Array = championship.divisions[0][0].duplicate()
	var b: Array = championship.divisions[0][1].duplicate()
	var c: Array = championship.divisions[0][2].duplicate()
	play_season(championship)
	championship.end_season()
	var after: Array = championship.divisions[0]
	check(sorted(after[0]) == sorted(a.slice(0, 6) + b.slice(0, 2)), "A keeps its 6 first and gets the 2 first of B")
	check(sorted(after[1]) == sorted(a.slice(6, 8) + b.slice(2, 6) + c.slice(0, 2)),
		"B gets the 2 last of A and the 2 first of C")
	check(sorted(after[2].filter(func(id: int) -> bool: return (b + c).has(id))) == sorted(b.slice(6, 8) + c.slice(2, 6)),
		"C keeps its 3rd to 6th and gets the 2 last of B")
	var new_ones: Array = after[2].filter(func(id: int) -> bool: return not (b + c).has(id))
	check(new_ones.size() == 2 and not after[2].has(c[6]) and not after[2].has(c[7]),
		"the 2 last of C leave, and 2 new Rivais enter C")
	check(championship.rivals[a[0]].seasons == 1, "each Rival finished 1 season")
	championship.start_season(2)
	check(not championship.rivals.has(c[6]) and not championship.rivals.has(c[7]), "the excluded Rivais leave the world")
	return true


func test_vacancy_chain_with_1_and_2_retirements_in_a() -> bool:
	# 1 retirement: the 1st of A (index 0) ends its career.
	var championship := graded_championship({0: 1})
	var a: Array = championship.divisions[0][0].duplicate()
	var b: Array = championship.divisions[0][1].duplicate()
	var c: Array = championship.divisions[0][2].duplicate()
	play_season(championship)
	championship.end_season()
	var after: Array = championship.divisions[0]
	check(sorted(after[0]) == sorted(a.slice(1, 6) + b.slice(0, 3)), "the vacancy in A goes to the 3rd of B")
	check(sorted(after[1]) == sorted(a.slice(6, 8) + b.slice(3, 6) + c.slice(0, 3)), "the vacancy in B goes to the 3rd of C")
	check(after[2].filter(func(id: int) -> bool: return not (b + c).has(id)).size() == 3, "3 new Rivais enter C")
	check(not (after[0] + after[1] + after[2]).has(a[0]), "the retired Rival leaves")

	# 2 retirements: the 1st of A and the 7th of A (the 7th was going down to B).
	championship = graded_championship({0: 1, 6: 1})
	a = championship.divisions[0][0].duplicate()
	b = championship.divisions[0][1].duplicate()
	c = championship.divisions[0][2].duplicate()
	play_season(championship)
	championship.end_season()
	after = championship.divisions[0]
	check(sorted(after[0]) == sorted(a.slice(1, 6) + b.slice(0, 3)), "the vacancy in A goes to the 3rd of B")
	check(sorted(after[1]) == sorted([a[7]] + b.slice(3, 6) + c.slice(0, 4)),
		"the 2 vacancies in B go to the 3rd and the 4th of C")
	check(after[2].filter(func(id: int) -> bool: return not (b + c).has(id)).size() == 4, "4 new Rivais enter C")

	# 2 retirements of Rivais that stay in A: the 3rd and the 4th of B go up.
	championship = graded_championship({1: 1, 2: 1})
	a = championship.divisions[0][0].duplicate()
	b = championship.divisions[0][1].duplicate()
	c = championship.divisions[0][2].duplicate()
	play_season(championship)
	championship.end_season()
	after = championship.divisions[0]
	check(sorted(after[0]) == sorted([a[0]] + a.slice(3, 6) + b.slice(0, 4)), "the 2 vacancies in A go to the 3rd and the 4th of B")
	check(sorted(after[1]) == sorted(a.slice(6, 8) + b.slice(4, 6) + c.slice(0, 4)),
		"the 2 vacancies in B go to the 3rd and the 4th of C")
	return true


func test_new_world_has_4_kingdoms_of_3_divisions_of_8_rivals_after_the_hidden_seasons() -> bool:
	var championship := Championship.new(load_rules(), 404)
	championship.create_world()
	check(championship.year == 1 and championship.results.is_empty(), "the world is at the start of the season of year 1")
	var ids := {}
	var shape_ok := championship.divisions.size() == 4 and championship.tables.size() == 4
	for kingdom in 4:
		shape_ok = shape_ok and championship.divisions[kingdom].size() == 3
		for division in 3:
			shape_ok = shape_ok and championship.divisions[kingdom][division].size() == 8 \
				and sorted(championship.tables[kingdom][division]) == sorted(championship.divisions[kingdom][division])
			for id: int in championship.divisions[kingdom][division]:
				ids[id] = true
	check(shape_ok, "4 kingdoms × 3 divisions × 8 Rivais, and each table has the Rivais of its division")
	check(ids.size() == 96 and championship.rivals.size() == 96, "96 different Rivais, and the ones that left are gone")
	var names := {}
	var seasons := {}
	var careers_ok := true
	for rival: Rival in championship.rivals.values():
		names[rival.name] = true
		seasons[rival.seasons] = true
		careers_ok = careers_ok and rival.seasons < rival.career
	check(names.size() == 96, "the names are unique in the world")
	check(careers_ok and seasons.size() >= 4, "the careers are spread: Rivais of 0 to 5 seasons (got %s)" % [seasons.keys()])
	var mean := func(division: int) -> float:
		var total := 0.0
		for kingdom in 4:
			for id: int in championship.divisions[kingdom][division]:
				total += FightRules.vitality(championship.rivals[id].duelist(75))
		return total / 32.0
	check(mean.call(0) > mean.call(1) and mean.call(1) > mean.call(2), "A is stronger than B, and B than C")
	var again := Championship.new(load_rules(), 404)
	again.create_world()
	check(again.to_dict() == championship.to_dict(), "the same seed gives the same world")
	return true


func test_game_plays_the_championship_in_the_weeks_of_the_note() -> bool:
	var game := new_game(405)
	game.create_world()
	var championship := game.championship
	check(championship.year == 1 and championship.tables.size() == 4, "a new game has the world and the tables of year 1")
	advance_to(game, 13)
	check(championship.results.is_empty(), "no match before week 13")
	game.advance_week()
	check(championship.results.size() == 4 * 3 * 4 and championship.results.all(func(bout: Dictionary) -> bool:
		return bout["week"] == 13), "week 13: 4 matches in each of the 12 divisions")
	game.advance_week()
	check(championship.results.size() == 48, "no match in week 14")
	advance_to(game, 39)
	var tables := championship.tables.duplicate(true)
	game.advance_week()
	check(championship.results.size() == 14 * 48, "14 match weeks in the season")
	check(championship.tables == tables and championship.divisions != tables,
		"after week 39 the tables of the season stay, and the divisions change")
	var rival: Rival = championship.rivals[championship.divisions[0][0][0]]
	var stats := rival.stats.duplicate()
	advance_to(game, 53)
	check(championship.year == 2 and championship.results.is_empty(), "week 1 of year 2 starts the season 2")
	check(rival.stats != stats, "each Rival trains in week 1")
	check(championship.tables[0][0].has(rival.id), "the new tables have the Rivais of the divisions")
	return true


func test_save_keeps_the_rivals_divisions_and_results() -> bool:
	var game := new_game(406)
	game.create_world()
	advance_to(game, 20)
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with the Campeonato opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict(), "the Rivais, the divisions, the tables and the results survive the save")
	check(loaded.championship.standings(1, 2) == game.championship.standings(1, 2), "the table is the same after the load")
	advance_to(game, 40)
	advance_to(loaded, 40)
	check(loaded.to_dict() == game.to_dict(), "the loaded game plays the same season")
	var broken: Dictionary = parsed["data"]["game"].duplicate(true)
	broken["championship"]["results"][0]["a"] = 999999
	check(Game.dict_error(broken) != "", "a result of an unknown Rival is detected")
	check(SaveFormat.CURRENT_VERSION >= 3, "the Campeonato changes the save version")
	var old := SaveFormat.parse(JSON.stringify({"save_version": 2, "game": {}, "report": {}}))
	check(old["status"] == SaveFormat.Status.CANNOT_MIGRATE, "a save of version 2 does not open")
	return true


func sorted(ids: Array) -> Array:
	var copy := ids.duplicate()
	copy.sort()
	return copy


# --- The player in the Campeonato (vault/llm/Campeonato.md, A posição do jogador, Inscrição) ---

## A game in week 5 of year 1 with 1 dragon of age 75 and these stats, 10000 money, and a world of
## 1 kingdom (the kingdom of the player) after 1 hidden season.
func game_in_championship(game_seed: int, stats: Array[int]) -> Game:
	var game := game_with_fighter(game_seed, stats)
	game.rules = game.rules.duplicate()
	var rules: ChampionshipRules = game.rules.championship_rules.duplicate()
	var kingdoms: Array[String] = ["Leste"]
	rules.kingdom_names = kingdoms
	rules.player_kingdom = 0
	rules.hidden_seasons = 1
	game.rules.championship_rules = rules
	game.championship = Championship.new(game.rules, game.game_seed)
	game.create_world()
	game.money = 10000
	return game


## A copy of the first dragon with a new ID, in the ranch.
func add_twin(game: Game) -> Dragon:
	var twin := Dragon.from_dict(game.dragons[0].to_dict())
	twin.id = game.new_entity_id()
	game.dragons.append(twin)
	return twin


func player_division(game: Game) -> int:
	return game.championship.player_division()


func player_row(game: Game) -> Dictionary:
	var division := player_division(game)
	return game.championship.standings(0, division).filter(func(row: Dictionary) -> bool:
		return row["rival"] == Championship.PLAYER)[0]


func test_championship_entry_in_the_window_pays_the_fee_of_the_division() -> bool:
	var game := game_in_championship(500, all_stats(100))
	var dragon: Dragon = game.dragons[0]
	var twin := add_twin(game)
	check(player_division(game) == -1 and game.championship_fee() == 50, "the player starts with no position: the fee of C is 50")
	check(game.enter_championship(999) != "", "a dragon not in the ranch is refused")
	game.money = 49
	check(game.enter_championship(dragon.id) != "" and game.championship_entry.is_empty(), "an entry with too little money is refused")
	game.money = 1000
	check(game.enter_championship(dragon.id) == "" and game.money == 950, "the entry pays the fee now")
	check(game.championship_entry["dragon"] == dragon.id and game.championship_entry["season"] == 1,
		"the entry is for the season of year 1")
	check(game.enter_championship(twin.id) == "" and game.money == 950 and game.championship_entry["dragon"] == twin.id,
		"in the window, the player changes the dragon with no cost")
	check(game.cancel_championship_entry() == "" and game.money == 1000 and game.championship_entry.is_empty(),
		"the cancel in the window gives the fee back")
	check(game.cancel_championship_entry() != "", "the cancel with no entry is refused")
	check(game.enter_championship(dragon.id) == "", "the dragon enters again")
	advance_to(game, 12)
	check(game.enter_championship(twin.id) == "", "week 12 is still in the window")
	check(player_division(game) == -1, "the player gets the position when the window closes")
	game.advance_week()
	check(game.enter_championship(dragon.id) != "" and game.cancel_championship_entry() != "",
		"after the click that passes week 12, the window is closed")
	check(game.championship_entry["dragon"] == twin.id and player_division(game) == 2, "the first entry puts the player in C")
	var c: Array = game.championship.tables[0][2]
	check(c.size() == 8 and c.has(Championship.PLAYER) and game.championship.divisions[0][2].has(Championship.PLAYER),
		"the player has a label in the table of C, with 8 competitors")
	check(game.championship.rivals.size() == 23, "the player takes the place of a Rival of C")
	return true


func test_championship_match_changes_the_state_and_the_motivation() -> bool:
	var game := game_in_championship(501, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var twin := add_twin(game)
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	check(game.competes_this_week(dragon.id) and not game.competes_this_week(twin.id),
		"the entered dragon has a competition in a week of match")
	var hunger := dragon.hunger
	dragon.fatigue = 70
	dragon.tension = 0
	var report := game.advance_week()
	check(actions_of(report) == [GOLPE_TRAINING, Routine.REST], "the match is not the action of the week")
	check(dragon.fatigue == 100 and dragon.tension == 14 and dragon.hunger == hunger + 6,
		"a training, then a match: Fadiga 70 + 26 − 19 = 77, + 30; Tensão 0 + 10 − 8 = 2, + 12; Fome +5 − 11 + 5, + 7")
	check(report["championship_matches"].size() == 1, "the report has the match of the player")
	var bout: Dictionary = report["championship_matches"][0]
	check(bout["week"] == 13 and bout["dragon"] == dragon.id and bout["result"] == FightRules.X_WINS and not bout["walkover"],
		"a dragon with 999 in each stat wins")
	check(dragon.encounter_with(bout["opponent"]) == {"won": true, "last": FightRules.X_WINS},
		"the dragon keeps the encounter with the Rival")
	check(dragon.motivation == 9 and dragon.wins == 1, "the first win: +6 +3; the decay came before the match")
	check(player_row(game)["points"] == 3, "the win gives 3 points to the player")
	check(not game.competes_this_week(dragon.id), "no match in week 14")
	return true


func test_dragon_fights_the_match_worse_with_fatigue_and_tension() -> bool:
	var worse := 0
	for value in range(300, 1000, 100):
		var results := []
		for state: int in [0, 100]:
			var game := game_in_championship(508, all_stats(value))
			var dragon: Dragon = game.dragons[0]
			game.enter_championship(dragon.id)
			advance_to(game, 13)
			dragon.fatigue = state
			dragon.tension = state
			results.append(game.advance_week()["championship_matches"][0]["result"])
		check(results[1] <= results[0], "Fadiga and Tensão 100 never help in a match (stats %d: %s)" % [value, results])
		if results[1] < results[0]:
			worse += 1
	check(worse > 0, "Fadiga and Tensão 100 change the result with some stats")
	return true


## The Motivação of the game stops at its value: a dragon with −100 at the start of the week has −100
## on Sunday too.
func without_motivation_decay(game: Game) -> void:
	game.rules = game.rules.duplicate()
	game.rules.state_rules = game.rules.state_rules.duplicate()
	game.rules.state_rules.motivation_decay = 0


func test_refusal_at_the_start_of_the_week_is_no_walkover_after_the_decay() -> bool:
	var game := game_in_championship(503, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	add_twin(game)
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	dragon.motivation = -100
	var report := game.advance_week()
	var bout: Dictionary = report["championship_matches"][0]
	check(report["refusals"] == [dragon.id] and actions_of(report)[0] == Routine.REST, "the dragon refuses the action and rests")
	check(not bout["walkover"] and bout["result"] == FightRules.X_WINS,
		"on Sunday the Motivação is −96: the dragon plays the match (got %s)" % [bout])
	check(dragon.motivation == -87, "−100 + 4, then the first win + 9 (got %d)" % dragon.motivation)
	return true


func test_refusal_and_a_dead_dragon_with_no_substitute_lose_by_walkover() -> bool:
	var game := game_in_championship(502, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var twin := add_twin(game)
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	without_motivation_decay(game)
	dragon.motivation = -100
	var report := game.advance_week()
	var bout: Dictionary = report["championship_matches"][0]
	check(report["refusals"] == [dragon.id] and actions_of(report)[0] == Routine.REST, "the dragon rests by force")
	check(bout["walkover"] and bout["result"] == FightRules.Y_WINS and bout["dragon"] == dragon.id,
		"with Motivação −100 on Sunday, the match is a defeat by W.O.")
	check(dragon.encounters.is_empty() and dragon.motivation == -100, "there is no fight and no effect of the match")
	check(player_row(game)["points"] == 0 and player_row(game)["losses"] == 1, "the W.O. gives 0 points")

	dragon.age = 299
	var money := game.money
	report = game.advance_week()
	check(report["deaths"] == [dragon.id] and game.championship_entry["dragon"] == 0, "the entered dragon dies in week 14")
	check(game.money == money - game.rules.state_rules.meal_costs[twin.routine.default_meal], "the death gives no fee back")
	check(pending_with(game, "Escolher substituto").size() == 1, "the pending item asks for a substitute")
	report = game.advance_week()
	bout = report["championship_matches"][0]
	check(bout["walkover"] and bout["dragon"] == 0, "with no substitute at the click of the match week, the match is a W.O.")
	money = game.money
	check(game.enter_championship(twin.id) == "" and game.money == money and game.championship_entry["dragon"] == twin.id,
		"out of the window, the player chooses any living dragon as the substitute, with no cost")
	check(pending_with(game, "Escolher substituto").is_empty(), "the substitute removes the pending item")
	var other := add_twin(game)
	check(game.enter_championship(other.id) != "", "out of the window, a living entered dragon is not changed")
	advance_to(game, 17)
	bout = game.advance_week()["championship_matches"][0]
	check(bout["dragon"] == twin.id and bout["result"] == FightRules.X_WINS, "the substitute plays the next match")
	check(player_row(game)["points"] == 3 and player_row(game)["losses"] == 2, "the points stay with the player")
	return true


func test_end_of_season_gives_the_prize_the_egg_and_the_placement() -> bool:
	var rules := championship_rules()
	check(rules.entry_fees == [400, 150, 50], "the fees of A, B and C")
	check(rules.prizes == [PackedInt32Array([6000, 3000, 1500]), PackedInt32Array([3000, 1500, 800]),
		PackedInt32Array([1500, 750, 400])], "the prizes of the 1st to the 3rd of A, B and C")
	check(rules.winner_egg_rarities.size() == 3 and is_equal_approx(rules.winner_egg_rarities[0].means[0], 1.0)
		and is_equal_approx(rules.winner_egg_rarities[2].means[2], -4.0), "the egg rarity of the 1st of each division")
	var game := game_in_championship(503, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 39)
	var money := game.money
	var report := game.advance_week()
	check(report["championship_end"].size() == 1, "the report has the end of the season of the player")
	var end: Dictionary = report["championship_end"][0]
	check(end["year"] == 1 and end["division"] == 2 and end["place"] == 0 and end["dragon"] == dragon.id,
		"a dragon with 999 in each stat is the 1st of C")
	check(end["prize"] == 1500 and game.money == money + 1500 - game.rules.state_rules.meal_costs[dragon.routine.default_meal],
		"the 1st of C gets 1500")
	var egg := game.eggs.filter(func(e: Egg) -> bool: return e.id == end["egg"])
	check(egg.size() == 1 and egg[0].origin == "championship" and egg[0].genome != null, "the 1st gets an egg in the stored eggs")
	check(dragon.placements == [{"competition": "championship", "year": 1, "division": 2, "place": 0}],
		"the dragon keeps its placement")
	check(game.championship_entry.is_empty() and player_division(game) == 1, "the entry ends, and the 1st of C goes up to B")
	check(alert_kinds({"alerts": game.week_alerts(report)}).has("championship_end"), "the end of the season is an alert")
	dragon.age = 299
	game.advance_week()
	check(game.memorial_of(dragon.id)["placements"] == dragon.placements, "the memorial shows the placements")
	return true


func test_entered_dragon_cannot_be_sold_until_week_39() -> bool:
	var game := game_in_championship(509, all_stats(100))
	var dragon: Dragon = game.dragons[0]
	var twin := add_twin(game)
	add_twin(game)
	game.enter_championship(dragon.id)
	check(game.sell_dragon(dragon.id) != "", "the entered dragon cannot be sold in the window")
	game.enter_championship(twin.id)
	check(game.sell_dragon(dragon.id) == "", "after the change, the old dragon is sold")
	advance_to(game, 39)
	check(game.sell_dragon(twin.id) != "", "the entered dragon cannot be sold in week 39")
	game.advance_week()
	check(game.sell_dragon(twin.id) == "", "after week 39 the dragon is sold")
	return true


func test_player_keeps_the_position_only_with_an_entry_in_each_season() -> bool:
	var game := game_in_championship(504, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 40)
	check(player_division(game) == 1 and game.championship_fee() == 150, "the 1st of C goes up to B: the fee is 150")
	var money := game.money
	check(game.enter_championship(dragon.id) == "" and game.money == money - 150 and game.championship_entry["season"] == 2,
		"in week 40 the window of season 2 opens")
	dragon.age = 75
	advance_to(game, 52 + 40)
	check(player_division(game) == 0 and game.championship_fee() == 400, "the 1st of B goes up to A: the fee is 400")
	advance_to(game, 104 + 12)
	var before: Array = game.championship.divisions[0].duplicate(true)
	game.advance_week()
	var after: Array = game.championship.divisions[0]
	check(player_division(game) == -1 and not game.championship.tables[0][0].has(Championship.PLAYER),
		"with no entry in the season, the player loses the position")
	var moved_up: Array = after[0].filter(func(id: int) -> bool: return not before[0].has(id))
	var moved_down: Array = after[1].filter(func(id: int) -> bool: return not before[1].has(id))
	var new_ones: Array = after[2].filter(func(id: int) -> bool: return not before[2].has(id))
	check(moved_up.size() == 1 and before[1].has(moved_up[0]) and moved_down.size() == 1 and before[2].has(moved_down[0])
		and new_ones.size() == 1 and not before[1].has(new_ones[0]), "the vacancy goes down the chain, and a new Rival enters C")
	check(after.all(func(ids: Array) -> bool: return ids.size() == 8), "each division has 8 competitors")
	check(game.championship.tables[0][0].has(moved_up[0]) and game.championship.tables[0][2].has(new_ones[0]),
		"the tables of the season have the new competitors")
	advance_to(game, 104 + 40)
	check(player_division(game) == -1 and game.championship_fee() == 50, "the next entry is in C again")
	return true


func test_last_2_of_c_cannot_enter_the_next_season() -> bool:
	var game := game_in_championship(505, all_stats(10))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 39)
	var end: Dictionary = game.advance_week()["championship_end"][0]
	check(end["place"] == 7 and end["prize"] == 0 and end["egg"] == 0, "a weak dragon is the last of C, with no prize")
	check(player_division(game) == -1, "the last 2 of C leave the Campeonato")
	check(game.enter_championship(dragon.id) != "" and pending_with(game, "Inscrever").is_empty(),
		"the player cannot enter the season after the exclusion")
	advance_to(game, 52 + 40)
	check(game.enter_championship(dragon.id) == "", "after that season, the player enters again")
	advance_to(game, 104 + 13)
	check(player_division(game) == 2, "the player is in C again")
	return true


func test_match_comes_after_the_action_of_the_week() -> bool:
	var game := game_in_championship(511, all_stats(500))
	var dragon: Dragon = game.dragons[0]
	var twin := add_twin(game)
	game.set_routine(dragon.id, [GOLPE_TRAINING, Routine.REST] as Array[int], [] as Array[Dictionary])
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	dragon.fatigue = 0
	dragon.tension = 0
	dragon.motivation = 0
	dragon.hunger = 0
	dragon.encounters.clear()
	dragon.routine.next_step = 0
	var stats := dragon.stats.duplicate()
	var report := game.advance_week()
	check(report["championship_matches"].size() == 1 and not report["championship_matches"][0]["walkover"],
		"the dragon plays the match")
	check(actions_of(report) == [GOLPE_TRAINING, Routine.REST], "the routine decides the action of the week")
	check(dragon.routine.next_step == 1, "in a week of match, the list moves")
	check(dragon.fatigue == 37 and dragon.tension == 14 and dragon.hunger == 6,
		"training, normal meal, then the match: Fadiga 0 + 26 − 19 = 7, + 30; Tensão 2 + 12; Fome −1 + 7 (got %s)"
		% [[dragon.fatigue, dragon.tension, dragon.hunger]])
	var motivation: int = {FightRules.X_WINS: 9, FightRules.DRAW: 0, FightRules.Y_WINS: -6}[
		report["championship_matches"][0]["result"]]
	check(dragon.motivation == motivation, "the result of the match enters after the decay (got %d)" % dragon.motivation)
	# The gain uses the values of the start of the week: 0, 0, 0, 0. The match weighs only on the next week.
	var training := game.rules.training_rules
	var bonus: Array[float] = []
	for stat in TrainingRules.Stat.size():
		bonus.append(dragon.bonus(stat))
	var expected := training.gains(GOLPE_TRAINING, stats, bonus, training.general_factor(0, 0, 0, 0), 1.0)
	check(report["actions"][0]["gains"] == expected
		and expected != training.gains(GOLPE_TRAINING, stats, bonus, training.general_factor(30, 12, motivation, 7), 1.0),
		"the gain uses the values of the start of the week (got %s, expected %s)" % [report["actions"][0]["gains"], expected])
	return true


func test_match_uses_the_state_after_the_action_of_the_week() -> bool:
	# Old order: both dragons fight with Fadiga and Tensão 100. New order: the one that rests fights with
	# Fadiga 81 and Tensão 92, and the one that works (no gain of stats) with 96 and 97.
	var worse := 0
	for value in range(200, 600, 10):
		var results := []
		for action: int in [Routine.REST, Routine.WORK]:
			var game := game_in_championship(509, all_stats(value))
			var dragon: Dragon = game.dragons[0]
			game.set_routine(dragon.id, [action] as Array[int], [] as Array[Dictionary])
			game.enter_championship(dragon.id)
			advance_to(game, 13)
			dragon.fatigue = 100
			dragon.tension = 100
			results.append(game.advance_week()["championship_matches"][0]["result"])
		check(results[1] <= results[0], "the work of the week never helps in its match (stats %d: %s)" % [value, results])
		if results[1] < results[0]:
			worse += 1
	check(worse > 0, "the action of the week changes the result of its match with some stats")
	return true


func test_routine_rule_reads_the_fatigue_of_the_start_of_the_week() -> bool:
	var game := game_in_championship(512, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var rest_at_80: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE,
		"threshold": 80, "action": Routine.REST}]
	check(game.set_routine(dragon.id, [GOLPE_TRAINING] as Array[int], rest_at_80) == "", "the routine is valid")
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	dragon.fatigue = 60
	var report := game.advance_week()
	check(actions_of(report) == [GOLPE_TRAINING], "the rule sees Fadiga 60 at the start of the week, not the match")
	check(dragon.fatigue == 97, "training, then the match: Fadiga 60 + 26 − 19 + 30 (got %d)" % dragon.fatigue)
	return true


func test_meal_rule_reads_the_hunger_of_the_start_of_the_week() -> bool:
	var game := game_in_championship(513, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var rich_at_5: Array[Dictionary] = [{"comparator": Routine.Comparator.GE, "threshold": 5, "meal": Dragon.Meal.RICH}]
	game.set_routine(dragon.id, [Routine.REST] as Array[int], [] as Array[Dictionary])
	game.set_meal_routine(dragon.id, rich_at_5, Dragon.Meal.POOR)
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	dragon.hunger = 0
	var report := game.advance_week()
	check(report["championship_matches"].size() == 1 and not report["championship_matches"][0]["walkover"],
		"the dragon plays the match")
	check(dragon.hunger == 6, "the rule sees Fome 0: pobre, Fome 0 − 6 + 5, then the match + 7 (got %d)" % dragon.hunger)
	return true


func test_dragon_plays_a_match_and_conceives_in_the_same_week() -> bool:
	var game := game_in_championship(510, all_stats(100))
	var father: Dragon = game.dragons[0]
	var mother := add_twin(game)
	father.sex = Dragon.Sex.MALE
	mother.sex = Dragon.Sex.FEMALE
	father.age = 60
	mother.age = 60
	game.enter_championship(father.id)
	advance_to(game, 13)
	check(game.conceive(father.id, mother.id) == "", "a dragon with a match can conceive in that week")
	var report := game.advance_week()
	check(report["championship_matches"].size() == 1 and not report["championship_matches"][0]["walkover"],
		"the father plays the match")
	check(actions_of(report) == [Game.CONCEPTION, Game.CONCEPTION] and mother.gestation_week == 2,
		"and the pair conceives (got %s)" % [actions_of(report)])
	advance_to(game, 17)
	check(game.enter_friendly(mother.id, 10) == "" and game.conceive(father.id, mother.id) != "",
		"the mother is pregnant")
	var other := add_twin(game)
	other.sex = Dragon.Sex.FEMALE
	other.gestation_week = 0
	other.recovery_weeks = 0
	check(game.enter_friendly(other.id, 10) == "" and game.conceive(father.id, other.id) == "",
		"a dragon with an Amistoso can conceive")
	return true


func test_pending_and_alerts_of_the_championship() -> bool:
	var game := game_in_championship(506, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var items := pending_with(game, "Inscrever")
	check(items.size() == 1 and items[0]["screen"] == "championship", "an open window with no entry is a pending item")
	var report := game.advance_until_alert()
	check(report["last_week"] == 11 and alert_kinds(report) == ["championship_window"],
		"the click stops before the last week of the window with no entry (got %s)" % [alert_kinds(report)])
	game.enter_championship(dragon.id)
	check(pending_with(game, "Inscrever").is_empty(), "the entry removes the pending item")
	report = game.advance_until_alert()
	check(report["last_week"] == 12 and alert_kinds(report) == ["championship_match"],
		"the click stops before the week of a match (got %s)" % [alert_kinds(report)])
	check(pending_with(game, "Campeonato").size() == 1, "the match of this week is a pending item")
	report = game.advance_until_alert()
	check(report["last_week"] == 14, "the next stop is before the next match")
	advance_to(game, 39)
	report = game.advance_until_alert()
	check(report["last_week"] == 39 and alert_kinds(report).has("championship_end"), "the end of the season is an alert")
	return true


func test_save_keeps_the_entry_and_the_player_in_the_championship() -> bool:
	var game := game_in_championship(507, all_stats(999))
	game.enter_championship(game.dragons[0].id)
	advance_to(game, 15)
	var report := game.advance_week()
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, report)))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with the player in the Campeonato opens")
	var loaded := Game.from_dict(parsed["data"]["game"], game.rules)
	check(loaded.to_dict() == game.to_dict(), "the entry and the player in the tables survive the save")
	check(Game.report_error(parsed["data"]["report"]) == "", "the Week screen can show a saved report with a match")
	advance_to(game, 40)
	advance_to(loaded, 40)
	check(loaded.to_dict() == game.to_dict(), "the loaded game plays the same season")
	var broken: Dictionary = parsed["data"]["game"].duplicate(true)
	broken["championship_entry"] = {"season": 1}
	check(Game.dict_error(broken) != "", "an incomplete entry is detected")
	return true


# --- State attributes (vault/llm/Atributos de estado.md) ---

const STATE_RULES_PATH := "res://data/state_rules.tres"


func state_rules() -> StateRules:
	return load(STATE_RULES_PATH) as StateRules


func test_values_before_the_match_sum_the_action_the_meal_and_the_decay() -> bool:
	var rules := state_rules()
	var normal := Dragon.Meal.NORMAL
	check(rules.before_match([0, 0, 0, 0], StateRules.Action.TRAINING, normal) == [7, 2, 0, -1],
		"training from 0: Fadiga 0 + 26 − 19 = 7, Tensão 0 + 10 − 8 = 2, Fome 0 + 5 − 11 + 5 = −1")
	check(rules.before_match([50, 40, 0, 0], StateRules.Action.NONE, normal) == [31, 32, 0, -6],
		"a rest has no effect of its own: only the natural decay and the meal")
	check(rules.before_match([10, 5, 0, 0], StateRules.Action.NONE, normal) == [0, 0, 0, -6],
		"Fadiga and Tensão stop at 0")
	check(rules.before_match([100, 0, 0, 0], StateRules.Action.TRAINING, normal)[0] == 100,
		"the clamp comes after the sum: 100 + 26 − 19 = 107 → 100, not 100 − 19 = 81")
	check(rules.before_match([0, 0, 0, 0], StateRules.Action.NONE, Dragon.Meal.POOR)[3] == -1
		and rules.before_match([0, 0, 0, 0], StateRules.Action.NONE, Dragon.Meal.RICH)[3] == -11,
		"the meal: pobre −6, rica −16 of Fome")
	check(rules.before_match([0, 0, 0, 0], StateRules.Action.NONE, StateRules.NO_MEAL)[3] == 5,
		"no meal: only the natural rise of the Fome")
	check(rules.before_match([0, 0, 0, -98], StateRules.Action.NONE, Dragon.Meal.RICH)[3] == -100
		and rules.before_match([0, 0, 0, 99], StateRules.Action.TRAINING, Dragon.Meal.POOR)[3] == 100,
		"the Fome stays in −100..+100")
	return true


func test_motivation_decays_4_to_0_without_passing_0() -> bool:
	var rules := state_rules()
	var seen: Array = []
	for motivation: int in [10, -10, 2, -2, 0, 100, -100]:
		seen.append(rules.before_match([0, 0, motivation, 0], StateRules.Action.NONE, Dragon.Meal.NORMAL)[2])
	check(seen == [6, -6, 0, 0, 0, 96, -96], "Motivação: 4 toward 0, never past 0 (got %s)" % [seen])
	return true


func test_match_effects_enter_after_the_fight_and_are_clamped() -> bool:
	var rules := state_rules()
	check(rules.after_match([0, 0, 0, 0], -6) == [30, 12, -6, 7],
		"a defeat: Fadiga +30, Tensão +12, Fome +7, Motivação −6, with no decay (it came before the match)")
	check(rules.after_match([90, 95, 98, 99], 15) == [100, 100, 100, 100],
		"each value goes back in its range: 120, 107, 113, 106")
	check(rules.after_match([0, 0, -98, -100], -12) == [30, 12, -100, -93], "the Motivação stops at −100")
	return true


func test_fatigue_and_tension_above_50_lower_the_fight_stats() -> bool:
	var rules := state_rules()
	var stats: Array[int] = [100, 100, 100, 100, 100, 100]
	check(rules.fight_stats(stats, 50, 50) == stats, "Fadiga and Tensão 50 change nothing")
	check(rules.fight_stats(stats, 75, 0) == [100, 100, 100, 90, 90, 100], "Fadiga 75: Velocidade and Precisão −10%")
	check(rules.fight_stats(stats, 100, 0) == [100, 100, 100, 80, 80, 100], "Fadiga 100: −20%")
	check(rules.fight_stats(stats, 0, 100) == [100, 100, 100, 100, 100, 70], "Tensão 100: Inteligência −30%")
	var odd: Array[int] = [33, 33, 33, 33, 33, 33]
	check(rules.fight_stats(odd, 75, 75) == [33, 33, 33, 30, 30, 28],
		"the result is rounded: 33 × 0.9 = 29.7 → 30, 33 × 0.85 = 28.05 → 28 (got %s)" % [rules.fight_stats(odd, 75, 75)])
	check(stats == [100, 100, 100, 100, 100, 100], "the stats of the dragon do not change")
	return true


func test_match_result_changes_the_motivation() -> bool:
	var rules := state_rules()
	var none := {}
	check(rules.match_motivation(FightRules.X_WINS, none) == 9, "the first win against an opponent: 6 + 3")
	check(rules.match_motivation(FightRules.Y_WINS, none) == -6, "a defeat: −6")
	check(rules.match_motivation(FightRules.DRAW, none) == 0, "a draw: 0")
	var lost_last := {"won": false, "last": FightRules.Y_WINS}
	check(rules.match_motivation(FightRules.X_WINS, lost_last) == 15,
		"the first win after a defeat: 6 + 3 + 6 = 15")
	var won_before_lost_last := {"won": true, "last": FightRules.Y_WINS}
	check(rules.match_motivation(FightRules.X_WINS, won_before_lost_last) == 12, "a win over who won the last encounter: 6 + 6")
	var won_last := {"won": true, "last": FightRules.X_WINS}
	check(rules.match_motivation(FightRules.X_WINS, won_last) == 6, "a win again: 6")
	check(rules.match_motivation(FightRules.Y_WINS, won_last) == -12, "a defeat to who lost the last encounter: −6 − 6")
	check(rules.match_motivation(FightRules.Y_WINS, {"won": true, "last": FightRules.DRAW}) == -6,
		"a draw in the last encounter gives no bonus")
	return true


func test_dragon_keeps_the_history_of_encounters() -> bool:
	var dragon := Dragon.new()
	check(dragon.encounter_with(7).is_empty(), "no encounter yet")
	dragon.record_encounter(7, FightRules.X_WINS)
	dragon.record_encounter(7, FightRules.Y_WINS)
	dragon.record_encounter(8, FightRules.DRAW)
	check(dragon.encounter_with(7) == {"won": true, "last": FightRules.Y_WINS}, "the dragon keeps the first win and the last result")
	check(dragon.encounter_with(8) == {"won": false, "last": FightRules.DRAW}, "each opponent has its own history")
	return true


func test_hunger_alert_at_80_and_death_at_100() -> bool:
	var game := game_with_dragon(332)
	game.money += 100000
	var dragon: Dragon = game.dragons[0]
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	game.set_meal_routine(dragon.id, [], Dragon.Meal.POOR)
	dragon.hunger = 72
	var report := game.advance_until_alert()
	check(report["weeks"] == 2 and dragon.hunger == 80 and alert_kinds(report) == ["hunger"],
		"the click stops in the week the Fome gets to 80 (got %s)" % [alert_kinds(report)])
	check(report["alerts"][0]["text"].contains("Fome 80"), "the alert tells the Fome")
	check(game.advance_week()["hunger_limits"].is_empty() and dragon.hunger == 84, "a Fome that stays above 80 gives no new alert")
	game = game_with_dragon(333)
	game.money += 100000
	dragon = game.dragons[0]
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	game.set_meal_routine(dragon.id, [], Dragon.Meal.POOR)
	dragon.hunger = 95
	game.advance_week()
	check(game.dragon_of(dragon.id) != null and dragon.hunger == 99, "with Fome 99 at the end of the week, the dragon lives")
	report = game.advance_week()
	check(report["deaths"] == [dragon.id] and game.dragons.is_empty(), "with Fome 100 at the end of the week, the dragon dies")
	check(game.memorial_of(dragon.id)["name"] == dragon.name, "the dragon goes to the memorial, as in the death by age")
	check(alert_kinds({"alerts": game.week_alerts(report)}) == ["death"], "the death is an alert")
	var reread: Dictionary = JSON.parse_string(JSON.stringify(report))
	check(Game.report_error(reread) == "", "the Week screen can show a saved report with a death by hunger")
	return true


func test_save_from_before_the_changes_of_december_cannot_migrate() -> bool:
	var data := SaveFormat.make(game_with_dragon(334), {})
	data["save_version"] = 2
	var result := SaveFormat.parse(JSON.stringify(data))
	check(SaveFormat.CURRENT_VERSION >= 3, "the changes of December bump the save version")
	check(result["status"] == SaveFormat.Status.CANNOT_MIGRATE and result["error"].contains("dezembro"),
		"a version 2 save cannot migrate: the game starts a new game")
	return true


func test_motivation_minus_100_refuses_every_action() -> bool:
	var rules := state_rules()
	check(rules.refuses_action(-100) and not rules.refuses_action(-99), "only Motivação −100 refuses")
	return true


# --- Calendar (vault/llm/Calendário.md) ---

func test_calendar_date_of_an_absolute_week() -> bool:
	var cases := [
		[1, {"year": 1, "week_of_year": 1, "month": 1, "season": Calendar.Season.SPRING}],
		[14, {"year": 1, "week_of_year": 14, "month": 4, "season": Calendar.Season.SUMMER}],
		[27, {"year": 1, "week_of_year": 27, "month": 7, "season": Calendar.Season.AUTUMN}],
		[52, {"year": 1, "week_of_year": 52, "month": 13, "season": Calendar.Season.WINTER}],
		[53, {"year": 2, "week_of_year": 1, "month": 1, "season": Calendar.Season.SPRING}],
	]
	for item: Array in cases:
		var date := Calendar.date(item[0])
		check(date == item[1], "week %d gives %s (got %s)" % [item[0], item[1], date])
	check(Calendar.text(62) == "Ano 2 · Mês 3 · Semana 10 · Primavera", "the text of week 62 (got %s)" % Calendar.text(62))
	return true


# --- Amistoso (vault/llm/Amistoso.md) ---

## A game in week 5 with 1 dragon of age 75, a genome with no gene (every resistance 1) and these
## 6 stats. In the world, the Reino do Leste has only the Rivais of east (a list of divisions) and the
## Reino do Norte only the Rivais of north. Each Rival is [genome text, value of the 6 stats].
func game_with_friendly_world(game_seed: int, dragon_stat: int, east: Array, north: Array) -> Game:
	var game := game_with_fighter(game_seed, all_stats(dragon_stat))
	game.dragons[0].genome = Genome.parse("")
	var championship := game.championship
	championship.divisions = []
	for kingdom in 4:
		var divisions := [[], [], []]
		var lists: Array = east if kingdom == championship.rules.player_kingdom else (north if kingdom == 0 else [])
		for division in lists.size():
			for spec: Array in lists[division]:
				var rival := championship.new_rival()
				rival.genome = Genome.parse(spec[0])
				rival.stats.assign(all_stats(spec[1]))
				divisions[division].append(rival.id)
		championship.divisions.append(divisions)
	return game


## The ID of the Rival at this place of the Leste.
func east_rival(game: Game, division: int, index: int) -> int:
	return game.championship.divisions[game.championship.rules.player_kingdom][division][index]


func test_friendly_weeks_follow_the_note() -> bool:
	var game := new_game(500)
	var weeks: Array[int] = []
	for week_of_year in range(1, 53):
		game.week = 52 + week_of_year
		if game.is_friendly_week():
			weeks.append(week_of_year)
	check(weeks == [1, 4, 9, 11, 14, 17, 19, 22, 24, 27, 30, 32, 35, 37, 40, 43, 45, 48, 50],
		"the Amistoso weeks of each year (got %s)" % [weeks])
	return true


func test_friendly_opponent_is_the_east_rival_with_the_smallest_distance() -> bool:
	# The dragon: Vitalidade 500, mean resistance 1. Distances: 400 → 0.2; 550 → 0.1;
	# 500 with 2a2b2c (mean 1/1.4) → 0.286; 520 with 0a (mean (1/1.1 + 2)/3) → 0.04 + 0.030 = 0.070.
	# The Rival of the Norte has distance 0, but it is not of the Leste.
	var game := game_with_friendly_world(501, 500, [[["", 400], ["", 550], ["2a2b2c", 500]], [["0a", 520]]],
		[[["", 500]]])
	var opponent := game.friendly_opponent(game.dragons[0].id)
	check(opponent != null and opponent.id == east_rival(game, 1, 0),
		"the closest Rival of the Leste, in any division, is the opponent")
	return true


func test_friendly_opponent_tie_is_decided_by_the_seed() -> bool:
	var chosen := {}
	for game_seed in range(510, 530):
		var game := game_with_friendly_world(game_seed, 500, [[["", 500], ["", 500], ["", 300]]], [])
		var opponent := game.friendly_opponent(game.dragons[0].id).id
		chosen[[east_rival(game, 0, 0), east_rival(game, 0, 1)].find(opponent)] = true
		game.championship.divisions[game.championship.rules.player_kingdom][0].reverse()
		check(game.friendly_opponent(game.dragons[0].id).id == opponent, "the order of the list does not decide the tie")
	check(chosen.size() == 2 and not chosen.has(-1), "the seed picks each of the 2 Rivais at distance 0 (got %s)" % [chosen.keys()])
	return true


## Plays a week-9 Amistoso of the only dragon (stats dragon_stat) against the only Rival of the Leste
## (no gene, stats rival_stat), with this bet. Returns [game, report, money before the bet].
func play_friendly(game_seed: int, dragon_stat: int, rival_stat: int, bet: int) -> Array:
	var game := game_with_friendly_world(game_seed, dragon_stat, [[["", rival_stat]]], [])
	advance_to(game, 9)
	var money := game.money
	var dragon: Dragon = game.dragons[0]
	check(game.enter_friendly(dragon.id, bet) == "", "the dragon enters the Amistoso")
	check(game.money == money - bet, "the bet is paid at the confirmation")
	return [game, game.advance_week(), money]


func test_friendly_win_pays_double_and_counts_as_a_match() -> bool:
	var played := play_friendly(520, 500, 300, 100)
	var game: Game = played[0]
	var report: Dictionary = played[1]
	var dragon: Dragon = game.dragons[0]
	var rival := east_rival(game, 0, 0)
	check(actions_of(report) == [Routine.REST], "the Amistoso is not the action of the week")
	check(report["friendlies"] == [{"dragon": dragon.id, "rival": rival, "bet": 100, "result": FightRules.X_WINS,
		"payout": 200, "walkover": false}], "the report has the win (got %s)" % [report["friendlies"]])
	check(game.money == played[2] - 100 + 200 - game.rules.state_rules.meal_costs[dragon.routine.default_meal] - report["admin_fee"],
		"the win pays double")
	# A rest stops at 0, then the match: Fadiga 0 + 30, Tensão 0 + 12; Motivação 0 + 6 + 3 (first win).
	check([dragon.fatigue, dragon.tension, dragon.motivation] == [30, 12, 9],
		"the account of the week has the match and the win (got %s)" % [[dragon.fatigue, dragon.tension, dragon.motivation]])
	check(dragon.encounter_with(rival) == {"won": true, "last": FightRules.X_WINS}, "the encounter goes in the history")
	check(game.friendlies.is_empty(), "the Amistoso of the week goes away")
	return true


func test_friendly_draw_gives_the_bet_back_and_defeat_loses_it() -> bool:
	var played := play_friendly(521, 500, 500, 100)
	var game: Game = played[0]
	var meal: int = game.rules.state_rules.meal_costs[game.dragons[0].routine.default_meal] + played[1]["admin_fee"]
	check(played[1]["friendlies"][0]["result"] == FightRules.DRAW and played[1]["friendlies"][0]["payout"] == 100,
		"a draw gives the bet back")
	check(game.money == played[2] - meal and game.dragons[0].motivation == 0, "a draw costs nothing and keeps the Motivação")
	played = play_friendly(522, 300, 500, 100)
	game = played[0]
	check(played[1]["friendlies"][0]["result"] == FightRules.Y_WINS and played[1]["friendlies"][0]["payout"] == 0,
		"a defeat pays nothing")
	check(game.money == played[2] - 100 - meal, "a defeat loses the bet (meal and gasto administrativo as in the draw)")
	check(game.dragons[0].motivation == -6, "a defeat gives −6, after the decay (got %d)" % game.dragons[0].motivation)
	return true


func test_fight_choice_starts_free_and_open_and_stays_until_changed() -> bool:
	var played := play_friendly(540, 500, 300, 100)
	var game: Game = played[0]
	var dragon: Dragon = game.dragons[0]
	check(dragon.focus == Duelist.FREE and dragon.guard == Duelist.OPEN, "the 1st fight uses Livre and Aberta")
	check(game.set_fight_choice(dragon.id, Duelist.FIRE, Duelist.BITE) == "", "the player chooses Foco Fogo and Guarda Mordida")
	advance_to(game, 11)
	game.enter_friendly(dragon.id, 100)
	game.advance_week()
	check(dragon.focus == Duelist.FIRE and dragon.guard == Duelist.BITE, "with no change, the next fight repeats the choice")
	var duelist := dragon.duelist()
	check(duelist.focus == Duelist.FIRE and duelist.guard == Duelist.BITE, "the fight values carry the choice")
	return true


func test_fight_choice_refuses_values_out_of_the_lists() -> bool:
	var game := game_with_dragon(541)
	var dragon: Dragon = game.dragons[0]
	check(game.set_fight_choice(dragon.id, 4, Duelist.OPEN) != "", "a Foco out of the list is refused")
	check(game.set_fight_choice(dragon.id, Duelist.FREE, -1) != "", "a Guarda out of the list is refused")
	check(game.set_fight_choice(999999, Duelist.FREE, Duelist.OPEN) != "", "a dragon not in the ranch is refused")
	check(dragon.focus == Duelist.FREE and dragon.guard == Duelist.OPEN, "a refusal changes nothing")
	return true


## The Rival hits with Golpe (a Teimoso: its highest stat). With all stats 520, the dragon loses with
## Aberta (Rounds2die 14.3 against 15.3) and wins with Guarda Golpe (16.8 against 15.3). The Guarda Golpe
## of the Rival (the first of the 520s of the dragon) does not change the damage of a dragon with Livre:
## (42 + 57 + 57) / 3 = 52, as with Aberta.
func make_golpe_rival(rival: Rival) -> void:
	rival.genome = Genome.parse("")
	rival.stats.assign([800, 300, 300, 500, 500, 500])
	rival.temperament = RivalChoice.STUBBORN


func test_guard_of_the_player_changes_the_friendly_the_championship_and_the_imperial() -> bool:
	for guard: int in [Duelist.OPEN, Duelist.STRIKE]:
		var expected := FightRules.X_WINS if guard == Duelist.STRIKE else FightRules.Y_WINS
		var game := game_with_friendly_world(542, 520, [[["", 300]]], [])
		make_golpe_rival(game.championship.rivals[east_rival(game, 0, 0)])
		game.dragons[0].genome = Genome.parse("")
		advance_to(game, 9)
		game.enter_friendly(game.dragons[0].id, 100)
		check(game.set_fight_choice(game.dragons[0].id, Duelist.FREE, guard) == "", "the choice is accepted")
		var result: int = game.advance_week()["friendlies"][0]["result"]
		check(result == expected, "Amistoso, Guarda %d: result %d (got %d)" % [guard, expected, result])

		game = game_in_championship(543, all_stats(520))
		game.dragons[0].genome = Genome.parse("")
		game.enter_championship(game.dragons[0].id)
		advance_to(game, 13)
		make_golpe_rival(game.championship.rivals[game.championship_match()["opponent"]])
		game.set_fight_choice(game.dragons[0].id, Duelist.FREE, guard)
		result = game.advance_week()["championship_matches"][0]["result"]
		check(result == expected, "Campeonato, Guarda %d: result %d (got %d)" % [guard, expected, result])

		game = game_in_imperial(544, all_stats(520))
		game.dragons[0].genome = Genome.parse("")
		advance_to(game, 53)
		make_golpe_rival(game.championship.rivals[game.imperial_match()["opponent"]])
		game.dragons[0].fatigue = 0
		game.dragons[0].tension = 0
		game.set_fight_choice(game.dragons[0].id, Duelist.FREE, guard)
		result = game.advance_week()["imperial_matches"][0]["result"]
		check(result == expected, "Torneio Imperial, Guarda %d: result %d (got %d)" % [guard, expected, result])
	return true


func test_save_keeps_the_fight_choice() -> bool:
	var game := game_with_dragon(545)
	var dragon: Dragon = game.dragons[0]
	game.set_fight_choice(dragon.id, Duelist.BITE, Duelist.FIRE)
	var data := SaveFormat.make(game, {})
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a save with a choice opens")
	var loaded: Dragon = Game.from_dict(parsed["data"]["game"], load_rules()).dragons[0]
	check(loaded.focus == Duelist.BITE and loaded.guard == Duelist.FIRE, "the Foco and the Guarda survive the save")
	data["game"]["dragons"][0]["focus"] = 4
	check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "a Foco out of the list is invalid")
	data["game"]["dragons"][0]["focus"] = Duelist.BITE
	data["game"]["dragons"][0].erase("guard")
	check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "a dragon with no Guarda is invalid")
	return true


func test_version_8_save_gets_free_and_open() -> bool:
	check(SaveFormat.CURRENT_VERSION >= 9, "the Foco and the Guarda change the save version")
	var game := game_with_dragon(546)
	game.set_fight_choice(game.dragons[0].id, Duelist.BITE, Duelist.FIRE)
	var data := SaveFormat.make(game, {})
	data["save_version"] = 8
	data["game"]["dragons"][0].erase("focus")
	data["game"]["dragons"][0].erase("guard")
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 8 save opens")
	var loaded: Dragon = Game.from_dict(parsed["data"]["game"], load_rules()).dragons[0]
	check(loaded.focus == Duelist.FREE and loaded.guard == Duelist.OPEN, "the migration gives Livre and Aberta")
	return true


func test_friendly_goes_in_the_history_of_the_2_dragons() -> bool:
	var game := game_with_friendly_world(560, 520, [[["", 300]]], [])
	var rival: Rival = game.championship.rivals[east_rival(game, 0, 0)]
	make_golpe_rival(rival)
	advance_to(game, 9)
	var dragon: Dragon = game.dragons[0]
	game.enter_friendly(dragon.id, 100)
	game.set_fight_choice(dragon.id, Duelist.FIRE, Duelist.STRIKE)
	var result: int = game.advance_week()["friendlies"][0]["result"]
	check(dragon.history.recent == [{"opponent": rival.name, "focus": Duelist.FIRE, "guard": Duelist.STRIKE,
		"attacks": [Duelist.FIRE], "result": result}], "the dragon keeps the fight (got %s)" % [dragon.history.recent])
	# The Rival is a Teimoso: Foco Golpe, its highest stat; Guarda Golpe, the first of the 520s of the dragon.
	check(rival.history.recent == [{"opponent": dragon.name, "focus": Duelist.STRIKE, "guard": Duelist.STRIKE,
		"attacks": [Duelist.STRIKE], "result": -result}], "the Rival keeps the fight (got %s)" % [rival.history.recent])
	check(dragon.history.focus_counts == [0, 0, 1, 0] and dragon.history.guard_counts == [1, 0, 0, 0],
		"the dragon counts its Foco and its Guarda")
	check(rival.history.focus_counts == [1, 0, 0, 0] and rival.history.guard_counts == [1, 0, 0, 0],
		"the Rival counts its Foco and its Guarda")
	return true


## The last fight in the history of this Rival or dragon.
func last_fight(history: FightHistory) -> Dictionary:
	return history.recent[0] if not history.recent.is_empty() else {}


func test_championship_and_imperial_fights_go_in_the_history_also_between_rivals() -> bool:
	var game := game_in_championship(561, all_stats(520))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	var rival: Rival = game.championship.rivals[game.championship_match()["opponent"]]
	game.set_fight_choice(dragon.id, Duelist.BITE, Duelist.FIRE)
	var result: int = game.advance_week()["championship_matches"][0]["result"]
	check(last_fight(dragon.history) == {"opponent": rival.name, "focus": Duelist.BITE, "guard": Duelist.FIRE,
		"attacks": [Duelist.BITE], "result": result}, "Campeonato: the dragon keeps the fight (got %s)" % [last_fight(dragon.history)])
	check(last_fight(rival.history).get("opponent") == dragon.name and last_fight(rival.history).get("result") == -result,
		"Campeonato: the Rival keeps the fight against the dragon")
	var bout: Dictionary = game.championship.results.filter(func(played: Dictionary) -> bool:
		return played["a"] != Championship.PLAYER and played["b"] != Championship.PLAYER)[-1]
	var a: Rival = game.championship.rivals[bout["a"]]
	var b: Rival = game.championship.rivals[bout["b"]]
	check(last_fight(a.history).get("opponent") == b.name and last_fight(a.history).get("result") == bout["result"]
		and last_fight(b.history).get("opponent") == a.name and last_fight(b.history).get("result") == -bout["result"],
		"Campeonato: a fight between 2 Rivais goes in the 2 histories")

	game = game_in_imperial(562, all_stats(520))
	dragon = game.dragons[0]
	advance_to(game, 53)
	rival = game.championship.rivals[game.imperial_match()["opponent"]]
	result = game.advance_week()["imperial_matches"][0]["result"]
	check(last_fight(dragon.history).get("opponent") == rival.name and last_fight(dragon.history).get("result") == result,
		"Torneio Imperial: the dragon keeps the fight")
	check(last_fight(rival.history).get("opponent") == dragon.name, "Torneio Imperial: the Rival keeps the fight")
	for imperial_bout: Dictionary in game.imperial.results:
		if imperial_bout["a"] != Championship.PLAYER and imperial_bout["b"] != Championship.PLAYER:
			a = game.championship.rivals[imperial_bout["a"]]
			b = game.championship.rivals[imperial_bout["b"]]
			check(last_fight(a.history).get("opponent") == b.name and last_fight(b.history).get("opponent") == a.name,
				"Torneio Imperial: a fight between 2 Rivais goes in the 2 histories")
	return true


func test_defeat_by_walkover_does_not_go_in_the_history() -> bool:
	var game := game_in_championship(563, all_stats(520))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	var rival: Rival = game.championship.rivals[game.championship_match()["opponent"]]
	var rival_fights := rival.history.recent.duplicate()
	var rival_counts := rival.history.focus_counts.duplicate()
	without_motivation_decay(game)
	dragon.motivation = -100
	check(game.advance_week()["championship_matches"][0]["walkover"], "the match is a W.O.")
	check(dragon.history.recent.is_empty() and dragon.history.focus_counts == [0, 0, 0, 0], "the W.O. is not in the history of the dragon")
	check(rival.history.recent == rival_fights and rival.history.focus_counts == rival_counts,
		"the W.O. is not in the history of the Rival")
	return true


func test_history_keeps_5_fights_and_the_counts_restart_in_week_1() -> bool:
	var game := game_in_championship(564, all_stats(520))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 30)
	var id: int = game.championship.tables[0][0].filter(func(label: int) -> bool: return label != Championship.PLAYER)[0]
	var rival: Rival = game.championship.rivals[id]
	var fights := 0
	for bout: Dictionary in game.championship.results + game.imperial.results:
		if bout["a"] == id or bout["b"] == id:
			fights += 1
	var counted := func(counts: Array[int]) -> int: return counts.reduce(func(sum: int, n: int) -> int: return sum + n, 0)
	check(fights > 5 and rival.history.recent.size() == 5,
		"the history keeps the last 5 fights (%d fights, got %d)" % [fights, rival.history.recent.size()])
	check(counted.call(rival.history.focus_counts) == fights and counted.call(rival.history.guard_counts) == fights,
		"the counts have every fight of the season")
	check(counted.call(dragon.history.focus_counts) > 5, "the dragon counts its matches")
	advance_to(game, 53)
	check(rival.history.focus_counts == [0, 0, 0, 0] and rival.history.guard_counts == [0, 0, 0, 0],
		"the counts of the Rival restart in week 1")
	check(dragon.history.focus_counts == [0, 0, 0, 0] and dragon.history.guard_counts == [0, 0, 0, 0],
		"the counts of the dragon restart in week 1")
	check(rival.history.recent.size() == 5 and dragon.history.recent.size() == 5,
		"the last fights stay in week 1")
	return true


func test_save_keeps_the_history_of_the_dragons_and_the_rivals() -> bool:
	var game := game_in_championship(565, all_stats(520))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	game.set_fight_choice(dragon.id, Duelist.BITE, Duelist.FIRE)
	advance_to(game, 20)
	var data := SaveFormat.make(game, {})
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a save with histories opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	var loaded_dragon: Dragon = loaded.dragons[0]
	check(loaded_dragon.history.recent == dragon.history.recent and loaded_dragon.history.focus_counts == dragon.history.focus_counts
		and loaded_dragon.history.guard_counts == dragon.history.guard_counts, "the history of the dragon survives the save")
	var all_same := true
	for id: int in game.championship.rivals:
		var history: FightHistory = game.championship.rivals[id].history
		var loaded_history: FightHistory = loaded.championship.rivals[id].history
		all_same = all_same and loaded_history.recent == history.recent and loaded_history.focus_counts == history.focus_counts \
			and loaded_history.guard_counts == history.guard_counts
	check(all_same, "the histories of the Rivais survive the save")
	check(loaded_dragon.history.recent[0]["result"] is int and loaded_dragon.history.recent[0]["attacks"][0] is int,
		"the numbers of the history are whole numbers after the save")
	data["game"]["dragons"][0]["history"]["recent"][0].erase("guard")
	check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "a fight with no Guarda is invalid")
	data = SaveFormat.make(game, {})
	data["game"]["championship"]["rivals"][0]["history"]["focus_counts"] = [0, 0, 0]
	check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "counts with no Livre are invalid")
	data = SaveFormat.make(game, {})
	data["game"]["dragons"][0].erase("history")
	check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "a dragon with no history is invalid")
	return true


func test_version_9_save_gets_an_empty_history() -> bool:
	check(SaveFormat.CURRENT_VERSION >= 10, "the history changes the save version")
	var game := game_in_championship(566, all_stats(520))
	game.enter_championship(game.dragons[0].id)
	advance_to(game, 20)
	var data := SaveFormat.make(game, {})
	data["save_version"] = 9
	data["game"]["dragons"][0].erase("history")
	for rival: Dictionary in data["game"]["championship"]["rivals"]:
		rival.erase("history")
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 9 save opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.dragons[0].history.recent.is_empty() and loaded.dragons[0].history.focus_counts == [0, 0, 0, 0]
		and loaded.dragons[0].history.guard_counts == [0, 0, 0, 0], "the dragon gets an empty history")
	check(loaded.championship.rivals.values().all(func(rival: Rival) -> bool:
		return rival.history.recent.is_empty() and rival.history.focus_counts == [0, 0, 0, 0]), "the Rivais get an empty history")
	return true


## A duelist for the choice of the Rival: Golpe, Mordida, Fogo, then 100s, and the resistances.
func chooser(attacks: Array[int], resistances: Array[float] = [1.0, 1.0, 1.0]) -> Duelist:
	var stats: Array[int] = attacks.duplicate()
	stats.append_array([100, 100, 100])
	return Duelist.new(stats, resistances, 75)


## A fight of the history with this Foco, Guarda and attacks of the highest chance.
func past_fight(focus: int, guard: int, attacks: Array) -> Dictionary:
	return {"opponent": "X", "focus": focus, "guard": guard, "attacks": attacks, "result": FightRules.DRAW}


func test_stubborn_rival_focuses_its_highest_stat_and_guards_the_highest_stat_of_the_opponent() -> bool:
	var me := chooser([300, 500, 400])
	var opponent := chooser([200, 100, 600], [0.5, 2.0, 2.0])
	# Its history and the resistances of the opponent change nothing.
	var fights: Array[Dictionary] = [past_fight(Duelist.STRIKE, Duelist.FIRE, [Duelist.STRIKE])]
	check(RivalChoice.choose(RivalChoice.STUBBORN, me, opponent, fights, 1, fight_balance()) == [Duelist.BITE, Duelist.FIRE],
		"Teimoso: Foco Mordida (its 500), Guarda Fogo (the 600 of the opponent)")
	return true


func test_studious_rival_focuses_the_highest_damage_and_guards_the_most_used_focus() -> bool:
	var me := chooser([300, 500, 400])
	# Damage without Guarda: Golpe 300 × 2.0 = 60, Mordida 500 × 0.5 = 25, Fogo 400 × 1.0 = 40. The Guarda
	# Golpe of the opponent in the history does not count.
	var opponent := chooser([600, 100, 200], [2.0, 0.5, 1.0])
	opponent.guard = Duelist.STRIKE
	var fights: Array[Dictionary] = [past_fight(Duelist.FIRE, Duelist.STRIKE, [Duelist.FIRE]),
		past_fight(Duelist.FIRE, Duelist.STRIKE, [Duelist.FIRE]), past_fight(Duelist.BITE, Duelist.OPEN, [Duelist.BITE]),
		past_fight(Duelist.BITE, Duelist.OPEN, [Duelist.BITE]), past_fight(Duelist.BITE, Duelist.OPEN, [Duelist.BITE])]
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, fights, 1, fight_balance()) == [Duelist.STRIKE, Duelist.FIRE],
		"Estudioso: Foco Golpe (damage 60), Guarda Fogo (2 of the last 3 fights; the older Mordidas do not count)")
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, [] as Array[Dictionary], 1, fight_balance()) == [Duelist.STRIKE, Duelist.STRIKE],
		"Estudioso with no fights of the opponent: the Guarda of the Teimoso (its 600 of Golpe)")
	return true


func test_studious_rival_counts_each_attack_of_a_free_fight_and_breaks_a_tie_by_the_last() -> bool:
	var me := chooser([300, 300, 300])
	var opponent := chooser([100, 100, 100])
	# Livre with Mordida and Fogo tied: 1 for each. Mordida 2, Fogo 1.
	var fights: Array[Dictionary] = [past_fight(Duelist.FREE, Duelist.OPEN, [Duelist.BITE, Duelist.FIRE]),
		past_fight(Duelist.BITE, Duelist.OPEN, [Duelist.BITE]), past_fight(Duelist.STRIKE, Duelist.OPEN, [Duelist.STRIKE])]
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, fights, 1, fight_balance())[1] == Duelist.BITE,
		"each tied attack of a Livre fight counts 1")
	# Golpe 1, Mordida 1, Fogo 1: the last Foco (Fogo) wins the tie.
	fights = [past_fight(Duelist.FIRE, Duelist.OPEN, [Duelist.FIRE]), past_fight(Duelist.BITE, Duelist.OPEN, [Duelist.BITE]),
		past_fight(Duelist.STRIKE, Duelist.OPEN, [Duelist.STRIKE])]
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, fights, 1, fight_balance())[1] == Duelist.FIRE, "a tie goes to the last Foco")
	# Mordida and Fogo tied in the same last fight (Livre): the first in the order Golpe, Mordida, Fogo.
	fights = [past_fight(Duelist.FREE, Duelist.OPEN, [Duelist.BITE, Duelist.FIRE])]
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, fights, 1, fight_balance())[1] == Duelist.BITE,
		"a tie in the same fight goes to the first in the order Golpe, Mordida, Fogo")
	# A Foco fight with all chances equal (Inteligência 0) counts only its Foco.
	fights = [past_fight(Duelist.FIRE, Duelist.OPEN, [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE])]
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, fights, 1, fight_balance())[1] == Duelist.FIRE, "a Foco fight counts its Foco")
	return true


func test_clever_rival_focuses_the_2nd_damage_when_the_opponent_guards_the_1st() -> bool:
	# Damage: Golpe 60, Mordida 25, Fogo 40. The opponent uses Foco Mordida.
	var me := chooser([300, 500, 400])
	var opponent := chooser([600, 100, 200], [2.0, 0.5, 1.0])
	var fights: Array[Dictionary] = [past_fight(Duelist.BITE, Duelist.STRIKE, [Duelist.BITE]),
		past_fight(Duelist.BITE, Duelist.OPEN, [Duelist.BITE]), past_fight(Duelist.BITE, Duelist.STRIKE, [Duelist.BITE])]
	check(RivalChoice.choose(RivalChoice.CLEVER, me, opponent, fights, 1, fight_balance()) == [Duelist.FIRE, Duelist.BITE],
		"Esperto: Guarda Golpe in 2 of the last 3 fights, so Foco Fogo (the 2nd damage), Guarda Mordida")
	check(RivalChoice.choose(RivalChoice.STUDIOUS, me, opponent, fights, 1, fight_balance()) == [Duelist.STRIKE, Duelist.BITE],
		"the Estudioso does not look at the Guarda")
	fights[0]["guard"] = Duelist.FIRE
	check(RivalChoice.choose(RivalChoice.CLEVER, me, opponent, fights, 1, fight_balance()) == [Duelist.STRIKE, Duelist.BITE],
		"Esperto: Guarda Golpe in 1 of the last 3 fights, so Foco Golpe")
	fights.push_front(past_fight(Duelist.BITE, Duelist.STRIKE, [Duelist.BITE]))
	fights.push_front(past_fight(Duelist.BITE, Duelist.FIRE, [Duelist.BITE]))
	fights.push_front(past_fight(Duelist.BITE, Duelist.FIRE, [Duelist.BITE]))
	check(RivalChoice.choose(RivalChoice.CLEVER, me, opponent, fights, 1, fight_balance())[0] == Duelist.STRIKE,
		"Esperto: the older fights do not count")
	check(RivalChoice.choose(RivalChoice.CLEVER, me, opponent, [] as Array[Dictionary], 1, fight_balance()) == [Duelist.STRIKE, Duelist.STRIKE],
		"Esperto with no fights of the opponent: Foco Golpe, the Guarda of the Teimoso")
	return true


func test_unpredictable_rival_rolls_focus_and_guard_by_the_seed() -> bool:
	var me := chooser([300, 500, 400])
	var opponent := chooser([600, 100, 200])
	var seen := {}
	for choice_seed in 200:
		var choice := RivalChoice.choose(RivalChoice.UNPREDICTABLE, me, opponent, [] as Array[Dictionary], choice_seed, fight_balance())
		check(choice == RivalChoice.choose(RivalChoice.UNPREDICTABLE, me, opponent, [] as Array[Dictionary], choice_seed, fight_balance()),
			"the same seed gives the same choice")
		check(choice[0] in [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE] and choice[1] in [Duelist.STRIKE, Duelist.BITE, Duelist.FIRE],
			"Foco and Guarda are among the 3 attacks (no Livre, no Aberta)")
		seen[choice] = true
	check(seen.size() == 9, "every pair of Foco and Guarda comes out (got %d)" % seen.size())
	return true


func test_rival_gets_a_temperament_by_its_seed_at_birth() -> bool:
	var game := game_in_championship(570, all_stats(520))
	var temperaments := {}
	var seen := {}
	for id: int in game.championship.rivals:
		temperaments[id] = game.championship.rivals[id].temperament
		seen[temperaments[id]] = true
	check(seen.keys().all(func(temperament: int) -> bool: return temperament in range(4)) and seen.size() == 4,
		"the 4 temperaments come out (got %s)" % [seen.keys()])
	var again := game_in_championship(570, all_stats(520))
	check(temperaments.keys().all(func(id: int) -> bool: return again.championship.rivals[id].temperament == temperaments[id]),
		"the same seed gives the same temperaments")
	advance_to(game, 53)
	check(temperaments.keys().all(func(id: int) -> bool:
		return not game.championship.rivals.has(id) or game.championship.rivals[id].temperament == temperaments[id]),
		"the temperament does not change")
	return true


func test_rivals_choose_by_temperament_in_every_competition() -> bool:
	# Amistoso: the Rival hits hardest with Golpe; the dragon has its highest stat in Fogo.
	for temperament: int in [RivalChoice.STUBBORN, RivalChoice.STUDIOUS]:
		var game := game_with_friendly_world(571, 520, [[["", 300]]], [])
		var rival: Rival = game.championship.rivals[east_rival(game, 0, 0)]
		make_golpe_rival(rival)
		rival.temperament = temperament
		var dragon: Dragon = game.dragons[0]
		dragon.stats[Duelist.FIRE] = 600
		advance_to(game, 9)
		game.enter_friendly(dragon.id, 100)
		game.set_fight_choice(dragon.id, Duelist.BITE, Duelist.OPEN)
		game.advance_week()
		check(last_fight(rival.history).get("focus") == Duelist.STRIKE and last_fight(rival.history).get("guard") == Duelist.FIRE,
			"Amistoso, %s: Foco Golpe, Guarda Fogo, not the Foco Mordida of the player (got %s)" % [
				RivalChoice.NAMES[temperament], last_fight(rival.history)])

	# Campeonato: no Rival fights with Livre or Aberta, and the Teimosos follow their rule.
	var world := game_in_championship(572, all_stats(520))
	advance_to(world, 14)
	var bouts := world.championship.results.filter(func(bout: Dictionary) -> bool:
		return bout["week"] == 13 and bout["a"] != Championship.PLAYER and bout["b"] != Championship.PLAYER)
	check(not bouts.is_empty(), "week 13 has matches between Rivais")
	for bout: Dictionary in bouts:
		for side: Array in [[bout["a"], bout["b"]], [bout["b"], bout["a"]]]:
			var me: Rival = world.championship.rivals[side[0]]
			var opponent: Rival = world.championship.rivals[side[1]]
			var fight := last_fight(me.history)
			check(fight["focus"] != Duelist.FREE and fight["guard"] != Duelist.OPEN, "Campeonato: a Rival chooses an attack")
			if me.temperament == RivalChoice.STUBBORN:
				check(me.stats[fight["focus"]] == me.stats.slice(0, 3).max()
					and opponent.stats[fight["guard"]] == opponent.stats.slice(0, 3).max(), "Campeonato: the Teimoso follows its rule")

	var imperial := game_in_imperial(573, all_stats(520))
	advance_to(imperial, 54)
	for bout: Dictionary in imperial.imperial.results:
		for id: int in [bout["a"], bout["b"]]:
			if id != Championship.PLAYER:
				var fight := last_fight(imperial.championship.rivals[id].history)
				check(fight["focus"] != Duelist.FREE and fight["guard"] != Duelist.OPEN, "Torneio Imperial: a Rival chooses an attack")
	return true


func test_rival_chooses_with_the_history_until_the_week_before() -> bool:
	# In week 17 the Rival of the Amistoso also plays the Campeonato. Its opponent there, an Estudioso,
	# sees only its Foco Fogo of the weeks before, not the Foco Golpe of the Amistoso of this week.
	var pair := game_with_pair(528)
	var game: Game = pair[0]
	var dragon: Dragon = pair[1]
	game.create_world()
	advance_to(game, 17)
	game.money = 1000
	game.enter_friendly(dragon.id, 10)
	var rival: Rival = game.friendly_opponent(dragon.id)
	for other: Rival in game.championship.rivals.values():
		other.temperament = RivalChoice.STUDIOUS
	rival.temperament = RivalChoice.STUBBORN
	rival.stats[Duelist.STRIKE] = rival.stats.max() + 100
	rival.history.recent.assign([past_fight(Duelist.FIRE, Duelist.OPEN, [Duelist.FIRE])])
	game.advance_week()
	check(last_fight(rival.history).get("focus") == Duelist.STRIKE, "the Rival used Foco Golpe this week")
	var bout: Dictionary = game.championship.results.filter(func(played: Dictionary) -> bool:
		return played["week"] == 17 and (played["a"] == rival.id or played["b"] == rival.id))[0]
	var opponent: Rival = game.championship.rivals[bout["b"] if bout["a"] == rival.id else bout["a"]]
	check(last_fight(opponent.history).get("guard") == Duelist.FIRE,
		"the Estudioso guards against Fogo (got %s)" % [last_fight(opponent.history)])
	return true


func test_save_keeps_the_temperament_of_the_rivals() -> bool:
	var game := game_in_championship(574, all_stats(520))
	var rival: Rival = game.championship.rivals.values()[0]
	rival.temperament = RivalChoice.UNPREDICTABLE if rival.temperament != RivalChoice.UNPREDICTABLE else RivalChoice.CLEVER
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(game.championship.rivals.keys().all(func(id: int) -> bool:
		return loaded.championship.rivals[id].temperament == game.championship.rivals[id].temperament), "the temperaments survive the save")
	var data := SaveFormat.make(game, {})
	data["game"]["championship"]["rivals"][0]["temperament"] = 4
	check(SaveFormat.parse(JSON.stringify(data))["status"] == SaveFormat.Status.INVALID, "an unknown temperament is invalid")
	return true


func test_version_10_save_gets_the_temperament_of_each_rival_by_its_seed() -> bool:
	check(SaveFormat.CURRENT_VERSION >= 11, "the temperament changes the save version")
	var game := game_in_championship(575, all_stats(520))
	var data := SaveFormat.make(game, {})
	data["save_version"] = 10
	for rival: Dictionary in data["game"]["championship"]["rivals"]:
		rival.erase("temperament")
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 10 save opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	# The seed of each Rival gives the temperament it got at birth.
	check(game.championship.rivals.keys().all(func(id: int) -> bool:
		return loaded.championship.rivals[id].temperament == game.championship.rivals[id].temperament),
		"each Rival gets the temperament of its seed")
	return true


func test_friendly_fight_uses_the_fatigue_before_the_match() -> bool:
	# Fadiga 100 takes 20% of Velocidade and Precisão: the dragon that wins at Fadiga 0 does not win.
	var game := game_with_friendly_world(523, 500, [[["", 480]]], [])
	advance_to(game, 9)
	game.set_routine(game.dragons[0].id, [GOLPE_TRAINING] as Array[int], [] as Array[Dictionary])
	game.dragons[0].fatigue = 100
	game.enter_friendly(game.dragons[0].id, 10)
	check(game.advance_week()["friendlies"][0]["result"] != FightRules.X_WINS, "the Fadiga lowers the fight stats")
	return true


func test_friendly_entry_refusals() -> bool:
	var game := game_with_friendly_world(524, 500, [[["", 400]]], [])
	var dragon: Dragon = game.dragons[0]
	advance_to(game, 9)
	var money := game.money
	check(game.enter_friendly(dragon.id, 0) != "", "the bet is at least 1")
	check(game.enter_friendly(dragon.id, money + 1) != "", "the bet is at most all the money")
	check(game.enter_friendly(999, 10) != "", "a dragon not in the ranch cannot play")
	check(game.money == money and game.friendlies.is_empty(), "a refusal pays nothing")
	check(game.enter_friendly(dragon.id, money) == "" and game.money == 0, "the bet can be all the money")
	var empty := game_with_friendly_world(525, 500, [], [])
	advance_to(empty, 9)
	check(empty.enter_friendly(empty.dragons[0].id, 10) != "", "with no Rival in the Leste there is no Amistoso")
	return true


func test_refusal_turns_a_friendly_into_a_defeat_by_walkover() -> bool:
	var game := game_with_friendly_world(526, 999, [[["", 100]]], [])
	advance_to(game, 9)
	var dragon: Dragon = game.dragons[0]
	var money := game.money
	check(game.enter_friendly(dragon.id, 100) == "", "the dragon enters the Amistoso")
	without_motivation_decay(game)
	dragon.motivation = -100
	var report := game.advance_week()
	check(report["refusals"] == [dragon.id] and actions_of(report) == [Routine.REST], "the dragon rests by force")
	check(report["friendlies"] == [{"dragon": dragon.id, "rival": east_rival(game, 0, 0), "bet": 100,
		"result": FightRules.Y_WINS, "payout": 0, "walkover": true}], "a defeat by W.O. (got %s)" % [report["friendlies"]])
	check(game.money == money - 100 - game.rules.state_rules.meal_costs[dragon.routine.default_meal] - report["admin_fee"], "the bet is lost")
	check(dragon.encounters.is_empty(), "there is no fight")
	check(game.friendlies.is_empty(), "the Amistoso goes away")
	return true


func test_1_competition_per_dragon_per_week() -> bool:
	var game := game_in_championship(527, all_stats(100))
	var father: Dragon = game.dragons[0]
	var mother := add_twin(game)
	var other := add_twin(game)
	father.sex = Dragon.Sex.MALE
	mother.sex = Dragon.Sex.FEMALE
	advance_to(game, 9)
	check(game.conceive(father.id, mother.id) == "", "a conception in week 9")
	check(game.enter_friendly(father.id, 10) == "", "a dragon with a conception can play the Amistoso")
	game.conceptions.clear()
	check(game.enter_championship(father.id) == "", "the father enters the Campeonato")
	advance_to(game, 17)
	check(game.enter_friendly(father.id, 10) != "", "a dragon with a match of the Campeonato this week cannot play the Amistoso")
	check(game.enter_friendly(mother.id, 10) == "", "the mother enters the Amistoso")
	check(game.enter_friendly(mother.id, 10) != "", "a dragon plays 1 Amistoso per week")
	check(game.enter_friendly(other.id, 10) == "", "2 dragons can play an Amistoso in the same week")
	var report := game.advance_week()
	check(report["friendlies"].size() == 2
		and report["championship_matches"].size() == 1, "the match and the 2 Amistosos are played")
	return true


func test_rival_plays_the_friendly_and_the_championship_in_the_same_week() -> bool:
	var pair := game_with_pair(528)
	var game: Game = pair[0]
	var dragon: Dragon = pair[1]
	game.create_world()
	advance_to(game, 17)
	game.money = 1000
	check(game.enter_friendly(dragon.id, 10) == "", "week 17 has an Amistoso")
	var rival := game.friendly_opponent(dragon.id).id
	var report := game.advance_week()
	check(report["friendlies"].size() == 1 and report["friendlies"][0]["rival"] == rival, "the Rival plays the Amistoso")
	check(game.championship.results.any(func(bout: Dictionary) -> bool:
		return bout["week"] == 17 and (bout["a"] == rival or bout["b"] == rival)), "and its match of the Campeonato")
	return true


func test_sale_gives_the_bet_of_the_friendly_back() -> bool:
	var pair := game_with_pair(529)
	var game: Game = pair[0]
	var dragon: Dragon = pair[1]
	game.create_world()
	game.money = 1000
	game.enter_friendly(dragon.id, 300)
	var price := game.dragon_sale_price(dragon)
	check(game.sell_dragon(dragon.id) == "", "the dragon is sold")
	check(game.money == 1000 + price and game.friendlies.is_empty(), "the bet comes back and the Amistoso goes away")
	return true


func test_save_keeps_the_friendlies_and_the_friendly_report() -> bool:
	var played := play_friendly(530, 500, 300, 100)
	var game: Game = played[0]
	var report: Dictionary = played[1]
	advance_to(game, 11)
	game.enter_friendly(game.dragons[0].id, 50)
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, report)))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with an Amistoso opens")
	check(Game.report_error(parsed["data"]["report"]) == "", "the report with an Amistoso is valid")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict() and loaded.friendlies == game.friendlies, "the Amistoso of the week survives the save")
	check(loaded.advance_week()["friendlies"] == game.advance_week()["friendlies"], "the loaded game plays the same Amistoso")
	var broken: Dictionary = parsed["data"]["game"].duplicate(true)
	broken["friendlies"][0].erase("bet")
	check(Game.dict_error(broken) != "", "an Amistoso with no bet is detected")
	var broken_report: Dictionary = parsed["data"]["report"].duplicate(true)
	broken_report["friendlies"][0].erase("payout")
	check(Game.report_error(broken_report) != "", "an Amistoso result with no payout is detected")
	return true


func test_friendly_is_marked_early_and_the_opponent_is_chosen_in_its_week() -> bool:
	# The dragon: Vitalidade 500. Rivais 400 (distance 0.2) and 700 (0.4): the probable opponent is 400.
	var game := game_with_friendly_world(531, 500, [[["", 400], ["", 700]]], [])
	var dragon: Dragon = game.dragons[0]
	var money := game.money
	check(not game.is_friendly_week() and game.next_friendly_week() == 9, "in week 5 the next Amistoso is week 9")
	check(game.enter_friendly(dragon.id, 100) == "", "week 5 marks the Amistoso of week 9")
	check(game.money == money - 100, "the bet is paid at the mark")
	check(not game.friendly_of(dragon.id).has("rival"), "the opponent is not chosen before the week of the Amistoso")
	check(game.friendly_opponent(dragon.id).id == east_rival(game, 0, 0), "the probable opponent is the closest now")
	var report := game.advance_week()
	check(report["friendlies"].is_empty() and game.friendly_of(dragon.id)["bet"] == 100,
		"the mark waits for its week")
	advance_to(game, 8)
	dragon.stats.assign(all_stats(650))
	advance_to(game, 9)
	check(game.friendly_of(dragon.id).get("rival") == east_rival(game, 0, 1),
		"the opponent is chosen at the start of week 9, with the values of that week")
	dragon.stats.assign(all_stats(500))
	check(game.friendly_opponent(dragon.id).id == east_rival(game, 0, 0), "the probable opponent changes")
	report = game.advance_week()
	check(report["friendlies"].size() == 1 and report["friendlies"][0]["rival"] == east_rival(game, 0, 1),
		"the Amistoso is played against the opponent chosen at the start of the week")
	return true


func test_refusal_before_the_week_of_the_friendly_is_no_walkover() -> bool:
	var game := game_with_friendly_world(532, 999, [[["", 100]]], [])
	var dragon: Dragon = game.dragons[0]
	advance_to(game, 8)
	check(game.enter_friendly(dragon.id, 10) == "", "week 8 marks the Amistoso of week 9")
	dragon.motivation = -100
	check(game.advance_week()["refusals"] == [dragon.id], "the dragon refuses in week 8")
	var report := game.advance_week()
	check(report["friendlies"].size() == 1 and not report["friendlies"][0]["walkover"],
		"a refusal in week 8 is not a W.O. in the Amistoso of week 9")
	return true


func test_friendly_cancel_until_the_week_before_gives_the_bet_back() -> bool:
	var game := game_with_friendly_world(533, 500, [[["", 400]]], [])
	var dragon: Dragon = game.dragons[0]
	var money := game.money
	check(game.cancel_friendly(dragon.id) != "", "a dragon with no mark has nothing to cancel")
	check(game.enter_friendly(dragon.id, 100) == "" and game.cancel_friendly(dragon.id) == "",
		"week 5 cancels the mark")
	check(game.money == money and game.friendly_of(dragon.id).is_empty(), "the bet comes back")
	advance_to(game, 8)
	money = game.money
	check(game.enter_friendly(dragon.id, 100) == "" and game.cancel_friendly(dragon.id) == "",
		"week 8, the week before the Amistoso, cancels the mark")
	check(game.money == money, "the bet comes back in week 8")
	check(game.enter_friendly(dragon.id, 100) == "", "a new mark in week 8")
	game.advance_week()
	money = game.money
	check(game.cancel_friendly(dragon.id) != "", "the week of the Amistoso cannot cancel")
	check(game.money == money and not game.friendly_of(dragon.id).is_empty(), "the mark and the bet stay")
	return true


func test_death_before_the_friendly_gives_the_bet_back() -> bool:
	var marked := game_with_friendly_world(534, 500, [[["", 400]]], [])
	var unmarked := game_with_friendly_world(534, 500, [[["", 400]]], [])
	check(marked.enter_friendly(marked.dragons[0].id, 100) == "", "week 5 marks the Amistoso of week 9")
	for game: Game in [marked, unmarked]:
		advance_to(game, 7)
		game.dragons[0].age = game.rules.life_weeks - 1
		game.advance_week()
	check(marked.dragons.is_empty() and marked.friendlies.is_empty(), "the death cancels the mark")
	check(marked.money == unmarked.money, "the bet comes back (got %d, not %d)" % [marked.money, unmarked.money])
	return true


func test_friendly_mark_is_refused_with_a_match_in_the_week_of_the_friendly() -> bool:
	var game := game_in_championship(535, all_stats(100))
	var dragon: Dragon = game.dragons[0]
	var other := add_twin(game)
	game.enter_championship(dragon.id)
	advance_to(game, 16)
	check(game.championship_match().is_empty() and game.next_friendly_week() == 17,
		"week 16 has no match, and the next Amistoso is week 17, a week with a match")
	check("partida de competição" in game.enter_friendly(dragon.id, 10),
		"the entered dragon cannot mark the Amistoso of week 17")
	check(game.enter_friendly(other.id, 10) == "", "another dragon marks it")
	# The substitute of a dead entered dragon cannot be a dragon marked for a week with a match.
	game = game_in_championship(536, all_stats(100))
	dragon = game.dragons[0]
	other = add_twin(game)
	game.enter_championship(dragon.id)
	advance_to(game, 15)
	dragon.age = game.rules.life_weeks - 1
	game.advance_week()
	check(game.championship_entry["dragon"] == 0, "the entered dragon died in week 15")
	check(game.enter_friendly(other.id, 10) == "", "in week 16 the other dragon marks the Amistoso of week 17")
	check(game.enter_championship(other.id) != "", "a dragon marked for the Amistoso of week 17 is no substitute")
	check(game.cancel_friendly(other.id) == "" and game.enter_championship(other.id) == "",
		"after the cancel, it is the substitute")
	return true


func test_week_plan_shows_the_match_and_the_action_that_advance_week_plays() -> bool:
	var rest_at_45: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE,
		"threshold": 45, "action": Routine.REST}]
	var game := game_with_friendly_world(540, 500, [[["", 400]]], [])
	var dragon: Dragon = game.dragons[0]
	game.set_routine(dragon.id, [GOLPE_TRAINING], rest_at_45)
	advance_to(game, 9)
	dragon.fatigue = 40
	var plan := game.week_plan(dragon.id)
	check(plan["match"] == 0 and plan["action"] == GOLPE_TRAINING, "with no mark, no match and the list decides")
	check(game.enter_friendly(dragon.id, 10) == "", "the dragon marks the Amistoso of week 9")
	plan = game.week_plan(dragon.id)
	check(plan["match"] == Game.FRIENDLY and plan["action"] == GOLPE_TRAINING,
		"the routine reads Fadiga 40 of the start of the week, not the match (got %s)" % [plan])
	check(actions_of(game.advance_week()) == [GOLPE_TRAINING], "advance_week plays the same action")
	# A dragon with Motivação −100 at the start of the week refuses the action, and plays the match when the
	# Motivação is above −100 on Sunday.
	game = game_with_friendly_world(541, 500, [[["", 400]]], [])
	dragon = game.dragons[0]
	advance_to(game, 9)
	check(game.enter_friendly(dragon.id, 10) == "", "the dragon marks the Amistoso of week 9")
	dragon.motivation = -100
	plan = game.week_plan(dragon.id)
	check(plan["match"] == Game.FRIENDLY and plan["action"] == Routine.REST,
		"Motivação −100, then −96 on Sunday: a rest and the match (got %s)" % [plan])
	without_motivation_decay(game)
	plan = game.week_plan(dragon.id)
	check(plan["match"] == 0 and plan["action"] == Routine.REST, "Motivação −100 on Sunday: no match, a W.O. (got %s)" % [plan])
	return true


func test_week_plan_shows_the_state_the_match_uses() -> bool:
	var game := game_with_friendly_world(543, 500, [[["", 400]]], [])
	var dragon: Dragon = game.dragons[0]
	game.set_routine(dragon.id, [GOLPE_TRAINING], [])
	advance_to(game, 9)
	dragon.fatigue = 40
	dragon.tension = 20
	dragon.motivation = 10
	dragon.hunger = 0
	var plan := game.week_plan(dragon.id)
	check(plan["state"] == [40, 20, 10, 0], "the plan has the values of the start of the week (got %s)" % [plan["state"]])
	check(plan["match_state"] == [47, 22, 6, -1],
		"Fadiga 40 → 47, Tensão 20 → 22, Motivação 10 → 6, Fome 0 → −1 (got %s)" % [plan["match_state"]])
	game.advance_week()
	check([dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger] == [47, 22, 6, -1],
		"with no match, the week ends with the values of the plan")
	check(game.enter_friendly(dragon.id, 10) == "", "the dragon marks the Amistoso of week 11")
	advance_to(game, 11)
	plan = game.week_plan(dragon.id)
	var report := game.advance_week()
	var change: int = {FightRules.X_WINS: 9, FightRules.DRAW: 0, FightRules.Y_WINS: -6}[report["friendlies"][0]["result"]]
	check([dragon.fatigue, dragon.tension, dragon.motivation, dragon.hunger]
		== game.rules.state_rules.after_match(plan["match_state"], change),
		"after the match, the new values are the values of the plan + the effect of the match")
	return true


func test_no_valid_friendly_week_means_no_next_friendly() -> bool:
	for weeks: Array[int] in [[] as Array[int], [0, 53] as Array[int]]:
		var game := game_with_friendly_world(542, 500, [[["", 400]]], [])
		game.rules = game.rules.duplicate()
		game.rules.friendly_weeks = weeks
		check(game.next_friendly_week() == 0, "friendly weeks %s: no next Amistoso" % [weeks])
		check(game.enter_friendly(game.dragons[0].id, 10) != "", "friendly weeks %s: no mark" % [weeks])
	return true


func test_no_opponent_in_the_week_of_the_friendly_cancels_the_mark() -> bool:
	var marked := game_with_friendly_world(543, 500, [[["", 400]]], [])
	var unmarked := game_with_friendly_world(543, 500, [[["", 400]]], [])
	check(marked.enter_friendly(marked.dragons[0].id, 100) == "", "week 5 marks the Amistoso of week 9")
	for game: Game in [marked, unmarked]:
		advance_to(game, 8)
		game.championship.divisions[game.championship.rules.player_kingdom] = [[], [], []]
		game.advance_week()
	check(marked.week == 9 and marked.friendlies.is_empty(), "with no Rival in the Leste, the mark ends")
	check(marked.money == unmarked.money, "the bet comes back (got %d, not %d)" % [marked.money, unmarked.money])
	return true


func test_save_keeps_the_mark_and_a_confirmed_friendly_of_version_6_stays() -> bool:
	check(SaveFormat.CURRENT_VERSION >= 7, "the mark before the Amistoso changes the save version")
	var game := game_with_friendly_world(537, 500, [[["", 400], ["", 700]]], [])
	game.enter_friendly(game.dragons[0].id, 100)
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "a save with a mark and no opponent yet opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.to_dict() == game.to_dict() and loaded.friendlies == game.friendlies, "the mark survives the save")
	advance_to(game, 9)
	advance_to(loaded, 9)
	check(loaded.advance_week()["friendlies"] == game.advance_week()["friendlies"], "the loaded game plays the same Amistoso")
	# A version 6 save in week 9 with an Amistoso confirmed with its opponent.
	game = game_with_friendly_world(538, 500, [[["", 400], ["", 700]]], [])
	advance_to(game, 9)
	game.enter_friendly(game.dragons[0].id, 100)
	var data := SaveFormat.make(game, {})
	data["save_version"] = 6
	parsed = SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 6 save with a confirmed Amistoso opens")
	loaded = Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.friendlies == [{"dragon": game.dragons[0].id, "rival": east_rival(game, 0, 0), "bet": 100}],
		"the confirmed Amistoso keeps its opponent and its bet (got %s)" % [loaded.friendlies])
	return true


# --- Torneio Imperial (vault/llm/Torneio Imperial.md) ---

## A game in week 5 of year 1 with 1 dragon of age 75 and these stats, 10000 money, and a world of
## 4 kingdoms after 1 hidden season.
func game_in_world(game_seed: int, stats: Array[int]) -> Game:
	var game := game_with_fighter(game_seed, stats)
	game.rules = game.rules.duplicate()
	var rules: ChampionshipRules = game.rules.championship_rules.duplicate()
	rules.hidden_seasons = 1
	game.rules.championship_rules = rules
	game.championship = Championship.new(game.rules, game.game_seed)
	game.create_world()
	game.money = 10000
	return game


func test_filhote_is_refused_in_every_competition() -> bool:
	# The entry in the Campeonato, and the change of the entered dragon in the window.
	var game := game_in_championship(537, all_stats(100))
	var dragon: Dragon = game.dragons[0]
	var filhote := add_twin(game)
	filhote.age = 14
	var money := game.money
	check("filhote" in game.enter_championship(filhote.id) and game.championship_entry.is_empty() and game.money == money,
		"a Filhote cannot enter the Campeonato, and pays nothing")
	check(game.enter_championship(dragon.id) == "", "a dragon of 75 weeks enters")
	check("filhote" in game.enter_championship(filhote.id) and game.championship_entry["dragon"] == dragon.id,
		"in the window, a Filhote cannot take the place of the entered dragon")
	# The substitute in the Campeonato.
	advance_to(game, 15)
	dragon.age = game.rules.life_weeks - 1
	filhote.age = 10
	game.advance_week()
	check(game.championship_entry["dragon"] == 0, "the entered dragon died in week 15")
	check("filhote" in game.enter_championship(filhote.id) and game.championship_entry["dragon"] == 0,
		"a Filhote is no substitute in the Campeonato")
	filhote.age = 15
	check(game.enter_championship(filhote.id) == "", "a Jovem is the substitute")
	# The substitute in the Imperial.
	game = game_in_imperial(607, all_stats(999))
	dragon = game.dragons[0]
	filhote = add_twin(game)
	filhote.age = 10
	dragon.age = game.rules.life_weeks - 1
	game.advance_week()
	check(game.imperial_entry["dragon"] == 0, "the qualified dragon dies")
	check("filhote" in game.choose_imperial_substitute(filhote.id) and game.imperial_entry["dragon"] == 0,
		"a Filhote is no substitute in the Imperial")
	# The mark of the Amistoso: the age in the week of the Amistoso.
	game = game_with_friendly_world(526, 500, [[["", 400]]], [])
	dragon = game.dragons[0]
	advance_to(game, 9)
	var weeks_to_friendly := game.next_friendly_week() - game.week
	dragon.age = 14 - weeks_to_friendly
	money = game.money
	check("filhote" in game.enter_friendly(dragon.id, 10) and game.friendlies.is_empty() and game.money == money,
		"a dragon that is a Filhote in the week of the Amistoso cannot mark it")
	dragon.age = 15 - weeks_to_friendly
	check(game.enter_friendly(dragon.id, 10) == "", "a dragon that is a Jovem in the week of the Amistoso marks it")
	return true


func test_imperial_of_year_1_has_the_2_rivals_of_a_with_most_vitality() -> bool:
	var game := game_in_world(600, all_stats(100))
	var championship := game.championship
	check(game.imperial.year == 1, "the new world has the Imperial of year 1")
	var ok: bool = game.imperial.qualified.size() == 4
	for kingdom in 4:
		var by_vitality: Array = championship.divisions[kingdom][0].duplicate()
		by_vitality.sort_custom(func(x: int, y: int) -> bool:
			return FightRules.vitality(championship.rivals[x].duelist(75)) > FightRules.vitality(championship.rivals[y].duelist(75)))
		ok = ok and game.imperial.qualified[kingdom] == by_vitality.slice(0, 2)
	check(ok, "in year 1, the 1st and the 2nd of each kingdom are the Rivais of A with most Vitalidade (got %s)" % [game.imperial.qualified])
	return true


## An Imperial of year 1 in a world of 4 kingdoms whose 8 qualified Rivais have no gene and these
## stats: strengths[kingdom] = [stat of the 1st, stat of the 2nd].
func graded_imperial(strengths: Array) -> Imperial:
	var game := game_in_world(601, all_stats(100))
	var imperial := game.imperial
	for kingdom in 4:
		for place in 2:
			var rival: Rival = game.championship.rivals[imperial.qualified[kingdom][place]]
			rival.genome = Genome.parse("")
			rival.stats.assign(all_stats(strengths[kingdom][place]))
	return imperial


func test_imperial_bracket_follows_the_weeks_and_the_matches_of_the_note() -> bool:
	# Norte, Sul, Leste, Oeste.
	var imperial := graded_imperial([[900, 100], [800, 200], [700, 300], [600, 400]])
	var q: Array = imperial.qualified
	var pairs := func(week: int) -> Array:
		return imperial.play_week(week).map(func(bout: Dictionary) -> Array: return [bout["a"], bout["b"]])
	check(imperial.play_week(2).is_empty(), "no match in week 2")
	check(pairs.call(1) == [[q[0][0], q[2][1]], [q[1][0], q[3][1]]], "week 1: 1º Norte × 2º Leste, 1º Sul × 2º Oeste")
	check(imperial.place_of(q[2][1]) == 4 and imperial.place_of(q[0][0]) == -1, "a loser of the quarters is out; the winner goes on")
	check(pairs.call(4) == [[q[2][0], q[1][1]], [q[3][0], q[0][1]]], "week 4: 1º Leste × 2º Sul, 1º Oeste × 2º Norte")
	check(pairs.call(7) == [[q[0][0], q[1][0]], [q[2][0], q[3][0]]], "week 7: the winners of Q1 × Q2 and of Q3 × Q4")
	check(pairs.call(10) == [[q[1][0], q[3][0]], [q[0][0], q[2][0]]], "week 10: the dispute of the 3rd, then the final")
	var places := [q[0][0], q[2][0], q[1][0], q[3][0]].map(func(id: int) -> int: return imperial.place_of(id))
	check(places == [0, 1, 2, 3], "the 1st, the 2nd, the 3rd and the 4th (got %s)" % [places])
	check(imperial.results.size() == 8 and imperial.play_week(10).is_empty(), "8 matches, each played once")
	return true


func test_imperial_draw_goes_to_more_vitality_then_the_seed() -> bool:
	var imperial := graded_imperial([[500, 100], [800, 200], [700, 501], [600, 400]])
	var bout: Dictionary = imperial.play_week(1)[0]
	check(bout["result"] == FightRules.DRAW, "500 and 501 draw")
	check(bout["winner"] == imperial.qualified[2][1], "in a draw, the dragon with more Vitalidade wins")
	var winners := {}
	for game_seed in range(610, 630):
		var game := game_in_world(game_seed, all_stats(100))
		for id: int in [game.imperial.qualified[0][0], game.imperial.qualified[2][1]]:
			game.championship.rivals[id].genome = Genome.parse("")
			game.championship.rivals[id].stats.assign(all_stats(500))
			game.championship.rivals[id].temperament = RivalChoice.STUBBORN
		bout = game.imperial.play_week(1)[0]
		check(bout["result"] == FightRules.DRAW, "equal Rivais draw")
		winners[bout["winner"] == bout["a"]] = true
		check(game_in_world(game_seed, all_stats(100)).imperial.qualified == game.imperial.qualified, "same seed, same world")
	check(winners.size() == 2, "with the same Vitalidade, the seed decides: each side wins with some seed")
	return true


func test_championship_of_year_n_qualifies_for_the_imperial_of_year_n_plus_1() -> bool:
	var game := game_in_world(602, all_stats(100))
	advance_to(game, 39)
	var championship := game.championship
	# Every Rival of A retires at the end of this season.
	for kingdom in 4:
		for id: int in championship.divisions[kingdom][0]:
			championship.rivals[id].career = championship.rivals[id].seasons + 1
	game.advance_week()
	var first_two := []
	for kingdom in 4:
		first_two.append(championship.standings(kingdom, 0).slice(0, 2).map(func(row: Dictionary) -> int: return row["rival"]))
	check(game.imperial.year == 2, "the end of the season of year 1 makes the Imperial of year 2")
	check(game.imperial.qualified == first_two, "the 1st and the 2nd of A of each kingdom qualify (got %s)" % [game.imperial.qualified])
	advance_to(game, 53)
	var kept := true
	for ids: Array in game.imperial.qualified:
		kept = kept and ids.all(func(id: int) -> bool:
			return championship.rivals.has(id) and not championship.divisions.any(func(kingdom: Array) -> bool:
				return kingdom.any(func(division: Array) -> bool: return division.has(id))))
	check(kept, "a qualified Rival that retired stays in the world for the Imperial")
	var report := game.advance_week()
	check(game.imperial.results.size() == 2 and game.imperial.results.all(func(bout: Dictionary) -> bool: return bout["week"] == 1),
		"the 2 quarters of week 1 are played when the week passes")
	check(report["imperial_matches"].is_empty(), "the player is not in this Imperial")
	return true


## Puts the player of the game (entered in the Campeonato, in C) in Divisão A of its kingdom, in the
## place of a Rival, who goes to C.
func move_player_to_a(game: Game) -> void:
	var championship := game.championship
	var kingdom := championship.rules.player_kingdom
	var rival: int = championship.divisions[kingdom][0][0]
	for list: Array in [championship.divisions[kingdom], championship.tables[kingdom]]:
		list[0][list[0].find(rival)] = Championship.PLAYER
		list[2][list[2].find(Championship.PLAYER)] = rival


## A game in week 40 of year 1 whose player is the 2nd of Leste in the Imperial of year 2, with the
## first dragon. strengths: Rival -> stat, in the order 1º Norte, 1º Sul, 2º Oeste, 1º Leste, 2º Sul,
## 1º Oeste, 2º Norte; their genomes have no gene.
func game_in_imperial(game_seed: int, stats: Array[int], strengths := [100, 100, 100, 100, 100, 100, 100]) -> Game:
	var game := game_in_world(game_seed, stats)
	advance_to(game, 40)
	game.dragons[0].age = 75
	game.imperial = Imperial.of_year_1(game.championship)
	game.imperial.year = 2
	game.imperial.qualified[2][1] = Championship.PLAYER
	game.imperial_entry = {"year": 2, "dragon": game.dragons[0].id}
	var places := [[0, 0], [1, 0], [3, 1], [2, 0], [1, 1], [3, 0], [0, 1]]
	for i in places.size():
		var rival: Rival = game.championship.rivals[game.imperial.qualified[places[i][0]][places[i][1]]]
		rival.genome = Genome.parse("")
		rival.stats.assign(all_stats(strengths[i]))
	return game


func test_player_in_the_2_first_of_a_goes_to_the_imperial_and_cannot_sell_the_dragon() -> bool:
	var game := game_in_world(603, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	add_twin(game)
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	move_player_to_a(game)
	advance_to(game, 39)
	check(game.imperial_entry.is_empty(), "before the end of the season, the player is not in the Imperial")
	game.advance_week()
	var first_two: Array = game.championship.standings(2, 0).slice(0, 2).map(func(row: Dictionary) -> int: return row["rival"])
	check(first_two.has(Championship.PLAYER) and game.imperial.qualified[2] == first_two,
		"a dragon with 999 in each stat puts the player in the 2 first of A of Leste")
	check(game.imperial_entry == {"year": 2, "dragon": dragon.id}, "the player plays the Imperial of year 2 with the entered dragon")
	check(game.championship_entry.is_empty() and game.sell_dragon(dragon.id) != "",
		"after week 39, the entry of the Campeonato ends, but the qualified dragon cannot be sold")
	advance_to(game, 53)
	check(game.sell_dragon(dragon.id) != "", "the qualified dragon cannot be sold in the weeks of the Imperial")
	advance_to(game, 63)
	check(game.imperial_entry.is_empty() and game.sell_dragon(dragon.id) == "",
		"after the last match of the player, the dragon is sold")
	return true


func test_imperial_match_is_the_action_of_the_week_and_the_winner_gets_the_prize_and_the_egg() -> bool:
	var rules := championship_rules()
	check(rules.imperial_weeks == [1, 1, 4, 4, 7, 7, 10, 10], "the matches in weeks 1, 4, 7 and 10")
	check(rules.imperial_prizes == PackedInt32Array([10000, 5000, 2500]), "the prizes of the 1st, the 2nd and the 3rd")
	var rarity := rules.imperial_winner_egg_rarity
	check(is_equal_approx(rarity.means[0], 2.0) and is_equal_approx(rarity.means[1], 1.0)
		and is_equal_approx(rarity.means[2], -0.5), "the egg rarity of the 1st: 2.0 / 1.0 / −0.5")
	var game := game_in_imperial(604, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	advance_to(game, 53)
	check(game.competes_this_week(dragon.id) and game.imperial_match()["opponent"] == game.imperial.qualified[0][0],
		"week 1: the 2nd of Leste plays the 1st of Norte")
	dragon.fatigue = 70
	dragon.tension = 0
	dragon.motivation = 0
	var stats := dragon.stats.duplicate()
	var report := game.advance_week()
	check(actions_of(report)[0] == Routine.REST and dragon.stats == stats, "the dragon rests after the match")
	check(dragon.fatigue == 81 and dragon.tension == 12, "the match changes the state: Fadiga 70 − 19 + 30, Tensão 0 + 12")
	var bout: Dictionary = report["imperial_matches"][0]
	check(report["imperial_matches"].size() == 1 and bout["week"] == 1 and bout["match"] == 0 and bout["dragon"] == dragon.id
		and bout["result"] == FightRules.X_WINS and bout["won"] and not bout["walkover"], "the report has the win of the player")
	check(dragon.motivation == 9 and dragon.wins == 1 and dragon.encounter_with(bout["opponent"])["won"],
		"the win changes the Motivação (+6 +3), the wins and the encounters")
	check(report["imperial_end"].is_empty(), "the player goes on")
	advance_to(game, 62)
	var money := game.money
	report = game.advance_week()
	check(report["imperial_matches"].size() == 1 and report["imperial_matches"][0]["match"] == Imperial.FINAL, "week 10: the final")
	var end: Dictionary = report["imperial_end"][0]
	check(end["year"] == 2 and end["place"] == 0 and end["prize"] == 10000 and end["dragon"] == dragon.id,
		"the 1st gets 10000")
	check(game.money == money + 10000 - game.rules.state_rules.meal_costs[dragon.routine.default_meal] * game.dragons.size(), "the prize is paid")
	var egg := game.eggs.filter(func(e: Egg) -> bool: return e.id == end["egg"])
	check(egg.size() == 1 and egg[0].origin == "imperial", "the 1st gets the egg of the Imperial")
	check(dragon.placements == [{"competition": "imperial", "year": 2, "division": 0, "place": 0}], "the dragon keeps the placement")
	check(alert_kinds({"alerts": game.week_alerts(report)}).has("imperial_end"), "the end of the participation is an alert")
	dragon.age = 299
	game.advance_week()
	check(game.memorial_of(dragon.id)["placements"] == dragon.placements, "the memorial has the Imperial placement")
	return true


func test_imperial_3rd_place_gets_2500() -> bool:
	# The 1st of Sul wins Q2 and beats the player in the semifinal.
	var game := game_in_imperial(605, all_stats(600), [100, 999, 100, 100, 100, 100, 100])
	advance_to(game, 62)
	var money := game.money
	var end: Dictionary = game.advance_week()["imperial_end"][0]
	check(end["place"] == 2 and end["prize"] == 2500 and end["egg"] == 0, "the 3rd gets 2500 and no egg (got %s)" % [end])
	check(game.money == money + 2500 - game.rules.state_rules.meal_costs[game.dragons[0].routine.default_meal], "the prize is paid")
	return true


func test_imperial_substitute_after_a_death_and_walkover_with_no_dragon() -> bool:
	var game := game_in_imperial(606, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var twin := add_twin(game)
	dragon.age = 299
	game.advance_week()
	check(game.imperial_entry["dragon"] == 0, "the qualified dragon dies")
	check(pending_with(game, "Escolher substituto").size() == 1, "the pending item asks for a substitute")
	check(game.choose_imperial_substitute(999) != "", "a dragon not in the ranch is refused")
	check(game.choose_imperial_substitute(twin.id) == "" and game.imperial_entry["dragon"] == twin.id,
		"the player chooses any living dragon, with no cost")
	check(game.choose_imperial_substitute(twin.id) != "", "with a living dragon, no substitute")
	check(game.sell_dragon(twin.id) != "", "the substitute cannot be sold")
	advance_to(game, 53)
	var bout: Dictionary = game.advance_week()["imperial_matches"][0]
	check(bout["dragon"] == twin.id and bout["won"], "the substitute plays")

	game = game_in_imperial(607, all_stats(999))
	add_twin(game)
	game.dragons[0].age = 299
	advance_to(game, 53)
	var report := game.advance_week()
	bout = report["imperial_matches"][0]
	check(bout["walkover"] and bout["dragon"] == 0 and bout["result"] == FightRules.Y_WINS and not bout["won"],
		"with no substitute at the click of the match week, the match is a defeat by W.O.")
	check(report["imperial_end"] == [{"year": 2, "place": Imperial.QUARTERS_PLACE, "prize": 0, "egg": 0, "dragon": 0}]
		and game.imperial_entry.is_empty(), "the player is out in the quarters, with no prize")

	game = game_in_imperial(608, all_stats(999))
	advance_to(game, 53)
	without_motivation_decay(game)
	game.dragons[0].motivation = -100
	bout = game.advance_week()["imperial_matches"][0]
	check(bout["walkover"] and bout["dragon"] == game.dragons[0].id and game.dragons[0].encounters.is_empty(),
		"a refusal is a defeat by W.O.")
	return true


func test_imperial_dragon_has_1_competition_per_week() -> bool:
	var game := game_in_imperial(609, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	var mate := add_twin(game)
	dragon.sex = Dragon.Sex.MALE
	mate.sex = Dragon.Sex.FEMALE
	advance_to(game, 53)
	check(game.is_friendly_week() and game.enter_friendly(dragon.id, 10) != "",
		"a dragon with a match of the Imperial cannot play the Amistoso of the same week")
	check(game.conceive(dragon.id, mate.id) == "", "a dragon with a match of the Imperial can conceive")
	check(game.enter_friendly(mate.id, 10) == "", "another dragon plays the Amistoso")
	var report := game.advance_week()
	check(report["imperial_matches"].size() == 1 and report["friendlies"].size() == 1, "the match and the Amistoso are played")
	return true


func test_mark_in_weeks_51_and_52_reads_the_matches_of_week_1_of_next_year() -> bool:
	for mark_week in [51, 52]:
		var game := game_in_imperial(611, all_stats(999))
		var dragon: Dragon = game.dragons[0]
		var other := add_twin(game)
		game.money = 10000
		check(game.enter_championship(other.id) == "", "the other dragon enters the Campeonato of year 2")
		advance_to(game, mark_week)
		check(game.next_friendly_week() == 53, "in week %d the next Amistoso is week 1 of year 2" % mark_week)
		check("partida de competição" in game.enter_friendly(dragon.id, 10),
			"week %d: the dragon of the Imperial has a match in week 1 of year 2" % mark_week)
		check(game.enter_friendly(other.id, 10) == "",
			"week %d: the Campeonato has no match in week 1, so the entered dragon marks the Amistoso" % mark_week)
	return true


func test_save_keeps_the_imperial() -> bool:
	var game := game_in_imperial(610, all_stats(999))
	advance_to(game, 53)
	var report := game.advance_week()
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, report)))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with the Imperial opens")
	check(Game.report_error(parsed["data"]["report"]) == "", "the Week screen can show a report with an Imperial match")
	var loaded := Game.from_dict(parsed["data"]["game"], game.rules)
	check(loaded.to_dict() == game.to_dict(), "the Imperial and the player in it survive the save")
	advance_to(game, 64)
	advance_to(loaded, 64)
	check(loaded.to_dict() == game.to_dict(), "the loaded game plays the same Imperial")
	var broken: Dictionary = parsed["data"]["game"].duplicate(true)
	broken["imperial"]["results"][0].erase("winner")
	check(Game.dict_error(broken) != "", "an Imperial result with no winner is detected")
	broken = parsed["data"]["game"].duplicate(true)
	broken["imperial_entry"] = {"year": 2}
	check(Game.dict_error(broken) != "", "an incomplete participation is detected")
	var broken_report: Dictionary = parsed["data"]["report"].duplicate(true)
	broken_report["imperial_matches"][0].erase("won")
	check(Game.report_error(broken_report) != "", "an Imperial match with no winner flag is detected")
	return true


# --- Prestígio (vault/llm/Prestígio.md) ---


func test_prestige_starts_at_0_and_a_match_adds_or_takes_the_value_of_the_competition() -> bool:
	var rules := load_rules()
	check(rules.prestige_values == {"friendly": 3, "championship_c": 10, "championship_b": 20, "championship_a": 40,
		"imperial": 80}, "the value of each competition (got %s)" % [rules.prestige_values])
	var game := new_game(540)
	check(game.prestige == 0, "the game starts with prestige 0")
	game.add_match_prestige("championship_c", FightRules.X_WINS)
	check(game.prestige == 10, "a win in C adds 10")
	game.add_match_prestige("imperial", FightRules.X_WINS)
	check(game.prestige == 90, "a win in the Imperial adds 80")
	game.add_match_prestige("championship_a", FightRules.Y_WINS)
	check(game.prestige == 50, "a defeat in A takes 40")
	game.add_match_prestige("championship_b", FightRules.DRAW)
	check(game.prestige == 50, "a draw changes nothing")
	game.add_match_prestige("friendly", FightRules.Y_WINS)
	check(game.prestige == 47, "a defeat in an Amistoso takes 3")
	return true


func test_prestige_stays_between_0_and_1000() -> bool:
	var game := new_game(541)
	game.add_match_prestige("championship_a", FightRules.Y_WINS)
	check(game.prestige == 0, "a defeat at 0 stays at 0")
	game.prestige = 990
	game.add_match_prestige("imperial", FightRules.X_WINS)
	check(game.prestige == 1000, "a win at 990 stops at 1000")
	game.add_match_prestige("championship_c", FightRules.X_WINS)
	check(game.prestige == 1000, "a win at 1000 stays at 1000")
	return true


func test_championship_match_changes_the_prestige_by_the_division() -> bool:
	var game := game_in_championship(542, all_stats(999))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 13)
	game.prestige = 100
	var report := game.advance_week()
	check(report["championship_matches"][0]["result"] == FightRules.X_WINS, "the dragon wins the match in C")
	check(game.prestige == 110 and report["prestige_change"] == 10, "a win in C adds 10 (got %d)" % game.prestige)
	check(game.advance_week()["prestige_change"] == 0, "a week with no match does not change the prestige")
	without_motivation_decay(game)
	dragon.motivation = -100
	report = game.advance_week()
	check(report["championship_matches"][0]["walkover"], "the refusal is a defeat by W.O.")
	check(game.prestige == 100 and report["prestige_change"] == -10, "a defeat by W.O. in C takes 10")
	return true


func test_friendly_changes_the_prestige_by_3() -> bool:
	var played := play_friendly(520, 500, 300, 100)
	check(played[0].prestige == 3 and played[1]["prestige_change"] == 3, "an Amistoso win adds 3")
	played = play_friendly(521, 500, 500, 100)
	check(played[0].prestige == 0 and played[1]["prestige_change"] == 0, "an Amistoso draw changes nothing")
	var game := game_with_friendly_world(526, 999, [[["", 100]]], [])
	advance_to(game, 9)
	game.prestige = 50
	game.enter_friendly(game.dragons[0].id, 10)
	without_motivation_decay(game)
	game.dragons[0].motivation = -100
	var report := game.advance_week()
	check(report["friendlies"][0]["walkover"] and game.prestige == 47 and report["prestige_change"] == -3,
		"an Amistoso lost by W.O. takes 3")
	return true


func test_save_keeps_the_prestige_and_its_change_in_the_report() -> bool:
	var played := play_friendly(520, 500, 300, 100)
	var game: Game = played[0]
	game.prestige = 640
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, played[1])))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with prestige opens")
	check(parsed["data"]["report"]["prestige_change"] == 3, "the report keeps the change of the prestige")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.prestige == 640 and loaded.to_dict() == game.to_dict(), "the prestige survives the save")
	var broken: Dictionary = parsed["data"]["game"].duplicate(true)
	broken["prestige"] = "alto"
	check(Game.dict_error(broken) != "", "a prestige that is not a number is detected")
	var broken_report: Dictionary = parsed["data"]["report"].duplicate(true)
	broken_report["prestige_change"] = "3"
	check(Game.report_error(broken_report) != "", "a change of prestige that is not a number is detected")
	return true


func rarity_values(rarity: EggRarity) -> Array:
	return [Array(rarity.means), Array(rarity.deviations)]


func test_shop_rarity_is_a_straight_line_from_prestige_0_to_1000() -> bool:
	var rules := load_rules()
	check(rarity_values(rules.shop_rarity_at(0)) == [[-1.5, -2.5, -20.0], [1.0, 1.0, 1.0]],
		"prestige 0 is the shop of today (got %s)" % [rarity_values(rules.shop_rarity_at(0))])
	check(rarity_values(rules.shop_rarity_at(500)) == [[-0.75, -1.75, -11.25], [1.0, 1.0, 1.0]],
		"prestige 500 is the middle (got %s)" % [rarity_values(rules.shop_rarity_at(500))])
	check(rarity_values(rules.shop_rarity_at(1000)) == [[0.0, -1.0, -2.5], [1.0, 1.0, 1.0]],
		"prestige 1000 is the egg of the 1st of B (got %s)" % [rarity_values(rules.shop_rarity_at(1000))])
	check(rarity_values(rules.shop_rarity) == [[-1.5, -2.5, -20.0], [1.0, 1.0, 1.0]], "the interpolation does not change the data")
	check(rarity_values(rules.free_egg_rarity) != rarity_values(rules.shop_rarity_at(1000)), "the free egg has its own rarity")
	return true


func test_shop_refresh_uses_the_prestige_of_its_week() -> bool:
	var grade_2 := [0, 0]
	for game_seed in 40:
		for top in 2:
			var game := new_game(game_seed)
			advance_to(game, 4)
			game.prestige = 1000 * top
			game.advance_week()
			check(game.week == game.shop_refresh_week - 4, "the shop changed in week 4")
			for egg: Egg in game.shop:
				for parent: Genome in [egg.father, egg.mother]:
					grade_2[top] += genes_of_grade(parent, 2)
	check(grade_2[0] == 0, "with prestige 0 the shop has no gene of grade 2")
	check(grade_2[1] > 0, "with prestige 1000 in the week of the change, the shop has genes of grade 2 (got %d)" % grade_2[1])
	return true


func test_imperial_match_changes_the_prestige_by_80() -> bool:
	var game := game_in_imperial(611, all_stats(999))
	advance_to(game, 53)
	game.prestige = 100
	var report := game.advance_week()
	check(report["imperial_matches"][0]["result"] == FightRules.X_WINS, "the dragon wins the quarter")
	check(game.prestige == 180 and report["prestige_change"] == 80, "an Imperial win adds 80 (got %d)" % game.prestige)
	game = game_in_imperial(612, all_stats(999))
	advance_to(game, 53)
	game.prestige = 100
	without_motivation_decay(game)
	game.dragons[0].motivation = -100
	report = game.advance_week()
	check(report["imperial_matches"][0]["walkover"] and game.prestige == 20 and report["prestige_change"] == -80,
		"an Imperial defeat by W.O. takes 80")
	return true


# --- Review fixes ---


func test_version_3_save_from_before_the_competitions_opens() -> bool:
	# A report and a game of the first version 3 saves: no competition lists and no entry.
	var report := {"week": 5, "shop_refreshed": false, "free_egg": false, "births": [], "actions": [], "limits": [],
		"diet_falls": []}
	check(Game.report_error(report) == "", "the Week screen can show an old version 3 report (got %s)" % Game.report_error(report))
	var data := SaveFormat.make(game_with_dragon(700), report)
	data["game"].erase("championship_entry")
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 3 game with no Campeonato entry opens (got %s)" % parsed["error"])
	if parsed["status"] == SaveFormat.Status.OK:
		check(Game.from_dict(parsed["data"]["game"], load_rules()).championship_entry.is_empty(), "it reads as no entry")
	return true


func test_rival_name_has_a_numbered_fallback_when_every_roll_is_taken() -> bool:
	var rules := load_rules().duplicate()
	var championship_rules: ChampionshipRules = rules.championship_rules.duplicate()
	var syllables: Array[String] = ["ka"]
	championship_rules.name_syllables = syllables
	championship_rules.name_syllables_min = 1
	championship_rules.name_syllables_max = 1
	rules.championship_rules = championship_rules
	var names: Array[String] = []
	for i in 2:
		var championship := Championship.new(rules, 701)
		names.append("%s|%s|%s" % [championship.new_rival().name, championship.new_rival().name,
			championship.new_rival().name])
	check(names[0] == "Ka|Ka 2|Ka 3", "with 1 possible name, the next Rivais get a number (got %s)" % names[0])
	check(names[0] == names[1], "the fallback is the same with the same seed")
	return true


func test_competition_week_refusals_name_any_competition() -> bool:
	var game := game_in_championship(702, all_stats(100))
	var father: Dragon = game.dragons[0]
	var mother := add_twin(game)
	father.sex = Dragon.Sex.MALE
	mother.sex = Dragon.Sex.FEMALE
	game.enter_championship(father.id)
	advance_to(game, 17)
	check("partida de competição" in game.enter_friendly(father.id, 10), "the Amistoso refusal fits the Campeonato and the Imperial")
	return true


func test_player_tie_break_uses_the_vitality_of_week_39() -> bool:
	# A W.O. by refusal in week 39: the Vitalidade of the entered dragon in that week.
	var game := game_in_championship(703, all_stats(100))
	var dragon: Dragon = game.dragons[0]
	game.enter_championship(dragon.id)
	advance_to(game, 39)
	without_motivation_decay(game)
	dragon.motivation = -100
	dragon.stats.assign(all_stats(300))
	var vitality := dragon.vitality()
	check(game.advance_week()["championship_matches"][0]["walkover"], "the refusal is a W.O.")
	check(is_equal_approx(game.championship.player_vitality, vitality), "a W.O. by refusal keeps the Vitalidade of week 39")
	# No living dragon in week 39: no Vitalidade, not the one of an older match.
	game = game_in_championship(704, all_stats(100))
	game.enter_championship(game.dragons[0].id)
	advance_to(game, 38)
	game.dragons[0].age = 299
	game.advance_week()
	check(game.dragons.is_empty() and game.championship_entry["dragon"] == 0, "the entered dragon dies in week 38")
	check(game.championship.player_vitality > 0.0, "the player has the Vitalidade of the match of week 38")
	game.advance_week()
	check(game.championship.player_vitality == 0.0, "with no dragon in week 39, the tie break has Vitalidade 0")
	return true


# --- Dragão inicial (vault/llm/Ovo.md, Dragão inicial) ---


func test_new_game_starts_with_ignis() -> bool:
	var game := Game.start(load_rules(), 5)
	check(game.week == 1 and game.money == 2000, "the new game starts in week 1 with 2000")
	check(game.eggs.is_empty() and game.dragons.size() == 1, "the ranch has 1 dragon and no egg")
	var ignis: Dragon = game.dragons[0]
	check(ignis.name == "Ignis" and ignis.sex == Dragon.Sex.FEMALE and ignis.age == 50,
		"Ignis is a female with 50 weeks")
	check(ignis.genome.to_text() == "0a0h1e1h", "Ignis has the fixed genome (got %s)" % ignis.genome.to_text())
	check(ignis.stats == [175, 199, 175, 175, 203, 175], "Ignis has the fixed stats (got %s)" % [ignis.stats])
	check([ignis.fatigue, ignis.tension, ignis.motivation, ignis.hunger] == [0, 0, 0, 0],
		"the 4 state attributes start at 0")
	check(ignis.routine.to_dict() == Routine.new().to_dict(), "Ignis has the routine of a new dragon")
	check(ignis.id > 0 and game.new_entity_id() > ignis.id, "Ignis has her own ID")
	check(game.championship.tables.size() == 4, "the new game has the world of the Rivais")
	var other := Game.start(load_rules(), 6)
	check(other.dragons[0].stats == ignis.stats and other.dragons[0].genome.to_text() == "0a0h1e1h",
		"another seed gives the same Ignis")
	return true


func test_ignis_can_breed_in_week_2() -> bool:
	var game := Game.start(load_rules(), 7)
	var ignis: Dragon = game.dragons[0]
	var male := Dragon.from_dict(ignis.to_dict())
	male.id = game.new_entity_id()
	male.sex = Dragon.Sex.MALE
	male.age = 60
	game.dragons.append(male)
	check(game.breeding_block(male.id, ignis.id) != "", "in week 1 (50 weeks) Ignis cannot breed")
	game.advance_week()
	check(ignis.age == 51 and game.breeding_block(male.id, ignis.id) == "",
		"in week 2 (51 weeks) Ignis can breed")
	return true


func test_save_keeps_ignis() -> bool:
	var game := Game.start(load_rules(), 8)
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save of a new game opens")
	check(Game.from_dict(parsed["data"]["game"], load_rules()).to_dict() == game.to_dict(), "Ignis survives the save")
	return true


## A version 7 save with the choice of the starting egg still to make.
func save_waiting_for_the_starting_egg(chosen: bool) -> Dictionary:
	var data := SaveFormat.make(new_game(9), {})
	data["save_version"] = 7
	data["game"]["starting_egg_chosen"] = chosen
	return data


func test_old_save_waiting_for_the_starting_egg_gets_ignis() -> bool:
	var data := save_waiting_for_the_starting_egg(false)
	var next_id: int = data["game"]["next_entity_id"]
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 7 save waiting for the starting egg opens")
	var game := Game.from_dict(parsed["data"]["game"], load_rules())
	check(game.dragons.size() == 1 and game.eggs.is_empty(), "the save gets 1 dragon in place of the choice")
	var ignis: Dragon = game.dragons[0]
	var expected := Game.start(load_rules(), 9).dragons[0]
	expected.id = next_id
	check(ignis.to_dict() == expected.to_dict(), "the dragon is Ignis, with the next free ID")
	check(game.new_entity_id() == next_id + 1, "the next ID comes after Ignis")
	check(not parsed["data"]["game"].has("starting_egg_chosen"), "the choice of the starting egg is gone")
	return true


func test_old_save_gets_the_ignis_of_v05_when_the_data_changes() -> bool:
	var rules := load_rules()
	var before := [rules.starting_dragon_name, rules.starting_dragon_genome,
		rules.starting_dragon_stats.duplicate(), rules.starting_dragon_age]
	rules.starting_dragon_name = "Outra"
	rules.starting_dragon_genome = "0a0a0a0a"
	rules.starting_dragon_stats = [1, 1, 1, 1, 1, 1] as Array[int]
	rules.starting_dragon_age = 1
	var parsed := SaveFormat.parse(JSON.stringify(save_waiting_for_the_starting_egg(false)))
	rules.starting_dragon_name = before[0]
	rules.starting_dragon_genome = before[1]
	rules.starting_dragon_stats = before[2]
	rules.starting_dragon_age = before[3]
	var ignis: Dictionary = parsed["data"]["game"]["dragons"][0]
	check(ignis["name"] == "Ignis" and ignis["age"] == 50, "the migration 7 -> 8 keeps the Ignis of v0.5 (got %s)" % ignis["name"])
	check(Dragon.from_dict(ignis).stats == [175, 199, 175, 175, 203, 175], "the migration keeps the stats of v0.5")
	check(Dragon.from_dict(ignis).genome.to_text() == "0a0h1e1h", "the migration keeps the genome of v0.5")
	return true


func test_old_save_with_the_starting_egg_chosen_gets_no_ignis() -> bool:
	var data := save_waiting_for_the_starting_egg(true)
	var parsed := SaveFormat.parse(JSON.stringify(data))
	check(parsed["status"] == SaveFormat.Status.OK, "a version 7 save with the choice made opens")
	check(Game.from_dict(parsed["data"]["game"], load_rules()).dragons.is_empty(), "the save gets no Ignis")
	var before := SaveFormat.make(game_with_dragon(334), {})
	before["save_version"] = 3
	parsed = SaveFormat.parse(JSON.stringify(before))
	check(parsed["status"] == SaveFormat.Status.OK and parsed["data"]["game"]["dragons"].size() == 1,
		"a version 3 save gets no Ignis")
	return true


# --- Trabalho (vault/llm/Treino semanal.md, Trabalho) ---

func work_entry(report: Dictionary) -> Dictionary:
	return report["actions"][0]


func test_work_from_the_list_gives_money_and_no_stat() -> bool:
	var game := game_with_dragon(301)
	var dragon: Dragon = game.dragons[0]
	check(game.set_routine(dragon.id, [Routine.WORK] as Array[int], []) == "", "the list accepts the work")
	dragon.fatigue = 50
	dragon.tension = 20
	var stats := dragon.stats.duplicate()
	var money := game.money
	var report := game.advance_week()
	check(work_entry(report)["action"] == Routine.WORK and work_entry(report)["money"] == 30,
		"the report tells the work and its money (got %s)" % [work_entry(report)])
	check(game.money == money + 30 - 5 - report["admin_fee"], "+30 of the work, −5 of the normal meal, − the gasto administrativo (got %d)" % (game.money - money))
	check(dragon.stats == stats and work_entry(report)["gains"] == [0, 0, 0, 0, 0, 0], "the work gives no stat")
	check([dragon.fatigue, dragon.tension, dragon.hunger] == [46, 17, -1],
		"Fadiga 50 + 15 − 19, Tensão 20 + 5 − 8, Fome 0 + 5 − 11 + 5 (got %s)" % [[dragon.fatigue, dragon.tension, dragon.hunger]])
	check(Game.report_error(report) == "", "the Week screen can show a report with the work")
	return true


func test_work_from_a_rule_decides_the_week() -> bool:
	var game := game_with_dragon(302)
	var dragon: Dragon = game.dragons[0]
	var work_at_40: Array[Dictionary] = [{"attribute": Routine.Attribute.TENSION, "comparator": Routine.Comparator.GE, "threshold": 40, "action": Routine.WORK}]
	check(game.set_routine(dragon.id, [GOLPE_TRAINING] as Array[int], work_at_40) == "", "a rule accepts the work")
	dragon.tension = 40
	var money := game.money
	var report := game.advance_week()
	check(actions_of(report) == [Routine.WORK], "the true rule makes the dragon work")
	check(game.money == money + 25 - report["admin_fee"], "the work by rule also pays 30")
	return true


func test_motivation_minus_100_refuses_the_work() -> bool:
	var game := game_with_dragon(303)
	var dragon: Dragon = game.dragons[0]
	game.set_routine(dragon.id, [Routine.WORK] as Array[int], [])
	dragon.motivation = -100
	var money := game.money
	var report := game.advance_week()
	check(report["refusals"] == [dragon.id] and actions_of(report) == [Routine.REST], "the dragon refuses and rests")
	check(game.money == money - 5 - report["admin_fee"], "no money of the work: only the meal and the gasto administrativo are paid")
	return true


func test_saved_routine_and_template_accept_the_work() -> bool:
	var game := game_with_dragon(304)
	var dragon: Dragon = game.dragons[0]
	var steps: Array[int] = [Routine.WORK, Routine.REST]
	var work_rule: Array[Dictionary] = [{"attribute": Routine.Attribute.FATIGUE, "comparator": Routine.Comparator.GE, "threshold": 10, "action": Routine.WORK}]
	check(game.set_routine(dragon.id, steps, work_rule) == "", "the routine with work is valid")
	check(game.save_template(dragon.id, "Trabalho") == "", "a template keeps the work")
	var parsed := SaveFormat.parse(JSON.stringify(SaveFormat.make(game, {})))
	check(parsed["status"] == SaveFormat.Status.OK, "the save with the work opens")
	var loaded := Game.from_dict(parsed["data"]["game"], load_rules())
	check(loaded.dragons[0].routine.steps == steps and loaded.templates[0]["rules"] == work_rule,
		"the loaded routine and template keep the work")
	return true


## The word and the level of a state attribute (spec #115, Palavras de estado).
func test_state_word_and_level_change_at_the_limits_of_the_state_rules() -> bool:
	var rules := load_rules()
	var female := Dragon.Sex.FEMALE
	var cases := [
		[StateRules.FATIGUE, 49, "Bem", Components.Kind.GOOD],
		[StateRules.FATIGUE, 50, "Cansada", Components.Kind.WARNING],
		[StateRules.FATIGUE, 79, "Cansada", Components.Kind.WARNING],
		[StateRules.FATIGUE, 80, "Exausta", Components.Kind.DANGER],
		[StateRules.TENSION, 49, "Bem", Components.Kind.GOOD],
		[StateRules.TENSION, 50, "Tensa", Components.Kind.WARNING],
		[StateRules.TENSION, 69, "Tensa", Components.Kind.WARNING],
		[StateRules.TENSION, 70, "Muito tensa", Components.Kind.DANGER],
		[StateRules.HUNGER, 49, "Satisfeita", Components.Kind.GOOD],
		[StateRules.HUNGER, 50, "Com fome", Components.Kind.WARNING],
		[StateRules.HUNGER, 79, "Com fome", Components.Kind.WARNING],
		[StateRules.HUNGER, 80, "Faminta", Components.Kind.DANGER],
		[StateRules.MOTIVATION, 1, "Animada", Components.Kind.GOOD],
		[StateRules.MOTIVATION, 0, "Desanimada", Components.Kind.WARNING],
		[StateRules.MOTIVATION, -49, "Desanimada", Components.Kind.WARNING],
		[StateRules.MOTIVATION, -50, "Rebelde", Components.Kind.DANGER],
	]
	for case: Array in cases:
		var state := StateWords.describe(case[0], case[1], female, rules)
		check(state == {"word": case[2], "kind": case[3]}, "%s %d is %s, level %d (got %s)"
			% [Screen.STATE_NAMES[case[0]], case[1], case[2], case[3], state])
	return true


func test_state_words_agree_with_the_sex_of_the_dragon() -> bool:
	var rules := load_rules()
	var cases := [
		[StateRules.FATIGUE, 60, "Cansada", "Cansado"],
		[StateRules.FATIGUE, 90, "Exausta", "Exausto"],
		[StateRules.TENSION, 0, "Bem", "Bem"],
		[StateRules.TENSION, 60, "Tensa", "Tenso"],
		[StateRules.TENSION, 90, "Muito tensa", "Muito tenso"],
		[StateRules.HUNGER, 0, "Satisfeita", "Satisfeito"],
		[StateRules.HUNGER, 60, "Com fome", "Com fome"],
		[StateRules.HUNGER, 90, "Faminta", "Faminto"],
		[StateRules.MOTIVATION, 10, "Animada", "Animado"],
		[StateRules.MOTIVATION, -10, "Desanimada", "Desanimado"],
		[StateRules.MOTIVATION, -90, "Rebelde", "Rebelde"],
	]
	for case: Array in cases:
		var female: String = StateWords.describe(case[0], case[1], Dragon.Sex.FEMALE, rules)["word"]
		var male: String = StateWords.describe(case[0], case[1], Dragon.Sex.MALE, rules)["word"]
		check(female == case[2] and male == case[3], "%s %d is %s for a female and %s for a male (got %s, %s)"
			% [Screen.STATE_NAMES[case[0]], case[1], case[2], case[3], female, male])
	return true


func test_state_change_shows_as_an_arrow_with_the_difference() -> bool:
	check(StateWords.change_text(40, 52) == "▲12", "a rise of 12 is ▲12 (got %s)" % StateWords.change_text(40, 52))
	check(StateWords.change_text(10, 4) == "▼6", "a fall of 6 is ▼6 (got %s)" % StateWords.change_text(10, 4))
	check(StateWords.change_text(-5, -5) == "", "no change has no arrow (got %s)" % StateWords.change_text(-5, -5))
	return true


func test_screens_show_the_version_of_the_project_settings() -> bool:
	var main := load("res://scenes/main.gd")
	check(main.version_text() == "v0.6", "the version text is v + application/config/version")
	return true


# --- Kind of the items of the week report (spec #115, seam 2) ---

func test_report_items_have_a_kind_good_warning_danger_or_neutral() -> bool:
	var cases := [["births", 4, Components.Kind.GOOD], ["ranch_eggs", 9, Components.Kind.GOOD],
		["limits", {"dragon": 1, "attribute": Routine.Attribute.FATIGUE, "value": 80}, Components.Kind.WARNING],
		["refusals", 1, Components.Kind.WARNING], ["meal_falls", 1, Components.Kind.WARNING],
		["free_egg", true, Components.Kind.WARNING],
		["hunger_limits", {"dragon": 1, "value": 80}, Components.Kind.DANGER], ["deaths", 1, Components.Kind.DANGER],
		["actions", {"dragon": 1, "action": Routine.REST}, Components.Kind.NEUTRAL],
		["admin_fee", 30, Components.Kind.NEUTRAL], ["shop_refreshed", true, Components.Kind.NEUTRAL]]
	for case: Array in cases:
		var kind := ReportKind.of(case[0], case[1])
		check(kind == case[2], "a report item %s is of kind %d (got %d)" % [case[0], case[2], kind])
	return true


func test_report_kind_of_a_match_is_good_for_a_win_neutral_for_a_draw_and_warning_for_a_loss() -> bool:
	var good := Components.Kind.GOOD
	var neutral := Components.Kind.NEUTRAL
	var warning := Components.Kind.WARNING
	# A report read from the save has floats, not ints.
	var cases := [
		["championship_matches", {"result": FightRules.X_WINS, "walkover": false}, good],
		["championship_matches", {"result": float(FightRules.DRAW), "walkover": false}, neutral],
		["championship_matches", {"result": FightRules.Y_WINS, "walkover": false}, warning],
		# The game records a W.O. as a defeat of the player (Championship, Imperial, Game.friendlies).
		["championship_matches", {"result": FightRules.Y_WINS, "walkover": true}, warning],
		["friendlies", {"result": FightRules.Y_WINS, "walkover": true}, warning],
		["imperial_matches", {"result": FightRules.Y_WINS, "won": false, "walkover": true}, warning],
		# The kind follows the result, so a W.O. won by the player would be good.
		["imperial_matches", {"result": FightRules.X_WINS, "won": true, "walkover": true}, good],
		["championship_matches", {"result": FightRules.X_WINS, "walkover": true}, good],
		["friendlies", {"result": FightRules.X_WINS, "walkover": false}, good],
		["friendlies", {"result": FightRules.DRAW, "walkover": false}, neutral],
		["friendlies", {"result": FightRules.Y_WINS, "walkover": false}, warning],
		# In the Imperial a draw has a winner by the tiebreak.
		["imperial_matches", {"result": FightRules.DRAW, "won": true, "walkover": false}, good],
		["imperial_matches", {"result": FightRules.DRAW, "won": false, "walkover": false}, warning],
		["prestige_change", 5, good], ["prestige_change", -5.0, warning]]
	for case: Array in cases:
		var kind := ReportKind.of(case[0], case[1])
		check(kind == case[2], "the report item %s %s is of kind %d (got %d)" % [case[0], case[1], case[2], kind])
	return true


func test_report_kind_of_an_end_is_good_for_a_title_or_a_promotion_and_warning_for_a_relegation() -> bool:
	var rules := load_rules().championship_rules
	# Divisions A, B, C (0, 1, 2) of 8; the first 2 of B and C go up, the last 2 of A and B go down.
	var cases := [
		[{"division": 0, "place": 0}, Components.Kind.GOOD], [{"division": 1.0, "place": 1.0}, Components.Kind.GOOD],
		[{"division": 0, "place": 3}, Components.Kind.NEUTRAL], [{"division": 2, "place": 2}, Components.Kind.NEUTRAL],
		[{"division": 1, "place": 6}, Components.Kind.WARNING], [{"division": 0, "place": 7}, Components.Kind.WARNING]]
	for case: Array in cases:
		var kind := ReportKind.of("championship_end", case[0], rules)
		check(kind == case[1], "the season end %s is of kind %d (got %d)" % [case[0], case[1], kind])
	check(ReportKind.of("imperial_end", {"place": 0.0}) == Components.Kind.GOOD, "the 1st place of the Imperial is good")
	check(ReportKind.of("imperial_end", {"place": 1}) == Components.Kind.NEUTRAL, "the 2nd place of the Imperial is neutral")
	check(ReportKind.of("imperial_end", {"place": Imperial.QUARTERS_PLACE}) == Components.Kind.NEUTRAL,
		"out in the quarters of the Imperial is neutral")
	return true


func test_report_kind_of_an_alert_keeps_the_colour_of_the_alert() -> bool:
	check(ReportKind.of("alerts", {"kind": "fatigue", "text": ""}) == Components.Kind.WARNING, "a Fadiga alert is a warning")
	check(ReportKind.of("alerts", {"kind": "hatch", "text": ""}) == Components.Kind.WARNING, "a hatch alert is a warning")
	check(ReportKind.of("alerts", {"kind": "hunger", "text": ""}) == Components.Kind.DANGER, "a Fome alert is a danger")
	check(ReportKind.of("alerts", {"kind": "death", "text": ""}) == Components.Kind.DANGER, "a death alert is a danger")
	check(ReportKind.of("stop", "limit") == Components.Kind.NEUTRAL, "no alert in N weeks is neutral")
	check(ReportKind.of("stop", "empty_ranch") == Components.Kind.WARNING, "the empty ranch is a warning")
	return true


# --- Main scene smoke test (spec #115, seam 1) ---

const SMOKE_SAVE_DIR := "user://test_smoke/"


## Counts the errors the engine logs (script errors included) while a screen draws.
class ErrorCounter extends Logger:
	var errors: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		errors.append("%s:%d %s %s" % [file, line, code, rationale])


## The main scene with a store in an empty test folder, so the test never writes the save of the player.
## With a game, the store has its save before the scene opens.
func open_main_scene(game: Game = null, report := {}) -> Control:
	DirAccess.make_dir_recursive_absolute(SMOKE_SAVE_DIR)
	for file: String in DirAccess.get_files_at(SMOKE_SAVE_DIR):
		DirAccess.remove_absolute(SMOKE_SAVE_DIR + file)
	var store := SaveStore.new(SMOKE_SAVE_DIR)
	if game != null:
		store.write(SaveFormat.make(game, report))
	var main: Control = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.store = store
	root.add_child(main)
	return main


## The texts of the labels and buttons the screen shows now, in order. A node waiting for queue_free
## is from the screen before.
func screen_texts(node: Node) -> Array[String]:
	var texts: Array[String] = []
	for child in node.get_children():
		if child.is_queued_for_deletion():
			continue
		if child is Label or child is Button:
			texts.append(child.text)
		texts.append_array(screen_texts(child))
	return texts


## Opens a screen and checks that it drew with no error, from its first text to its last.
func check_screen(main: Control, screen: String, args: Array, first: String, last: String) -> Array[String]:
	var counter := ErrorCounter.new()
	OS.add_logger(counter)
	main.open_screen(screen, args)
	OS.remove_logger(counter)
	var texts := screen_texts(main.content)
	check(counter.errors.is_empty(), "the %s screen draws with no error (got %s)" % [screen, counter.errors])
	check(not texts.is_empty() and (first == "" or texts[0] == first) and texts[-1] == last,
		"the %s screen shows its content from %s to %s (got %s)" % [screen, first, last, texts])
	check_top_bar(main, screen)
	return texts


## The top bar shows the values of the game, and its "← Semana" opens the Week from any other screen.
func check_top_bar(main: Control, screen: String) -> void:
	var game: Game = main.game
	var date := Calendar.date(game.week)
	var expected: Array[String] = ["Ano %d · Semana %d" % [date["year"], date["week_of_year"]],
		"Dinheiro: %d" % game.money, "Vagas: %d" % game.slots, "Prestígio: %d" % game.prestige, "← Semana"]
	var bar := screen_texts(main.top_bar)
	check(bar == expected, "the top bar of the %s screen shows %s (got %s)" % [screen, expected, bar])
	var week_button: Button = main.week_button
	check(week_button.disabled == (screen == "week"), "the ← Semana button is off only on the Week screen (%s)" % screen)
	if screen == "week":
		return
	week_button.pressed.emit()
	check("Passar 1 semana" in screen_texts(main.content), "← Semana opens the Week from the %s screen" % screen)
	check(week_button.disabled, "after ← Semana, the button is off")


## Every screen of the "Mais" menu, then the Week screen. Returns the texts of each screen.
func check_every_screen(main: Control) -> Dictionary:
	var texts := {}
	var titles := {"championship": "Campeonato", "imperial": "Torneio Imperial", "friendly": "Amistoso", "shop": "Loja",
		"eggs": "Ovos", "notebook": "Caderno de palavras", "slots": "Vagas e venda", "breeding": "Procriação",
		"memorial": "Memorial", "game": "Jogo"}
	for screen: String in titles:
		texts[screen] = check_screen(main, screen, [], titles[screen], "Voltar")
	for dragon: Dragon in main.game.dragons:
		texts["sheet"] = check_screen(main, "sheet", [dragon.id], dragon.name, "Voltar")
	texts["week"] = check_screen(main, "week", [], "", "Jogo")
	return texts


func test_main_scene_opens_every_screen_of_a_new_game() -> bool:
	var main := open_main_scene()
	check(main.game != null and main.game.week == 1, "with no save, the scene starts a new game")
	var texts := check_every_screen(main)
	check("Pendências" in texts["week"] and "Passar 1 semana" in texts["week"], "the Week screen shows the pending items and the buttons")
	var ignis: Dragon = main.game.dragons[0]
	var card: Array = texts["week"].slice(texts["week"].find(ignis.name))
	check(card.size() > 1 and card[1] == "Fêmea" and card[2].begins_with("Poder ") and card[3].begins_with("Vitalidade ")
		and card[4].begins_with("Esta semana: ") and card[5] == "Ficha",
		"the card of Ignis shows the name, the sex, the Poder, the Vitalidade, the action and Ficha (got %s)" % [card])
	var plan: Dictionary = main.game.week_plan(ignis.id)
	for i in Screen.STATE_NAMES.size():
		var bar := "%s %d · %s" % [Screen.STATE_NAMES[i], plan["state"][i],
			StateWords.describe(i, plan["state"][i], ignis.sex, main.game.rules)["word"]]
		check(bar in card, "the card of Ignis has the bar %s (got %s)" % [bar, card])
	var more: Array[String] = ["Mais", "Competir", "Campeonato", "Torneio Imperial", "Amistoso", "Rancho", "Loja", "Ovos",
		"Procriação", "Vagas e venda", "Registros", "Caderno de palavras", "Memorial", "Jogo"]
	check(texts["week"].slice(-more.size()) == more, "the Mais menu has 3 groups with 10 buttons (got %s)" % [texts["week"]])
	main.free()
	return true


func test_main_scene_opens_every_screen_of_a_game_of_many_weeks() -> bool:
	var game := Game.start(load_rules(), 7)
	game.money += 100000
	game.buy_egg(0)
	game.buy_egg(0)
	game.start_incubation(game.eggs[0].id)
	game.enter_championship(game.dragons[0].id)
	# The birth and the Campeonato match come in other weeks: the report shows the last of each.
	var events := {"births": [], "championship_matches": []}
	for i in 15:
		var week_report := game.advance_week()
		for key: String in events:
			if not week_report[key].is_empty():
				events[key] = week_report[key]
	check(game.start_incubation(game.eggs[0].id, "MACAS") == "", "the second egg goes to the incubation with a word")
	var young: Dragon = game.dragons[1]
	young.age = 75
	check(game.enter_friendly(young.id, 10) == "", "the young dragon has an Amistoso")
	var report := game.advance_week()
	report.merge(events, true)
	check(not report["championship_matches"].is_empty() and not game.championship_match().is_empty(),
		"the report has a Campeonato match, and the dragon has a match this week")

	var main := open_main_scene(game, report)
	check(main.game.week == game.week, "the scene opens the save")
	var texts := check_every_screen(main)
	check(texts["week"].any(func(text: String) -> bool: return text.begins_with("Nasceu")), "the Week screen shows the birth card")
	check(texts["week"].any(func(text: String) -> bool: return text.begins_with("Campeonato:")), "the Week screen shows the match")
	check("Sua inscrição" in texts["championship"] and texts["championship"].any(func(text: String) -> bool:
		return text.begins_with("Inscrito na temporada")), "the Campeonato screen shows the Inscrição")
	check(texts["friendly"].any(func(text: String) -> bool: return text.begins_with(young.name + " contra")),
		"the Amistoso screen shows the marked Amistoso")
	check(texts["eggs"].any(func(text: String) -> bool: return text.begins_with("Em incubação")) and "Encantamento: MACAS (base 0esp)" in texts["eggs"],
		"the Ovos screen shows the Incubação with its word")
	var rival: int = game.championship_match()["opponent"]
	var rival_texts := check_screen(main, "rival", [rival], game.championship.rivals[rival].name, "Voltar")
	check(rival_texts.any(func(text: String) -> bool: return text.begins_with("Temperamento")), "the Rival screen shows the temperament")
	main.free()
	return true


func test_top_bar_follows_the_weeks_the_purchases_and_the_sales() -> bool:
	var main := open_main_scene()
	var game: Game = main.game
	var week: WeekScreen = main.screen("week")
	week.on_advance_week()
	week.on_advance_until_alert()
	check(game.week > 2, "the game passed weeks")
	check_top_bar(main, "week")
	main.open_screen("shop")
	var shop: ShopScreen = main.screen("shop")
	var money := game.money
	shop.on_buy_egg(0)
	check(game.money < money, "the egg is bought")
	check_top_bar(main, "shop")
	main.open_screen("eggs")
	money = game.money
	(main.screen("eggs") as EggsScreen).on_sell_egg(game.eggs[0].id)
	check(game.money > money, "the egg is sold")
	check_top_bar(main, "eggs")
	main.free()
	return true


## The report cards fade in after the week buttons; the report shows at once, with no error.
func test_main_scene_shows_the_report_after_the_week_buttons() -> bool:
	var main := open_main_scene()
	for button: String in ["Passar 1 semana", "Avançar até um aviso"]:
		var counter := ErrorCounter.new()
		OS.add_logger(counter)
		for node in main.content.find_children("*", "Button", true, false):
			if node.text == button and not node.is_queued_for_deletion():
				node.pressed.emit()
				break
		OS.remove_logger(counter)
		var texts := screen_texts(main.content)
		check(counter.errors.is_empty(), "%s draws the report with no error (got %s)" % [button, counter.errors])
		check("O que aconteceu" in texts and "Passar 1 semana" in texts, "after %s, the Week shows the report (got %s)"
			% [button, texts])
	main.free()
	return true


# --- Confirm panel (spec #115, ticket #123) ---

## The first button with this text under the node, or null.
func find_button(node: Node, text: String) -> Button:
	for child in node.get_children():
		if child is Button and child.text == text:
			return child
		var found := find_button(child, text)
		if found != null:
			return found
	return null


func test_confirm_panel_cancel_does_nothing_and_the_danger_button_runs_the_action() -> bool:
	var parent := Control.new()
	root.add_child(parent)
	var runs := [0]
	var action := func() -> void: runs[0] += 1
	var panel := Components.confirm(parent, "Vender Ignis por 100?", action, "Vender")
	check(panel.get_parent() == parent and "Vender Ignis por 100?" in screen_texts(panel),
		"the panel shows the question (got %s)" % [screen_texts(panel)])
	var danger := find_button(panel, "Vender")
	check(danger != null and danger.theme_type_variation == &"DangerButton", "the confirm button is a danger button")
	find_button(panel, "Cancelar").pressed.emit()
	check(runs[0] == 0 and panel.is_queued_for_deletion(), "Cancelar closes the panel and does nothing")
	panel = Components.confirm(parent, "Novo jogo?", action)
	find_button(panel, "Sim").pressed.emit()
	check(runs[0] == 1 and panel.is_queued_for_deletion(), "the danger button closes the panel and runs the action once")
	parent.free()
	return true


## The confirm panel open on the main scene now (the last child), or null.
func open_confirm_panel(main: Control) -> Control:
	var last := main.get_child(-1)
	return last if last is ColorRect and not last.is_queued_for_deletion() else null


func test_every_confirmation_of_the_screens_uses_the_confirm_panel() -> bool:
	var main := open_main_scene()
	var game: Game = main.game
	var dragon: Dragon = game.dragons[0]
	# With an egg, the last dragon can be sold.
	game.money += 100000
	check(game.buy_egg(0) == "", "an egg is bought")
	main.open_screen("slots")
	(main.screen("slots") as SlotsScreen).on_sell_dragon(dragon.id, func() -> void: pass)
	var panel := open_confirm_panel(main)
	check(panel != null and find_button(panel, "Vender") != null, "the sale asks in the panel, with a Vender button")
	find_button(panel, "Cancelar").pressed.emit()
	check(game.dragon_of(dragon.id) != null, "Cancelar keeps the dragon")
	(main.screen("slots") as SlotsScreen).on_sell_dragon(dragon.id, func() -> void: pass)
	find_button(open_confirm_panel(main), "Vender").pressed.emit()
	check(game.dragon_of(dragon.id) == null, "Vender sells the dragon")

	var game_screen: GameScreen = main.screen("game")
	game_screen.on_new_game()
	panel = open_confirm_panel(main)
	check(panel != null and find_button(panel, "Novo jogo") != null, "the new game asks in the panel, with a Novo jogo button")
	find_button(panel, "Cancelar").pressed.emit()
	check(main.game == game, "Cancelar keeps the game")
	var save := JSON.stringify(SaveFormat.make(Game.start(load_rules(), 3), {}))
	game_screen.on_import_text(save)
	panel = open_confirm_panel(main)
	check(panel != null and find_button(panel, "Importar") != null, "the import asks in the panel, with an Importar button")
	find_button(panel, "Importar").pressed.emit()
	check(main.game != game, "Importar loads the save")
	main.free()
	return true


# --- Hints of the Glossário (spec #115, seam 2) ---

func test_glossary_gives_the_definition_of_a_known_term_only() -> bool:
	check(Glossary.definition("Vitalidade") == "quanto dano o dragão aguenta numa luta. É a média dos 6 stats treináveis × o fator de idade. Não é treinada e é cheia em toda luta.",
		"a known term gives its definition (got %s)" % Glossary.definition("Vitalidade"))
	check(Glossary.definition("Abacaxi") == "", "an unknown term gives an empty text")
	return true


## The 2 copies change together: each definition of the data file is in vault/llm/Glossário.md, as
## "**Term**: definition." The vault term may have more words or brackets, e.g. "Campeonato (Real)" or
## "Torneio (Imperial)".
func test_glossary_has_the_text_of_the_vault() -> bool:
	var vault := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../vault/llm/Glossário.md"))
	check(not vault.is_empty(), "the test reads the Glossário of the vault")
	var terms: Dictionary = (load(Glossary.PATH) as Glossary).terms
	check(terms.size() > 50, "the data file has the terms the UI shows")
	for term: String in terms:
		var found := false
		for line in vault.split("\n"):
			if line.replace("(", "").replace(")", "").begins_with("**" + term) and line.contains("**: " + terms[term] + " Ver [["):
				found = true
		check(found, "the definition of %s is the text of the vault" % term)
	return true


## The hint of a control: the tooltip the mouse shows. A label ignores the mouse by default, so a
## label with a hint must let it pass.
func hint_of(control: Control) -> String:
	return control.tooltip_text if control.mouse_filter != Control.MOUSE_FILTER_IGNORE else ""


func test_a_term_shows_its_definition_in_a_hint() -> bool:
	var box := VBoxContainer.new()
	var term := Components.term(box, "Fadiga 52", "Fadiga")
	var hint := hint_of(term)
	check(term.text == "Fadiga 52" and term.get_parent() == box, "the term shows its text")
	check(hint.begins_with("Fadiga: atributo de estado de 0 a 100%.") and hint.ends_with("na luta."),
		"the hint has the term and its definition (got %s)" % hint)
	check(Array(hint.split("\n")).all(func(line: String) -> bool: return line.length() <= Components.HINT_LINE_LENGTH),
		"the long definition wraps, so the hint stays on the screen (got %s)" % hint)
	check(hint_of(Components.term(box, "Poder")).begins_with("Poder: indicador"), "with no term, the text is the term")
	check(hint_of(Components.term(box, "Dinheiro")) == "", "a word that is not in the Glossário has no hint")
	var row := Label.new()
	Components.set_hint(row, ["Poder", "Abacaxi", "Fome"])
	check(hint_of(row).begins_with("Poder: ") and hint_of(row).contains("\n\nFome: ") and not hint_of(row).contains("Abacaxi"),
		"a control can have the hint of many terms (got %s)" % hint_of(row))
	box.free()
	row.free()
	return true


func test_top_bar_terms_have_hints() -> bool:
	var main := open_main_scene()
	check(hint_of(main.get_node("Layout/TopBar/Row/Week")).begins_with("Semana: unidade mínima"), "the week of the top bar has a hint")
	check(hint_of(main.get_node("Layout/TopBar/Row/Slots")).begins_with("Vaga: lugar"), "the slots of the top bar have a hint")
	check(hint_of(main.get_node("Layout/TopBar/Row/Prestige")).begins_with("Prestígio: pontos"), "the prestige of the top bar has a hint")
	main.free()
	return true


## The terms that have a hint on a screen: the first word of each part of each hint.
func hinted_terms(node: Node) -> Array[String]:
	var terms: Array[String] = []
	for child in node.get_children():
		# A node waiting for queue_free is from the screen before.
		if child.is_queued_for_deletion():
			continue
		if child is Control:
			for part in hint_of(child).split("\n\n", false):
				terms.append(part.get_slice(":", 0))
		terms.append_array(hinted_terms(child))
	return terms


func test_week_terms_have_hints() -> bool:
	var main := open_main_scene()
	var terms := hinted_terms(main.content)
	for term: String in ["Pendência", "Poder", "Vitalidade", "Fadiga", "Tensão", "Motivação", "Fome"]:
		check(term in terms, "the Week of a new game has the hint of %s (got %s)" % [term, terms])
	main.free()
	var game := Game.start(load_rules(), 3)
	var report := game.advance_week()
	report["prestige_change"] = 5
	report["admin_fee"] = 10
	main = open_main_scene(game, report)
	terms = hinted_terms(main.content)
	for term: String in ["Relatório da semana", "Prestígio", "Gasto administrativo"]:
		check(term in terms, "the report of the Week has the hint of %s (got %s)" % [term, terms])
	main.free()
	return true


# --- Welcome card (spec #115) ---

func test_welcome_card_shows_only_before_the_first_week() -> bool:
	var main := open_main_scene()
	var texts := screen_texts(main.content)
	check("Bem-vindo ao rancho!" in texts, "the Week of a new game shows the welcome card (got %s)" % [texts])
	check(texts.any(func(text: String) -> bool: return text.begins_with("Cuide da Ignis")),
		"the welcome card starts the cycle with the starting dragon (got %s)" % [texts])
	(main.screen("week") as WeekScreen).on_advance_week()
	check(not "Bem-vindo ao rancho!" in screen_texts(main.content), "the welcome card goes after 1 week")
	var game: Game = main.game
	var report: Dictionary = main.last_report
	main.free()
	main = open_main_scene(game, report)
	check(main.game.week == 2 and not "Bem-vindo ao rancho!" in screen_texts(main.content),
		"the welcome card does not come back when the save opens")
	main.free()
	return true


# --- 12-week grid of the sheet (spec #115, ticket #121) ---

func grid_actions(grid: Array[Dictionary]) -> Array[int]:
	var actions: Array[int] = []
	for entry in grid:
		actions.append(entry["action"])
	return actions


func test_week_grid_shows_the_plan_of_the_list_and_the_phase_changes() -> bool:
	var game := Game.start(load_rules(), 5)
	var dragon: Dragon = game.dragons[0]
	var g := GOLPE_TRAINING
	var rest := Routine.REST
	var steps: Array[int] = [g, rest]
	game.set_routine(dragon.id, steps, [])
	dragon.age = 99
	var grid := SheetScreen.week_grid(game, dragon, steps)
	check(grid.size() == 12 and grid[0]["week"] == game.week and grid[11]["week"] == game.week + 11,
		"the grid has the 12 next weeks (got %s)" % [grid])
	check(grid_actions(grid) == [g, rest, g, rest, g, rest, g, rest, g, rest, g, rest],
		"the grid repeats the list (got %s)" % [grid_actions(grid)])
	check(grid[0]["age"] == 99 and grid[0]["events"].is_empty() and grid[1]["events"] == ["Fase: Adulto"],
		"in week 100 of life the dragon gets to the Adulto phase (got %s)" % [grid.slice(0, 2)])
	dragon.routine.next_step = 1
	check(SheetScreen.week_grid(game, dragon, steps)[0]["action"] == rest, "the grid starts at the next step of the list")
	var draft: Array[int] = [rest, g, g]
	check(grid_actions(SheetScreen.week_grid(game, dragon, draft)).slice(0, 4) == [rest, g, g, rest],
		"a changed list starts again at step 1, as the save of the routine does")
	return true


func test_week_grid_rests_the_filhote_and_ends_in_the_week_of_the_death() -> bool:
	var game := Game.start(load_rules(), 6)
	var dragon: Dragon = game.dragons[0]
	var g := GOLPE_TRAINING
	var rest := Routine.REST
	var steps: Array[int] = [g, rest]
	game.set_routine(dragon.id, steps, [])
	dragon.age = 12
	var grid := SheetScreen.week_grid(game, dragon, steps)
	check(grid_actions(grid).slice(0, 5) == [rest, rest, rest, g, rest],
		"the Filhote rests until week 14 of life, and its list does not move (got %s)" % [grid_actions(grid)])
	check(grid[2]["events"] == ["Fase: Jovem"], "in week 15 of life the dragon is Jovem (got %s)" % [grid[2]])
	dragon.age = 296
	grid = SheetScreen.week_grid(game, dragon, steps)
	check(grid.size() == 4 and grid[3]["age"] == 299 and grid[3]["events"] == ["Morte"],
		"the grid ends in the week of the death (got %s)" % [grid])
	return true


func test_week_grid_shows_the_conception_and_the_gestation() -> bool:
	var pair := game_with_pair(34)
	var game: Game = pair[0]
	var father: Dragon = pair[1]
	var mother: Dragon = pair[2]
	check(game.conceive(father.id, mother.id) == "", "the pair conceives in this week")
	var grid := SheetScreen.week_grid(game, mother, mother.routine.steps)
	check(grid[0]["action"] == Game.CONCEPTION and grid[0]["events"] == ["Gestação 1/9"],
		"the mother conceives in week 1 of the gestation (got %s)" % [grid[0]])
	check(grid[1]["action"] == mother.routine.steps[mother.routine.next_step], "the conception does not move the list")
	check(grid[8]["events"] == ["Gestação 9/9", "Ovo"] and grid[9]["events"].is_empty(),
		"the egg comes in week 9 of the gestation (got %s)" % [grid.slice(8, 10)])
	var father_grid := SheetScreen.week_grid(game, father, father.routine.steps)
	check(father_grid[0]["action"] == Game.CONCEPTION and father_grid[0]["events"].is_empty(), "the father has no gestation")
	game.conceptions.clear()
	mother.gestation_week = 7
	grid = SheetScreen.week_grid(game, mother, mother.routine.steps)
	check(grid[0]["events"] == ["Gestação 7/9"] and grid[2]["events"] == ["Gestação 9/9", "Ovo"],
		"a gestation in its week 7 gives the egg in 2 weeks (got %s)" % [grid.slice(0, 3)])
	return true


func test_week_grid_shows_the_entered_matches() -> bool:
	var game := Game.start(load_rules(), 7)
	game.money += 100000
	var dragon: Dragon = game.dragons[0]
	check(game.enter_championship(dragon.id) == "", "the dragon enters the Campeonato")
	# The dragon gets its place in the tables when the entries close, at the end of week 12.
	for i in 12:
		game.advance_week()
	check(game.enter_friendly(dragon.id, 10) == "", "the dragon has the next Amistoso")
	var grid := SheetScreen.week_grid(game, dragon, dragon.routine.steps)
	check(grid[0]["week"] == 13, "the grid starts in week 13")
	for entry in grid:
		var week_of_year: int = Calendar.date(entry["week"])["week_of_year"]
		var expected: Array[String] = []
		# The Campeonato plays every 2 weeks from week 13 (data/championship_rules.tres).
		if week_of_year % 2 == 1:
			expected.append("Partida de competição")
		if week_of_year == 14:
			expected.append("Amistoso")
		check(entry["events"] == expected, "week %d of the year shows %s (got %s)" % [week_of_year, expected, entry["events"]])
	return true


## The sheet in 2 columns: the summary, the state bars of the Week, the stats and the history on the left; the grid
## over the routine on the right; Renomear, then the red Vender apart, at the end (ticket #121).
func test_sheet_shows_2_columns_the_grid_over_the_routine_and_a_red_sale() -> bool:
	var main := open_main_scene()
	var game: Game = main.game
	var dragon: Dragon = game.dragons[0]
	main.open_screen("sheet", [dragon.id])
	var left: Node = main.content.find_child("Left", true, false)
	var right: Node = main.content.find_child("Right", true, false)
	check(left != null and right != null and left.get_parent() == right.get_parent(), "the sheet has 2 columns side by side")
	var left_texts := screen_texts(left)
	var plan := game.week_plan(dragon.id)
	for i in Screen.STATE_NAMES.size():
		var bar := "%s %d · %s" % [Screen.STATE_NAMES[i], plan["state"][i],
			StateWords.describe(i, plan["state"][i], dragon.sex, game.rules)["word"]]
		check(bar in left_texts, "the left column has the bar of the Week %s (got %s)" % [bar, left_texts])
	for text: String in [dragon.name, "Stats", "Resistências", "Histórico de " + dragon.name]:
		check(text in left_texts, "the left column has %s (got %s)" % [text, left_texts])
	var right_texts := screen_texts(right)
	check(right_texts.find("Próximas 12 semanas") != -1 and right_texts.find("Próximas 12 semanas") < right_texts.find("Rotina"),
		"the grid is over the routine (got %s)" % [right_texts])
	var grid: Node = right.find_child("Grid", true, false)
	check(screen_texts(grid).count("Descansar") == 12, "the grid of a dragon that only rests has 12 rests (got %s)" % [screen_texts(grid)])
	var step: OptionButton = right.find_children("*", "OptionButton", true, false)[0]
	step.select(0)
	step.item_selected.emit(0)
	grid = right.find_child("Grid", true, false)
	check(screen_texts(grid).count("Treino Golpe") == 12, "a new step changes the grid at once (got %s)" % [screen_texts(grid)])
	var terms := hinted_terms(main.content)
	for term: String in ["Poder", "Vitalidade", "Resistência", "Fadiga", "Tensão", "Motivação", "Fome"]:
		check(term in terms, "the sheet has the hint of %s (got %s)" % [term, terms])
	var texts := screen_texts(main.content)
	var sale := "Vender por %d" % game.dragon_sale_price(dragon)
	check(texts.slice(-3) == ["Renomear", sale, "Voltar"], "Renomear, then Vender, are at the end (got %s)" % [texts])
	var sell := find_button(main.content, sale)
	var rename := find_button(main.content, "Renomear")
	check(sell.theme_type_variation == &"DangerButton" and sell.get_index() > rename.get_index() + 1,
		"Vender is red and apart from Renomear")
	sell.pressed.emit()
	check(open_confirm_panel(main) != null and find_button(open_confirm_panel(main), "Vender") != null,
		"Vender asks in the confirm panel")
	main.free()
	return true


# --- Competition screens (spec #115, ticket #122) ---

## A game with a Campeonato match of Ignis this week. Returns the game.
func game_with_a_championship_match() -> Game:
	var game := Game.start(load_rules(), 7)
	game.enter_championship(game.dragons[0].id)
	while game.championship_match().is_empty() and game.week < 40:
		game.advance_week()
	check(not game.championship_match().is_empty(), "Ignis has a Campeonato match this week")
	return game


## The first label with this text under the node, or null.
func find_label(node: Node, text: String) -> Label:
	for child in node.get_children():
		# A node waiting for queue_free is from the screen before.
		if child.is_queued_for_deletion():
			continue
		if child is Label and child.text == text:
			return child
		var found := find_label(child, text)
		if found != null:
			return found
	return null


## The panel (card) that holds a node, or null.
func panel_of(node: Node) -> PanelContainer:
	while node != null and not node is PanelContainer:
		node = node.get_parent()
	return node


## The 2 histories are in 2 panels of the same row, and the 2 panels have the same width.
func check_histories_side_by_side(main: Control, screen: String, dragon: String, rival: String) -> void:
	var dragon_label := find_label(main.content, "Histórico de %s" % dragon)
	var rival_label := find_label(main.content, "Histórico de %s" % rival)
	check(dragon_label != null and rival_label != null, "the %s screen shows the 2 histories" % screen)
	if dragon_label == null or rival_label == null:
		return
	var left := panel_of(dragon_label)
	var right := panel_of(rival_label)
	check(left != null and right != null and left != right and left.get_parent() == right.get_parent()
		and left.get_parent() is HBoxContainer, "on the %s screen the 2 histories are panels side by side" % screen)
	if left == null or right == null:
		return
	check(left.size_flags_horizontal & Control.SIZE_EXPAND and right.size_flags_horizontal & Control.SIZE_EXPAND
		and left.size_flags_stretch_ratio == right.size_flags_stretch_ratio,
		"on the %s screen the 2 history panels have the same width" % screen)


func test_fight_preparation_shows_the_2_histories_side_by_side_in_equal_panels() -> bool:
	var game := game_with_a_championship_match()
	var ignis: Dragon = game.dragons[0]
	var main := open_main_scene(game)
	main.open_screen("championship")
	check_histories_side_by_side(main, "championship", ignis.name,
		game.championship.rivals[game.championship_match()["opponent"]].name)
	main.open_screen("friendly", [ignis.id])
	var opponent := game.friendly_opponent(ignis.id)
	check(opponent != null, "Ignis has an opponent for the Amistoso")
	if opponent != null:
		check_histories_side_by_side(main, "friendly", ignis.name, opponent.name)
	main.free()
	return true


func test_competition_terms_have_hints() -> bool:
	var game := game_with_a_championship_match()
	var main := open_main_scene(game)
	var cases := {
		"championship": [[], ["Foco", "Guarda", "Resistência", "Rounds2die", "Poder", "Histórico"]],
		"rival": [[game.championship_match()["opponent"]], ["Resistência", "Rounds2die", "Poder", "Temperamento", "Histórico", "Foco", "Guarda"]],
		"friendly": [[game.dragons[0].id], ["Foco", "Guarda", "Resistência", "Rounds2die", "Poder", "Histórico"]],
	}
	for screen: String in cases:
		main.open_screen(screen, cases[screen][0])
		var terms := hinted_terms(main.content)
		for term: String in cases[screen][1]:
			check(term in terms, "the %s screen has the hint of %s (got %s)" % [screen, term, terms])
	main.free()
	return true


# --- Scroll of the screens (spec #115, review) ---

## A new screen opens at its top. A redraw of the same screen after a command (e.g. a change of the
## routine on the sheet) keeps the place of the player.
func test_a_new_screen_opens_at_the_top_and_a_redraw_keeps_the_scroll() -> bool:
	var main := open_main_scene()
	var scroll: ScrollContainer = main.get_node("Layout/Margin/Scroll")
	var dragon: Dragon = main.game.dragons[0]
	# The test has no frame, so the container does not measure the content: the scroll gets a range here.
	scroll.get_v_scroll_bar().max_value = 10000
	scroll.scroll_vertical = 40
	check(scroll.scroll_vertical == 40, "the Week is scrolled")
	main.open_screen("sheet", [dragon.id])
	check(scroll.scroll_vertical == 0, "the sheet opens at its top (got %d)" % scroll.scroll_vertical)
	scroll.scroll_vertical = 40
	var step: OptionButton = main.content.find_children("*", "OptionButton", true, false)[0]
	step.select(0)
	step.item_selected.emit(0)
	(main.screen("sheet") as SheetScreen).draw(dragon.id)
	check(scroll.scroll_vertical == 40, "a redraw of the sheet keeps the scroll (got %d)" % scroll.scroll_vertical)
	main.open_screen("week")
	check(scroll.scroll_vertical == 0, "the Week opens at its top (got %d)" % scroll.scroll_vertical)
	main.free()
	return true


## The refusal of Renomear on the birth card shows at the top of the Week, as on the sheet, where the
## player sees it, and only once.
func test_rename_refusal_on_the_week_shows_at_the_top_once() -> bool:
	var game := Game.start(load_rules(), 3)
	var dragon: Dragon = game.dragons[0]
	var report := game.advance_week()
	report["births"] = [dragon.id]
	var main := open_main_scene(game, report)
	var field: LineEdit = main.content.find_children("*", "LineEdit", true, false)[0]
	field.text = " "
	find_button(main.content, "Renomear").pressed.emit()
	var texts := screen_texts(main.content)
	var refusal := texts.find("O nome não pode ficar vazio.")
	check(refusal != -1 and refusal < texts.find("O que aconteceu"),
		"the refusal shows at the top of the Week, before the report (got %s)" % [texts])
	check(texts.count("O nome não pode ficar vazio.") == 1, "the refusal shows once (got %s)" % [texts])
	main.open_screen("week")
	check(not "O nome não pode ficar vazio." in screen_texts(main.content), "the refusal does not come back")
	main.free()
	return true


## The index of the first text that has this part, or -1.
func index_of_text(texts: Array[String], part: String) -> int:
	for i in texts.size():
		if texts[i].contains(part):
			return i
	return -1


## The report shows the important items first (spec #115, story 14): danger, warning, good, then neutral, in
## the order of the report inside each kind. The Avisos stay together. The closed actions of the week are last.
func test_week_report_shows_the_important_items_first() -> bool:
	var game := Game.start(load_rules(), 3)
	var dragon: Dragon = game.dragons[0]
	var report := game.advance_week()
	report["births"] = [dragon.id]
	report["limits"] = [{"dragon": dragon.id, "attribute": Routine.Attribute.FATIGUE, "value": 80}]
	report["hunger_limits"] = [{"dragon": dragon.id, "value": 80}]
	report["refusals"] = [dragon.id]
	report["prestige_change"] = 5
	report["shop_refreshed"] = true
	report["stop"] = "alert"
	report["weeks"] = 1
	report["alerts"] = [{"kind": "hunger", "text": "Aviso de Fome"}, {"kind": "fatigue", "text": "Aviso de Fadiga"}]
	var main := open_main_scene(game, report)
	var texts := screen_texts(main.content)
	var expected := ["chegou a Fome", "Avisos", "Aviso de Fome", "Aviso de Fadiga", "chegou a Fadiga", "recusou a ação",
		"Nasceu", "Prestígio", "Gasto administrativo", "A loja trocou", "Ações da semana", "Pendências"]
	var indexes: Array[int] = []
	for part: String in expected:
		indexes.append(index_of_text(texts, part))
	var sorted := indexes.duplicate()
	sorted.sort()
	check(not -1 in indexes and indexes == sorted, "the report shows %s in this order (got %s)" % [expected, texts])
	main.free()
	return true


## The fill of a state bar has the colour of the texts of its kind (ui/theme.tres): orange for a warning,
## the text colour for a neutral bar.
func test_state_bar_has_the_colour_of_its_kind() -> bool:
	var box := VBoxContainer.new()
	var cases := {Components.Kind.WARNING: Color("#c76a12"), Components.Kind.DANGER: Color("#b3362b"),
		Components.Kind.NEUTRAL: Color("#4a3527")}
	for kind: Components.Kind in cases:
		var row := Components.state_bar(box, "Fadiga 60 · Cansada", 60, 0, 100, kind, "▲12")
		var bar: ProgressBar = row.find_children("*", "ProgressBar", true, false)[0]
		var fill := (bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color
		check(fill.is_equal_approx(cases[kind]), "a bar of kind %d has the colour %s (got %s)" % [kind, cases[kind], fill])
	box.free()
	return true


func test_training_names_follow_the_trainings() -> bool:
	check(Screen.TRAINING_NAMES == ["Golpe", "Mordida", "Fogo", "Geral", "Velocidade", "Precisão", "Inteligência"],
		"the names are in the order of TrainingRules.Training (got %s)" % [Screen.TRAINING_NAMES])
	check(Screen.TRAINING_NAMES.size() == TrainingRules.Training.size(), "each training has a name")
	return true


## At 1280×720 the sheet has about 590 px per column. A state bar that needs more pushes the grid of the
## right column, and its events wrap letter by letter (review of spec #115).
func test_state_bar_can_shrink_so_the_sheet_has_room_for_the_grid() -> bool:
	var box := VBoxContainer.new()
	var row := Components.state_bar(box, "Motivação -49 · Desanimada", -49, -100, 100, Components.Kind.WARNING, "▼100")
	var width := row.get_combined_minimum_size().x
	check(width <= 300, "the longest state bar needs 300 px or less (got %d)" % width)
	box.free()
	var main := open_main_scene()
	main.open_screen("sheet", [main.game.dragons[0].id])
	var left: Control = main.content.find_child("Left", true, false)
	var right: Control = main.content.find_child("Right", true, false)
	check(right.size_flags_stretch_ratio > left.size_flags_stretch_ratio, "the grid column of the sheet is the wider one")
	main.free()
	return true
