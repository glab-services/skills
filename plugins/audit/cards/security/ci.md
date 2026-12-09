---
agent: checker
surfaces: [ci]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# security/ci

## Look for

CI workflows (GitHub Actions, GitLab CI, Bitbucket Pipelines, others):
- untrusted text (PR titles, branch names, issue bodies) put into a shell line;
- `pull_request_target` or similar that checks out and runs PR code with secrets;
- tokens with write permission where read is enough; secrets printed or passed to forks;
- third-party actions not pinned to a commit.

## Real or false

Read the trigger, the permissions and each step's inputs together; a risky step behind a trusted-only trigger is lower severity.

## Proof

The workflow file, the step, and the input that reaches it. Secret theft or code push from a fork `critical`.
