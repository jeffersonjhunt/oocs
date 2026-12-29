# GSHELLO's build, card, run and test, by the OO-2 SDK: a program that links OOGS. OO2SDK names the SDK's folder:
#
#   make OO2SDK=/path/to/oo2-sdk-0.10.0-linux-x86_64          (or export OO2SDK once)
#   make            build/GSHELLO.816
#   make card       build/gshello.img: the SDK's OODOS card with GSHELLO on it, and its picture in SYSTEM:/GSHELLO
#   make run        boot that card in the emulator (Ctrl-], then type GSHELLO\r and r; Ctrl-] then q quits)
#   make test       the test, headless: test/gshello.test
#   make clean

OO2SDK ?= $(error set OO2SDK to the SDK's folder, the one holding bin/ and README.txt)

NAME   := GSHELLO
SRC    := src/gshello.c
CFLAGS := -t oodos -O
B      := build

all: $(B)/$(NAME).816

# <gs.h> is in the SDK's include/ and oogs.lib in its lib/, found by name as os.lib is (or give its path,
# $(OO2SDK)/lib/oogs.lib). Name the libraries after the sources.
$(B)/$(NAME).816: $(SRC) | $(B)
	$(OO2SDK)/bin/cl65 $(CFLAGS) -m $(B)/$(NAME).map -Ln $(B)/$(NAME).lbl -o $@ $(SRC) oogs.lib

card: $(B)/gshello.img

$(B)/gshello.img: $(B)/$(NAME).816 $(B)/badge.i8
	$(OO2SDK)/bin/oo2-mkcard --command $(NAME)=$(B)/$(NAME).816 --put GSHELLO/BADGE.I8=$(B)/badge.i8 $@

# The picture GSHELLO loads with gst_fload_path: 64 x 64 pixels, a byte each (I8, palette entries), row by row from
# the top, as a surface keeps them: its top half entry 4, its bottom half entry 2.
$(B)/badge.i8: | $(B)
	python3 -c 'import sys; sys.stdout.buffer.write(bytes([4]) * (64 * 32) + bytes([2]) * (64 * 32))' > $@

run: $(B)/gshello.img
	$(OO2SDK)/bin/oo2-run $(B)/gshello.img

test: $(B)/gshello.img
	$(OO2SDK)/bin/oo2-test --transcript $(B)/test.log $(B)/gshello.img test/gshello.test

$(B):
	mkdir -p $(B)

clean:
	rm -rf $(B)

.PHONY: all card run test clean
