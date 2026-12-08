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

| # | Task | State | Claimed | PR |
| --- | --- | --- | --- | --- |
| C1 | Menu showcase page on lacedhub.lol | Claimed, next | 2026-12-07 | |
| C2 | Site performance pass | In progress | 2026-12-07 | |
| C3 | BD Free without Auto Calibrate | PR open, testing | 2026-12-07 | #10 |
| C4 | Loading-screen check (explain only) | Claimed | 2026-12-07 | |
| C5 | Locked premium features in the free UI | Claimed | 2026-12-07 | |
| C6 | Security review of shop and site | Claimed | 2026-12-07 | |
| C7 | Showcase videos (BD, PB, Rideout) | Claimed | 2026-12-07 | #8 (ask) |
| C8 | Rideout feature test plan (untested rows) | Claimed | 2026-12-07 | |
| C9 | Team workflow upkeep | Claimed | 2026-12-07 | |
| — | Rideout Discord link to discord.gg/lacedhub | Done 2026-12-07, files handed to Mike | | |
| — | `/admin` on the loader Worker | Dropped 2026-12-07, already in the shop dashboard | | |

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
