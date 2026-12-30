function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
    obj  = o_actor_sonso      // our custom actor with spr_sonso_idle assigned

    // stats
    hp      = 400
    max_hp  = 400             // mind the underscore: maxhp does NOT exist
    attack  = 4
    defense = 1
    carrying_money = 12
    recruit = new enemy_recruit_sonso()

    // original sprites imported in Chapter 26
    s_idle  = spr_sonso_idle
    s_hurt  = spr_sonso_hurt
    s_spare = spr_sonso_spare

    // --- Sonso's own state (our fields, not the engine's) ---
    mood  = "calm"      // "calm" | "annoyed" | "curious"
    calls = 0           // how many times the player insisted on calling

    // Change both the battle data and the actor's visible pose.
    set_mood = method(self, function(value) {
        mood = value
        switch mood {
            case "annoyed": s_idle = spr_sonso_annoyed; break
            case "curious": s_idle = spr_sonso_curious; break
            default:        s_idle = spr_sonso_idle; break
        }
        if actor_id != -1 && instance_exists(actor_id) {
            actor_id.sprite_index = s_idle
            actor_id.image_index = 0
            actor_id.image_speed = 1
        }
    })

    dialogue = method(self, function() {
        switch mood {
            case "annoyed":
                return "* Sonso hisses. His ears are flat."

            case "curious":
                return "* Sonso tries not to look interested."

            default:
                if o_enc.turn_count == 0
                    return "* A cat stares at you. He is not impressed."

                return choose(
                    "* Sonso licks a paw.",
                    "* Sonso yawns.",
                    "* Sonso does nothing. On purpose."
                )
        }
    })

    acts = [
        {
            name: "Check",
            desc: "Useless analysis",
            party: [],
            exec: function(slot, user) {
                encounter_scene_dialogue(
                    "* SONSO - ATK 4 DEF 1{br}{resetx}"
                  + "* Stray cat. Decides for himself who he likes.{br}{resetx}"
                  + "* Hates being called."
                )
            }
        },
        {
            name: "Call",
            desc: "Here, kitty kitty",
            party: [],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.calls ++
                me.set_mood("annoyed")

                audio_play(snd_ui_cant_select)

                if me.calls == 1
                    encounter_scene_dialogue("* " + party_getname(user) + " called Sonso.{br}{resetx}* His ears went flat.")
                else
                    encounter_scene_dialogue("* " + party_getname(user) + " called again.{br}{resetx}* Now he is OFFENDED.")
            }
        },
        {
            name: "Ignore",
            desc: "Stare intently at literally anything else",
            party: [],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.set_mood("curious")

                enc_enemy_add_spare(slot, 50)   // half the MERCY bar

                encounter_scene_dialogue("* " + party_getname(user) + " stared at nothing.{br}{resetx}* Sonso perked up.")
            }
        }
    ]

    ev_hurt = method(self, function() {      // ←— HERE, inside the constructor
        if hp <= max_hp * 0.4 {
            if mood != "annoyed"
                set_mood("annoyed")
            enc_enemy_set_tired(slot, true)
        }
    })

    turn_object = o_turn_sonso
}
