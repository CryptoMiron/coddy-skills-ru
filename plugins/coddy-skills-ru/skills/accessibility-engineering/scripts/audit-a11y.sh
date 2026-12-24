#!/bin/bash
# bash audit-a11y.sh <url|file> <target> [--json|text]
# Только для согласованной цели и заранее проверенных локальных пакетов.
# 0 — отчёт получен (возможны находки); 1 — проверка не завершена.
set -eu
umask 077
unset NODE_OPTIONS NODE_PATH
exec node --input-type=commonjs - "$@" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const { tmpdir } = require('node:os');
const { pathToFileURL } = require('node:url');
const { spawnSync } = require('node:child_process');

const [mode, input, format = 'text', ...extra] = process.argv.slice(2);
const axe = { name: '@axe-core/cli', version: '4.13.0', status: 'not-run', exitCode: -1 };
const pa11y = { name: 'pa11y', version: '9.1.1', status: 'not-run', exitCode: -1 };
const tools = [axe, pa11y];
const impacts = ['critical', 'serious', 'moderate', 'minor'];
const types = [null, 'error', 'warning', 'notice'];

function targetURL() {
  if (mode === 'file') {
    const file = fs.realpathSync(input);
    if (!fs.statSync(file).isFile()) throw new Error();
    fs.accessSync(file, fs.constants.R_OK);
    return pathToFileURL(file).href;
  }
  // axe принимает несколько адресов через запятую. Разрешена только одна цель.
  const url = new URL(input);
  if (!/^https?:\/\//i.test(input) || /[\s,\\]/.test(input) || url.username || url.password) {
    throw new Error();
  }
  return url.href;
}

function localCLI(tool, command) {
  const root = fs.realpathSync(process.env.A11Y_NODE_MODULES);
  const dir = fs.realpathSync(path.join(root, tool.name));
  if (!dir.startsWith(root + path.sep)) throw new Error();
  const manifest = fs.realpathSync(path.join(dir, 'package.json'));
  if (!manifest.startsWith(dir + path.sep) || !fs.statSync(manifest).isFile()) throw new Error();
  const pkg = JSON.parse(fs.readFileSync(manifest, 'utf8'));
  if (pkg.name !== tool.name || pkg.version !== tool.version) throw new Error();
  const bin = typeof pkg.bin === 'string' ? pkg.bin : pkg.bin[command];
  const entry = fs.realpathSync(path.resolve(dir, bin));
  if (!entry.startsWith(dir + path.sep) || !fs.statSync(entry).isFile()) throw new Error();
  fs.accessSync(entry, fs.constants.R_OK);
  return entry;
}

function validTarget(value) {
  return Array.isArray(value) && value.length > 0 && value.every(part =>
    typeof part === 'string' ? part.trim().length > 0 : validTarget(part));
}

function axeRule({ id, nodes }) {
  if (typeof id !== 'string' || !/^[a-z0-9-]{1,128}$/.test(id)
      || !Array.isArray(nodes) || !nodes.length || !nodes.every(n => validTarget(n.target))) {
    throw new Error();
  }
  return { source: 'axe-core', id, nodeCount: nodes.length };
}

function axeFindings(data, target) {
  if (!Array.isArray(data) || data.length !== 1) throw new Error();
  const { url, error, violations, incomplete = [] } = data[0];
  if (error || typeof url !== 'string' || new URL(url).href !== target
      || !Array.isArray(violations) || !Array.isArray(incomplete)) throw new Error();
  return {
    violations: violations.map(rule => {
      if (!impacts.includes(rule.impact)) throw new Error();
      return { ...axeRule(rule), impact: rule.impact };
    }),
    incomplete: incomplete.map(axeRule),
  };
}

function pa11yFindings(data, exitCode) {
  if (!Array.isArray(data) || (exitCode === 2 && !data.length)) throw new Error();
  return data.map(({ code, type, typeCode, message }) => {
    if (typeof code !== 'string' || !/^[a-zA-Z0-9_.,:-]{1,256}$/.test(code)
        || ![1, 2, 3].includes(typeCode) || types[typeCode] !== type
        || typeof message !== 'string' || !message.trim()) throw new Error();
    // Шкала pa11y не равна impact axe. Сохраняем обе и отмечаем преобразование.
    return { source: 'pa11y', code, type, typeCode, impact: impacts[typeCode], impactSource: 'mapped' };
  });
}

