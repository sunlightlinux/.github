#!/usr/bin/env bash
# Checks what can be checked in a repository with no build.
#
# Usage: .github/scripts/check-org.sh [--external]
# (--external needs gh(1), logged in or with GH_TOKEN set)
#
# Without arguments it runs offline: the profile, this repository's
# README and CONTRIBUTING.md name the same projects; relative links
# resolve; a link to a heading of a file in this repository names a
# heading that exists; the issue templates carry what GitHub needs to
# offer them; the profile holds no version number written by hand; and
# there are no typographic quotes.
#
# With --external it also asks GitHub: the profile lists exactly the
# projects of the slmanifests manifest and those in $outside (ci, which
# the manifest does not check out), every github.com/sunlightlinux
# link exists, a link to a heading of another repository's document
# names a heading that exists there, and every release badge points at
# a repository that has a tag to show.
#
# It cannot check that a claim is true. That is still the reader's job.

set -u
# The typographic-quote check below matches code points with grep -P;
# in the C locale grep rejects that pattern (exit 2) and the check
# passed without having looked, as it did on the Jenkins agents.
export LC_ALL=C.UTF-8
cd "$(dirname "$0")/../.."

org=sunlightlinux
self=.github
# On the profile although the manifest does not check them out.
outside=ci
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT

fail=0
err() { printf '%s: %s\n' "$1" "$2"; fail=1; }
# Checks that run inside a pipeline write their complaints to a file,
# because a subshell cannot set $fail.
flush() { if [ -s "$1" ]; then cat "$1"; fail=1; fi; : > "$1"; }

# The anchor GitHub gives a heading: lower case, punctuation dropped,
# spaces to hyphens. Fenced code is skipped.
anchors() {
	awk '/^[[:space:]]*```/{c=!c; next} !c && /^#+ /' "$1" |
		sed -E 's/^#+ +//; s/ +#*$//' | tr '[:upper:]' '[:lower:]' |
		sed -E 's/[^a-z0-9 _-]//g; s/ /-/g'
}
has_anchor() { anchors "$1" | grep -qxF -- "$2"; }

# find, not git ls-files: the check must not depend on how the tree was
# checked out (repo(1) leaves a .git file pointing elsewhere), and a
# command that fails here must not leave an empty list that passes.
# The workflow and this script are left out: they hold link patterns,
# not links.
mapfile -t all < <(find . \( -name '*.md' -o -path './.github/ISSUE_TEMPLATE/*.yml' \) \
	-not -path './.git/*' | sed 's|^\./||' | sort)
[ "${#all[@]}" -gt 0 ] || { echo "check-org: no files found" >&2; exit 2; }
for f in profile/README.md README.md CONTRIBUTING.md SECURITY.md CODE_OF_CONDUCT.md; do
	[ -f "$f" ] || { echo "check-org: $f is missing" >&2; exit 2; }
done

# --- The three lists of projects agree -------------------------------------
# The profile's table is the list; the README's "Part of" line and the
# table of guides in CONTRIBUTING.md repeat it, and a project added to
# one of them only is the mistake this catches.
grep -oE '^\| \[\*\*[^*]+\*\*\]\(https://github\.com/'$org'/[^)]+\)' profile/README.md |
	sed -E 's/^\| \[\*\*([^*]+)\*\*\]\(https:\/\/github\.com\/'$org'\/([^)]+)\)/\1 \2/' > "$tmp/profile.rows"
[ -s "$tmp/profile.rows" ] || { echo "check-org: no project rows found in profile/README.md" >&2; exit 2; }
while read -r text repo; do
	[ "$text" = "$repo" ] || err profile/README.md "project '$text' links to the repository '$repo'"
done < "$tmp/profile.rows"
cut -d' ' -f2 "$tmp/profile.rows" | sort > "$tmp/profile.set"
[ -z "$(uniq -d "$tmp/profile.set")" ] ||
	err profile/README.md "listed twice: $(uniq -d "$tmp/profile.set" | tr '\n' ' ')"

grep -m1 '^<sub>Part of ' README.md | grep -oE '\[[a-z0-9._-]+\]\(https://github\.com/'$org'/[^)]+\)' |
	sed -E 's/^\[([^]]+)\]\(https:\/\/github\.com\/'$org'\/([^)]+)\)/\1 \2/' > "$tmp/readme.rows"
