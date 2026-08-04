#!/usr/bin/env node

import fs from "node:fs";
import path from "node:path";
import process from "node:process";

function parseArgs(argv) {
  const result = {
    projectRoot: process.cwd(),
    out: null,
    sceneIr: "ir/scene-ir.json",
    projectState: "docs/state/project-state.json",
    boundaries: "resources/architecture/module-boundaries.json",
    contract: "docs/automation/change-contracts/CHANGE-2026-001.json",
    scene: "scenes/main.tscn"
  };
  for (let index = 2; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === "--project-root") result.projectRoot = path.resolve(argv[++index] ?? "");
    else if (argument === "--out") result.out = argv[++index] ?? null;
    else if (argument === "--scene-ir") result.sceneIr = argv[++index] ?? result.sceneIr;
    else if (argument === "--project-state") result.projectState = argv[++index] ?? result.projectState;
    else if (argument === "--boundaries") result.boundaries = argv[++index] ?? result.boundaries;
    else if (argument === "--contract") result.contract = argv[++index] ?? result.contract;
    else if (argument === "--scene") result.scene = argv[++index] ?? result.scene;
    else if (argument === "--help" || argument === "-h") {
      console.log("Usage: node gamegen-kit/tools/render-flatten-snapshot.mjs [--project-root <dir>] [--out <markdown>] [--scene-ir <path>] [--project-state <path>] [--boundaries <path>] [--contract <path>] [--scene <path>]");
      process.exit(0);
    } else {
      throw new Error(`Unknown argument: ${argument}`);
    }
  }
  result.out = path.resolve(result.projectRoot, result.out ?? "docs/state/flatten-snapshot.md");
  result.sceneIr = path.resolve(result.projectRoot, result.sceneIr);
  result.projectState = path.resolve(result.projectRoot, result.projectState);
  result.boundaries = path.resolve(result.projectRoot, result.boundaries);
  result.contract = path.resolve(result.projectRoot, result.contract);
  result.scene = path.resolve(result.projectRoot, result.scene);
  return result;
}

function readJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, "utf8").replace(/^\uFEFF/, ""));
}

function readText(filePath) {
  return fs.readFileSync(filePath, "utf8").replace(/^\uFEFF/, "");
}

function safeRelative(projectRoot, targetPath) {
  return path.relative(projectRoot, targetPath).replace(/\\/g, "/");
}

