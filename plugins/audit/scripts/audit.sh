#!/usr/bin/env bash
# The mechanical steps of an audit run: the run folder, the work queue shared by the lead and its
# managers, the budget ledger, card selection, merging, diffing and coverage. No model runs here.
#
# Usage: audit.sh <mode> <run dir> [args]   (lint takes the cards dir instead)
#   init <dir>                                   make the run folder, clones included; refuse one
#                                                git does not ignore
#   unit <dir> <id> <type> <repo> <area> <deps> <share>
#                                                write queue/<id>.md; type map|checks|product,
#                                                area and deps "-" for none, deps comma-separated
#   claim <dir> <owner> [pid]                    print CLAIMED <id>, WAIT or EMPTY
#   beat <dir> <owner> <unit|-> <text>           refresh the claim's heartbeat and status/<owner>.md
#   release <dir> <unit> <owner> done|failed     done marks it done; failed requeues it, blocked
#                                                after 2 failures
#   reclaim <dir> <unit> [--confirmed]           requeue a dead owner's unit: its pid must be gone;
#                                                with no pid recorded, only with --confirmed
#   status <dir>                                 one line per unit and per manager, then a summary
#   ledger <dir> add <unit|-> <owner> <kind> <value>
#                                                kind cost (USD), points, usage (plan %), cap (plan %),
#                                                capusd (USD, the API plan)
#   ledger <dir> sum                             totals, the calibrated plan % spent, ok or stop
#   select <dir> <unit> <cards dir> quick|standard|deep
#                                                the unit's cards: run or skip with the reason;
#                                                also written to selected/<unit>.tsv
#   estimate <dir> <cards dir>                   points per repo and depth, and plan % once calibrated
#   ran <dir> <unit> <card> ok|blocked [reason]  record how a card ended
#   verdict <dir> <fp> verified|rejected proven|inferred <proof|-> <reason>
#                                                record a verifier's decision on one finding
#   merge <dir>                                  findings/*/*.jsonl and verify/ into merged.jsonl
#   diff <dir> <previous dir>                    new, still, fixed, regressed, unchecked: diff.md
#   coverage <dir>                               checked, skipped, blocked, not run: coverage.md
#   lint <cards dir>                             every card's frontmatter, then the card counts;
#                                                a phase card's agent may be main
#
# Exit codes: 0 done, 1 refused (one `REFUSED:` line on stderr), 2 usage or a missing tool.
set -uo pipefail

STALE=600    # seconds without a heartbeat before status calls a claim stale
GUARD=80     # percent of the cap at which ledger sum says stop

usage() { echo "usage: audit.sh $*" >&2; exit 2; }
refuse() { echo "REFUSED: $*" >&2; exit 1; }
need_dir() { [ -d "$1/queue" ] || refuse "$1 is not an audit run folder (run init first)"; }
now() { date +%s; }
ID_RE='^[a-z0-9][a-z0-9._-]{0,99}$'
OWNER_RE='^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$'

((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4))) || { echo "audit.sh: bash 4.4 or newer is required (this is $BASH_VERSION)" >&2; exit 2; }
command -v jq >/dev/null || { echo 'audit.sh: jq is required' >&2; exit 2; }
# macOS has shasum, not sha256sum.
if command -v sha256sum >/dev/null; then sha() { sha256sum; }; else sha() { shasum -a 256; }; fi

mode=${1:-}
[ -n "$mode" ] || usage '<mode> <run dir> [args]'
shift

# kv <file> <key>: the value of the first `<key>: value` line.
kv() { sed -n "s/^$2: //p" "$1" | head -n 1; }

TRACKS='product security logic perf reliability tests'
AGENTS='fetcher mapper scanner checker deep-checker runner verifier synthesizer reporter sender'
SURFACES='always auth db schema migrations money pii webhooks uploads parsers outbound jobs concurrency time frontend ci containers infra service'

# fm <card> <key>: a frontmatter value, a `[a, b]` list given as `a b`.
fm() { sed -n '2,/^---$/p' "$1" | sed -n "s/^$2: *//p" | head -n 1 | sed 's/ *#.*//; s/^\[//; s/\]$//; s/,/ /g; s/  */ /g; s/^ //; s/ $//'; }

