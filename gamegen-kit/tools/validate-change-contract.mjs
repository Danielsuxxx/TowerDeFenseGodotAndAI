#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const required = ['id', 'status', 'scope', 'risk_level', 'authoritative_modules', 'forbidden_changes', 'acceptance', 'verification'];
const statuses = new Set(['draft', 'approved', 'implemented', 'verified', 'blocked']);
const risks = new Set(['low', 'medium', 'high', 'critical']);
const scriptPattern = /^res:\/\/tests\/.+\.gd$/;

const contractPath = process.argv[2];
if (!contractPath) {
  console.error('Usage: node tools/validate-change-contract.mjs <contract.json>');
  process.exit(2);
}
let contract;
try {
  contract = JSON.parse(fs.readFileSync(contractPath, 'utf8').replace(/^\uFEFF/, ''));
} catch (error) {
  console.error(`ERROR: Invalid change contract: ${error.message}`);
  process.exit(1);
}
const errors = [];
for (const key of required) if (!(key in contract)) errors.push(`Missing '${key}'.`);
if (!/^CHANGE-\d{4}-\d{3,}$/.test(contract.id ?? '')) errors.push('id must match CHANGE-YYYY-NNN.');
if (!statuses.has(contract.status)) errors.push('status is invalid.');
if (!risks.has(contract.risk_level)) errors.push('risk_level is invalid.');
for (const key of ['authoritative_modules', 'acceptance']) if (!Array.isArray(contract[key]) || contract[key].length === 0) errors.push(`${key} must be a non-empty array.`);
const verification = contract.verification;
if (!verification || verification.deterministic !== true) errors.push('verification.deterministic must be true.');
if (!Number.isInteger(verification?.seed) || verification.seed < 0) errors.push('verification.seed must be a non-negative integer.');
for (const key of ['probe_scripts', 'regression_probes']) {
  if (!Array.isArray(verification?.[key]) || verification[key].length === 0) errors.push(`verification.${key} must be a non-empty array.`);
  else for (const script of verification[key]) if (!scriptPattern.test(script)) errors.push(`Invalid probe script '${script}'.`);
}
for (const message of errors) console.error(`ERROR: ${message}`);
if (errors.length) process.exit(1);
console.log(`CHANGE_CONTRACT_PASS: ${path.basename(contractPath)} (${contract.risk_level}).`);
