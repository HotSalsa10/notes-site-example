# method-install: the first install of the method v0.9.0-rc.1

Tier: FULL
Paths: .claude, .github, .gitattributes, .gitignore, AGENTS.md, CHANGELOG.md, CLAUDE.md, DECISIONS.md, REVIEW.md, RISKS.md, ROADMAP.md, SPEC.md, TASKS.md, TESTS.md, checks, docs/method, docs/incident-checklist.md, docs/tasks/method-install, scripts

## What the task is

The method v0.9.0-rc.1 goes into the example repository for the first time. Commit a03cb60 on this branch already holds it: the files the release's sync wrote, the files setup wrote from the owner's answers, and the answers themselves (`.claude/setup-answers.txt`). This task takes that install through the method's own route, as any change: this plan, tests seen failing and then passing, three reviewers and the security check, the report and its check, the verdict line, and a pull request. The owner merges it on GitHub; Claude never merges.

No requirement in SPEC.md covers it. SPEC.md holds only setup's example R1 (VERIFIED: read SPEC.md). The request is the owner's own, in this session. This plan adds no requirement for it; see the questions.

## The four points (the owner's answers in this session)

1. Who it is for: the owner, a person who does not write code.
2. Out of scope: any change to the notes, the pages or check-links.pl.
3. Done, as the owner can see it: the pull request with done-check's READY line, and this repository's CI green.
4. The cases: run-checks passes with method-files, secrets and fast-tests; the CI workflow runs on a push and is green; the owner's rule is in `.claude/rules/pack/project.md`.

## Known and assumed

- VERIFIED (`git rev-list --count origin/main..HEAD` printed 1; `git diff --stat origin/main...HEAD`): the branch has one commit that main lacks, a03cb60, with 101 files changed and 18394 insertions. No file under `pages/`, nor `README.md` or `check-links.pl`, is among them.
- VERIFIED (`bash scripts/method/run-checks.sh`, exit 0): "passed: secrets fresh-clone method-files fast-tests tree-unchanged", where local. Run again with `CI=true`, as the workflow runs it: the same passed line, where CI, exit 0.
- VERIFIED (`bash scripts/method/status.sh`, its ci line): "1 workflows passed for a03cb60". CI ran and was green on the push of a03cb60.
- VERIFIED (`bash scripts/method/setup-write.sh`, a dry run that writes nothing): "plan: 0 new, 0 block, 0 update, 9 unchanged, 11 kept". Setup's files are what setup writes from the answers in `.claude/setup-answers.txt`.
- VERIFIED (read `.claude/rules/pack/project.md`): it holds the owner's rule, word for word as the RULE answer gives it.
- VERIFIED (`bash scripts/method/done-check.sh --ready`): 12 changed paths are on its built-in list of files that steer the method, such as `.claude/method.conf`, the pack and `.claude/settings.json`. So the change is FULL with Deep review: three approving reviewers and the security check.
- INFERRED: that the method's files are the published release's. The method's repository is not attached to this session, so its release cannot be compared here. The `method-files` check compares them with `scripts/method/method.lock`, which the same sync wrote. As docs/method/why.md says (M010, partly enforced), a doctored sync would write a matching lock; the review and the owner's merge are the check on that.

## Can it be done

Yes, with one step out of the usual order. The install's files exist already, so the tests cannot see it missing on their own. For the failing run, one commit after the tests' commit takes back two of setup's files, which the guard lets Claude change: `checks/project.tsv` (it holds the fast-tests row) and `.claude/rules/pack/project.md` (the owner's rule). The tester runs there and is expected to say TESTS FAIL. The next commit puts both files back exactly, by `git revert --no-edit` of that commit. No method file and no setting is taken back, and the working tree never leaves this branch.

## Acceptance criteria (what the reviewers hold the change to)

1. The change holds the install (the method's files as `scripts/method/method.lock` lists them, and setup's files as setup-write writes them from `.claude/setup-answers.txt`), this task's folder, and this change's lines in TASKS.md and CHANGELOG.md. Nothing else.
2. Nothing under `pages/`, nor `README.md` or `check-links.pl`, differs from main.
3. `bash scripts/method/run-checks.sh` exits 0, and its passed line names method-files, secrets and fast-tests.
4. The workflow Method checks runs on the push of the finished version, and its run ends in success.
5. `.claude/rules/pack/project.md` holds the owner's rule, word for word.
6. The tests for the three cases are in `docs/tasks/method-install/tests.sh`, each named by its case. They were seen to fail on the take-back commit and to pass on the finished version. Nothing in them is shaped to pass on their inputs alone.
7. `bash scripts/method/done-check.sh --ready` prints READY on this branch.

## The cases of expected.tsv, in words

- run-checks-passes: on the finished version, `bash scripts/method/run-checks.sh` exits 0, and its passed line names method-files, secrets and fast-tests.
- ci-green-on-push: when the finished version is pushed to this branch, the workflow Method checks runs for that commit because of the push, and the run ends in success. The test reads the run from GitHub (a read only). It also checks, in the repository, that the workflow runs on every push and that its run step is the checks with CI=true. Locally it runs that same step.
- owner-rule-in-pack: `.claude/rules/pack/project.md` holds the line "- Every page links back to the start page. Why: a reader should never get lost."

## Choices that are hard to undo

- Merging the install. Once it is on main, from main's commit 3171e55 on (VERIFIED: `VERDICTS_FROM=3171e55...` in `.claude/method.conf`), every commit on main should carry a verdict line, and status names one that does not. Options: merge it as reviewed (recommended), or do not merge. The undo is the release's uninstall (`sync.sh --uninstall`, run from the method's repository), which docs/method/why.md describes under M162.
- Where the tests live. Options: the task's folder, run by the tester for this task only (recommended), or also a row in `checks/project.tsv`, so run-checks and CI run them each time. That row would change `checks/` again and would need CI to read GitHub's API, which the workflow does not allow (it reads no token). The owner did not ask for it.
- Pushing before the final tester run. The CI case needs the finished version on GitHub before the tester can read its run, so the branch is pushed before step 5 of /method-finish as well as at its step 11. A push to this branch only; never to main.

## Risks

- [AUTHORITY] The owner signs the expected results in `expected.tsv` (its source column names them) by approving this plan.
- [EYES] The owner checks that the answers in `.claude/setup-answers.txt` are theirs, as setup's card gives them. For example: the owner decides plans and merges, reports are short, small steps, the profile Best results, and the rule above.
- [EYES] In the merge box on GitHub, the owner deletes any Co-authored-by lines GitHub adds after the verdict line, before merging.
- [EYES] After the merge, the owner sees that the CI run on main is green.
- The review covers 18394 new lines, most of them the method's own scripts. The reviewers may read setup's files more closely than the method's scripts. `method-files` ties those scripts to the lock, not to the published release (see INFERRED above).
- The take-back commit leaves the fast-tests row and the rule out of one commit in the branch's history. If putting them back went wrong, the final tester run fails on run-checks-passes or owner-rule-in-pack, so it cannot pass unseen.
- The CI test reads GitHub. When GitHub cannot be read, or the run has not finished, the test fails and says so. It never passes in that case.
- Receipts are kept in this clone only. If this session's container is lost before the pull request, the gates are run again on the same version.

## Questions

1. No requirement in SPEC.md covers the method. This plan adds none. If you want one, say so, and it is a separate task.

Reply `approve method-install` to approve this plan.
