#!/bin/bash

if [ $# -ne 2 ]; then
	echo "update.sh input output; wrong number of params"
	exit 1
fi

input=$1
output=$2
modified="${output%.csv}_mod.csv"

if [ ! -f "$input" ]; then
	echo "input file '$input' not found"
	exit 1
fi
if [ ! -f "$output" ]; then
	echo "output file '$output' not found"
	exit 1
fi

# input  (previous *_mod.csv): surname;name;location;department;section;role;component;room
# output (Personio download):  surname;name;location;department;section;role;room(optional)
#
# The result contains only the members listed in "$output". The room is taken
# from "$output" when present; otherwise it falls back to the room stored in
# "$input". The component is carried over from "$input".
awk -F';' -v OFS=';' '
	{ sub(/\r$/, "") }                # tolerate CRLF line endings
	NR == FNR {
		key = $1 ";" $2
		comp[key] = $7
		room[key] = $8
		next
	}
	NF {
		key = $1 ";" $2
		if (NF >= 8) {            # already in _mod format
			component = $7
			r = $8
		} else {
			component = ""
			r = $7
		}
		if (component == "" && key in comp) component = comp[key]
		if (r == "" && key in room) r = room[key]
		print $1, $2, $3, $4, $5, $6, component, r
	}
' "$input" "$output" > "$modified"