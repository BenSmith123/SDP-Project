
depth = Depth.Player
player_set_start_position()

// store room for when game is next loaded
store.game.current_map_name = room_get_name(room)

//if is_mobile() {
instance_create(screen_w * 0.8, 32, obj_button_open_inventory)
instance_create(screen_w * 0.7, 32, obj_button_open_stats)
instance_create(screen_w * 0.6, 32, obj_button_open_debug)

if store.settings.joystick_enabled { instance_create(x,y,obj_joystick) }

var tune = global.tuning.player

state = "-" // temporary (testing)
collision_distance = tune.collision_distance // for when player is about to hit a block

hp = store.game.hp_last

update_player_stats() // set all stats

// IN-GAME

_image_speed = 0.2 // default image_speed to revert back to
image_speed = _image_speed
can_attack = true
attacking = false
move_direction = "" // for when key or arrow is pressed
can_be_hit = true // when the player can be hit again after taking damage
can_be_hit_time = tune.can_be_hit_time // steps
start_speed = store.game.walk_speed
second_jump = false // see if its the players second jump
melee_attack_range = tune.melee_attack_range
disable_block_collision = false // used for jumping down through SLOPE blocks
is_on_ladder = false
create_second_jump_fx = false
second_jump_fx_count = tune.double_jump_fx_steps

head_x = 0 // the x position for the head (to match all player sprites)

// movement variables
move_left = false
move_right = false
move_jump = false
move_jump_down = false
move_attack = false
move_temp = false // debug

sprite_stand = spr_player_stand
sprite_walk = spr_player_walk
sprite_jump = spr_player_jump
sprite_jump_in_direction = spr_player_jump
sprite_climb = spr_player_climb
sprite_dead = spr_player_dead
sprite_index = sprite_stand

// the equipped weapon decides the attack animation, projectile and melee/ranged
set_weapon_sprites = function()
{
	var equip = get_item(store.game.equip_item_id_primary)
	if is_undefined(equip) { exit }

	sprite_attack = equip.sprite_player_attack
	sprite_carrying = equip.sprite_carrying
	sprite_projectile = equip.sprite_projectile
	sprite_weapon_attack = equip.sprite_attacking
	melee_attack = is_undefined(sprite_projectile)
	animated_attack = sprite_get_number(sprite_attack) > 1
	attack = store.game.attack * (1 + store.game.equip_damage_multiplier)
}
set_weapon_sprites()

collision_tilemap = layer_tilemap_get_id("CollisionTiles")

// cached from tuning - read every step (End Step)
friction_power = tune.friction_power
grav_speed = tune.grav_speed

vel_x = 0
vel_y = 0

grounded = false

instance_create(x,y,obj_hud)


draw_item_on_back = function()
{
	if sprite_carrying == undefined || sprite_index == sprite_attack { exit }
	draw_sprite_ext(sprite_carrying, 0, x, y+8, image_xscale, image_yscale, image_angle, image_blend, image_alpha)
}

// check if the player should be healing
check_for_heal = function()
{
	if hp > max_hp { hp = max_hp }
	else { alarm[3] = heal_time * room_speed }
}


check_for_heal()