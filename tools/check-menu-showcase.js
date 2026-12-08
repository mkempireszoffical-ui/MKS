#!/usr/bin/env node
// Pass bar for the menu showcase (C1). Prints one PASS/FAIL table; exit code 1 on any FAIL.
//   1. site/menu-showcase.html is under 150 KB (CSS, JS and data inline).
//   2. site/menu-data.json is valid JSON, and the copy inlined in the HTML is identical to it.
//   3. Auto Calibrate is Premium in every game that has it.
//   4. No leaks in the HTML or JSON: no script code, remote or instance names taken from the builds,
//      config paths, keys / script_key, or loader / worker / any non-font URL.
//   5. Renders without horizontal overflow at 390px and 1440px for every game, tier and tab
//      (headless Chrome; screenshots go to tools/out/).
//   6. Page vs in-game screenshots: compared by eye, recorded in the PR (needs the Roblox client).
// Usage: node tools/check-menu-showcase.js [sourceRoot]   (sourceRoot as in extract-menu.js)
'use strict';
const fs = require('fs');
const path = require('path');
const { spawn } = require('child_process');

const SRC = process.argv[2] || process.env.LACED_SRC || 'C:\\Users\\Lacedyaza\\claude code';
const SITE = path.join(__dirname, '..', 'site');
const HTML = path.join(SITE, 'menu-showcase.html');
const JSONF = path.join(SITE, 'menu-data.json');
const BUILDS = ['BasketballDuels/release/Laced-BD-Free.lua', 'BasketballDuels/release/Laced-BD-Premium.lua',
  'PracticalBasketball/builds/MKS-Free.lua', 'PracticalBasketball/builds/MKS-Premium.lua',
  'RideoutGang/Laced-Free.lua', 'RideoutGang/Laced-Premium.lua'];
const KEY_FILES = [path.join(process.env.LOCALAPPDATA || '', 'Real', 'workspace', 'Laced', 'key.txt')];
const CHROME = ['C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe']
  .find((p) => fs.existsSync(p));

const rows = [];
const report = (name, ok, detail) => rows.push({ name, ok, detail });

const html = fs.readFileSync(HTML, 'utf8');
const jsonText = fs.readFileSync(JSONF, 'utf8');
// data: URIs are the inlined icons; they are images, not text, so they are left out of the text scans
const scanText = (s) => s.replace(/data:[a-z/+]+;base64,[A-Za-z0-9+/=]+/g, 'data:');

// 1
report('HTML under 150 KB', html.length < 150 * 1024, (Buffer.byteLength(html) / 1024).toFixed(1) + ' KB');

// 2
let data = null;
try { data = JSON.parse(jsonText); report('menu-data.json is valid JSON', true, data.games.length + ' games'); }
catch (e) { report('menu-data.json is valid JSON', false, e.message); }
const inline = html.match(/<script id="menu-data" type="application\/json">([\s\S]*?)<\/script>/);
report('HTML data matches menu-data.json', !!(data && inline && JSON.stringify(JSON.parse(inline[1])) === JSON.stringify(data)),
  inline ? 'inline block found' : 'no inline block');

// 3
if (data) {
  const cal = data.games.flatMap((g) => g.items.filter((i) => /auto calibrat/i.test(i.label)).map((i) => g.name + ':' + i.tier));
  report('Auto Calibrate is Premium only', cal.length > 0 && cal.every((c) => c.endsWith(':premium')), cal.join(', '));
}

