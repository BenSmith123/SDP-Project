
x = round(x)
y = round(y)

ai_draw_debug_info()

draw_nametag(name, bbox_bottom + 6)

if (show_hp) { draw_health_bar_small(hp, maxhp, 40, 3, hover_height) } // only once provoked (deal_damage_to_mob)

// hit squash: wider + shorter on impact, easing back. Origins are at the feet, so it presses into the floor
var tune = global.tuning.combat
var squash = tune.squash_amount * sqr(hit_squash / tune.squash_steps)
var draw_xscale = image_xscale * (1 + squash)
var draw_yscale = image_yscale * (1 - squash)

draw_sprite_ext(sprite_index, image_index, x, y - hover_height, draw_xscale, draw_yscale, image_angle, image_blend, image_alpha)

// white hit-flash: a second silhouette pass on top (fog trick, no shader) - full for flash_hold_steps, then fading over flash_steps
if (flash > 0)
{
	var strength = min(1, flash / tune.flash_steps)
	gpu_set_fog(true, c_white, 0, 0)
	draw_sprite_ext(sprite_index, image_index, x, y - hover_height, draw_xscale, draw_yscale, image_angle, c_white, image_alpha * strength)
	gpu_set_fog(false, c_white, 0, 0)
}
