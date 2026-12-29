---
name: goodnight
description: Finish the work, wait until nothing runs any more on the laptop or the docked PC, run any last jobs, then save the tmux windows (sw) and shut both machines down (ade). Use when I say I'm going to sleep or to bed, good night, or ask to shut down when done / once everything is finished, also with last jobs to run first ("then refill the cache and shut down").
---

# Good night

I'm asleep once this starts: ask nothing, decide yourself, and write down what I should know.
Invoking this skill is my yes to the shutdown. The arguments, if any, are last jobs to run once
everything is idle.

`goodnight` (`~/scripts/goodnight`, see `--help`) does the checking and the shutdown.

1. **Finish your own work**, including your background shells and agents.
2. **Start the report** at `~/.local/state/goodnight/<YYYY-MM-DD-HHMM>.md` and keep it current: what
   was done, what failed, what waits for me (every `asks` line). Short; I read it in the morning.
3. **Look once** with `goodnight status`. A `busy` entry that never ends by itself and loses nothing
   when killed (a keep-awake `sleep`, a dev server, a stale loop) would block forever: pass its key
   as `--ignore <key>` from here on and note it in the report. Never ignore something because it is slow.
   If it says `docked`, also pass `--docked` from here on, so losing the PC counts as unknown.
4. **Wait** with `goodnight wait` as a background command. It ends when everything has been idle for
   five minutes, or fails after an hour with what is still busy: judge new entries as in step 3 and
   run it again. Claude Code stops background commands when memory runs low: if that happens to the
   wait, look with `goodnight status` every half hour through CronCreate instead, and delete the
   schedule before step 5. If it says another session is already running goodnight, note it and end your turn.
5. **Run the last jobs** in the order given and check the result of each, not just its exit status.
   Do only what I asked for; if a job's condition isn't met, skip it and say so.
6. **Finish the report**, then run `goodnight shutdown` with the same flags, as a background command,
   with `2>&1 | tee -a <report>`. It waits for idle once more before it runs `sw` and `ade`.

Leave the machines on, and say why in the report, when a last job failed in a way shutting down would
make worse (a half-written disk, an unfinished copy), or when the state stays `unknown`. Never run
`ade` yourself to get around `goodnight`, and never stop or type into another session.
