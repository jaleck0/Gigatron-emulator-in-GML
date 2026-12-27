// Buttons are active low
in_reg = $FF
    & ~(keyboard_check(ord("X"))  << 7)   // A
    & ~(keyboard_check(ord("Z"))  << 6)   // B
    & ~(keyboard_check(vk_shift)  << 5)   // Select
    & ~(keyboard_check(vk_enter)  << 4)   // Start
    & ~(keyboard_check(vk_up)     << 3)
    & ~(keyboard_check(vk_down)   << 2)
    & ~(keyboard_check(vk_left)   << 1)
    & ~(keyboard_check(vk_right));

// Copy state into locals for speed
var _rom = rom, _ram = ram, _pix = pixels, _pal = palette;
var _pc = pc, _ac = ac, _x = rx, _y = ry, _out = out_reg, _in = in_reg;
var _op = next_op, _d = next_d, _vx = vga_x, _vy = vga_y;

// Run until the next VSYNC, with a safety limit
var cycles = 200000;
while (cycles-- > 0) {
    var op = _op, d = _d;
    var page = _pc & $FF00;
    _op = buffer_peek(_rom, _pc << 1, buffer_u8);
    _d  = buffer_peek(_rom, (_pc << 1) + 1, buffer_u8);
    _pc = (_pc + 1) & $FFFF;

    var ins = op >> 5;
    var mode = (op >> 2) & 7;
    var bus = op & 3;
    var store = (ins == 6);
    var jump = (ins == 7);

    var addr = d, inc_x = false;
    if (!jump) {
        switch (mode) {
            case 1: addr = _x; break;
            case 2: addr = (_y << 8) | d; break;
            case 3: addr = (_y << 8) | _x; break;
            case 7: addr = (_y << 8) | _x; inc_x = true; break;
        }
    }
    addr &= $7FFF;

    var b = d;
    switch (bus) {
        case 1: if (!store) b = buffer_peek(_ram, addr, buffer_u8); break;
        case 2: b = _ac; break;
        case 3: b = _in; break;
    }
    if (store) buffer_poke(_ram, addr, buffer_u8, b);

    var new_out = _out;

    if (jump) {
        if (mode == 0) {
            _pc = (_y << 8) | b;              // far jump
        } else {
            var flag = (_ac == 0) ? 4 : ((_ac & $80) ? 2 : 1);
            if (mode & flag) _pc = page | b;  // conditional branch
        }
    } else {
        var res;
        switch (ins) {
            case 0: res = b; break;
            case 1: res = _ac & b; break;
            case 2: res = _ac | b; break;
            case 3: res = _ac ^ b; break;
            case 4: res = (_ac + b) & $FF; break;
            case 5: res = (_ac - b) & $FF; break;
            default: res = _ac; break;        // store
        }
        switch (mode) {
            case 4: _x = res; break;
            case 5: _y = res; break;
            case 6: case 7: if (!store) new_out = res; break;
            default: if (!store) _ac = res; break;
        }
        if (inc_x) _x = (_x + 1) & $FF;
    }

    // Video: one pixel per cycle
    var px = _vx - 12;                        // skip back porch
    if (px >= 0 && px < 160 && _vy >= 0 && _vy < 480) {
        buffer_poke(_pix, (_vy * 160 + px) << 2, buffer_u32, _pal[new_out & 63]);
    }
    _vx++;

    var rising = new_out & ~_out;
    var falling = _out & ~new_out;
    _out = new_out;

    if (rising & $40) {                       // HSYNC
        xout = _ac;
        _vx = 0;
        _vy++;
    }
    if (falling & $80) {                      // VSYNC
        _vy = -36;
        break;
    }
}

pc = _pc; ac = _ac; rx = _x; ry = _y; out_reg = _out;
next_op = _op; next_d = _d; vga_x = _vx; vga_y = _vy;