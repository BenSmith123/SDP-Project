/// @description 
/// @param mob {Id.Instance} mob thats hit
/// @param damage {Real}
function deal_damage_to_mob(mob, damage)
{
	mob.has_been_attacked = true
	
	create_damage_text(mob, damage)

	if (damage <= 0) { exit }
	
	mob.hp -= damage  // DO DAMAGE
	mob.show_hp = true // show the enemy hp and healthbar
	mob.alarm[3] = mob.heal_time * room_speed // start counting down to heal time
	
	vibrate()
	
	// push & hit mob before checking if its killed (otherwise death obj will be facing wrong way)
	if (mob.can_be_knockedback)
	{
		var is_to_left_of_mob = x < mob.x
	
		// turn to face attacker
		mob.image_xscale = is_to_left_of_mob ? -image_xscale : image_xscale
	
		// knock enemy back in direction the projectile was facing
		var knockback_x = global.tuning.mob.hit_knockback_x
		mob.hspeed = is_to_left_of_mob ? knockback_x : -knockback_x
		mob.vspeed = global.tuning.mob.hit_knockback_y

		// stun mob!
		mob.stunned = true
		mob.alarm[7] = global.tuning.mob.hit_stun_time
	}
	
	// kill mob if health is too low
	if mob.hp <= 0 
	{ 
		with (mob) instance_destroy()
		exit
	} 
	
	// update the colour of the health bar
	mob.healthbar_colour = get_healthbar_colour(mob.hp, mob.maxhp)
}
