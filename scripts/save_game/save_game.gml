function save_game()
{
	if global.skip_save { exit }

	store_mirror_sync() // W2a mirror - remove in W3

	// where to put the player on the next boot
	if instance_exists(obj_player) && obj_player.hp > 0
	{
		store.game.current_player_x = clamp(obj_player.x, 30, room_width - 30) // mid-transition the player sits off-map
		store.game.current_player_y = obj_player.y - 12
		store.game.hp_last = obj_player.hp
	}

	write_save_file()
}


function write_save_file()
{
	var encoded = base64_encode(json_stringify(build_save_data()))

	var file = file_text_open_write(working_directory + global.save_file_name)
	file_text_write_string(file, encoded)
	file_text_close(file)
}
