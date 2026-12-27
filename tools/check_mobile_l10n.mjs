// Checks that every l10n.<key> used in the Flutter apps exists in both ARB files,
// and that English and Amharic ARB files have the same message keys.
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve('mobile');
const en = JSON.parse(fs.readFileSync(path.join(root, 'packages/efp_core/lib/l10n/app_en.arb'), 'utf8'));
const am = JSON.parse(fs.readFileSync(path.join(root, 'packages/efp_core/lib/l10n/app_am.arb'), 'utf8'));
const isMessage = (key) => !key.startsWith('@');
const enKeys = new Set(Object.keys(en).filter(isMessage));
const amKeys = new Set(Object.keys(am).filter(isMessage));

let problems = 0;
for (const key of enKeys) {
  if (!amKeys.has(key)) {
    console.error(`Missing in app_am.arb: ${key}`);
    problems++;
  }
}
for (const key of amKeys) {
  if (!enKeys.has(key)) {
    console.error(`Missing in app_en.arb: ${key}`);
    problems++;
  }
}

function walk(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      if (['build', '.dart_tool', 'generated', 'windows', 'linux', 'macos'].includes(entry.name)) return [];
      return walk(full);
    }
    return entry.isFile() && entry.name.endsWith('.dart') ? [full] : [];
  });
}

const used = new Map();
for (const file of walk(root)) {
  if (file.includes(`${path.sep}test${path.sep}`) || file.endsWith('app_localizations.dart') || file.includes('l10n/generated')) continue;
  const source = fs.readFileSync(file, 'utf8');
  for (const match of source.matchAll(/\bl10n\.([a-zA-Z][a-zA-Z0-9]*)/g)) {
    const key = match[1];
    if (['of', 'delegate', 'supportedLocales', 'localizationsDelegates'].includes(key)) continue;
    if (!used.has(key)) used.set(key, new Set());
    used.get(key).add(path.relative(root, file));
  }
}

for (const [key, files] of used) {
  if (!enKeys.has(key)) {
    console.error(`Unknown l10n key "${key}" used in: ${[...files].join(', ')}`);
    problems++;
  }
}

console.log(`ARB keys: en=${enKeys.size}, am=${amKeys.size}; Dart keys used: ${used.size}; problems: ${problems}`);
process.exit(problems === 0 ? 0 : 1);
