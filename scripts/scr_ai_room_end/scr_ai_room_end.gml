function scr_ai_room_end() 
{
	turn_distance = global.tuning.mob.room_edge_turn_distance

	if (x < 0+turn_distance or x > room_width-turn_distance)
	{
	    ai_turn_around()
	}
}
