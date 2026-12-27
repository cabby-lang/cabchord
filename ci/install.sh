#!/bin/sh
# What CabChord's tests need, on Arch: Cabby's build (with SDL 3 for gui),
# a font, and Python (which checks a PDF's table of places).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 ttf-dejavu procps-ng python
