event_inherited();
if is_undefined(heading)
    heading = direction;
age++;
direction = heading + dsin(age * 8) * 7;
image_xscale = (heading == 180 ? -1 : 1);
