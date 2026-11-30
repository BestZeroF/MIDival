#!/bin/sh
printf '\033c\033]0;%s\a' MIDival
base_path="$(dirname "$(realpath "$0")")"
"$base_path/MIDival.x86_64" "$@"
