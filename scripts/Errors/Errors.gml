/// @description exception_unhandled_handler callback (hooked in obj_controller's game start):
///   persist the crash locally, show it in dev builds. Nothing async sent from here lands - the
///   process is about to die - so the report is picked up on the next boot (game_crash_report_to_discord)
function on_game_crash(error)
{
	// `throw "text"` hands the handler the raw value, not an exception struct
	if !is_struct(error)
	{
		error = { message: string(error), longMessage: string(error), script: "", line: -1, stacktrace: [] }
	}

	save_game()

	print("--------------------------------------------------------------")
	print(error.longMessage)
	var stacktrace_array = error.stacktrace
	for (var i = 0; i < array_length(stacktrace_array); i++)
	{
		print(stacktrace_array[i])
	}
	print("--------------------------------------------------------------")

	game_crash_write_to_file(error)

	if global.reporting.crash_show_popup_error
	{
		show_message(error.longMessage)
	}

	return 0
}

/// @description save the crash as JSON in the save area (%LOCALAPPDATA%\SDPproject7 on Windows)
function game_crash_write_to_file(error)
{
	var file_name = global.reporting.crash_error_file

	if file_exists(file_name) { file_delete(file_name) }

	var player = undefined
	if instance_exists(obj_player)
	{
		player = { x: round(obj_player.x), y: round(obj_player.y), hp: obj_player.hp, state: string(obj_player.state) }
	}

	var report =
	{
		message:    string(error.longMessage),
		script:     string(error.script),
		line:       error.line,
		stacktrace: error.stacktrace,
		build_id:   global.build.game_build_id,
		version:    global.build.game_version,
		os:         get_device_os_name(),
		map:        room_get_name(room),
		player:     player
	}

	var file = file_text_open_write(file_name)
	file_text_write_string(file, json_stringify(report))
	file_text_close(file)

	print($"Saved crash report to {game_save_id}{file_name}")
}

/// @description called on game start: if a crash report from this build is waiting on disk,
///   print it and (release builds) post it to discord, then clear it
function game_crash_report_to_discord()
{
	var file_name = global.reporting.crash_error_file
	if !file_exists(file_name) { exit }

	var file = file_text_open_read(file_name)
	var file_content = ""
	while !file_text_eof(file)
	{
		file_content += file_text_read_string(file) + "\n"
		file_text_readln(file)
	}
	file_text_close(file)

	var report = undefined
	try { report = json_parse(file_content) } catch (_e) {}

	// pre-JSON crash files (older builds) are plain text - still worth reporting
	if !is_struct(report)
	{
		report = { message: file_content, stacktrace: [], map: "?", build_id: global.build.game_build_id, version: global.build.game_version }
	}

	var stack_text = ""
	var stacktrace = is_array(report.stacktrace) ? report.stacktrace : []
	for (var i = 0; i < array_length(stacktrace); i++)
	{
		stack_text += string(stacktrace[i]) + "\n"
	}

	var summary = $"CRASH last session (v{report.version} #{report.build_id}, {report.map}):\n{report.message}\nStackTrace:\n{stack_text}"
	print(summary)

	if global.reporting.log_to_discord { post_to_discord(summary) }

	file_delete(file_name)
}
