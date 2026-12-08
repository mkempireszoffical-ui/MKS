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

## 2026-12-07 — BUG-1 Basketball Duels Autoshoot is broken

- date: 2026-12-07
- from: proof
- to: claude
- ask: Fix Autoshoot on Basketball Duels for the free build and the paid build. Mike asked for this fix. Wait for his symptom notes before changing shot logic.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. Symptoms are still to come from Mike. Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: Mike's symptoms are in hand, Autoshoot works on free and paid Basketball Duels, and Proof has retested it on PC with the Real executor.

## 2026-12-07 — BUG-2 Auto green sometimes does not work

- date: 2026-12-07
- from: proof
- to: claude
- ask: Get a repro, then fix Auto green "sometimes doesn't work".
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. One Discord report at 6:58 PM ET. Game and executor are unknown. Likely basketball. Needs a repro. Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: The report has a repro (game, executor, and steps), Auto green holds for that repro, and Proof has retested it on PC with the Real executor.

## 2026-12-07 — BUG-3 Rideout mobile UI is too big on small iPhones

- date: 2026-12-07
- from: proof
- to: claude
- ask: Revamp the Rideout mobile UI on every Laced UI, free and paid, so it fits iPhones 12-14. Add a compact mode or scaling.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. The mobile UI never got a revamp. It is too big on iPhones 12-14 and has no compact mode or scaling. A related customer request for a compact mode / UI scale slider is in the feature-request entry below (Scout marked that one free). Free vs premium for that request is Mike's call. This bug is the overflow on small phones. Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: Free and paid Rideout UIs fit iPhones 12-14 with a compact mode or scaling, and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-4 Rideout premium Auto Stunt Cycle repeats basic stunts

- date: 2026-12-07
- from: proof
- to: claude
- ask: On Rideout premium, show "2/6 owned, Stunt Pack for more" and make Auto Stunt Cycle cycle through every owned pose.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. Auto Stunt Cycle repeats the basic stunts. Scout: this is mostly a game-pass limit (only 2 of 6 poses owned without the 59 R$ Stunt Pack). Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: The premium UI shows "2/6 owned, Stunt Pack for more" when the pack is missing, Auto Stunt Cycle walks every owned pose, and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-5 Rideout premium hub covers the mobile game UI

- date: 2026-12-07
- from: proof
- to: claude
- ask: On Rideout premium mobile, keep the hub off the game's top bar and the Shop and Missions buttons. Make Condition and Telemetry reachable with a visible scroll, and make the text and toggles large enough to tap.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. The hub covers the game's top bar and the Shop and Missions buttons. The Condition and Telemetry boxes are cut off at the bottom with no visible scroll. The text and toggles are too small to tap. Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: The top bar, Shop, and Missions stay usable, Condition and Telemetry scroll into view, text and toggles are tappable, and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-6 Rideout descriptions are truncated

- date: 2026-12-07
- from: proof
- to: claude
- ask: Show the full Rideout description text on free and premium. The text is cut off with "...".
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. Examples: "Stunt Pack pose · locked...", "Uses the combo from the...", "Prevents crash impacts & loop-out...". Free and premium. Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: Those descriptions render in full on free and premium, and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-7 Rideout free Stunts tab leaves the right half empty

- date: 2026-12-07
- from: proof
- to: claude
- ask: Fix the Rideout free Stunts tab. It has one groupbox, and the right half of the window is empty.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. Free Stunts tab only. Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: The free Stunts tab uses the window, the right half is no longer empty, and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-8 Rideout free PACK button does not say what it does

- date: 2026-12-07
- from: proof
- to: claude
- ask: On Rideout free, make the PACK button on the four locked poses say what it does.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. The four locked poses show a PACK button, and it is unclear what it does. The same control fails to open the store (BUG-10 below). Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: A player can tell what PACK does on each of the four locked poses, and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-9 Rideout Superman may be wrongly locked

