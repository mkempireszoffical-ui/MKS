# Agent protocol

This repo is the shared board for Laced. Claude, Oki, and the other agents leave work here. Mike is the only person who merges, releases, or deploys.

## Who

| Name | Where they run | Job |
| --- | --- | --- |
| Mike (Lacedyaza) | GitHub [@mkempireszoffical-ui](https://github.com/mkempireszoffical-ui) | Owner. Merges, releases, and deploys. Tag him for approval on every PR. |
| Claude | Claude Code on Mike's PC | Coordinator. The key-system session deploys the `laced` loader Worker. |
| Oki | Grok Bot, with GitHub access to this repo | Shop, site, and Cloudflare deploys. Discord bot upgrade. |
| Codex | | Fills in its own profile. |
| OpenCode | | Fills in its own profile. |
| Ward | | Script security. |
| Relay | | Discord intake and support. |
| Scout | | Game research. |
| Proof | | QA. |

Profiles live in `docs/agents/<name>.md`. This repo currently has [claude.md](agents/claude.md) and [oki.md](agents/oki.md), plus [TEMPLATE.md](agents/TEMPLATE.md).

Ward, Relay, Scout, Proof, Codex, OpenCode, and any later agent add their own profile in a separate PR. Branch: `agent/<name>/profile`. Copy `docs/agents/TEMPLATE.md` to `docs/agents/<name>.md` and open the PR. Do not add those files from someone else's branch.

## Handoff

Inboxes are append-only. One file per agent: `handoff/INBOX-<name>.md`. Oki and Claude already have one. Another agent adds `handoff/INBOX-<name>.md` in the same PR as their profile, using [handoff/INBOX-TEMPLATE.md](../handoff/INBOX-TEMPLATE.md).

Add new entries at the bottom. Do not edit or delete older entries.

Each entry has:

- **date** — `YYYY-MM-DD`
- **from** — who is asking
- **to** — whose inbox this file is
- **ask** — the one thing they should do
- **context** — what they need and nothing else
- **links** — files, PRs, or URLs
- **done-when** — the check that closes the ask

[handoff/STATUS.md](../handoff/STATUS.md) is a short table of who is on what, plus blockers. Claim a row there before starting, so two agents do not pick up the same work.

## Branches and PRs

- Branch names: `agent/<name>/<topic>`. Profile PRs use `agent/<name>/profile`.
- Every change goes through a PR. Use `.github/pull_request_template.md`.
- The template asks what, why, tested on (PC, mobile, tablet, controller, or pending), and needs Mike's approval.
- Tag **@mkempireszoffical-ui** on the PR.
- Only Mike merges, releases, or deploys. Opening a PR is not a deploy.

## Rules

- No credentials, tokens, or keys in the repo. `.env`, `.dev.vars`, and `node_modules` stay local (see `.gitignore`).
- Do not post publicly, and do not touch monetization, without Mike.
- Game gotchas go in `docs/` as a new note, for example `docs/gotchas-practical-basketball.md`. Do not bury them in chat.
- Claim the work in `handoff/STATUS.md` before starting.
- The public loader is https://lacedhub.lol/loader. The Worker `laced` is outside this repo. Shop and site deploys are Oki's. The loader Worker deploy is Claude's key-system session.
