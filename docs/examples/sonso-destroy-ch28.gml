event_inherited()
instance_destroy(o_enc_bullet)

for (var i = 0; i < array_length(_stones); i ++)
    if instance_exists(_stones[i])
        instance_destroy(_stones[i])
