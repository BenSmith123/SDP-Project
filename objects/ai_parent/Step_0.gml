
if (flash > 0) { flash -= 1 }
if (hit_squash > 0) { hit_squash -= 1 }

if (mob_hit_stop_tick()) { exit } // frozen on a landed hit - no gravity, no AI

apply_gravity()

// remember where the mob last stood: a mob knocked off the map drops its loot there
if (place_meeting(x, y + 1, obj_block))
{
	last_ground_x = x
	last_ground_y = y
}

scr_ai_movement()

// solid wall ahead: a knocked-back mob bounces off it, a walking one stops
// (left/right checked separately so a mob against a wall can still move the other way)
if (hspeed != 0 && !place_empty(x + hspeed, y - 1, parent_block_solid))
{
	ai_hspeed = 0
	if (abs(kb_hspeed) >= global.tuning.combat.knockback_stop)
	{
		kb_hspeed = -kb_hspeed * (1 - global.tuning.combat.wall_bounce_loss)
		hspeed = kb_hspeed
	}
	else
	{
		hspeed = 0
	}
}

// off the bottom of the map: dead. Killed by the player if it was ever hit (drops still happen)
if (y > room_height + global.tuning.combat.fall_death_margin)
{
	soft_kill = !has_been_attacked
	fell_off_map = true
	print($"fall death {name} at x={round(x)} rewarded={!soft_kill}")
	instance_destroy()
}
