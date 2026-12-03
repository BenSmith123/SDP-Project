// bakes digits 0-9 into a 10-frame sprite (frame index = digit) with a double outline:
// gradient fill -> white inner outline -> black outer outline.
// baked so they can be drawn/faded as a single layer (fading multi-pass outlined text looks wrong
// because the upper layers blend with the outline colours underneath them)
function generate_text_digit_sprite(font = font_damage_text, fill_color_top = make_color_rgb(255, 150, 40), fill_color_bottom = make_color_rgb(220, 40, 20), inner_outline_color = c_white, outer_outline_color = c_black, inner_outline_size = 2, outer_outline_size = 2)
{
	draw_set_font(font)

	var total_outline = inner_outline_size + outer_outline_size

	// cell size = biggest digit + outline padding
	var pad = total_outline + 1
	var w = 0
	var h = 0
	for (var i = 0; i < 10; i++)
	{
		w = max(w, string_width(string(i)))
		h = max(h, string_height(string(i)))
	}
	w += pad * 2
	h += pad * 2

	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)

	var surf = surface_create(w, h)
	var spr = -1

	for (var i = 0; i < 10; i++)
	{
		surface_set_target(surf)

		// write proper alpha to the surface (default blending leaves dark fringes)
		gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha)

		draw_clear_alpha(c_black, 0)

		var digit = string(i)
		var cx = w / 2
		var cy = h / 2

		draw_text_outline_background(cx, cy, digit, outer_outline_color, total_outline)
		draw_text_outline_background(cx, cy, digit, inner_outline_color, inner_outline_size)
		draw_text_color(cx, cy, digit, fill_color_top, fill_color_top, fill_color_bottom, fill_color_bottom, 1)

		gpu_set_blendmode(bm_normal)
		surface_reset_target()

		if (i == 0)
		{
			spr = sprite_create_from_surface(surf, 0, 0, w, h, false, false, w / 2, h / 2) // origin centred so the scale-pop animates from the middle
		}
		else
		{
			sprite_add_from_surface(spr, surf, 0, 0, w, h, false, false)
		}
	}

	surface_free(surf)

	// a bake, not a text block: leave the draw state as it was found
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	draw_set_color(c_white)

	return spr
}

// one digit set per hit kind, baked on first use and cached for the session
// (a surface-baked sprite survives room changes; sprite_exists guards a restart).
// "hit" = the player lands one, "hurt" = the player takes one, "miss" = 0 damage
function get_damage_digit_sprite(kind = "hit")
{
	if (!variable_global_exists("damage_digit_sprites")) { global.damage_digit_sprites = {} }
	var cache = global.damage_digit_sprites
	if (variable_struct_exists(cache, kind) && sprite_exists(cache[$ kind])) { return cache[$ kind] }

	var spr
	switch (kind)
	{
		case "hurt": spr = generate_text_digit_sprite(font_damage_text, make_color_rgb(235, 60, 50), make_color_rgb(150, 5, 5)) break
		case "miss": spr = generate_text_digit_sprite(font_damage_text, make_color_rgb(205, 205, 205), make_color_rgb(130, 130, 130)) break
		default:     spr = generate_text_digit_sprite() // orange -> red
	}
	cache[$ kind] = spr
	return spr
}
