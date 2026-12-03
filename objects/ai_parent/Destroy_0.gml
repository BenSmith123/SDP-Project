if spawner != noone { spawner.mob_count -= 1 }

// knocked off the map: no body, and the loot lands where it last stood (anything dropped below the room is lost)
if fell_off_map
{
	x = last_ground_x
	y = last_ground_y
}

// create the dead body for AI
var dead_body = instance_create(x,y,obj_ai_dead)
dead_body.sprite_index = sprite_dead
dead_body.image_xscale = image_xscale
dead_body.image_blend = dead_blend
dead_body.hspeed = hspeed // knock back ai body on last hit
dead_body.vspeed = vspeed
dead_body.friction = friction // knock back as far as the ai would have already been knocked back
if animated_death 
{
	dead_body.animated_death = animated_death
	dead_body.image_speed = image_speed
}
if fell_off_map { instance_destroy(dead_body) }

// if not killed by player (no reward)
if soft_kill == true { exit }

store.game.statistics.mob_kills += 1
store.game.statistics.mob_kills_current += 1
store.game.experience += experience
store.game.statistics.total_experience += experience
	
log_player_message($"+{experience} experience")
	
mob_drop()
 
if store.game.experience >= store.game.max_exp
{
	level_up()
}

