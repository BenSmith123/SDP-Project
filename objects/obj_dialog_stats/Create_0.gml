// the stat screen (design doc 7a): one row per tuning.stats.keys with its final value, the
// base + points + gear breakdown and a -/+ button; unspent points on top, free respec at the bottom

dialog_height = 520
dialog_y_top = (screen_h - dialog_height) / 2

event_inherited()

title = $"{store.meta.name}'s stats"

row_start_y = dialog_y_top + 132
row_height = 34
label_x = dialog_x_left + 36
value_x = dialog_center_x - 60   // final value, right-aligned
breakdown_x = dialog_center_x - 36 // base + points + gear, left-aligned
minus_x = dialog_x_right - 136
plus_x = dialog_x_right - 64
points_y = dialog_y_top + 80
respec_y = dialog_y_top + dialog_height - 40

var keys = stats_keys()
for (var i = 0; i < array_length(keys); i++)
{
	var row_y = row_start_y + i * row_height

	var minus = instance_create(minus_x, row_y, obj_dialog_stat_button)
	minus.kind = "minus"
	minus.stat_key = keys[i]

	var plus = instance_create(plus_x, row_y, obj_dialog_stat_button)
	plus.kind = "plus"
	plus.stat_key = keys[i]
}

var respec = instance_create(dialog_center_x, respec_y, obj_dialog_stat_button)
respec.kind = "respec"
respec.width = 220
