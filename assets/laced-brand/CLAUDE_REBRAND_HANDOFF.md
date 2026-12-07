# Claude handoff — Laced brand (supersedes Orynth)

Owner correction on 2026-12-01: **Do not use Orynth.** The full ORYNTH wordmark looked bad and the generated Jupiter looked stretched. The owner wants **Laced**, with a single chrome **L** as the icon, based on the small silver-glint motion of the Discord reference. The detailed Jupiter must retain its original circular proportions. The `Orynth Brand` folder is rejected history, not source material.

Codex created the corrected local assets here:

- `laced-icon-1024.png`: square icon, one clear stylized L over the original detailed circular Jupiter; black background.
- `laced-icon-512.png`: compact static Discord/UI version.
- `laced-icon-energy.gif` and `.webp`: **current animated choice**. Jupiter/ring gently rock as a rigid circular layer, the L has a small scale pulse, a brighter sheen travels down the metal stem then across its foot, and a soft halo/stars breathe. No floating crosshair. Keep the GIF for Discord and the WebP for other previews.
- `laced-icon-glint.gif` and `.webp`: older subtle version, superseded after owner asked for more motion. Do not use it as the final icon.
- `laced-mark-transparent.png`: transparent composite for in-game splash and panels.
- `laced-discord-icon.png` and `laced-discord-icon-animated.gif`: direct-use aliases for the static/animated server icon.
- `laced-discord-banner-960x540.png` and `laced-discord-banner-animated.gif`: centered icon-only server banner and loop.
- `laced-promo-1920x1080.png`: wide marketing background, logo left with clean space for future copy.
- `laced-youtube-banner-2560x1440.png`: centered icon-only channel art.
- `laced-ui-mark-64.png`, `-128.png`, `-256.png`, `-512.png`: transparent in-game marks at native target sizes.
- `laced-free-badge.png`, `laced-premium-badge.png`, `laced-watermark.png`: simple UI tier/watermark assets. Their text is separate from the planet and remains readable.
- `build_icon.py`: reproducible local motion/compositing script; scales the original Jupiter uniformly. Never stretch the planet.
- `build_pack.py`: reproducible derivative sizes, banners, badges and animation.

**Implementation assignment:** Rebrand Practical Basketball and Basketball Duels as Laced across Free/Premium, splash, panel, watermark, UI text, config labels, loading screens and release drafts. Keep the existing UI layout and gameplay behavior. Use the PNG in Roblox UI (GIF is for Discord/social, not ImageLabel); implement in-game glints with a few tweens if desired. Do not place the full word LACED across the planet. Text on menus can be plain UI text separate from the icon. Preserve existing config, keys, entitlements, calibration and dribble binds; migrate labels/paths carefully. Check for old MKS and Orynth **user-facing** strings. Never rename internal persisted keys just for appearance.

**Verification:** Inspect at 48 px, 64 px, 256 px and at normal gameplay distance. Confirm the L reads as L, the planet remains round, no image stretching/clipping, Free and Premium render, no duplicated intro/UI roots on reload, no lost saved settings, no regression in Auto Time/dribble/guard. Record screenshots, source/deployed paths and measured FPS. Review the known Basketball Duels functional backlog separately; this brand pass does not imply those features are complete. Do not upload, publish or change live Discord/Roblox assets without owner approval.

## Heavy implementation prompt

This is the owner-approved visual rebrand. Treat the new **Laced** icon and full pack in this folder as the only current artwork. The user said “okay now update all of the packs”; Orynth and the old MKS lettering are obsolete for user-facing presentation. Preserve the source files and old config locations for migration, but no Orynth image or wording should appear in any new build.

### 1. Audit and asset mapping

