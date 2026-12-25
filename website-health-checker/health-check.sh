#!/usr/bin/bash

set -u

file="${1:-}"

if [ -z "$file" ] || [ ! -f "$file" ]
then
    echo "Usage: $0 <sites.txt>" >&2
    exit 1
fi

total=0
up=0
down=0
log_file="error.log"

while IFS= read -r line; do

url="${line#"${line%%[![:space:]]*}"}"
url="${url%"${url##*[![:space:]]}"}"

[ -z "$url" ] && continue
case "$url" in
   \#*) continue ;;

esac

total=$((total + 1))

if curl-sf --max-time 5 "$url" >/dev/null 2>&1; then
   echo "UP $url"
   up=$((up + 1))
else
   ts="$(date '+%Y-%m-%d %H %M %S')"
   echo "DOWN $url"
   echo "[$ts] DOWN: $url" >> "$log_file"
   down=$((down + 1))
fi

done < "$file"

echo "___"
echo "Total: $total | UP: $up | DOWN: $down"

if [ "$down" -gt 0 ]; then
  exit 2
fi
exit 0 
