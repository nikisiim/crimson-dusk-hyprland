#!/bin/bash
# Run by hand after changing charger-watch.sh: bash charger-watch-test.sh
dir=$(mktemp -d); trap 'kill $pid; rm -r "$dir"' EXIT
echo 1 > "$dir/online"
bash "$(dirname "$0")/charger-watch.sh" "$dir/online" > "$dir/out" & pid=$!
sleep 0.5; rm "$dir/online"                                   # one failed read must not stop it
for v in 0 0 1; do sleep 0.5; echo $v > "$dir/new"; mv "$dir/new" "$dir/online"; done; sleep 0.5
got=$(tr -d '\n' < "$dir/out")
[ "$got" = 101 ] && echo OK || { echo "FAILED: expected 101, got $got"; exit 1; }
