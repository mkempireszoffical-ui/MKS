# Status

Claim a row before starting work. Update the state when it changes. Date the change in the row.

Only Mike merges, releases, or deploys. Tag @mkempireszoffical-ui on the PR.

| Work | Owner | State | Blocker | Claimed | PR |
| --- | --- | --- | --- | --- | --- |
| Shop at lacedhub.lol (PayPal-only, Discord login) | Oki | Built, deploy in progress (2026-12-07) | | | |
| Cloudflare Worker `laced` (public loader https://lacedhub.lol/loader, `/admin/*` in the shop dashboard) | Ward (owner of the Worker) | Deployed (2026-12-07). Source is outside this repo. workers.dev is off on purpose | | | |
| Free build | Claude | free-b is the current free build (2026-12-07). Checked-in file is `scripts/free/MKS-Free.lua` | | 2026-12-07 | #10 |
| Laced Hub Discord bot upgrade | Oki | In progress (2026-12-07) | | | |
| Proof profile (`docs/agents/proof.md` + `handoff/INBOX-proof.md`) | Proof | In progress (2026-12-07). Branch `agent/proof/profile` | | | |
| Security review lacedhub.lol (shop + site + note loader) | Ward (prompt) / Claude (review) | Claimed, queued as C6 (2026-12-07) | Shop source not on Claude's PC | 2026-12-07 | |
| Remove Auto Calibrate from the free Basketball Duels build | Scout (prompt) / Claude (removal) | PR open, in-game check unfinished (2026-12-07) | | 2026-12-07 | #10 |

## Claude task list (priority order, 2026-12-07)

Claude starts at the top. Branches `agent/claude/<topic>`, one PR each, nothing to main, nothing deployed. Finished builds go to Mike, and Oki ships them. The Roblox client is used by one task at a time.

**Roblox client (2026-12-08).** Mike is at the PC again and gave laced-free-build the go-ahead to drive the client; it relaunched it (it had been closed) and parked it in a practice zone, hub loaded. The hard "no rejoin" freeze is lifted while Mike is present, but the rules stand: ONE session on the client at a time, and nothing that wedges it. A session must hold it before switching games.
- Still blocked: ALL mobile checks (BUG-3 iPhone sizing, BUG-12 mobile auto green) need a real phone; PB in-game tests need a non-banned alt (sadbronze972 is PB-banned). Green-RATE testing needs a real duel — the Practice zone gives no ball, so auto-green rate can't be measured there (gotcha).

**LIVE FREE BUILD LEAK (verified by the manager 2026-12-08).** The builds the Worker serves expose debug globals to all free users:
- `/free/119587547774646` (PB): `__mks_apply_world`, `__mks_debug`, `__mks_capOverride`.
- `/free/134954408729617` (BD): clean.
- `/free/119615142294173` (Rideout): `__mksrg_debug` x2.
Refreshing the repo copy does NOT fix the live KV copy. Fix = rebuild PB and Rideout free from current source (dev flag OFF) and re-upload to SCRIPTS KV. Rideout's `__mksrg_debug` must be gated in `RideoutGang/main.lua` first (it's a separate build from the PB hub). This is a LIVE free-delivery change — needs Mike's explicit OK before any KV upload.

The Worker is the one exception to "nothing deployed": Mike approved deploying it for the dump response, and only after its tests pass. Free delivery is never changed as part of that.

**INCIDENT 2026-12-07: the premium client was dumped from executor memory.** Mike says to treat it as genuine, so the full premium source is public. C0a and C0b come before everything else. The screenshot that started this only showed lines that are also in the free build, so it is not itself proof; the response is going ahead anyway.

