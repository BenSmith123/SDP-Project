function player_jump()
{

	var ladder = instance_nearest(x, bbox_top, parent_climbable)

	if place_meeting(x, y, ladder)
	{
		if bbox_bottom > ladder.bbox_top
		{
			is_on_ladder = true
			vel_x = 0
			x = ladder.x
			y -= 3
			exit
		}
	}

	
	if (grounded)
	{
		instance_create(x, bbox_bottom, obj_fx_player_jump)
		
		vel_y = -jump
		grounded = false
	
		// reset the double jump
		second_jump = false
		exit
	}
	else if keyboard_check_pressed(ord("W")) 
	{
		if second_jump == false // if hasnt already second jumped
		{
		    create_second_jump_fx = true
			second_jump_fx_count = global.tuning.player.double_jump_fx_steps
		    vel_y = -jump;
		    second_jump = true
		}
	}
}
