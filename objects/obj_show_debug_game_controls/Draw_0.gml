font_style_debug()
draw_text(x, y, get_game_controls_text())

if is_developer_mode
{
	draw_text(x + 400, y, get_game_debug_controls_text())
}
