///@description - perform an attack if the player can do so
function player_attack()
{
	if can_attack == false { exit }

	can_attack = false
	alarm[0] = max(1, round(global.tuning.player.attack_cooldown / player_attack_speed_mult())) // can attack again

	if is_on_ladder
	{
		// use attack button to jump off ladder
		if move_left || move_right
		{
			is_on_ladder = false
			vel_y = -jump
		}
		exit
	}

	image_index = 0 // restart the animation

	attacking = true
	attack_fired = false // animated attacks fire once from Step_2's last-frame check
	attack_airborne = !grounded // a swing started mid-air launches (the animation lands after the player does)

	// animated attack, wait for the correct attack frame (end-step)
	if animated_attack { exit }

	// instant attack!
	player_attack_execute()

	alarm[1] = global.tuning.player.attack_sprite_time // stop the attacking sprite
}


///@description - create projectile or deal damage if melee attack
function player_attack_execute()
{
	if melee_attack
	{
		player_attack_melee()
		exit
	}

	player_attack_projectile()
}


// W3b's stat multipliers - fall back to 1 until obj_player's Create exposes them
function player_attack_speed_mult() { return variable_instance_get(id, "attack_speed_mult") ?? 1 }
function player_projectile_speed_mult() { return variable_instance_get(id, "projectile_speed_mult") ?? 1 }
function player_knockback_mult() { return variable_instance_get(id, "knockback_mult") ?? 1 }

// steps of hit-stop left on the player (deal_damage_to_mob sets it) - End Step can run before
// the first Step in a new room, so read it through a fallback until Create owns it (W4)
function player_hit_stop() { return variable_instance_get(id, "hit_stop") ?? 0 }

/// @desc "sword" / "bow" / "thrown" from the equipped weapon's attack animation - keys tuning.combat.knockback
function player_weapon_type()
{
	if melee_attack { return "sword" }
	if sprite_attack == spr_player_shoot { return "bow" }
	return "thrown"
}


function player_attack_melee()
{
	enemy = instance_nearest(x, y, ai_parent)
	if (enemy == noone) { exit }

	var attack_range = image_xscale * melee_attack_range

	// the bodies overlap vertically (with some slack) - origins are at the feet and the hovering
	// mob art sits above its origin, so compare bounding boxes, not y
	var y_tolerance = global.tuning.player.melee_hit_y_tolerance
	var y_position_meeting = enemy.bbox_bottom > bbox_top - y_tolerance && enemy.bbox_top < bbox_bottom + y_tolerance
	if (y_position_meeting == false) { exit }

	var facing_left = image_xscale == -1

	// enemy is to the left of the player (+14 incase the enemy is basically ontop of player)
	var is_enemy_infront = facing_left
		? enemy.x <= x + 14
		: enemy.x > x - 14

	var is_enemy_in_range = facing_left
		? enemy.x > x + attack_range
		: enemy.x < x + attack_range

	if (is_enemy_infront && is_enemy_in_range)
	{
		var damage = calculate_damage(attack, accuracy, enemy.defence)
		deal_damage_to_mob(enemy, damage, {
			weapon_type: player_weapon_type(),
			dir_x: image_xscale,
			launch: attack_airborne, // swinging mid-air pops the mob up - juggles
			knockback_mult: player_knockback_mult(),
			melee: true
		})
	}
}


function player_attack_projectile()
{
	var x_pos = x + (image_xscale * global.tuning.player.projectile_spawn_offset)
	var bullet_speed = image_xscale * global.tuning.player.projectile_speed * player_projectile_speed_mult()

	var bullet_y = (bbox_top + bbox_bottom) / 2 // body centre - the player's origin is at the feet
	var bullet = instance_create(x_pos, bullet_y, obj_projectile_player)
	bullet.attack = attack
	bullet.accuracy = accuracy
	bullet.weapon_type = player_weapon_type()
	bullet.knockback_mult = player_knockback_mult()

	bullet.speed = bullet_speed
	bullet.sprite_index = sprite_projectile

	// if near a mob, create projectile towards them
	var mob = get_mob_to_shoot_at()
	if mob == noone { exit }

	bullet.speed = abs(bullet_speed) // make speed positive as the direction now decides the bullet movement
	bullet.direction = point_direction(x, y, mob.x, mob.y)
}


// returns noone or the closest mob that is in range, not behind a wall and not too far above
function get_mob_to_shoot_at()
{
	var target_dist = global.tuning.player.projectile_target_distance

	with ai_parent
	{
		var is_in_range = point_distance(x, y, other.x, other.y) < target_dist
		var player_facing_ai = sign(x - other.x) == other.image_xscale
		var behind_block = collision_line(x, y, other.x, other.y, obj_block, false, true)

		if is_in_range && player_facing_ai && !behind_block
		{
			var aim_angle = point_direction(x, y, other.x, other.y)
			var is_too_far_above = aim_angle > 225 && aim_angle < 315
			if is_too_far_above { return noone }
			return id
		}
	}

	return noone
}
