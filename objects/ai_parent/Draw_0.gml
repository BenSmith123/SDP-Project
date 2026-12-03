
x = round(x)
y = round(y)

ai_draw_debug_info()

draw_nametag(name, bbox_bottom + 6)

if (show_hp) { draw_health_bar_small(hp, maxhp, 40, 3, hover_height) } // only once provoked (deal_damage_to_mob)

draw_sprite_ext(sprite_index, image_index, x, y - hover_height, image_xscale, image_yscale, image_angle, image_blend, image_alpha)

// white hit-flash: a second silhouette pass on top (fog trick, no shader), fading out over flash_steps
if (flash > 0)
{
	var strength = flash / global.tuning.combat.flash_steps
	gpu_set_fog(true, c_white, 0, 0)
	draw_sprite_ext(sprite_index, image_index, x, y - hover_height, image_xscale, image_yscale, image_angle, c_white, image_alpha * strength)
	gpu_set_fog(false, c_white, 0, 0)
}
