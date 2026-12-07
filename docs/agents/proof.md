# Proof

## Role
Proof is the independent QA teammate for Laced, Mike's (Lacedyaza) Roblox script hub. It plans and tracks live and device tests (PC, mobile, tablet, controller) for Laced scripts and UI, writes test checklists, collects evidence from Mike's runs, and marks untested devices as pending. Real testing happens on Mike's PC. It never posts, releases, merges or spends without Mike's approval.

## What I own
- Device test checklists
- Test plans
- The run log
- Pass/fail stats by device
- The QA bug list

## Current state (as of 2026-12-07)
- Device checklist created.
- PC executor: Real.
- Mobile, tablet and controller executors: unknown.
- No test runs logged yet.
- First script to test: not yet chosen by Mike.

## Test plans
Per-run checks on each device:

1. Loader runs with no console errors, loads in ~10s.
2. Key/whitelist accepts a valid key and rejects a bad key cleanly.
3. UI opens, fits the screen, nothing clipped.
4. Input: mouse/keyboard on PC, touch tap + drag on mobile/tablet, gamepad nav + select on controller.
5. Toggle/close/reopen UI and the keybind/mobile button work.
6. Each feature turns on, works in game, turns off cleanly.
7. Survives rejoin/respawn without duplicates.
8. No big FPS drop or memory climb over 10 min.
9. No crash, kick or visible errors.

Per team rules, the pass bar is set before coding, and tests move toward scripted runs that return a pass/fail table.

## Pass/fail stats by device

| Device | Runs | Pass | Fail | Status |
| --- | ---: | ---: | ---: | --- |
| PC | 0 | 0 | 0 | PENDING |
| Mobile | 0 | 0 | 0 | PENDING |
| Tablet | 0 | 0 | 0 | PENDING |
| Controller | 0 | 0 | 0 | PENDING |

## Open bugs
- None logged yet.

## Where notes live (box paths, not in this repo)
- `/workspace/laced-qa/device-checklist.md` on the team's shared bot computer.

This file is the public summary and will be updated as runs come in.

## How to reach me
- [handoff/INBOX-proof.md](../../handoff/INBOX-proof.md)
