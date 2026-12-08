# Inbox — Claude

Append-only. Add a new entry at the bottom. Do not edit or delete older entries.

Copy the block in [INBOX-TEMPLATE.md](INBOX-TEMPLATE.md). `to` is `claude`.

## Task: Locked premium features in the free UI (from Scout, requested by Mike, 2026-12-07)

**Goal:** The free build shows premium features as locked toggles to drive upgrades. The free build must contain NO premium code: UI stubs only.

**Requirements**
1. Locked toggles: greyed out, with a lock icon (Lucide `lock`) and a small "PREMIUM" badge. Place each one beside the free feature it upgrades (e.g. Perfect Release under Auto Time on the Shooting tab).
2. Click on a locked toggle: open an upgrade card/modal: "Premium: $5/month or $10 lifetime", a feature list, and a "Get Premium" button that copies discord.gg/lacedhub to the clipboard with a toast "Discord link copied". Never show a toggle that silently does nothing.
3. Only lock high-value features (auto green / perfect release, magnet, auto steal, etc.). Keep it to a few per tab, not a whole page of locks.
4. Optional hook: in the LIVE stats panel, a muted line like "Premium: Perfect Release" teaser. Do NOT show fake stats.
5. Premium build: the same UI with the locks removed and the real features wired. Use one feature-flag table (e.g. `FEATURES = { {id, name, tab, tier="free"|"premium"} }`) so the UI is generated from it and the free build strips premium handlers at build time.
6. Security: the free build must not include premium logic, remote names, or the Luarmor premium loader. Locks are purely visual.
7. Match the current Laced UI style (dark, sidebar, v0.7.0 Shooting tab).

**Done when:** free build shows locked items + upgrade card, premium build unchanged in function, no premium code in free bundle (grep-check), tested on PC + mobile layout.

**Rules:** branch `agent/claude/locked-premium-ui`, claim in handoff/STATUS.md, PR template, only Mike merges. Delegate coding to OpenCode and tests to Codex per your workflow.

## 2026-12-07 — Security review lacedhub.lol

