function scr_ai_jump_down() {

	var jump_down = global.tuning.mob.jump_down_distance

	if (y > enemy.y - drop_distance and y < enemy.y - global.tuning.mob.jump_down_min_gap)
	{

	    if scr_ai_meet_x()
	    {
	        state = "Jump down"

	        if y < room_height - jump_down // dont drop off the entire map

	        instance_create(x,y,obj_fx_teleport)

	        y = y + jump_down
    
	        instance_create(x,y,obj_fx_teleport)
	    }
    
	}



}