# points <agent> <cost>: the budget points of one card, its model tier times its size.
points() {
	local t=3 z=2
	case $1 in fetcher | scanner | sender) t=1 ;; deep-checker | verifier | synthesizer) t=5 ;; esac
	case $2 in s) z=1 ;; l) z=4 ;; esac
	echo $((t * z))
}

unit_state() { # unit_state <dir> <id>: done, blocked, claimed, ready or waiting
	local d=$1 u=$2 dep deps
	[ -e "$d/queue/$u.done" ] && { echo "done"; return; }
	[ -e "$d/queue/$u.blocked" ] && { echo blocked; return; }
	[ -d "$d/queue/$u.claim" ] && { echo claimed; return; }
	deps=$(kv "$d/queue/$u.md" deps)
	for dep in ${deps//,/ }; do
		[ "$dep" = - ] && continue
		[ -e "$d/queue/$dep.done" ] || { echo waiting; return; }
	done
	echo ready
}

units() { # the unit ids of a run, in name order
	local f
	for f in "$1"/queue/*.md; do
		[ -e "$f" ] || continue
		f=${f##*/}
		echo "${f%.md}"
	done
}

case $mode in
init)
	[ $# -eq 1 ] || usage 'init <dir>'
	d=$1
	p=$(dirname "$d")
	mkdir -p "$p" || refuse "cannot make $p"
	if git -C "$p" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
		probe="$d/.probe"
		mkdir -p "$d" || refuse "cannot make $d"
		: >"$probe"
		if ! git -C "$p" check-ignore -q "$(cd "$d" && pwd)/.probe"; then
			rm -f "$probe"
			refuse "$d is not ignored by git: add /plan/ to .gitignore first"
		fi
		rm -f "$probe"
	fi
	mkdir -p "$d"/{queue,status,fetch,repos,maps,findings,verify,proofs,synthesis,selected} || refuse "cannot make $d"
	echo "init $d"
	;;
unit)
	[ $# -eq 7 ] || usage 'unit <dir> <id> <type> <repo> <area> <deps> <share>'
	d=$1 id=$2 type=$3 repo=$4 area=$5 deps=$6 share=$7
	need_dir "$d"
	[[ $id =~ $ID_RE ]] || refuse "bad unit id: $id"
	case $type in map | checks | product) ;; *) refuse "bad unit type: $type" ;; esac
	[[ $repo =~ $ID_RE ]] || [ "$repo" = - ] || refuse "bad repo name: $repo"
	[[ $area =~ $ID_RE ]] || [ "$area" = - ] || refuse "bad area: $area"
	for dep in ${deps//,/ }; do
		[ "$dep" = - ] || [[ $dep =~ $ID_RE ]] || refuse "bad dependency: $dep"
	done
	[[ $share =~ ^[0-9]+(\.[0-9]+)?$ ]] || refuse "bad share: $share"
	[ -e "$d/queue/$id.md" ] && refuse "unit $id exists"
	if ! printf 'type: %s\nrepo: %s\narea: %s\ndeps: %s\nshare: %s\n' "$type" "$repo" "$area" "$deps" "$share" >"$d/queue/$id.md.tmp" ||
		! mv "$d/queue/$id.md.tmp" "$d/queue/$id.md"; then
		refuse "cannot write unit $id"
	fi
	echo "unit $id"
	;;
claim)
	[ $# -eq 2 ] || [ $# -eq 3 ] || usage 'claim <dir> <owner> [pid]'
	d=$1 owner=$2 pid=${3:-}
	need_dir "$d"
	[[ $owner =~ $OWNER_RE ]] || refuse "bad owner: $owner"
	[ -z "$pid" ] || [[ $pid =~ ^[0-9]+$ ]] || refuse "bad pid: $pid"
	left=0
	for u in $(units "$d"); do
		s=$(unit_state "$d" "$u")
		case $s in done | blocked) continue ;; esac
		left=1
		[ "$s" = ready ] || continue
		# mkdir is atomic: of two managers claiming one unit, exactly one succeeds.
		mkdir "$d/queue/$u.claim" 2>/dev/null || continue
		t=$(now)
		printf 'owner: %s\npid: %s\nstarted: %s\n' "$owner" "${pid:--}" "$t" >"$d/queue/$u.claim/owner"
		echo "$t" >"$d/queue/$u.claim/beat"
		echo "CLAIMED $u"
		exit 0
	done
	if [ "$left" -eq 1 ]; then echo WAIT; else echo EMPTY; fi
	;;