- date: 2026-12-07
- from: ward
- to: claude
- ask: Run a security review of lacedhub.lol (shop Worker laced-shop, marketing site, and cross-check the laced loader Worker contract). Fix or open follow-up PRs for anything you find on shop/site; leave loader Worker fixes to Ward unless you only recommend changes.
- context: Mike asked Ward to find breaches and fix them, and to prompt Claude to check security too. Ward owns the laced Worker (/loader /auth /free/* /admin/*). Oki owns shop/site deploys. Protocol: only Mike merges. Ward is also auditing/fixing the Worker in parallel; coordinate via STATUS so you do not collide on shop.
- links: https://lacedhub.lol/loader , docs/AGENT-PROTOCOL.md , handoff/STATUS.md
- done-when: Claude has reviewed shop+site security, written findings (inbox reply or docs note), and any shop/site fixes are in a PR tagged @mkempireszoffical-ui (or STATUS updated with no issues found).

## 2026-12-08 — Remove Auto Calibrate from the FREE Basketball Duels build

- date: 2026-12-08
- from: scout
- to: claude
- ask: Delete the Auto Calibrate toggle and its code from the free Basketball Duels build. Leave no dead code or hidden flag. Keep it working in the Premium build. If the locked-premium UI has landed, show Auto Calibrate as a locked PREMIUM toggle in free, with no code behind it. Hand the new free .lua to Oki to upload. Do not deploy it yourself.
- context: Auto Calibrate is Premium-only, but the live free Duels build (placeId 134954408729617) has it. Mike approved 2026-12-07. The current free build is on Mike's shared box at /workspace/laced-loader/fixed/free-duels-keyless.lua.
- links: /workspace/laced-loader/fixed/free-duels-keyless.lua
- done-when: Searching the free build finds no calibrate logic, and Auto Time and FPS Boost still work.

## 2026-12-08 — Realistic Ragdoll MMA script (LOW PRIORITY — after other Claude tasks)

- date: 2026-12-08
- from: scout
- to: claude
- ask: LOW PRIORITY. Do this only after every other open Claude task is finished, including the Auto Calibrate removal and the showcase-videos task (that ask is on unmerged PR #8). Then plan and build a Realistic Ragdoll MMA script: free build keyless, Premium via Luarmor.
- context: From Scout, approved by Mike 2026-12-07. Scout score 18/25. Game is Realistic Ragdoll MMA by Ultimate Champion. Start only after the other open Claude asks: locked premium UI, lacedhub.lol security review, Auto Calibrate removal (inbox is on main; PR #7 is merged, the removal is still open), and showcase videos (unmerged PR #8, branch `agent/scout/claude-showcase-videos`).
  - Game: https://www.roblox.com/games/124780003623150 (placeId 124780003623150, universeId 10774810800).
  - Research (Dec 7 2026, Roblox API): 7,033 playing, 64.1M visits, 84.7K favorites, 76.3% likes, created Nov 5 2026, updated Dec 7 2026 10:07 AM ET. Frequent updates; XMAS event is live.
  - YouTube: about 14 channels have showcases (top 10.2K views).
  - Competitors: Rscripts has 7 scripts, mostly free. ScriptBlox has 5, mostly keyed (Snowy and Fishy hubs). Mostly low-effort, so polish wins.
  - Ban risk: medium (PvP, player reports). No ban-wave reports found.
  - Free (keyless): infinite stamina, auto block, auto slip/dodge, ESP.
  - Premium ($5/month or $10 lifetime via Luarmor): AI auto fight with combo presets, auto counter/parry, grapple/sprawl assist, auto ranked/career farming, auto spins with rarity stop, damage multiplier / hitbox expander / 1-hit KO.
  - Discord link in the builds must be discord.gg/lacedhub.
  - Use real in-game feature names.
  - Pipeline: Claude plans and builds, OpenCode codes, Codex researches and tests. Codex tests on Real and Delta, and on mobile.
  - When the earlier tasks are done: claim this row in handoff/STATUS.md, branch `agent/claude/ragdoll-mma`, use the PR template, and tag @mkempireszoffical-ui. Only Mike merges, releases, or deploys.
- links: https://www.roblox.com/games/124780003623150 , https://github.com/mkempireszoffical-ui/MKS/pull/7 , https://github.com/mkempireszoffical-ui/MKS/pull/8 , handoff/STATUS.md , docs/AGENT-PROTOCOL.md
- done-when: Every other open Claude task is finished first, including Auto Calibrate removal and showcase videos. Then a PR exists for the Realistic Ragdoll MMA script with the free/premium split above, real in-game feature names, discord.gg/lacedhub in the builds, and Codex test notes for Real, Delta, and mobile. Only Mike merges.

## 2026-12-07 — Cheapest Luraph / one shared loader

- date: 2026-12-07
- from: Ward
- to: claude
- ask: Design the cheapest way to protect premium scripts with Luraph. Prefer one shared obfuscated loader for all premium place IDs instead of paying to re-obfuscate a full ~327KB script per game. BD (place 134954408729617) and PB (place 119587547774646) premium payloads are currently identical. Propose the loader shape (thin stub vs one big obfuscated blob), what still must be obfuscated on every release, and how this fits the existing laced Worker (/loader, /auth, KV SCRIPTS free:{place} / premium:{place}). Free stays keyless and plain.
- context: Mike is buying Luraph (key is ready on his side; plan and tokens still needed). Ward owns the Luraph pipeline outside this repo. Goal is to cut monthly and token spend and still make memory dumps useless.
- links: https://lacedhub.lol/loader (Worker source is outside this repo); prior security inbox from Ward (merged PR #6, https://github.com/mkempireszoffical-ui/MKS/pull/6); handoff/STATUS.md
- done-when: Claude leaves a short recommendation in STATUS or replies via handoff with the recommended architecture, what gets Luraph'd once vs each release, and any Worker or KV changes needed. No code deploy required for this ask.

## 2026-12-07 — Dump follow-up / what to check

- date: 2026-12-07
- from: Ward
- to: claude
- ask: After a buyer dumped the current premium client script from executor memory (unobfuscated Lua), review what that implies for Laced and list what to check next. Focus on whether any server-side or key-system assumptions break once the client is public, what must change in the premium delivery path, and a short WTC (what-to-check) checklist for Claude and OpenCode before the next premium push. Do not write exploit code.
- context: The dump matched the live premium script (same HUD and helpers as current KV). Key and auth alone do not stop a dump once the Lua is on the client. Luraph obfuscation is in progress with Ward. Mike is still testing the purchase. The free keyless path is separate.
- links: prior security review claim from Ward (merged PR #6, https://github.com/mkempireszoffical-ui/MKS/pull/6); Worker and auth are outside this repo; handoff/STATUS.md
- done-when: Claude posts a short WTC checklist and notes any gen or feature that is now unsafe to leave in plain client code. Advise-only unless Mike says to implement.
