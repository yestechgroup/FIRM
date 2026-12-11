#!/usr/bin/env python3
"""Create or update the FIRM roadmap on GitHub from scripts/roadmap/issues/*.md.

Idempotent: labels, milestones and issues are matched by name/title and reused;
issue bodies, labels and milestones are brought in line with the files; the
epic -> feature -> task hierarchy is linked with GitHub sub-issues.

Each issue file starts with a front-matter block:

    ---
    key: m1-entities
    title: Model legal entities and group structure
    milestone: M1 — Financial structure model   (empty for none)
    labels: type:task,area:model
    parent: f-m1                                  (empty for none)
    ---

`{{key}}` in a body is replaced by `#<number>` of the issue with that key.

Usage:  scripts/roadmap/create-roadmap.py          (needs `gh` with write access)
        DRY_RUN=1 scripts/roadmap/create-roadmap.py
        REPO=owner/name scripts/roadmap/create-roadmap.py
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

REPO = os.environ.get("REPO", "yestechgroup/FIRM")
DRY = os.environ.get("DRY_RUN") == "1"
ISSUES_DIR = Path(__file__).resolve().parent / "issues"

LABELS = {
    "epic": ("3E1F8F", "Top-level tracking issue"),
    "feature": ("5319E7", "Milestone-level feature grouping tasks"),
    "type:adr": ("C5DEF5", "Architecture decision record"),
    "type:research": ("D4C5F9", "Research or spike"),
    "type:task": ("BFDADC", "Implementation task"),
    "area:infra": ("EDEDED", "Workspace, CI, release"),
    "area:model": ("0E8A16", "firm-model: financial structure"),
    "area:engine": ("B60205", "firm-engine: default, recovery, waterfall"),
    "area:rules": ("D93F0B", "firm-rules: jurisdiction rulesets"),
    "area:analytics": ("FBCA04", "firm-analytics: scenarios and metrics"),
    "area:actus": ("1D76DB", "firm-actus: ACTUS integration"),
    "area:api": ("006B75", "CLI, WASM, HTTP API"),
    "area:ui": ("F9D0C4", "Visual explorer"),
    "area:verification": ("5A32A3", "Invariants, property tests, proofs"),
    "area:docs": ("0075CA", "Documentation and demo"),
}

MILESTONES = {
    "M0 — Foundations & architecture":
        "ADRs answering the 8 architect questions in #3 §10 (standards reuse, domain model, graph, waterfall, jurisdiction, ACTUS boundary, verification) and the Rust workspace + CI. See ROADMAP.md.",
    "M1 — Financial structure model":
        "firm-model: entities, obligations, claims, assets/valuations, security interests, guarantees, contextual priority, temporal as_of, provenance, validation/JSON Schema, canonical fixtures. See ROADMAP.md.",
    "M2 — Recovery & waterfall engine":
        "firm-engine/firm-rules: default & acceleration, realisation, distribution primitives, secured pools, unsecured/subordinated/equity, guarantees, intercreditor, jurisdiction rulesets, explanation trace, invariants. See ROADMAP.md.",
    "M3 — Scenarios & risk metrics":
        "firm-analytics: scenario spec, stress runner/comparison, recovery rate, LGD, EAD, ECL, LTV, coverage, DSCR/ICR, concentration. See ROADMAP.md.",
    "M4 — ACTUS integration":
        "firm-actus: link ACTUS contracts to obligations, EAD from actus-engine state, credit events, proposed bond as PAM, ACTUS cash flows into DSCR. See ROADMAP.md.",
    "M5 — API & visual explorer":
        "firm-cli, firm-wasm, firm-server (HTTP API) and web explorer (structure graph, waterfall, assumption controls, trace), Playwright e2e. See ROADMAP.md.",
    "M6 — MVP: first working version":
        "End-to-end #3 §7 demonstration, documentation, v0.1.0 release. See ROADMAP.md.",
}


def gh(*args, data=None):
    """Run `gh api` and return parsed JSON (or None)."""
    cmd = ["gh", "api", *args]
    if data is not None:
        cmd += ["--input", "-"]
    res = subprocess.run(cmd, input=json.dumps(data) if data is not None else None,
                         capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"{' '.join(cmd)}\n{res.stdout}\n{res.stderr}")
    return json.loads(res.stdout) if res.stdout.strip() else None


def paged(path):
    out, page = [], 1
    sep = "&" if "?" in path else "?"
    while True:
        batch = gh(f"{path}{sep}per_page=100&page={page}")
        out += batch
        if len(batch) < 100:
            return out
        page += 1


def log(msg):
    print(("[dry-run] " if DRY else "") + msg, file=sys.stderr)


def parse(path):
    text = path.read_text()
    m = re.match(r"---\n(.*?)\n---\n(.*)", text, re.S)
    if not m:
        sys.exit(f"{path}: missing front matter")
    meta = dict(line.split(": ", 1) if ": " in line else (line.rstrip(":"), "")
                for line in m.group(1).splitlines())
    meta = {k.strip(): v.strip() for k, v in meta.items()}
    meta["labels"] = [l for l in meta.get("labels", "").split(",") if l]
    meta["body"] = m.group(2)
    return meta


def main():
    items = [parse(p) for p in sorted(ISSUES_DIR.glob("*.md"))]
    keys = {i["key"] for i in items}
    for i in items:
        for ref in re.findall(r"\{\{([\w-]+)\}\}", i["body"]) + ([i["parent"]] if i["parent"] else []):
            if ref not in keys:
                sys.exit(f"{i['key']}: unknown reference {{{{{ref}}}}}")
        for l in i["labels"]:
            if l not in LABELS:
                sys.exit(f"{i['key']}: unknown label {l}")
        if i["milestone"] and i["milestone"] not in MILESTONES:
            sys.exit(f"{i['key']}: unknown milestone {i['milestone']}")

    # Labels
    existing = {l["name"] for l in paged(f"repos/{REPO}/labels")}
    for name, (color, desc) in LABELS.items():
        if name not in existing:
            log(f"create label {name}")
            if not DRY:
                gh(f"repos/{REPO}/labels", data={"name": name, "color": color, "description": desc})

    # Milestones
    ms_num = {m["title"]: m["number"] for m in paged(f"repos/{REPO}/milestones?state=all")}
    for title, desc in MILESTONES.items():
        if title in ms_num:
            log(f"exists   milestone #{ms_num[title]} {title}")
        else:
            log(f"create   milestone {title}")
            ms_num[title] = None if DRY else gh(
                f"repos/{REPO}/milestones", data={"title": title, "description": desc})["number"]

    # Issues: pass 1 — find or create
    by_title = {i["title"]: i for i in paged(f"repos/{REPO}/issues?state=all")
                if "pull_request" not in i}
    gh_issue = {}
    for it in items:
        if it["title"] in by_title:
            gh_issue[it["key"]] = by_title[it["title"]]
            log(f"exists   #{by_title[it['title']]['number']} {it['title']}")
        else:
            log(f"create   issue {it['title']}")
            if DRY:
                continue
            payload = {"title": it["title"], "body": it["body"], "labels": it["labels"]}
            if it["milestone"]:
                payload["milestone"] = ms_num[it["milestone"]]
            gh_issue[it["key"]] = gh(f"repos/{REPO}/issues", data=payload)

    if DRY:
        log(f"{len(items)} issues planned")
        return

    # Pass 2 — resolve {{key}} references and sync body/labels/milestone
    num = {k: v["number"] for k, v in gh_issue.items()}
    for it in items:
        cur = gh_issue[it["key"]]
        body = re.sub(r"\{\{([\w-]+)\}\}", lambda m: f"#{num[m.group(1)]}", it["body"])
        want_ms = ms_num[it["milestone"]] if it["milestone"] else None
        have_ms = cur["milestone"]["number"] if cur.get("milestone") else None
        have_labels = sorted(l["name"] for l in cur.get("labels", []))
        patch = {}
        # Tooling may append an attribution footer on write; ignore it when comparing.
        have_body = re.sub(r"\s*\n---\n_Generated by \[Claude Code\]\([^)]*\)_\s*$", "",
                           cur.get("body") or "")
        if have_body.rstrip() != body.rstrip():
            patch["body"] = body
        if have_ms != want_ms:
            patch["milestone"] = want_ms
        if have_labels != sorted(it["labels"]):
            patch["labels"] = it["labels"]
        if patch:
            log(f"update   #{cur['number']} {sorted(patch)}")
            gh(f"repos/{REPO}/issues/{cur['number']}", "-X", "PATCH", data=patch)

    # Pass 3 — sub-issue hierarchy
    children = {}
    for it in items:
        if it["parent"]:
            children.setdefault(it["parent"], []).append(it["key"])
    for parent, kids in children.items():
        pnum = num[parent]
        linked = {s["id"] for s in paged(f"repos/{REPO}/issues/{pnum}/sub_issues")}
        for k in kids:
            if gh_issue[k]["id"] in linked:
                continue
            log(f"link     #{num[k]} under #{pnum}")
            gh(f"repos/{REPO}/issues/{pnum}/sub_issues", "-X", "POST",
               data={"sub_issue_id": gh_issue[k]["id"]})

    epic = num["epic"]
    print(f"Epic: https://github.com/{REPO}/issues/{epic}")
    for t in MILESTONES:
        print(f"  {t}: https://github.com/{REPO}/milestone/{ms_num[t]}")


if __name__ == "__main__":
    main()
