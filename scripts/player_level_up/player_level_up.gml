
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
	if store.game.level = global.tuning.level.max_level {
	    display_banner_message("You have reached the highest level")
	    exit
	}
    
	// legacy_level_up_increase_stats() // stats increase before customization
	level_up_increase_stats()
	
	store.game.level += 1 // level up!
    store.game.hp_last = store.game.max_hp
    
	if instance_exists(obj_player)
	{
		// level up effect!
	    instance_create(obj_player.x,obj_player.y-40,obj_level_up_fx)
	    obj_player.hp = store.game.max_hp // give the player full health
		
		update_player_stats()
	}
    
	// display message if there is one
	level_up_display_message()
}


function level_up_increase_stats()
{
	// the highest tier the current level has reached (tuning.level.tiers)
	var tiers = global.tuning.level.tiers
	var tier = tiers[0]
	for (var i = 1; i < array_length(tiers); i++)
	{
		if store.game.level >= tiers[i].from_level { tier = tiers[i] }
	}

	store.game.stat_points += tier.stat_points

	store.game.max_exp += tier.max_exp

	store.game.max_hp += tier.max_hp
	store.game.attack += tier.attack + tier.attack_per_level * store.game.level
	store.game.defence += tier.defence
	store.game.accuracy += tier.accuracy
}




function legacy_level_up_increase_stats()
{

	if store.game.level >= 30
	{
		store.game.attack += store.game.level // TODO - is this OP, increase attack based on current level
		store.game.max_hp += 50
		store.game.max_exp += 150
		
		// store.game.attack += 10
		store.game.defence += 4
		store.game.accuracy += 4
		
		exit
	}
	
	
	if store.game.level >= 20
	{
		store.game.max_hp += 30
		store.game.max_exp += 100
		store.game.attack += store.game.level
		// store.game.attack += 5
		store.game.defence += 2
		store.game.accuracy += 2
		
		exit
	}
	
	// selecting a class will increase status
	if store.game.level == 10 
	{ 
		store.game.walk_speed += 1
		// store.game.jump += 1
	}

	if store.game.level >= 10
	{
		store.game.max_hp += 10
		store.game.max_exp += 20
		
		store.game.attack += 3
		store.game.defence += 1
		store.game.accuracy += 1
		exit
	}
	

	
	store.game.max_hp += 5
	store.game.max_exp += 20
    
	store.game.attack += 1
	// store.game.defence += 1
	// store.game.accuracy += 1
	// store.game.jump += 0.1
	// store.game.walk_speed += 0.1
}


