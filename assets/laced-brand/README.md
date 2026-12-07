# Laced brand assets — 2026-12-01

The approved mark is a single chrome **L** over the original round black-and-silver Jupiter. The planet is uniformly scaled. The rejected Orynth wordmark and earlier weak glint loops are not part of the current packs.

## Ready to use

| Asset | Size | Use |
|---|---:|---|
| `laced-discord-icon.png` | 1024×1024 | Server icon, static |
| `laced-discord-icon-animated.gif` | 512×512, 48 frames | Animated server icon |
| `laced-icon-energy.webp` | 512×512, 48 frames | Animated WebP preview |
| `laced-discord-banner-960x540.png` | 960×540 | Static Discord banner |
| `laced-discord-banner-animated.gif` | 960×540, 24 frames | Animated Discord/social banner |
| `laced-promo-1920x1080.png` | 1920×1080 | Promo/video background with open space for text |
| `laced-youtube-banner-2560x1440.png` | 2560×1440 | YouTube channel art base |
| `laced-mark-transparent.png` | 1024×1024 | Transparent icon for in-game splash/panels |
| `laced-ui-mark-64.png`, `-128.png`, `-256.png`, `-512.png` | Square | Native-size in-game UI marks |
| `laced-free-badge.png`, `laced-premium-badge.png` | 720×180 | Tier badges |
| `laced-watermark.png` | 420×100 | In-game watermark |

Roblox UI uses PNG images and tweens; it cannot play these GIFs as ImageLabels. The animation files are for Discord and social media. No asset has been uploaded or published.

See `CLAUDE_REBRAND_HANDOFF.md` for the full implementation prompt. `build_icon.py` and `build_pack.py` rebuild the local derivatives from the original Jupiter and chrome L sources.
