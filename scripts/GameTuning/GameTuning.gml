/**
 * Used to prevent needing to search in objects & scripts to make game tuning changes
 *
 * Loaded by initialise_globals before everything else
 */
function load_game_tuning()
{
	global.tuning = {
		player: {
			// fresh-save base stats (initialise_stored_globals) - W3b's stat system replaces these
			max_hp: 30,
			attack: 6,
			defence: 0,
			accuracy: 0,
			jump: 14,
			walk_speed: 4,
			heal_time: 7,  // seconds between passive heals
			heal_amount: 10,
			equip_damage_multiplier: 0,

			// movement (obj_player - cached into instance vars in Create)
			friction_power: 0.5, // horizontal velocity lost per step on the ground (quartered in the air). NOTE - 1 may make the player face the wrong way after moving
			grav_speed: 1,       // vertical velocity gained per step
			collision_distance: 5,
			double_jump_fx_steps: 20, // afterimage trail length after a double jump

			// combat
			can_be_hit_time: 60,              // i-frames after a hit (steps)
			melee_attack_range: 100,
			melee_hit_y_tolerance: 20,        // px above/below the player a melee swing still connects
			attack_cooldown: 30,              // steps between attacks
			attack_sprite_time: 20,           // steps the attack sprite stays up (instant attacks)
			attack_sprite_time_animated: 10,  // ...after the last frame of an animated attack
			npc_attack_block_time: 15,        // mobile: attacking blocked this long while near an NPC bubble (finger still on the button)
			projectile_speed: 14,
			projectile_spawn_offset: 20,      // px in front of the player a projectile appears
			projectile_target_distance: 500,  // auto-aim range for ranged attacks
			hit_knockback_x: 5,               // shove away from whatever hit the player
			hit_knockback_y: -8
		},
		physics: {
			gravity: 0.5,         // apply_gravity - mobs, coins, drops, projectiles
			terminal_velocity: 12
		},
		mob: {
			friction: 0.1,
			// ai_parent defaults - mobs override these in their Create
			detect_distance: 120,   // how far a mob can spot the player
			drop_distance: 150,     // how far below the player must be before dropping down
			health_run_percent: 20, // hp percent below which the mob runs away
			do_damage_frame: 5,     // animated attacks deal damage on this image_index
			fade_in_alpha_per_step: 0.05,

			// idling (ai_parent Alarm 1 / 5), seconds
			idle_first_min: 2,  // first idle check after spawn
			idle_first_max: 14,
			idle_interval_min: 6, // then every...
			idle_interval_max: 12,
			idle_stay_min: 3,   // how long a passive mob stands still
			idle_stay_max: 8,
			idle_retry_airborne: 2, // re-check sooner when mid-air

			// steering
			turn_cooldown: 60,            // steps before a mob may turn around again
			room_edge_turn_distance: 40,  // px from the room edge a mob turns back
			platform_edge_gap: 20,        // px before a platform edge a mob turns/jumps
			platform_edge_jump_chance: 3, // random_chance(n) to jump off instead of turning
			jump_down_distance: 120,      // px a mob teleports down when the player is below
			jump_down_min_gap: 100,       // player must be at least this far below

			// attacking
			attack_cooldown_animated: 120, // steps after an animated attack ends
			shoot_cooldown: 90,            // steps between shots
			shoot_sprite_time: 15,         // steps the attack sprite stays up after a shot
			projectile_speed: 8,
			projectile_spawn_offset: 20,
			ground_slam_knockback: 20,     // player vel_x from the dragon's slam

			// being hit (deal_damage_to_mob)
			hit_knockback_x: 3,  // shove away from the attacker
			hit_knockback_y: -2,
			hit_stun_time: 45    // steps
		},
		spawner: {
			skip_spawn_chance: 3 // random_chance(n) - a spawn tick is skipped
		},
		camera: {
			follow_smooth: 0.03,     // camera follow speed (0 = no movement, 1 = instant)
			zoom_view_scale: 0.75,   // view size vs screen when zoom_view is on (mobile default)
			zoom_view_y_offset: 40,  // zoomed view sits this many px higher so half the screen is not floor
			parallax_far: 0.25,      // Parallax1 layer scroll factor
			parallax_near: 0.5,      // Parallax2
			// event-driven screen shake (trauma system, see player_camera): offset =
			// shake_max_px * trauma, decaying by shake_decay per step. Callers add
			// 0.06-0.6 trauma - a heavy hit (0.25) kicks +-12px for ~8 steps
			shake_max_px: 50,
			shake_decay: 0.03        // trauma lost per step
		},
		level: {
			max_level: 100,
			starting_max_exp: 10,
			// per-level gains - the highest tier whose from_level <= the level being left
			// applies (level_up_increase_stats). attack_per_level adds level x that on top of attack
			tiers: [
				{ from_level: 1,  stat_points: 0,  max_exp: 10,  max_hp: 0,  attack: 0,  attack_per_level: 0, defence: 0, accuracy: 0 },
				{ from_level: 5,  stat_points: 8,  max_exp: 20,  max_hp: 0,  attack: 0,  attack_per_level: 0, defence: 0, accuracy: 0 },
				{ from_level: 11, stat_points: 10, max_exp: 100, max_hp: 0,  attack: 10, attack_per_level: 0, defence: 1, accuracy: 0 },
				{ from_level: 21, stat_points: 0,  max_exp: 200, max_hp: 5,  attack: 15, attack_per_level: 0, defence: 2, accuracy: 2 }, // stat points stop - auto-assigned from here
				{ from_level: 31, stat_points: 0,  max_exp: 400, max_hp: 10, attack: 0,  attack_per_level: 1, defence: 3, accuracy: 4 }
			]
		},
		death: {
			coin_loss_percent: 100, // of coins carried (banked coins are safe)
			exp_loss_percent: 100   // of exp into the current level
		},
		inventory: {
			starting_size: 21,
			max_size: 42 // the game shop sells slots up to here
		}
	}
}
