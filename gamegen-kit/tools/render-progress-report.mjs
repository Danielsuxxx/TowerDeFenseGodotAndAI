#!/usr/bin/env node

import fs from "node:fs";
import path from "node:path";

function parseArgs(argv) {
  const args = {};
  for (let index = 2; index < argv.length; index += 1) {
    const token = argv[index];
    if (token === "--state") {
      args.state = argv[index + 1];
      index += 1;
    }
  }
  return args;
}

function readJson(filePath) {
  const raw = fs.readFileSync(filePath, "utf8").replace(/^\uFEFF/, "");
  return JSON.parse(raw);
}

function renderDimension(label, data) {
  if (Object.prototype.hasOwnProperty.call(data, "score")) {
    return `| ${label} | ${data.score}/100 | ${data.summary} |`;
  }
  return `| ${label} | ${data.status} | ${data.summary} |`;
}

const args = parseArgs(process.argv);
const statePath = path.resolve(args.state ?? "docs/state/project-state.json");
const state = readJson(statePath);
const snapshot = state.progress_snapshot;

if (!snapshot || !snapshot.dimensions) {
  console.error(`PROGRESS_REPORT_ERROR: missing progress_snapshot in ${statePath}`);
  process.exit(1);
}

const lines = [
  `Project: ${state.project_name}`,
  `Status: ${state.status}`,
  `Current slice: ${state.current_slice}`,
  `Updated at: ${snapshot.updated_at}`,
  "",
  "| Dimension | Status | Summary |",
  "| --- | --- | --- |",
  renderDimension("Engineering stability", snapshot.dimensions.engineering_stability),
  renderDimension("Gameplay completion", snapshot.dimensions.gameplay_completion),
  renderDimension("Scene blockout completion", snapshot.dimensions.scene_blockout_completion),
  renderDimension("Vision realization", snapshot.dimensions.vision_realization),
  renderDimension("Art implementation", snapshot.dimensions.art_implementation)
];

if (Array.isArray(snapshot.next_focus) && snapshot.next_focus.length > 0) {
  lines.push("", "Next focus:");
  for (const item of snapshot.next_focus) {
    lines.push(`- ${item}`);
  }
}

console.log(lines.join("\n"));
