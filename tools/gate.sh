#!/bin/sh
# gate.sh: the gate tool is now a fleet tool, installed on every machine at ~/.config/sdlc/tools/gate.sh (with its
# README.md beside it), and that is the thing to run. This file stays so that existing commands keep working: it
# hands its arguments to the installed tool, unchanged. Same arguments, same lock, same settings file.
tool=${XDG_CONFIG_HOME:-$HOME/.config}/sdlc/tools/gate.sh
if [ ! -x "$tool" ]; then
    echo "gate.sh: no $tool: it is installed with the skills, by code-monkeys' 007/skills/scripts/install-skills.sh" >&2
    exit 2
fi
exec "$tool" "$@"
