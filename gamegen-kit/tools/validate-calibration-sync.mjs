#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const args = process.argv.slice(2);
const projectRoot = path.resolve(args[0] ?? process.cwd());
const calibrationPath = path.resolve(projectRoot, args[1] ?? 'resources/calibration/scene-calibration.v1.json');
const layoutPath = path.resolve(projectRoot, args[2] ?? 'scripts/config/battlefield_layout.gd');
const metadataPath = path.resolve(projectRoot, args[3] ?? 'resources/assets/project-asset-metadata.seed.json');

const fail = (message) => {
  console.error(`CALIBRATION_SYNC_FAIL: ${message}`);
  process.exit(1);
};

const readJson = (targetPath) => JSON.parse(fs.readFileSync(targetPath, 'utf8').replace(/^\uFEFF/, ''));

const gdSource = fs.readFileSync(layoutPath, 'utf8').replace(/^\uFEFF/, '');
const calibration = readJson(calibrationPath);
const metadata = fs.existsSync(metadataPath) ? readJson(metadataPath) : null;

const extractConstBlock = (name) => {
  const startToken = `const ${name} :=`;
  const start = gdSource.indexOf(startToken);
  if (start < 0) fail(`Missing ${name} in ${path.basename(layoutPath)}`);
  const after = gdSource.slice(start + startToken.length);
  const nextConst = after.search(/\nconst\s+[A-Z0-9_]+\s*:=/);
  return (nextConst >= 0 ? after.slice(0, nextConst) : after).trim();
};

const extractBalanced = (text, startChar, endChar) => {
  const start = text.indexOf(startChar);
  if (start < 0) return null;
  let depth = 0;
  for (let i = start; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === startChar) depth += 1;
    if (ch === endChar) {
      depth -= 1;
      if (depth === 0) return text.slice(start, i + 1);
    }
  }
  return null;
};

const parseVector2Literal = (text) => {
  const match = text.match(/Vector2\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)/);
  if (!match) return null;
  return { x: Number(match[1]), y: Number(match[2]) };
};

const anchor = (() => {
  const literal = extractConstBlock('ANCHOR_POSITION');
  const parsed = parseVector2Literal(literal);
  if (!parsed) fail('Could not parse ANCHOR_POSITION');
  return parsed;
})();

const viewSize = (() => {
  const literal = extractConstBlock('VIEW_SIZE');
  const parsed = parseVector2Literal(literal);
  if (!parsed) fail('Could not parse VIEW_SIZE');
  return parsed;
})();

const parseVectorArray = (block) => {
  return [...block.matchAll(/Vector2\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)|ANCHOR_POSITION/g)].map((match) => {
    if (match[0] === 'ANCHOR_POSITION') return { ...anchor };
    return { x: Number(match[1]), y: Number(match[2]) };
  });
};

const slotCenters = (() => {
  const block = extractBalanced(extractConstBlock('SLOT_CENTERS'), '[', ']');
  if (!block) fail('Could not parse SLOT_CENTERS block');
  return parseVectorArray(block);
})();

const parseTopLevelArrays = (block) => {
  const arrays = [];
  let depth = 0;
  let start = -1;
  for (let i = 0; i < block.length; i += 1) {
    const ch = block[i];
    if (ch === '[') {
      depth += 1;
      if (depth === 2) start = i;
    } else if (ch === ']') {
      if (depth === 2 && start >= 0) arrays.push(block.slice(start, i + 1));
      depth -= 1;
    }
  }
  return arrays;
};

const enemyRoutes = (() => {
  const block = extractBalanced(extractConstBlock('ENEMY_ROUTES'), '[', ']');
  if (!block) fail('Could not parse ENEMY_ROUTES block');
  return parseTopLevelArrays(block).map((routeBlock) => parseVectorArray(routeBlock));
})();

const approachPathRoutes = (() => {
  const block = extractConstBlock('APPROACH_PATHS');
  const pointBlocks = [...block.matchAll(/"points":\s*(\[[\s\S]*?\])/g)].map((match) => match[1]);
  if (pointBlocks.length === 0) fail('Could not parse APPROACH_PATHS points');
  return pointBlocks.map((routeBlock) => parseVectorArray(routeBlock));
})();

const comparePoint = (label, actual, expected) => {
  if (actual.x !== expected.x || actual.y !== expected.y) {
    fail(`${label} mismatch: layout(${actual.x},${actual.y}) != calibration(${expected.x},${expected.y})`);
  }
};

if (calibration.coordinate_space?.width !== viewSize.x || calibration.coordinate_space?.height !== viewSize.y) {
  fail(`VIEW_SIZE ${viewSize.x}x${viewSize.y} does not match calibration canvas ${calibration.coordinate_space?.width}x${calibration.coordinate_space?.height}`);
}

const calibrationSlots = calibration.world_calibration?.slots ?? [];
if (slotCenters.length !== calibrationSlots.length) {
  fail(`Slot count mismatch: layout=${slotCenters.length}, calibration=${calibrationSlots.length}`);
}
slotCenters.forEach((slot, index) => comparePoint(`slot ${index + 1}`, slot, calibrationSlots[index]));

const calibrationRoutes = calibration.world_calibration?.routes ?? [];
if (enemyRoutes.length !== calibrationRoutes.length) {
  fail(`Route count mismatch: layout=${enemyRoutes.length}, calibration=${calibrationRoutes.length}`);
}
if (approachPathRoutes.length !== calibrationRoutes.length) {
  fail(`Approach path count mismatch: layout=${approachPathRoutes.length}, calibration=${calibrationRoutes.length}`);
}

calibrationRoutes.forEach((route, routeIndex) => {
  const expected = route.points ?? [];
  const enemyRoute = enemyRoutes[routeIndex] ?? [];
  const approachRoute = approachPathRoutes[routeIndex] ?? [];
  if (enemyRoute.length !== expected.length) {
    fail(`Enemy route ${route.id} point count mismatch: layout=${enemyRoute.length}, calibration=${expected.length}`);
  }
  if (approachRoute.length !== expected.length) {
    fail(`Approach route ${route.id} point count mismatch: layout=${approachRoute.length}, calibration=${expected.length}`);
  }
  expected.forEach((point, pointIndex) => {
    comparePoint(`${route.id} enemy point ${pointIndex + 1}`, enemyRoute[pointIndex], point);
    comparePoint(`${route.id} approach point ${pointIndex + 1}`, approachRoute[pointIndex], point);
  });
});

const calibrationAnchors = calibration.world_calibration?.anchors ?? [];
if (calibrationAnchors.length !== 1) {
  fail(`Expected exactly 1 anchor in calibration, found ${calibrationAnchors.length}`);
}
comparePoint('anchor', anchor, calibrationAnchors[0]);

const knownCalibrationIds = new Set([
  ...calibrationSlots.map((entry) => entry.id),
  ...calibrationRoutes.flatMap((route) => (route.points ?? []).map((point) => point.id)),
  ...calibrationAnchors.map((entry) => entry.id),
  ...(calibration.hud_calibration?.labels ?? []).map((entry) => entry.id)
]);

if (metadata) {
  for (const asset of metadata.assets ?? []) {
    for (const ref of asset.calibration_refs ?? []) {
      if (!knownCalibrationIds.has(ref)) fail(`Unknown calibration ref ${ref} in asset ${asset.asset_id}`);
    }
  }
}

console.log(`CALIBRATION_SYNC_PASS: ${path.relative(projectRoot, calibrationPath)}`);
