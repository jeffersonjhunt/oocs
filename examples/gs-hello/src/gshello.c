/* gshello.c: the smallest OOGS program. It starts GS, takes the screen at 640 x 480, sets five colours, loads a
 * picture from a file on the card straight to the video card (gst_fload_path, by DMA), draws a rectangle, its
 * outline, the picture and a line of text into the back buffer with one draw list, and flips to show it; then it
 * waits for a key and gives everything back.
 *
 * GS (One Off Graphics & Sound) is the OO-2's library for games: <gs.h> and oogs.lib, in the SDK. Its reference is
 * oogs's docs/reference.md (the display, surfaces, input), docs/drawing.md (draw lists, sprites, tiles, text),
 * docs/transfers.md (DMA, from memory and from files) and docs/sound.md (effects, music and streams).
 *
 * MIT licence: see LICENSE beside this folder. */
#include <stdio.h>
#include <gs.h>

/* The palette's first entries, as $0RGB: the background (0), the rectangle (1), the outline and the text (2), one
 * unused (3), and the picture's top half (4; its bottom half is 2's white) */
static const uint16_t colours[5] = { 0x0024, 0x0FC2, 0x0FFF, 0x0000, 0x0C2F };

/* The picture: BADGE.I8, a file of BADGE_W x BADGE_H bytes, one a pixel, row by row, top first (a surface's own
 * layout, so one load reads it whole). The Makefile makes it and puts it on the card in SYSTEM:/GSHELLO. */
#define BADGE      "SYSTEM:/GSHELLO/BADGE.I8"
#define BADGE_W    64
#define BADGE_H    64
static const struct gs_rect badge_all = { 0, 0, BADGE_W, BADGE_H };

/* A line on the console, and the same line to COM1 for the test (test/gshello.test), as the starter's say() does:
 * an ESC _ string, which the screen never shows, reaches COM1 from a program on the screen. */
static void say(const char *line)
{
    printf("%s\n\033_%s\r\n\033\\", line, line);
    fflush(stdout);
}

int main(void)
{
    struct gsi_event ev;
    gss_surface *badge;
    uint32_t n;
    char line[40];
    unsigned e;

    e = gs_init(GS_VERSION, 0);
    if (!e) e = gsd_mode(640, 480);                     /* the display, in the card's 640 x 480 mode */
    if (!e) e = gsd_palette(0, 5, colours);
    if (!e) e = gsd_buffers(2, 0, 0, GS_I8);            /* front and back, the screen's size, a byte a pixel */
    if (!e) e = gss_alloc(BADGE_W, BADGE_H, GS_I8, 0, &badge);   /* a surface in the card's memory */
    if (!e) e = gst_fload_path(badge, BADGE, 0, 0, 0, &n);       /* the whole file into it, by DMA */
    if (!e) {
        gsl_begin(0);                                   /* GS's own draw list, into the back buffer */
        gsl_clear(0);
        gsl_fill(200, 160, 240, 120, 1);
        gsl_rect(196, 156, 248, 128, 2);
        gsl_copy(badge, &badge_all, 288, 176);          /* the picture, inside the rectangle */
        gsl_text(284, 300, 0, 2, 0, GSL_TRANSP, "Hello, GS");
        e = gsl_submit(GSL_WAIT);                       /* the list's first error, or 0 once the card drew it */
    }
    if (!e) e = gsd_flip();                             /* the back buffer shown at the next vertical blank */
    if (!e) e = gsi_open(GSI_KEYS);                     /* the USB keyboard's keys, as events */
    if (e) {
        gs_shutdown();
        sprintf(line, "gshello: error $%04X", e);
        say(line);
        return 1;
    }
    say("gshello: drawn");
    for (;;) {                                          /* until a key is pressed */
        gsi_wait(1000);
        while (gsi_event(&ev))
            if (ev.kind == GSI_EV_KEY && !(ev.flags & GSI_EF_UP))
                goto done;
    }
done:
    gs_shutdown();                                      /* the keyboard, the display and the buffers given back */
    say("gshello: ended");
    return 0;
}
