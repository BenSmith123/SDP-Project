
// thrust glow under the hovering body, behind it (lifted by the same hover_height the body is drawn at)
var t = current_time / 1000
var flick = 0.9 + 0.08 * sin(t * 14) + 0.05 * sin(t * 37)
draw_sprite_ext(spr_mob_thrust, 0, x, bbox_bottom - 2 - hover_height, 0.18, 0.18 * flick, 0, c_white, image_alpha * (0.75 + 0.15 * sin(t * 22)))

event_inherited()
