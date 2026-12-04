// particle spawn helpers - types in scripts/Particles (global.pfx), system global.fx

/// @desc burst of `count` particles of one type at a point
function fx_burst(px, py, part_type, count = 1)
{
	part_particles_create(global.fx, px, py, part_type, count)
}

/// @desc impact fx for a hit on a mob: flash at the contact point + sparks thrown away from
///       the attacker. big = crit / kill / launch (more sparks and a ring)
///       the attacker. big = crit / kill / launch (more sparks and a ring). A crit adds the
///       sprite burst, a melee hit a slash across the contact point
/// @param dir_x {Real} +1 the hit travels right, -1 left (sign(mob.x - attacker.x))
function fx_hit(hx, hy, dir_x, big = false, is_critical = false, melee = false)
{
	var tune = global.tuning.combat
	var spark = global.pfx.hit_spark
	var centre = dir_x < 0 ? 180 : 0
	// aimed per burst - the type is shared, so set the cone right before emitting
	part_type_direction(spark, centre - 60, centre + 60, 0, 0)

	fx_burst(hx, hy, global.pfx.hit_flash, 1)
	fx_burst(hx, hy, spark, big ? tune.spark_count_big : tune.spark_count)
	if (big) { fx_burst(hx, hy, global.pfx.hit_ring, 1) }

	if (is_critical)
	{
		fx_burst(hx, hy, global.pfx.crit_flare, 1)
		fx_burst(hx, hy, global.pfx.crit_ring, 1)
		fx_burst(hx, hy, global.pfx.crit_splat, 1)
	}
	if (melee)
	{
		// the art runs top-left to bottom-right: as drawn for a swing to the right, turned 90 for one to the left
		var angle = (dir_x < 0 ? 90 : 0) + random_range(-15, 15)
		part_type_orientation(global.pfx.slash, angle, angle, 0, 0, false)
		fx_burst(hx, hy, global.pfx.slash, 1)
	}
}

/// @desc grey puff where a mob died (body centre - mob origins are at the feet)
function fx_death_poof(mob)
{
	var cy = (mob.bbox_top + mob.bbox_bottom) / 2
	fx_burst(mob.x, cy, global.pfx.death_poof, global.tuning.combat.death_poof_count)
}

function fx_land_dust(px, py)
{
	fx_burst(px, py, global.pfx.land_dust, 4)
}

/// @desc blue spark burst at the caller - mob projectiles dying, the ground slam landing
///       on the player, and obj_dialog_button_generic's pressed_function (keep the name)
function effect_create_spark_blue()
{
	fx_burst(x, y, global.pfx.hit_spark_blue, 8)
}

/// @desc spark burst when a projectile dies (parent_projectile_* Destroy) - the player's
///       are warm, the mobs' blue, matching their hit sparks
function create_projectile_destroy_effect()
{
	if (object_is_ancestor(object_index, parent_projectile_player))
	{
		var spark = global.pfx.hit_spark
		part_type_direction(spark, 0, 360, 0, 0)
		fx_burst(x, y, spark, 5)
		exit
	}
	effect_create_spark_blue()
}
