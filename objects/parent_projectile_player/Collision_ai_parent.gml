
var damage = calculate_damage(attack, accuracy, other.defence)

// knocked the way the shot was flying; a shot climbing steeply launches
var dir_x = hspeed != 0 ? sign(hspeed) : sign(other.x - x)
deal_damage_to_mob(other, damage, {
	weapon_type: weapon_type,
	dir_x: dir_x,
	hit_x: x,
	hit_y: y,
	launch: vspeed < -4,
	knockback_mult: knockback_mult
})

instance_destroy()
