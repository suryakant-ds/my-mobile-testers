"""Says whether an agent has finished every journey it found, from its findings.json.

Exit 0: findings.json exists, lists at least one journey, and no journey is
still not tested (completed, failed, blocked and not applicable all count as
done). Exit 1 otherwise. Prints counts only: the workflow logs are public.
Usage: python3 scripts/coverage_check.py results/<persona>"""
import json, os, sys

path = os.path.join(sys.argv[1], "findings.json")
try:
    with open(path) as f:
        data = json.load(f)
except (OSError, ValueError):
    print("coverage: no readable findings.json yet")
    sys.exit(1)

journeys = data.get("journeys") or []
statuses = [str(j.get("status", "")).strip().lower().replace(" ", "_") for j in journeys]
pending = [s for s in statuses if s in ("", "not_tested", "in_progress", "pending")]
report = os.path.isfile(os.path.join(sys.argv[1], "report.md"))
print(f"coverage: {len(journeys)} journeys, {len(pending)} not tested, report.md {'present' if report else 'missing'}")
sys.exit(0 if journeys and not pending and report else 1)
