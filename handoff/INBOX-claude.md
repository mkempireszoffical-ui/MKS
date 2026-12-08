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
