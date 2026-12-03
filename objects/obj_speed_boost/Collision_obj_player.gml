
if active = true
{
    fx = instance_create(x,y,obj_fx_pick_up)
    fx.sprite_index = sprite_index

    status_effect_apply(other, "speed_boost", "move_speed", 0, 1.5, 10)
    active = false
    
    alarm[0] = 600
}
