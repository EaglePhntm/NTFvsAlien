/**
 * Build an opt-in TGUI bundle that includes the adult module interfaces.
 *
 * The adult interfaces live under modular_ntf_nsfw/tgui/interfaces and the
 * adult chat filter lives in modular_ntf_nsfw/tgui/panel/chat/constants.ts.
 * They are copied into the normal source folders only for the duration of the
 * build, then restored. The resulting bundles are written to the module so
 * they can never be served by the non-adult base.
 */
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const tguiDir = path.resolve(__dirname, '..', '..', 'tgui');
const repoRoot = path.resolve(tguiDir, '..');
const moduleDir = path.resolve(__dirname, '..');
const sourceDir = path.join(moduleDir, 'tgui', 'interfaces');
const targetDir = path.join(tguiDir, 'packages', 'tgui', 'interfaces');
const outputDir = path.join(moduleDir, 'tgui', 'public');
const yarn = path.join(tguiDir, '.yarn', 'releases', 'yarn-4.9.1.cjs');
const interfaces = ['MobInteraction.tsx', 'GenitalMenu.tsx', 'SexPrefs.tsx'];
const playerPreferencesOverlays = [
  'BackgroundInformation.tsx',
  'CharacterCustomization.tsx',
  'JobPreferences.tsx',
  'Types.ts',
  'index.tsx',
];
const overlays = [
  {
    source: path.join(moduleDir, 'tgui', 'panel', 'chat', 'constants.ts'),
    target: path.join(tguiDir, 'packages', 'tgui-panel', 'chat', 'constants.ts'),
  },
  ...playerPreferencesOverlays.map((file) => ({
    // Restore the adult character-creator data, genital rows, preview modes,
    // NSFW profile picture field, and other adult PlayerPreferences widgets.
    source: path.join(
      moduleDir,
      'tgui',
      'overrides',
      'PlayerPreferences',
      file,
    ),
    target: path.join(
      tguiDir,
      'packages',
      'tgui',
      'interfaces',
      'PlayerPreferences',
      file,
    ),
  })),
];

for (const interfaceFile of interfaces) {
  const sourcePath = path.join(sourceDir, interfaceFile);
  const targetPath = path.join(targetDir, interfaceFile);
  if (!fs.existsSync(sourcePath)) {
    console.error(`Missing module interface: ${sourcePath}`);
    process.exit(1);
  }
  if (fs.existsSync(targetPath)) {
    console.error(
      `Refusing to overwrite an existing base interface: ${targetPath}`,
    );
    process.exit(1);
  }
}

for (const overlay of overlays) {
  if (!fs.existsSync(overlay.source)) {
    console.error(`Missing module overlay: ${overlay.source}`);
    process.exit(1);
  }
  if (!fs.existsSync(overlay.target)) {
    console.error(`Missing base overlay target: ${overlay.target}`);
    process.exit(1);
  }
}

fs.mkdirSync(outputDir, { recursive: true });
const originalOverlays = new Map();
try {
  for (const interfaceFile of interfaces) {
    fs.copyFileSync(
      path.join(sourceDir, interfaceFile),
      path.join(targetDir, interfaceFile),
    );
  }
  for (const overlay of overlays) {
    const { atime, mtime } = fs.statSync(overlay.target);
    originalOverlays.set(overlay.target, {
      contents: fs.readFileSync(overlay.target),
      atime,
      mtime,
    });
    fs.copyFileSync(overlay.source, overlay.target);
  }

  const nsfwCacheDir = path.join(tguiDir, '.yarn', 'rspack-nsfw');
  fs.rmSync(nsfwCacheDir, { recursive: true, force: true });
  const result = spawnSync(process.execPath, [yarn, 'rspack', 'build'], {
    cwd: tguiDir,
    stdio: 'inherit',
    env: {
      ...process.env,
      TGUI_OUTPUT_DIR: outputDir,
      TGUI_CACHE_DIR: nsfwCacheDir,
    },
  });
  if (result.status !== 0) {
    process.exitCode = result.status || 1;
  }

  // The module serves the main tgui and chat-panel bundles; keep the output minimal.
  for (const extra of [
    'tgui-say.bundle.js',
    'tgui-say.bundle.css',
  ]) {
    const target = path.join(outputDir, extra);
    if (fs.existsSync(target)) {
      fs.rmSync(target);
    }
  }
} finally {
  for (const interfaceFile of interfaces) {
    const targetPath = path.join(targetDir, interfaceFile);
    if (fs.existsSync(targetPath)) {
      fs.rmSync(targetPath);
    }
  }
  for (const [targetPath, original] of originalOverlays) {
    fs.writeFileSync(targetPath, original.contents);
    // Otherwise the sources look newer than the bundles, and the next build starts over.
    fs.utimesSync(targetPath, original.atime, original.mtime);
  }
}
