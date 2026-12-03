if instance_exists(obj_button_mobile_debug)
{
	// dim the game behind the menu
	draw_sprite_stretched_ext(spr_black, 0, 0, 0, screen_w, screen_h, c_black, 0.5)

	font_style_debug()
	draw_set_halign(fa_right)
	var text_x = screen_w - 100
	var text_y = 122
	draw_text(text_x, text_y, $"Game version: {global.build.game_version}")
	draw_text(text_x, text_y + 20, $"Build ID: #{global.build.game_build_id}")
	draw_text(text_x, text_y + 40, $"Timestamp: {get_game_build_timestamp()}")
}

event_inherited()
