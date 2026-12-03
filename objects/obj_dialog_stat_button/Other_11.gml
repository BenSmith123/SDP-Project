
if disabled { exit }

if is_plus_button
{
	var new_value = current_glob_value + 1
	store.game[$ global_var_name] = new_value
	store.game.stat_points--
}
else
{
	var new_value = current_glob_value - 1
	store.game[$ global_var_name] = new_value
	store.game.stat_points++
}

update_player_stats()
