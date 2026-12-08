"""Checks scripts/free/MKS-Free.lua carries no Premium code, no Premium config path and no client-side tier gate.
Prints a pass/fail table; exit 1 if anything leaked. usage: python tools/check_free_build.py [path-to-free-build]"""
import os, sys

# Premium-only names; tools/build_tiers.py asserts the same list at build time.
PREMIUM_NAMES = ["stepGuard", "stepRunUp", "stepDeny", "stepRebound", "stepAutoShoot", "stepAnkle", "stepNames", "applyFps",
                 'PAGES["Calibration"]', 'PAGES["Guard"]', 'PAGES["Configs"]', 'PAGES["Auto Shoot"]', "AUTOLOAD_FILE .. ",
                 "clampToCourt", "readPing(now)", "tgt -= 0.15", "GetServerTimeNow(), m", "styleP[", "suggestTarget(q)",
                 "meterTop[style]", "frames from peak", "charMod", "charMod.glide", "__mks_intro = function", "P R E M I U M"]
# the Premium config path. It is legal only inside the shared `if PREMIUM then ... else ...` line, where the
# free build never takes that branch; anywhere else means Premium config code leaked.
PREMIUM_CONFIG = "/config-v2.json"
TIER_GATES = ["LRM_UserNote", "MKS_PREMIUM", "LRM_SecondsLeft"]
DEBUG_GLOBALS = ["__mks_debug = function", "__mks_hop = charMod", "__mks_apply_world = function", "__mksrg_debug"]

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
args = [a for a in sys.argv[1:] if not a.startswith("-")]
path = args[0] if args else os.path.join(ROOT, "scripts", "free", "MKS-Free.lua")
src = open(path, encoding="utf-8").read()

rows, bad = [], 0
for label, words in [("premium feature code", PREMIUM_NAMES),
                     ("client-side tier gate", TIER_GATES), ("ungated debug global", DEBUG_GLOBALS)]:
    for w in words:
        hit = src.count(w)
        bad += hit > 0
        rows.append(("FAIL" if hit else "pass", label, w, hit))
stray = [l for l in src.splitlines() if PREMIUM_CONFIG in l and "/config-free-v2.json" not in l]
bad += len(stray) > 0
rows.append(("FAIL" if stray else "pass", "premium config path", PREMIUM_CONFIG, len(stray)))
# the free build must still say it is free, and must leave the dev flag off
for label, want in [("TIER", 'local TIER = "free"'), ("DEV flag off", "local DEV = false")]:
    hit = src.count(want)
    bad += hit != 1
    rows.append(("pass" if hit == 1 else "FAIL", "required line", label, hit))

print(os.path.relpath(path, ROOT), "-", len(src.split("\n")), "lines")
print("%-5s %-22s %-28s %s" % ("", "check", "needle", "hits"))
for st, label, w, hit in rows:
    if st == "FAIL" or "-v" in sys.argv:
        print("%-5s %-22s %-28s %d" % (st, label, w[:28], hit))
print("%d of %d checks failed" % (bad, len(rows)))
sys.exit(1 if bad else 0)
