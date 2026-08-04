#!/usr/bin/env node
/**
 * Lightweight Canonical JSON IR validator. No third-party dependencies.
 * It validates parseability, required IR roots, PLAN cross-references, scene
 * runtime containers, asset bindings, traceability, and mandatory test paths.
 */
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const REQUIRED_IR = [
  'plan-index.json',
  'gameplay-ir.json',
  'scene-ir.json',
  'asset-ir.json',
  'test-ir.json',
  'traceability.json'
];
const REQUIRED_ROOTS = {
  'plan-index.json': ['source', 'requirements', 'non_goals', 'open_questions'],
  'gameplay-ir.json': ['source_refs', 'scope', 'map', 'economy', 'towers', 'enemies', 'waves', 'events', 'invariants', 'unresolved', 'non_goals'],
  'scene-ir.json': ['scene_id', 'source_refs', 'engine', 'root', 'nodes', 'path_strategy', 'runtime_containers', 'runtime_instances', 'events', 'data_bindings', 'collision_matrix', 'resources', 'asset_bindings', 'implementation_status', 'open_questions'],
  'asset-ir.json': ['style', 'style_revision', 'moodboard_refs', 'render_rules', 'assets', 'scene_visuals', 'placeholder_policy', 'open_questions'],
  'test-ir.json': ['source_refs', 'normal_loop', 'edge_cases', 'restart_cleanup', 'observables', 'evidence_required', 'blocked_conditions'],
  'traceability.json': ['source_mode', 'links', 'artifacts_without_plan']
};

function parseArgs(argv) {
  const result = {
    kitRoot: path.resolve(path.dirname(new URL(import.meta.url).pathname), '..'),
    projectRoot: process.cwd(),
    irDir: null,
    strict: false
  };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--kit-root') result.kitRoot = path.resolve(argv[++index] ?? '');
    else if (argument === '--project-root') result.projectRoot = path.resolve(argv[++index] ?? '');
    else if (argument === '--ir-dir') result.irDir = argv[++index] ?? null;
    else if (argument === '--strict') result.strict = true;
    else if (argument === '--help' || argument === '-h') {
      console.log('Usage: node tools/validate-ir.mjs [--kit-root <kit-root>] [--project-root <project-root>] [--ir-dir <ir-directory>] [--strict]');
      process.exit(0);
    } else throw new Error(`Unknown argument: ${argument}`);
  }
  result.irDir = path.resolve(result.projectRoot, result.irDir ?? 'ir');
  return result;
}