beat)
	[ $# -eq 4 ] || usage 'beat <dir> <owner> <unit|-> <text>'
	d=$1 owner=$2 u=$3 text=$4
	need_dir "$d"
	[[ $owner =~ $OWNER_RE ]] || refuse "bad owner: $owner"
	if [ "$u" != - ]; then
		[ -d "$d/queue/$u.claim" ] || refuse "unit $u is not claimed"
		[ "$(kv "$d/queue/$u.claim/owner" owner)" = "$owner" ] || refuse "unit $u is claimed by another owner"
		now >"$d/queue/$u.claim/beat"
	fi
	printf '%s %s %s\n' "$(now)" "$u" "${text//$'\n'/ }" >"$d/status/$owner.md.tmp" && mv "$d/status/$owner.md.tmp" "$d/status/$owner.md"
	;;
release)
	[ $# -eq 4 ] || usage 'release <dir> <unit> <owner> done|failed'
	d=$1 u=$2 owner=$3 how=$4
	need_dir "$d"
	[ -d "$d/queue/$u.claim" ] || refuse "unit $u is not claimed"
	[ "$(kv "$d/queue/$u.claim/owner" owner)" = "$owner" ] || refuse "unit $u is claimed by another owner"
	case $how in
	done) printf 'owner: %s\nended: %s\n' "$owner" "$(now)" >"$d/queue/$u.done" ;;
	failed)
		n=$(($(cat "$d/queue/$u.fails" 2>/dev/null || echo 0) + 1))
		echo "$n" >"$d/queue/$u.fails"
		[ "$n" -ge 2 ] && printf 'owner: %s\nfails: %s\n' "$owner" "$n" >"$d/queue/$u.blocked"
		;;
	*) usage 'release <dir> <unit> <owner> done|failed' ;;
	esac
	rm -rf "${d:?}/queue/$u.claim"
	echo "release $u $how"
	;;
reclaim)
	[ $# -eq 2 ] || { [ $# -eq 3 ] && [ "$3" = --confirmed ]; } || usage 'reclaim <dir> <unit> [--confirmed]'
	d=$1 u=$2 confirmed=${3:-}
	need_dir "$d"
	[ -d "$d/queue/$u.claim" ] || refuse "unit $u is not claimed"
	pid=$(kv "$d/queue/$u.claim/owner" pid)
	if [ -n "$pid" ] && [ "$pid" != - ]; then
		kill -0 "$pid" 2>/dev/null && refuse "unit $u: its owner's pid $pid is alive"
	elif [ "$confirmed" != --confirmed ]; then
		refuse "unit $u: no pid recorded; reclaim only with --confirmed, on the user's word that its session ended"
	fi
	rm -rf "${d:?}/queue/$u.claim"
	echo "reclaim $u"
	;;
status)
	[ $# -eq 1 ] || usage 'status <dir>'
	d=$1
	need_dir "$d"
	t=$(now)
	declare -A count=()
	for u in $(units "$d"); do
		s=$(unit_state "$d" "$u")
		count[$s]=$((${count[$s]:-0} + 1))
		if [ "$s" = claimed ]; then
			age=$((t - $(cat "$d/queue/$u.claim/beat" 2>/dev/null || echo 0)))
			flag=''
			[ "$age" -gt "$STALE" ] && flag=' STALE'
			echo "unit $u claimed $(kv "$d/queue/$u.claim/owner" owner) ${age}s$flag"
		else
			echo "unit $u $s"
		fi
	done
	for f in "$d"/status/*.md; do
		[ -e "$f" ] || continue
		read -r bt bu btext <"$f"
		o=${f##*/}
		echo "manager ${o%.md} $((t - bt))s $bu ${btext:-}"
	done
	echo "units done ${count[done]:-0} claimed ${count[claimed]:-0} ready ${count[ready]:-0} waiting ${count[waiting]:-0} blocked ${count[blocked]:-0}"
	;;
