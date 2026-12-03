
// lose exp and coins
var coins_lost = round(global.coins * global.tuning.death.coin_loss_percent / 100)
var experience_lost = round(global.experience * global.tuning.death.exp_loss_percent / 100)

// statistics
global.player_deaths += 1
global.coins_lost += coins_lost
global.experience_lost += experience_lost

global.coins -= coins_lost
global.experience -= experience_lost
global.mob_kills_current = 0


// reset map & player position
// prevent bug - if player is killed and game closed, player will 
// spawn where he died and most likely die again instantly 
global.current_map_name = global.respawn_map_name
global.current_player_x = -1
global.player_is_respawning = true

global.hp_last = global.max_hp // max hp for next spawn

var dead_body = instance_create(x,y,obj_player_dead)
dead_body.sprite_index = sprite_dead
dead_body.friction = friction
dead_body.hspeed = hspeed
dead_body.vspeed = vspeed
dead_body.image_xscale = image_xscale


// destroy controller obj if its enabled
if global.joystick_enabled { with (obj_joystick) instance_destroy() }

instance_destroy(arrow_key_parent)
instance_destroy(obj_hud)
instance_destroy(obj_heal_text)


