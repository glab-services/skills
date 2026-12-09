# audit

A full audit of a product and its repos for Claude Code: security holes, logic bugs, performance and reliability problems, test gaps, and where the code drifts from the product's epics. A lead session agrees the team and the budget with you, then runs several manager sessions in parallel. Each manager hands small, single-purpose check cards to the cheapest model that can do them. Every serious finding is checked again by an agent that tries to disprove it, and usually proved with a small script. You get a report, a risk map and the ten fixes worth doing first, and tasks are sent to your tracker only on your word.

Every skill, agent, card and workflow, in full: [`docs/features/audit.md`](../../docs/features/audit.md).

## Requirements

- Claude Code: the CLI, or the desktop app. On your machine or one SSH host. Not in cloud sessions: the lead and its managers share a run folder and one machine.
- Linux or WSL. macOS needs bash 4.4 or newer (`brew install bash`); it has not been tried there yet. Native Windows is not supported.
- `bash`, `jq`, `git`.
- Read access to every repo you audit, on any git host (GitHub, GitLab, Bitbucket, your own), with your existing login: an SSH key, a credential helper, `gh` or `glab`.
- For sending tasks: `gh` (GitHub), `glab` (GitLab), a `~/.netrc` entry for `api.bitbucket.org` (Bitbucket), or a Jira or Linear connector in the session.

## Install

1. Add the marketplace once per machine. It is public, so no access is needed:
   ```bash
   claude plugin marketplace add glab-services/skills
   ```
2. Install the plugin, in the folder you will run audits from (a git repo; often the product repo):
   ```bash
   claude plugin install audit@glab-services
   ```
3. Later: `claude plugin update audit@glab-services`.

To try it without installing: `claude --plugin-dir ./plugins/audit`.

## Set up, once per folder

Run `/audit:setup`. It asks, in one message, with defaults:

| Question | Answers |
|---|---|
| Where it runs | `cli`, `desktop-local`, `desktop-ssh` |
| OS | `linux`, `macos`, `wsl` |
| Repos | `<name>=<clone URL>[@<ref>]`, as many as the product has |
| Product wiki | its clone URL, for checking the code against the epics, or `none` |
| Where tasks go | `github:<owner>/<repo>`, `gitlab:<group>/<project>`, `bitbucket:<workspace>/<repo>`, `jira:<KEY>`, `linear:<TEAM>`, `file:<folder>`, or `none` |
| Where security findings go | one of the private places above, or `report` (they stay in the report) |
| Where the report goes | `run` (the run folder) or `file:<folder>` |
| Default depth | `quick`, `standard`, `deep` |
| May it start local services | `yes` or `no` |

Then it checks your tools, every repo and every destination with your own logins (it never asks for a token), and writes the answers as `audit-*:` lines in `AGENTS.md`. Runs are kept in `plan/audit/`, which must be ignored by git; setup offers to add `/plan/` to `.gitignore`. `/audit:setup check` rechecks without changing anything.

## Run an audit

Start a session in that folder and run `/audit:lead`.

1. **Team and budget.** It asks how many managers run in parallel (default the number of repos, at most 3), how many agents each runs at a time (default 3), your plan (Team premium or standard seat, Pro, Max, or the API), the share of your 5-hour or weekly limit the audit may use (or a dollar amount for the API), and your current reading from `/usage`.
2. **Map and estimate.** It maps each repo — stack, entry points, data stores, sensitive paths, tests — and shows what each depth would cost:
   - `quick`: secrets, dependencies, the test suite, and the deep security and logic checks;
   - `standard` (the default): every check that fits the repo;
   - `deep`: the same, and medium findings are verified too.
   You pick one.
3. **Launch.**
   - CLI: it starts the managers in the background and tells you their process ids; or, if you prefer to watch them, it prints one line per terminal: `cd <folder> && claude "/audit:manager <run> m1"`.
   - Desktop app: each manager is a new session in the same folder (on the same SSH host for `desktop-ssh`). You approve each start, or click *New session* and paste the line it gives you.
4. **Watch.** The lead checks only the queue and the budget. After the first unit it asks once for a new `/usage` reading to calibrate; on the desktop it asks again at each quarter of the cap. At 80 % of your cap no new work starts; it tells you what was left out and offers to raise the cap.
5. **Summary.** It merges, compares with the last run, and writes `report.md`: the counts (findings, and the places they are in), the risk per area and epic, chains of findings that are worse together, the top fixes with a `Weight:` line ready for `/project:lead`, every critical and high finding with its proof, and what was not checked. Then it shows exactly which task would go where.
6. **Send.** Only the task ids you name are sent. Each task carries `audit-fp:` lines, so sending twice never files a finding twice. Security findings go only somewhere private, or stay in the report.

## After an audit

```
/audit:check security/authz           # rerun one check on the newest run, e.g. after a fix
/audit:check logic/races api          # one check, one repo
/audit:report                         # show the send plan again and send what you approve
/audit:lead status                    # the queue and budget of the newest run
```

`/audit:check` shows what is fixed, still there and new. The next full audit compares itself with the last one the same way.

The run folder `plan/audit/<date>-<n>/` keeps everything: the maps, every finding, verdicts and proof scripts, the report and what was sent. The lead offers to delete the repo clones in it at the end.

## What it never does

- Edit the audited code, commit or push to it. Proof tests are written in a scratch copy.
- Call a live system of the product, or use real credentials.
- Print a secret value: a secret is named by its kind and place.
- Send anything without your word.
- Start a manager before you agreed the budget.

## When something goes wrong

- **Setup refuses:** a cloud session or native Windows; run it on your machine, WSL or an SSH host.
- **`bash 4.4 or newer is required`:** on macOS, `brew install bash` and make sure it is first on `PATH`.
- **A repo fails to fetch:** your login cannot reach it; setup's check names the command to fix it.
- **A manager stopped (`STALE` in status):** in the CLI the lead checks its process and requeues its work; on the desktop it asks you whether that session is still running.
- **A unit is `blocked`:** it failed twice; the report lists it under *Not checked*.
- **Many findings on one function:** several checks can report the same place; the report groups them and the top fixes count each fix once.
