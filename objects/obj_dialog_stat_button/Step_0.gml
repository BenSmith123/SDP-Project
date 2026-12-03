
current_glob_value = store.game[$ global_var_name]

if is_plus_button
{
	disabled = store.game.stat_points == 0
	
	if global_var_name == "defence" { disabled = true } // temp fix to always disable defence increase
}
else
{
	disabled = current_glob_value <= min_value
	sprite_index = spr_button_bg_3
}