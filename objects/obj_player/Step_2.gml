///description - handle sprites!

// hold the hit frame - every branch below sets image_speed again
if (player_hit_stop() > 0)
{
	image_speed = 0
	exit
}

if is_on_ladder
{
	sprite_index = sprite_climb
	
	// stop animation if not moving
	image_speed = y == yprevious ? 0 : 0.2
	exit
}

if attacking
{
    sprite_index = sprite_attack
	image_speed = 0.2 * player_attack_speed_mult()

	// create projectile or do damage on last frame
	var animation_end = image_index >= image_number - 1 // >= : a fast attack can skip the exact frame
	if animation_end && !attack_fired
	{
		attack_fired = true
		player_attack_execute()
		alarm[1] = global.tuning.player.attack_sprite_time_animated // stop attack sprite
	}
	exit
}

if (!grounded && !attacking) 
{
	sprite_index = sprite_jump
}


// set sprite index based on current sprite
switch (sprite_index)
{
	
	case sprite_stand:
	{
		image_speed = 0.1
		break
	}
	case sprite_walk:
	{
		image_speed = 0.2
	
		// if player isn't moving
		if (vel_x == 0)
		{
			sprite_index = sprite_stand; // idle
		}
		break
	}
	case sprite_jump:
	case sprite_jump_in_direction:
	{
		// stand once back on ground
		if (grounded)
		{
			sprite_index = sprite_stand
			image_speed = _image_speed
		}
		else if (vel_x != 0) 
		{
			sprite_index = sprite_jump_in_direction	
		}
		
		break
	}
}