- First inventory the current Practical Basketball and Basketball Duels source, runnable Real copies, Free/Premium variants, Luarmor staging, loaders, splash screens, menu labels, watermark, configuration text, status strings, Discord bot/channel draft text, and promotional drafts. The source might have advanced since Codex's 2026-11-28 audit; verify current files before editing.
- Write a before/after mapping for every replaced asset and every visible brand string. Internal file/key names may remain `MKS` until safely migrated; user-visible surfaces must say **Laced**.
- Copy only the selected assets from this pack into the correct local asset folder for each build. Keep names stable. Use the existing `getcustomasset` resolution pattern and a clean fallback if the executor cannot load a local asset. Do not paste base64 into scripts or fetch these files remotely at runtime.
- Roblox ImageLabel cannot play the GIF/WebP. Use the transparent PNG with a small TweenService-based logo reveal and optional glint overlay in-game. The GIF/WebP files are for Discord/social/promo. Avoid per-frame Instance creation and avoid letting animations stack on repeated loads.

### 2. Visual integration

- Practical Basketball: replace the central MKS artwork with the Laced **L + circular Jupiter** mark; keep the approved galaxy navigation behavior and categories. Fit the transparent mark so the whole ring is visible. Preserve the loading screen's transparent logo-only treatment and the category transition motion. Replace old header marks, watermark and tier badges with this pack.
- Basketball Duels: keep the compact vertical panel format the owner liked. Replace the header, intro and faint panel art with a properly sized Laced mark. Give the panel a more polished graphite/silver hierarchy and short open/close and control transitions, while keeping live shot stats readable. Do not expand it into a giant dashboard.
- For both games: user-facing product name is **Laced**; use `Laced Free` and `Laced Premium` where a tier name is needed. Do not put the full word across the planet. Render any menu text as separate UI text. Keep all images fitted at their source aspect ratio and check 48px Discord icon readability.
- Keep Free visually complete even though its feature set is narrower. Keep iconography and copy consistent across tiers. Ensure a dark background never makes the planet disappear.

### 3. Animation and performance

- Existing animated Discord icon: 48-frame `laced-discord-icon-animated.gif`. Existing animated banner: 24-frame `laced-discord-banner-animated.gif`. Use as supplied; don't reconstruct a floating crosshair glint or distort Jupiter.
- In-game, a brief entrance followed by restrained idle motion is enough: a small whole-planet/ring rock, a tiny L pulse, a sheen clipped to the L, and sparse stars. Pause/stop it while hidden and during gameplay-sensitive moments. Add a reduced-motion setting. Keep no permanent on-screen launcher unless the owner's existing keybind behavior calls for one.
- Test menu hidden/open FPS, reload count, connection/tween cleanup and low viewport sizes. Do not claim “optimized” without measured before/after FPS and root/connection counts.

### 4. State and release safety

- Do not reset or overwrite calibration, dribble binds, combo config, paid entitlement, existing key data or user settings just to change a name. If changing paths, migrate and back up before switch; then test reload and teleport. Keep Free/Premium feature gating as recorded in the brain.
- Do not change gameplay logic in the visual pass. If a gameplay issue surfaces during regression testing, document and fix it as a separate task with a live test. Preserve the current unfinished-feature list; a new brand does not turn a partial Premium feature into a tested one.
- Draft changes to Discord labels, server imagery, bot branding and sales materials for review. Do not upload, publish, modify a live server, alter the $5 paid price, or change Luarmor/key rules without specific owner approval.

### 5. Proof to provide at handoff

- Before/after screenshots at actual game viewport for both games, Free and Premium; include a 48px/64px icon preview and server banner crop.
- One loading and one menu transition capture showing the new mark, without stretched ring or duplicate roots.
- Exact changed source and runnable paths, asset map, config migration result, and a search report for leftover visible `MKS`/`Orynth` strings.
- Live regression outcomes for Auto Time, one dribble/combination, and Auto Guard in the appropriate practice/CPU modes. Separate unverified outcomes from passes.
- FPS/instance counts with UI closed and open, plus reload/teleport check. Do not call the rebrand done until these are reported.
