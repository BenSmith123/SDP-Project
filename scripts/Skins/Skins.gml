// player skins - placeholder sets (round 1 gate notes). Origins are baked into every skin .yy
// the way W0 did for spr_player_* (x = w/2, y = h - 34, dead y = h/2 + 12), so no runtime offsets.
// store.meta.skin holds the index: random on a new game, persisted, survives reset_game

function initialise_skins()
{
	global.skins = [
		{ name: "Default", stand: spr_player_stand, walk: spr_player_walk, jump: spr_player_jump, climb: spr_player_climb, swing: spr_player_swing, throw: spr_player_throw, throw_2: spr_player_throw_2, shoot: spr_player_shoot, dead: spr_player_dead },
		{ name: "Ben", stand: spr_skin_1_stand, walk: spr_skin_1_walk, jump: spr_skin_1_jump, climb: spr_skin_1_climb, swing: spr_skin_1_swing, throw: spr_skin_1_throw, throw_2: spr_skin_1_throw_2, shoot: spr_skin_1_shoot, dead: spr_skin_1_dead },
		{ name: "Shadow", stand: spr_skin_2_stand, walk: spr_skin_2_walk, jump: spr_skin_2_jump, climb: spr_skin_2_climb, swing: spr_skin_2_swing, throw: spr_skin_2_throw, throw_2: spr_skin_2_throw_2, shoot: spr_skin_2_shoot, dead: spr_skin_2_dead },
		{ name: "Knight", stand: spr_skin_3_stand, walk: spr_skin_3_walk, jump: spr_skin_3_jump, climb: spr_skin_3_climb, swing: spr_skin_3_swing, throw: spr_skin_3_throw, throw_2: spr_skin_3_throw_2, shoot: spr_skin_3_shoot, dead: spr_skin_3_dead },
	]
}

/// @desc sprite for an action ("stand", "walk", "swing", ...) of a skin - skin 0's when the skin lacks it
/// @param action {String}
/// @param skin_index {Real} - default the player's skin
function skin_sprite(action, skin_index = store.meta.skin)
{
	var skin = global.skins[clamp(skin_index, 0, array_length(global.skins) - 1)]
	var action_sprite = skin[$ action]
	return is_undefined(action_sprite) ? global.skins[0][$ action] : action_sprite
}

/// @desc items name their attack animation as a skin-0 sprite (sprite_player_attack) - the same action on the given skin
/// @param base_sprite {Asset.GMSprite}
/// @param skin_index {Real} - default the player's skin
function skin_attack_sprite(base_sprite, skin_index = store.meta.skin)
{
	var actions = ["swing", "throw", "throw_2", "shoot"]
	for (var i = 0; i < array_length(actions); i++)
	{
		if global.skins[0][$ actions[i]] == base_sprite { return skin_sprite(actions[i], skin_index) }
	}
	return base_sprite
}

/// @desc set the player's sprites from store.meta.skin - call from obj_player (Create, and on every skin change)
function player_apply_skin()
{
	sprite_stand = skin_sprite("stand")
	sprite_walk = skin_sprite("walk")
	sprite_jump = skin_sprite("jump")
	sprite_jump_in_direction = sprite_jump
	sprite_climb = skin_sprite("climb")
	sprite_dead = skin_sprite("dead")
	sprite_index = sprite_stand
	set_weapon_sprites() // the attack animation is the equipped weapon's action on this skin
}

/// @desc cycle to the next skin (debug K / mobile debug menu) - live on the player, saved with meta
function skin_next()
{
	store.meta.skin = (store.meta.skin + 1) mod array_length(global.skins)
	with (obj_player) { player_apply_skin() }
	print($"skin -> {global.skins[store.meta.skin].name}")
}
