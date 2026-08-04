#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const [configArgument, projectArgument] = process.argv.slice(2);
if (!configArgument) {
  console.error('Usage: node tools/validate-module-boundaries.mjs <boundary-config.json> [project-root]');
  process.exit(2);
}
const projectRoot = path.resolve(projectArgument ?? process.cwd());
const configPath = path.resolve(projectRoot, configArgument);
let config;
try {
  config = JSON.parse(fs.readFileSync(configPath, 'utf8').replace(/^\uFEFF/, ''));
} catch (error) {
  console.error(`ERROR: Invalid boundary config: ${error.message}`);
  process.exit(1);
}
const errors = [];
for (const rule of config.rules ?? []) {
  const sourcePath = path.resolve(projectRoot, rule.file);
  if (!fs.existsSync(sourcePath)) {
    errors.push(`Missing module '${rule.file}'.`);
    continue;
  }
  const text = fs.readFileSync(sourcePath, 'utf8');
  const lineCount = text.split(/\r?\n/).length;
  if (Number.isInteger(rule.max_lines) && lineCount > rule.max_lines) errors.push(`${rule.file} has ${lineCount} lines; budget is ${rule.max_lines}.`);
  const dependencies = [...text.matchAll(/(?:preload|load)\(\s*["'](res:\/\/[^"']+)["']\s*\)/g)].map((match) => match[1]);
  for (const forbidden of rule.forbidden_dependencies ?? []) {
    if (dependencies.some((dependency) => dependency.startsWith(forbidden))) errors.push(`${rule.file} imports forbidden dependency '${forbidden}'.`);
  }
  if (Array.isArray(rule.allowed_dependencies)) {
    for (const dependency of dependencies) {
      if (!rule.allowed_dependencies.some((allowed) => dependency.startsWith(allowed))) errors.push(`${rule.file} imports dependency outside its boundary: '${dependency}'.`);
    }
  }
}
for (const error of errors) console.error(`ERROR: ${error}`);
if (errors.length) process.exit(1);
console.log(`MODULE_BOUNDARIES_PASS: ${path.basename(configPath)}`);
