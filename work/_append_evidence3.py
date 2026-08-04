from pathlib import Path

p = Path("ir/traceability.json")
text = p.read_text(encoding="utf-8")
anchor = 'Evidence: logs/2026-08-04-board-metadata.log."'
idx = text.index(anchor) + len(anchor)
addition = ',\n        "2026-08-04 madness UI-path bugfix (verified): user reported that after a madness promotion the tower stayed on the field. Root cause: main._activate_action(\'promote\') re-read session.selected_slot_id after try_promote had already cleared it on the madness branch, so _remove_unit(\'\') was a no-op and the madness enemy spawned at a fallback position. Existing probes bypassed the action handler with literal slot ids, which is why they stayed green. Fix: handler now uses the slot id captured before try_promote and accepts an optional deterministic promote_roll for testing. New TEST-EDGE-MADNESS-ACTION-PROBE drives the real UI path and asserts the tower is removed and the madness enemy spawns at the origin slot. madness_probe end-state assertion was also rebuilt from a stale 600px magic distance into a full-route anchor-arrival check. Regression: madness, madness_action, madness_suppression, smoke, victory all pass. Evidence: logs/2026-08-04-madness-action.log, logs/2026-08-04-m2-*.log."'
p.write_text(text[:idx] + addition + text[idx:], encoding="utf-8", newline="")
print("inserted at", idx)