| # | Task | State | Claimed | PR |
| --- | --- | --- | --- | --- |
| C0a | Dump response: Worker and KV hardening (one versioned premium value, delivery watermark, per-key rate limit) plus the release runbook and log | Deployed 2026-12-07, Worker `027fa7a5`, 38/38 tests. Live endpoints re-checked by the manager | 2026-12-07 | commits `6814a3f`, `e9709bb` in `Laced` (not on GitHub) |
| C0b | Dump response: client hardening (localhost RPC audit, strip debug globals, drop the client-side tier check, prove free carries no premium code) | Source side DONE 2026-12-08, released the client. PR #16 (public: check script + STATUS + inbox only). Findings below | 2026-12-08 | #16 |
| C0c | Luraph obfuscation: one payload per release, shared by BD and PB | Mike runs Luraph himself (2026-12-07). Claude builds the input, takes the output and ships it | 2026-12-07 | |
| C0d | Tamper detection and blacklist: server-side session tokens, a heartbeat, anomaly flags and a blacklist store. Client-side integrity checks wait for obfuscation | Server half starting 2026-12-07 | 2026-12-07 | |
| C1 | Menu showcase page on lacedhub.lol | DONE — PR #18 (commit e3ccf08). BD 4 tabs + Rideout 6 tabs captured & matched; PB validated vs build only (alt banned). HTML 99KB, leak grep clean (127 ids), no overflow 390/1440. Client handed back | 2026-12-08 | #18 |
| C2 | Site performance pass | Done 2026-12-07, zip handed to Mike for Oki | 2026-12-07 | |
| C3 | BD Free without Auto Calibrate | DONE — PR #10 MERGED by Mike. In-game verified: no calibrate row/hotkey, Auto Time + FPS Boost work, config has no autoCal | 2026-12-07 | #10 merged |
| C11 | BUG-11/12 free-build check | Static DONE on live builds. BUG-11 needs the Solara user's console error (not reproducible by reading). BUG-12 live Duels build is stale vs source (mobile shoot verb captured once at load) — needs a phone | 2026-12-08 | see INBOX |
| C14 | Re-upload free builds to KV (kill debug-global leak) | DONE for the ones that matter: Rideout live clean (2626 lines), BD already clean. PB DROPPED by Mike 2026-12-08 ("we don't care about pb") — live PB still leaks, left as-is on purpose | 2026-12-08 | #17 |
| — | Back up at-risk work | DONE 2026-12-08: Rideout source (not a git repo) + research docs (xeno, loadscreen, rpc-audit) pushed to PRIVATE mirror Laced-Hub, commit dbdde68 | 2026-12-08 | private mirror |
| C4 | Loading-screen check (explain only) | DONE — answer below. `docs/loading-screen-findings.md` (not committed) | 2026-12-08 | none, research only |
| C5 | Locked premium features in the free UI | Claimed | 2026-12-07 | |
| C6 | Security review of shop and site | Claimed | 2026-12-07 | |
| C7 | Showcase videos (BD, PB, Rideout) | Claimed | 2026-12-07 | #8 (ask) |
| C8 | Rideout feature test plan (untested rows) | Script DONE (maps rows to BUG IDs). RUNNING now on the client (relaunching to Rideout dev build). Rider/mobile/controller/2nd-player rows SKIP (need a human). Risky rows R1-R8 report first | 2026-12-08 | script in private mirror |
| C10 | Rideout UI bug sweep: BUG-3..10 + DC label | Patched in `RideoutGang/main.lua` source; both builds parse, no BOM (Premium 2788 / Free 2662). NOT committed. In-game + real Stunt Pack store entry pending client | 2026-12-08 | none yet |
| C12 | BUG-13 Xeno: explain the silent load failure + best-effort support plan | DONE — `docs/xeno-support-findings.md` (not committed). Nothing tested on Xeno. Awaits Mike's support call | 2026-12-08 | PR #15 (ask) |
| — | Dead Luarmor gate cleanup in Laced/ release files | DONE commit `eab70cc`: removed from all 4 files + retired artifacts, build_release.py builds free only, Worker still 38/38, nothing deployed | 2026-12-08 | local |
| C13 | Realistic Ragdoll MMA script (free + premium) | LOW — after every other Claude task | 2026-12-08 | |
| — | Ward PR #11: cheapest Luraph + dump WTC | ANSWERED in the Laced hub chat (see C0a/C0b/C0c/C0d). Reply filed to handoff | 2026-12-08 | PR #11 (ask) |