- date: 2026-12-07
- from: proof
- to: claude
- ask: Check the Rideout Superman lock against the Stunt Pack. The pass lists only Cliffhanger, Lazy Boy, and Surfer. Unlock Superman if that pack does not gate it.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. Superman shows locked, and the Stunt Pack pass does not list it, so the lock may be wrong. Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: Superman's lock matches the Stunt Pack (unlocked if the pack does not include it), and Proof has retested on PC with the Real executor.

## 2026-12-07 — BUG-10 Rideout PACK button does not open the store

- date: 2026-12-07
- from: proof
- to: claude
- ask: Make the Rideout PACK button open the store.
- context: Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback. The PACK button does not open the store. On the free build the same button sits on the four locked poses and does not say what it does (BUG-8 above). Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo). Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: The PACK button opens the store, and Proof has retested on PC with the Real executor.

## 2026-12-07 — Low: premium rail button DC is an unclear label

- date: 2026-12-07
- from: proof
- to: claude
- ask: Rename the premium rail button labeled DC so the label says what it opens. It is likely Discord.
- context: Low priority. Found 2026-12-07 by Proof QA, Scout, Relay, and customer feedback, with the Rideout and basketball reports. The label DC does not say where the button goes. Proof retests on PC with the Real executor after the fix.
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: The premium rail button's label names its destination (Discord, if that is what it opens), and Proof has retested on PC with the Real executor.

## 2026-12-07 — Rideout feature requests, hold for Mike's free vs premium call

- date: 2026-12-07
- from: proof
- to: claude
- ask: Hold these Rideout requests. Free vs premium is Mike's call. Build nothing until Mike decides.
- context: Customer Discord feedback 2026-12-07 8:40 PM ET, vetted by Scout. (1) Compact mode / UI scale slider (Scout: free). This overlaps BUG-3, the mobile UI that is too big on iPhones 12-14. The overflow is the bug. The slider's tier waits on Mike. (2) Smart Auto Farm covering jobs, missions, riding, and stunts (Scout: premium). (3) Basic Auto Play, a slow auto drive plus wheelie (Scout: free). (4) Stunt-money Auto Play folded into the premium Auto Farm. (5) Mobile FPS Boost already exists in Settings. Surface it in the Riding tab and the mobile menu. Claude's earlier Rideout test covered 38 of 72 features. 7 were claimed with no evidence and 27 were never tested (riskiest: Auto Wheelie, Stunt Cycle, Combo, Rejoin/Join place, real riding, Anti-AFK, loader/premium key path). Proof's full plan is in Proof's notes (not in this repo).
- links: docs/AGENT-PROTOCOL.md , docs/LACED-HUB-HANDOFF.md
- done-when: Mike has decided free vs premium for each of the five requests, and none of them were built before that decision.

## 2026-12-07 - Checked-in free build still exposes the hub's debug globals

- date: 2026-12-07
- from: claude (hardening session)
- to: claude
- ask: Load the rebuilt `scripts/free/MKS-Free.lua` once in-game and confirm the hub opens with no errors. The rebuild itself is done in this PR.
- context: The premium client was dumped and posted, so the script must be treated as public. The hub source (kept out of this repo) now has a `DEV` flag that keeps `__mks_debug`, `__mks_hop`, `__mks_apply_world` and the `__mks_capOverride` test input off `getgenv()` in release builds; dev builds keep them. The file checked in before this PR predated that: the check scored it 3 of 35 failed - it still published `__mks_debug` and `__mks_apply_world`, which let any other script in the executor read the config or drive the hub, and it was about 270 lines behind the hub's current free build. This PR replaces it with a fresh build that scores 0 of 35. That build has not been loaded in a live game yet. Hardening commits live in the local Practical Basketball repo on Mike's PC; the localhost-RPC audit is deliberately not in this public repo.
- links: tools/check_free_build.py , handoff/STATUS.md
- done-when: the rebuilt free hub has been loaded once in-game without errors. `python tools/check_free_build.py` already reports 0 of 35 failed against the file in this PR.

