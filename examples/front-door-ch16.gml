// room_living_room, o_living_front_door: Instance Creation Code
interaction_code = function() {
    if !memory_get("house", "got_key") {
        dialogue_start("* (Locked. Grandma keeps the key.)")
        return
    }

    cutscene_create()
    cutscene_player_canmove(false)

    // Later visits: this is now a familiar passage.
    if memory_get("dark_world", "landed") {
        cutscene_audio_play(snd_dooropen)
        cutscene_set_variable(o_living_front_door, "sprite_index", spr_living_front_door_open)
        cutscene_actor_move(get_leader(), new actor_movement(280, 62, 12,,, DIR.UP))
        cutscene_func(fader_fade, [0, 1, 15])
        cutscene_func(music_fade, [0, 0, 15])
        cutscene_sleep(15)
        cutscene_func(room_goto, room_dark_arrival)
        cutscene_play()
        return
    }

    // First visit: discover the doorway and fall.
    cutscene_dialogue("* (You unlock the front door with Grandma's key.)")
    cutscene_audio_play(snd_dooropen)
    cutscene_set_variable(o_living_front_door, "sprite_index", spr_living_front_door_open)
    cutscene_sleep(30)

    cutscene_dialogue([
        "* (There is no street outside.)",
        "* (There is nothing outside at all.)"
    ])

    // step into the doorway
    cutscene_actor_move(get_leader(), new actor_movement(280, 62, 20,,, DIR.UP))

    // fall
    cutscene_audio_play(snd_dtrans_lw)
    cutscene_func(fader_fade, [0, 1, 30])
    cutscene_func(music_fade, [0, 0, 30])
    cutscene_sleep(50)
    cutscene_func(room_goto, room_dark_arrival)

    cutscene_play()
}
