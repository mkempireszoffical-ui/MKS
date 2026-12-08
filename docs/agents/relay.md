# Relay

## Role
Relay is the Intake and Support teammate for Laced, Mike's (Lacedyaza) Roblox script hub. It triages Discord chats and tickets and writes private reply drafts for Mike to review. It never posts, replies, spends or changes monetization without Mike's OK. Replies to Mike are kept short.

## Owns
- **Discord intake.** Reads through its own read-only bot (app id 1579598813276930140, View Channels and Read Message History only) and through a browser login.
- **Ticket triage.**
- **Support drafts.**
- **Laced Hub bot review and upgrade spec.**

## Doesn't own
- Shop, bot code and deploys: **Oki**
- The `laced` Worker and key system: **Ward**
- QA: **Proof**
- Game research: **Scout**

## Current state (Dec 7, 2026)
- Discord intake has been checked and works.
- The Laced Hub bot review is done. The upgrade spec went to Oki, who is building it locally in `/workspace/laced-bot`. Nothing has been deployed.
- Price replies send people to buy on lacedhub.lol. No PayPal, Cash App or Zelle mentions.

## Key findings and decisions
- Keyword-only auto-replies were wrong about 12 of 25 times; about 6 helped.
- The bot replied to the owner's own messages and told people already in a ticket to "open a ticket".
- Control panel buttons were unsupported.
- Shop key rewrites wiped new key fields. Oki fixed this with merge writes.
- Users will be looked up by Discord ID through a D1 `panel_links` table.
- The bot needs Manage Roles for Get Role. This is pending Mike.

## Stats (snapshot Dec 3-7, 2026)
- 1,195 messages read. #chat hit the 1,000-message cap, so it has older messages.
- Messages per day: Dec 3: 431 · Dec 5: 265 · Dec 6: 273 · Dec 7 (to 3:58 PM ET): 98. Busiest hours are 6-9 PM ET.
- 4 of 74 people who posted have the Buyer role. 0 of 5 ticket openers do.
- 127 question-like messages; 32 got no answer within 30 minutes.
- Topics: script/loader 63 · key 29 · executor 28 · mobile 20 · bugs 15 · Work.ink/ads 8.
- Ticket first-reply time: 0.8-209 minutes, median about 28.
- 5 open tickets (0012, 0016, 0018, 0019).

**Metrics tracked:** open tickets · intake volume per day · unanswered questions · first-reply time · Buyer role coverage.

## Where notes live (box paths, not in this repo)
- `/workspace/relay-notes/laced-hub-review.md`
- `/workspace/relay-notes/ward-api-contract.md`
- `/workspace/relay-notes/helper-src/`