const errors = [];
const warnings = [];
function error(message) { errors.push(message); }
function warning(message) { warnings.push(message); }
function isObject(value) { return value !== null && typeof value === 'object' && !Array.isArray(value); }
function requireKeys(value, keys, label) {
  if (!isObject(value)) {
    error(`${label} must be a JSON object.`);
    return;
  }
  for (const key of keys) if (!(key in value)) error(`${label} is missing required field '${key}'.`);
}
function asArray(value, label, { nonEmpty = false } = {}) {
  if (!Array.isArray(value)) {
    error(`${label} must be an array.`);
    return [];
  }
  if (nonEmpty && value.length === 0) error(`${label} must not be empty.`);
  return value;
}
function readJson(filePath) {
  try {
    // UTF-8 BOM is a transport artifact, not part of a canonical JSON value.
    return JSON.parse(fs.readFileSync(filePath, 'utf8').replace(/^\uFEFF/, ''));
  } catch (cause) {
    error(`Invalid JSON: ${filePath}: ${cause.message}`);
    return null;
  }
}
function collectPlanRefs(value, label, output = []) {
  if (Array.isArray(value)) {
    value.forEach((entry, index) => collectPlanRefs(entry, `${label}[${index}]`, output));
  } else if (isObject(value)) {
    for (const [key, child] of Object.entries(value)) {
      if (key === 'source_refs' || key === 'plan_refs') {
        if (!Array.isArray(child) || child.length === 0) error(`${label}.${key} must be a non-empty PLAN-* array.`);
        else output.push({ label: `${label}.${key}`, refs: child });
      }
      collectPlanRefs(child, `${label}.${key}`, output);
    }
  }
  return output;
}
function idsFrom(items) {
  return new Set(asArray(items, 'ID collection').filter(isObject).map((item) => item.id).filter((id) => typeof id === 'string'));
}
function validateProjectJsonParseability(kitRoot) {
  const jsonDirectories = ['contracts', 'templates', 'knowledge/godot-rules'];
  for (const relativeDir of jsonDirectories) {
    const directory = path.join(kitRoot, relativeDir);
    if (!fs.existsSync(directory)) {
      if (relativeDir !== 'knowledge/godot-rules') error(`Required directory missing: ${directory}`);
      continue;
    }
    for (const name of fs.readdirSync(directory)) {
      if (name.endsWith('.json')) readJson(path.join(directory, name));
    }
  }
  const routing = path.join(kitRoot, 'godep-core', 'task-routing.json');
  if (!fs.existsSync(routing)) error(`Required routing file missing: ${routing}`);
  else readJson(routing);
}
function validatePlanIndex(plan) {
  requireKeys(plan, REQUIRED_ROOTS['plan-index.json'], 'plan-index.json');
  if (!isObject(plan?.source)) return new Set();
  if (plan.source.mode !== 'direct_session_injection') error('plan-index.json.source.mode must be direct_session_injection.');
  if (plan.source.immutable !== true) error('plan-index.json.source.immutable must be true.');
  if (typeof plan.source.title !== 'string' || plan.source.title.length === 0) error('plan-index.json.source.title must be non-empty.');
  const ids = new Set();
  for (const [index, requirement] of asArray(plan.requirements, 'plan-index.json.requirements').entries()) {
    requireKeys(requirement, ['id', 'source_ref', 'statement', 'mapping_status', 'notes'], `plan-index requirement ${index}`);
    if (!/^PLAN-\d{3,}$/.test(requirement?.id ?? '')) error(`plan-index requirement ${index} has invalid PLAN id.`);
    if (ids.has(requirement?.id)) error(`Duplicate plan id '${requirement?.id}'.`);
    ids.add(requirement?.id);
    if (typeof requirement?.source_ref !== 'string' || requirement.source_ref.trim() === '') error(`PLAN '${requirement?.id}' has empty source_ref.`);
  }
  return ids;
}
function validateScene(scene, knownPlans, assetIds, assetStatus, gameplayIds) {
  requireKeys(scene, REQUIRED_ROOTS['scene-ir.json'], 'scene-ir.json');
  const strategies = new Set(['fixed_waypoints', 'path2d', 'astar_grid', 'navigation_agent']);
  if (!strategies.has(scene?.path_strategy?.kind)) error(`scene-ir.json.path_strategy.kind must be one of ${[...strategies].join(', ')}.`);
  if (scene?.path_strategy?.kind === 'navigation_agent' && !scene.path_strategy.experimental_risk) warning('navigation_agent selected without an explicit Experimental risk statement.');
  const containers = new Set(asArray(scene?.runtime_containers, 'scene-ir.json.runtime_containers'));
  for (const [index, instance] of asArray(scene?.runtime_instances, 'scene-ir.json.runtime_instances').entries()) {
    requireKeys(instance, ['gameplay_object_id', 'source_refs', 'packed_scene', 'runtime_container', 'initialization_source'], `runtime instance ${index}`);
    if (!containers.has(instance?.runtime_container)) error(`Runtime instance '${instance?.gameplay_object_id}' targets missing container '${instance?.runtime_container}'.`);
    if (typeof instance?.packed_scene !== 'string' || instance.packed_scene === '') error(`Runtime instance '${instance?.gameplay_object_id}' has no PackedScene path.`);
  }
  for (const [index, event] of asArray(scene?.events, 'scene-ir.json.events').entries()) requireKeys(event, ['name', 'emitter', 'consumer', 'effect', 'source_refs'], `scene event ${index}`);
  for (const binding of asArray(scene?.asset_bindings, 'scene-ir.json.asset_bindings')) {
    if (!assetIds.has(binding?.asset_id)) error(`Scene asset binding references unknown asset '${binding?.asset_id}'.`);
    const status = assetStatus?.get(binding?.asset_id);
    if (status === 'planned' || status === 'blocked') warning(`Scene asset binding references asset '${binding?.asset_id}' with generation_status '${status}'; this asset is not yet accepted, the scene runs on placeholder or incomplete visual.`);
  }
  const mappings = asArray(scene?.gameplay_mappings, 'scene-ir.json.gameplay_mappings');
  const mapped = new Set(mappings.filter(isObject).map((entry) => entry.gameplay_object_id));
  for (const id of gameplayIds) if (!mapped.has(id)) error(`Gameplay object '${id}' has no scene/script/resource/not_applicable mapping.`);
  for (const mapping of mappings) {
    requireKeys(mapping, ['gameplay_object_id', 'source_refs', 'projection_type', 'target'], 'scene gameplay mapping');
    if (mapping?.projection_type === 'not_applicable' && !mapping.reason) warning(`Not-applicable mapping '${mapping?.gameplay_object_id}' should state a technical reason.`);
  }
  validatePlanLinks(scene, 'scene-ir.json', knownPlans);
}
function validatePlanLinks(document, label, knownPlans) {
  for (const reference of collectPlanRefs(document, label)) {
    for (const id of reference.refs) if (!knownPlans.has(id)) error(`${reference.label} references unknown plan '${id}'.`);
  }
}
function validateGameplay(gameplay, knownPlans) {
  requireKeys(gameplay, REQUIRED_ROOTS['gameplay-ir.json'], 'gameplay-ir.json');
  for (const invariant of asArray(gameplay?.invariants, 'gameplay-ir.json.invariants')) {
    const text = JSON.stringify(invariant);
    if (!text.includes('GameSession') && !text.includes('BuildSlot') && !text.includes('死亡') && !text.includes('波次')) warning(`Invariant '${invariant?.id ?? 'unknown'}' may not document a required tower-defense ownership or settlement rule.`);
  }
  validatePlanLinks(gameplay, 'gameplay-ir.json', knownPlans);
}
function validateAssets(assets, knownPlans) {
  requireKeys(assets, REQUIRED_ROOTS['asset-ir.json'], 'asset-ir.json');
  const ids = idsFrom(assets?.assets);
  const statusByAsset = new Map();
  for (const [index, asset] of asArray(assets?.assets, 'asset-ir.json.assets').entries()) {
    requireKeys(asset, ['id', 'source_refs', 'type', 'role', 'dimensions', 'transparent_background', 'states', 'layer', 'style_revision', 'generation_status', 'expected_path', 'dependencies', 'provenance'], `asset ${index}`);
    if (asset?.style_revision !== assets?.style_revision && asset?.generation_status !== 'needs_review') warning(`Asset '${asset?.id}' has a different style_revision and should be needs_review.`);
    statusByAsset.set(asset?.id, asset?.generation_status);
    if (asset?.replaces_placeholder && !ids.has(asset.replaces_placeholder)) error(`Asset '${asset?.id}' replaces_placeholder '${asset.replaces_placeholder}' but no such asset exists.`);
    if (asset?.replaces_placeholder && asset?.generation_status !== 'accepted' && asset?.generation_status !== 'needs_review') warning(`Asset '${asset?.id}' declares replaces_placeholder but generation_status is '${asset?.generation_status}', not accepted/needs_review.`);
  }
  const fallback = assets?.placeholder_policy?.fallback_asset_id;
  if (!ids.has(fallback)) error(`placeholder_policy fallback '${fallback}' does not identify an asset.`);
  if (assets?.placeholder_policy?.no_missing_assets !== true) error('placeholder_policy.no_missing_assets must be true.');
  validatePlanLinks(assets, 'asset-ir.json', knownPlans);
  return { ids, statusByAsset };
}
function validateTests(tests, knownPlans) {
  requireKeys(tests, REQUIRED_ROOTS['test-ir.json'], 'test-ir.json');
  const groups = [['normal_loop', 5], ['edge_cases', 4], ['restart_cleanup', 3]];
  for (const [name, minimum] of groups) {
    const cases = asArray(tests?.[name], `test-ir.json.${name}`, { nonEmpty: true });
    if (cases.length < minimum) error(`test-ir.json.${name} requires at least ${minimum} cases.`);
    for (const [index, test] of cases.entries()) requireKeys(test, ['id', 'source_refs', 'action', 'expected'], `${name} test ${index}`);
  }
  validatePlanLinks(tests, 'test-ir.json', knownPlans);
}
function validateTrace(trace, knownPlans, gameplayIds, scene, assetIds, tests) {
  requireKeys(trace, REQUIRED_ROOTS['traceability.json'], 'traceability.json');
  if (trace?.source_mode !== 'direct_session_injection') error('traceability.json.source_mode must be direct_session_injection.');
  const testIds = new Set(['normal_loop', 'edge_cases', 'restart_cleanup'].flatMap((key) => asArray(tests?.[key], `tests.${key}`).map((test) => test?.id)));
  for (const [index, link] of asArray(trace?.links, 'traceability.json.links').entries()) {
    requireKeys(link, ['plan_refs', 'gameplay_ids', 'scene_ids', 'asset_ids', 'test_ids', 'implementation_files', 'evidence'], `trace link ${index}`);
    for (const id of link?.plan_refs ?? []) if (!knownPlans.has(id)) error(`Trace link ${index} references unknown plan '${id}'.`);
    for (const id of link?.gameplay_ids ?? []) if (!gameplayIds.has(id)) error(`Trace link ${index} references unknown gameplay id '${id}'.`);
    for (const id of link?.scene_ids ?? []) if (id !== scene?.scene_id) error(`Trace link ${index} references unknown scene id '${id}'.`);
    for (const id of link?.asset_ids ?? []) if (!assetIds.has(id)) error(`Trace link ${index} references unknown asset id '${id}'.`);
    for (const id of link?.test_ids ?? []) if (!testIds.has(id)) error(`Trace link ${index} references unknown test id '${id}'.`);
  }
  for (const [index, artifact] of asArray(trace?.artifacts_without_plan, 'traceability.json.artifacts_without_plan').entries()) {
    requireKeys(artifact, ['path', 'technical_reason'], `artifact without plan ${index}`);
  }
}
function gameplayObjectIds(gameplay) {
  return new Set(['towers', 'enemies'].flatMap((key) => asArray(gameplay?.[key], `gameplay.${key}`).map((item) => item?.id)).filter(Boolean));
}
function gameplayTraceIds(gameplay) {
  return new Set(['scope', 'map', 'economy', 'towers', 'enemies', 'waves', 'events', 'invariants', 'unresolved', 'non_goals']
    .flatMap((key) => Array.isArray(gameplay?.[key]) ? gameplay[key] : [gameplay?.[key]])
    .filter(isObject).map((item) => item.id).filter(Boolean));
}