function parseScene(sceneText) {
  const resources = [];
  const nodes = [];
  for (const line of sceneText.split(/\r?\n/)) {
    const resourceMatch = line.match(/^\[ext_resource type="([^"]+)" path="([^"]+)" id="([^"]+)"\]$/);
    if (resourceMatch) {
      resources.push({
        type: resourceMatch[1],
        path: resourceMatch[2],
        id: resourceMatch[3]
      });
      continue;
    }
    const nodeMatch = line.match(/^\[node name="([^"]+)" type="([^"]+)"(?: parent="([^"]+)")?\]$/);
    if (nodeMatch) {
      const parent = nodeMatch[3] ?? ".";
      const nodePath = parent === "." ? nodeMatch[1] : `${parent}/${nodeMatch[1]}`.replace(/^\.\//, "");
      nodes.push({
        name: nodeMatch[1],
        type: nodeMatch[2],
        parent,
        path: nodePath
      });
    }
  }
  return { resources, nodes };
}

function fileLineCount(projectRoot, relativePath) {
  const absolute = path.resolve(projectRoot, relativePath);
  if (!fs.existsSync(absolute)) return null;
  return readText(absolute).split(/\r?\n/).length;
}

function renderProgressTable(snapshot) {
  const dimensions = snapshot.dimensions;
  const rows = [
    ["Engineering stability", `${dimensions.engineering_stability.score}/100`, dimensions.engineering_stability.summary],
    ["Gameplay completion", `${dimensions.gameplay_completion.score}/100`, dimensions.gameplay_completion.summary],
    ["Scene blockout completion", `${dimensions.scene_blockout_completion.score}/100`, dimensions.scene_blockout_completion.summary],
    ["Vision realization", `${dimensions.vision_realization.score}/100`, dimensions.vision_realization.summary],
    ["Art implementation", dimensions.art_implementation.score ? `${dimensions.art_implementation.score}/100` : dimensions.art_implementation.status, dimensions.art_implementation.summary]
  ];
  return [
    "| Dimension | Status | Summary |",
    "| --- | --- | --- |",
    ...rows.map((row) => `| ${row[0]} | ${row[1]} | ${row[2]} |`)
  ].join("\n");
}

function main() {
  const args = parseArgs(process.argv);
  const sceneIr = readJson(args.sceneIr);
  const projectState = readJson(args.projectState);
  const boundaries = fs.existsSync(args.boundaries) ? readJson(args.boundaries) : { rules: [] };
  const contract = fs.existsSync(args.contract) ? readJson(args.contract) : null;
  const scene = parseScene(readText(args.scene));

  const irNodePaths = new Set((sceneIr.nodes ?? []).map((node) => String(node.path)));
  const actualNodePaths = new Set(scene.nodes.map((node) => String(node.path)));
  const irOnlyNodes = [...irNodePaths].filter((nodePath) => !actualNodePaths.has(nodePath)).sort();
  const sceneOnlyNodes = [...actualNodePaths].filter((nodePath) => !irNodePaths.has(nodePath) && nodePath !== sceneIr.root?.name).sort();

  const moduleLines = (boundaries.rules ?? []).map((rule) => ({
    file: rule.file,
    maxLines: rule.max_lines,
    actualLines: fileLineCount(args.projectRoot, rule.file)
  }));

  const probes = contract ? [...new Set([...(contract.verification?.probe_scripts ?? []), ...(contract.verification?.regression_probes ?? [])])] : [];
  const tests = fs.existsSync(path.resolve(args.projectRoot, "tests"))
    ? fs.readdirSync(path.resolve(args.projectRoot, "tests")).filter((name) => name.endsWith(".gd")).sort()
    : [];

  const markdown = [
    "# Project Flatten Snapshot",
    "",
    `Generated at: ${new Date().toISOString()}`,
    `Project root: \`${args.projectRoot}\``,
    "",
    "## Project Status",
    "",
    `- Project: \`${projectState.project_name}\``,
    `- Planning title: \`${projectState.planning_title}\``,
    `- Status: \`${projectState.status}\``,
    `- Current slice: ${projectState.current_slice}`,
    `- Engine: \`${projectState.engine.version}\``,
    "",
    "## Progress Snapshot",
    "",
    renderProgressTable(projectState.progress_snapshot),
    "",
    "## Runtime Scene Overview",
    "",
    `- Root scene: \`${safeRelative(args.projectRoot, args.scene)}\``,
    `- Scene IR: \`${safeRelative(args.projectRoot, args.sceneIr)}\``,
    `- Root node: \`${sceneIr.root?.name ?? "UNKNOWN"} : ${sceneIr.root?.type ?? "UNKNOWN"}\``,
    "",
    "### Ext Resources",
    "",
    ...scene.resources.map((resource) => `- \`${resource.id}\` ${resource.type} -> \`${resource.path}\``),
    "",
    "### Actual Scene Nodes",
    "",
    ...scene.nodes.map((node) => `- \`${node.path}\` (${node.type})`),
    "",
    "### IR Runtime Containers",
    "",
    ...(sceneIr.runtime_containers ?? []).map((container) => `- \`${container}\``),
    "",
    "### IR Runtime Instances",
    "",
    ...(sceneIr.runtime_instances ?? []).map((instance) => `- \`${instance.gameplay_object_id}\` -> \`${instance.packed_scene}\` in \`${instance.runtime_container}\``),
    "",
    "## Drift Signals",
    "",
    `- IR-only node declarations: ${irOnlyNodes.length > 0 ? irOnlyNodes.map((nodePath) => `\`${nodePath}\``).join(", ") : "none"}`,
    `- Scene-only node declarations: ${sceneOnlyNodes.length > 0 ? sceneOnlyNodes.map((nodePath) => `\`${nodePath}\``).join(", ") : "none"}`,
    "",
    "## Architecture Boundaries",
    "",
    "| File | Actual lines | Budget |",
    "| --- | --- | --- |",
    ...moduleLines.map((item) => `| \`${item.file}\` | ${item.actualLines ?? "missing"} | ${item.maxLines ?? "n/a"} |`),
    "",
    "## Active Change Contract",
    "",
    ...(contract ? [
      `- Contract: \`${contract.id}\``,
      `- Scope: ${contract.scope}`,
      `- Risk level: \`${contract.risk_level}\``,
      `- Authoritative modules: ${contract.authoritative_modules.map((entry) => `\`${entry}\``).join(", ")}`,
      `- Acceptance checks: ${contract.acceptance.join(" | ")}`
    ] : ["- No contract selected."]),
    "",
    "## Verification Entrypoints",
    "",
    ...(probes.length > 0 ? probes.map((probe) => `- Contract probe: \`${probe}\``) : ["- No contract probes listed."]),
    ...tests.map((testName) => `- Test script: \`res://tests/${testName}\``),
    "",
    "## Next Focus",
    "",
    ...(projectState.progress_snapshot?.next_focus ?? []).map((item) => `- ${item}`)
  ].join("\n");

  fs.mkdirSync(path.dirname(args.out), { recursive: true });
  fs.writeFileSync(args.out, markdown, "utf8");
  console.log(`FLATTEN_SNAPSHOT_PASS: ${args.out}`);
}

main();
