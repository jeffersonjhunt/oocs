/* starter.c: a first OO-2 program in C. A ball on the screen that the arrow keys move, a beep for any other key,
 * and Esc to quit, with the console's screen given back at the end.
 *
 * It takes the display (VID_OPEN), the keyboard's events (IN_OPEN) and the sound card (SND_OPEN), and gives each back
 * before it ends; OODOS would give them back anyway, however the program ended. Keys come two ways: the USB keyboard,
 * as input events, and a terminal on COM1, as the console's characters (a terminal's arrows are Esc [ A to D). The
 * second is how the test drives it (test/starter.test).
 *
 * The calls are in OODOS's Programmer's Guide: chapter 7 (input), 8 (video) and 9 (sound), and os.h.
 *
 * MIT licence: see LICENSE beside this folder. */
#include <stdio.h>
#include <os.h>

#define SIZE 16u                    /* the ball: a 16 x 16 sprite at 8 bits a pixel */
#define MAXX (320u - SIZE)          /* sprites are placed on a 320 x 240 grid unless FULL */
#define MAXY (240u - SIZE)
#define STEP 4u                     /* how far a key moves it */
#define ESC_FRAMES 6u               /* a lone Esc from a terminal: no '[' within this many frames */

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

/* Stop with a message if a call failed: OODOS puts the display, keys and sound back as the program ends. */
static void check(const char *what, unsigned e)
{
    if (e) {
        printf("starter: error %u at %s\n", e, what);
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
    unsigned n, i, esc = 0, waited = 0;
    int moved, quit = 0, keys;

    check("vid_open", vid_open());
    check("vid_palset", vid_palset(0, 4, colours));
    d.which = VDW_SPRITES | VDW_SPRIMG | VDW_BORDER;
    d.flags = VDF_SPRITES;
    d.border = 0;
    d.sprimg = make_ball();
    check("vid_display", vid_display(&d));
    place();

    keys = in_open(INK_KEY, INO_TAKE) == 0;    /* no USB card: a terminal's keys still work */
    sound = snd_open() == 0;                    /* no sound card: no beeps, and no error */
    printf("starter: ready%s%s\n", keys ? "" : " (no keyboard)", sound ? "" : " (no sound)");
    fflush(stdout);

    while (!quit) {
        moved = 0;
        /* The USB keyboard: a press (or its repeat) moves the ball, Esc quits, any other key beeps. */
        if (keys && in_read(ev, 8, 0, &n) == 0)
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
        /* A terminal on COM1: Esc [ A-D are the arrows, Esc alone quits, any other character beeps. */
        while (!quit && con_status()) {
            int c = con_getc();

            if (esc == 1) {
                esc = c == '[' || c == 'O' ? 2 : 0;
                if (!esc)
                    quit = 1;
            } else if (esc == 2) {
                esc = 0;
                if (c == 'A') moved |= move(0, -1);
                else if (c == 'B') moved |= move(0, 1);
                else if (c == 'C') moved |= move(1, 0);
                else if (c == 'D') moved |= move(-1, 0);
            } else if (c == 27) {
                esc = 1;
                waited = 0;
            } else
                beep();
        }
        if (esc == 1 && ++waited >= ESC_FRAMES)
            quit = 1;
        if (moved)
            place();
        check("vid_vsync", vid_vsync());    /* one frame: about 60 times a second */
    }

    if (sound)
        snd_close();
    if (keys)
        in_close();
    check("vid_close", vid_close());        /* the console's screen comes back */
    printf("starter: ended at %u,%u after %u beep%s\n", x, y, beeps, beeps == 1 ? "" : "s");
    return 0;
}
