// store (global._store) holds every piece of persisted game state. build_save_data serialises
// game/meta/settings/stats wholesale and apply_save_data restores key-by-key, so a field added
// here keeps its default on an older save file. NEVER put method-bearing structs in the store -
// json_stringify turns the methods into null and a loaded call on one crashes
function initialise_store()
{
	global._store = {

		// wiped by reset_game
		game: {
			level: 1,
			experience: 0,
			max_exp: global.tuning.level.starting_max_exp,
			coins: 0,
			coins_stored: 0, // bank

			// where to spawn on boot - current_player_x -1 means "use the map's spawn marker"
			current_map_name: "room_test",
			current_player_x: -1,
			current_player_y: -1,
			hp_last: global.tuning.stats.base.hp, // last known hp, carried across maps and boots (obj_player Create reads it)

			// inventory as-is until phase 2 rebuilds items: array of [item_id, amount]
			inventory_size: global.tuning.inventory.starting_size,
			inventory_array: [],
			equip_item_id_primary: ItemId.BeginnersSword, // sword, bow
			equip_item_id_secondary: -1, // arrow, shield

			// lifetime counters (player_statistics)
			statistics: {
				mob_kills: 0,
				mob_kills_current: 0, // since the last death
				player_deaths: 0,
				coins_collected: 0,
				coins_lost: 0,
				total_experience: 0,
				experience_lost: 0,
				total_items_picked_up: 0,
				legendary_items_found: 0
			},

			// phase 2 placeholders - dynamic maps (id -> state), so apply_save_data takes the saved one whole
			quests: {},
			flags: {}
		},

		// survives reset_game
		meta: {
			name: choose("Ben", "_mo_", "zlazz0", "J3tt.0", "Vilz", "Chocolate", "N00B", "tInA"),
			skin: irandom(array_length(global.skins) - 1) // index into global.skins (scripts/Skins) - random on a new game
		},

		// user-facing settings - survive reset_game
		settings: {
			fullscreen: false, // desktop only
			zoom_view: is_mobile(), // smaller camera view - on by default on mobile
			joystick_enabled: true,
			haptics: true,
			visual: {
				screen_shake: true // camera_add_shake (player_camera) - motion-sensitivity toggle
			}
		},

		// stat points (design doc 7a, scripts/Stats) - wiped by reset_game. allocated holds
		// points per tuning.stats.keys; the player's live values come from stats_compute
		stats: {
			points_unspent: 0,
			allocated: stats_empty_allocation()
		}
	}
}


// pre-W3b saves (one release of compat - delete once every dev save has been rewritten):
// points lived in game.stat_points and stats was the flat per-key allocation
function migrate_save_data(data)
{
	if !is_struct(data) { exit }

	if is_struct(data[$ "stats"]) && !struct_exists(data.stats, "allocated")
	{
		var allocated = stats_empty_allocation()
		var keys = struct_get_names(allocated)
		for (var i = 0; i < array_length(keys); i++)
		{
			if struct_exists(data.stats, keys[i]) { allocated[$ keys[i]] = data.stats[$ keys[i]] }
		}
		data.stats = { allocated: allocated }
	}

	if is_struct(data[$ "game"]) && struct_exists(data.game, "stat_points") && is_struct(data[$ "stats"]) && !struct_exists(data.stats, "points_unspent")
	{
		data.stats.points_unspent = data.game.stat_points
	}
}
