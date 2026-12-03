///@description Drop items/coins. Called when mob is killed
function mob_drop()
{
	
	var coin_min = 0
	var coin_max = 10
	
	// TODO - enum for each mob instead of checking object_index?	
	switch(object_index)
	{
		case obj_mob_drone: 
			mob_drop_item(ItemId.DronePiece)
		break
		
		case obj_ai_2: 
			mob_drop_item(ItemId.DroneHeart)
			coin_min = 20
			coin_max = 40
		break
		
		case obj_mob_training_bot: 
		case obj_mob_training_bot_fly: 
			mob_drop_item(ItemId.Battery)
			coin_max = 0
		break
		
		case obj_mob_dragon: 
			mob_drop_item(ItemId.DragonEgg)
			coin_min = 20
			coin_max = 40
		break
	}
	
	// common drops!
	mob_drop_item(ItemId.Helmet, 30)
	mob_drop_item(ItemId.Banana, 100)
	
	mob_drop_item(ItemId.GoldPlate, 500)
	mob_drop_item(ItemId.GoldRock, 1000)
	mob_drop_item(ItemId.Orb, 150)
	mob_drop_item(ItemId.RevivePotion, 300)
	mob_drop_item(ItemId.Ruby, 100)
	
	// equips
	mob_drop_item(ItemId.BasicSword, 100)
	mob_drop_item(ItemId.BasicShuriken, 100)
	mob_drop_item(ItemId.Kunai, 100)
	mob_drop_item(ItemId.BasicShuriken, 200)
	mob_drop_item(ItemId.ThrowingStar1, 300)
	mob_drop_item(ItemId.ThrowingStar2, 300)
	mob_drop_item(ItemId.SnowflakeStar, 400)

	mob_drop_coins(coin_min, coin_max)

}


/// @param item_id {ItemId}
function mob_drop_item(item_id, chance = 0) 
{
	if chance != 0 // default skip this and 100% spawn
	{ 
		if !random_chance(chance) { exit }
	}
	
	var item_details = get_item(item_id)

	var item = mob_drop_spawn(obj_item_pickup_any, item_details.sprite)
	item.item_details = item_details
}


/// @desc spawn a drop resting on the floor, tossed in a random direction. Starts at the mob's feet and is
/// nudged up out of any block it lands inside - basic_collision_and_gravity zeroes a drop that starts embedded,
/// which is how drops ended up stuck in the ground
function mob_drop_spawn(drop_obj, drop_sprite = undefined)
{
	var drop = instance_create(x, bbox_bottom, drop_obj)
	with (drop)
	{
		if !is_undefined(drop_sprite) { sprite_index = drop_sprite }
		var nudge = 64
		while (place_meeting(x, y, obj_block) && nudge > 0) { y -= 1; nudge -= 1 }
		hspeed = irandom_range(-3, 3)
		vspeed = irandom_range(-2, -4)
	}
	return drop
}


///@description Create random num of coins in random directions from mob
function mob_drop_coins(minimum = 0, maximum = 10)
{
    var coin_num = irandom_range(minimum, maximum)
    repeat(coin_num)
    {
		mob_drop_spawn(obj_coin)
    }
}
