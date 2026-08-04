from pathlib import Path

p = Path("ir/traceability.json")
text = p.read_text(encoding="utf-8")
anchor = 'Evidence: logs/2026-08-04-manhattan-*.log."'
idx = text.index(anchor) + len(anchor)
addition = ',\n        "2026-08-04 tile-level board metadata exporter (verified): tests/board_metadata_probe.gd projects the layout authority into work/board-metadata/board-latest.json — 40 tiles with row/col keys, terrain layers (route/blocked/slot/open), slot zone/surface/facing/links, and route direction/segment/steps_to_anchor/shared-convergence flags. This is the AI-readable board state for structural review and future art placement gating. Registered as TEST-NORMAL-BOARD-METADATA-EXPORT. Historical slice-01/slice-02/pixel-art baseline documents were bannered as 10-slot-era records pointing at the 15-slot Manhattan authority. Evidence: logs/2026-08-04-board-metadata.log."'
p.write_text(text[:idx] + addition + text[idx:], encoding="utf-8", newline="")
print("inserted at", idx)
