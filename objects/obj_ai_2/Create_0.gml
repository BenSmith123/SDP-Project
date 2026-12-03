
event_inherited()

name = "Drone Operator"
level = 20
hp = 100
attack = 40
defence = 20
accuracy = 5
experience = 100

walkspeed = 2
jump = 0
heal_time = 0 // seconds
heal_amount = 0

aggressive = true // move/attack an enemy when unprovoked
knockback_resist = 0
can_be_stunned = false

// skill
attack_ability = mob_attack_shoot
has_attack_ability = true // projectiles, skills etc.
attack_distance = 200 // distance before attacking player

block_distance = 40 // distance for checking how far away blocks are (before jumping)
jump_block_height = 0 // how high a block can be for ai to try jump
drop_distance = 150 // how far below a player is before dropping down
detect_distance = 120 // how far can an ai spot a player
health_run_percent = 20 // percent that health has to be before running away

sprite_stand = sprite_index
sprite_walk = sprite_index
sprite_jump = sprite_index
sprite_dead = spr_mob_drone_commander
dead_blend = c_gray
sprite_attack = sprite_index
sprite_projectile = spr_projectile_rocket
hover_height = 14 // draw-time only (ai_parent Draw) - origin and mask at the feet

projectile_obj = obj_projectile_mob_tracking

image_speed = 0.1

mob_after_initialised() // don't remove
