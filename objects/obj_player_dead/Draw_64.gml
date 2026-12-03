
// fade to black screen
if fade_in = true
{
    image_alpha -= 0.08
    if image_alpha <= 0 {instance_destroy()}
}

draw_sprite_stretched_ext(spr_black,0,0,0,screen_w,screen_h,c_black,image_alpha)



