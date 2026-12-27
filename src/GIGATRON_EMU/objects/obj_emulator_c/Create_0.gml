//rom = buffer_load("ROMv6.rom");
rom = buffer_load($"{game_save_id}ROMv4.rom");
if (rom < 0 || buffer_get_size(rom) < $20000) {
    show_error("ROMv6.rom is missing or too small", true);
}

ram = buffer_create($8000, buffer_fixed, 1);
for (var i = 0; i < $8000; i++) buffer_poke(ram, i, buffer_u8, irandom(255));

pc = 0;
ac = 0;
rx = 0;           // Gigatron X (x and y are taken by GameMaker)
ry = 0;
out_reg = 0;
xout = 0;         // LEDs and sound, for later
in_reg = $FF;     // no buttons pressed
next_op = $02;    // NOP
next_d = 0;

vga_x = 0;
vga_y = 0;
pixels = buffer_create(160 * 480 * 4, buffer_fixed, 4);
screen = -1;

palette = array_create(64);
for (var i = 0; i < 64; i++) {
    palette[i] = $FF000000
               | (((i >> 4) & 3) * 85) << 16   // blue
               | (((i >> 2) & 3) * 85) << 8    // green
               | ((i & 3) * 85);               // red
}