#!/usr/bin/env bash
# The tests for docs/tasks/method-install/expected.tsv: one function for
# each case, named by its case. Run from the repository's top folder:
#   bash docs/tasks/method-install/tests.sh
# Each case prints what it saw, indented, then PASS or FAIL with its name.
# The last line counts them. The exit code is 0 only when every case
# passes.
#
# ci-green-on-push reads GitHub with gh, a read only (gh run list, as
# .claude/hooks/method/gh-shapes.txt allows it). It reads the run of the
# commit being tested, HEAD, once, and never waits: the commit is pushed
# and its run has ended before the tester runs (plan.md). No run, a run
# that has not ended, or GitHub that cannot be read is a FAIL, never a
# PASS.
set -u

here=docs/tasks/method-install
fails=0
cases=0

pass() { cases=$((cases + 1)); printf 'PASS %s\n' "$1"; }
fail() { cases=$((cases + 1)); fails=$((fails + 1)); printf 'FAIL %s: %s\n' "$1" "$2"; }
show() { printf '%s\n' "$1" | sed 's/^/    /'; }

# the passed line of run-checks' output names each check given after it
names_passed() {
  local out=$1 line c
  shift
  line=$(printf '%s\n' "$out" | grep '^passed: ' | tail -n 1)
  for c in "$@"; do
    case " ${line#passed: } " in
      *" $c "*) ;;
      *) printf '%s\n' "$c"; return 1 ;;
    esac
  done
  return 0
}

# expected: exit 0, and its passed line names method-files, secrets and
# fast-tests (expected.tsv)
run-checks-passes() {
  local name=run-checks-passes out rc missing
  printf '%s\n' "$name: bash scripts/method/run-checks.sh"
  out=$(bash scripts/method/run-checks.sh 2>&1)
  rc=$?
  show "$out"
  show "exit=$rc"
  if [ "$rc" -ne 0 ]; then
    fail "$name" "run-checks exited $rc, not 0"
    return
  fi
  if ! missing=$(names_passed "$out" method-files secrets fast-tests); then
    fail "$name" "the passed line does not name $missing"
    return
  fi
  pass "$name"
}

# expected: the workflow Method checks runs for the commit on the push, and
# its run ends in success (expected.tsv). Its three parts are each checked,
# whatever the others gave, and each one that fails is named.
ci-green-on-push() {
  local name=ci-green-on-push wf=.github/workflows/method-checks.yml
  local out rc sha runs first id status conclusion event bad=
  printf '%s\n' "$name: $wf, the checks as CI runs them, and GitHub's run for HEAD"
  # 1. the workflow runs on every push, and its run step is the checks with CI=true
  if [ ! -f "$wf" ]; then
    bad="$bad; $wf is not there"
  else
    if ! grep -qx '  push:' "$wf" || ! grep -qxF '    branches: ["**"]' "$wf"; then
      bad="$bad; $wf does not run on a push to every branch"
    fi
    if ! grep -qxF '          CI=true bash scripts/method/run-checks.sh' "$wf"; then
      bad="$bad; $wf does not run the checks with CI=true"
    fi
  fi
  [ -n "$bad" ] || show "the workflow runs on a push to every branch, and runs: CI=true bash scripts/method/run-checks.sh"
  # 2. the same step here
  out=$(CI=true bash scripts/method/run-checks.sh 2>&1)
  rc=$?
  show "$out"
  show "exit=$rc"
  if [ "$rc" -ne 0 ]; then
    bad="$bad; the workflow's step exits $rc here, not 0, so its run would be red"
  fi
  # 3. GitHub's run for this commit, on a push (gh lists the newest first)
  sha=$(git rev-parse HEAD)
  runs=$(gh run list --commit "$sha" --event push --workflow method-checks.yml \
    --json databaseId,status,conclusion,event \
    --jq '.[] | [.databaseId, .status, .conclusion, .event] | @tsv' 2>&1)
  rc=$?
  show "gh run list --commit $sha --event push --workflow method-checks.yml"
  show "${runs:-(no run)}"
  show "exit=$rc"
  if [ "$rc" -ne 0 ]; then
    bad="$bad; could not read GitHub's runs for $sha"
  elif [ -z "$runs" ]; then
    bad="$bad; GitHub has no run of Method checks for $sha on a push (is it pushed?)"
  else
    first=$(printf '%s\n' "$runs" | head -n 1)
    IFS=$'\t' read -r id status conclusion event <<<"$first"
    if [ "$status" != completed ]; then
      bad="$bad; run $id for $sha has not ended (status $status)"
    elif [ "$conclusion" != success ]; then
      bad="$bad; run $id for $sha ended in $conclusion, not success"
    fi
  fi
  if [ -n "$bad" ]; then
    fail "$name" "${bad#; }"
    return
  fi
  pass "$name"
}

# expected: the file holds the owner's rule, as a line; the line is read from
# expected.tsv, the one home of the expected value
owner-rule-in-pack() {
  local name=owner-rule-in-pack file=.claude/rules/pack/project.md want
  printf '%s\n' "$name: $file"
  want=$(awk -F '\t' '$1 == "owner-rule-in-pack" { print $3 }' "$here/expected.tsv")
  want=${want#the file holds the line: }
  show "want: $want"
  if [ -z "$want" ]; then
    fail "$name" "could not read the expected line from $here/expected.tsv"
    return
  fi
  if [ ! -f "$file" ]; then
    fail "$name" "$file is not there"
    return
  fi
  if ! grep -qxF -- "$want" "$file"; then
    fail "$name" "$file does not hold that line"
    return
  fi
  show "found in $file"
  pass "$name"
}

run-checks-passes
ci-green-on-push
owner-rule-in-pack

printf 'tests: %d cases, %d passed, %d failed\n' "$cases" "$((cases - fails))" "$fails"
[ "$fails" -eq 0 ]
