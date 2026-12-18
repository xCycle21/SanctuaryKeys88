#!/usr/bin/env node
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const target = process.argv[2] || '01-PWA-Web-App/index.html';
const html = fs.readFileSync(target, 'utf8');
const matches = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)];

if (!matches.length) {
  console.error(`No <script> blocks found in ${target}`);
  process.exit(1);
}

let failed = false;
const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'sk-syntax-'));

try {
  matches.forEach((m, idx) => {
    const attrs = m[1].trim();
    const code = m[2];
    if (!code.trim()) return;
    const startLine = html.slice(0, m.index).split('\n').length;
    const tmpFile = path.join(tmpDir, `script_${idx + 1}.mjs`);
    // Inline script is classic browser JS, so use .js for syntax check
    const jsFile = path.join(tmpDir, `script_${idx + 1}.js`);
    fs.writeFileSync(jsFile, code, 'utf8');
    try {
      execFileSync(process.execPath, ['--check', jsFile], { stdio: 'pipe' });
      console.log(`PASS script #${idx + 1} (${attrs || 'inline'}, startLine=${startLine}, ${code.length} chars)`);
    } catch (err) {
      failed = true;
      console.error(`FAIL script #${idx + 1} (startLine=${startLine}):`);
      console.error(err.stderr?.toString() || err.message);
    }
  });
} finally {
  fs.rmSync(tmpDir, { recursive: true, force: true });
}

if (failed) process.exit(1);
