if !memory_get("dark_world", "lumo_met") ||
   memory_get("dark_world", "sonso_met") {
    instance_destroy()
    exit
}
