---
name: check
description: Rerun one audit check card on the newest audit run — for one repo or all — then merge, verify its new critical and high findings, and show what changed. Run by hand as /audit:check <track/name> [repo].
argument-hint: "<track/name> [repo]"
---

# Audit check

Rerun one card on the newest run, for instance after a fix, without a whole audit.

- `AUDIT`: `${CLAUDE_PLUGIN_ROOT}/scripts/audit.sh`. `CARDS`: `${CLAUDE_PLUGIN_ROOT}/cards`.
- `RUN`: the newest folder in `plan/audit/` that has a `maps/` folder, as an absolute path.
- `CARD`: the first argument, `<track>/<name>`. `REPO`: the second, or every repo with a map in `RUN/maps/`.

## Refuse

Stop with one line, and run nothing, when:
- `CARDS/<CARD>.md` does not exist, or `CARD` is a `phase/` card. List the tracks and their cards' names.
- There is no run folder, or `RUN/maps/<REPO>.md` does not exist. Say `/audit:lead` makes the maps.
- `RUN/repos/<REPO>` is gone. Offer to fetch it again at the map's `sha:` with `phase/fetch` (`ref:` the sha).

## Steps

1. **Fresh code?** Compare the map's `sha:` with the remote branch: `git -C RUN/repos/<REPO> fetch` and `git rev-parse` on the branch. If it moved, ask the user once whether to check the new commit; with yes, `git -C … checkout --detach <new sha>` and update `RUN/fetch/<REPO>.md`'s `sha:` line.
2. **Keep the old result:** move `RUN/findings/<REPO>/<track>-<name>.jsonl` (and its `--<area>` files) to `RUN/findings-prev/<REPO>/`, and copy `RUN/merged.jsonl` to `RUN/merged-prev.jsonl`.
3. **Run the card:** dispatch it to `audit:<agent from the card>` with the dispatch lines of `/audit:manager`, `output:` the same finding file. One agent per repo, at most 3 at a time.
4. `bash "$AUDIT" merge "$RUN"`.
5. **Verify** the card's new `critical` and `high` findings, as `/audit:manager`'s *Verify* steps 2 to 5.
6. **Show** the change, from `merged-prev.jsonl` and `merged.jsonl` for this card and repo: fixed (fingerprints gone), still there, new. One line per finding, at most 20, then the counts.

Record the points as `bash "$AUDIT" ledger "$RUN" add - check points <n>`. Never send anything: `/audit:report` sends.
