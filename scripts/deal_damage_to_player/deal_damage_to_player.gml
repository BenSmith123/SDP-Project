/// @description Called by AI colliding into player or projectile hitting player
/// @param player {Id.Instance} player thats hit
/// @returns true if the player was damaged
function deal_damage_to_player(player) 
{
	player.is_on_ladder = false
	
	if !instance_exists(obj_player) { return false }
	if (player.can_be_hit == false) { return false }

	player.can_be_hit = false
	player.alarm[2] = player.can_be_hit_time
	
	var damage = calculate_damage(attack, accuracy, player.defence)
    
	create_damage_text(player, damage, false, "hurt")

	if (damage <= 0) { return false }
	
	player.hp -= damage  // DO DAMAGE
	player.alarm[3] = player.heal_time * room_speed // start counting down to heal time
	
	player.is_on_ladder = false
	
	// knockback physics
	var knockback_x = global.tuning.player.hit_knockback_x // TODO - knockback variable depending on mob type?
	player.vel_x = x < player.x ? knockback_x : -knockback_x
	player.vel_y = global.tuning.player.hit_knockback_y
	
	return true
}
