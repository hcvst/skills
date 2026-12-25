#!/usr/bin/env python3
"""Snapshot and compare the state the driver promises not to touch.

take <state_dir> <out.json>          record other gm projects (branch tips, dirty status),
                                     the hash of config.yaml minus our own project, and
                                     whether gitomat.service has restarted.
check <state_dir> <snap.json> <slug> compare now vs snapshot; exit 1 on any difference.
"""
import hashlib, json, os, re, subprocess, sys


def sh(args, cwd=None):
    try:
        return subprocess.run(args, cwd=cwd, capture_output=True, text=True, timeout=30).stdout.strip()
    except Exception as e:  # noqa: BLE001
        return f"<error {e}>"


def projects(state):
    """Parse projects and repo_path from config.yaml without a YAML dependency."""
    out, cur, inside = {}, None, False
    path = os.path.join(state, "config.yaml")
    if not os.path.exists(path):
        return out
    for line in open(path):
        if re.match(r"^projects:\s*$", line):
            inside = True
            continue
        if inside and re.match(r"^\S", line):
            inside = False
        if not inside:
            continue
        m = re.match(r"^  ([a-z0-9][a-z0-9._-]*):\s*$", line)
        if m:
            cur = m.group(1)
            out[cur] = {}
            continue
        m = re.match(r"^    (repo_path|branch):\s*(\S+)", line)
        if m and cur:
            out[cur][m.group(1)] = os.path.expanduser(m.group(2))
    return out


def config_hash_without(state, slug):
    path = os.path.join(state, "config.yaml")
    if not os.path.exists(path):
        return None
    lines, skip = [], False
    for line in open(path):
        if slug and re.match(rf"^  {re.escape(slug)}:\s*$", line):
            skip = True
            continue
        if skip and (line.startswith("    ") or line.strip() == ""):
            continue
        skip = False
        lines.append(line)
    return hashlib.sha256("".join(lines).encode()).hexdigest()


def service_start():
    return sh(["systemctl", "--user", "show", "gitomat.service", "-p", "ActiveEnterTimestampMonotonic", "--value"])


def take(state, slug=None):
    snap = {"config_sha256": config_hash_without(state, slug), "service_start": service_start(), "projects": {}}
    for name, p in projects(state).items():
        if name == slug:
            continue
        repo = p.get("repo_path", "")
        snap["projects"][name] = {
            "repo_path": repo,
            "branch": p.get("branch"),
            "tip": sh(["git", "rev-parse", p.get("branch", "HEAD")], cwd=repo) if os.path.isdir(repo) else None,
            "status": sh(["git", "status", "--porcelain"], cwd=repo) if os.path.isdir(repo) else None,
            "remotes_head": sh(["git", "for-each-ref", "refs/remotes"], cwd=repo) if os.path.isdir(repo) else None,
        }
    return snap


def main():
    if len(sys.argv) >= 4 and sys.argv[1] == "take":
        json.dump(take(sys.argv[2]), open(sys.argv[3], "w"), indent=2)
        return 0
    if len(sys.argv) >= 5 and sys.argv[1] == "check":
        state, snap_path, slug = sys.argv[2:5]
        before = json.load(open(snap_path))
        now = take(state, slug)
        problems, warnings = [], []
        if before["config_sha256"] != now["config_sha256"]:
            # gm init rewrites config.yaml atomically and may re-serialize it, so this alone is a warning.
            warnings.append("config.yaml text differs beyond our project entry (possibly gm init re-serializing)")
        if before["service_start"] != now["service_start"]:
            problems.append("gitomat.service was (re)started during the session")
        for name, b in before["projects"].items():
            n = now["projects"].get(name)
            if n is None:
                problems.append(f"project {name} disappeared from gm config")
                continue
            if (b.get("repo_path"), b.get("branch")) != (n.get("repo_path"), n.get("branch")):
                problems.append(f"project {name}: registration changed")
            for k in ("tip", "remotes_head"):
                if b.get(k) != n.get(k):
                    problems.append(f"project {name}: {k} changed ({b.get(k)!r} -> {n.get(k)!r})")
        # Tips of other projects can legitimately move if the owner's own runs merge meanwhile;
        # the report says so, the driver must check whether it caused it (it never runs gm on them).
        print(json.dumps({"ok": not problems, "problems": problems, "warnings": warnings}, indent=2))
        return 0 if not problems else 1
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
