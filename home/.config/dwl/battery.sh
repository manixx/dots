#!/bin/sh

battery_dir="/sys/class/power_supply/BAT0"
alarm_level=10
warn_file="$HOME/.no-bat-warn"

capacity=$(cat "$battery_dir/capacity")
power_now=$(cat "$battery_dir/power_now")
energy_now=$(cat "$battery_dir/energy_now")
status=$(cat "$battery_dir/status")

# Colors
if [ "$capacity" -lt 15 ]; then
	color="^fg(e06c75)"
elif [ "$capacity" -lt 35 ]; then
	color="^fg(e5c07b)"
elif [ "$capacity" -lt 60 ]; then
	color="^fg(c5cdd9)"
else
	color="^fg()"
fi

# Reset notification state
if [ "$status" != "Discharging" ] ||
	[ "$capacity" -ge "$alarm_level" ]; then
rm -f "$warn_file"
fi

if [ "$status" = "Unknown" ] || [ "$status" = "Full" ]; then
	echo "^fg(98c379)Battery full^fg()"
	exit 0
fi

# Remaining battery time
remaining_minutes=""
until_empty=""

if [ "$status" = "Discharging" ] && [ "$power_now" -gt 0 ]; then
	remaining_minutes=$(awk -v p="$power_now" -v e="$energy_now" \
		'BEGIN { printf "%d", e / p * 60 }')

	until_empty=$(date -d "+${remaining_minutes} minutes" "+%H:%M")
fi

# Low battery notification
if [ "$status" = "Discharging" ] &&
	[ "$capacity" -lt "$alarm_level" ] &&
	[ ! -f "$warn_file" ]; then

notify-send -u critical \
	"Low battery: ${capacity}%" \
	"Remaining time: ${remaining_minutes:-unknown} minutes" \
	&& touch "$warn_file"
fi

# Format output
if [ -n "$remaining_minutes" ]; then
	output=$(awk \
		-v c="$capacity" \
		-v p="$power_now" \
		-v m="$remaining_minutes" \
		-v t="$until_empty" \
		'BEGIN {
			printf "%d%% (%.2fW) %.2fh (🫠 %s)", c, p / 1000000, m / 60, t
		}')
else
	output=$(awk -v c="$capacity" -v p="$power_now" \
		'BEGIN { printf "%d%% (%.2fW)", c, p / 1000000 }')
fi

printf '%s%s^fg()\n' "$color" "$output"
