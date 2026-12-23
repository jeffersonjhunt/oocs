/* gshello.c: the smallest OOGS program. It starts GS, takes the screen at 640 x 480, sets four colours, draws a
 * rectangle, its outline and a line of text into the back buffer with one draw list, and flips to show it; then it
 * waits for a key and gives everything back.
 *
 * GS (One Off Graphics & Sound) is the OO-2's library for games: <gs.h> and oogs.lib, in the SDK. Its reference is
 * oogs's docs/reference.md (the display, surfaces, input) and docs/drawing.md (draw lists, sprites, tiles, text).
 *
 * MIT licence: see LICENSE beside this folder. */
#include <stdio.h>
#include <gs.h>

/* The palette's first entries, as $0RGB: the background, the rectangle, the outline and the text */
static const uint16_t colours[3] = { 0x0024, 0x0FC2, 0x0FFF };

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
    char line[40];
    unsigned e;

    e = gs_init(GS_VERSION, 0);
    if (!e) e = gsd_mode(640, 480);                     /* the display, in the card's 640 x 480 mode */
    if (!e) e = gsd_palette(0, 3, colours);
    if (!e) e = gsd_buffers(2, 0, 0, GS_I8);            /* front and back, the screen's size, a byte a pixel */
    if (!e) {
        gsl_begin(0);                                   /* GS's own draw list, into the back buffer */
        gsl_clear(0);
        gsl_fill(200, 160, 240, 120, 1);
        gsl_rect(196, 156, 248, 128, 2);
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
