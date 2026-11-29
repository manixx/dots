#!/bin/sh

while kill -0 "$1" 2>/dev/null; do
	battery=$("$HOME/.config/dwl/battery.sh")
	datetime=$(date '+%a %d.%m.%Y (%b) %H:%M')

	status=""
	separator=" ^fg(88909f)| "

	for block in "$battery" "$datetime"; do
		[ -z "$block" ] && continue

		[ -n "$status" ] && status="${status}${separator}"

		status="${status}^fg(c5cdd9)${block}"
	done

	dwlb -status all "$status"

	sleep 10
done
