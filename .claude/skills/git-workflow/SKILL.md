---
name: git-workflow
description: Branching and commit habits for any repo. Load before creating a branch, committing, or temporarily swapping file versions with git.
---

# Git workflow

- **Never commit to master/main.** Branch (`type/description`) before the first commit, even for a small fix; everything lands through a PR/MR. If commits already landed on master unpushed: `git branch <name>`, then `git reset --hard origin/master`. Never force-push a shared master.
- **Commit along the way.** One commit per verified step (lint and tests green), not one big commit at the end. Each step stays reviewable and is easy to unwind.
- **Small, logically grouped commits.** One concern per commit, with its specs: e.g. a model rule, the service mirroring it, and the GraphQL/UI exposing it are three commits. When a change (or a subagent's batch of work) spans layers, split it by concern before committing.
- **Push after committing.** Once the work is committed on a feature branch, push it without asking, so the MR and CI reflect it. A force-push, or any push to master/main, still needs a clear yes.
- **No `git stash` to swap committed files.** Stashing paths without uncommitted changes stashes nothing, so the paired `pop` applies whatever unrelated stash sits at `stash@{0}`. Load the other version with `git checkout <ref> -- <paths>` and restore with `git checkout HEAD -- <paths>`. Before any `git stash pop`, check `git stash list`.
- **Let CI test what merges on green.** When the next step is "merge once CI passes", run only the fast local checks (build/check, lint) before pushing and leave the full test suite to CI. Run the full suite locally only when something needs it before the push, e.g. reseeding or debugging a failure.