ledger)
	[ $# -ge 2 ] || usage 'ledger <dir> add|sum ...'
	d=$1 op=$2
	need_dir "$d"
	case $op in
	add)
		[ $# -eq 6 ] || usage 'ledger <dir> add <unit|-> <owner> <kind> <value>'
		u=$3 owner=$4 kind=$5 val=$6
		[ "$u" = - ] || [[ $u =~ $ID_RE ]] || refuse "bad unit: $u"
		[[ $owner =~ $OWNER_RE ]] || refuse "bad owner: $owner"
		case $kind in cost | points | usage | cap | capusd) ;; *) refuse "bad kind: $kind" ;; esac
		[[ $val =~ ^[0-9]+(\.[0-9]+)?$ ]] || refuse "bad value: $val"
		printf '%s\t%s\t%s\t%s\t%s\n' "$(now)" "$u" "$owner" "$kind" "$val" >>"$d/ledger.tsv"
		echo "ledger $kind $val"
		;;
	sum)
		[ $# -eq 2 ] || usage 'ledger <dir> sum'
		[ -s "$d/ledger.tsv" ] || { echo "cost 0 points 0 usage_start - usage_last - spent_pct - cap - cap_usd - state ok"; exit 0; }
		# spent_pct: the measured plan % between the first and last usage reading, extrapolated
		# to all cost recorded since by the ratio of that % to the cost recorded up to the last
		# reading; with fewer than two readings it is unknown. A dollar cap (the API plan) is
		# compared with the cost recorded.
		awk -F'\t' -v guard="$GUARD" '
			$4 == "cost" { cost += $5 }
			$4 == "points" { pts += $5 }
			$4 == "cap" { cap = $5 }
			$4 == "capusd" { capusd = $5 }
			$4 == "usage" { if (n == 0) first = $5; last = $5; n++; costat = cost }
			END {
				spent = "-"
				if (n >= 2) { d = last - first; spent = (costat > 0) ? d * cost / costat : d }
				state = "ok"
				if (spent != "-" && cap != "" && spent >= cap * guard / 100) state = "stop"
				if (capusd != "" && cost >= capusd * guard / 100) state = "stop"
				printf "cost %.4f points %g usage_start %s usage_last %s spent_pct %s cap %s cap_usd %s state %s\n", cost, pts, (n ? first : "-"), (n ? last : "-"), (spent == "-" ? "-" : sprintf("%.2f", spent)), (cap == "" ? "-" : cap), (capusd == "" ? "-" : capusd), state
			}' "$d/ledger.tsv"
		;;
	*) usage 'ledger <dir> add|sum ...' ;;
	esac
	;;
