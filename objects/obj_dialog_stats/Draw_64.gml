
event_inherited()

var unspent = store.stats.points_unspent
var allocated = store.stats.allocated
var temp_mods = stats_player_temp_mods()

// unspent points
font_style_center_normal(font_main_small)
draw_text_outline(dialog_center_x, points_y, $"Stat points: {unspent}", c_black, unspent > 0 ? c_yellow : c_white)

// column headings
font_style_normal(font_body_xsmall)
draw_set_color(c_silver)
draw_text_outline(label_x, row_start_y - 30, "Stat", c_black, c_silver)
draw_text_outline(breakdown_x, row_start_y - 30, "base + points + gear", c_black, c_silver)

var keys = stats_keys()
for (var i = 0; i < array_length(keys); i++)
{
	var key = keys[i]
	var row_y = row_start_y + i * row_height
	var parts = stats_breakdown(key, allocated, store.game.level, temp_mods)

	font_style_normal(font_body_small)
	draw_set_valign(fa_middle)
	draw_text_outline(label_x, row_y, stats_label(key))

	draw_set_halign(fa_right)
	draw_text_outline(value_x, row_y, stats_format(key, parts.final), c_black, parts.alloc > 0 || parts.gear != 0 ? c_yellow : c_white)

	var breakdown = $"{stats_format(key, parts.base)} + {stats_format(key, parts.alloc)} + {stats_format(key, parts.gear)}"
	if (parts.temp != 0) { breakdown += $" + {stats_format(key, parts.temp)} (effect)" }

	font_style_normal(font_body_xsmall)
	draw_set_valign(fa_middle)
	draw_text_outline(breakdown_x, row_y, breakdown, c_black, c_silver)

	// points in this stat sit between the -/+ buttons
	font_style_center_normal(font_body_small)
	draw_text_outline((minus_x + plus_x) / 2, row_y, string(allocated[$ key]))
}
