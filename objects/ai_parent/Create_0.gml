// initialise and default every mob variable

// big code comment: https://patorjk.com/software/taag/#p=display&f=Ivrit

//   ____                            _             
//  / ___| __ _ _ __ ___   ___ _ __ | | __ _ _   _ 
// | |  _ / _` | '_ ` _ \ / _ \ '_ \| |/ _` | | | |
// | |_| | (_| | | | | | |  __/ |_) | | (_| | |_| |
//  \____|\__,_|_| |_| |_|\___| .__/|_|\__,_|\__, |
//                            |_|            |___/ 
// (used in game - not modified by different mobs)

var tune = global.tuning.mob

friction = tune.friction

// automatically show when debugging is on
show_main_variables = is_show_debug
show_detect_distance = false

// IN-GAME
enemy = obj_player // nearest enemy
image_xscale = choose(-1,1) // which way to start walking
depth = Depth.Mob
attacker = "" // player that attacked
state = "Spawn.." // debug
spawner = noone // id of the spawner object - used to count num of active AI
can_shoot = true
can_turn = true
stay = false // done move (while fighting, etc)
hurt = false // ? unused atm
show_hp = false // only show hp when provoked
healthbar_colour = HealthColour.Green
is_on_ground = false
has_been_attacked = false
is_left_of_enemy = false
facing_left = false
reached_dead_end = false // used to override the direction when running from player (avoids ai walking through walls when running away)
attacking = false // for sprite managing
soft_kill = false // when ai is not killed by the player, don't reward
speed_in_direction = 0 // hspeed or negative hspeed (depending on direction)
stunned = false // temporarily stop moving when hit

// combat feel (deal_damage_to_mob / scr_ai_movement / ai_parent Step + Draw)
kb_hspeed = 0 // knockback velocity, decays - rides on top of ai_hspeed
ai_hspeed = 0 // the AI's own horizontal intent (walk / jump momentum)
hit_stop = 0 // steps frozen after a hit (mob_hit_stop_start)
hit_stop_hspeed = 0
hit_stop_vspeed = 0
hit_stop_image_speed = 0
flash = 0 // steps of white hit-flash left
hit_squash = 0 // steps of hit squash left (Draw only)
hover_height = 0 // drones: the art is drawn this far above y; physics, drops, nametag and mask stay at the real feet
last_ground_x = x // a mob knocked off the map drops its loot where it last stood
last_ground_y = y
fell_off_map = false

// idle random
alarm[1] = irandom_range_frames(tune.idle_first_min, tune.idle_first_max)

image_alpha = 0
alarm[6] = 1 // fade in



//  ____        __             _ _       
// |  _ \  ___ / _| __ _ _   _| | |_ ___ 
// | | | |/ _ \ |_ / _` | | | | | __/ __|
// | |_| |  __/  _| (_| | |_| | | |_\__ \
// |____/ \___|_|  \__,_|\__,_|_|\__|___/
//
// (either unused or overridden by mobs)

name = "?"
level = 1
maxhp = 10
attack = 5
defence = 0
accuracy = 5
experience = 0

walkspeed = 0
jump = 0
heal_time = 0 // seconds
heal_amount = 0

aggressive = false // move/attack an enemy when unprovoked
knockback_resist = 0 // 0..1 share of a hit's knockback ignored (1 = immovable). Dragons high
can_be_stunned = true // false: hits never pause the AI (the knockback still shoves)

// skill
attack_ability = function() {} // empty function to default mob attacks
has_attack_ability = false // projectiles, skills etc.
attack_distance = 0 // distance before attacking player
stay_while_attacking = false // prevent movement while in attack
animated_attack = false
do_damage_frame = tune.do_damage_frame // image index of animation on when to deal the damage (only for animated attacks)

block_distance = 0 // distance for checking how far away blocks are (before jumping)
jump_block_height = 0 // how high a block can be for ai to try jump
drop_distance = tune.drop_distance // how far below a player is before dropping down
detect_distance = tune.detect_distance // how far can an ai spot a player
health_run_percent = tune.health_run_percent // percent that health has to be before running away

sprite_stand = sprite_index
sprite_walk = sprite_index
sprite_jump = sprite_index
sprite_hit = sprite_index
sprite_dead = sprite_index
sprite_attack = sprite_index
sprite_projectile = spr_projectile_laser

projectile_obj = obj_projectile_mob_basic

animated_death = false
dead_blend = c_white // tint for the dead body - mobs without a dead sprite reuse their live one darkened

image_speed = 0.1
// friction = 0.25
