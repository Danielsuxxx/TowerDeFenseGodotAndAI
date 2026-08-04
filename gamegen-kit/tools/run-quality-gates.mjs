#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { spawnSync } from 'node:child_process';

const args = process.argv.slice(2);
const valueAfter = (flag) => args.includes(flag) ? args[args.indexOf(flag) + 1] : null;
const kitRoot = path.resolve(valueAfter('--kit-root') ?? path.join(path.dirname(new URL(import.meta.url).pathname), '..'));
const projectRoot = path.resolve(valueAfter('--project-root') ?? process.cwd());
const contractPath = valueAfter('--contract');
const godot = valueAfter('--godot');
const mainScene = valueAfter('--main-scene') ?? 'res://scenes/main.tscn';
const probeTimeoutMs = Number(valueAfter('--probe-timeout-ms') ?? '120000');
if (!contractPath || !godot) {
  console.error('Usage: node tools/run-quality-gates.mjs --project-root <dir> --contract <contract.json> --godot <godot-console.exe> [--kit-root <dir>] [--main-scene <res://...>] [--probe-timeout-ms <ms>]');
  process.exit(2);
}
const logRoot = path.join(projectRoot, 'logs', 'quality-gates');
fs.mkdirSync(logRoot, { recursive: true });

const safeName = (label) => label.replace(/[^a-zA-Z0-9._-]+/g, '_');
const run = (label, command, commandArgs, options = {}) => {
  const stdoutPath = path.join(logRoot, `${safeName(label)}.stdout.log`);
  const stderrPath = path.join(logRoot, `${safeName(label)}.stderr.log`);
  const result = spawnSync(command, commandArgs, {
    cwd: projectRoot,
    stdio: 'pipe',
    shell: false,
    encoding: 'utf8',
    timeout: options.timeout ?? 0
  });
  fs.writeFileSync(stdoutPath, result.stdout ?? '', 'utf8');
  fs.writeFileSync(stderrPath, result.stderr ?? '', 'utf8');
  if (result.stdout) process.stdout.write(result.stdout);
  if (result.stderr) process.stderr.write(result.stderr);
  if (result.error && result.error.code === 'ETIMEDOUT') {
    console.error(`QUALITY_GATES_TIMEOUT: ${label}`);
    console.error(`stdout: ${stdoutPath}`);
    console.error(`stderr: ${stderrPath}`);
    process.exit(124);
  }
  if (result.status !== 0) {
    console.error(`QUALITY_GATES_FAIL: ${label}`);
    console.error(`stdout: ${stdoutPath}`);
    console.error(`stderr: ${stderrPath}`);
    process.exit(result.status ?? 1);
  }
};
run('validate_ir', process.execPath, [path.join(kitRoot, 'tools', 'validate-ir.mjs'), '--kit-root', kitRoot, '--project-root', projectRoot, '--ir-dir', 'ir']);
run('validate_change_contract', process.execPath, [path.join(kitRoot, 'tools', 'validate-change-contract.mjs'), path.resolve(projectRoot, contractPath)]);
const boundaries = path.join(projectRoot, 'resources', 'architecture', 'module-boundaries.json');
if (fs.existsSync(boundaries)) run('validate_module_boundaries', process.execPath, [path.join(kitRoot, 'tools', 'validate-module-boundaries.mjs'), path.relative(projectRoot, boundaries), projectRoot]);
const calibration = path.join(projectRoot, 'resources', 'calibration', 'scene-calibration.v1.json');
if (fs.existsSync(calibration)) run('validate_calibration_sync', process.execPath, [path.join(kitRoot, 'tools', 'validate-calibration-sync.mjs'), projectRoot]);
const sceneIr = path.join(projectRoot, 'ir', 'scene-ir.json');
const metadata = path.join(projectRoot, 'resources', 'assets', 'project-asset-metadata.seed.json');
const assetIr = path.join(projectRoot, 'ir', 'asset-ir.json');
if (fs.existsSync(sceneIr) && fs.existsSync(metadata) && fs.existsSync(assetIr)) run('validate_binding_sync', process.execPath, [path.join(kitRoot, 'tools', 'validate-binding-sync.mjs'), projectRoot]);
const contract = JSON.parse(fs.readFileSync(path.resolve(projectRoot, contractPath), 'utf8').replace(/^\uFEFF/, ''));
const scripts = [...new Set([...contract.verification.probe_scripts, ...contract.verification.regression_probes])];
run('scene_parse_gate', godot, ['--headless', '--path', projectRoot, '--quit-after', '1', mainScene], { timeout: probeTimeoutMs });
for (const script of scripts) run(`probe_${path.basename(script, path.extname(script))}`, godot, ['--headless', '--path', projectRoot, '--script', script], { timeout: probeTimeoutMs });
console.log(`QUALITY_GATES_PASS: ${contract.id}`);
