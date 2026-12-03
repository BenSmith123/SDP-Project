/// @description heal
create_heal_text(id, heal_amount)

hp += heal_amount

get_healthbar_colour(hp, maxhp)

if hp > maxhp
{
    hp = maxhp
}
else
{
    alarm[3] = heal_time * room_speed
}

