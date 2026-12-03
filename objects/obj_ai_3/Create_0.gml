
event_inherited()

name = "Player"+string(irandom(140))
level = 15
hp = 50
attack = 25
defence = 6
accuracy = 15
experience = 40

walkspeed = 4
jump = 10
heal_time = 3 // seconds
heal_amount = 20

aggressive = false // move/attack an enemy when unprovoked
knockback_resist = 0
can_be_stunned = false

// skill
attack_ability = mob_attack_shoot
has_attack_ability = true // projectiles, skills etc.
attack_distance = 300 // distance before attacking player

block_distance = 40 // distance for checking how far away blocks are (before jumping)
jump_block_height = -140 // how high a block can be for ai to try jump
drop_distance = 150 // how far below a player is before dropping down
detect_distance = 360 // how far can an ai spot a player
health_run_percent = 20 // percent that health has to be before running away

// a random player skin so the "players" vary
var skin = irandom(array_length(global.skins) - 1)
sprite_stand = skin_sprite("stand", skin)
sprite_walk = skin_sprite("walk", skin)
sprite_jump = skin_sprite("jump", skin)
sprite_dead = skin_sprite("dead", skin)
sprite_attack = skin_sprite("shoot", skin)
sprite_projectile = spr_bullet_2

image_speed = 0.1

mob_after_initialised() // don't remove
