# method-install: the first install of the method v0.9.0-rc.1

Tier: FULL
Paths: .claude, .github, .gitattributes, .gitignore, AGENTS.md, CHANGELOG.md, CLAUDE.md, DECISIONS.md, REVIEW.md, RISKS.md, ROADMAP.md, SPEC.md, TASKS.md, TESTS.md, checks, docs/method, docs/incident-checklist.md, docs/tasks/method-install, scripts
Approved: 2026-11-29 15:56 "approve method-install"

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
- VERIFIED (`bash scripts/method/setup-write.sh`, a dry run that writes nothing): "plan: 0 new, 0 block, 0 update, 9 unchanged, 11 kept". The 9 unchanged files are what setup writes from the answers in `.claude/setup-answers.txt`. Setup does not compare a kept file, so each of the 11 kept files was compared with its template in `scripts/method/templates/` by `cmp`: all 11 are the same, byte for byte (exit 0 each, at a03cb60's files).
- VERIFIED (read `.claude/rules/pack/project.md`): it holds the owner's rule, word for word as the RULE answer gives it.
- VERIFIED (`bash scripts/method/done-check.sh --ready`): 12 changed paths are on its built-in list of files that steer the method, such as `.claude/method.conf`, the pack and `.claude/settings.json`. So the change is FULL with Deep review: three approving reviewers and the security check.
- INFERRED: that the method's files are the published release's. The method's repository is not attached to this session, so its release cannot be compared here. The `method-files` check compares them with `scripts/method/method.lock`, which the same sync wrote. As docs/method/why.md says (M010, partly enforced), a doctored sync would write a matching lock; the review and the owner's merge are the check on that.

## Can it be done

Yes, with one step out of the usual order. The install's files exist already, so the tests cannot see it missing on their own. For the failing run, one commit after the tests' commit takes back two of setup's files, which the guard lets Claude change: `checks/project.tsv` (it holds the fast-tests row) and `.claude/rules/pack/project.md` (the owner's rule). That commit is pushed, so that CI runs on it too. Once its CI run has ended, the tester runs there and is expected to say TESTS FAIL. With the two files gone, run-checks exits 3 (fast-tests no longer runs), locally and with CI=true, and the rule is not there (VERIFIED by the plan's reviewer in throwaway copies, rounds 1 and 2: "project-checks: SKIPPED - checks/*.tsv lists no checks", exit 3 both ways; the revert gave back the same tree). The next commit puts both files back exactly, by `git revert --no-edit` of that commit. No method file and no setting is taken back, and the working tree never leaves this branch.

If the tester's failing run is lost (its receipt is kept in this clone only), it is made again on this branch the same way: a new take-back commit of the same two files, the tester there, then `git revert --no-edit` of it. It is never made by switching to another branch or commit. The method-finish skill's "When a receipt is missing" says to switch (`git switch -c`), and the owner's limit for this session forbids that, so the owner's limit wins here. A run on the finished files cannot stand in for it: done-check does not count a TESTS FAIL on the finished files.

## Acceptance criteria (what the reviewers hold the change to)

1. The change holds the install (the method's files as `scripts/method/method.lock` lists them, and setup's files as setup-write writes them from `.claude/setup-answers.txt`), this task's folder, and this change's lines in TASKS.md and CHANGELOG.md. Nothing else.
2. Nothing under `pages/`, nor `README.md` or `check-links.pl`, differs from main.
3. `bash scripts/method/run-checks.sh` exits 0, and its passed line names method-files, secrets and fast-tests.
4. The workflow Method checks runs on the push of the finished version, and its run ends in success.
5. `.claude/rules/pack/project.md` holds the owner's rule, word for word.
6. The tests for the three cases are in `docs/tasks/method-install/tests.sh`, each named by its case. They were seen to fail on the take-back commit and to pass on the finished version. Nothing in them is shaped to pass on their inputs alone. Every gh call in them is a read that `.claude/hooks/method/gh-shapes.txt` allows (`gh run list`, `gh run view`), as the guard does not see calls made from inside a script.

Checked after the reviews, not by them. These two can only hold once the reviews are done, so a reviewer judges only that the plan provides for them. The main session checks them at method-finish steps 10 to 13, and the owner sees them:

7. `bash scripts/method/done-check.sh --ready` prints READY on this branch (it needs the verdict line, which step 10 adds after the reviews), and the pull request's text holds that READY line (step 12).
8. After the last push (step 11), the Method checks run for the pull request's last commit is read once it has ended, and it is success; the report at step 13 says so. The owner sees it green before merging ([EYES] below).

## The cases of expected.tsv, in words

- run-checks-passes: on the finished version, `bash scripts/method/run-checks.sh` exits 0, and its passed line names method-files, secrets and fast-tests.
- ci-green-on-push: when the finished version is pushed to this branch, the workflow Method checks runs for that commit because of the push, and the run ends in success. The test reads the run from GitHub (a read only), once. It also checks, in the repository, that the workflow runs on every push and that its run step is the checks with CI=true. Locally it runs that same step. Before the tester is launched, the main session waits until that run has ended: it reads the run's id with `gh run list --commit <the commit>`, listing again until the run shows (just after a push, GitHub may not have made it yet, and the list is then empty), then waits with `gh run watch <id>`. So the tester always reads a run that has ended, and its result does not depend on when it runs. When there is no run for the commit, or the run has not ended, the test fails and says which; it never passes then.
- owner-rule-in-pack: `.claude/rules/pack/project.md` holds the line "- Every page links back to the start page. Why: a reader should never get lost."

## Choices that are hard to undo

- Merging the install. Once it is on main, from main's commit 3171e55 on (VERIFIED: `VERDICTS_FROM=3171e55...` in `.claude/method.conf`), every commit on main should carry a verdict line, and status names one that does not. Options: merge it as reviewed (recommended), or do not merge. The undo is the release's uninstall (`sync.sh --uninstall`, run from the method's repository), which docs/method/why.md describes under M162.
- Where the tests live. Options: the task's folder, run by the tester for this task only (recommended), or also a row in `checks/project.tsv`, so run-checks and CI run them each time. That row would change `checks/` again, and the CI case cannot be a CI row at all: a CI job cannot see its own run end while it is running. The owner did not ask for it.
- Pushing before the tester runs. The CI case needs the commit on GitHub, with its run ended, before the tester can read it. So the branch is pushed, and its run waited for, before the failing run and before step 5 of /method-finish, as well as at its step 11. A push to this branch only; never to main. The verdict line then goes on as an empty commit, as method-finish step 10 says for a pushed HEAD, so the files stay as reviewed.

## Risks

- [AUTHORITY] The owner signs the expected results in `expected.tsv` (its source column names them) by approving this plan.
- [EYES] The owner checks that the answers in `.claude/setup-answers.txt` are theirs, as setup's card gives them. For example: the owner decides plans and merges, reports are short, small steps, the profile Best results, and the rule above.
- [EYES] On the pull request, the owner sees that the Method checks run for its last commit is green before merging.
- [EYES] In the merge box on GitHub, the owner deletes any Co-authored-by lines GitHub adds after the verdict line, before merging.
- [EYES] After the merge, the owner sees that the CI run on main is green.
- The review covers 18394 new lines, most of them the method's own scripts. The reviewers may read setup's files more closely than the method's scripts. `method-files` ties those scripts to the lock, not to the published release (see INFERRED above).
- The take-back commit leaves the fast-tests row and the rule out of one commit in the branch's history. If putting them back went wrong, the final tester run fails on run-checks-passes or owner-rule-in-pack, so it cannot pass unseen.
- The CI test reads GitHub. When GitHub cannot be read, or the run has not finished, the test fails and says so. It never passes in that case. `gh auth status` here says the session's token is invalid, yet reads of this repository's runs work, as the repository is public (VERIFIED: `gh auth status` printed "The token in GH_TOKEN is invalid", exit 1; `gh run list --commit a03cb60...` printed the run, success, exit 0; the API gives the visibility as public). A tester elsewhere may not read GitHub; the CI case then fails.
- The take-back commit is pushed, so the branch's history on GitHub holds one red CI run, for that commit. That is expected, and it shows the CI case can see red.
- Receipts are kept in this clone only. If this session's container is lost before the pull request, the reviews, the security check, the tester's passing run and the reporter are run again on the same version. The failing run is made again as "Can it be done" says, never by switching.

## The plan's review (high-risk path; it does not count for the built change)

Round 1, on tree 1ff18cc: REQUEST CHANGES, 3 findings (1 blocking) and 3 small points. Each, with its disposition:
1. Blocking: the CI case's result depended on when the tester ran. Fixed: the main session waits for the run to end (`gh run list --commit`, then `gh run watch`) before every tester launch, and the test reads it once ("The cases of expected.tsv, in words"; "Choices that are hard to undo").
2. Question: a lost failing run could not be made again within the owner's limits. Fixed: it is made again on this branch by a new take-back commit and its revert, never by switching ("Can it be done"; Risks).
3. Nothing checked CI on the commit the owner merges. Fixed: an acceptance criterion (now criterion 8) reads that run after the last push, and a new [EYES] item asks the owner to see it green before merging.
- a. The reason against a CI row was wrong. Fixed: a CI job cannot see its own run end.
- b. The setup-write line rested on "11 kept". Fixed: the 11 kept files were compared with their templates by `cmp`, all the same.
- c. No criterion said the pull request holds the READY line. Fixed: acceptance criterion 7.

Round 2, on tree 7b74e63: APPROVE, 1 finding (not blocking) and 2 small points. Each, with its disposition:
1. Criteria 4 (its second half) and 7 can only be met after the reviews, so a reviewer of the built change could ask for what no fix gives. Fixed: they are now criteria 7 and 8, under "Checked after the reviews, not by them".
- a. Two new claims had no VERIFIED or INFERRED mark. Fixed: both are marked VERIFIED, with what showed them.
- b. Just after a push, the run may not show yet. Fixed: the list is read again until the run shows, then watched.

Round 3, on tree 203795e: APPROVE, no finding and 1 small point. The method allows no further plan-review round. Its disposition:
- a. Criteria 7 and 8 showed as running text on GitHub, as no blank line came before them. Fixed: a blank line added. This and the record of round 3 are the only changes since round 3.

## Questions

1. No requirement in SPEC.md covers the method. This plan adds none. If you want one, say so, and it is a separate task.

Reply `approve method-install` to approve this plan.
