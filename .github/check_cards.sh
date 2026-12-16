#!/usr/bin/env bash
# Checks that every public project of obywans has a card on index.html and a live project page.
# Exit 1 and print one line per problem when something is wrong.
set -u
owner="${OWNER:-obywans}"
skip="${SKIP:-obywans obywans.github.io}"
fail=0
repos=$(gh repo list "$owner" --visibility public --no-archived --source --limit 200 --json name --jq '.[].name'; for x in ${EXTRA_REPOS:-}; do echo "$x"; done)
for r in $repos; do
  case " $skip " in *" $r "*) continue;; esac
  url="https://$owner.github.io/$r/"
  grep -q "$owner.github.io/$r/\?\"" index.html || { echo "No card on index.html for $r"; fail=1; }
  code=$(curl -s -o /dev/null -m 30 -w '%{http_code}' "$url")
  [ "$code" = 200 ] || { echo "$url answers HTTP $code"; fail=1; }
done
[ "$fail" = 0 ] && echo "All public projects have a card and a live page."
exit $fail
