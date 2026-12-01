---
name: daily
description: Summarize my Denteo work since the last daily (11:40 on the previous weekday) from authored commits and Claude Code sessions, as notes to speak from at the standup. Use for /daily, "what did I do since yesterday", or standup prep.
---

# Daily

Run the collector, then condense its output into standup notes.

```bash
python3 ~/.claude/skills/daily/collect.py                       # last weekday 11:40 -> now
python3 ~/.claude/skills/daily/collect.py --since "2026-11-20 09:00" [--until "..."]
```

Pass `--since` / `--until` only when the user names another window ("since Thursday", "last week"); resolve it to concrete local times first.

The output holds, for work under `~/denteo` only:

- `== COMMITS <repo>`: my non-merge commits on every branch, by author date, with the refs that contain them (`origin/<branch>` means pushed).
- `== SESSIONS`: each Claude session with a prompt I typed in the window: title, cwd, branch, my prompts and Claude's last reply.

## Synthesis

- Collect pieces of work first (branch, MR, issue or support ticket), not by repo or session. A branch's commits and its sessions are one piece.
- Group the pieces into themed paragraphs, each under a bold title: pieces that belong to one effort share a paragraph (the same migration or refactoring across features, e.g. **GraphQL migration**; the same subsystem, e.g. **Typst PDFs**; one bug and its follow-up repair). A piece with no siblings gets a paragraph of its own, titled by its subject (e.g. **Position picker**); never a catch-all like Other or Misc.
- One bullet per piece: a few words on what changed and its state (merged, draft, in review, in progress). Use the last reply and the refs to tell the state; never guess it.
- Fold all support sessions into the Support paragraph, one short topic per Slack thread URL (several sessions often share one). Drop sessions that only reviewed, asked a question or tweaked tooling, unless the tooling is a deliverable of its own (e.g. `mrview`, `dhc`).
- MRs of others I reviewed go into the Reviews paragraph, one MR per line with its state: (approved) or (merged) when I approved or merged it, even when I pushed fixes to it; (in review) when the review isn't finished with an approval (`human-review` session without one). Unfinished reviews first.
- Name every item, MR and ticket by its shortened title (its most important words), never by `!iid`, `#num` or a Slack link. Take the title from the MR or issue (`glab api projects/537/merge_requests/<iid>` or `?source_branch=<branch>`), else from the branch name.
- Leave out formatting, renames and test-only commits unless they are the whole item.
- Describe what changed, not why. No motivation the transcripts don't state.
- Use the domain terms from the commits and the `domain-modeling` glossary.

## Output

```
Daily <Mon 23.11 11:40> – <Tue 24.11 11:40>

**<theme>**
- <piece>: <a few words> (<state>)
- ...

**<theme>**
- ...

**Support**
- <topic>
- <topic>

**Reviews**
- <short MR title> (<in review | approved | merged>)
```

Leave out an empty paragraph.

Most substantial theme first; each bullet fits on one terminal line. No Markdown headings, only the bold paragraph titles. If the window holds nothing, say so with the window.
