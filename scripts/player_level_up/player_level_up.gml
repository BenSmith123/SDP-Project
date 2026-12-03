
function level_up()
{
	if store.game.experience >= store.game.max_exp
	{
		// set exp to remaining exp after levelup
		store.game.experience = store.game.experience - store.game.max_exp
		store.game.statistics.total_experience += store.game.experience

		// if you still have more exp, level again!
		if store.game.experience >= store.game.max_exp { level_up() }
	}

	// level limit
	if store.game.level == global.tuning.level.max_level
	{
		display_banner_message("You have reached the highest level")
		exit
	}

	store.game.max_exp += level_up_tier().max_exp
	stats_grant_level_points()

	store.game.level += 1 // level up!

	// the level's hp growth lands through the recompute; a level-up also heals to full
	with (obj_player)
	{
		recompute_stats()
		hp = max_hp
		instance_create(x, y - 40, obj_level_up_fx)
	}
	store.game.hp_last = get_player_stats().hp

	level_up_display_message()
}


/// the exp tier for the level being left (tuning.level.tiers - highest from_level <= level)
function level_up_tier()
{
	var tiers = global.tuning.level.tiers
	var tier = tiers[0]
	for (var i = 1; i < array_length(tiers); i++)
	{
		if store.game.level >= tiers[i].from_level { tier = tiers[i] }
	}
	return tier
}


function level_up_display_message()
{
	var points = global.tuning.stats.points_per_level

	if store.game.level == 2
	{
		display_banner_message($"Level up! +{points} stat points#Open Stats to build your character")
		exit
	}

	if store.game.level == 5
	{
		display_banner_message("Congratulations on reaching level 5#[+100 coins]")
		store.game.coins += 100
		store.game.statistics.coins_collected += 100
		exit
	}

	display_banner_message($"Level {store.game.level}#[+{points} stat points]")
}
