// particle system + the shared particle types. global.fx is the SYSTEM (obj_coin / obj_vent
// call part_particles_create(global.fx, ...) directly), global.pfx holds the types.
// Shape-only types (no sprite dependency) so they cost nothing on the texture page.
// Spawn helpers live in scripts/Effects (fx_hit, fx_death_poof, fx_land_dust, fx_burst)
function initialise_particle_system()
{
	global.fx = part_system_create()
	part_system_depth(global.fx, Depth.Effect)

	global.pfx = {
		hit_spark: part_type_create(),
		hit_spark_blue: part_type_create(),
		hit_flash: part_type_create(),
		hit_ring: part_type_create(),
		death_poof: part_type_create(),
		land_dust: part_type_create(),
		coin_pickup: part_type_create(),
		smoke: part_type_create(),
		steam_vent: part_type_create()
	}

	var amber = $00AAFF  // (r 255, g 170, b 0) - the warm hit palette from Deployables
	var orange = $006EFF // (r 255, g 110, b 0)

	// hot sparks thrown away from the attacker - fx_hit points them with part_type_direction per burst
	var tmp = global.pfx.hit_spark
	part_type_shape(tmp, pt_shape_spark)
	part_type_size(tmp, 0.12, 0.25, -0.006, 0)
	part_type_colour3(tmp, c_white, amber, orange)
	part_type_alpha2(tmp, 1, 0.1)
	part_type_speed(tmp, 4, 8, -0.2, 0.4)
	part_type_direction(tmp, 0, 360, 0, 0)
	part_type_gravity(tmp, 0.25, 270)
	part_type_life(tmp, 8, 14)
	part_type_blend(tmp, true)

	// the same in the mob-laser blue (mob projectiles dying, the ground slam on the player)
	tmp = global.pfx.hit_spark_blue
	part_type_shape(tmp, pt_shape_spark)
	part_type_size(tmp, 0.1, 0.22, -0.006, 0)
	part_type_colour3(tmp, c_white, $FFC014, $FF9999)
	part_type_alpha2(tmp, 1, 0.1)
	part_type_speed(tmp, 3, 7, -0.2, 0.4)
	part_type_direction(tmp, 0, 360, 0, 0)
	part_type_gravity(tmp, 0.2, 270)
	part_type_life(tmp, 8, 14)
	part_type_blend(tmp, true)

	// one flare at the contact point, shrinks out over ~8 steps
	tmp = global.pfx.hit_flash
	part_type_shape(tmp, pt_shape_flare)
	part_type_size(tmp, 0.7, 0.9, -0.08, 0)
	part_type_colour2(tmp, c_white, amber)
	part_type_alpha2(tmp, 1, 0.2)
	part_type_speed(tmp, 0, 0, 0, 0)
	part_type_orientation(tmp, 0, 360, 0, 0, false)
	part_type_life(tmp, 7, 9)
	part_type_blend(tmp, true)

	// expanding ring for the big moments (crit, kill, launch)
	tmp = global.pfx.hit_ring
	part_type_shape(tmp, pt_shape_ring)
	part_type_size(tmp, 0.25, 0.3, 0.12, 0)
	part_type_colour2(tmp, c_white, orange)
	part_type_alpha2(tmp, 0.9, 0)
	part_type_speed(tmp, 0, 0, 0, 0)
	part_type_life(tmp, 9, 11)
	part_type_blend(tmp, true)

	// grey puff on a kill (Deployables death_poof) - cheap enough for crowds
	tmp = global.pfx.death_poof
	part_type_shape(tmp, pt_shape_cloud)
	part_type_size(tmp, 0.25, 0.4, -0.015, 0)
	part_type_colour2(tmp, c_white, c_ltgray)
	part_type_alpha3(tmp, 0.8, 0.6, 0)
	part_type_speed(tmp, 0.3, 1, -0.05, 0)
	part_type_direction(tmp, 0, 360, 0, 0)
	part_type_life(tmp, 12, 16)
	part_type_blend(tmp, false)

	// dust kicked up when a launched mob lands
	tmp = global.pfx.land_dust
	part_type_shape(tmp, pt_shape_cloud)
	part_type_size(tmp, 0.12, 0.2, -0.008, 0)
	part_type_colour2(tmp, $C8D8E0, $8A9AA4)
	part_type_alpha2(tmp, 0.6, 0)
	part_type_speed(tmp, 1, 2.5, -0.1, 0)
	part_type_direction(tmp, 150, 390, 0, 0) // sideways and a little up
	part_type_life(tmp, 10, 16)
	part_type_blend(tmp, false)

	tmp = global.pfx.coin_pickup
	part_type_shape(tmp, pt_shape_circle)
	part_type_size(tmp, 0.2, 0.2, 0.05, 0)
	part_type_scale(tmp, 0.8, 0.8)
	part_type_speed(tmp, 0, 0, 0, 0)
	part_type_direction(tmp, 0, 0, 0, 0)
	part_type_colour3(tmp, $00FFFF, $00FFFF, $00FFFF)
	part_type_alpha3(tmp, 1, 0.5, 0.1)
	part_type_blend(tmp, false)
	part_type_life(tmp, 12, 12)

	// smoke trail (tracking rocket)
	tmp = global.pfx.smoke
	part_type_shape(tmp, pt_shape_cloud)
	part_type_size(tmp, 0.3, 0.5, -0.01, 0)
	part_type_scale(tmp, 1, 1)
	part_type_speed(tmp, 0, 0, 0, 0)
	part_type_direction(tmp, 1, 1, 0.1, 0)
	part_type_gravity(tmp, 0.02, 90)
	part_type_orientation(tmp, 0, 360, 0, 0, false)
	part_type_colour3(tmp, $FFFFFF, $676767, $343434)
	part_type_alpha3(tmp, 1, 0.678, 0.039)
	part_type_blend(tmp, false)
	part_type_life(tmp, 30, 50)

	tmp = global.pfx.steam_vent
	part_type_shape(tmp, pt_shape_cloud)
	part_type_size(tmp, 0.4, 0.45, -0.002, 0)
	part_type_scale(tmp, 1, 1)
	part_type_speed(tmp, 0, 0, 0, 0)
	part_type_direction(tmp, 1, 1, 0.1, 0)
	part_type_gravity(tmp, 0.42, 90)
	part_type_orientation(tmp, 0, 360, 0, 0, false)
	part_type_colour3(tmp, $CCCCCC, $999999, $676767)
	part_type_alpha3(tmp, 1, 1, 1)
	part_type_blend(tmp, false)
	part_type_life(tmp, 15, 28)

	// legacy flat names still read by obj_coin / obj_vent (not W3c files) - W4: point them at global.pfx and drop these
	global.fx_coin_pickup = global.pfx.coin_pickup
	global.fx_steam_vent = global.pfx.steam_vent
}
