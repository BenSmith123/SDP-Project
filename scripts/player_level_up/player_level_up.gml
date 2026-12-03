
function level_up() 
{
	if global.experience >= global.max_exp
	{
		// set exp to remaining exp after levelup
		global.experience = global.experience - global.max_exp
		global.total_experience += global.experience
		
		// if you still have more exp, level again!
		if global.experience >= global.max_exp { level_up() }
	}

	// level limit
	if global.level = global.tuning.level.max_level {
	    display_banner_message("You have reached the highest level")
	    exit
	}
    
	// legacy_level_up_increase_stats() // stats increase before customization
	level_up_increase_stats()
	
	global.level += 1 // level up!
    global.hp_last = global.max_hp
    
	if instance_exists(obj_player)
	{
		// level up effect!
	    instance_create(obj_player.x,obj_player.y-40,obj_level_up_fx)
	    obj_player.hp = global.max_hp // give the player full health
		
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
		if global.level >= tiers[i].from_level { tier = tiers[i] }
	}

	global.stat_points += tier.stat_points

	global.max_exp += tier.max_exp

	global.max_hp += tier.max_hp
	global.attack += tier.attack + tier.attack_per_level * global.level
	global.defence += tier.defence
	global.accuracy += tier.accuracy
}




function legacy_level_up_increase_stats()
{

	if global.level >= 30
	{
		global.attack += global.level // TODO - is this OP, increase attack based on current level
		global.max_hp += 50
		global.max_exp += 150
		
		// global.attack += 10
		global.defence += 4
		global.accuracy += 4
		
		exit
	}
	
	
	if global.level >= 20
	{
		global.max_hp += 30
		global.max_exp += 100
		global.attack += global.level
		// global.attack += 5
		global.defence += 2
		global.accuracy += 2
		
		exit
	}
	
	// selecting a class will increase status
	if global.level == 10 
	{ 
		global.walk_speed += 1
		// global.jump += 1
	}

	if global.level >= 10
	{
		global.max_hp += 10
		global.max_exp += 20
		
		global.attack += 3
		global.defence += 1
		global.accuracy += 1
		exit
	}
	

	
	global.max_hp += 5
	global.max_exp += 20
    
	global.attack += 1
	// global.defence += 1
	// global.accuracy += 1
	// global.jump += 0.1
	// global.walk_speed += 0.1
}


