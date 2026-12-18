#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, '..');
const VERSION_FILE = path.join(ROOT, 'VERSION.json');

const WEB_SRC_DIR = path.join(ROOT, '01-PWA-Web-App');
const WEB_MIRROR_DIRS = [
  path.join(ROOT, '02-Windows-EXE-Desktop', 'app'),
  path.join(ROOT, '03-iOS-IPA-App', 'capacitor-ios', 'www'),
  path.join(ROOT, '04-Android-APK-App', 'www'),
];

const SUB_WORKFLOWS = [
  '03-iOS-IPA-App/capacitor-ios/.github/workflows/build-ios-ipa-v6.0.0.yml',
  '03-iOS-IPA-App/native-swift-coremidi/.github/workflows/build-native-swift-ipa-v6.0.0.yml',
  '04-Android-APK-App/.github/workflows/build-android-apk-v6.0.0.yml',
  '05-DAW-VST3-Plugin/.github/workflows/build-vst3-plugin-v6.0.0.yml',
];

function readVersionJson() {
  const data = JSON.parse(fs.readFileSync(VERSION_FILE, 'utf8'));
  const major = Number(data.major);
  const minor = Number(data.minor);
  const patch = Number(data.patch);
  const build = Number(data.build);
  if (![major, minor, patch, build].every(Number.isInteger) || major < 0 || minor < 0 || patch < 0 || build < 1) {
    throw new Error(`Invalid VERSION.json values: ${JSON.stringify(data)}`);
  }
  return { major, minor, patch, build };
}

function writeVersionJson(ver) {
  fs.writeFileSync(
    VERSION_FILE,
    JSON.stringify({ major: ver.major, minor: ver.minor, patch: ver.patch, build: ver.build }, null, 2) + '\n',
    'utf8'
  );
}

function formatVer(ver) {
  const semver = `${ver.major}.${ver.minor}.${ver.patch}`;
  const tag = `v${semver}`;
  const swTag = `v${ver.major}-${ver.minor}-${ver.patch}`;
  return { ...ver, semver, tag, swTag, buildStr: String(ver.build) };
}

function sha256File(filePath) {
  const hash = crypto.createHash('sha256');
  hash.update(fs.readFileSync(filePath));
  return hash.digest('hex').toUpperCase();
}

function getMaxGitTagPatch(major, minor) {
  let maxPatch = -1;
  try {
    const out = execFileSync('git', ['tag', '-l', `v${major}.${minor}.*`], {
      cwd: ROOT,
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
    });
    for (const line of out.split(/\r?\n/)) {
      const m = line.trim().match(new RegExp(`^v${major}\\.${minor}\\.(\\d+)$`));
      if (m) maxPatch = Math.max(maxPatch, Number(m[1]));
    }
  } catch (_) {}
  return maxPatch;
}

function sleepSyncMs(ms) {
  Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);
}

/**
 * Copies srcPath to dstPath safely on Windows by skipping identical files
 * and retrying transient NTFS/Defender lock errors (UNKNOWN, EBUSY, EPERM, EACCES).
 */
function safeCopyFile(srcPath, dstPath) {
  const srcBuf = fs.readFileSync(srcPath);
  if (fs.existsSync(dstPath)) {
    try {
      const dstBuf = fs.readFileSync(dstPath);
      if (Buffer.compare(srcBuf, dstBuf) === 0) return;
    } catch (_) {}
  }
  fs.mkdirSync(path.dirname(dstPath), { recursive: true });
  const retryCodes = new Set(['UNKNOWN', 'EBUSY', 'EPERM', 'EACCES']);
  for (let attempt = 1; attempt <= 5; attempt++) {
    try {
      fs.writeFileSync(dstPath, srcBuf);
      return;
    } catch (err) {
      if (attempt < 5 && err && retryCodes.has(err.code)) {
        sleepSyncMs(120 * attempt);
        continue;
      }
      throw err;
    }
  }
}

function copyDirRecursive(srcDir, dstDir) {
  fs.mkdirSync(dstDir, { recursive: true });
  for (const entry of fs.readdirSync(srcDir, { withFileTypes: true })) {
    const srcPath = path.join(srcDir, entry.name);
    const dstPath = path.join(dstDir, entry.name);
    if (entry.isDirectory()) {
      copyDirRecursive(srcPath, dstPath);
    } else if (entry.isFile()) {
      safeCopyFile(srcPath, dstPath);
    }
  }
}

