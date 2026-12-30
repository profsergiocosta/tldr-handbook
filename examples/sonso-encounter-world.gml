function rpg_enc_set_sonso() : enc_set() constructor {
    debug_name = "sonso"

    enemies = [ new rpg_enemy_sonso() ]     // note the `new`

    flavor = function() {
        if o_enc.turn_count == 0
            return "* A cat has claimed the mushroom cave."

        switch o_enc.encounter_data.enemies[0].mood {
            case "annoyed": return "* The cave air is tense. And furry."
            case "curious": return "* Sonso approaches from the mushrooms."
            default:        return "* The cave smells faintly of catnip."
        }
    }

    enemies_pos = [ [0, 0, true] ]          // [x, y, relative to default spot]
    bgm = mus_battle
    // World progress: both FIGHT and SPARE resolve this encounter.
    ev_win = function() {
        memory_set("dark_world", "sonso_met", true)
    }
}
