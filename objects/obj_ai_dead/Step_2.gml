
basic_collision_and_gravity()

// a body flung off the map falls forever otherwise
if (y > room_height + global.tuning.combat.fall_death_margin) { instance_destroy() }