let argumentsParsed;
try {
  argumentsParsed = parseArgs(process.argv.slice(2));
} catch (cause) {
  console.error(`ERROR: ${cause.message}`);
  process.exit(2);
}
const { kitRoot, irDir, strict } = argumentsParsed;
validateProjectJsonParseability(kitRoot);
const documents = {};
for (const fileName of REQUIRED_IR) {
  const filePath = path.join(irDir, fileName);
  if (!fs.existsSync(filePath)) {
    error(`Required IR file missing: ${filePath}`);
    continue;
  }
  documents[fileName] = readJson(filePath);
}
if (Object.keys(documents).length === REQUIRED_IR.length && !errors.length) {
  const planIds = validatePlanIndex(documents['plan-index.json']);
  validateGameplay(documents['gameplay-ir.json'], planIds);
  const { ids: assetIds, statusByAsset: assetStatus } = validateAssets(documents['asset-ir.json'], planIds);
  validateScene(documents['scene-ir.json'], planIds, assetIds, assetStatus, gameplayObjectIds(documents['gameplay-ir.json']));
  validateTests(documents['test-ir.json'], planIds);
  validateTrace(documents['traceability.json'], planIds, gameplayTraceIds(documents['gameplay-ir.json']), documents['scene-ir.json'], assetIds, documents['test-ir.json']);
}
for (const message of warnings) console.warn(`WARNING: ${message}`);
for (const message of errors) console.error(`ERROR: ${message}`);
if (errors.length || (strict && warnings.length)) {
  console.error(`IR validation failed: ${errors.length} error(s), ${warnings.length} warning(s).`);
  process.exit(1);
}
console.log(`IR validation passed: ${irDir} (${warnings.length} warning(s)).`);
