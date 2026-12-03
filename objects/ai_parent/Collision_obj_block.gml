
if (vspeed > 0 && !place_empty(x, y + vspeed, obj_block))
{
	if (vspeed >= global.tuning.combat.land_dust_min_vspeed) { fx_land_dust(x, bbox_bottom) } // launched mob slamming down
	move_contact_all(270, 1)
	vspeed = 0
}