function mirrorWebAssets() {
  const indexSrc = path.join(WEB_SRC_DIR, 'index.html');
  const manifestSrc = path.join(WEB_SRC_DIR, 'manifest.json');
  const iconsSrc = path.join(WEB_SRC_DIR, 'icons');

  for (const dst of WEB_MIRROR_DIRS) {
    fs.mkdirSync(dst, { recursive: true });
    safeCopyFile(indexSrc, path.join(dst, 'index.html'));
    safeCopyFile(manifestSrc, path.join(dst, 'manifest.json'));
    if (fs.existsSync(iconsSrc)) {
      copyDirRecursive(iconsSrc, path.join(dst, 'icons'));
    }
  }
}

function updateTextFile(relPath, replacerFn) {
  const absPath = path.join(ROOT, relPath);
  const before = fs.readFileSync(absPath, 'utf8');
  const eol = before.includes('\r\n') ? '\r\n' : '\n';
  const normalized = before.replace(/\r\n/g, '\n');
  const after = replacerFn(normalized);
  if (after === null) {
    throw new Error(`Expected version pattern missing in ${relPath}`);
  }
  const finalText = eol === '\r\n' ? after.replace(/\n/g, '\r\n') : after;
  if (finalText !== before) {
    fs.writeFileSync(absPath, finalText, 'utf8');
  }
}

function updateJsonVersion(relPath, mutator) {
  const absPath = path.join(ROOT, relPath);
  const before = fs.readFileSync(absPath, 'utf8');
  const eol = before.includes('\r\n') ? '\r\n' : '\n';
  const obj = JSON.parse(before);
  mutator(obj);
  const after = JSON.stringify(obj, null, 2).replace(/\n/g, eol) + eol;
  if (after !== before) {
    fs.writeFileSync(absPath, after, 'utf8');
  }
}

function syncAllFiles(verInfo) {
  const { tag, semver, swTag, buildStr } = verInfo;

  // 1. 01-PWA-Web-App/index.html
  updateTextFile('01-PWA-Web-App/index.html', (txt) => {
    const titleRe = /<title>Sanctuary Keys 88 v\d+\.\d+\.\d+\s*—\s*Worship Keys Workstation<\/title>/;
    const badgeRe = /(<div class="brand-title">Sanctuary Keys 88 <span class="v4-badge">)v\d+\.\d+\.\d+(<\/span><\/div>)/;
    if (!titleRe.test(txt) || !badgeRe.test(txt)) return null;
    return txt
      .replace(titleRe, `<title>Sanctuary Keys 88 ${tag} — Worship Keys Workstation</title>`)
      .replace(badgeRe, `$1${tag}$2`);
  });

  // 2. 01-PWA-Web-App/manifest.json
  updateJsonVersion('01-PWA-Web-App/manifest.json', (m) => {
    m.name = `Sanctuary Keys 88 ${tag}`;
    if (typeof m.description === 'string') {
      m.description = m.description.replace(/Sanctuary Keys 88 v\d+\.\d+\.\d+/g, `Sanctuary Keys 88 ${tag}`);
    }
  });

  // 3. 01-PWA-Web-App/sw.js
  updateTextFile('01-PWA-Web-App/sw.js', (txt) => {
    const re = /const CACHE_NAME = 'sanctuary-keys-88-[^']+';/;
    if (!re.test(txt)) return null;
    return txt.replace(re, `const CACHE_NAME = 'sanctuary-keys-88-${swTag}';`);
  });

  // 4-6. Node package.json files
  for (const rel of [
    '02-Windows-EXE-Desktop/package.json',
    '03-iOS-IPA-App/capacitor-ios/package.json',
    '04-Android-APK-App/package.json',
  ]) {
    updateJsonVersion(rel, (pkg) => {
      pkg.version = semver;
    });
  }

  // 7. Native Swift XcodeGen project.yml
  updateTextFile('03-iOS-IPA-App/native-swift-coremidi/project.yml', (txt) => {
    const mktRe = /MARKETING_VERSION:\s*"[^"]+"/;
    const curRe = /CURRENT_PROJECT_VERSION:\s*"[^"]+"/;
    if (!mktRe.test(txt) || !curRe.test(txt)) return null;
    return txt
      .replace(mktRe, `MARKETING_VERSION: "${semver}"`)
      .replace(curRe, `CURRENT_PROJECT_VERSION: "${buildStr}"`);
  });

  // 8. Native Swift Info.plist
  updateTextFile('03-iOS-IPA-App/native-swift-coremidi/Resources/Info.plist', (txt) => {
    const shortRe = /(<key>CFBundleShortVersionString<\/key>\s*<string>)[^<]+(<\/string>)/;
    const bundleRe = /(<key>CFBundleVersion<\/key>\s*<string>)[^<]+(<\/string>)/;
    if (!shortRe.test(txt) || !bundleRe.test(txt)) return null;
    return txt
      .replace(shortRe, `$1${semver}$2`)
      .replace(bundleRe, `$1${buildStr}$2`);
  });

  // 9. DAW VST3 CMakeLists.txt
  updateTextFile('05-DAW-VST3-Plugin/CMakeLists.txt', (txt) => {
    const re = /project\(SanctuaryKeys88FX VERSION \d+\.\d+\.\d+\)/;
    if (!re.test(txt)) return null;
    return txt.replace(re, `project(SanctuaryKeys88FX VERSION ${semver})`);
  });

  // 10. Standalone sub-workflows env defaults
  for (const rel of SUB_WORKFLOWS) {
    updateTextFile(rel, (txt) => {
      const rvRe = /(RELEASE_VERSION:\s*)"[^"]+"/;
      const rsRe = /(RELEASE_SEMVER:\s*)"[^"]+"/;
      const bnRe = /(BUILD_NUMBER:\s*)"[^"]+"/;
      if (!rvRe.test(txt) || !rsRe.test(txt) || !bnRe.test(txt)) return null;
      let next = txt
        .replace(rvRe, `$1"${tag}"`)
        .replace(rsRe, `$1"${semver}"`)
        .replace(bnRe, `$1"${buildStr}"`);
      next = next.replace(/(release_version:[\s\S]*?default:\s*)"[^"]+"/, `$1"${tag}"`);
      return next;
    });
  }

  // 11. Mirror synced web assets to desktop & mobile wrappers
  mirrorWebAssets();
}

