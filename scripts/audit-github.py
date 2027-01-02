#!/usr/bin/env python3
"""Read-only evidence checks. Findings are Actions annotations, without PR text."""
import argparse
from fnmatch import fnmatchcase
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from urllib.parse import quote

REQUIRED_CHECKS = {"build-and-test", "secret-scan"}
APPROVAL = re.compile(r'^Owner approval: "[^"\n]+"$', re.MULTILINE)


def command(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.PIPE)


def repository_api(path):
    repository = os.environ["GITHUB_REPOSITORY"]
    endpoint = f"repos/{repository}/{path}".rstrip("/")
    return json.loads(command("gh", "api", endpoint))


def high_risk_paths(codeowners):
    patterns = []
    for line in codeowners.splitlines():
        if line.strip() and not line.lstrip().startswith("#"):
            pattern = line.split()[0]
            if not pattern.startswith("/"):
                raise ValueError("CODEOWNERS paths must be rooted for the audit")
            patterns.append(pattern[1:])
    if not patterns:
        raise ValueError("CODEOWNERS has no paths to review")
    return patterns


def high_risk(path, patterns):
    return any(
        path.startswith(pattern) if pattern.endswith("/") else fnmatchcase(path, pattern)
        for pattern in patterns
    )


def approval_is_recorded(pull_request):
    sha = pull_request["head"]["sha"]
    body = (pull_request["body"] or "").replace("\r\n", "\n")
    return APPROVAL.search(body) is not None and f"Approved commit: {sha}" in body.splitlines()


def check_merges(before, after):
    if before == "0" * 40:
        return ["Initial branch push has no prior commit for evidence comparison."]
    commits = command("git", "rev-list", "--first-parent", f"{before}..{after}").splitlines()
    reviewed = 0
    findings = []
    for sha in commits:
        # Use the reviewed base’s paths. For the bootstrap commit, use the
        # first version of CODEOWNERS and report that the base had none.
        try:
            codeowners = command("git", "show", f"{sha}^1:.github/CODEOWNERS")
        except subprocess.CalledProcessError:
            codeowners = command("git", "show", f"{sha}:.github/CODEOWNERS")
            findings.append(f"Commit {sha[:12]} introduced the high-risk path inventory. Review its bootstrap evidence.")
        patterns = high_risk_paths(codeowners)
        matching = repository_api(f"commits/{sha}/pulls")
        pull_request = next((pr for pr in matching if pr["base"]["ref"] == "main"
                             and pr["merge_commit_sha"] == sha and pr["merged_at"]), None)
        if pull_request is None:
            findings.append(f"Commit {sha[:12]} has no matching merged PR on main.")
            continue
        paths = command("git", "diff", "--name-only", "-z", f"{sha}^1", sha).split("\0")
        if any(high_risk(path, patterns) for path in paths if path):
            reviewed += 1
            if not approval_is_recorded(pull_request):
                findings.append(f"PR #{pull_request['number']} lacks an owner approval record for its final head.")
    print(f"Inspected {len(commits)} commits on main, including {reviewed} high-risk pull requests.")
    return findings


def check_weekly(sha):
    rules = {rule["type"]: rule for rule in repository_api("rules/branches/main")}
    findings = [
        f"main is missing the active {rule} rule."
        for rule in ("deletion", "non_fast_forward", "pull_request") if rule not in rules
    ]
    pr_rule = rules.get("pull_request", {}).get("parameters", {})
    if not pr_rule.get("required_review_thread_resolution"):
        findings.append("main does not require resolution of review conversations.")
    if pr_rule.get("required_approving_review_count", 0):
        findings.append("main still requires human review instead of an independent required check.")
    checks = rules.get("required_status_checks", {}).get("parameters", {})
    contexts = {entry["context"] for entry in checks.get("required_status_checks", [])}
    for check in sorted(REQUIRED_CHECKS - contexts):
        findings.append(f"The main ruleset does not require {check}.")

    jobs = repository_api(f"commits/{quote(sha, safe='')}/check-runs?filter=latest")["check_runs"]
    successful = {job["name"] for job in jobs
                  if job["app"]["slug"] == "github-actions" and job["conclusion"] == "success"}
    for check in sorted(REQUIRED_CHECKS - successful):
        findings.append(f"The checked main commit has no successful {check} result.")

    # GitHub hides the repository's merge settings from read-only tokens, so
    # read the merge methods from the ruleset, which this job can see.
    if pr_rule.get("allowed_merge_methods") != ["merge"]:
        findings.append("The main ruleset does not limit merges to merge commits.")
    delete_branches = repository_api("").get("delete_branch_on_merge")
    if delete_branches is None:
        print("::notice::Automatic branch deletion is not visible to this read-only job. Check it in the repository settings.")
    elif not delete_branches:
        findings.append("Automatic deletion of merged branches is disabled.")
    print(f"Inspected active main rules, merge settings and CI checks for {sha[:12]}.")
    return findings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--merge", action="store_true")
    mode.add_argument("--weekly", action="store_true")
    args = parser.parse_args()
    sha = command("git", "rev-parse", "HEAD").strip()
    try:
        if args.merge:
            findings = check_merges(os.environ["BEFORE_SHA"], sha)
        else:
            findings = check_weekly(sha)
    except (subprocess.CalledProcessError, KeyError, ValueError):
        findings = ["Could not verify GitHub evidence. Check API permissions, response and checkout."]
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        result = "\n".join(f"- {finding}" for finding in findings) or "- No missing evidence in the checked scope."
        with Path(summary).open("a", encoding="utf-8") as handle:
            handle.write(f"## Repository review\n\n{result}\n")
    for finding in findings:
        print(f"::error::{finding}")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
