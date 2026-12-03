// shorthand vars
#macro screen_w global._screen_w
#macro screen_h global._screen_h
#macro view_w global._view_w
#macro view_h global._view_h


// @description initialise session globals (not stored)
function initialise_globals()
{
	load_game_tuning() // first - everything below may read it

	// SYSTEM
	global.device_type = os_type == os_windows || os_type == os_macosx
		?  DeviceType.Desktop
		:  DeviceType.Mobile

	global.device_os = get_device_os()

	set_environment_config()

	global.error = "" // shown on the debug overlay

	// DISPLAY
	// default window resolution without fullscreen
	global.desktop_default_width = 1280
	global.desktop_default_height = 720

	global.desktop_fullscreen = false

	global._screen_w = 0
	global._screen_h = 0
	initialise_game_display()
	// camera view width/height (same as screen but can differ with zoom)
	global._view_w = screen_w
	global._view_h = screen_h

	global.zoom_view = is_mobile() // zoom in by default on mobile

	global.dialog_y_pos = (screen_h / 4) - 80 // position for all dialogs to be displayed

	// IN-GAME
	global.all_items_array = initialise_items()

	// set where the player first spawns in the room
	global.player_start_x = 0
	global.player_start_y = 0
	global.session_first_spawn = true // spawn player where session ended
	global.player_is_respawning = false // used to place player at a spawn position after dying
	global.respawn_map_name = "room_village"
	global.came_from_left_map = true // determine what side of the map to place character on room start
	global.inventory_size_max = global.tuning.inventory.max_size

	global.last_log_message_obj = noone // tracking duplicate messages to stack

	// SETTINGS
	global.joystick_enabled = true

	// FILES
	var save_file_id = "_500" // change this to force reset a users game save on install
	global.file_save_encoded_name = "temp" + save_file_id
	global.file_save_decoded_name = "temp_2" + save_file_id
}


/// @description initialise stored global global variables
/// NOTE - this function is basically for GMS intellisense and default values,
/// anything added here will need to be added to the 'stored_global_variables_list' below to load/save
function initialise_stored_globals()
{
	var base = global.tuning.player

	// inventory
	global.inventory_size = global.tuning.inventory.starting_size
	global.inventory_array = []
	// array items: ["itemId", amount]

	// equips
	global.equip_item_id_primary = ItemId.BeginnersSword // sword, bow
	global.equip_item_id_secondary = -1 // arrow, shield

	// game
	global.current_map_name = "room_test"
	global.current_player_x = -1
	global.current_player_y = -1

	// player attributes
	global.name = choose("Ben", "_mo_", "zlazz0", "J3tt.0", "Vilz", "Chocolate", "N00B", "tInA")
	global.level = 1

	global.experience = 0
	global.max_exp = global.tuning.level.starting_max_exp
	global.stat_points = 0

	global.max_hp = base.max_hp
	global.hp_last = global.max_hp // last known player HP (not necessarily the current - used for storing between maps or sessions)

	global.equip_damage_multiplier = base.equip_damage_multiplier

	global.attack = base.attack
	global.defence = base.defence
	global.accuracy = base.accuracy
	global.jump = base.jump
	global.walk_speed = base.walk_speed

	global.heal_time = base.heal_time // seconds
	global.heal_amount = base.heal_amount

	global.coins = 0
	global.coins_stored = 0

	// statistics
	global.mob_kills_current = 0
	global.mob_kills = 0
	global.player_deaths = 0
	global.coins_collected = 0
	global.coins_lost = 0
	global.total_experience = 0
	global.experience_lost = 0
	global.total_items_picked_up = 0
	global.legendary_items_found = 0
}


// ADDING TO THIS WILL AUTOMATICALLY LOAD/SAVE THE GLOBAL
global.stored_global_variables_list =
[
	// type is optional - defaults to 'Real'

	{ name: "inventory_size" },
	{ name: "inventory_array", type: IniType.Json},

	{ name: "equip_item_id_primary" },
	{ name: "equip_item_id_secondary"},

	{ name: "current_map_name", type: IniType.String },
	{ name: "current_player_x" },
	{ name: "current_player_y" },

	{ name: "name", type: IniType.String },
	{ name: "level" },
	{ name: "experience" },
	{ name: "max_exp" },
	{ name: "stat_points" },

	{ name: "max_hp" },
	{ name: "hp_last" },
	{ name: "equip_damage_multiplier" },
	{ name: "attack" },
	{ name: "defence" },
	{ name: "accuracy" },
	{ name: "jump" },
	{ name: "walk_speed" },

	{ name: "heal_time" },
	{ name: "heal_amount" },

	{ name: "coins" },
	{ name: "coins_stored" },

	// STATS
	{ name: "mob_kills_current" },
	{ name: "mob_kills" },
	{ name: "player_deaths" },
	{ name: "coins_collected" },
	{ name: "coins_lost" },
	{ name: "total_experience" },
	{ name: "experience_lost" },
	{ name: "total_items_picked_up" },
	{ name: "legendary_items_found" }

]
