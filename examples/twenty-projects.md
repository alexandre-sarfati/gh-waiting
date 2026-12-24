# Who is waiting, in twenty open-source projects

Measured on 2026-12-24, from 12:42 to 12:47 UTC, with `gh waiting` 0.2.0 and an account that maintains none of them. Ordered by kind of project. This is not a ranking.

| kind | project | people waiting | threads waiting, of all open issues and pull requests | waiting for a first answer | waiting for a next answer | median wait, days | longest wait, days |
|---|---|---|---|---|---|---|---|
| Web framework | [django/django](https://github.com/django/django) | 308 | 375 of 578 | 230 | 145 | 106 | 1643 |
| Web framework | [fastapi/fastapi](https://github.com/fastapi/fastapi) | 30 | 31 of 44 | 15 | 16 | 153 | 394 |
| Web framework | [expressjs/express](https://github.com/expressjs/express) | 154 | 221 of 283 | 164 | 57 | 263 | 4543 |
| Web framework | [gin-gonic/gin](https://github.com/gin-gonic/gin) | 615 | 839 of 872 | 819 | 20 | 859 | 2837 |
| UI framework | [sveltejs/svelte](https://github.com/sveltejs/svelte) | 487 | 702 of 941 | 483 | 219 | 438 | 2540 |
| CSS framework | [tailwindlabs/tailwindcss](https://github.com/tailwindlabs/tailwindcss) | 108 | 141 of 167 | 120 | 21 | 54 | 1000 |
| Build tool | [vitejs/vite](https://github.com/vitejs/vite) | 512 | 655 of 867 | 468 | 187 | 216 | 2121 |
| Build tool | [webpack/webpack](https://github.com/webpack/webpack) | 45 | 59 of 96 | 15 | 44 | 481 | 3578 |
| Linter | [eslint/eslint](https://github.com/eslint/eslint) | 43 | 51 of 152 | 3 | 48 | 69 | 1378 |
| Testing | [pytest-dev/pytest](https://github.com/pytest-dev/pytest) | 434 | 536 of 953 | 242 | 294 | 358 | 3751 |
| Git hooks | [pre-commit/pre-commit](https://github.com/pre-commit/pre-commit) | 10 | 11 of 26 | 0 | 11 | 649 | 1759 |
| HTTP client | [psf/requests](https://github.com/psf/requests) | 202 | 222 of 266 | 148 | 74 | 781 | 4212 |
| Data transfer | [curl/curl](https://github.com/curl/curl) | 45 | 59 of 86 | 24 | 35 | 17 | 147 |
| Web server | [caddyserver/caddy](https://github.com/caddyserver/caddy) | 170 | 227 of 366 | 121 | 106 | 40 | 1785 |
| Containers | [docker/compose](https://github.com/docker/compose) | 43 | 56 of 91 | 24 | 32 | 51 | 1426 |
| Command line | [jqlang/jq](https://github.com/jqlang/jq) | 234 | 314 of 460 | 200 | 114 | 868 | 4527 |
| Command line | [BurntSushi/ripgrep](https://github.com/BurntSushi/ripgrep) | 76 | 86 of 116 | 49 | 37 | 30 | 2883 |
| Command line | [junegunn/fzf](https://github.com/junegunn/fzf) | 231 | 278 of 337 | 183 | 95 | 1202 | 3857 |
| Command line | [sharkdp/bat](https://github.com/sharkdp/bat) | 337 | 530 of 655 | 417 | 113 | 111 | 2268 |
| Terminal | [tmux/tmux](https://github.com/tmux/tmux) | 5 | 7 of 24 | 0 | 7 | 17 | 92 |

**Read a row:** for Django, 308 people from outside spoke last in 375 of its 578 open threads. Django takes bug reports outside GitHub, so these are pull requests.

- A **thread** is an open issue or pull request. A person in two threads counts once in *people*, twice in *threads*.
- **First answer**: nobody from the project has written in the thread. **Next answer**: somebody did, then an outsider wrote again.
- The wait starts at the person's first word after the project's last one, or when they opened the thread.

## What it does not mean

- **It is not a measure of care or quality.** Most open-source maintainers are volunteers, and waiting is normal. A popular project gets more questions than its people can answer.
- **Not every wait needs an answer.** A tip for other users or a thank-you counts, because the tool reads who spoke, not what was said.
- **Silent work does not count.** A label, an assignment, a commit that fixes the problem, a CI rerun or an emoji is not a word.
- **Projects work in different places.** An answer in Discussions, a chat, a mailing list or another tracker is not seen.
- **Projects keep threads differently.** One that closes old threads shows fewer and shorter waits than one that keeps them open as a to-do list. Do not compare rows.
- Draft pull requests and locked threads are in the total of open ones, never in the waiting ones.

## Checked by hand

Thirty threads were opened and read, ten picked at random from each of the lists for Django, Vite and jq.

The first reading found eight errors. Four led to changes in the tool: on a pull request, a reviewer from outside was named instead of its author (two), and a former maintainer's answers were read as an outsider's (one thread listed for nothing, one wait dated from too early).

Four remain in the version used here: two threads end on a tip for other users, and two end on a comment by a regular who was answering, not asking. So in this sample 26 of 30 listed waits were real. Thirty threads from three projects do not give an error rate for the other rows.

A maintainer running it on their own project gets a better list than this: GitHub tells them who their members are.

## Run it again

Needs [`jq`](https://jqlang.org) and `gh waiting` 0.2.0 or later (`gh extension upgrade waiting`). It took under five minutes. The numbers move every hour. Each project here had fewer than 1,000 open threads, the most GitHub's search returns.

```bash
for r in django/django fastapi/fastapi vitejs/vite sveltejs/svelte tailwindlabs/tailwindcss webpack/webpack eslint/eslint pytest-dev/pytest jqlang/jq BurntSushi/ripgrep junegunn/fzf sharkdp/bat tmux/tmux curl/curl psf/requests expressjs/express gin-gonic/gin caddyserver/caddy docker/compose pre-commit/pre-commit; do
  open=$(gh api graphql -f query="{repository(owner:\"${r%/*}\",name:\"${r#*/}\"){issues(states:OPEN){totalCount} pullRequests(states:OPEN){totalCount}}}" --jq '.data.repository | .issues.totalCount + .pullRequests.totalCount')
  gh waiting -R "$r" --json --limit 1000 | jq -rs --arg r "$r" --arg open "$open" '
    (map(.days) | sort) as $d | ($d | length) as $n
    | "| [\($r)](https://github.com/\($r)) | \(map(.who) | unique | length) | \($n) of \($open) | \(map(select(.answered | not)) | length) | \(map(select(.answered)) | length) | \((($d[(($n - 1) / 2 | floor)] + $d[($n / 2 | floor)]) / 2) | floor) | \($d[-1]) |"'
done
```