[ -s "$tmp/readme.rows" ] || { echo "check-org: no 'Part of' line found in README.md" >&2; exit 2; }
while read -r text repo; do
	[ "$text" = "$repo" ] || err README.md "'Part of' line: '$text' links to the repository '$repo'"
done < "$tmp/readme.rows"
cut -d' ' -f2 "$tmp/readme.rows" | sort > "$tmp/readme.set"

# A row links to the project's own guide, or says "this guide" when the
# project has none (ci) or is this repository.
awk '/^\| Project \| Its guide \|/{t=1; next} t && !/^\|/{exit} t && !/^\|---/' CONTRIBUTING.md > "$tmp/contrib.table"
[ -s "$tmp/contrib.table" ] || { echo "check-org: no table of guides found in CONTRIBUTING.md" >&2; exit 2; }
grep -oE '^\| [a-z0-9._-]+ \| \[CONTRIBUTING\.md\]\(https://github\.com/'$org'/[^/]+/' "$tmp/contrib.table" |
	sed -E 's/^\| ([^ ]+) \| .*\/'$org'\/([^/]+)\/$/\1 \2/' > "$tmp/contrib.rows"
while read -r text repo; do
	[ "$text" = "$repo" ] || err CONTRIBUTING.md "row '$text' links to the repository '$repo'"
done < "$tmp/contrib.rows"
grep -vE '^\| [a-z0-9._-]+ \| (\[CONTRIBUTING\.md\]\(https://github\.com/'$org'/[^/]+/blob/main/CONTRIBUTING\.md\)|this guide(: [^|]+)?) \|$' "$tmp/contrib.table" > "$tmp/out" &&
	err CONTRIBUTING.md "a row of the table of guides neither links a guide nor says 'this guide': $(tr '\n' ' ' < "$tmp/out")"
sed -E 's/^\| ([a-z0-9._-]+) \|.*/\1/' "$tmp/contrib.table" | sort > "$tmp/contrib.set"

for other in readme:README.md contrib:CONTRIBUTING.md; do
	d=$(diff "$tmp/profile.set" "$tmp/${other%%:*}.set" | grep '^[<>]' | tr '\n' ' ')
	[ -z "$d" ] || err "${other#*:}" "projects differ from profile/README.md (< profile only, > here only): $d"
done

# --- A version written by hand goes stale -----------------------------------
# The profile shows releases as badges read from each repository's tags.
# Licence names (Apache 2.0, GPL-2.0) have two parts and are not caught.
awk '/^[[:space:]]*```/{c=!c; next} !c' profile/README.md | sed -E 's/\]\([^)]*\)//g' |
	grep -nE '(^|[^0-9.])v?[0-9]+\.[0-9]+\.[0-9]+' > "$tmp/out" &&
	err profile/README.md "a version number written by hand (link to where it is maintained): $(tr '\n' ' ' < "$tmp/out")"
: > "$tmp/out"

