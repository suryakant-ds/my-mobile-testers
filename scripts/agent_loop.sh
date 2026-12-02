# shellcheck shell=bash
# Sourced by scripts/android/run_agent.sh and scripts/ios/run_agent.sh.
# Runs the agent, then resumes the same Claude session until every journey in
# results/$PERSONA/findings.json has a final status (scripts/coverage_check.py).
# If the phone (emulator / simulator) stops answering, it is restarted with the
# recover function and the agent is resumed, up to AGENT_MAX_RECOVERIES times.
# Stops resuming on: full coverage on a live phone, AGENT_MAX_ROUNDS rounds,
# AGENT_TIME_BUDGET_MIN minutes, a phone that cannot be restarted, or a model
# usage, credit or sign-in problem (resuming would fail the same way).
# Usage: run_until_covered "<first prompt>" "<allowed tools>" "<health command>" [recover function]
# Sets CODE to the exit code of the last claude run.
run_until_covered() {
  local prompt=$1 tools=$2 health=$3 recover=${4:-} round=1 recoveries=0 sid cont start alive restarted
  local max_rounds=${AGENT_MAX_ROUNDS:-10} max_recoveries=${AGENT_MAX_RECOVERIES:-3}
  local budget=$(( ${AGENT_TIME_BUDGET_MIN:-300} * 60 ))
  start=$(date +%s)
  agent() {  # $@ = extra claude arguments; output of each round kept apart
    claude "$@" --model "${MODEL:-sonnet}" --max-turns "${AGENT_MAX_TURNS:-1000}" --output-format json \
      --allowedTools "$tools" > results/agent-output.json 2>> results/agent-errors.txt
    CODE=$?
    cp results/agent-output.json "results/agent-output-$round.json" 2>/dev/null || true
  }
  : > results/agent-errors.txt
  agent -p "$prompt"
  while true; do
    alive=true; bash -c "$health" >/dev/null 2>&1 || alive=false
    # Done only when the phone still works: an agent that stopped on a dead
    # phone may have marked everything blocked
    if $alive && python3 scripts/coverage_check.py "results/$PERSONA"; then break; fi
    if grep -qiE "hit your ([a-z-]+ )?limit|usage limit|weekly limit|credit balance is too low|invalid api key|authentication_error|not logged in" \
        results/agent-output.json results/agent-errors.txt 2>/dev/null; then
      echo "Not resuming: model usage, credit or sign-in problem"; break
    fi
    if [ $((round + 1)) -gt "$max_rounds" ]; then echo "Not resuming: $max_rounds rounds done"; break; fi
    if [ $(( $(date +%s) - start )) -ge "$budget" ]; then echo "Not resuming: time budget used"; break; fi
    restarted=""
    if ! $alive; then
      if [ -z "$recover" ] || [ "$recoveries" -ge "$max_recoveries" ]; then
        echo "Not resuming: the device does not answer ($recoveries restarts done)"; break
      fi
      recoveries=$((recoveries + 1)); echo "Device lost: restart $recoveries of $max_recoveries"
      if ! "$recover"; then echo "Not resuming: the device could not be restarted"; break; fi
      restarted="The phone stopped answering and was restarted by the test runner: the app is installed again with its data kept, and it has just been relaunched. This was a test infrastructure problem, not an app bug: do not report it as an app issue. Journeys you marked blocked or failed only because the phone was lost must be retried now. "
    fi
    round=$((round + 1)); echo "Coverage incomplete: round $round"
    cont="${restarted}Continue the same mission (PERSONA=$PERSONA). Read $BRIEF again, then results/$PERSONA/findings.json and report.md if they exist, and list results/$PERSONA to find the highest screenshot number: keep numbering after it, never overwrite. Take a screenshot first to see where the app is now. Test every journey still NOT TESTED or interrupted, and look for modules you have not discovered yet. Keep findings.json updated after each journey. Finish by rewriting report.md and findings.json for the whole test, earlier rounds included."
    sid=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("session_id",""))' results/agent-output.json 2>/dev/null)
    if [ -n "$sid" ]; then agent -p "$cont" --resume "$sid"; else agent -p "$prompt $cont"; fi
  done
}