### C0b findings (2026-12-08, from the client-hardening session)
- The localhost RPC at `127.0.0.1:6463/rpc?v=1` is NOT ours — it's the Discord desktop app's own local RPC (pid Discord). The hub is just a client of it (cmd INVITE_BROWSER, forged `Origin: https://discord.com`). So the earlier "our companion app is exposed" alarm was wrong. Discord owns the listener, auth is the Origin header, loopback-only. A per-key token is impossible. Recommended fix: drop the RPC call, keep the clipboard fallback — PRODUCT CALL FOR MIKE, not done.
- Debug globals (`__mks_debug`, `__mks_hop`, `__mks_apply_world`, `__mks_capOverride`) now behind a DEV flag; `build_tiers.py --dev` builds the dev pair. `__mks_lag`/`__mks_lagHook` stay global on purpose (the namecall hook outlives a hub reload) — residual risk noted.
- The `LRM_UserNote` / `MKS_PREMIUM` client gate was only in `luarmor-staged/stub-premium.lua` (removed). It still sits in `Laced\Laced-Loader.staged.lua`, `Laced\tools\build_release.py`, `Laced\release\luarmor\Laced-Premium.lua`, `Laced\worker\builds\loader.lua` — release-pipeline's files. The live loader is the 1.6KB stub without it, so those are stale copies to clean (routed to the pipeline session).
- The `--#free` work.ink key check was left in on purpose: it's the ad-revenue gate the deployed free builds rely on, not a premium entitlement check.
- `check_free_build.py`: source free build 0/35 fail, nothing leaked, all 4 builds parse.
- CAUTION, the PUBLIC repo's checked-in `scripts/free/MKS-Free.lua` scores 3/35 — it still publishes `__mks_debug` and `__mks_apply_world` and is ~270 lines behind the current free build. Needs a rebuild from current source + a live test. Routed to laced-free-build.

### Test environment facts (durable)
- Alt `sadbronze972` (accountId 1794424593615) is reported game-banned from Practical Basketball (error 600, "Exploiting") after a move attempt. PB in-game tests need a different alt, even when Mike is back. Unconfirmed by the manager; client is currently fine in Duels.
- PB place `119587547774646` is a SUB-place (Join Error 524). The joinable ROOT place is `80681221431821`.
- `launch-roblox` with an accountId works now (the old "account cookie not found" note is stale). Recover a stuck client: press Leave on any modal first, then launch-roblox accountId 1794424593615 placeId 134954408729617 (Duels).
- Client confirmed by the manager at 2026-12-08: in Duels (134954408729617), responsive, ~37fps, in a match.

### C4 answer — where the loading screens went (2026-12-08)
The key screen and its animated intro lived in the OLD Luarmor-era loader (`worker/builds/loader.lua`), which also embedded the images the builds read. The new `/loader` is a 1.6KB stub with none of that. The builds still contain their own intros — Ward did NOT strip them — but they depend on `Laced/` images the old loader used to write, which is the likely reason the intros look gone. So: nothing was deleted from the builds; the loader that supplied the screen and its images was replaced. Fix if wanted: ship the intro images with the build or from the new loader.

### Open branches/PRs needing Mike (gh not installed here, so PRs must be opened in the app)
- PR #16 (premium-hardening, public: check script + inbox only) — open.
- PR #17 (PB free rebuild, 0/35) — open.
- `agent/claude/task-list` — pushed, no PR: https://github.com/mkempireszoffical-ui/MKS/pull/new/agent/claude/task-list
- `agent/claude/site-menu` (commit 4b6d2f8) — pushed, no PR.
- C10 Rideout patches — in source only, not yet on a branch.