# --- The issue templates are ones GitHub will offer --------------------------
n=0
for f in .github/ISSUE_TEMPLATE/*.md; do
	[ -e "$f" ] || continue
	n=$((n + 1))
	[ "$(head -1 "$f")" = "---" ] || { err "$f" "does not open with a '---' front matter"; continue; }
	fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")
	for key in name about; do
		echo "$fm" | grep -qE "^$key: *[^ ]" || err "$f" "front matter has no '$key:'"
	done
done
[ "$n" -gt 0 ] || err .github/ISSUE_TEMPLATE "no issue templates"
[ -s .github/pull_request_template.md ] || err .github/pull_request_template.md "missing or empty"
if [ -f .github/ISSUE_TEMPLATE/config.yml ] && command -v python3 >/dev/null &&
	python3 -c 'import yaml' 2>/dev/null; then
	python3 - .github/ISSUE_TEMPLATE/config.yml > "$tmp/out" <<'PY'
import sys, yaml
f = sys.argv[1]
try:
    c = yaml.safe_load(open(f))
except yaml.YAMLError as e:
    print(f"{f}: not valid YAML: {e}"); sys.exit()
if not isinstance(c, dict):
    print(f"{f}: not a mapping"); sys.exit()
for i, l in enumerate(c.get("contact_links") or []):
    for key in ("name", "url", "about"):
        if not (isinstance(l, dict) and l.get(key)):
            print(f"{f}: contact_links[{i}] has no '{key}'")
PY
	flush "$tmp/out"
elif [ -f .github/ISSUE_TEMPLATE/config.yml ]; then
	# Said, not skipped in silence: a check that did not run must not
	# read as one that passed.
	echo "check-org: note: config.yml not parsed (needs python3 with yaml)" >&2
fi

# --- Links and characters ---------------------------------------------------
for f in "${all[@]}"; do
	dir=$(dirname "$f")

	# Typographic quotes slip in from editors and linters; keep ASCII.
	if grep -nP '[\x{2018}\x{2019}\x{201C}\x{201D}]' "$f" >/dev/null; then
		err "$f" "typographic quote on line(s) $(grep -nP '[\x{2018}\x{2019}\x{201C}\x{201D}]' "$f" | cut -d: -f1 | tr '\n' ' ')"
	fi

	# Relative links resolve, and so do their anchors. Fenced code is
	# skipped. A link into this repository on github.com is checked
	# against the checkout too: it is the form the profile has to use
	# (GitHub shows it outside the repository), and what it must match
	# is the tree being changed, not what main holds today.
	{
		awk '/^[[:space:]]*```/{c=!c; next} !c' "$f" |
			grep -oE '\]\([^)]+\)' | sed -E 's/^\]\(//; s/\)$//; s/[[:space:]]+".*"$//'
		grep -oE '^\[[^]]+\]: [^ ]+' "$f" | sed -E 's/^\[[^]]+\]: //'
		grep -oE '^ *url: *[^ ]+' "$f" | sed -E 's/^ *url: *//'
	} | while IFS= read -r l; do
		base=$dir
		case $l in
		"https://github.com/$org/$self/blob/main/"*|"https://github.com/$org/$self/tree/main/"*)
			l=${l#"https://github.com/$org/$self/"}; l=${l#*/main/}; base=. ;;
		http://*|https://*|mailto:*) continue ;;
		esac
		p=${l%%#*}
		case $l in *'#'*) frag=${l#*#} ;; *) frag= ;; esac
		[ -n "$p" ] || p=$(basename "$f")
		[ -e "$base/$p" ] || { echo "$f: broken link '$l'"; continue; }
		[ -z "$frag" ] || [ ! -f "$base/$p" ] || has_anchor "$base/$p" "$frag" ||
			echo "$f: no heading '#$frag' in $p"
	done
done > "$tmp/out"
flush "$tmp/out"

# --- Optional: what only GitHub can answer -----------------------------------
# Asked through the REST API with a token, not by fetching the HTML
# page: github.com throttles anonymous page fetches from Actions runners
# and answers 503 for files that exist (sldocs run 46491046374). The API
# answers 404 or 422 for what is really missing; anything else is
# retried, and if it still fails it is reported as "not checked", not
# as missing.
api_path() {
	local rest=${1#https://github.com/$org/}
	local repo=${rest%%/*} kind ref path
	[ "$repo" = "$rest" ] && { echo "repos/$org/${repo%.git}"; return; }
	rest=${rest#*/}
	kind=${rest%%/*}
	[ "$kind" = tags ] && { echo "repos/$org/$repo/tags"; return; }
	[ "$kind" = "$rest" ] && return 1
	rest=${rest#*/}
	ref=${rest%%/*}; path=${rest#"$ref"}; path=${path#/}
	case $kind in
	commit) echo "repos/$org/$repo/commits/$ref" ;;
	actions)
		[ "$ref" = workflows ] || return 1
		path=${path%%\?*}; path=${path%/badge.svg}
		[ -n "$path" ] || return 1
		echo "repos/$org/$repo/actions/workflows/$path" ;;
	blob|tree)
		if [ -n "$path" ]; then echo "repos/$org/$repo/contents/$path?ref=$ref"
		else echo "repos/$org/$repo/commits/$ref"; fi ;;
	*) return 1 ;;
	esac
}

# ask API-PATH [gh api arguments]: prints the status code, leaves the
# body in $tmp/body.
ask() {
	local a=$1 code= delay; shift
	for delay in 0 5 15 30; do
		sleep "$delay"
		code=$(gh api -i "$a" "$@" 2>/dev/null | tee "$tmp/raw" | awk 'NR==1{print $2}')
		case $code in 200|404|422) break ;; esac
	done
	# Drop the headers; a CR ends each of them.
	awk 'b{print; next} /^\r?$/{b=1}' "$tmp/raw" > "$tmp/body"
	echo "${code:-no answer}"
}

if [ "${1:-}" = --external ]; then
	command -v gh >/dev/null || { echo "check-org: --external needs gh(1)" >&2; exit 2; }
	gh auth status >/dev/null 2>&1 || [ -n "${GH_TOKEN:-}" ] ||
		{ echo "check-org: --external needs gh logged in or GH_TOKEN" >&2; exit 2; }

	# The profile lists the manifest's projects, this repository among
	# them, and besides them only those named in $outside.
	code=$(ask "repos/$org/slmanifests/contents/default.xml" -H 'Accept: application/vnd.github.raw')
	if [ "$code" = 200 ]; then
		grep -oE '<project[^>]* name="[^"]+"' "$tmp/body" | sed -E 's/.* name="([^"]+)"/\1/' |
			cat - <(printf '%s\n' $outside) | sort > "$tmp/manifest.set"
		if [ -s "$tmp/manifest.set" ]; then
			d=$(diff "$tmp/manifest.set" "$tmp/profile.set" | grep '^[<>]' | tr '\n' ' ')
			[ -z "$d" ] || err profile/README.md "projects differ from slmanifests default.xml plus '$outside' (< there only, > profile only): $d"
		else
			err slmanifests "default.xml lists no projects"
		fi
	else
		err slmanifests "default.xml not checked ($code)"
	fi

	# Every link into the organization exists. Links into this
	# repository's main were checked against the checkout above.
	grep -ohE 'https://github\.com/'$org'/[^) >`"]+' "${all[@]}" | sed 's|/$||' | sort -u |
		grep -vE "^https://github\.com/$org/$self/(blob|tree)/main/" |
		while IFS= read -r u; do
			case $u in *'#'*) frag=${u#*#} ;; *) frag= ;; esac
			u=${u%%#*}; u=${u%/}
			a=$(api_path "$u") || { echo "unknown link shape: $u"; continue; }
			code=$(ask "$a")
			case $code in
			200) ;;
			404|422) echo "missing ($code): $u"; continue ;;
			*) echo "not checked ($code): $u"; continue ;;
			esac
			[ -n "$frag" ] || continue
			# The heading a link names: in the repository's README, or
			# in the Markdown file the link points at.
			case $a in
			*/contents/*.md\?ref=*) doc=$a ;;
			repos/$org/*/*) echo "anchor not checked (not a Markdown file): $u#$frag"; continue ;;
			*) doc=$a/readme ;;
			esac
			code=$(ask "$doc" -H 'Accept: application/vnd.github.raw')
			if [ "$code" != 200 ]; then echo "anchor not checked ($code): $u#$frag"
			elif ! has_anchor "$tmp/body" "$frag"; then echo "no heading '#$frag' in $u"
			fi
		done > "$tmp/out"
	flush "$tmp/out"

	# A release badge reads a repository's tags; with none it renders
	# "no tags" on the organization's front page.
	grep -ohE 'img\.shields\.io/github/v/tag/'$org'/[A-Za-z0-9._-]+' "${all[@]}" | sed 's|.*/||' | sort -u |
		while IFS= read -r repo; do
			code=$(ask "repos/$org/$repo/tags?per_page=1")
			case $code in
			200) grep -q '"name"' "$tmp/body" || echo "release badge for $repo, which has no tags" ;;
			404) echo "release badge for a repository that does not exist: $repo" ;;
			*) echo "badge not checked ($code): $repo" ;;
			esac
		done > "$tmp/out"
	flush "$tmp/out"
fi

[ $fail = 0 ] && echo "check-org: all checks passed"
exit $fail
