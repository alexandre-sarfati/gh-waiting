# How long does a stranger wait for an answer?

You open an issue in a very popular project where you are nobody. Does a person write back?

**For 46 of 100 issues, no person had, three to eight weeks later.** We read 3,999 issues opened by outsiders in November 2026 in 100 of the most starred projects on GitHub.

![When the project first answered](chart.svg)

- **It is fast or it is never.** When somebody from the project answered, half the answers came within 18 hours.
- **After a silent week, 13% got an answer from the project later.** The other 87% were still waiting, or closed.
- **Projects differ a lot.** In 32 of the 100, fewer than a quarter of the issues got an answer from the project. In 16, three quarters or more did.
- **Silence is not always neglect.** Of the 1,841 issues without a word from a person, 470 had one from a bot and 943 were closed: 466 by a person, 288 by a bot, 151 by their author.

Nobody owes a stranger an answer: most of this work is free, and some of these projects receive hundreds of issues a month. That is why no project is named here.

## How we counted

- **Projects:** the most starred repositories pushed since 1 December 2026, in star order, until 100 had at least 10 issues by outsiders in November. That took 128. All have more than 97,000 stars, so this says nothing about small projects.
- **Issues:** the first 50 of November in each project. In a busy one, that is the first days of the month.
- **An outsider:** not an owner, member, collaborator or bot, as GitHub labels them.
- **The project answered:** a comment by an owner, a member, a collaborator, or anybody who has code in the project. GitHub labels a member who hides the membership a mere contributor, so this is the generous count: 40% were answered. The strict one, without contributors, gives 28%. Any person at all: 54%.
- **Read on** 24 December 2026, so issues had 24 to 53 days to get an answer. The last ones had less time.
- **Not read:** whether the answer helped, whether the issue was a duplicate or spam, answers given by a label, an emoji or a commit.

The script is [measure.py](measure.py) and the numbers come from [read.py](read.py). [rows.json](rows.json) holds the 3,999 rows, with projects numbered instead of named. The script and this page were written with an AI agent.

**And in your projects?** [`gh waiting`](../README.md) lists who is waiting for you.
