//rom = buffer_load("ROMv6.rom");
rom = buffer_load($"{game_save_id}ROMv4.rom");
if (rom < 0 || buffer_get_size(rom) != $20000) show_error("Bad or missing rom", true);
giga_init(buffer_get_address(rom));
buffer_delete(rom);

pixels = buffer_create(160 * 480 * 4, buffer_fixed, 1);
audio = buffer_create(2048, buffer_fixed, 1);
screen = -1;

queue = audio_create_play_queue(buffer_s16, 31250, audio_mono);
voice = -1;
pending = [];    // buffers waiting to finish playing