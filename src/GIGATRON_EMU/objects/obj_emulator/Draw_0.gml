if (!surface_exists(screen)) screen = surface_create(160, 480);
buffer_set_surface(pixels, screen, 0);
gpu_set_texfilter(false);

draw_surface_ext(screen, 0, 0, 4, 1, 0, c_white, 1);