function scan(tool, entry, args, cwd) {
  const result = spawnSync(process.execPath, [entry, ...args], {
    cwd, encoding: 'utf8', timeout: 90000, killSignal: 'SIGKILL', maxBuffer: 32 * 1024 * 1024,
    env: {
      PATH: process.env.PATH, HOME: process.env.HOME, TMPDIR: cwd,
      PUPPETEER_EXECUTABLE_PATH: process.env.PUPPETEER_EXECUTABLE_PATH,
      PUPPETEER_SKIP_DOWNLOAD: 'true', SE_OFFLINE: 'true', DOTENV_CONFIG_QUIET: 'true',
    },
  });
  tool.exitCode = result.status;
  tool.status = 'failed';
  const validExit = result.status === 0 || (tool === pa11y && result.status === 2);
  if (!result.error && validExit && result.stdout?.trim()) {
    try {
      const data = JSON.parse(result.stdout);
      const findings = tool === axe ? axeFindings(data, args[0]) : { violations: pa11yFindings(data, result.status) };
      tool.status = 'completed';
      return findings;
    } catch {
      tool.status = 'invalid-report';
    }
  }
  // Не воспроизводим сырой stderr, исключения JSON, URL и фрагменты страницы.
  const reason = result.error?.code || result.signal || (!validExit ? 'unexpected-exit'
    : result.stdout?.trim() ? 'invalid-json-or-schema' : 'empty-output');
  console.error(`audit-a11y: ${tool.name}@${tool.version} ${tool.status} (${reason}, exit ${result.status}, stderr: ${result.stderr?.length ?? 0} chars)`);
  process.exitCode = 1;
  return null;
}

function printReport(violations, incomplete) {
  const summary = { unit: 'scanner-findings', violations: violations.length,
    critical: 0, serious: 0, moderate: 0, minor: 0 };
  for (const finding of violations) summary[finding.impact]++;
  if (format === '--json') {
    console.log(JSON.stringify({ tool: 'audit-a11y', tools, summary, violations, incomplete, recommendations: [] }, null, 2));
    return;
  }
  for (const tool of tools) console.log(`${tool.name}@${tool.version}: ${tool.status} (exit ${tool.exitCode})`);
  console.log(`Находки анализаторов: ${summary.violations} (не число уникальных дефектов)`);
  for (const level of impacts) console.log(`${level}: ${summary[level]}`);
  for (const rule of incomplete) console.log(`axe-core ${rule.id}: manual (${rule.nodeCount})`);
  for (const v of violations) {
    console.log(v.source === 'axe-core' ? `axe-core ${v.id}: ${v.impact} (${v.nodeCount})`
      : `pa11y ${v.code}: ${v.type} → ${v.impact} (mapped)`);
  }
}

function main() {
  let stage = 'usage: audit-a11y.sh <url|file> <target> [--json|text]';
  try {
    if (!['url', 'file'].includes(mode) || !input || !['text', '--json'].includes(format) || extra.length) {
      throw new Error();
    }
    stage = 'invalid target';
    const target = targetURL();
    stage = 'A11Y_NODE_MODULES: требуется абсолютный путь к проверенным пакетам';
    if (!path.isAbsolute(process.env.A11Y_NODE_MODULES || '')) throw new Error();
    stage = `проверьте локальный ${pa11y.name}@${pa11y.version}`;
    const paEntry = localCLI(pa11y, 'pa11y');
    let axeEntry, driver;
    if (mode === 'url') {
      stage = `проверьте локальный ${axe.name}@${axe.version}`;
      axeEntry = localCLI(axe, 'axe');
      stage = 'CHROMEDRIVER_PATH: требуется абсолютный путь к исполняемому драйверу';
      driver = process.env.CHROMEDRIVER_PATH;
      if (!driver || !path.isAbsolute(driver) || !fs.statSync(driver).isFile()) throw new Error();
      fs.accessSync(driver, fs.constants.X_OK);
    }
    // Не подхватываем axe.js, .env или pa11y.json из проверяемого проекта.
    stage = 'не удалось создать рабочий каталог';
    const cwd = fs.mkdtempSync(path.join(tmpdir(), 'audit-a11y-'));
    let axeReport = { violations: [], incomplete: [] };
    let paReport;
    try {
      stage = 'ошибка запуска анализатора';
      if (axeEntry) axeReport = scan(axe, axeEntry, [target, '--stdout', `--chromedriver-path=${driver}`], cwd);
      paReport = scan(pa11y, paEntry, [target, '--reporter', 'json'], cwd);
    } finally {
      stage = 'ошибка завершения проверки или очистки рабочего каталога';
      fs.rmSync(cwd, { recursive: true });
    }
    if (axeReport && paReport) {
      stage = 'ошибка формирования отчёта';
      printReport(axeReport.violations.concat(paReport.violations), axeReport.incomplete);
    }
  } catch {
    console.error(`audit-a11y: ${stage}`);
    process.exitCode = 1;
  }
}
main();
NODE