select)
	[ $# -eq 4 ] || usage 'select <dir> <unit> <cards dir> quick|standard|deep'
	d=$1 u=$2 cards=$3 depth=$4
	need_dir "$d"
	[ -e "$d/queue/$u.md" ] || refuse "no unit $u"
	case $depth in quick | standard | deep) ;; *) refuse "bad depth: $depth" ;; esac
	type=$(kv "$d/queue/$u.md" type) repo=$(kv "$d/queue/$u.md" repo) share=$(kv "$d/queue/$u.md" share)
	if [ "$type" = product ]; then
		have=" always $(cat "$d"/maps/*.md 2>/dev/null | sed -n 's/^surfaces: //p' | tr '\n' ' ') "
	else
		[ -e "$d/maps/$repo.md" ] || refuse "no map for $repo: run its map unit first"
		have=" always $(kv "$d/maps/$repo.md" surfaces) "
	fi
	nmaps=$(find "$d/maps" -name '*.md' | wc -l)
	epics=0
	[ -s "$d/epics.jsonl" ] && epics=1
	sel=$(for f in "$cards"/*/*.md; do
		[ -e "$f" ] || continue
		ct=${f%/*} ct=${ct##*/} cn=${f##*/} cn=${cn%.md}
		[ "$ct" = phase ] && continue
		card=$ct/$cn
		if [ "$type" = product ] && [ "$ct" != product ]; then continue; fi
		if [ "$type" != product ] && [ "$ct" = product ]; then continue; fi
		agent=$(fm "$f" agent) surf=$(fm "$f" surfaces) needs=$(fm "$f" needs) prio=$(fm "$f" priority)
		cdepth=$(fm "$f" depth) pts=$(points "$agent" "$(fm "$f" cost)")
		why=''
		if [ "$depth" = quick ] && [ "$cdepth" != quick ]; then why='depth'; fi
		for nd in $needs; do
			case $nd in
			epics) [ "$epics" -eq 1 ] || why=${why:-'needs epics'} ;;
			multi-repo) [ "$nmaps" -ge 2 ] || why=${why:-'needs multi-repo'} ;;
			esac
		done
		hit=0
		for sf in $surf; do case $have in *" $sf "*) hit=1 ;; esac; done
		[ "$hit" -eq 1 ] || why=${why:-"no surface: $surf"}
		# Keep order: priority, then track (security, logic, product, tests, perf, reliability).
		case $ct in security) to=1 ;; logic) to=2 ;; product) to=3 ;; tests) to=4 ;; perf) to=5 ;; *) to=6 ;; esac
		printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$prio" "$to" "$card" "$agent" "$pts" "$why"
	done | LC_ALL=C sort -t$'\t' -k1,1n -k2,2n -k3,3)
	total=0
	out=$(while IFS=$'\t' read -r _ _ card agent pts why; do
		[ -n "$card" ] || continue
		if [ -n "$why" ]; then
			printf 'skip\t%s\t%s\n' "$card" "$why"
		elif [ "$share" != 0 ] && awk -v t="$total" -v p="$pts" -v s="$share" 'BEGIN { exit !(t + p > s) }'; then
			printf 'skip\t%s\tbudget\n' "$card"
		else
			total=$((total + pts))
			printf 'run\t%s\t%s\t%s\n' "$card" "$agent" "$pts"
		fi
	done <<<"$sel")
	printf '%s\n' "$out" >"$d/selected/$u.tsv"
	printf '%s\n' "$out"
	printf 'total\t%s\n' "$(printf '%s\n' "$out" | awk -F'\t' '$1 == "run" { t += $4 } END { print t + 0 }')"
	;;
estimate)
	[ $# -eq 2 ] || usage 'estimate <dir> <cards dir>'
	d=$1 cards=$2
	need_dir "$d"
	# deep adds verifying medium findings and reproducing verified ones: counted as half again.
	tq=0 ts=0
	for m in "$d"/maps/*.md; do
		[ -e "$m" ] || continue
		r=${m##*/} r=${r%.md}
		have=" always $(kv "$m" surfaces) "
		q=0 st=0
		for f in "$cards"/*/*.md; do
			tr=${f%/*} tr=${tr##*/}
			case $tr in phase | product) continue ;; esac
			hit=0
			for sf in $(fm "$f" surfaces); do case $have in *" $sf "*) hit=1 ;; esac; done
			[ "$hit" -eq 1 ] || continue
			pts=$(points "$(fm "$f" agent)" "$(fm "$f" cost)")
			st=$((st + pts))
			[ "$(fm "$f" depth)" = quick ] && q=$((q + pts))
		done
		tq=$((tq + q)) ts=$((ts + st))
		echo "repo $r quick $q standard $st deep $((st * 3 / 2))"
	done
	echo "total quick $tq standard $ts deep $((ts * 3 / 2))"
	if [ -s "$d/ledger.tsv" ]; then
		awk -F'\t' -v q="$tq" -v s="$ts" '
			$4 == "points" { pts += $5 } $4 == "cost" { cost += $5 }
			$4 == "usage" { if (n == 0) first = $5; last = $5; n++; costat = cost; ptsat = pts }
			END {
				if (n < 2 || ptsat == 0) exit
				pp = (last - first) / ptsat
				printf "pct quick %.1f standard %.1f deep %.1f\n", q * pp, s * pp, s * 1.5 * pp
			}' "$d/ledger.tsv"
	fi
	;;
