buffer_delete(rom);
buffer_delete(ram);
buffer_delete(pixels);
if (surface_exists(screen)) surface_free(screen);