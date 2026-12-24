#!/usr/bin/env bash
#
# Deletes the PC's CI target dir once it outgrows MAX_TARGET_GIB. The warppcs
# runner calls it after every job (ACTIONS_RUNNER_HOOK_JOB_COMPLETED, set by
# dock_pc_ci_runner in ~/scripts/bootstrap, which copies it to the PC). The
# runner takes one job at a time and waits for the hook, so no build uses the
# dir meanwhile; kache refills it.
#
# MAX_TARGET_GIB leaves room on the PC's 203 GiB Development partition for
# kache's 70 GiB cache, the test mirrors and the free space the cargo shim keeps
# (MIN_FREE_GIB in ~/scripts/warppcs/cargo). It has to stay above what one CI run
# builds, or every run starts cold.
#
# A failing hook fails the job, so this always exits 0.

MAX_TARGET_GIB=40
target="$HOME/Development/actions-runner-target"

[ -d "$target" ] || exit 0
size="$(du -s --block-size=1G "$target" 2>/dev/null | cut -f1)"
if [ "${size:-0}" -ge "$MAX_TARGET_GIB" ]; then
  echo "CI target dir is ${size} GiB, limit $MAX_TARGET_GIB GiB: deleting it"
  rm -rf "$target"
fi
exit 0
