# The starter's build, card, run and test, by the OO-2 SDK. OO2SDK names the SDK's folder (where its bin/ is):
#
#   make OO2SDK=/path/to/oo2-sdk-0.13.0-linux-x86_64          (or export OO2SDK once)
#   make            build/STARTER.816, its map and its labels
#   make card       build/starter.img: the SDK's OODOS card with STARTER on it
#   make run        boot that card in the emulator: Ctrl-], then type STARTER\r and r (README.md; Ctrl-] then q quits)
#   make test       the test, headless: test/starter.test
#   make clean

OO2SDK ?= $(error set OO2SDK to the SDK's folder, the one holding bin/ and README.txt)

NAME   := STARTER
SRC    := src/starter.c
CFLAGS := -t oodos -O
B      := build

all: $(B)/$(NAME).816

# cl65 finds the compiler, assembler and linker beside itself, and os.h, the libraries and oodos.cfg in the SDK's
# include/, lib/ and cfg/. -m writes the map, -Ln the labels (the debugger's --symbols).
$(B)/$(NAME).816: $(SRC) | $(B)
	$(OO2SDK)/bin/cl65 $(CFLAGS) -m $(B)/$(NAME).map -Ln $(B)/$(NAME).lbl -o $@ $(SRC) os.lib

card: $(B)/starter.img

$(B)/starter.img: $(B)/$(NAME).816
	$(OO2SDK)/bin/oo2-mkcard --command $(NAME)=$(B)/$(NAME).816 $@

run: $(B)/starter.img
	$(OO2SDK)/bin/oo2-run $(B)/starter.img

test: $(B)/starter.img
	$(OO2SDK)/bin/oo2-test --transcript $(B)/test.log $(B)/starter.img test/starter.test

$(B):
	mkdir -p $(B)

clean:
	rm -rf $(B)

.PHONY: all card run test clean
