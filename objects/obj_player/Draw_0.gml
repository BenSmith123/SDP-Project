
x = round(x)
y = round(y)

draw_nametag(store.meta.name, y + 38)

// item being carried - BEHIND player
if !is_on_ladder { draw_item_on_back() }

// body
draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha)

// item being carried - INFRONT of player
if is_on_ladder { draw_item_on_back() }

// weapon
if sprite_weapon_attack != undefined && sprite_index == sprite_attack
{
	draw_sprite_ext(sprite_weapon_attack, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha)
}


// DEBUG
if is_show_debug
{
	draw_sprite(mask_index, 0, x, y)

	font_style_center_normal(font_body_xsmall)
	var debug_text = "state " + string(state) +
		"#image_index: " + string(image_index) +
		"#image_speed: " + string(image_speed) +
		"#sprite_index: " + sprite_get_name(sprite_index)
	draw_text_outline(x, y - 85, debug_text)

	var mouse_pos = $"{device_mouse_x_to_gui(0)}#{device_mouse_y_to_gui(0)}"
	draw_text_outline(mouse_x + 32, mouse_y, mouse_pos)
}
