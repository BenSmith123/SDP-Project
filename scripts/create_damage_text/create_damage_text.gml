/// @desc floating damage number over whatever took the hit (world space)
/// @param obj_hit {Id.Instance} mob or player instance - never an object index (YYC)
/// @param damage {Real}
/// @param is_critical {Bool} tints the number
/// @param kind {String} "hit" (player lands one) or "hurt" (player takes one); 0 damage draws the grey "miss" set
function create_damage_text(obj_hit, damage, is_critical = false, kind = "hit")
{
	var max_damage_texts = 40 // W4: global.tuning.limit

	// a number nobody can see costs the same as one they can
	var cam = view_camera[0]
	var margin = 40
	if (obj_hit.x < camera_get_view_x(cam) - margin
		|| obj_hit.y < camera_get_view_y(cam) - margin
		|| obj_hit.x > camera_get_view_x(cam) + camera_get_view_width(cam) + margin
		|| obj_hit.y > camera_get_view_y(cam) + camera_get_view_height(cam) + margin) { exit }

	if (damage <= 0) { kind = "miss" }

	// rapid hits on the same target roll into the number already floating there -
	// one growing figure, not a stack. Misses stay separate
	var live = variable_instance_exists(obj_hit, "damage_text") ? obj_hit.damage_text : noone
	if (kind != "miss" && instance_exists(live) && live.merge_steps_left > 0 && live.kind == kind)
	{
		live.add_damage(damage, is_critical)
		exit
	}

	if (instance_number(obj_damage_text) >= max_damage_texts) { exit }

	var text_x = obj_hit.x
	var text_y = obj_hit.bbox_top

	// if a number is already sitting there, re-roll to a random spot around the
	// head (few tries only) so neighbours' numbers scatter instead of stacking.
	// no mask on obj_damage_text, so distance check not collision
	var clear_dist = 30
	repeat (5)
	{
		var nearest = instance_nearest(text_x, text_y, obj_damage_text)
		if (nearest == noone || point_distance(text_x, text_y, nearest.x, nearest.y) > clear_dist) { break }

		text_x = obj_hit.x + random_range(-40, 40)
		text_y = obj_hit.bbox_top + random_range(-30, 10)
	}

	var text_obj = instance_create_depth(text_x, text_y, Depth.DamageText, obj_damage_text)
	text_obj.set_damage(damage, is_critical, kind)
	with (obj_hit) { damage_text = text_obj }
}

/// @desc floating "+N" over a mob or the player (passive regen) - follows the target
/// @param target {Id.Instance}
/// @param amount {Real}
function create_heal_text(target, amount)
{
	if (amount <= 0) { exit }

	var text_obj = instance_create_depth(target.x, target.bbox_top, Depth.DamageText, obj_heal_text)
	text_obj.target = target
	text_obj.heal_amount = amount
}
