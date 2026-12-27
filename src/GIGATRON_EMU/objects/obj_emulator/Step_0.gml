var in = $FF
    & ~(keyboard_check(ord("X"))  << 7)
    & ~(keyboard_check(ord("Z"))  << 6)
    & ~(keyboard_check(vk_shift)  << 5)
    & ~(keyboard_check(vk_enter)  << 4)
    & ~(keyboard_check(vk_up)     << 3)
    & ~(keyboard_check(vk_down)   << 2)
    & ~(keyboard_check(vk_left)   << 1)
    & ~(keyboard_check(vk_right));

var n = giga_frame(in, buffer_get_address(pixels), buffer_get_address(audio));

// Drop a frame of sound if too much is queued, to limit lag
if (n > 0 && array_length(pending) < 6) 
{
    buffer_set_used_size(audio, n * 2);
    var chunk = buffer_create(n * 2, buffer_fixed, 1);
    buffer_copy(audio, 0, n * 2, chunk, 0);
    buffer_set_used_size(chunk, n * 2);
    audio_queue_sound(queue, chunk, 0, n * 2);
    array_push(pending, chunk);
}

// Start, or restart after running dry, once a few frames are ready
if (!audio_is_playing(voice) && array_length(pending) >= 3) 
{
    voice = audio_play_sound(queue, 1, false);
}

var leds = giga_leds();
var caption = "";
for (var i = 0; i < 4; i++) {
    caption += ((leds >> i) & 1) ? "◼" : "◻";
}

window_set_caption(caption + " Gigatron emulator")