ran)
	[ $# -eq 4 ] || [ $# -eq 5 ] || usage 'ran <dir> <unit> <card> ok|blocked [reason]'
	d=$1 u=$2 card=$3 how=$4 why=${5:-}
	need_dir "$d"
	[ -e "$d/queue/$u.md" ] || refuse "no unit $u"
	[[ $card =~ ^[a-z]+/[a-z0-9-]+$ ]] || refuse "bad card: $card"
	case $how in ok | blocked) ;; *) usage 'ran <dir> <unit> <card> ok|blocked [reason]' ;; esac
	printf '%s\t%s\t%s\t%s\t%s\n' "$u" "$(kv "$d/queue/$u.md" repo)" "$card" "$how" "${why//[$'\t\n']/ }" >>"$d/ran.tsv"
	echo "ran $u $card $how"
	;;
verdict)
	[ $# -eq 6 ] || usage 'verdict <dir> <fp> verified|rejected proven|inferred <proof|-> <reason>'
	d=$1 fp=$2 st=$3 ev=$4 proof=$5 why=$6
	need_dir "$d"
	[[ $fp =~ ^[0-9a-f]{16}$ ]] || refuse "bad fingerprint: $fp"
	case $st in verified | rejected) ;; *) refuse "bad status: $st" ;; esac
	case $ev in proven | inferred) ;; *) refuse "bad evidence: $ev" ;; esac
	[ "$ev" = proven ] && [ "$proof" = - ] && refuse "proven needs a proof"
	[ -n "$why" ] || refuse "a verdict needs a reason"
	[ "$proof" = - ] && proof=''
	jq -nc --arg fp "$fp" --arg s "$st" --arg e "$ev" --arg p "$proof" --arg r "$why" \
		'{fp: $fp, status: $s, evidence: $e, proof: $p, reason: $r}' >"$d/verify/$fp.json" || refuse "cannot write the verdict"
	echo "verdict $fp $st"
	;;
