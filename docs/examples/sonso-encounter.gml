function rpg_enc_set_sonso() : enc_set() constructor {
    debug_name = "sonso"

    enemies = [ new rpg_enemy_sonso() ]     // note the `new`

    flavor = function() {
        if o_enc.turn_count == 0
            return "* A cat is blocking the sanctuary altar."

        switch o_enc.encounter_data.enemies[0].mood {
            case "annoyed": return "* The sanctuary air is tense. And furry."
            case "curious": return "* Sonso approaches from the altar steps."
            default:        return "* The altar smells faintly of catnip."
        }
    }

    enemies_pos = [ [0, 0, true] ]          // [x, y, relative to default spot]
    bgm = mus_battle
}
