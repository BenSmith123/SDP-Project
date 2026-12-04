/// @desc damage a mob + the combat feel that goes with it: knockback impulse, launch/juggle,
///       stun, hit-stop, hit flash, sparks, shake. Called from the player (melee) or a projectile
/// @param mob {Id.Instance} mob that's hit
/// @param damage {Real}
/// @param hit {Struct} optional: weapon_type ("sword"/"bow"/"thrown"),
///        dir_x (+1/-1, default sign(mob.x - x)), hit_x/hit_y (contact point), launch (bool),
///        is_critical (bool), knockback_mult (attacker's stat), melee (bool - hit-stops the caller too)
function deal_damage_to_mob(mob, damage, hit = {})
{
	var tune = global.tuning.combat
	var mob_tune = global.tuning.mob

	var weapon_type = hit[$ "weapon_type"]
	var dir_x = hit[$ "dir_x"] ?? sign(mob.x - x)
	if (dir_x == 0) { dir_x = 1 }
	var hit_x = hit[$ "hit_x"] ?? mob.x - dir_x * mob.sprite_width / 4
	var hit_y = hit[$ "hit_y"] ?? (mob.bbox_top + mob.bbox_bottom) / 2 + random_range(-6, 6)
	var launch = hit[$ "launch"] ?? false
	var is_critical = hit[$ "is_critical"] ?? false
	var knockback_mult = hit[$ "knockback_mult"] ?? 1
	var melee = hit[$ "melee"] ?? false

	mob.has_been_attacked = true

	create_damage_text(mob, damage, is_critical)

	if (damage <= 0) { exit }

	var killed = mob.hp - damage <= 0
	var large = mob.maxhp >= tune.large_mob_hp

	vibrate()

	// knockback: a decaying velocity the mob adds to its own walking (scr_ai_movement) so it
	// carries off ledges and bounces off walls. Resist 1 = immovable (behemoth)
	var kb_power = 1 - mob.knockback_resist
	var kb_x = is_undefined(weapon_type) ? mob_tune.hit_knockback_x : tune.knockback[$ weapon_type]
	kb_x *= knockback_mult * kb_power
	if (is_critical) { kb_x *= tune.crit_knockback_mult }
	if (killed) { kb_x *= tune.kill_knockback_mult }

	var airborne = place_empty(mob.x, mob.y + 1, obj_block)
	var kb_y = launch ? tune.launch_vspeed : (airborne ? tune.juggle_vspeed : mob_tune.hit_knockback_y)
	kb_y *= kb_power

	with (mob)
	{
		image_xscale = dir_x > 0 ? -1 : 1 // face the attacker (sprites face left at -1)
		if (kb_power > 0)
		{
			kb_hspeed = dir_x * kb_x
			vspeed = kb_y
			if (kb_y < 0) { y -= 1 } // off the floor so the engine's gravity takes over this step
		}
		// stun: no AI while the knockback carries. Attacks and turning resume when alarm 7 fires
		if (can_be_stunned && kb_power > 0 && !killed)
		{
			var stun_steps = round((mob_tune.hit_stun_time > 0 ? mob_tune.hit_stun_time : tune.stun_steps) * kb_power)
			if (!stunned) { print($"stun start {name} kb_x={kb_hspeed} launch={launch}") }
			stunned = true
			alarm[7] = max(1, stun_steps)
		}
		flash = tune.flash_hold_steps + tune.flash_steps
		hit_squash = tune.squash_steps
	}

	fx_hit(hit_x, hit_y, dir_x, is_critical || killed || launch, is_critical, melee)
	if (is_critical) { camera_add_shake(tune.shake_crit) }
	else if (launch) { camera_add_shake(tune.shake_launch) }

	mob.hp -= damage
	mob.show_hp = true
	mob.alarm[3] = mob.heal_time * room_speed // start counting down to heal time

	if (killed)
	{
		if (large) { camera_add_shake(tune.shake_kill_large) }
		fx_death_poof(mob)
		if (melee) { hit_stop = tune.hit_stop_kill_steps }
		// no hit-stop on the mob: Destroy copies its velocity to the body, the kill shove flings it
		with (mob) { instance_destroy() }
		exit
	}

	// hit-stop: freeze both for a few steps so the hit lands (ai_parent Step / obj_player Step)
	with (mob) { mob_hit_stop_start(melee ? tune.hit_stop_steps : 1) }
	if (melee) { hit_stop = tune.hit_stop_steps }

	mob.healthbar_colour = get_healthbar_colour(mob.hp, mob.maxhp)
}


/// @desc freeze a mob in place for `steps` (call with the mob as self). The engine applies
///       hspeed/vspeed/gravity after Step, so they are parked and restored by mob_hit_stop_tick
function mob_hit_stop_start(steps)
{
	if (hit_stop > 0) { exit } // already frozen - keep the parked velocity, don't park zeros
	hit_stop = steps
	hit_stop_hspeed = hspeed
	hit_stop_vspeed = vspeed
	hit_stop_image_speed = image_speed
	hspeed = 0
	vspeed = 0
	gravity = 0
	image_speed = 0
}

/// @desc tick the freeze from the mob's Step. Returns true while frozen (caller exits)
function mob_hit_stop_tick()
{
	if (hit_stop <= 0) { return false }
	hit_stop -= 1
	hspeed = 0
	vspeed = 0
	gravity = 0
	if (hit_stop == 0)
	{
		hspeed = hit_stop_hspeed
		vspeed = hit_stop_vspeed
		image_speed = hit_stop_image_speed
		return false
	}
	return true
}