merge)
	[ $# -eq 1 ] || usage 'merge <dir>'
	d=$1
	need_dir "$d"
	# Built in a private folder and moved into place, so managers can merge at the same time.
	t=$(mktemp -d "$d/.merge.XXXXXX") || refuse "cannot make a temp folder in $d"
	: >"$t/notes.jsonl"
	: >"$t/merge-invalid.txt"
	: >"$t/.keyed"
	for f in "$d"/findings/*/*.jsonl; do
		[ -e "$f" ] || continue
		while IFS= read -r line || [ -n "$line" ]; do
			[ -n "$line" ] || continue
			k=$(jq -r 'if type == "object" and has("note") then "NOTE"
				elif type == "object" and (.card|type) == "string" and (.repo|type) == "string" and (.file|type) == "string"
					and (.key|type) == "string" and .key != "" and (.title|type) == "string"
					and (.severity|IN("critical","high","medium","low")) and (.evidence|IN("proven","inferred"))
				then [.card, .repo, .file, .key] | join("\u001f") else "BAD" end' <<<"$line" 2>/dev/null) || k=BAD
			case $k in
			NOTE) printf '%s\n' "$line" >>"$t/notes.jsonl" ;;
			BAD) printf '%s: %s\n' "${f#"$d"/}" "$line" >>"$t/merge-invalid.txt" ;;
			*) printf '%s\t%s\t%s\n' "$(printf '%s' "$k" | sha | cut -c1-16)" "$(printf '%s' "${k#*$'\037'}" | sha | cut -c1-16)" "$(jq -c . <<<"$line")" >>"$t/.keyed" ;;
			esac
		done <"$f"
	done
	verdicts=$(cat "$d"/verify/*.json 2>/dev/null | jq -sc 'map({key: .fp, value: .}) | from_entries')
	[ -n "$verdicts" ] || verdicts='{}'
	jq -R -s -c --argjson v "$verdicts" '
		def rank: {"critical": 0, "high": 1, "medium": 2, "low": 3}[.];
		split("\n") | map(select(length > 0) | split("\t") | (.[2] | fromjson) + {fp: .[0], group: .[1]})
		| group_by(.fp)
		| map(sort_by(.severity | rank) | .[0] + {status: "open"} + ($v[.[0].fp] // {} | del(.fp)))
		| sort_by((.severity | rank), .fp) | .[]' "$t/.keyed" >"$t/merged.jsonl" || { rm -rf "$t"; refuse "cannot merge"; }
	all=$(wc -l <"$t/.keyed")
	for o in notes.jsonl merge-invalid.txt merged.jsonl; do mv -f "$t/$o" "$d/$o"; done
	rm -rf "$t"
	jq -s -r --argjson all "$all" --argjson bad "$(wc -l <"$d/merge-invalid.txt")" --argjson notes "$(wc -l <"$d/notes.jsonl")" '
		"merged \(length) places \(map(.group) | unique | length) critical \(map(select(.severity == "critical")) | length) high \(map(select(.severity == "high")) | length) medium \(map(select(.severity == "medium")) | length) low \(map(select(.severity == "low")) | length) verified \(map(select(.status == "verified")) | length) rejected \(map(select(.status == "rejected")) | length) duplicates \($all - length) invalid \($bad) notes \($notes)"' "$d/merged.jsonl"
	;;
diff)
	[ $# -eq 2 ] || usage 'diff <dir> <previous dir>'
	d=$1 p=$2
	need_dir "$d"
	[ -s "$d/merged.jsonl" ] || [ -e "$d/merged.jsonl" ] || refuse "no merged.jsonl in $d: run merge first"
	[ -e "$p/merged.jsonl" ] || refuse "no merged.jsonl in $p"
	live() { jq -r 'select(.status != "rejected") | [.fp, .repo, .card, .severity, .title] | @tsv' "$1" | LC_ALL=C sort -u; }
	live "$d/merged.jsonl" >"$d/.cur"
	live "$p/merged.jsonl" >"$d/.prev"
	cut -f1 "$d/.cur" >"$d/.curfp"
	cut -f1 "$d/.prev" >"$d/.prevfp"
	awk -F'\t' '$4 == "ok" { print $2 "\t" $3 }' "$d/ran.tsv" 2>/dev/null | LC_ALL=C sort -u >"$d/.rechecked"
	: >"$d/fixed.fps"
	# Regressed: a finding the previous run listed as fixed that is back; it is not also new.
	LC_ALL=C sort -u "$p/fixed.fps" 2>/dev/null >"$d/.wasfixed"
	{
		echo "# Diff against ${p##*/}"
		for sec in new regressed still fixed unchecked; do
			echo
			echo "## $sec"
			case $sec in
			new) LC_ALL=C join -t$'\t' -v1 "$d/.cur" "$d/.prevfp" | LC_ALL=C join -t$'\t' -v1 - "$d/.wasfixed" ;;
			regressed) LC_ALL=C join -t$'\t' "$d/.cur" "$d/.wasfixed" ;;
			still) LC_ALL=C join -t$'\t' "$d/.cur" "$d/.prevfp" ;;
			fixed | unchecked)
				LC_ALL=C join -t$'\t' -v1 "$d/.prev" "$d/.curfp" | while IFS=$'\t' read -r fp repo card sev title; do
					if grep -qx "$repo"$'\t'"$card" "$d/.rechecked" || grep -qx -- '-'$'\t'"$card" "$d/.rechecked"; then
						[ "$sec" = fixed ] && { printf '%s\t%s\t%s\t%s\t%s\n' "$fp" "$repo" "$card" "$sev" "$title"; echo "$fp" >>"$d/fixed.fps"; }
					else
						[ "$sec" = unchecked ] && printf '%s\t%s\t%s\t%s\t%s\n' "$fp" "$repo" "$card" "$sev" "$title"
					fi
				done
				;;
			esac | sed 's/^/- /'
		done
	} >"$d/diff.md"
	rm -f "$d/.cur" "$d/.prev" "$d/.curfp" "$d/.prevfp" "$d/.rechecked" "$d/.wasfixed"
	awk '/^## / { s = $2; next } /^- / { c[s]++ } END { printf "new %d regressed %d still %d fixed %d unchecked %d\n", c["new"], c["regressed"], c["still"], c["fixed"], c["unchecked"] }' "$d/diff.md"
	;;