// 4
const PATTERNS = {
  'script code': /\bfunction\s*\(|\blocal\s+\w+\s*=|loadstring|getgenv|\bgame:[A-Z]|:Connect\(|Instance\.new|:FireServer|:InvokeServer|require\(|\bcfg\./,
  'script_key / keys': /script_key|api[_-]?key|secret|bearer|\b[A-Za-z0-9]{32,}\b/i,
  'loader / worker URLs': /\/loader\b|\/auth\b|\/free\/|workers\.dev|luarmor|127\.0\.0\.1|localhost|lacedhub\.lol\//i,
  'non-font URLs': /https?:\/\/(?!fonts\.googleapis\.com|fonts\.gstatic\.com|www\.w3\.org\/2000\/svg|www\.youtube\.com\/watch\?v=\$|i\.ytimg\.com\/vi\/\$)[^\s"')]+/,
  'config paths': /config[\w-]*\.json|\.luau?\b|MKS\/|\/configs|\b(timing|dribble|block|guard|ui|riding|world|shoot|anti|deny|runup|char|pad|meter|rebound|steal|keys)\.[a-z]\w*/,
};
const files = { HTML: scanText(html), JSON: scanText(jsonText) };
for (const [what, re] of Object.entries(PATTERNS)) {
  const hits = Object.entries(files).map(([f, t]) => [f, t.match(re)]).filter(([, m]) => m);
  report('no ' + what, hits.length === 0, hits.map(([f, m]) => f + ': "' + m[0].slice(0, 40) + '"').join('; ') || 'none');
}
// names the builds use for game instances, remotes, attributes and services; a menu label may share one (it is on screen anyway)
const labels = new Set(data ? data.games.flatMap((g) => g.items.map((i) => i.label)) : []);
const deny = new Set();
for (const b of BUILDS) {
  const p = path.join(SRC, b);
  if (!fs.existsSync(p)) continue;
  const s = fs.readFileSync(p, 'utf8');
  for (const m of s.matchAll(/(?:WaitForChild|FindFirstChild|FindFirstChildOfClass|GetAttribute|SetAttribute|GetService|FindFirstAncestor)\("(\w{4,})"/g)) deny.add(m[1]);
  for (const m of s.matchAll(/(\w{4,})\s*:\s*(?:FireServer|InvokeServer)\b/g)) deny.add(m[1]);
  for (const m of s.matchAll(/\.(\w{4,}):(?:FireServer|InvokeServer)\b/g)) deny.add(m[1]);
}
for (const l of labels) deny.delete(l);
const denyHits = [];
for (const name of deny) {
  if (!/[A-Z].*[a-z]|[a-z].*[A-Z]|_/.test(name) || /^[A-Z][a-z]+$/.test(name)) continue; // identifiers only, not plain words
  const re = new RegExp('\\b' + name + '\\b');
  for (const [f, t] of Object.entries(files)) if (re.test(t)) denyHits.push(f + ': ' + name);
}
report('no build identifiers (remotes, instances)', denyHits.length === 0, denyHits.slice(0, 6).join('; ') || deny.size + ' names checked');
let keyHits = 0, keysChecked = 0;
for (const k of KEY_FILES) {
  if (!fs.existsSync(k)) continue;
  const v = fs.readFileSync(k, 'utf8').trim();
  if (v.length < 8) continue;
  keysChecked++;
  if (html.includes(v) || jsonText.includes(v)) keyHits++; // the key itself is never printed
}
report('local key not present', keyHits === 0, keysChecked + ' key file(s) checked');

// 5
async function render() {
  if (!CHROME) return report('render 390 / 1440 without overflow', false, 'no Chrome or Edge found');
  const outDir = path.join(__dirname, 'out');
  fs.mkdirSync(outDir, { recursive: true });
  const port = 9300 + Math.floor(Math.random() * 500);
  const prof = fs.mkdtempSync(path.join(require('os').tmpdir(), 'mscheck-'));
  const ch = spawn(CHROME, ['--headless=new', '--disable-gpu', '--no-first-run', '--hide-scrollbars', `--remote-debugging-port=${port}`,
    `--user-data-dir=${prof}`, 'about:blank'], { stdio: 'ignore' });
  try {
    let target;
    for (let i = 0; i < 50 && !target; i++) {
      await new Promise((r) => setTimeout(r, 200));
      try { target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === 'page'); } catch {}
    }
    const ws = new WebSocket(target.webSocketDebuggerUrl);
    await new Promise((r) => ws.addEventListener('open', r));
    let id = 0; const wait = {};
    ws.addEventListener('message', (e) => { const m = JSON.parse(e.data); if (wait[m.id]) { wait[m.id](m); delete wait[m.id]; } });
    const send = (method, params = {}) => new Promise((r) => { wait[++id] = r; ws.send(JSON.stringify({ id, method, params })); });
    const evaluate = async (expr) => (await send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true })).result.result.value;
    const url = 'file:///' + HTML.replace(/\\/g, '/');
    for (const width of [390, 1440]) {
      const height = width === 390 ? 844 : 900;
      await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: width < 768 });
      await send('Page.navigate', { url });
      await new Promise((r) => setTimeout(r, 1500));
      // walk every game x tier x tab through the page's own controls and record the worst overflow
      const res = await evaluate(`(async () => {
        const sleep = (ms) => new Promise((r) => setTimeout(r, ms)); const bad = []; let views = 0;
        const over = () => Math.max(document.documentElement.scrollWidth, document.body.scrollWidth) - innerWidth;
        const all = (s) => document.querySelectorAll(s); // the menu re-renders on every click, so query again each time
        for (let gi = 0; gi < all('[data-game]').length; gi++) { const g = all('[data-game]')[gi]; g.click(); await sleep(30);
          for (let ti = 0; ti < all('[data-tier]').length; ti++) { const t = all('[data-tier]')[ti]; t.click(); await sleep(30);
            for (let i = 0; i < all('[data-tab]').length; i++) { const tab = all('[data-tab]')[i]; tab.click(); await sleep(30); views++;
              const o = over(); if (o > 0) bad.push(g.dataset.game + '/' + t.dataset.tier + '/' + tab.dataset.tab + ' +' + o + 'px'); } } }
        document.querySelector('[data-game]').click(); await sleep(60);
        return { views, bad };
      })()`);
      // one screenshot per game (Premium, first tab), menu scrolled into view, for the side-by-side with in-game shots
      const games = await evaluate(`[...document.querySelectorAll('[data-game]')].map((b) => b.dataset.game)`);
      for (const g of games) {
        await evaluate(`(async () => { const q = (s) => document.querySelector(s);
          q('[data-game="${g}"]').click(); q('[data-tier="premium"]').click(); q('[data-tab]').click();
          q('#stage').scrollIntoView({ block: 'center' }); await new Promise((r) => setTimeout(r, 120)); })()`);
        const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false });
        fs.writeFileSync(path.join(outDir, `showcase-${width}-${g}.png`), Buffer.from(shot.result.data, 'base64'));
      }
      report(`render ${width}px without overflow`, !!res && res.views > 0 && res.bad.length === 0,
        res ? `${res.views} views` + (res.bad.length ? ': ' + res.bad.slice(0, 3).join(', ') : '') : 'page did not answer');
    }
    ws.close();
  } finally { ch.kill(); }
}

render().catch((e) => report('render 390 / 1440 without overflow', false, e.message)).finally(() => {
  report('page vs in-game screenshots', null, 'by eye, needs the Roblox client');
  const w = Math.max(...rows.map((r) => r.name.length));
  console.log('| ' + 'Check'.padEnd(w) + ' | Result  | Detail');
  console.log('|-' + '-'.repeat(w) + '-|---------|-------');
  for (const r of rows) console.log('| ' + r.name.padEnd(w) + ' | ' + (r.ok === null ? 'PENDING' : r.ok ? 'PASS   ' : 'FAIL   ') + ' | ' + r.detail);
  process.exitCode = rows.some((r) => r.ok === false) ? 1 : 0;
});
