#!/usr/bin/env python3
"""Collect commits and Claude Code sessions for a daily standup window.

Default window: 11:40 on the last weekday before today until now, so Monday
covers Friday 11:40 onwards. Override with --since "YYYY-MM-DD HH:MM".
Only work under ~/denteo counts. Prints a plain-text digest for the /daily skill to summarize.
"""
import argparse
import json
import re
import subprocess
from datetime import datetime, timedelta
from pathlib import Path

DAILY_TIME = (11, 40)
PROJECTS = Path.home() / ".claude" / "projects"
WORK_ROOT = Path.home() / "denteo"
MAX_PROMPTS = 12
PROMPT_CHARS = 300
OUTCOME_CHARS = 600


def default_start(now):
    day = now.date() - timedelta(days=1)
    while day.weekday() >= 5:
        day -= timedelta(days=1)
    return datetime(day.year, day.month, day.day, *DAILY_TIME).astimezone()


def parse_ts(value):
    return datetime.fromisoformat(value.replace("Z", "+00:00"))


def message_text(content):
    if isinstance(content, str):
        return content
    return "\n".join(part.get("text", "") for part in content if part.get("type") == "text")


def clean_prompt(text):
    command = re.search(r"<command-name>(.*?)</command-name>", text)
    if command:
        args = re.search(r"<command-args>(.*?)</command-args>", text, re.S)
        text = f"{command.group(1)} {args.group(1).strip() if args else ''}"
    text = re.sub(r"<[^>]+>", "", text)
    return " ".join(text.split())[:PROMPT_CHARS]


def is_noise(prompt):
    return not prompt or prompt.startswith(("/clear", "/daily", "/exit", "/model", "/config"))


def read_session(path, start, end):
    title, cwd, branches, prompts, outcome = None, None, set(), [], None
    for line in path.open(errors="replace"):
        try:
            entry = json.loads(line)
        except json.JSONDecodeError:
            continue
        kind = entry.get("type")
        if kind == "ai-title":
            title = entry.get("aiTitle")
        if kind not in ("user", "assistant") or entry.get("isSidechain") or "timestamp" not in entry:
            continue
        if not start <= parse_ts(entry["timestamp"]) <= end:
            continue
        cwd = entry.get("cwd", cwd)
        if entry.get("gitBranch") and entry["gitBranch"] != "HEAD":
            branches.add(entry["gitBranch"])
        content = entry.get("message", {}).get("content", "")
        if kind == "user" and (entry.get("origin") or {}).get("kind") == "human":
            prompt = clean_prompt(message_text(content))
            if prompt.startswith("/daily"):
                return None
            if not is_noise(prompt):
                prompts.append((entry["timestamp"], prompt))
        if kind == "assistant":
            text = message_text(content).strip()
            if text:
                outcome = " ".join(text.split())[:OUTCOME_CHARS]
    if not prompts or not cwd or not Path(cwd).is_relative_to(WORK_ROOT):
        return None
    return {"title": title, "cwd": cwd, "branches": branches, "prompts": prompts, "outcome": outcome}


def sessions(start, end):
    found = []
    for path in PROJECTS.glob("*/*.jsonl"):
        if datetime.fromtimestamp(path.stat().st_mtime).astimezone() < start:
            continue
        session = read_session(path, start, end)
        if session:
            found.append(session)
    return sorted(found, key=lambda s: s["prompts"][0][0])


def repo_root(cwd):
    result = subprocess.run(["git", "-C", cwd, "rev-parse", "--path-format=absolute", "--git-common-dir"],
                            capture_output=True, text=True)
    if result.returncode != 0:
        return None
    common = Path(result.stdout.strip())
    return str(common.parent if common.name == ".git" else common)


def commits(repo, start, end):
    email = subprocess.run(["git", "-C", repo, "config", "user.email"], capture_output=True, text=True).stdout.strip()
    since = (start - timedelta(days=14)).isoformat()
    log = subprocess.run(["git", "-C", repo, "log", "--all", "--no-merges", f"--author={email}", f"--since={since}",
                          "--format=%aI%x09%h%x09%s%x09%D"], capture_output=True, text=True).stdout
    seen, rows = set(), []
    for line in log.splitlines():
        date, sha, subject, refs = (line.split("\t") + [""])[:4]
        if not start <= parse_ts(date) <= end or subject in seen:
            continue
        seen.add(subject)
        rows.append((date, sha, subject, refs))
    return sorted(rows)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--since", help='window start, "YYYY-MM-DD HH:MM" (local time)')
    parser.add_argument("--until", help='window end, "YYYY-MM-DD HH:MM" (local time)')
    args = parser.parse_args()
    now = datetime.now().astimezone()
    start = datetime.fromisoformat(args.since).astimezone() if args.since else default_start(now)
    end = datetime.fromisoformat(args.until).astimezone() if args.until else now
    print(f"WINDOW {start:%a %Y-%m-%d %H:%M} -> {end:%a %Y-%m-%d %H:%M}\n")

    found = sessions(start, end)
    repos = {repo_root(s["cwd"]) for s in found if s["cwd"]}
    repos.add(repo_root(str(WORK_ROOT / "dental")))
    for repo in sorted(r for r in repos if r):
        rows = commits(repo, start, end)
        if rows:
            print(f"== COMMITS {repo}")
            for date, sha, subject, refs in rows:
                print(f"{parse_ts(date).astimezone():%a %H:%M} {sha} {subject}" + (f"  [{refs}]" if refs else ""))
            print()

    print(f"== SESSIONS ({len(found)})")
    for s in found:
        first = parse_ts(s["prompts"][0][0]).astimezone()
        print(f"\n-- {first:%a %H:%M} {s['title'] or '(untitled)'} | {s['cwd']} | {', '.join(sorted(s['branches']))}")
        prompts = s["prompts"]
        if len(prompts) > MAX_PROMPTS:
            prompts = prompts[:MAX_PROMPTS // 2] + [("", "...")] + prompts[-MAX_PROMPTS // 2:]
        for _, prompt in prompts:
            print(f"  > {prompt}")
        if s["outcome"]:
            print(f"  last reply: {s['outcome']}")


if __name__ == "__main__":
    main()
