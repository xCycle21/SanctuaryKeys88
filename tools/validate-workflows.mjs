#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, '..');

function findWorkflowFiles(dir, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === 'node_modules' || entry.name === 'dist' || entry.name === 'build' || entry.name === '.git') {
      continue;
    }
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      findWorkflowFiles(full, out);
    } else if (entry.isFile() && /\.(ya?ml)$/i.test(entry.name) && full.includes(`${path.sep}.github${path.sep}workflows${path.sep}`)) {
      out.push(full);
    }
  }
  return out;
}

function tryPythonYamlParse(files) {
  const pyCheck = spawnSync('python', ['-c', 'import yaml, sys, json; [yaml.safe_load(open(f, encoding="utf-8")) for f in sys.argv[1:]]', ...files], {
    cwd: ROOT,
    encoding: 'utf8',
  });
  if (pyCheck.error || pyCheck.status === null) return { ran: false };
  if (pyCheck.stderr && /No module named ['"]yaml['"]/i.test(pyCheck.stderr)) return { ran: false };
  return { ran: true, ok: pyCheck.status === 0, stderr: pyCheck.stderr || '' };
}

function extractExpressions(str) {
  const out = [];
  const re = /\$\{\{([\s\S]*?)\}\}/g;
  let m;
  while ((m = re.exec(str)) !== null) {
    out.push(m[1]);
  }
  return out;
}

function validateWorkflowText(absPath) {
  const rel = path.relative(ROOT, absPath).replace(/\\/g, '/');
  const raw = fs.readFileSync(absPath, 'utf8');
  const lines = raw.split(/\r?\n/);
  const errors = [];

  lines.forEach((line, i) => {
    const lineNo = i + 1;
    if (/^\t/.test(line)) {
      errors.push(`${rel}:${lineNo}: Tab character used in YAML indentation`);
    }
    const openCount = (line.match(/\$\{\{/g) || []).length;
    const closeCount = (line.match(/\}\}/g) || []).length;
    if (openCount > closeCount) {
      errors.push(`${rel}:${lineNo}: Unclosed "\${{" expression`);
    }
  });

  // Top-level structural scan (handles both GitHub schema rules and job cross-references)
  let topSection = null;
  let currentJob = null;
  let currentJobIndent = -1;
  let inSteps = false;
  let inNeedsBlock = false;
  let needsIndent = -1;
  const jobs = new Map();

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const lineNo = i + 1;
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const indent = line.search(/\S/);

    if (indent === 0) {
      const topMatch = trimmed.match(/^([A-Za-z0-9_-]+):\s*(.*)$/);
      if (topMatch) {
        topSection = topMatch[1];
        currentJob = null;
        inSteps = false;
        inNeedsBlock = false;
        if ((topSection === 'name' || topSection === 'run-name') && /\$\{\{[^}]*\benv\./.test(topMatch[2])) {
          errors.push(`${rel}:${lineNo}: Unrecognized 'env' context in top-level '${topSection}'`);
        }
      }
      continue;
    }

    if (topSection !== 'jobs') continue;

    if (indent === 2) {
      const jobMatch = trimmed.match(/^([A-Za-z0-9_-]+):\s*$/);
      if (jobMatch) {
        currentJob = jobMatch[1];
        currentJobIndent = indent;
        inSteps = false;
        inNeedsBlock = false;
        jobs.set(currentJob, { line: lineNo, needs: [] });
      }
      continue;
    }

    if (!currentJob || indent <= currentJobIndent) continue;

    if (inNeedsBlock && indent > needsIndent) {
      const listItem = trimmed.match(/^-\s*([A-Za-z0-9_-]+)/);
      if (listItem) {
        jobs.get(currentJob).needs.push({ id: listItem[1], line: lineNo });
        continue;
      }
    }
    inNeedsBlock = false;

    if (indent === 4) {
      const propMatch = trimmed.match(/^([A-Za-z0-9_-]+):\s*(.*)$/);
      if (!propMatch) continue;
      const key = propMatch[1];
      const val = propMatch[2];
      inSteps = key === 'steps';

      if (key === 'name') {
        for (const expr of extractExpressions(val)) {
          if (/\benv\./.test(expr)) {
            errors.push(`${rel}:${lineNo}: Invalid 'env.' context inside jobs.${currentJob}.name (${expr.trim()})`);
          }
        }
      } else if (key === 'needs') {
        if (!val) {
          inNeedsBlock = true;
          needsIndent = indent;
        } else if (val.startsWith('[')) {
          const inner = val.replace(/^\[|\]$/g, '');
          for (const part of inner.split(',')) {
            const dep = part.trim();
            if (dep) jobs.get(currentJob).needs.push({ id: dep, line: lineNo });
          }
        } else {
          jobs.get(currentJob).needs.push({ id: val.trim(), line: lineNo });
        }
      }
    } else if (!inSteps && indent > 4) {
      // Nothing else restricted in the same way as job-level name
    }
  }

  if (jobs.size === 0) {
    errors.push(`${rel}:1: No jobs found in workflow`);
  }

  for (const [jobId, info] of jobs.entries()) {
    for (const dep of info.needs) {
      if (!jobs.has(dep.id)) {
        errors.push(`${rel}:${dep.line}: jobs.${jobId}.needs references unknown job '${dep.id}'`);
      }
    }
  }

  return { rel, errors, jobCount: jobs.size };
}

const files = findWorkflowFiles(ROOT).sort();
if (files.length === 0) {
  console.error('FAIL: No GitHub workflow YAML files found.');
  process.exit(1);
}

const pyRes = tryPythonYamlParse(files);
if (pyRes.ran && !pyRes.ok) {
  console.error(`FAIL [yaml-parse]:\n${pyRes.stderr}`);
  process.exit(1);
}

let failed = false;
for (const file of files) {
  const { rel, errors, jobCount } = validateWorkflowText(file);
  if (errors.length > 0) {
    failed = true;
    for (const e of errors) console.error(`FAIL ${e}`);
  } else {
    console.log(`PASS [workflow] ${rel} (${jobCount} jobs${pyRes.ran ? ', YAML parsed' : ''})`);
  }
}

if (failed) process.exit(1);
console.log(`Summary: ${files.length}/${files.length} workflows valid.`);
