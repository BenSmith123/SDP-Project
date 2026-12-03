
switch (kind)
{
	case "plus":
		text = "+"
		sprite_index = spr_button_bg_2
		disabled = store.stats.points_unspent <= 0
		break
	case "minus":
		text = "-"
		sprite_index = spr_button_bg_3
		disabled = store.stats.allocated[$ stat_key] <= 0
		break
	case "respec":
		var spent = stats_points_allocated()
		text = $"Respec ({spent})"
		sprite_index = spr_button_bg_3
		disabled = spent <= 0
		break
}
