#!/usr/bin/env bash
# Run: test/run.sh (needs bash and jq). SHELL_UNDER_TEST=/bin/bash tries another bash.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/test:$PATH"
failed=0
# no old issue to compare with, except where a test asks
echo '{"data":{"search":{"nodes":[]}}}' >/tmp/gh-waiting-none.json
export OLD_FIXTURE=/tmp/gh-waiting-none.json
run() { "${SHELL_UNDER_TEST:-bash}" ./gh-waiting "$@" 2>&1; }
is() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1"; printf '  wanted: %s\n  got:    %s\n' "$2" "$3"; failed=1; fi; }

is "only the last word from outside waits, longest first" "lena yuki zoe" "$(run -R me/app --json | jq -r .who | xargs)"
is "who merged pull requests is not waiting, whatever GitHub labels them" "0" "$(run -R me/app --json | grep -cE '"who":"(kim|ines)"')"
is "with -o too" "0" "$(run -o me --json | grep -cE '"who":"(kim|ines)"')"
is "on a pull request the one who waits is its author, not who commented after" "zoe 2022-01-01T00:00:00Z" "$(run -R me/app --json | jq -r 'select(.number==8)|"\(.who) \(.since)"')"
is "she waits since her first word after ours" "2021-03-01T00:00:00Z" "$(run -R me/app --json | jq -r 'select(.who=="yuki").since')"
is "--new leaves out those who already contributed" "lena zoe" "$(run -R me/app --new --json | jq -r .who | xargs)"
is "elsewhere, only threads I spoke in" "yuki" "$(run --json | jq -r 'select(.side=="me").who')"
is "a title cannot drive the terminal" "0" "$(run -R me/app | grep -c $'\033')"
is "--hide-names prints no login, repo, title or link" "0" "$(run -R me/app --hide-names | grep -cE 'lena|yuki|me/app|Asked|https')"
is "--limit says how many are left" "2 more: gh waiting --limit 3" "$(run -R me/app --limit 1 | tail -1)"
is "--days leaves out recent waits" "Nobody waits for an answer from me/app." "$(run -R me/app --days 99999)"
is "a JSON line has who, repo, url, kind and days" "true" "$(run -R me/app --json | jq -s 'all(.[]; has("who") and has("repo") and has("url") and has("kind") and has("days"))')"
is "--json says it was cut" "gh waiting: 3 more not printed: --limit 3" "$(run -R me/app --limit 0 --json)"
is "and says it on stderr, not among the lines" "lena" "$("${SHELL_UNDER_TEST:-bash}" ./gh-waiting -R me/app --limit 1 --json 2>/dev/null | jq -r .who)"
# 1,000 threads are more than a pipe holds: the second list must still come.
jq -c '.data.search.nodes |= . + [range(1000) as $i | .[0] | .number = $i]' test/fixture.json >/tmp/gh-waiting-long.json
long=$(FIXTURE=/tmp/gh-waiting-long.json run --json 2>/dev/null)
is "a long list does not end the script" "20 1" "$(grep -c '"side":"team"' <<<"$long") $(grep -c '"side":"me"' <<<"$long")"
echo '{"data":{"search":{"nodes":[]}}}' >/tmp/gh-waiting-empty.json
is "nobody waits" "Nobody waits for an answer from me/app." "$(FIXTURE=/tmp/gh-waiting-empty.json run -R me/app)"
is "nobody waits, as JSON: nothing" "" "$(FIXTURE=/tmp/gh-waiting-empty.json run -R me/app --json)"
said="Issues opened here by outsiders 6 to 8 weeks ago: 2 of 3 got no reply from the project within 6 weeks."
is "-R counts the old issues left without a reply: a reply after 6 weeks, a bot's or a stranger's is none, and the team's own issues are out" "$said" "$(OLD_FIXTURE=test/compare.json run -R me/app | grep '^Issues opened')"
is "no such issue, no line" "" "$(run -R me/app | grep '^Issues opened')"
is "not among the JSON lines" "0" "$(OLD_FIXTURE=test/compare.json run -R me/app --json | grep -c '^Issues')"
for bad in "--days x" "-R" "-R nope" "--what" "-R a/b -o c"; do
  # shellcheck disable=SC2086
  run $bad >/dev/null; is "refused: $bad" 2 $?
done
exit $failed
