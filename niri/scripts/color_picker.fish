#!/usr/bin/fish
wl-copy (string split -r -m 1 " " (niri msg pick-color) | tail -n 1)
