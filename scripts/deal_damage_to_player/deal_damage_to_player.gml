/// @description called by a mob colliding with the player or a mob projectile hitting it - the
///   caller's attack / accuracy vs the player's defence stat. Short fixed shove + i-frames (the
///   player keeps SDP's hit reaction; physics knockback is mobs only)
/// @param player {Id.Instance} the player instance hit
/// @returns {Bool} true if the player was damaged
function deal_damage_to_player(player)
{
	if !instance_exists(player) { return false }

	with (player) { is_on_ladder = false }
	if (player.can_be_hit == false) { return false }

	with (player)
	{
		can_be_hit = false
		alarm[2] = can_be_hit_time
	}

	var damage = calculate_damage(attack, accuracy, player.defence)

	create_damage_text(player, damage, false, "hurt")

	if (damage <= 0) { return false }

	var attacker_x = x
	var knockback_x = global.tuning.player.hit_knockback_x
	var knockback_y = global.tuning.player.hit_knockback_y

	with (player)
	{
		hp -= damage
		alarm[3] = heal_time * room_speed // restart the passive heal countdown

		vel_x = attacker_x < x ? knockback_x : -knockback_x
		vel_y = knockback_y
	}

	return true
}
