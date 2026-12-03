///@description reads the save file into the store - a missing or unreadable file leaves the initialise_store defaults
function load_game()
{
	// pre-rework ini saves (the deleted scripts/Memory system) can't be read - drop them
	var legacy_files = ["temp_500", "temp_2_500"]
	for (var i = 0; i < array_length(legacy_files); i++)
	{
		if file_exists(working_directory + legacy_files[i]) { file_delete(working_directory + legacy_files[i]) }
	}

	var save_path = working_directory + global.save_file_name
	if !file_exists(save_path) { exit }

	var file = file_text_open_read(save_path)
	var encoded = file_text_read_string(file)
	file_text_close(file)

	var data = undefined
	try
	{
		data = json_parse(base64_decode(encoded))
	}
	catch (error)
	{
		print("load_game: save file unreadable, starting fresh - ", error.message)
		exit
	}

	if !is_struct(data) { exit }

	apply_save_data(data)
}
