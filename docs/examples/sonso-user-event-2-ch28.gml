event_inherited()

switch pattern {                    // remember: pattern IS the cat's mood
    case "annoyed":
        o_enc.mybox.width  = 55     // he corners you
        o_enc.mybox.height = 55
        break

    case "curious":
        o_enc.mybox.width  = 90     // he circles you, with room to spare
        o_enc.mybox.height = 90
        break

    default:
        o_enc.mybox.width  = 75
        o_enc.mybox.height = 75
        break
}

if pattern == "annoyed" {
    // Coordinates relative to the CENTRE of the 55 × 55 arena.
    var _offsets = [[-19, -19], [11, 11]]
    for (var i = 0; i < array_length(_offsets); i ++) {
        var _c = instance_create(o_enc_box_solid,
            o_enc_box.x + _offsets[i][0],
            o_enc_box.y + _offsets[i][1],
            DEPTH_ENCOUNTER.BOX - 1)

        _c.sprite_index = spr_pixel
        _c.mask_index   = spr_pixel
        _c.image_xscale = 8
        _c.image_yscale = 8
        _c.image_blend  = make_color_rgb(180, 160, 140)
        _c.visible      = true

        array_push(_stones, _c)
    }
}
