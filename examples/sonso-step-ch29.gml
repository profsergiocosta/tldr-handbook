event_inherited()

if timer == 0
    exit

// ---------- the arena reacts to the mood ----------
if pattern == "annoyed" {
    o_eff_bg.image_blend = make_color_rgb(255, 120, 90)   // the world heats up
}
else if pattern == "curious" {
    o_eff_bg.image_blend = make_color_rgb(150, 190, 255)  // and cools down
}
else
    o_eff_bg.image_blend = c_white                        // neutral

if pattern == "calm" {
    if timer % 30 == 0 && timer < timer_end - 30 {
        _side *= -1                              // alternate left/right
        var _gap = irandom_range(-20, 20)        // where the row group is centred

        for (var i = -1; i <= 1; i ++) {
            instance_create(o_bullet_sonso_claw,
                o_enc_box.x + 80 * _side,
                o_enc_box.y + _gap + i * 26,
                DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                    speed: 3,
                    direction: (_side == 1 ? 180 : 0),
                    att: 4,
                    graze: 4,
                    time_points: 8
                })
        }
    }
}
else if pattern == "annoyed" {
    // 1) fast drizzle from above
    if timer % 10 == 0 && timer < timer_end - 50 {
        instance_create(o_enc_bullet,
            o_enc_box.x + irandom_range(-32, 32),
            o_enc_box.y - 60,
            DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                speed: 4, direction: 270, att: 4
            })
    }

    // 2) THE POUNCE: a BLUE wall crosses the whole box
    if timer == timer_end - 45 {
        audio_play(snd_spawn_attack)

        instance_create(o_enc_bullet,
            o_enc_box.x - 100, o_enc_box.y,
            DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                color: BULLET_COLOR.BLUE,
                speed: 4, direction: 0, att: 5,
                image_xscale: 1.5, image_yscale: 6    // 22 x 90 px — undodgeable
            })
    }
}
else if pattern == "curious" {
    if timer == 10 {
        for (var i = 0; i < 10; i ++) {
            var _ang = i * 36                      // 360/10

            instance_create(o_enc_bullet,
                o_enc_box.x + lengthdir_x(90, _ang),
                o_enc_box.y + lengthdir_y(90, _ang),
                DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                    color: BULLET_COLOR.ORANGE,
                    speed: 1, direction: _ang + 180,
                    att: 3
                })
        }
    }
}

__support_destroy_check()
