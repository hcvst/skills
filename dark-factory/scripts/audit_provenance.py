#!/usr/bin/env python3
"""Prove that the project's code arrived through merged gm runs.

Usage: audit_provenance.py <repo> <slug> [branch=dev]

Every first-parent commit on <branch> must be either
  * the merged_sha of a gm run of <slug> (state "merged"), or
  * a direct driver commit touching only bootstrap/log files
    (LICENSE, README.md, .gitignore, test.sh, .gitomat/**, DARK_FACTORY_LOG.md).
Prints a JSON report; exit 1 on any violation, remote, or missing dev branch.
"""
import json, os, subprocess, sys

ALLOWED_DIRECT = {"LICENSE", "README.md", ".gitignore", "test.sh", "DARK_FACTORY_LOG.md"}


def run(args, cwd=None):
    return subprocess.run(args, cwd=cwd, capture_output=True, text=True, check=False).stdout


def gm_json(*args):
    out = run(["gm", "--json", *args])
    try:
        return json.loads(out)
    except json.JSONDecodeError:
        return {"ok": False, "raw": out}


def main():
    repo, slug = sys.argv[1], sys.argv[2]
    branch = sys.argv[3] if len(sys.argv) > 3 else "dev"
    state = os.environ.get("GM_STATE_DIR") or os.path.join(
        os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"), "gitomat")
    runs_dir = os.path.join(state, "projects", slug, "runs")
    merged, runs = {}, []
    for rid in sorted(os.listdir(runs_dir)) if os.path.isdir(runs_dir) else []:
        st = gm_json("status", f"{slug}/{rid}")
        d = st.get("data") or {}
        runs.append({"run": rid, "state": d.get("state"), "workflow": d.get("workflow"), "title": d.get("title")})
        if d.get("state") == "merged" and d.get("merged_sha"):
            merged[d["merged_sha"]] = rid

    problems = []
    branches = run(["git", "branch", "--format=%(refname:short)"], cwd=repo).split()
    if branch not in branches:
        problems.append(f"branch {branch} missing")
    if "main" in branches or "master" in branches:
        problems.append(f"unexpected default branch present: {branches}")
    remotes = run(["git", "remote"], cwd=repo).split()
    if remotes:
        problems.append(f"repo has remotes: {remotes}")

    commits = run(["git", "rev-list", "--first-parent", "--reverse", branch], cwd=repo).split()
    rows, gm_lines, direct_lines = [], 0, 0
    for c in commits:
        files = [f for f in run(["git", "show", "--pretty=format:", "--name-only", c], cwd=repo).splitlines() if f]
        stat = run(["git", "show", "--pretty=format:", "--numstat", c], cwd=repo).splitlines()
        added = sum(int(s.split("\t")[0]) for s in stat if s and s.split("\t")[0].isdigit())
        subject = run(["git", "log", "-1", "--pretty=%s", c], cwd=repo).strip()
        if c in merged:
            origin, gm_lines = f"gm:{merged[c]}", gm_lines + added
        else:
            bad = [f for f in files if f not in ALLOWED_DIRECT and not f.startswith(".gitomat/")]
            origin, direct_lines = "direct", direct_lines + added
            if bad:
                problems.append(f"direct commit {c[:7]} '{subject}' touches non-bootstrap files: {bad}")
        rows.append({"sha": c[:7], "origin": origin, "subject": subject, "files": len(files), "added_lines": added})

    report = {
        "ok": not problems,
        "branch": branch,
        "commits": len(commits),
        "gm_merged_commits": sum(1 for r in rows if r["origin"].startswith("gm:")),
        "direct_commits": sum(1 for r in rows if r["origin"] == "direct"),
        "lines_added_via_gm": gm_lines,
        "lines_added_direct": direct_lines,
        "runs": runs,
        "history": rows,
        "problems": problems,
    }
    print(json.dumps(report, indent=2))
    return 0 if report["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())