function checkAllFiles(verInfo) {
  const errors = [];
  const { tag, semver, swTag, buildStr } = verInfo;
  const read = (rel) => fs.readFileSync(path.join(ROOT, rel), 'utf8');

  const html = read('01-PWA-Web-App/index.html');
  if (!html.includes(`<title>Sanctuary Keys 88 ${tag} — Worship Keys Workstation</title>`)) {
    errors.push(`01-PWA-Web-App/index.html <title> does not match ${tag}`);
  }
  if (!html.includes(`<span class="v4-badge">${tag}</span>`)) {
    errors.push(`01-PWA-Web-App/index.html badge does not match ${tag}`);
  }

  const manifest = JSON.parse(read('01-PWA-Web-App/manifest.json'));
  if (manifest.name !== `Sanctuary Keys 88 ${tag}`) {
    errors.push(`01-PWA-Web-App/manifest.json name (${manifest.name}) != Sanctuary Keys 88 ${tag}`);
  }

  const sw = read('01-PWA-Web-App/sw.js');
  if (!sw.includes(`const CACHE_NAME = 'sanctuary-keys-88-${swTag}';`)) {
    errors.push(`01-PWA-Web-App/sw.js CACHE_NAME does not match sanctuary-keys-88-${swTag}`);
  }

  for (const rel of [
    '02-Windows-EXE-Desktop/package.json',
    '03-iOS-IPA-App/capacitor-ios/package.json',
    '04-Android-APK-App/package.json',
  ]) {
    const pkg = JSON.parse(read(rel));
    if (pkg.version !== semver) {
      errors.push(`${rel} version (${pkg.version}) != ${semver}`);
    }
  }

  const proj = read('03-iOS-IPA-App/native-swift-coremidi/project.yml');
  if (!proj.includes(`MARKETING_VERSION: "${semver}"`) || !proj.includes(`CURRENT_PROJECT_VERSION: "${buildStr}"`)) {
    errors.push(`project.yml version/build != ${semver} (${buildStr})`);
  }

  const plist = read('03-iOS-IPA-App/native-swift-coremidi/Resources/Info.plist');
  if (
    !new RegExp(`<key>CFBundleShortVersionString<\\/key>\\s*<string>${semver.replace(/\./g, '\\.')}<\\/string>`).test(plist) ||
    !new RegExp(`<key>CFBundleVersion<\\/key>\\s*<string>${buildStr}<\\/string>`).test(plist)
  ) {
    errors.push(`Info.plist version/build != ${semver} (${buildStr})`);
  }

  const cmake = read('05-DAW-VST3-Plugin/CMakeLists.txt');
  if (!cmake.includes(`project(SanctuaryKeys88FX VERSION ${semver})`)) {
    errors.push(`CMakeLists.txt VERSION != ${semver}`);
  }

  for (const rel of SUB_WORKFLOWS) {
    const wf = read(rel);
    if (!wf.includes(`RELEASE_VERSION: "${tag}"`) || !wf.includes(`BUILD_NUMBER: "${buildStr}"`)) {
      errors.push(`${rel} RELEASE_VERSION/BUILD_NUMBER != ${tag} (${buildStr})`);
    }
  }

  const expectedHash = sha256File(path.join(WEB_SRC_DIR, 'index.html'));
  for (const dst of WEB_MIRROR_DIRS) {
    const mirrorHtml = path.join(dst, 'index.html');
    if (!fs.existsSync(mirrorHtml)) {
      errors.push(`Missing mirrored index.html at ${path.relative(ROOT, mirrorHtml)}`);
    } else if (sha256File(mirrorHtml) !== expectedHash) {
      errors.push(`SHA-256 mismatch at ${path.relative(ROOT, mirrorHtml)}`);
    }
    const mirrorManifest = path.join(dst, 'manifest.json');
    if (!fs.existsSync(mirrorManifest) || sha256File(mirrorManifest) !== sha256File(path.join(WEB_SRC_DIR, 'manifest.json'))) {
      errors.push(`manifest.json mismatch at ${path.relative(ROOT, mirrorManifest)}`);
    }
  }

  if (errors.length > 0) {
    for (const err of errors) console.error(`FAIL [version-check] ${err}`);
    process.exit(1);
  }
  console.log(`PASS [version-check] ${tag} (${semver}, build ${buildStr}) synced cleanly | SHA-256=${expectedHash}`);
}