coverage)
	[ $# -eq 1 ] || usage 'coverage <dir>'
	d=$1
	need_dir "$d"
	{
		echo "| unit | repo | card | result |"
		echo "|---|---|---|---|"
		for u in $(units "$d"); do
			t=$(kv "$d/queue/$u.md" type) r=$(kv "$d/queue/$u.md" repo)
			[ "$t" = map ] && continue
			if [ ! -e "$d/selected/$u.tsv" ]; then
				echo "| $u | $r | - | not started |"
				continue
			fi
			while IFS=$'\t' read -r what card rest; do
				[ -n "$what" ] || continue
				if [ "$what" = skip ]; then
					echo "| $u | $r | $card | skipped: $rest |"
					continue
				fi
				res=$(awk -F'\t' -v u="$u" -v c="$card" '$1 == u && $3 == c { r = $4; w = $5 } END { if (r == "") print "not run"; else if (r == "ok") print "checked"; else print "blocked: " w }' "$d/ran.tsv" 2>/dev/null)
				echo "| $u | $r | $card | ${res:-not run} |"
			done <"$d/selected/$u.tsv"
		done
	} >"$d/coverage.md"
	awk -F' [|] ' 'NR > 2 { r = $4; sub(/ [|]$/, "", r); sub(/:.*/, "", r); c[r]++ } END { printf "checked %d skipped %d blocked %d not-run %d not-started %d\n", c["checked"], c["skipped"], c["blocked"], c["not run"], c["not started"] }' "$d/coverage.md"
	;;
lint)
	[ $# -eq 1 ] || usage 'lint <cards dir>'
	cards=$1
	[ -d "$cards" ] || refuse "no cards dir: $cards"
	errs=0 nc=0 np=0
	err() { echo "$1: $2" >&2; errs=$((errs + 1)); }
	for f in "$cards"/*/*.md; do
		[ -e "$f" ] || continue
		tr=${f%/*} tr=${tr##*/} name=${f##*/} name=${name%.md}
		[[ $name =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || err "$f" "bad name"
		case " $TRACKS phase " in *" $tr "*) ;; *) err "$f" "unknown track $tr"; continue ;; esac
		[ "$(head -n 1 "$f")" = --- ] || { err "$f" "no frontmatter"; continue; }
		agent=$(fm "$f" agent) cost=$(fm "$f" cost)
		# A phase card may run in the dispatching session itself (`main`), for connector tools.
		ok=" $AGENTS "
		[ "$tr" = phase ] && ok=" $AGENTS main "
		case $ok in *" $agent "*) ;; *) err "$f" "unknown agent [$agent]" ;; esac
		case $cost in s | m | l) ;; *) err "$f" "bad cost [$cost]" ;; esac
		[ "$(sed -n '/^---$/,/^---$/!p' "$f" | grep -c '[^[:space:]]')" -gt 0 ] || err "$f" "empty body"
		if [ "$tr" = phase ]; then
			np=$((np + 1))
			continue
		fi
		nc=$((nc + 1))
		surf=$(fm "$f" surfaces)
		[ -n "$surf" ] || err "$f" "no surfaces"
		for sf in $surf; do case " $SURFACES " in *" $sf "*) ;; *) err "$f" "unknown surface [$sf]" ;; esac; done
		for nd in $(fm "$f" needs); do case $nd in epics | multi-repo) ;; *) err "$f" "unknown need [$nd]" ;; esac; done
		case $(fm "$f" priority) in 1 | 2 | 3) ;; *) err "$f" "bad priority" ;; esac
		cap=$(fm "$f" cap)
		[[ $cap =~ ^[0-9]+$ ]] && [ "$cap" -ge 1 ] && [ "$cap" -le 15 ] || err "$f" "bad cap [$cap]"
		case $(fm "$f" depth) in quick | standard) ;; *) err "$f" "bad depth" ;; esac
	done
	[ "$errs" -eq 0 ] || refuse "lint: $errs errors"
	echo "cards $((nc + np)) checks $nc phase $np"
	;;
*)
	usage "init|unit|claim|beat|release|reclaim|status|ledger|select|estimate|ran|verdict|merge|diff|coverage|lint ... (unknown mode: $mode)"
	;;
esac
