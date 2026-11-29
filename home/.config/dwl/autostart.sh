#!/bin/sh

export XDG_CURRENT_DESKTOP=dwl
export XDG_SESSION_TYPE=wayland
export XDPW_PERSIST_MODE=transient

turnstile-update-runit-env \
	DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE

dbus-update-activation-environment --all

wlr-randr --output eDP-1 --mode 2880x1800@120Hz
swaybg -i "$HOME/.local/bg/castle.jpeg" -m fill </dev/null &
wlsunset -l 48.2 -L 16.4 -t 3500 -T 6500 </dev/null &

"$HOME/.config/dwl/status.sh" "$$" </dev/null &
exec dwlb \
	-no-ipc \
	-scale 2 \
	-font "Bitstream Vera Sans:style=Bold:size=8" \
	-vertical-padding 2 \
	-active-fg-color c5cdd9 \
	-active-bg-color 414550 \
	-inactive-fg-color 88909f \
	-inactive-bg-color 2c2e34 \
	-occupied-fg-color c5cdd9 \
	-occupied-bg-color 2c2e34 \
	-urgent-fg-color 2c2e34 \
	-urgent-bg-color ec7279 \
	-middle-bg-color 2c2e34 \
	-middle-bg-color-selected 2c2e34 \
	-no-active-color-title \
	-status-commands
