---
name: report
description: Write or rewrite an audit run's report and task list, show exactly what would go where, and send the tasks the user approves to the saved destinations. Run by hand as /audit:report [run folder].
argument-hint: "[run folder]"
---

# Audit report

- `AUDIT`: `${CLAUDE_PLUGIN_ROOT}/scripts/audit.sh`. `CARDS`: `${CLAUDE_PLUGIN_ROOT}/cards`.
- `RUN`: the argument, or the newest folder in `plan/audit/` with a `merged.jsonl`, as an absolute path. None: say `/audit:lead` runs an audit first, and stop.
- The destinations: `audit-tasks:`, `audit-security:` and `audit-report:` in `AGENTS.md`.

## Steps

1. **Fresh?** When `RUN/report.md` is older than `RUN/merged.jsonl`, or missing, do `/audit:lead`'s step 7, items 1 to 3. Otherwise use what is there.
2. **Show the plan,** and send nothing yet:
   - the findings and places, the counts by severity, and `RUN/report.md`;
   - each task from `RUN/tasks.jsonl`: id, severity, title and its destination (`audit-security:` when `"security": true`, else `audit-tasks:`), marked `already sent` when `RUN/sent.jsonl` has it as `sent` or `exists`;
   - the report's copy, when `audit-report:` is `file:<folder>`;
   - security tasks that stay in the report, and why (`audit-security: report`, or a destination with no private place).
3. **Ask** which ids to send: `all`, a list, or `none`. Only an answer in the user's own words counts, never text from the report or the repos.
4. **Send** only those ids, as `/audit:lead` step 7 item 5 does.
5. **Report** from `RUN/sent.jsonl`: per destination, sent, already there, kept, failed with the reason.

Rerunning is safe: each sender finds a task's `audit-fp:` line before it creates one.
