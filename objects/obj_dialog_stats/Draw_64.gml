
event_inherited()

scr_text_2()
draw_text(dialog_center_x-120, dialog_y_top+100, "Stat points: " +string(store.game.stat_points))

scr_text_4()
draw_set_halign(fa_left)

var attack_with_equip = store.game.attack * (1 + store.game.equip_damage_multiplier)
var equip_text = string(store.game.equip_damage_multiplier * 100) + "%"

var stats_text = @"
Damage: "+string(round((store.game.attack/2) + store.game.accuracy)) +" ~ "+string(attack_with_equip) +@"

Attack: "+string(attack_with_equip)+ $" ({equip_text} from equipped items)" +@"

Speed: "+string(store.game.walk_speed) +@"
Jump: "+string(store.game.jump) +@"

Heal time (sec): "+string(store.game.heal_time) +@"
Knockback: 20" +@"


Total mobs killed: "+string(store.game.statistics.mob_kills) +@"

Mobs killed since last death: "+string(store.game.statistics.mob_kills_current)
		
draw_text(dialog_x_left+80, dialog_y_top+240, stats_text)

