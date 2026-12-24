# gh waiting

**Who on GitHub is still waiting for your answer?**

```bash
gh extension install alexandre-sarfati/gh-waiting
gh waiting
```

It lists the people who spoke last in your issues and pull requests, longest wait first. No account, no key, no config: it uses the [GitHub CLI](https://cli.github.com) you are already signed in to.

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

## Who counts as waiting

- The last word is from somebody outside the project: not an owner, a member, a collaborator or a bot. A review counts as a word.
- The wait starts at their first word after yours, not at their last one. Somebody who asks again does not go back to the end of the line.
- Closed and locked threads, and drafts, are left out.

## What it gets wrong

- A "thanks!" as last word counts as waiting. It reads who spoke, not what they said.
- An emoji reaction from you does not count as an answer.
- Discussions, and comments on a line of code outside a submitted review, are not read.
- GitHub's search gives at most 1,000 threads. A repo with more shows the 1,000 most recently updated.
- It sees the last 20 comments of a thread.
- In an organisation you do not belong to, GitHub labels a member who hides the membership a contributor. Their answer then reads as an outsider's, so `-R` on somebody else's project lists too many people. Your own projects are not affected.

## Why

In 100 very popular projects, 46% of the issues strangers opened in November 2026 had no word from any person three to eight weeks later. After a silent week, 13% got an answer from the project: [how we counted](study/README.md).

A dashboard shows tickets. This shows people: who took the time to write, and got nothing back.

It is one bash file, reads only, and stores nothing: [read it](gh-waiting). Tested on macOS and Linux; not on Windows yet.

It answers one question, on GitHub. To keep who these people are and what you promised them, across mail, chat and calls, I build [supacrm](https://github.com/alexandre-sarfati/supacrm), an open-source CRM your AI assistant reads and writes.

Something wrong or missing? [Open an issue](https://github.com/alexandre-sarfati/gh-waiting/issues). MIT.
