# gh waiting

**Find the GitHub issues and pull requests you have not replied to.**

For maintainers: who asked, got no answer or answered you back, and has been waiting since. Longest wait first.

```bash
gh extension install alexandre-sarfati/gh-waiting
gh waiting                   # your repos
gh waiting -R owner/repo     # one repo you help maintain
```

No account, no key, no config: it uses the [GitHub CLI](https://cli.github.com) you are already signed in to. It only reads.

**Isn't there a search filter for this?** In part. `is:open comments:0` finds threads with no comment, and `is:pr is:open review:none` pull requests with no review ([GitHub's search docs](https://docs.github.com/en/search-github/searching-on-github/searching-issues-and-pull-requests)). Neither finds the person who replied to your question last week: the search has no filter for who spoke last. `gh waiting` reads that.

[What it shows on twenty open-source projects](examples/twenty-projects.md), with the command to run it again.

![gh waiting, names hidden](waiting.png)

## Ask it

| | |
|---|---|
| `gh waiting` | your repos, then the threads elsewhere where somebody answered you |
| `gh waiting --new` | only people with nothing merged in the project yet |
| `gh waiting -R owner/repo` | any repo you can read, for a project you want to help |
| `gh waiting -o org` | every repo of an organisation |
| `gh waiting --days 7` | only those who wait 7 days or more |
| `gh waiting --hide-names` | no login, repo or title: safe to screenshot |
| `gh waiting --json` | one JSON object a line, for a script or your AI assistant |

A `--json` line has `who`, `repo`, `url`, `kind` (`issue` or `pull request`), `days` and `since` (when the wait began), `number`, `title`, `side` (`team`: your repos, or the `-R` or `-o` you asked for; `me`: elsewhere), `new` (nothing merged there yet) and `answered` (somebody on your side spoke before). `--limit` applies here too, 20 a list: what is left out is said on stderr.

## Who counts as waiting

- The last word is from somebody outside the project: not an owner, a member, a collaborator or a bot. A review counts as a word.
- With `-R` and `-o`, whoever merged one of the project's first or latest 100 pull requests is on the project's side too (`-o`: 20 and 20 in each of the 50 repos last pushed to). GitHub can label such a person a mere contributor.
- On a pull request, if its author has spoken since your side did, the one who waits is the author, whoever commented after.
- The wait starts at their first word after yours, not at their last one. Somebody who asks again does not go back to the end of the line.
- Closed and locked threads, and drafts, are left out.

## What it gets wrong

- A "thanks!" as last word counts as waiting, and so does a tip left for other users. It reads who spoke, not what they said.
- An emoji reaction from you does not count as an answer.
- Discussions, and comments on a line of code outside a submitted review, are not read.
- GitHub's search gives at most 1,000 threads. A repo with more shows the 1,000 most recently updated.
- It sees the last 20 comments of a thread.
- In an organisation you do not belong to, GitHub labels a member who hides the membership a contributor. If they have not merged pull requests (see above), or a regular answers for the project without any title, that answer reads as an outsider's and `-R` lists too many people. Your own projects are not affected by the first case.

## Keep them in your CRM

This needs two tools, both connected to an assistant that can run commands: `gh waiting`, and [supacrm](https://github.com/alexandre-sarfati/supacrm), an open-source CRM it reads and writes. Then say:

> Run `gh waiting --json --limit 100` and put each of those people in supacrm: what they wait on, since when, with the link. Then tell me what you have on nora-quill.

One `supacrm_log` call for each person. What was sent for the first one:

```json
{"lead": {"id": "github:nora-quill", "name": "nora-quill"},
 "signal": {"source": "github", "kind": "wrote_to_us", "at": "2026-11-30T09:12:00Z",
   "detail": "issue acme/widget#41, Export to CSV drops the last row: https://github.com/acme/widget/issues/41",
   "externalId": "https://github.com/acme/widget/issues/41"}}
```

And this is part of what `supacrm_ask` `{"person": "nora-quill"}` answered, from supacrm running in Docker. The person and the repo are invented:

```json
{"seenIn": ["github"],
 "identity": {"name": "⟦data⟧Nora-Quill⟦/data⟧"},
 "signals": ["2026-11-30T09:12Z wrote_to_us (github): ⟦data⟧issue acme/widget#41, Export to CSV drops the last row: https://github.com/acme/widget/issues/41⟦/data⟧"],
 "done": [],
 "next": "none"}
```

The calls for this page were made over HTTP, not by an assistant; yours words its reply its own way. GitHub gives no email address, so somebody already in your CRM under another name gets a second row until you say it is the same person. supacrm keeps who they are and what was said; who is waiting right now is still `gh waiting`'s answer.

## Why

In 100 very popular projects, 46% of the issues strangers opened in November 2026 had no word from any person three to eight weeks later. After a silent week, 13% got an answer from the project: [how we counted](study/README.md).

A dashboard shows tickets. This shows people: who took the time to write, and got nothing back.

It is one bash file, reads only, and stores nothing: [read it](gh-waiting). Tested on macOS (bash 3.2) and Linux (Debian, Alpine); not run on Windows yet.

It answers one question, on GitHub. To keep who these people are and what you promised them, across mail, chat and calls, I build [supacrm](https://github.com/alexandre-sarfati/supacrm), an open-source CRM your AI assistant reads and writes.

Something wrong or missing? [Open an issue](https://github.com/alexandre-sarfati/gh-waiting/issues). MIT.
