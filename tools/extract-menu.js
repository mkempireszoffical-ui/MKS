#!/usr/bin/env node
// Reads the Laced hub builds and writes site/menu-data.json: tabs, sections and feature names per game,
// each marked free or premium. It also refreshes the copy inlined in site/menu-showcase.html.
// Only visible menu text leaves this script: no code, config paths, remote names or URLs.
//
// Usage: node tools/extract-menu.js [sourceRoot]
//   sourceRoot defaults to $LACED_SRC or C:\Users\Lacedyaza\claude code (the build folders live outside this repo;
//   premium source must never be committed here).
'use strict';
const fs = require('fs');
const path = require('path');

const SRC = process.argv[2] || process.env.LACED_SRC || 'C:\\Users\\Lacedyaza\\claude code';
const OUT_DIR = path.join(__dirname, '..', 'site');

// shortcut: PB free comes from PracticalBasketball/builds, not scripts/free/MKS-Free.lua, which is an older build;
// switch back once the repo copy is refreshed.
const GAMES = [
  { id: 'duels', name: 'Basketball Duels', style: 'rail', kind: 'kit',
    free: 'BasketballDuels/release/Laced-BD-Free.lua', premium: 'BasketballDuels/release/Laced-BD-Premium.lua' },
  { id: 'practical', name: 'Practical Basketball', style: 'galaxy', kind: 'pb',
    free: 'PracticalBasketball/builds/MKS-Free.lua', premium: 'PracticalBasketball/builds/MKS-Premium.lua' },
  { id: 'rideout', name: 'Rideout Gang', style: 'sidebar', kind: 'kit',
    free: 'RideoutGang/Laced-Free.lua', premium: 'RideoutGang/Laced-Premium.lua' },
];

const str = (s) => s.replace(/\\"/g, '"');
const strings = (line) => [...line.matchAll(/"((?:[^"\\]|\\.)*)"/g)].map((m) => str(m[1]));

// `local NAME = {"a", "b"}` or `{Key = "a", ...}` -> values, used to expand rows built in loops
function tables(src) {
  const t = {};
  for (const m of src.matchAll(/local (\w+) = \{([^{}\n]*)\}/g)) {
    const vals = [...m[2].matchAll(/(?:\w+ = )?"([^"]+)"/g)].map((x) => x[1]);
    if (vals.length) t[m[1]] = vals;
  }
  return t;
}

