---
name: setup
description: Set up audits in this folder — where the audit runs (CLI, desktop local, desktop over SSH), the OS, the repos to audit, where tasks, security findings and the report go, the default depth and whether local services may run. Checks the tools and every login, then writes the audit-*: lines to AGENTS.md. Run by hand as /audit:setup, or by /audit:lead when no lines are saved.
argument-hint: "[check]"
---

# Audit setup

You set up audits for the folder this session runs in: the **audit home**. Runs are kept in its `plan/audit/`. The audited repos are cloned elsewhere, under `$TMPDIR`.

`AUDIT` is `${CLAUDE_PLUGIN_ROOT}/scripts/audit.sh`, `CARDS` is `${CLAUDE_PLUGIN_ROOT}/cards`. Temp files go under `$TMPDIR`.

With `check`, only run *Check* on the lines already saved and report; change nothing.

## Rules

1. **Never ask for a token, password or key in chat**, and never read or print a credential file. Every check uses the logins the user already has: SSH keys, git credential helpers, `gh` and `glab` auth, `~/.netrc`, the session's connectors. When one is missing, tell the user the command to run in their own terminal.
2. **Ask everything in one message**, with the saved value (or the default) for each, so the user can answer in one reply.
3. **Write only the `audit-*:` lines**, plus `/plan/` in `.gitignore` when the user agrees. Never commit: say what changed and let the user commit it.

## Refuse

Stop, and say why in one line, when:
- **Cloud session:** `CLAUDE_CODE_REMOTE` is `true`, or the user says the session runs in the cloud. The lead and its managers share one run folder and one machine's processes, and a cloud session's container is reclaimed.
- **Native Windows:** `uname` fails or says `MINGW`/`MSYS`/`CYGWIN`, or the user says Windows without WSL. Offer WSL or an SSH host.

## Ask

| Line | Values | Default |
|---|---|---|
| `audit-runtime:` | `cli` (Claude Code in a terminal), `desktop-local` (the Claude desktop app on this machine), `desktop-ssh` (the desktop app on an SSH host) | `cli` |
| `audit-os:` | `linux`, `macos`, `wsl` — what `uname -s` shows, confirmed with the user | from `uname` |
| `audit-repos:` | space-separated `<name>=<clone URL>[@<ref>]`, from any git host | the repos `AGENTS.md` names |
| `audit-wiki:` | the product wiki's clone URL, for `phase/epics`, or `none` | `product-wiki:` from `AGENTS.md`, else `none` |
| `audit-tasks:` | `github:<owner>/<repo>`, `gitlab:<group>/<project>`, `bitbucket:<workspace>/<repo>`, `jira:<project key>`, `linear:<team key>`, `file:<folder>`, or `none` | `none` |
| `audit-security:` | the same forms, or `report` (security findings stay in the report only) | `report` |
| `audit-report:` | `run` (the report stays in the run folder) or `file:<folder>` (a copy goes there too) | `run` |
| `audit-depth:` | `quick`, `standard`, `deep` | `standard` |
| `audit-services:` | `yes` (agents may start the repos' local services, like a test database, and stop them by PID) or `no` | `no` |

Tell the user, with the question:
- `desktop-local` and `desktop-ssh`: each manager is a desktop session the user starts or approves; the lead cannot start one unseen.
- `desktop-ssh`: the lead and every manager must run on the **same** SSH host and folder, because they share the run folder.
- `audit-security:` with a public tracker: security findings would be visible to anyone. Only `github` (draft advisories), `gitlab` (confidential issues), a private `linear` team, `jira` with a security level, `file` or `report` keep them private.

The team size and the budget are not saved here: `/audit:lead` asks for them before every audit.

## Check

Run each check and show one line per check: `ok`, or `FAIL — <why> — <what the user runs to fix it>`.

1. **Tools:** `bash` 4.4 or newer (on macOS, the system bash is 3.2: `brew install bash`), `jq`, `git`, and `bash "$AUDIT" lint "$CARDS"` printing `cards …`. That last one proves the script runs on this host.
2. **Run folder:** this folder is a git repo and `git check-ignore -q plan/audit/x` succeeds. If not, ask once to add `/plan/` to `.gitignore`.
3. **Each repo:** `GIT_TERMINAL_PROMPT=0 git ls-remote <url> HEAD`. A `@<ref>` must exist: `git ls-remote <url> <ref>` prints a line. The wiki the same way.
4. **Each destination:**
   - `github`: `gh api repos/<owner>/<repo> --jq .permissions.push` is `true`; for security advisories, `.permissions.admin` or the user confirms the security manager role;
   - `gitlab`: `glab api projects/<url-encoded path>` succeeds;
   - `bitbucket`: `curl --netrc -fsS -o /dev/null https://api.bitbucket.org/2.0/repositories/<workspace>/<repo>/issues?pagelen=1` succeeds (the issue tracker is on and the login works);
   - `jira`, `linear`: a connector of that name is in this session's tools;
   - `file`: the folder exists or can be made, is writable, and is not inside an audited clone.
5. **CLI launch** (`cli` only): `claude --version` runs. The lead starts managers with it.

## Write

When every check is `ok`, or the user accepts the failures that remain, write the lines in `AGENTS.md` under a `## Audit` heading: replace the old `audit-*:` lines, keep everything else as it is, create the file only if it does not exist. The lines hold no secret: a URL with `user:password@` in it is refused, and the user gives a clean one.

Then report: the lines as written, the checks with their result, and `Run /audit:lead to start an audit.`