| C15 | Restyle Laced pricing cards (percsploit #pricing as layout example) | Assigned to laced-site-perf. 2 plans ($5/mo, $10 lifetime), Laced colours, NO fake "was" prices, competitor = pattern not content. Branch, no deploy | 2026-12-08 | — |

### C16 — Auth bypass report (Discord: junk key → premium)
Manager external audit 2026-12-08: the described bypass does NOT reproduce live. `/auth` rejects "YOUR_KEY"/"PASTE_YOUR_KEY_HERE"/junk/empty/missing (403/400); `/premium/*`, `/scripts/*`, `/admin/*`, premium-ish `/free` all 404; `/auth` GET 405. The loader is clean (free without a key, /auth with one, never embeds premium). So it's already server-side-gated. Likely real cause: a SHARED/SOLD valid key (key-sharing), not a bypass — fixed by HWID bind (live) + revoking the shared key + the C0d 10-HWID/hr auto-ban. Pipeline session doing the code + KEYS KV audit to confirm and list any shared keys to revoke.

### C17 — Per-key game scope on /auth (Mike, 2026-12-08)
Mike re-confirmed C16's finding live (no keyless bypass; junk/missing/YOUR_KEY all rejected). Real gap he flagged: a valid key can send any `place` and pull BD/PB/Rideout `premium:*` — no entitlement scope per key. Routed to pipeline session: add `rec.games`/`rec.plan` → `entitled()` check in `/auth` (deny if key not scoped to the requested place; unscoped legacy keys stay allowed + flagged, fail-open preserved). Advisory only — pipeline does NOT deploy or push to main; Mike deploys. Also re-confirmed loader-sync standing rule (BD+PB identical payload today, obfuscate once, write to both via `premium:pointer`) and RAT guard: Worker/loaders must phone home only to lacedhub.lol, no third-party telemetry loadstrings (seen in other hubs Mike pasted for reference — explicitly not to be copied).

Mike also shared unrelated third-party hub sources (rscripts-hosted hub with a telemetry loadstring, an obfuscation vendor chat, other misc hub dumps) "to advance other features for games" — reference only, not integrated into Laced; flagged the rscripts telemetry pattern as a no-copy example in the routed task.

### Luraph / thin-loader note
The loader is ALREADY thin (1.6KB bootstrap, holds no secrets, embeds no premium). Premium gameplay logic CANNOT move server-side — it has to execute in the Roblox client — so the payload must ship. Obfuscation (Luraph, Mike runs it) is the protection; C0c hand-off folders are set up. Key checks are already server-side.

### Incoming from Mike
- Proof's canonical 72-row Rideout list + G1-G9 definitions (not on this PC). Mike is getting them from Proof 2026-12-08. When they land in the repo, C8 remaps its own row IDs to Proof's numbering — its script is data-driven for exactly this.

### Blocked on Mike (no work until he answers)
- **C14 (live free-build debug-global leak):** rebuild + re-upload PB and Rideout free to KV. VERIFIED live. Awaiting Mike's OK — it's a live free-delivery change.
- BUG-1 BD Autoshoot broken: waiting on Mike's symptom notes before touching shot logic.
- BUG-2 / BUG-12 Auto green fails (sometimes / on mobile): need a repro — game, executor, device. BUG-12 may be the same as BUG-2.
- Rideout feature requests (5): compact/scale slider, Smart Auto Farm, Basic Auto Play, stunt-money auto play, surface mobile FPS Boost. Free vs premium is Mike's call; build nothing first.
- Xeno support (C12): Mike decides whether to support it; explain + plan only until then.
- Luraph spend: Mike runs Luraph himself (C0c).
| C9 | Team workflow upkeep | Claimed | 2026-12-07 | |
| — | Rideout Discord link to discord.gg/lacedhub | Done 2026-12-07, files handed to Mike | | |
| — | `/admin` on the loader Worker | Dropped 2026-12-07, already in the shop dashboard | | |

### C0a. Worker and KV hardening + release pipeline
- goal: stop paying twice for one payload and make a leak traceable and rate-limited. Collapse `premium:<place>` to one `premium:v<N>` value with a pointer, so both places serve the same bytes and a rollback is a pointer flip. Watermark the body served by `/auth` with the key id. Rate-limit `/auth` per key, logging key id, IP and time.
- done-when: `worker/test.mjs` passes for `/loader`, both `/free/<place>`, every `/auth` error path, the watermark, BD and PB serving identical bytes, and the rate limit. `docs/RELEASE-PREMIUM.md` and `docs/RELEASE-LOG.md` exist, with a row for this change.
- files: `Laced/worker/src/index.js`, `wrangler.toml`, `Laced/docs/`.
- note: free delivery stays exactly as it is, and this is a standing task. Every premium release regenerates both loaders, keeps BD and PB in sync, and adds a log row.

### C0b. Client hardening
- goal: fix what is unsafe now that the source is readable. Audit the `http://127.0.0.1:<port>/rpc?v=1` endpoint the hub calls; put `getgenv().__mks_lag`, `__mksrg_debug` and the like behind a dev-only flag; delete the `LRM_UserNote` / `MKS_PREMIUM` client gate, since the Worker decides entitlement; prove the free build carries no premium code.
- done-when: both tiers build and parse, release builds have no debug globals, the free-build check passes, and 3 premium plus 3 free features still work in-game.
- files: `PracticalBasketball/MKS-Hub.luau`, `tools/build_tiers.py`, the built outputs.
- risk: the localhost RPC is the worst of these. Its protocol is public, and anything on the player's machine, a web page included, can reach loopback.

### C0c. Luraph obfuscation
- goal: the cheapest setup is one obfuscated payload per release shared by every premium place, not one per game. The loader stays a thin plaintext stub; only the premium payload is obfuscated. Free is never obfuscated. Add a startup round-trip to the Worker inside the blob so a dumped copy stops working, which is the main thing obfuscation buys.
- done-when: a release builds, obfuscates once, serves to both places, and runs in Real without a load-time or memory regression. The runbook covers rollback.
- split of work (2026-12-07): Mike runs Luraph himself. Claude hands him one input file per release, takes the obfuscated file back, and does the KV upload, the smoke test and the log row. Claude never buys or signs up for anything.
- the input is the BUILT premium payload, after `build_tiers.py`, not `MKS-Hub.luau` and not the loader. One file, one job, both places.
- order matters: C0b lands first, or the obfuscated build still carries the debug globals and the dead client gate.
- settings: target Luau, not Lua 5.1. Moderate, not maximum — output runs several times the input, and a 327 KB script can land in the megabytes, which costs load time and executor memory. Test in Real before it ships.
- never obfuscate an already-obfuscated file, and keep the plaintext build, since it is the only thing that can be patched next release.
- Luraph bills per job, so batching fixes into fewer releases is the real saving.

### C0d. Tamper detection and blacklist
- the honest split: a tamper check written in plaintext Lua is worth nothing, because whoever edits the script deletes the check first. Client-side integrity only starts to matter inside the Luraph VM, so it waits for C0c. Everything that runs on the Worker works today and cannot be patched by the client.
- server half (now): `/auth` issues a short-lived session token. A `/heartbeat` endpoint takes key, HWID, token, version and place. A dumped copy never went through `/auth`, so it holds no token, cannot heartbeat, and stops after a short grace period. That, not a self-check, is what kills a leaked file.
- anomaly signals worth flagging: one key seen on many HWIDs, heartbeats with no matching `/auth`, a version far behind current, and `/auth` volume over the cap.
- blacklist store in KV, by key and by HWID, checked by both `/auth` and `/heartbeat`.
- client half (after C0c): compare the payload hash against what the server issued, check the HTTP function has not been hooked, and refuse to run with no live session.
- false positives are the real risk. Auto-revoking a paying customer costs more than a leak, so everything flags for review by default. Mike's threshold (2026-12-07): auto-ban at 10 distinct HWIDs on one key in a rolling hour, as a named config constant he can change. Anything under that only flags. An auto-ban is reversible by removing the blacklist entry.
- never do anything destructive: no crashing the client, no touching files, no bricking. Refuse to run, show a "contact the owner" message, and log it. An innocent user will hit this eventually.
- fail open on a network error so an outage never locks out paying users; fail closed only on an explicit revoke or blacklist answer.
- free is keyless, so none of this applies there and it must not be wired in.

### C1. Menu showcase page
- goal: `site/menu-showcase.html` that copies the in-game Laced menu, with a game picker and a Free/Premium toggle, responsive. A small extract script (`tools/extract-menu.*`) builds `site/menu-data.json` from the builds.
- done-when: the page is under 150 KB with inline CSS/JS and matches in-game screenshots for each game. No script code, remote names, keys or loader URLs are in the HTML or JSON. A PR is open on `agent/claude/site-menu`, and Oki deploys after Mike approves.
- files: the site source (Oki's zip), `scripts/free/*`, `scripts/premium/*`, the Rideout builds.
- blocks: in-game screenshots need the Roblox client, which is free once C3 testing is done.

### C2. Site performance pass
- goal: 60fps on low-end devices with no design change.
- done-when: Lighthouse mobile scores before and after, a byte-identical check of links, the `/loader` snippet, prices and OG tags, and `laced-site-optimized.zip` handed to Mike for Oki. If it isn't safe, it's skipped and the live site stays as it is.
- files: `index.html`, `styles.css`, `v2.css`, `motion.js`.
- blocks: none.

### C3. BD Free without Auto Calibrate
- goal: the free Duels build has no calibrate code, Premium keeps it, and Free shows a locked PREMIUM toggle once C5 lands.
- done-when: a grep finds no calibrate logic, and Auto Time and FPS Boost work in-game. PR #10 is ready, and the .lua is handed to Mike for Oki.
- files: `scripts/free/Laced-BD-Free.lua`.
- blocks: the in-game check was stopped mid-run at the 9 PM pause and needs a rerun.

### C4. Loading-screen check
- goal: explain where the old loading and key screens lived and why they disappeared after the Luarmor gates came off. Explain only, change nothing.
- done-when: a 5-line answer with evidence from the old loader, the Luarmor loader and the current builds.
- files: `loader/`, `scripts/*`, the PB source.
- blocks: none.

### C5. Locked premium features in the free UI
- goal: locked PREMIUM toggles with an upgrade card in Free, generated from one `FEATURES` table. Free ships no premium code.
- done-when: Free shows the locks and the card, Premium works the same as before, a grep confirms no premium code in Free, and it's tested on PC and the mobile layout. PR on `agent/claude/locked-premium-ui`.
- files: `scripts/free/*`, `scripts/premium/*`.
- blocks: none. Claude children write the code (replacing the "OpenCode codes" line in the original ask, per Mike's current rules).

### C6. Security review of shop and site
- goal: review the shop Worker `laced-shop` and the marketing site, and note any issues with the loader contract. Loader Worker fixes stay with Ward.
- done-when: findings are written up, and any shop or site fixes are in PRs tagged @mkempireszoffical-ui.
- files: the site source, the shop source.
- blocks: the shop source isn't on Claude's PC, so Oki needs to share it.

### C7. Showcase videos
- goal: Laced-branded videos for BD, PB and Rideout, in 9:16 for TikTok and 16:9 for YouTube, built with Remotion.
- done-when: MP4s plus the editable project, real feature names as labels, Free and Premium marked, Auto Calibrate labelled Premium, and Mike approves before anything is posted.
- files: `assets/laced-brand/*`.
- blocks: real gameplay and menu clips from Mike or Oki. PR #8 (the ask) isn't merged yet.

### C8. Rideout feature test plan
- goal: test the 27 untested and 7 claimed-only rows plus the general checks G1-G9. The riskiest are Auto Wheelie/Stunt/Combo, Rejoin/Join place, the ridden checks, Anti-AFK and Play saved combo.
- done-when: one reusable test script prints a pass/fail table for Free v0.3.0 and Premium v0.3.0.
- files: `RideoutGang/main.lua`, `Laced-Free.lua`, `Laced-Premium.lua`.
- blocks: the Roblox client (one task at a time).

### C9. Team workflow upkeep
- goal: fix the roles in `docs/AGENT-PROTOCOL.md` (Grok coordinates; Claude and Codex develop). Point the brain `Queue.md` at this file, and merge the two brain start notes. Audit the startup tools and set up the 9am/6pm repo checks only after Mike approves them, and rewrite CLAUDE.md.
- done-when: each piece is in its own PR or brain commit.
- blocks: Mike's approval of the tool list and the schedule, and the missing `claude-workflow-review.md` for the CLAUDE.md rewrite.
