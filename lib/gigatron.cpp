#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#define API extern "C" __declspec(dllexport)
#else
#define API extern "C"
#endif

static uint16_t rom[65536];
static uint8_t ram[32768];
static uint32_t pc;
static uint8_t ac, rx, ry, out, xout, op, dat;
static int vx, vy;
static double dc;

// src: the 131072 bytes of a .rom file
API double giga_init(const char* src) {
    const uint8_t* p = (const uint8_t*)src;
    for (int i = 0; i < 65536; i++) rom[i] = (uint16_t)(p[i*2] << 8 | p[i*2+1]);
    for (int i = 0; i < 32768; i++) ram[i] = (uint8_t)rand();
    pc = 0; ac = rx = ry = out = xout = 0;
    op = 0x02; dat = 0; vx = vy = 0; dc = 0;
    return 1;
}

// Runs to the next VSYNC. pixels: 160*480*4 bytes. audio: 2048 bytes (s16 mono).
// Returns the number of audio samples written.
API double giga_frame(double buttons, char* pixels, char* audio) {
    uint32_t* pix = (uint32_t*)pixels;
    int16_t* snd = (int16_t*)audio;
    uint8_t in = (uint8_t)buttons;
    int samples = 0;
    for (int cycles = 0; cycles < 200000; cycles++) {
        uint8_t o = op, d = dat;
        uint32_t page = pc & 0xFF00;
        op = rom[pc] >> 8; dat = rom[pc] & 0xFF;
        pc = (pc + 1) & 0xFFFF;

        int ins = o >> 5, mode = (o >> 2) & 7, bus = o & 3;
        bool store = ins == 6, jump = ins == 7, incx = false;
        uint32_t addr = d;
        if (!jump) switch (mode) {
            case 1: addr = rx; break;
            case 2: addr = ry << 8 | d; break;
            case 3: addr = ry << 8 | rx; break;
            case 7: addr = ry << 8 | rx; incx = true; break;
        }
        addr &= 0x7FFF;

        uint8_t b = d;
        if (bus == 1) { if (!store) b = ram[addr]; }
        else if (bus == 2) b = ac;
        else if (bus == 3) b = in;
        if (store) ram[addr] = b;

        uint8_t nout = out;
        if (jump) {
            if (mode == 0) pc = ry << 8 | b;
            else if (mode & (ac == 0 ? 4 : (ac & 0x80) ? 2 : 1)) pc = page | b;
        } else {
            uint8_t r;
            switch (ins) {
                case 0: r = b; break;
                case 1: r = ac & b; break;
                case 2: r = ac | b; break;
                case 3: r = ac ^ b; break;
                case 4: r = ac + b; break;
                case 5: r = ac - b; break;
                default: r = ac; break;
            }
            switch (mode) {
                case 4: rx = r; break;
                case 5: ry = r; break;
                case 6: case 7: if (!store) nout = r; break;
                default: if (!store) ac = r; break;
            }
            if (incx) rx++;
        }

        int px = vx++ - 12;
        if (px >= 0 && px < 160 && vy >= 0 && vy < 480) {
            uint32_t c = nout & 63;
            pix[vy*160 + px] = 0xFF000000u | ((c>>4)&3)*85u << 16 | ((c>>2)&3)*85u << 8 | (c&3)*85u;
        }

        uint8_t rising = nout & ~out, falling = out & ~nout;
        out = nout;
        if (rising & 0x40) {            // HSYNC: latch XOUT, one audio sample
            xout = ac; vx = 0; vy++;
            double s = (xout >> 4) * 2000.0;
            dc += (s - dc) * 0.005;     // remove DC offset
            double v = s - dc;
            if (v > 32767) v = 32767;
            if (v < -32768) v = -32768;
            if (samples < 1024) snd[samples++] = (int16_t)v;
        }
        if (falling & 0x80) { vy = -36; break; }
    }
    return samples;
}

// The four LEDs are the low 4 bits of XOUT (bit 0 = leftmost)
API double giga_leds() { return xout & 15; }
