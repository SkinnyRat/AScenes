#!/bin/sh
# usage: run.sh LABEL CMD...   Runs CMD, prints only concise errors. Exit 1 on failure.
label=$1; shift
out=$(mktemp)
"$@" >"$out" 2>&1
rc=$?
# Keep ERROR / Parse Error lines plus their "at:" lines; drop harmless exit-time leak noise.
errs=$(awk '
	/^(SCRIPT ERROR|ERROR)/ { skip = ($0 ~ /leaked at exit|resources still in use|ObjectDB/); if (!skip) print; next }
	/^ +at: / { if (!skip) print }
' "$out" | tr -d '\r' | cut -c1-220 | awk '!seen[$0]++' | head -n 10)
grep -E '^SMOKE|^GEN OK' "$out"
rm -f "$out"
if [ -n "$errs" ] || [ "$rc" -ne 0 ]; then
	echo "FAIL [$label] (exit $rc)"
	[ -n "$errs" ] && echo "$errs"
	exit 1
fi
[ -n "$QUIET" ] || echo "ok   [$label]"
