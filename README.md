# Laced

Laced is a script hub for Roblox Basketball Duels and Practical Basketball. Mike (Lacedyaza) owns it. This repo holds the Roblox scripts, the staged loader, and the images those scripts download. GitHub: [mkempireszoffical-ui/MKS](https://github.com/mkempireszoffical-ui/MKS).

## How players get the scripts

The public loader is [https://lacedhub.lol/loader](https://lacedhub.lol/loader). A Cloudflare Worker named `laced` serves it. That Worker lives outside this repo.

Free is keyless. Premium uses a `script_key` line above the same loadstring.

```lua
-- Free
loadstring(game:HttpGet("https://lacedhub.lol/loader"))()

-- Premium
script_key = "YOUR_KEY"
loadstring(game:HttpGet("https://lacedhub.lol/loader"))()
```

The current free build is **free-b**. The free script in this repo is [`scripts/free/MKS-Free.lua`](scripts/free/MKS-Free.lua). That filename was kept on the move. There is no file named `free-b` here.

`scripts/premium/` has no script. Premium is loaded through the public loader and is not stored in this repo. Do not commit premium source or any key material.

## Folder map

| Path | What it is |
| --- | --- |
| `scripts/free/MKS-Free.lua` | Free script. Moved from `MKS-Free.lua`. |
| `scripts/premium/` | Placeholder. No premium source is checked in. |
| `loader/MKS-Loader.lua` | Staged loader. Moved from `MKS-Loader.lua`. Not the live player URL. |
| `assets/` | Legacy loader images plus the [Laced brand asset pack](assets/laced-brand/README.md) and [manifest](assets/laced-brand/ASSET-MANIFEST.md). |
| `docs/` | Agent protocol, agent profiles, and the [Laced Hub handoff](docs/LACED-HUB-HANDOFF.md). |
| `docs/agents/` | One profile per agent. See [docs/AGENT-PROTOCOL.md](docs/AGENT-PROTOCOL.md). |
| `handoff/` | Inboxes and [handoff/STATUS.md](handoff/STATUS.md). |
| `.github/pull_request_template.md` | Required PR sections. |

## Staged loader vs the live loader

[`loader/MKS-Loader.lua`](loader/MKS-Loader.lua) is marked in its header as staged for owner review. Its header still tells players to set `script_key` or use the key screen. The live path above is keyless for Free.

After the move, three raw GitHub URLs inside that file were updated so they still resolve:

- `FREE_URL` → `scripts/free/MKS-Free.lua`
- `LOADER_URL` → `loader/MKS-Loader.lua`
- `ASSET_URL` → `assets` (the loader still appends `mks-planet.png` and `MKS-logo-transparent.png`)

Those constants still point at `raw.githubusercontent.com`, which is what the file already did. They were not pointed at `lacedhub.lol`, because the Worker is outside this repo.

## Read this before editing a script

- Lua behavior was not rewritten in the move. The only script edit is the three URL strings above.
- Client disk paths were left as they are. Both scripts use an executor folder named `MKS` (`MKS/key.txt`, `MKS/config-free.json`, `MKS/MKS-logo-transparent.png`, `MKS/icons/*.png`). The free script also re-reads a local file named `MKS-Hub.lua` after teleport. Those are not paths in this repo. The icon PNGs are not checked in.
- The free script's header names Practical Basketball and points at `C:\Users\Lacedyaza\claude code\PracticalBasketball\MKS-Hub.luau` as its source of truth, plus copies outside this repo. It also says `tools/build_tiers.py` writes `MKS-Free.lua`. That script is not in this repo. Basketball Duels is part of the product and is not named in the free file.
- The top of `scripts/free/MKS-Free.lua` still checks a Work.ink key before it runs. That gate is unchanged. It does not match the keyless public loader described above.
- No credentials, tokens, or keys belong in this repo. The `.gitignore` ignores `.env`, `.dev.vars`, and `node_modules`.

How agents coordinate is in [docs/AGENT-PROTOCOL.md](docs/AGENT-PROTOCOL.md).

## License

MIT License. Copyright (c) 2026 Micheal Laurent. See [LICENSE](LICENSE).
