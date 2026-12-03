function apply_gravity()
{
	if (place_empty(x, y+1, obj_block))
	{
		gravity = global.tuning.physics.gravity
	}
	else
	{
		gravity = 0
	}
	
	vspeed = min(global.tuning.physics.terminal_velocity, vspeed)
}
