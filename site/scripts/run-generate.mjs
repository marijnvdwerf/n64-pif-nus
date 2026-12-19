#!/usr/bin/env node
import { existsSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';

const here = dirname(fileURLToPath(import.meta.url));
const repoRoot = resolve(here, '..', '..');
const venvPython = resolve(repoRoot, '.venv', 'bin', 'python');
const python = process.env.PYTHON || (existsSync(venvPython) ? venvPython : 'python3');

const res = spawnSync(python, ['-sB', resolve(here, 'generate_assets.py'), ...process.argv.slice(2)], {
  stdio: 'inherit',
  cwd: resolve(here, '..'),
});

process.exit(res.status ?? 1);
