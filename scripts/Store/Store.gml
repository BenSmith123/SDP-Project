// store (global._store) holds every piece of persisted game state. build_save_data serialises
// game/meta/settings/stats wholesale and apply_save_data restores key-by-key, so a field added
// here keeps its default on an older save file. NEVER put method-bearing structs in the store -
// json_stringify turns the methods into null and a loaded call on one crashes
function initialise_store()
{
	var base = global.tuning.player

	global._store = {

		// wiped by reset_game
		game: {
			level: 1,
			experience: 0,
			max_exp: global.tuning.level.starting_max_exp,
			stat_points: 0,
			coins: 0,
			coins_stored: 0, // bank

			// where to spawn on boot - current_player_x -1 means "use the map's spawn marker"
			current_map_name: "room_test",
			current_player_x: -1,
			current_player_y: -1,
			hp_last: base.max_hp, // last known hp, carried across maps and boots (obj_player Create reads it)

			// inventory as-is until phase 2 rebuilds items: array of [item_id, amount]
			inventory_size: global.tuning.inventory.starting_size,
			inventory_array: [],
			equip_item_id_primary: ItemId.BeginnersSword, // sword, bow
			equip_item_id_secondary: -1, // arrow, shield

			// legacy SDP stats, allocated by name from obj_dialog_stat_button - W3b replaces
			// these with store.stats + a recompute
			max_hp: base.max_hp,
			attack: base.attack,
			defence: base.defence,
			accuracy: base.accuracy,
			jump: base.jump,
			walk_speed: base.walk_speed,
			heal_time: base.heal_time, // seconds
			heal_amount: base.heal_amount,
			equip_damage_multiplier: base.equip_damage_multiplier,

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
			name: choose("Ben", "_mo_", "zlazz0", "J3tt.0", "Vilz", "Chocolate", "N00B", "tInA")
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

		// allocated stat points per stat (design doc 7a) - W3b fills these in; wiped by reset_game
		stats: {
			hp: 0,
			damage: 0,
			attack_speed: 0,
			defence: 0,
			crit: 0,
			jump: 0,
			move_speed: 0,
			projectile_speed: 0,
			knockback: 0,
			pickup_range: 0
		}
	}
}


// W2a mirror - remove in W3. Files owned by other wave-2 agents still read/write these globals
// (Display, player_camera, display_banner_message, global_game_controls,
// create_mobile_debug_controls, obj_player Draw). The store is the truth; store_mirror_sync
// pushes it into the globals every step and first folds a write made through a global back in -
// numbers by delta (so a +100 banner reward and a coin pickup in the same step both land), the
// rest by assignment
function store_mirror_seed()
{
	global._store_mirrors = [
		{ global_name: "name",               owner: store.meta,            key: "name" },
		{ global_name: "level",              owner: store.game,            key: "level" },
		{ global_name: "coins",              owner: store.game,            key: "coins" },
		{ global_name: "max_hp",             owner: store.game,            key: "max_hp" },
		{ global_name: "inventory_array",    owner: store.game,            key: "inventory_array" },
		{ global_name: "coins_collected",    owner: store.game.statistics, key: "coins_collected" },
		{ global_name: "zoom_view",          owner: store.settings,        key: "zoom_view" },
		{ global_name: "desktop_fullscreen", owner: store.settings,        key: "fullscreen" }
	]

	var mirrors = global._store_mirrors
	for (var i = 0; i < array_length(mirrors); i++)
	{
		var mirror = mirrors[i]
		var value = mirror.owner[$ mirror.key]
		variable_global_set(mirror.global_name, value)
		mirror.last = value
	}
}

function store_mirror_sync()
{
	var mirrors = global._store_mirrors
	for (var i = 0; i < array_length(mirrors); i++)
	{
		var mirror = mirrors[i]
		var mirrored = variable_global_get(mirror.global_name)

		if (mirrored != mirror.last)
		{
			if (is_real(mirrored) && !is_bool(mirrored)) { mirror.owner[$ mirror.key] += mirrored - mirror.last }
			else { mirror.owner[$ mirror.key] = mirrored }
		}

		var value = mirror.owner[$ mirror.key]
		variable_global_set(mirror.global_name, value)
		mirror.last = value
	}
}
