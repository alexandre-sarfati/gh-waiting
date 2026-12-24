#!/usr/bin/env bash
# Run: test/run.sh (needs bash and jq). SHELL_UNDER_TEST=/bin/bash tries another bash.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/test:$PATH"
failed=0
run() { "${SHELL_UNDER_TEST:-bash}" ./gh-waiting "$@" 2>&1; }
is() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1"; printf '  wanted: %s\n  got:    %s\n' "$2" "$3"; failed=1; fi; }

is "only the last word from outside waits, longest first" "lena yuki" "$(run -R me/app --json | jq -r .who | xargs)"
is "she waits since her first word after ours" "2021-03-01T00:00:00Z" "$(run -R me/app --json | jq -r 'select(.who=="yuki").since')"
is "--new leaves out those who already contributed" "lena" "$(run -R me/app --new --json | jq -r .who)"
is "elsewhere, only threads I spoke in" "yuki" "$(run --json | jq -r 'select(.side=="me").who')"
is "a title cannot drive the terminal" "0" "$(run -R me/app | grep -c $'\033')"
is "--hide-names prints no login, repo, title or link" "0" "$(run -R me/app --hide-names | grep -cE 'lena|yuki|me/app|Asked|https')"
is "--limit says how many are left" "1 more: gh waiting --limit 2" "$(run -R me/app --limit 1 | tail -1)"
is "--days leaves out recent waits" "Nobody waits for an answer from me/app." "$(run -R me/app --days 99999)"
is "a JSON line has who, repo, url, kind and days" "true" "$(run -R me/app --json | jq -s 'all(.[]; has("who") and has("repo") and has("url") and has("kind") and has("days"))')"
is "--json says it was cut" "gh waiting: 2 more not printed: --limit 2" "$(run -R me/app --limit 0 --json)"
is "and says it on stderr, not among the lines" "lena" "$("${SHELL_UNDER_TEST:-bash}" ./gh-waiting -R me/app --limit 1 --json 2>/dev/null | jq -r .who)"
# 1,000 threads are more than a pipe holds: the second list must still come.
jq -c '.data.search.nodes |= . + [range(1000) as $i | .[0] | .number = $i]' test/fixture.json >/tmp/gh-waiting-long.json
long=$(FIXTURE=/tmp/gh-waiting-long.json run --json 2>/dev/null)
is "a long list does not end the script" "20 1" "$(grep -c '"side":"team"' <<<"$long") $(grep -c '"side":"me"' <<<"$long")"
echo '{"data":{"search":{"nodes":[]}}}' >/tmp/gh-waiting-empty.json
is "nobody waits" "Nobody waits for an answer from me/app." "$(FIXTURE=/tmp/gh-waiting-empty.json run -R me/app)"
is "nobody waits, as JSON: nothing" "" "$(FIXTURE=/tmp/gh-waiting-empty.json run -R me/app --json)"
for bad in "--days x" "-R" "-R nope" "--what" "-R a/b -o c"; do
  # shellcheck disable=SC2086
  run $bad >/dev/null; is "refused: $bad" 2 $?
done
exit $failed
