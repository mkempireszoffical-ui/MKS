# Laced Hub handoff

This note accompanies the Laced brand assets in `assets/laced-brand/`. It records the project state for an agent joining the repository. Check live deployment and the owner's current instructions before changing release behavior.

## Product and delivery

- Laced Hub has Free and Premium tiers. Practical Basketball, Basketball Duels, and Rideout Gang have active hub work; Slap Volleyball and Soccer Frenzy 3 have been researched but are not shipped hub builds.
- The public player entry point is `https://lacedhub.lol/loader`. The Cloudflare Worker serving that URL is outside this GitHub repository. Files in this repository are not proof of what is live.
- The staged loader in this PR is historical. Its key screen and raw GitHub URLs are not the current source of truth for the live player loader. Verify the Worker before modifying or publishing it.
- `scripts/free/MKS-Free.lua` in this PR is an older staged file. Current local Free and Premium tier builds and their source live outside this repository. Do not claim this PR contains the current game scripts.
- Do not merge, release, deploy, or upload to Luarmor based solely on this note. Review the build, test on the target device, and get the owner's release direction.

## Current development notes (December 7, 2026)

- Practical Basketball Free received a mobile menu hide and reopen flow, and its Discord invite button was repaired. Controller timing changes were built, but physical controller validation was still outstanding in the latest Codex handoff.
- Basketball Duels Free received touch and controller shot path changes. Hardware validation was still outstanding in that handoff.
- Rideout Gang has a redesigned sidebar, search, compact rail, ring menu, and intro behavior in local source. The local Free and Premium builds were tested on PC; mobile and controller are not yet verified. The current redesign was not released at the time of this note.
- Premium authentication work is changing. Before editing keys, HWID binding, routes, or tier loading, obtain the current private key system handoff from the owner and check the deployed Worker. Never put keys, webhooks, customer identifiers, or private configuration in this public repository.

## Agent workflow

- Read `docs/AGENT-PROTOCOL.md` and `handoff/STATUS.md` before editing. Record what changed, what was tested, and what remains unverified.
- Preserve existing executor storage and compatibility behavior unless migration is explicitly planned. Old `MKS` names may still be protocol or storage identifiers even when the UI says Laced.
- Treat brand art under `assets/laced-brand/` as design source material. The latest `lacedhub-discord-wordmark.png` uses the silver L mark and spells the invite `discord.gg/Lacedhub`.
- The private Laced Agent Brain contains deeper decisions and test records. Request access through the owner rather than copying private notes into this public repository.

## Visual assets

`assets/laced-brand/` contains the chrome L source, static and animated icons, banners, invite wordmark, Discord role icons, the Discord boost pack, and the scripts used to build several assets. See `assets/laced-brand/README.md` and `assets/laced-brand/ASSET-MANIFEST.md` for the file inventory.
