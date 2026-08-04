#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const args = process.argv.slice(2);
const projectRoot = path.resolve(args[0] ?? process.cwd());
const sceneIrPath = path.resolve(projectRoot, args[1] ?? 'ir/scene-ir.json');
const metadataPath = path.resolve(projectRoot, args[2] ?? 'resources/assets/project-asset-metadata.seed.json');
const assetIrPath = path.resolve(projectRoot, args[3] ?? 'ir/asset-ir.json');

const fail = (message) => {
  console.error(`BINDING_SYNC_FAIL: ${message}`);
  process.exit(1);
};

const readJson = (targetPath) => JSON.parse(fs.readFileSync(targetPath, 'utf8').replace(/^\uFEFF/, ''));

const sceneIr = readJson(sceneIrPath);
const metadata = readJson(metadataPath);
const assetIr = readJson(assetIrPath);

const sceneBindings = sceneIr.asset_bindings ?? [];
const metadataAssets = metadata.assets ?? [];
const assetIrAssets = assetIr.assets ?? [];

const metadataById = new Map(metadataAssets.map((asset) => [asset.asset_id, asset]));
const assetIrById = new Map(assetIrAssets.map((asset) => [asset.id, asset]));

for (const binding of sceneBindings) {
  const assetId = binding.asset_id;
  if (!metadataById.has(assetId) && !assetIrById.has(assetId)) {
    fail(`scene-ir asset binding references unknown asset_id ${assetId}`);
  }
}

for (const asset of metadataAssets) {
  const assetId = asset.asset_id;
  const bindingTargets = asset.binding_targets ?? [];
  const mirroredSceneBinding = sceneBindings.find((entry) => entry.asset_id === assetId);
  const irRecord = assetIrById.get(assetId);
  const status = String(asset.status ?? '');
  const isActiveBindingCandidate = Boolean(mirroredSceneBinding) || status === 'accepted' || status === 'generated' || status === 'needs_review';

  if (!irRecord && isActiveBindingCandidate) {
    fail(`metadata asset ${assetId} has no matching ir/asset-ir.json record`);
  }
  if (!irRecord) continue;

  if (irRecord.style_revision && asset.style_revision && irRecord.style_revision !== asset.style_revision) {
    fail(`style revision drift for ${assetId}: metadata=${asset.style_revision}, asset-ir=${irRecord.style_revision}`);
  }

  const hasRuntimeConsumer = bindingTargets.length > 0;
  if (hasRuntimeConsumer && !mirroredSceneBinding) {
    fail(`metadata asset ${assetId} declares runtime binding targets but scene-ir has no asset_bindings entry`);
  }

  for (const target of bindingTargets) {
    const consumer = String(target.consumer ?? '');
    if (!consumer.startsWith('res://')) {
      fail(`metadata asset ${assetId} has non-res:// consumer ${consumer}`);
    }
  }

  if (irRecord.fillback_binding) {
    const matchesFillback = bindingTargets.some((target) => String(target.binding_id) === String(irRecord.fillback_binding));
    if (!matchesFillback) {
      fail(`asset-ir fillback_binding ${irRecord.fillback_binding} for ${assetId} is not present in metadata binding_targets`);
    }
  }

  if (asset.expected_runtime_path && irRecord.expected_path && asset.expected_runtime_path !== irRecord.expected_path) {
    fail(`runtime path drift for ${assetId}: metadata=${asset.expected_runtime_path}, asset-ir=${irRecord.expected_path}`);
  }
}

for (const binding of sceneBindings) {
  const assetId = binding.asset_id;
  const metadataRecord = metadataById.get(assetId);
  const irRecord = assetIrById.get(assetId);

  if (metadataRecord) {
    const hasMatchingConsumer = (metadataRecord.binding_targets ?? []).some((target) => {
      const consumer = String(target.consumer ?? '');
      const usage = String(target.usage ?? '');
      const sceneConsumer = String(binding.consumer ?? '');
      return sceneConsumer.includes(path.basename(consumer)) || sceneConsumer.includes(usage) || sceneConsumer.includes(assetId);
    });

    if (!hasMatchingConsumer && assetId !== 'ASSET-PLACEHOLDER-DEBUG') {
      fail(`scene-ir binding consumer for ${assetId} does not appear to correspond to any metadata binding_target`);
    }
  } else if (irRecord?.generation_status === 'accepted') {
    fail(`accepted asset ${assetId} appears in scene-ir bindings but has no metadata record`);
  }
}

console.log(`BINDING_SYNC_PASS: ${path.relative(projectRoot, sceneIrPath)}`);
