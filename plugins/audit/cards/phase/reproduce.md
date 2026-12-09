---
agent: runner
cost: m
---

# phase/reproduce

Prove one verified finding with a test that fails because of it.

## Inputs

`finding:` (one line of `merged.jsonl`), `clone:`, `sha:`, `worktree:` (a scratch path under `$TMPDIR`), `proofs:` (`<run>/proofs/<fp>/`), `services:` (`yes` or `no`), `run:`, `audit.sh:`.

## Steps

1. `git -C <clone> worktree add --detach <worktree> <sha>`. Work only there; the clone stays untouched.
2. Install dependencies with the repo's own lockfile command, only if the test needs them and only into the worktree.
3. Write the smallest test that shows the bug, in the repo's own test framework and folder style: it asserts the correct behaviour, so it fails now. When the repo has no usable framework, a short script that prints the wrong result is enough.
4. Start local services only when `services: yes`, as background processes whose PIDs you record; stop them by those PIDs before you finish. Never call anything outside this machine.
5. Run the test. It counts only when it fails for the reason the finding states; read the failure message.
6. Copy the test file to `proofs:`, then record it:
   `bash <audit.sh> verdict <run> <fp> verified proven <proofs path of the test> "<what the failure shows>"`
   If it did not reproduce, record nothing: the earlier verdict stands.
7. `git -C <clone> worktree remove --force <worktree>`.

Never fix the bug and never push.

## Report

`reproduced: yes|no`, the test path in `proofs:`, the command, and the failure line.
