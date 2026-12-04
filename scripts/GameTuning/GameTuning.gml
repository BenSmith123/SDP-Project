/**
 * Used to prevent needing to search in objects & scripts to make game tuning changes
 *
 * Loaded by initialise_globals before everything else
 */
function load_game_tuning()
{
	global.tuning = {
		player: {
			heal_time: 7,  // seconds between passive heals
			heal_amount: 10,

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
		stats: {
			// the player's stat model (scripts/Stats, design doc 7a):
			//   final = (base + level growth + allocated x per_point + gear/effect adds) x gear/effect mults
			// points are the growth axis - a level alone only adds hp_per_level, so an unspent build still
			// gets a little sturdier. Allocation lives in store.stats, respec is free (stats_respec)
			points_per_level: 3,
			hp_per_level: 2,
			crit_multiplier: 1.5, // damage x this on a crit (roll_player_damage)
			keys: ["hp", "damage", "attack_speed", "defence", "crit", "jump", "move_speed", "projectile_speed", "knockback", "pickup_range"],
			// units: hp/damage/defence flat, jump/move_speed px per step, pickup_range px,
			// attack_speed/projectile_speed/knockback multipliers (1 = normal), crit a 0-1 chance
			base:      { hp: 30, damage: 6, attack_speed: 1,    defence: 0, crit: 0,    jump: 14,  move_speed: 4,    projectile_speed: 1,    knockback: 1,    pickup_range: 40 },
			per_point: { hp: 5,  damage: 1, attack_speed: 0.03, defence: 1, crit: 0.01, jump: 0.3, move_speed: 0.15, projectile_speed: 0.04, knockback: 0.05, pickup_range: 8 }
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

			// being hit (deal_damage_to_mob) - the impulse per weapon lives in tuning.combat.knockback;
			// these are the fallback for an untyped hit and the stun every hit applies
			hit_knockback_x: 5,  // shove away from the attacker (px/step, decays - see combat.knockback_decay_*)
			hit_knockback_y: -3, // small pop off the floor so the shove carries instead of grinding
			hit_stun_time: 20    // steps a hit mob has no AI (scaled by 1 - knockback_resist)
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
			// exp curve - the highest tier whose from_level <= the level being left adds its max_exp
			// (level_up). Stat growth is points only (tuning.stats)
			tiers: [
				{ from_level: 1,  max_exp: 10 },
				{ from_level: 5,  max_exp: 20 },
				{ from_level: 11, max_exp: 100 },
				{ from_level: 21, max_exp: 200 },
				{ from_level: 31, max_exp: 400 }
			]
		},
		death: {
			coin_loss_percent: 100, // of coins carried (banked coins are safe)
			exp_loss_percent: 100   // of exp into the current level
		},
		inventory: {
			starting_size: 21,
			max_size: 42 // the game shop sells slots up to here
		},
		combat: {
			// knockback impulse (px/step) per weapon type, x the player's knockback_mult,
			// x (1 - mob.knockback_resist). Untyped hits use mob.hit_knockback_x
			knockback: { sword: 10, bow: 5, thrown: 3.5 },
			crit_knockback_mult: 1.5,   // a crit shoves harder
			kill_knockback_mult: 1.6,   // the killing blow flings the body harder
			knockback_decay_ground: 0.88, // kb velocity kept per step while on the floor
			knockback_decay_air: 0.97,    // ...and while airborne (carries further off a ledge)
			knockback_stop: 0.3,        // below this px/step the knockback is over
			launch_vspeed: -10,         // upward hit (player airborne / projectile flying up) pops the mob
			juggle_vspeed: -6,          // a hit on an airborne mob resets it to this so juggles hold
			stun_steps: 20,             // AI off after a hit (mob.hit_stun_time wins when set - same number)
			hit_stop_steps: 3,          // steps the mob + player freeze on a landed melee hit
			hit_stop_kill_steps: 5,     // a killing blow holds longer
			flash_hold_steps: 3,        // white hit-flash holds at full strength this long...
			flash_steps: 6,             // ...then fades out over this many steps
			squash_amount: 0.18,        // hit squash: the mob draws this much wider + shorter at the moment of impact
			squash_steps: 8,            // ...easing back over this many steps (draw only, the mask is untouched)
			// sprite hit fx (Deployables impact pack) - px on screen
			crit_flare_px: 150,
			crit_ring_px: 80,
			crit_splat_px: 130,
			slash_px: 110,
			wall_bounce_loss: 0.4,      // knockback kept after bouncing off a solid wall = 1 - this
			fall_death_margin: 200,     // px below the room bottom a mob dies (drops land at its last ground spot)
			land_dust_min_vspeed: 6,    // landing faster than this puffs dust
			large_mob_hp: 500,          // maxhp at or above this = large (kill shake)
			shake_kill_large: 0.25,
			shake_crit: 0.08,
			shake_launch: 0.08,
			max_damage_texts: 40,      // floating numbers alive at once - new ones are skipped past this
			// hit fx particle counts (phones later - keep modest)
			spark_count: 6,
			spark_count_big: 12,        // crit / kill
			death_poof_count: 5
		}
	}
}
