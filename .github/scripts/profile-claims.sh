#!/usr/bin/env bash
# Collects what the claims check shows the model: the profile, and the
# README of every project its table names.
#
# Usage: .github/scripts/profile-claims.sh OUTPUT-FILE
# (needs gh(1), logged in or with GH_TOKEN set)
#
# A README that cannot be fetched is an error, not a gap: a check that
# read six of seven projects must not report the seventh as clean.
set -u
cd "$(dirname "$0")/../.."
out=${1:?usage: profile-claims.sh OUTPUT-FILE}
case $out in /*) ;; *) out=$OLDPWD/$out ;; esac
org=sunlightlinux
MAX_README_BYTES=${MAX_README_BYTES:-32000}

mapfile -t repos < <(grep -oE '^\| \[\*\*[^*]+\*\*\]\(https://github\.com/'$org'/[^)]+\)' profile/README.md |
	sed -E 's/.*\/'$org'\/([^)]+)\)$/\1/')
[ "${#repos[@]}" -gt 0 ] || { echo "profile-claims: no project rows in profile/README.md" >&2; exit 2; }

{
	echo "===== THE PROFILE (profile/README.md) ====="
	cat profile/README.md
	for r in "${repos[@]}"; do
		echo
		echo "===== README OF $r ====="
		body=$(gh api "repos/$org/$r/readme" -H 'Accept: application/vnd.github.raw') ||
			{ echo "profile-claims: could not fetch the README of $r" >&2; exit 1; }
		[ -n "$body" ] || { echo "profile-claims: the README of $r is empty" >&2; exit 1; }
		printf '%s\n' "$body" | head -c "$MAX_README_BYTES"
		if [ "${#body}" -gt "$MAX_README_BYTES" ]; then
			echo
			echo "(the README continues; only its first $MAX_README_BYTES bytes are shown)"
		fi
	done
} > "$out" || exit 1
echo "profile-claims: ${#repos[@]} projects, $(wc -c < "$out") bytes"