// BD and Rideout share one row kit: pages.<id>, section(), toggleRow(), sliderRow(), actionRow(), statCard()
function parseKit(src) {
  const tabs = [];
  for (const m of src.matchAll(/\{id = "(\w+)", name = "([^"]+)"(?:, icon = "[^"]*")?(?:, letter = "(\w)")?/g)) {
    if (!tabs.find((t) => t.id === m[1])) tabs.push({ id: m[1], name: m[2] });
  }
  const heads = {};
  const hm = src.match(/local TAB_HEADS = \{([^}]*)\}/);
  if (hm) for (const m of hm[1].matchAll(/(\w+) = "([^"]+)"/g)) heads[m[1]] = m[2];
  const T = tables(src);
  const items = [];
  let page = null, section = '';
  const lines = src.split('\n');
  const start = lines.findIndex((l) => /^local function toggleRow/.test(l));
  for (const line of lines.slice(start + 1)) {
    const pm = line.match(/(?:local pg = |\()pages\.(\w+)/);
    if (pm && pm[1] !== page) { page = pm[1]; section = ''; }
    if (!page) continue;
    let m;
    if ((m = line.match(/\bsection\(\w+(?:\.\w+)?, "([^"]+)"\)/))) { section = m[1]; items.push({ tab: page, section, label: section, type: 'section' }); continue; }
    // page-level help line (one tab deep, so runtime fallbacks inside ifs and loops are skipped)
    if ((m = line.match(/^\t(?:\w+ = )?label\(\{Text = "([^"]{12,})", FontFace = F\.reg, TextSize = 9\b/))) { items.push({ tab: page, section, label: m[1], type: 'note' }); continue; }
    if ((m = line.match(/local PRESETS = \{([^}]*)\}/))) { items.push({ tab: page, section, label: 'Accent', type: 'swatches', colors: strings(m[1]) }); continue; }
    if (/in ipairs\(KEY_ACTIONS\)/.test(line) && page === 'keys') {
      // bind rows come from a label table; premium ones carry a star in game
      for (const a of src.matchAll(/\{id = "\w+", label = "([^"]+)"(, premium = true)?\}/g)) {
        items.push(clean({ tab: page, section, label: a[1], type: 'bind', forceTier: a[2] ? 'premium' : undefined }));
      }
      continue;
    }
    if ((m = line.match(/\bstatCard\(\w+, "([^"]+)"/))) { items.push({ tab: page, section, label: m[1], type: 'stat' }); continue; }
    if ((m = line.match(/\b(toggleRow|sliderRow|actionRow)\((\w+(?:\.\w+)?), (?:"([^"]+)"|(\w+)\[\w+\])/))) {
      const type = { toggleRow: 'toggle', sliderRow: 'slider', actionRow: 'button' }[m[1]];
      const s = strings(line.slice(m.index));
      const labels = m[3] ? [m[3]] : (T[m[4]] || []);
      let hint, btn;
      if (type === 'button' && m[3]) btn = s[1];
      // a one-line row ends with its hint: the last literal right before the closing paren
      const tail = line.match(/, "([^"]+)"\)\s*$/);
      if (tail && tail[1] !== m[3] && tail[1] !== btn && type !== 'slider') hint = str(tail[1]);
      for (const label of labels) items.push(clean({ tab: page, section, label, type, hint, btn }));
      continue;
    }
    // hand-built rows: a 12pt semibold label (e.g. "Laced Discord", "Play combo") or a move name button
    if ((m = line.match(/Text = "([^"]+)", FontFace = F\.semi, TextSize = 12\b/))) { items.push({ tab: page, section, label: m[1], type: 'row' }); continue; }
    if ((m = line.match(/Text = (\w+)\[\w+\], FontFace = F\.semi, TextSize = 12\b/)) && T[m[1]]) {
      for (const label of T[m[1]]) items.push({ tab: page, section, label, type: 'bind' });
    }
  }
  return { tabs: tabs.map((t) => clean({ ...t, head: heads[t.id] })), items };
}

// Practical Basketball: CATEGORIES -> PAGES["x"] -> card(title, desc) -> toggle/slider/dropdown/keybind/textbox/button
function parsePB(src) {
  const cm = src.match(/local CATEGORIES = \{\n([\s\S]*?)\n\}/);
  const tabs = [];
  for (const m of cm[1].matchAll(/\{"([^"]+)", "(\w+)", \{([^}]*)\}\}/g)) {
    tabs.push({ id: m[2], name: m[1], pages: strings(m[3]) });
  }
  const pageTab = {};
  for (const t of tabs) for (const p of t.pages) pageTab[p] = t.id;
  // move list in game order, minus moves the hub turns off; FREE_MOVE says which ones Free gets
  const moves = [...src.match(/local MOVES = \{([\s\S]*?)\n\}/)[1].matchAll(/\{"(\w+)", \{([^}]*)\}\}/g)]
    .filter((m) => !/disabled/.test(m[2])).map((m) => m[1]);
  const freeMove = new Set([...src.match(/local FREE_MOVE = \{([^}]*)\}/)[1].matchAll(/(\w+) = true/g)].map((m) => m[1]));
  const items = [];
  let page = null, section = '';
  for (const line of src.split('\n')) {
    let m;
    if ((m = line.match(/^\s*PAGES\["([^"]+)"\] = function/))) { page = m[1]; section = ''; continue; }
    if (!page || !pageTab[page]) continue;
    if ((m = line.match(/\bcard\("([^"]+)"(?:, "((?:[^"\\]|\\.)*)")?/))) {
      section = str(m[1]);
      items.push({ tab: pageTab[page], page, section, label: section, type: 'card' }); // card descriptions explain how features work: left out on purpose
      continue;
    }
    if (/for _, name in MOVE_NAMES do .*keybind\(c, name, "dribble\./.test(line)) {
      for (const mv of moves) items.push(clean({ tab: pageTab[page], page, section, label: mv, type: 'keybind', forceTier: freeMove.has(mv) ? undefined : 'premium' }));
      continue;
    }
    for (const w of line.matchAll(/\b(toggle|slider|dropdown|keybind|textbox|button)\(c, "((?:[^"\\]|\\.)*)"/g)) {
      if (line.slice(w.index + w[0].length).startsWith(' ..')) continue; // only the start of a runtime label
      const s = strings(line.slice(w.index));
      // toggle/keybind: (c, label, path, hint); the hint is a sentence, never a dotted path
      const hint = (w[1] === 'toggle' || w[1] === 'keybind') && s[2] && !/^[\w.]+$/.test(s[2]) ? s[2] : undefined;
      items.push(clean({ tab: pageTab[page], page, section, label: str(w[2]), type: w[1], hint }));
    }
  }
  return { tabs: tabs.map(({ id, name, pages }) => ({ id, name, pages })), items };
}

// a hint is kept only if it reads as plain menu text: no identifiers, paths, URLs or mechanism words
function safeHint(h) {
  return !/[a-z][A-Z]/.test(h) && !/[a-z]\/[a-z]|https?:|\.json|\.lua|workspace|config|remote|request|server|attribute|script|buffer|[{}()_<>]|\S=|=\S/i.test(h);
}

function clean(o) { for (const k of Object.keys(o)) if (o[k] === undefined || o[k] === '') delete o[k]; return o; }

function build(g) {
  const read = (f) => fs.readFileSync(path.join(SRC, f), 'utf8').replace(/\r\n/g, '\n');
  const parse = g.kind === 'pb' ? parsePB : parseKit;
  const P = parse(read(g.premium)), F = parse(read(g.free));
  const key = (i) => [i.tab, i.page || '', i.type === 'section' ? '§' : '', i.label].join('|');
  const freeKeys = new Set(F.items.map(key));
  const freeTabs = new Set(F.tabs.map((t) => t.id));
  const freePages = new Set(F.tabs.flatMap((t) => t.pages || []));
  const seen = new Set();
  const items = [];
  for (const i of P.items) {
    const k = key(i) + '|' + (i.section || '');
    if (seen.has(k)) continue; // the same row built twice (e.g. one shared on two pages) is listed per page once
    seen.add(k);
    const { forceTier, ...rest } = i;
    items.push({ ...rest, tier: forceTier || (freeKeys.has(key(i)) ? 'free' : 'premium') });
  }
  for (const i of F.items) {
    if (P.items.some((p) => key(p) === key(i))) continue;
    const { forceTier, ...rest } = i;
    items.push({ ...rest, tier: 'free' }); // free-only rows
  }
  for (const i of items) if (i.hint && !safeHint(i.hint)) delete i.hint;
  const kept = items.filter((i) => i.type !== 'note' || safeHint(i.label)); // help lines pass the same filter as hints
  items.length = 0; items.push(...kept);
  const version = (read(g.premium).match(/^local VERSION = "([\d.]+)"/m) || [])[1];
  const tabs = P.tabs.map((t) => clean({
    ...t, tier: freeTabs.has(t.id) ? 'free' : 'premium',
    pages: t.pages && t.pages.map((p) => ({ name: p, tier: freePages.has(p) ? 'free' : 'premium' })),
  }));
  return clean({ id: g.id, name: g.name, style: g.style, version, tabs, items });
}

const data = { generated: new Date().toISOString().slice(0, 10), games: GAMES.map(build) };

// self-check: Auto Calibrate is premium-only in every game that has it, and every game has items in both tiers
for (const g of data.games) {
  const cal = g.items.filter((i) => /auto calibrat/i.test(i.label));
  if (cal.some((i) => i.tier !== 'premium')) throw new Error(g.name + ': Auto Calibrate is marked free');
  for (const t of ['free', 'premium']) if (!g.items.some((i) => i.tier === t)) throw new Error(g.name + ': no ' + t + ' items');
}

const json = JSON.stringify(data, null, 1);
fs.mkdirSync(OUT_DIR, { recursive: true });
fs.writeFileSync(path.join(OUT_DIR, 'menu-data.json'), json + '\n');
const htmlPath = path.join(OUT_DIR, 'menu-showcase.html');
if (fs.existsSync(htmlPath)) {
  const html = fs.readFileSync(htmlPath, 'utf8');
  const re = /(<script id="menu-data" type="application\/json">)[\s\S]*?(<\/script>)/;
  if (!re.test(html)) throw new Error('menu-showcase.html has no menu-data block');
  fs.writeFileSync(htmlPath, html.replace(re, (_, a, b) => a + JSON.stringify(data).replace(/</g, '\\u003c') + b));
}
for (const g of data.games) {
  const n = (t) => g.items.filter((i) => i.tier === t).length;
  console.log(`${g.name.padEnd(22)} tabs ${String(g.tabs.length).padStart(2)}  free ${String(n('free')).padStart(3)}  premium ${String(n('premium')).padStart(3)}`);
}
