# CHANGELOG

Each release says what changed for the people who use it, in plain words.

## Unreleased

### What changes for you

- The method v0.9.0-rc.1 now looks after changes to the notes. Each change gets a plan you approve, checks, an independent review and a security check, and you merge it on GitHub. GitHub runs the checks on every push.
- Your rule, that every page links back to the start page, is one Claude follows in every session here (`.claude/rules/pack/project.md`). No check tests it yet.
- The method is now v0.9.0-rc.2. The guard also refuses a git command that would take its own files out of the working folder, which would leave the session unable to do anything, undoing it included; and a git remove or move written in git's own path forms is judged by the files it would really touch. The guard's record of the settings it watches now keeps a fingerprint of each one instead of its value (except the two on/off switches and the list of denied tools), so a secret in a setting is no longer kept there as text. The start and finish steps find a branch's pull request correctly, and the finish step gives you the whole merge message to paste. Nothing changes in the notes.
