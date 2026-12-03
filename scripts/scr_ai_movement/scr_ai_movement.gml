function scr_ai_movement()
{
	var tune = global.tuning.combat

	speed_in_direction = image_xscale * walkspeed
	is_on_ground = place_meeting(x, y + 1, obj_block)

	// knockback carries on top of whatever the AI wants to do, decaying faster on the floor
	if (kb_hspeed != 0)
	{
		kb_hspeed *= is_on_ground ? tune.knockback_decay_ground : tune.knockback_decay_air
		if (abs(kb_hspeed) < tune.knockback_stop) { kb_hspeed = 0 }
	}

	var in_knockback = stunned || kb_hspeed != 0

	if (is_on_ground)
	{
		// MOVING LEFT AND RIGHT
		ai_hspeed = 0
		if (!stay && !stunned)
		{
			if (place_empty(x + speed_in_direction, y - 1, parent_block_solid))
			{
				state = "moving"
				ai_hspeed = speed_in_direction
			}
		}
		else if (stunned)
		{
			state = "stunned"
		}
		else
		{
			state = "Stay"
		}

		hspeed = ai_hspeed + kb_hspeed

		if (hspeed != 0 && place_meeting(x + hspeed, y - 1, obj_block_slope_parent))
		{
			state = "Slope"

			// loop to push the mob up depending on the slope
			for (var new_y = 0; new_y < 10; new_y++)
			{
				// checks for place free above the slope (prevent walking up/through a wall)
				if (place_empty(x + hspeed, y - new_y, obj_block_slope_parent))
				{
					y -= new_y
					break
				}
			}
		}
	}
	else
	{
		// airborne: the AI's own momentum carries (jumps), the knockback rides on top
		hspeed = ai_hspeed + kb_hspeed
	}

	// a knocked-back mob keeps going: no turning at walls or ledges, that's how it falls off
	if (in_knockback) { exit }

	// jump or turn around
	mob_detect_wall()

	mob_detect_end_of_platform()

	// stop all scripts below if player doesn't exist - prevent crashes & avoid additional checks
	if !instance_exists(enemy) { exit }

	is_left_of_enemy = x < enemy.x
	facing_left = image_xscale == -1

	if (hp < maxhp / 100 * health_run_percent) { scr_ai_run(); exit }

	if aggressive || has_been_attacked
	{
		mob_chase()
		mob_detect_attack()
	}
}
