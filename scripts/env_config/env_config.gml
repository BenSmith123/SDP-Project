// ENVIRONMENT CONFIG

// build-config defaults
// DONT REFERENCE THESE IN CODE - THE VALUES ARENT UPDATED LIKE THE SHORTHAND BELOW
#macro default_is_developer_mode false
#macro default_is_local          false
#macro default_is_show_debug     false

#macro Developer:default_is_developer_mode true
#macro Developer:default_is_local          true
// the debug overlay (masks, mob state, player state) is a runtime toggle - key 1 or
// the mobile debug menu - so it stays off at boot even in dev builds
#macro Developer:default_is_show_debug     false

// shorthand vars - USE THESE
#macro is_developer_mode global.env.developer_mode
#macro is_local          global.env.local
#macro is_show_debug     global.env.show_debug


function set_environment_config()
{
	global.build =
	{
		game_version: "0.7.0",
		game_build_id: get_game_build_id() // last 4 digits in timestamp
	}

	global.env =
	{
		developer_mode: default_is_developer_mode,
		local: default_is_local,
		show_debug: default_is_show_debug
	}

	global.debug =
	{
		show_full_view: false, // show the whole room (F2)
		zoom: 1, // camera zoom multiplier for the debug zoom keys - for the camera to read once W2b lands it
		spawn_mob_index: -1 // debug_spawn_mob cycles the small-mob list from here
	}

	global.reporting =
	{
		crash_show_popup_error: GM_build_type == "run" || is_desktop(), // only show error message when test running from GM IDE
		log_to_discord: !(GM_build_type == "run" || is_desktop()), // log error to discord if executable build version
		crash_error_file: $"crash_report_v{global.build.game_build_id}.txt" // file name with build ID so errors aren't reported from older versions
	}
}
