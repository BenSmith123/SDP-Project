
x = round(x)
y = round(y)

ai_draw_debug_info()

draw_nametag(name, bbox_bottom + 6)

if (show_hp) { draw_health_bar_small(hp, maxhp) } // only once provoked (deal_damage_to_mob)

draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha)
