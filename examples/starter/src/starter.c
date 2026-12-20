/* starter.c: a first OO-2 program in C. A ball on the screen that the arrow keys move, a beep for any other key,
 * and Esc to quit, with the console's screen given back at the end.
 *
 * It takes the display (VID_OPEN), the keyboard's events (IN_OPEN) and the sound card (SND_OPEN), and gives each back
 * before it ends; OODOS would give them back anyway, however the program ended. The keys come from the USB keyboard
 * as input events (IN_READ), each with its HID usage: the arrows and Esc by their usage, any other key that makes a
 * character beeps. It says on the console when it is ready and where the ball ended, for you, and says the same to
 * COM1 for its test (test/starter.test): see say().
 *
 * The calls are in OODOS's Programmer's Guide: chapter 7 (input), 8 (video) and 9 (sound), and os.h.
 *
 * MIT licence: see LICENSE beside this folder. */
#include <stdarg.h>
#include <stdio.h>
#include <os.h>

#define SIZE 16u                    /* the ball: a 16 x 16 sprite at 8 bits a pixel */
#define MAXX (320u - SIZE)          /* sprites are placed on a 320 x 240 grid unless FULL */
#define MAXY (240u - SIZE)
#define STEP 4u                     /* how far a key moves it */

/* HID usages of the keys we look at */
#define KEY_ESC   0x29u
#define KEY_RIGHT 0x4Fu
#define KEY_LEFT  0x50u
#define KEY_DOWN  0x51u
#define KEY_UP    0x52u

/* The palette: entry 0 shows wherever nothing else does, and is clear in a sprite */
static const uint16_t colours[4] = { 0x0024, 0x0FC2, 0x0A60, 0x0FFF };

static unsigned x = (320u - SIZE) / 2u, y = (240u - SIZE) / 2u;
static unsigned beeps;
static int sound;

/* A line on the console, and the same line to COM1 for a test to wait for. From OODOS 2.13 COM1 is a terminal of
 * its own and doesn't show what a program on the screen prints; an ESC _ string, which the screen never shows, is
 * sent to COM1 as well (OODOS's Programmer's Guide, chapter 3, CON_WRITE's escape codes). */
static void say(const char *fmt, ...)
{
    char line[80];
    va_list ap;

    va_start(ap, fmt);
    vsnprintf(line, sizeof line, fmt, ap);
    va_end(ap);
    printf("%s\n\033_%s\r\n\033\\", line, line);
    fflush(stdout);
}

/* Stop with a message if a call failed: OODOS puts the display, keys and sound back as the program ends. */
static void check(const char *what, unsigned e)
{
    if (e) {
        say("starter: error %u at %s", e, what);
        os_exit(1);
    }
}

/* The ball's picture, made here: 1 inside, 2 its rim, 3 a highlight, 0 (clear) outside. Written to the image
 * surface through the aperture (chapter 8, "The aperture"). */
static unsigned make_ball(void)
{
    struct vid_surface s;
    unsigned surf, i, j;
    void *ap;

    s.width = SIZE * SIZE;          /* one row of 256 pixels: the sprite's 16 rows one after another */
    s.height = 1;
    s.format = VFMT_I8;
    s.flags = VSF_CLEAR | VSF_MAPPABLE;
    check("vid_alloc", vid_alloc(&s, &surf));
    check("vid_map", vid_map(surf, &ap));
    for (j = 0; j < SIZE; j++)
        for (i = 0; i < SIZE; i++) {
            int dx = (int)(2u * i) - 15, dy = (int)(2u * j) - 15;
            int d = dx * dx + dy * dy;
            uint8_t v = d <= 169 ? 1 : d <= 225 ? 2 : 0;

            if (v && dx >= -9 && dx <= -5 && dy >= -9 && dy <= -5)
                v = 3;
            *(uint8_t *)((unsigned long)ap + j * SIZE + i) = v;
        }
    check("vid_unmap", vid_unmap(surf));
    return surf;
}

static void place(void)
{
    uint16_t spr[4];

    spr[0] = 0x8000u;               /* the image at offset 0 of the image surface, 8 bits a pixel */
    spr[1] = x;
    spr[2] = y;
    spr[3] = 0x500Cu;               /* in front of the layers; 16 wide, 16 high */
    check("vid_sprites", vid_sprites(0, 1, spr));
}

static void beep(void)
{
    static const uint8_t args[5] = { 0x70, 0x03, 80, 0, 0 };   /* 880 Hz, 80 ms, the card's own volume */

    if (sound && snd_cmd(SOP_BEEP, args, sizeof args, 0, 0) == 0)
        beeps++;
}

/* A move by one key; 1 if the ball moved. */
static int move(int dx, int dy)
{
    unsigned nx = x, ny = y;

    if (dx < 0)
        nx = x > STEP ? x - STEP : 0;
    if (dx > 0)
        nx = x + STEP < MAXX ? x + STEP : MAXX;
    if (dy < 0)
        ny = y > STEP ? y - STEP : 0;
    if (dy > 0)
        ny = y + STEP < MAXY ? y + STEP : MAXY;
    if (nx == x && ny == y)
        return 0;
    x = nx;
    y = ny;
    return 1;
}

int main(void)
{
    struct vid_display d;
    struct in_event ev[8];
    unsigned n, i;
    int moved, quit = 0;

    check("vid_open", vid_open());
    check("vid_palset", vid_palset(0, 4, colours));
    d.which = VDW_SPRITES | VDW_SPRIMG | VDW_BORDER;
    d.flags = VDF_SPRITES;
    d.border = 0;
    d.sprimg = make_ball();
    check("vid_display", vid_display(&d));
    place();

    /* The keyboard's events, its characters kept from the console while we run (INO_TAKE). */
    check("in_open", in_open(INK_KEY, INO_TAKE));
    sound = snd_open() == 0;                    /* no sound card: no beeps, and no error */
    say("starter: ready%s", sound ? "" : " (no sound)");

    while (!quit) {
        moved = 0;
        /* The USB keyboard: a press (or its repeat) moves the ball, Esc quits, any other key beeps. */
        check("in_read", in_read(ev, 8, 0, &n));    /* what is waiting, without waiting */
        for (i = 0; i < n; i++) {
            if (ev[i].kind != IEK_KEY || (ev[i].flags & IEF_UP))
                continue;
            switch (ev[i].code) {
            case KEY_UP:    moved |= move(0, -1); break;
            case KEY_DOWN:  moved |= move(0, 1); break;
            case KEY_LEFT:  moved |= move(-1, 0); break;
            case KEY_RIGHT: moved |= move(1, 0); break;
            case KEY_ESC:   quit = 1; break;
            default:        if (ev[i].flags & IEF_CHAR) beep(); break;
            }
        }
        if (moved)
            place();
        check("vid_vsync", vid_vsync());    /* one frame: about 60 times a second */
    }

    if (sound)
        snd_close();
    in_close();
    check("vid_close", vid_close());        /* the console's screen comes back */
    say("starter: ended at %u,%u after %u beep%s", x, y, beeps, beeps == 1 ? "" : "s");
    return 0;
}
