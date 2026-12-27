var leds = giga_leds();
for (var i = 0; i < 4; i++) {
    var on = (leds >> i) & 1;
    draw_set_color(on ? c_red : make_color_rgb(60, 0, 0));
    draw_circle(280 + i * 26, 496, 7, false);
}
draw_set_color(c_white);