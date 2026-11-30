# method-update: update the method from v0.9.0-rc.1 to v0.9.0-rc.2

Tier: LIGHT
Paths: .claude/hooks/method, .claude/rules/method, .claude/skills/method-finish, .claude/skills/method-start, docs/method, scripts/method, docs/tasks/method-update, TASKS.md, CHANGELOG.md
Approved: 2026-11-30 16:01 "approve method-update"

## What the task is

The method in the example repository goes from v0.9.0-rc.1 to v0.9.0-rc.2. Commit d5c52a6 on this branch already holds the update, as the release's sync wrote it. This task takes that commit through the method's route as any change: this plan, the reviewer and the security check, the scripted checks, the merge check and a pull request. The owner merges it on GitHub; Claude never merges.

No requirement in SPEC.md covers the method. SPEC.md holds only setup's example R1 (VERIFIED: read SPEC.md). The request is the owner's own, in this session.

## What the update changes, in plain words

- The guard refuses two more ways of locking a session out: a `git rm` or `git mv` written in git's own path forms (such as `:/` or a glob) is judged by the files git lists for it, and a switch, checkout, merge, pull, cherry-pick or revert that would take the guard's own files out of the working tree is refused (`scripts/method/lib/protect.pl`).
- The guard's copy of the settings, kept in git's folder at session start, now holds a fingerprint (digest) of each watched setting instead of its value, so a secret in a setting is no longer kept there as text; older copies are rewritten the same way (`scripts/method/lib/watch.pl`).
- /method-start and /method-finish read pull requests by branch correctly (the colon written as `%3A`, and a filter on the branch's name), and /method-finish now gives the owner the whole merge message to paste.
- The method's rule for a session with several repositories now also covers taking the method out.
- The rest is wording: comments, the hooks' README, `docs/method/why.md`, one hint in `scripts/method/lib/setup.pl`, and the comment block of the CI template.

## Known and assumed

- VERIFIED (`git diff --name-status origin/main...HEAD`): one commit, d5c52a6, changes 15 files, all modified, none added or removed. All are the method's own files. None is under `pages/`, and neither `README.md`, `check-links.pl`, `checks/`, `.claude/settings.json`, `.claude/rules/pack/` nor `.github/` changes.
- VERIFIED (`git diff -U0 origin/main...HEAD -- scripts/method/method.lock`): the lock's version line goes from v0.9.0-rc.1 to v0.9.0-rc.2, its source line changes, and 14 file lines change, one for each other changed file.
- VERIFIED (`bash scripts/method/run-checks.sh`, at d5c52a6): "passed: secrets fresh-clone method-files fast-tests tree-unchanged", "run-checks: PASS - 5 passed; where local".
- VERIFIED (`bash scripts/method/status.sh`, its ci line): "1 workflows passed for d5c52a6".
- VERIFIED (`bash scripts/method/done-check.sh --ready`, its tier line): "no changed path is high-risk (no HIGH_RISK_PATHS on main or in this change)". The change is not on done-check's built-in list of files that steer the method.
- VERIFIED (`git diff -U0` of `scripts/method/verdicts.txt` and `scripts/method/profiles.tsv`): apart from comments, only the description of the `approve` value changes; the values and the profiles stay the same.
- INFERRED: that the method's files are the published release's. The method's repository is not in this session, and the method's rule allows one repository in a session that changes code. `method-files` ties the files to `scripts/method/method.lock`, which the same sync wrote. The review and the owner's merge are the check on that, as for the install.
- VERIFIED (`diff` of `.github/workflows/method-checks.yml` with main's template, exit 0; with this branch's template, no line that is not a comment differs): the project's own workflow is rc.1's template, byte for byte, and differs from rc.2's in comments only. Setup writes that file only when it is missing (its own header says so), so the template's new comments do not reach it. This plan does not change it (see the questions).

## Why LIGHT, not FULL

- done-check judges no path of this change high-risk (above), so the merge check takes LIGHT.
- FULL needs the tests seen failing on a commit after the approval, with the change missing, and then the change put back. Here the change is the method's own files, which only the release's sync may write. A `git revert` of d5c52a6 would pass the guard, since it brings the files back to main's versions; but the revert of that revert would bring them to versions that are neither the branch's nor main's, and the guard refuses that (VERIFIED by reading `scripts/method/lib/protect.pl`, the revert rule and the check after it; not run). So the change could not be put back, and a FULL route for this task is impossible as the method sets it out.
- What LIGHT keeps: the reviewer, the security check, the scripted checks and the merge check. What it drops: the tester's failing run, `expected.tsv`, and the reporter unless the report has [EYES] or [CHECK] items.

## Can it be done

Yes, as LIGHT.

## Acceptance

1. The change holds the update as sync wrote it (the 15 files above, with `scripts/method/method.lock` naming v0.9.0-rc.2), this task's folder, and this change's lines in TASKS.md and CHANGELOG.md. No other file differs from main.
2. `bash scripts/method/run-checks.sh` exits 0, and its passed line names secrets, fresh-clone, method-files and fast-tests. The Method checks run on GitHub for the pushed head ends in success.
3. The CHANGELOG line says in plain words what the update changes for the owner, and each thing it says is in the diff.

## Risks

- [EYES] On the pull request, the owner sees the Method checks run for its last commit green before merging.
- [EYES] In the merge box, the owner leaves nothing below the Review-Verdict line. The update commit was made before this session with Claude as its author, so GitHub may add a Co-authored-by line for it; delete it.
- The new guard rules change what the guard refuses. A command it refuses by mistake shows up as a refusal in a later session, not as a wrong result.
- The review covers 231 inserted and 70 deleted lines, most in two of the guard's libraries. The reviewer reads them here; the method's own tests for them are in the method's repository and do not run here.

## Questions

1. The project's workflow keeps rc.1's comments (see "Known and assumed"). If you want its comments brought up to rc.2's, that is a separate task: the file steers the method, so it takes the full route with three reviewers.

Reply `approve method-update` to approve this plan.
