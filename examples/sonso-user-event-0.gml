event_inherited()
__support_init_default()

// this turn's pattern IS the cat's mood
pattern = enemy_struct.mood

if !am_support {
    switch pattern {
        case "annoyed":
            timer_end = 150            // 5s — longest and densest
            shorten_by_tension = false // keep the scheduled pounce reliable
            break
        case "curious": timer_end = 90  break   // 3s — almost affectionate
        default:        timer_end = 120 break   // 4s
    }
}
