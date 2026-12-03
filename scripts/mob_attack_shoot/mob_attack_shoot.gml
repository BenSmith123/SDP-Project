function mob_attack_shoot() 
{
	
	// TODO - replace this will cool-down vars (move out of shoot script & put in mob_attack)
	var tune = global.tuning.mob
	alarm[0] = tune.shoot_cooldown // can shoot again
	alarm[4] = tune.shoot_sprite_time // turn off sprite

	var bullet_x = facing_left
		? -tune.projectile_spawn_offset
		: tune.projectile_spawn_offset

	var bullet_speed = image_xscale * tune.projectile_speed
    
	var bullet_y = (bbox_top + bbox_bottom) / 2 - hover_height // drawn body centre - mob origins are at the feet
	var bullet = instance_create(x+bullet_x, bullet_y, projectile_obj)
	bullet.sprite_index = sprite_projectile
	bullet.attack = attack
	bullet.accuracy = accuracy
	
	if projectile_obj != obj_projectile_mob_basic { exit }
	
	// shoot in straight line if player is on same platform
	if scr_ai_meet_y()
	{
		bullet.shoot_straight(image_xscale, bullet_speed)
		exit
	}
	
	// shoot towards player
	var target = instance_nearest(x,y, enemy)
	if target == noone { exit }
	
	var _speed = abs(bullet_speed) // make speed positive as the direction now decides the bullet movement
	var _direction = point_direction(x,y,target.x,target.y)
	
	bullet.shoot_in_direction(_speed, _direction)
}


function mob_attack_ground_slam()
{
	var p = instance_find(obj_player, 0) // written to below - never the object index (YYC)
	
	if !instance_exists(p) { exit }

	if p.grounded 
	{ 
		var player_was_hit = deal_damage_to_player(p) 
		if player_was_hit
		{
			var knockback = global.tuning.mob.ground_slam_knockback
			p.vel_x = x < p.x ? knockback : -knockback
			
			// create spark fx on player
			with (p) { effect_create_spark_blue() }
		}
	}
}