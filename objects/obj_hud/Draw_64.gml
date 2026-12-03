
if !instance_exists(obj_player) { exit }

var c_top = #d9d9d9
var c_bottom = c_white

if low_health_alpha != 0
{
    draw_sprite_stretched_ext(spr_hit_effect,0,0,0,screen_w,screen_h,image_blend,low_health_alpha)
}


draw_sprite(spr_hud,0,10,10)

// HEALTH BAR
draw_sprite_part(spr_hud_health_bar,health_colour,0,0,(obj_player.hp/obj_player.max_hp * 287),31,78,16) // 20 = sprite height // 146 = sprite width

// EXPERIENCE BAR
draw_sprite_part(spr_hud_experience,0,0,0,(store.game.experience/store.game.max_exp * 265),18,68,48) // 127 = sprite width


// level
font_style_center_normal(font_arial_20_bold)
draw_text_outline_colour(44, 42, store.game.level, c_top, c_bottom, c_black, 1, image_alpha)

// name + EXP number
font_style_normal(font_arial_12_bold)
draw_set_valign(fa_middle)
draw_text_outline_colour(88, 33, store.meta.name, c_top, c_bottom, c_black, 1, image_alpha)
draw_text_outline_colour(88, 58, string(store.game.experience) + "/" + string(store.game.max_exp), c_top, c_bottom, c_black, 1, image_alpha)

// coins
var coin_text = $"${number_format_commas(store.game.coins)}"
var coin_spr_width = string_width(coin_text) + 19
draw_sprite_stretched(spr_coin_hud,0,66,72, coin_spr_width, 28)
draw_text_outline_colour(75, 87, coin_text, c_yellow, #f5d442, c_black, 1, image_alpha)


// RIGHT ALIGNED TEXT - health text + EXP percentage
font_style_right_normal(font_arial_12_bold)
draw_set_valign(fa_middle)
draw_text_outline_colour(336, 33, string(obj_player.hp) + "/" + string(obj_player.max_hp), c_top, c_bottom, c_black, 1, image_alpha)
draw_text_outline_colour(316, 58, string(store.game.experience/store.game.max_exp*100) + "%", c_top, c_bottom, c_black, 1, image_alpha)
