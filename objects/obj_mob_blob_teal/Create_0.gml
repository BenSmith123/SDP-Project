
event_inherited()

name = "Teal Blob"
level = 1
hp = 20
attack = 3
defence = 0
accuracy = 5
experience = 8

walkspeed = 1
jump = 0
heal_time = 0 // seconds
heal_amount = 0

aggressive = false // move/attack an enemy when unprovoked
knockback_resist = 0

// skill
has_attack_ability = false // projectiles, skills etc.
attack_distance = 0 // distance before attacking player

block_distance = 3 // distance for checking how far away blocks are (before jumping or turning around)
jump_block_height = 0 // how high a block can be for ai to try jump
drop_distance = 150 // how far below a player is before dropping down
detect_distance = 120 // how far can an ai spot a player
health_run_percent = 0 // percent that health has to be before running away

sprite_stand = spr_mob_blob_teal
sprite_hit = spr_mob_blob_teal
sprite_walk = spr_mob_blob_teal
sprite_jump = spr_mob_blob_teal
sprite_dead = spr_mob_blob_teal
sprite_attack = spr_mob_blob_teal
dead_blend = c_gray

mob_after_initialised() // don't remove
