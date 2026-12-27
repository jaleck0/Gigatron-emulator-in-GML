audio_stop_sound(voice);
audio_free_play_queue(queue);
for (var i = 0; i < array_length(pending); i++) buffer_delete(pending[i]);
buffer_delete(pixels);
buffer_delete(audio);
if (surface_exists(screen)) surface_free(screen);