const args = process.argv.slice(2);
const flagSetIdx = args.indexOf('--set');
const flagBuildIdx = args.indexOf('--build');

if (args.includes('--print')) {
  console.log(formatVer(readVersionJson()).tag);
  process.exit(0);
}
if (args.includes('--print-semver')) {
  console.log(formatVer(readVersionJson()).semver);
  process.exit(0);
}
if (args.includes('--print-build')) {
  console.log(formatVer(readVersionJson()).buildStr);
  process.exit(0);
}

if (flagSetIdx !== -1) {
  const raw = (args[flagSetIdx + 1] || '').replace(/^v/i, '').trim();
  const m = raw.match(/^(\d+)\.(\d+)\.(\d+)$/);
  if (!m) {
    console.error(`FAIL: --set requires <major.minor.patch>, got "${args[flagSetIdx + 1] || ''}"`);
    process.exit(1);
  }
  const cur = readVersionJson();
  const major = Number(m[1]);
  const minor = Number(m[2]);
  const patch = Number(m[3]);
  const explicitBuild = flagBuildIdx !== -1 ? Number(args[flagBuildIdx + 1]) : NaN;
  const build = Number.isInteger(explicitBuild) && explicitBuild > 0
    ? explicitBuild
    : Math.max(cur.build, major * 100 + minor * 10 + patch);
  const next = formatVer({ major, minor, patch, build });
  writeVersionJson(next);
  syncAllFiles(next);
  console.log(next.tag);
  process.exit(0);
}

if (args.includes('--bump')) {
  const cur = readVersionJson();
  const maxTagPatch = getMaxGitTagPatch(cur.major, cur.minor);
  const nextPatch = Math.max(cur.patch, maxTagPatch) + 1;
  const nextBuild = Math.max(cur.build + 1, cur.major * 100 + cur.minor * 10 + nextPatch);
  const next = formatVer({ major: cur.major, minor: cur.minor, patch: nextPatch, build: nextBuild });
  writeVersionJson(next);
  syncAllFiles(next);
  console.log(next.tag);
  process.exit(0);
}

if (args.includes('--check')) {
  checkAllFiles(formatVer(readVersionJson()));
  process.exit(0);
}

// Default: --sync
const curInfo = formatVer(readVersionJson());
syncAllFiles(curInfo);
console.log(`Synced all platforms to ${curInfo.tag} (build ${curInfo.buildStr})`);
