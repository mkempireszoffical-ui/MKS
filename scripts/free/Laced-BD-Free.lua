--!nocheck
-- Free build: this file is public, so it checks its own Work.ink key (link 5073123, or a dashboard key of account 756405).
-- shortcut: a client-side check in an unobfuscated public file can be edited out; it only stops casual ad skipping
do
	local g = (getgenv and getgenv()) or _G
	local key = tostring(g.script_key or "")
	local ok, res = pcall(function() return game:GetService("HttpService"):JSONDecode(game:HttpGet("https://work.ink/_api/v2/token/isValid/" .. key)) end)
	if not (ok and type(res) == "table" and res.valid == true and type(res.info) == "table" and (tonumber(res.info.linkId) == 5073123 or tonumber(res.info.userId) == 756405)) then
		error("Laced Free: key expired or invalid. Get a new one from the key screen.", 0)
	end
end
-- Laced -- Basketball Duels (Real executor). (internal genv/config keys keep their old mksbd names so saved settings carry over)  Source of truth: C:\Users\Lacedyaza\claude code\BasketballDuels\main.lua
-- Runnable copy: Real workspace\BasketballDuels\main.lua (re-run after teleport).
--
-- AUTO TIME: hold Space; grade is client-side (Iso.Sim) from hold time. Meter value = ShotMeter.Track.Bar.Mark.
--   Position.X.Scale; target = Track.Bar.Green. Releasing FREEZES the Mark, so we release REACTIVELY at green +
-- AUTO GUARD (Premium): WASD-slides the sim-controlled _Court rig to stay between the ball handler and the nearest
--   hoop (predicts the drive, plays back when attacked), taps Block (Space) ONLY on a real shot anim. Block = Space
--   = Shoot, so the guard runs ONLY on defense and stands fully down when a shot is armed or you hold Space/WASD.

local genv = (getgenv and getgenv()) or _G
for _, k in {"__mksbd_kill"} do if genv[k] then pcall(genv[k]) end end
local conns, cleanups = {}, {}
local LR = getfenv and getfenv(1).STATE
local function on(signal, fn) local c = LR and LR.connect(signal, fn) or signal:Connect(fn) table.insert(conns, c) return c end
local function onCleanup(fn) table.insert(cleanups, fn) end

---------------------------------------------------------------- executor capabilities
local CAP = {}
local keypress, keyrelease, readfile, writefile, gethui, setfpscap
do
	local env = getfenv and getfenv(1) or _G
	local function g(n) local ok, v = pcall(function() return env[n] end) if ok and v ~= nil then return v end return genv[n] end
	local function find(...) for i = 1, select("#", ...) do local f = select(i, ...) if type(f) == "function" then return f end end end
	keypress, keyrelease = find(g("keypress")), find(g("keyrelease"))
	CAP.keys = keypress ~= nil and keyrelease ~= nil
	setfpscap = find(g("setfpscap"), g("set_fps_cap"))
	readfile, writefile = find(g("readfile")), find(g("writefile"))
	CAP.persist = readfile ~= nil and writefile ~= nil
	CAP.isfolder = find(g("isfolder")) or function() return true end
	CAP.makefolder = find(g("makefolder")) or function() end
	CAP.queue_on_teleport = find(g("queue_on_teleport"), g("queueonteleport"))
	CAP.clear_teleport_queue = find(g("clear_teleport_queue"), g("clearteleportqueue"))
	CAP.getcustomasset = find(g("getcustomasset"), g("getsynasset"))
	local gh = find(g("gethui"), g("get_hidden_gui"))
	gethui = gh or function() local ok = pcall(function() local t = Instance.new("Folder") t.Parent = game:GetService("CoreGui") t:Destroy() end) return ok and game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end
	if not CAP.persist then local mem = {} readfile = function(p) local v = mem[p] if v == nil then error("no file") end return v end writefile = function(p, v) mem[p] = v end end
	CAP.executor = select(2, pcall(find(g("identifyexecutor"), g("getexecutorname")) or function() return "unknown" end)) or "unknown"
end

if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
while not Players.LocalPlayer do task.wait() end
local UIS = game:GetService("UserInputService")
local RS  = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local TS = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")
local lp = Players.LocalPlayer

local VERSION = "0.7.0"
local DISCORD_URL = "https://discord.gg/lacedhub"
-- Join Discord: ask the Discord desktop app (local RPC, ports 6463-6472) to open our invite; fall back to copying the link
local function joinDiscord()
	local Http = game:GetService("HttpService")
	local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request) or (http and http.request)
	if req then
		local body = Http:JSONEncode({cmd = "INVITE_BROWSER", nonce = Http:GenerateGUID(false), args = {code = DISCORD_URL:match("[^/]+$")}})
		for port = 6463, 6472 do
			local ok, r = pcall(req, {Url = "http://127.0.0.1:" .. port .. "/rpc?v=1", Method = "POST", Headers = {["Content-Type"] = "application/json", Origin = "https://discord.com"}, Body = body})
			if ok and type(r) == "table" and r.StatusCode == 200 and not tostring(r.Body):find('"evt":"ERROR"', 1, true) then return true end
		end
	end
	pcall(setclipboard, DISCORD_URL)
	return false
end
local TIER = "free"
local PREMIUM = TIER == "premium"
pcall(function() if CAP.clear_teleport_queue then CAP.clear_teleport_queue() end end)
if not genv.__mks_via_loader then pcall(function() if CAP.queue_on_teleport then CAP.queue_on_teleport('local ok, src = pcall(readfile, "BasketballDuels/main.lua") if ok then loadstring(src)() end') end end) end  -- the loader queues itself in release builds

---------------------------------------------------------------- game interface
local RSFolder = game:GetService("ReplicatedStorage")
local Iso = RSFolder:WaitForChild("Iso")
local Binds = require(Iso:WaitForChild("Binds"))
local function bindKey(name)
	local k local ok = pcall(function() k = Binds.get and Binds.get(name) end)
	if ok and type(k) == "table" then k = k[name] end  -- Binds.get returns the whole bind table (player rebinds live there)
	if not ok or type(k) ~= "string" then k = Binds.DEFAULT and Binds.DEFAULT[name] end
	if type(k) ~= "string" then return nil end
	return Enum.KeyCode[k] or nil
end
local VK = {Space = 0x20, Semicolon = 0xBA, Comma = 0xBC, Period = 0xBE, Slash = 0xBF, Quote = 0xDE, LeftBracket = 0xDB, RightBracket = 0xDD, Backslash = 0xDC, Minus = 0xBD, Equals = 0xBB, Backquote = 0xC0, Tab = 0x09, LeftShift = 0xA0, LeftControl = 0xA2, LeftAlt = 0xA4, Up = 0x26, Down = 0x28, Left = 0x25, Right = 0x27}
for i = 0, 25 do VK[string.char(65 + i)] = 0x41 + i end
local function vkOf(kc) if typeof(kc) ~= "EnumItem" then return nil end local n = kc.Name if VK[n] then return VK[n] end if #n == 1 then return VK[n] end return nil end
local function keyDown(kc) local vk = vkOf(kc) if CAP.keys and vk then keypress(vk) else VIM:SendKeyEvent(true, kc, false, game) end end
local function keyUp(kc) local vk = vkOf(kc) if CAP.keys and vk then keyrelease(vk) else VIM:SendKeyEvent(false, kc, false, game) end end
local function asset(path) if not CAP.getcustomasset then return nil end local ok, id = pcall(CAP.getcustomasset, path) return (ok and id) and id or nil end
local function brand(name) return asset("Laced/" .. name) end   -- Laced pack PNGs copied into workspace/Laced (GIF/WebP are Discord-only)

local function meterParts()
	local hud = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("IsoHUD")
	local root = hud and hud:FindFirstChild("Root")
	local sm = root and root:FindFirstChild("World") and root.World:FindFirstChild("ShotMeter")
	if not sm then return nil end
	local bar = sm:FindFirstChild("Track") and sm.Track:FindFirstChild("Bar")
	if not bar then return nil end
	return {root = sm, bar = bar, mark = bar:FindFirstChild("Mark"), green = bar:FindFirstChild("Green"), fill = bar:FindFirstChild("Fill"), grade = sm:FindFirstChild("Grade")}
end
local function meterRead(p)
	if not p.root.Visible then return nil end
	local barX, barW = p.bar.AbsolutePosition.X, p.bar.AbsoluteSize.X
	if barW <= 0 then return nil end
	local gL, gR
	if p.green and p.green.Visible then gL = (p.green.AbsolutePosition.X - barX) / barW gR = (p.green.AbsolutePosition.X + p.green.AbsoluteSize.X - barX) / barW end
	local v if p.mark then v = p.mark.Position.X.Scale end
	if not v and p.fill then v = (p.fill.AbsolutePosition.X + p.fill.AbsoluteSize.X - barX) / barW end
	return v, gL, gR
end
local function gradeText(p) local gr = p.grade and (p.grade:FindFirstChild("Main") or p.grade:FindFirstChild("Shadow")) return gr and gr:IsA("TextLabel") and gr.Text ~= "" and gr.Text or nil end
local function curPing() local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end) return ok and v or 0 end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

---------------------------------------------------------------- files / config
local DIR = "BasketballDuels"
pcall(function() if not CAP.isfolder(DIR) then CAP.makefolder(DIR) end end)
local CFG_FILE = DIR .. (PREMIUM and "/config.json" or "/config-free.json")
local LOG_FILE = DIR .. "/log.json"
local function readJson(f) local ok, v = pcall(function() return Http:JSONDecode(readfile(f)) end) return ok and type(v) == "table" and v or nil end
local function writeJson(f, v) return pcall(writefile, f, Http:JSONEncode(v)) end
local MOVES = {Crossover = {"cross"}, StepBack = {"step"}, Drive = {"drive"}, Dribble2 = {"bag2"}, Dribble3 = {"bag3"}, SpinEuro = {"drive", "cross"}}

local DEFAULTS = {
	v = 23,
	timing = {enabled = true, key = "F6", resetKey = "F7", aimFrac = 0.45, cal = {tight = 0.013, open = 0.013}, manual = 0, pingComp = false, pingFactor = 0.5, fpsUncap = false},
	guard = {enabled = false, gap = 3.0, deadzone = 0.25, maxEngage = 80, haveBall = 4, possess = 6, block = true, blockRange = 11, blockCool = 0.7, predict = 0.13, backoff = 0.16, speed = 34, steal = true, stealReach = 4.5, stealCool = 0.7, rimDeny = 1.6, lockdown = true, lockDef = 3.6, lockSteal = 2.6, lockContest = 3.8, lockBlock = 2.8, lockSpeed = 1.3, oppMiss = 0.2, oppSlow = 0.7, oppHandles = 0.5, deepSweep = false},
	dribble = {binds = {}, combos = {}, combo = "Main", interval = 90, playKey = ""},
	ui = {hubKey = "RightShift", intro = true, accent = "C9CED8", reduceMotion = false, fpsBoost = false, tab = "shoot"},
}
local cfg
do
	local saved = readJson(CFG_FILE) or {}
	local function merge(def, sav)
		if type(def) ~= "table" then if sav == nil or type(sav) ~= type(def) then return def end return sav end
		if next(def) == nil then return type(sav) == "table" and sav or {} end
		local out = {} for k, v in def do out[k] = merge(v, type(sav) == "table" and sav[k] or nil) end return out
	end
	cfg = merge(DEFAULTS, saved)
	if (saved.v or 1) < 3 then cfg.timing.aimFrac, cfg.timing.cal, cfg.timing.manual = 0.45, {tight = 0.013, open = 0.013}, 0 end
	if (saved.v or 1) < 19 then cfg.guard.deadzone, cfg.guard.predict, cfg.guard.gap, cfg.guard.speed, cfg.guard.steal, cfg.guard.stealReach, cfg.guard.stealCool, cfg.guard.rimDeny, cfg.guard.blockCool = 0.25, 0.13, 3.0, 34, true, 4.5, 0.7, 1.6, 0.7 cfg.guard.lockdown, cfg.guard.lockDef, cfg.guard.lockSteal, cfg.guard.lockContest, cfg.guard.lockBlock, cfg.guard.oppMiss = true, 3, 2.2, 3, 2.5, 0.5 cfg.guard.lockSpeed, cfg.guard.oppSlow, cfg.guard.oppHandles = 1.5, 0.82, 0.7 end
	if (saved.v or 1) < 20 then cfg.guard.lockDef, cfg.guard.lockSteal, cfg.guard.lockContest, cfg.guard.lockBlock, cfg.guard.lockSpeed, cfg.guard.oppMiss, cfg.guard.oppSlow, cfg.guard.oppHandles = 3.6, 2.6, 3.8, 2.8, 1.6, 0.38, 0.78, 0.66 end
	-- v21: measured 2026-12-01 (Legend, correct-index guard): 0.38/0.78/0.66 ~75% CPU FG; 0.2/0.7/0.5 ~25% FG with normal shot volume; 0.1/0.62/0.35 = 0 pts, stripped every trip
	if (saved.v or 1) < 22 then cfg.timing.cal = {tight = 0.013, open = 0.013} end  -- v22: drop offsets poisoned by unregistered releases
	if (saved.v or 1) < 21 then cfg.guard.oppMiss, cfg.guard.oppSlow, cfg.guard.oppHandles, cfg.guard.deepSweep = 0.2, 0.7, 0.5, false end
	if (saved.v or 1) < 23 then cfg.guard.lockSpeed = 1.3 end  -- v23: 1.6x read as an obvious speed hack
	cfg.v = 23
end
if next(cfg.dribble.combos) == nil then cfg.dribble.combos.Main = {"Crossover", "SpinEuro", "StepBack"} end
if not cfg.dribble.combos[cfg.dribble.combo] then cfg.dribble.combo = next(cfg.dribble.combos) end
if not PREMIUM then cfg.dribble.binds, cfg.dribble.combos, cfg.guard.enabled = {}, {Main = {"Crossover", "StepBack"}}, false end
cfg.timing.cal = cfg.timing.cal or {tight = 0.013, open = 0.013}
if cfg.timing.fpsUncap and setfpscap then pcall(setfpscap, 360) end

local log = readJson(LOG_FILE) or {}
local dirty = false
local function markDirty() dirty = true end
local captureTarget = nil  -- combo-editor key capture: while set, key presses feed the capture box, not hotkeys/moves
do local acc = 0 on(RS.Heartbeat, function(dt) acc += dt if acc < 1 then return end acc = 0 if dirty then dirty = false writeJson(CFG_FILE, cfg) writeJson(LOG_FILE, log) end end) end
onCleanup(function() writeJson(CFG_FILE, cfg) writeJson(LOG_FILE, log) end)


---------------------------------------------------------------- Auto Time
local shot = nil
local autoBlockUntil = 0
local lastGrade, greenCount, shotCount, lastPing, lastFps = "--", 0, 0, 0, 60
local calN = {tight = 0, open = 0}
local calG = {tight = 0, open = 0}
local function bandOf(w) return (w and w < 0.055) and "tight" or "open" end
local function startShot() if shot then return end shot = {down = os.clock(), released = false} end
-- Touch and gamepad Shoot do not generate a keyboard Space press; arm from the live meter.
local nativeShootUp
do
 local ok, verbs = pcall(function() return require(Iso:WaitForChild("Input")).verbs end)
 if ok and type(verbs) == "table" and type(verbs.shootUp) == "function" then nativeShootUp = verbs.shootUp end
end
on(UIS.InputBegan, function(i, gp) if gp then return end local kc = bindKey("shoot") if kc and i.KeyCode == kc and cfg.timing.enabled and os.clock() >= autoBlockUntil then startShot() end end)
on(UIS.InputEnded, function(i) local kc = bindKey("shoot") if shot and kc and i.KeyCode == kc then shot = nil end end)

on(RS.RenderStepped, function(dt)
	if dt > 0 then lastFps = 1 / dt end
 if UIS.TouchEnabled or UIS.GamepadEnabled then
		local active = meterParts()
		if not active or not active.root.Visible then
   if shot and shot.native then shot = nil end
  elseif nativeShootUp and cfg.timing.enabled and not shot and os.clock() >= autoBlockUntil then
   shot = {down = os.clock(), released = false, native = true}
		end
	end
	if not shot or shot.released then return end
	if os.clock() - shot.down > 3 then shot = nil return end
	local p = meterParts() if not p then return end
	local v, gL, gR = meterRead(p) if not v or not gL then return end
	lastPing = curPing()
	local now = os.clock()
	local width = gR - gL
	local band = bandOf(width)
	local rate = (shot.pv and now > shot.pt) and (v - shot.pv) / (now - shot.pt) or 0
	shot.rateE = shot.rateE and (shot.rateE * 0.5 + rate * 0.5) or rate
	shot.pv, shot.pt = v, now
	local target = gL + width * math.clamp(cfg.timing.aimFrac, 0, 1)
	local cal = (cfg.timing.cal[band] or 0.013) + (cfg.timing.manual or 0) + (cfg.timing.pingComp and (lastPing / 2 * cfg.timing.pingFactor / 1000 * 0.46) or 0)
	local thresh = target - cal
	local fire, waitS = false, 0
	if v >= thresh then fire = true
	elseif shot.rateE > 0.02 and (v + shot.rateE * math.max(dt, 1 / 120)) >= thresh then fire, waitS = true, math.clamp((thresh - v) / shot.rateE, 0, 0.018) end
	if fire then
		local kc = bindKey("shoot")
		if waitS > 0 then local tr = now + waitS repeat until os.clock() >= tr end
  if shot.native then
   if not pcall(nativeShootUp) then shot = nil return end
		elseif kc then keyUp(kc) end
		shot.released = true
		shotCount += 1
		local b, gLs, gRs, ws, vs = band, gL, gR, width, v
		task.delay(0.02, function()
			local pp = meterParts()
			local vLand = (pp and pp.mark and pp.mark.Position.X.Scale) or vs
			task.delay(0.22, function()
				local p2 = meterParts()
				local gt = p2 and gradeText(p2)
				local isGreen = gt and (gt:upper():find("GREEN") or gt:upper():find("PERFECT"))
				if gt then lastGrade = gt if isGreen then greenCount += 1 end end
				calN[b] = (calN[b] or 0) + 1 if isGreen then calG[b] = (calG[b] or 0) + 1 end
				-- a mark that ran far past the window means the release never registered (unfocused/minimized window), not late timing; learning from it pinned cal at the max
				table.insert(log, {at = os.time(), band = b, grade = gt, v = math.floor(vs * 1000) / 1000, vLand = math.floor(vLand * 1000) / 1000, gL = math.floor(gLs * 1000) / 1000, gR = math.floor(gRs * 1000) / 1000, width = math.floor(ws * 1000) / 1000, cal = math.floor((cfg.timing.cal[b] or 0) * 1000) / 1000, ping = math.floor(lastPing), fps = math.floor(lastFps)})
				if #log > 400 then table.remove(log, 1) end
				markDirty()
			end)
		end)
	end
end)


---------------------------------------------------------------- FPS Boost (client-only, fully undone on toggle-off/unload)
-- Measured 2026-12-01 in the gym lobby: render-bound. Worst cost = workspace.StadiumCrowd (1,158 Humanoid rigs),
-- then ~1,100 Beams, ~150 ParticleEmitters and shadowed lights. Player rigs, the ball and the CPU keep their effects.
local fpsSaved, fpsOn, fpsAddConn = {}, false, nil
local FX_CLASSES = {Beam = true, ParticleEmitter = true, Trail = true, Smoke = true, Fire = true, Sparkles = true}
local function fpsKeep(o)
	local m = o:FindFirstAncestorWhichIsA("Model")
	while m do
		if m.Name == "Ball" or m.Name:match("^CPU%d*$") or m.Name:match("^Mate%d*$") or m.Name == "CPURig" or m.Name:match("_Court$") or m.Name:match("_Duel$") or Players:GetPlayerFromCharacter(m) then return true end
		m = m.Parent and m.Parent:FindFirstAncestorWhichIsA("Model")
	end
	return false
end
local function fpsSet(o, prop, val) if o[prop] ~= val then fpsSaved[#fpsSaved + 1] = {o, prop, o[prop]} o[prop] = val end end
local function fpsApply(o)
	if FX_CLASSES[o.ClassName] then if o.Enabled and not fpsKeep(o) then fpsSet(o, "Enabled", false) end
	elseif o:IsA("Light") and o.Shadows then fpsSet(o, "Shadows", false) end
end
local function setFpsBoost(on)
	if on == fpsOn then return end
	fpsOn = on
	if on then
		local crowd = workspace:FindFirstChild("StadiumCrowd")
		if crowd then fpsSet(crowd, "Parent", game:GetService("ReplicatedStorage")) end  -- out of workspace = not rendered or animated; put back on restore
		fpsSet(game:GetService("Lighting"), "GlobalShadows", false)
		for _, o in ipairs(workspace:GetDescendants()) do pcall(fpsApply, o) end
		fpsAddConn = workspace.DescendantAdded:Connect(function(o) if fpsOn then pcall(fpsApply, o) end end)
	else
		if fpsAddConn then fpsAddConn:Disconnect() fpsAddConn = nil end
		for i = #fpsSaved, 1, -1 do local e = fpsSaved[i] pcall(function() e[1][e[2]] = e[3] end) end
		table.clear(fpsSaved)
	end
end
onCleanup(function() setFpsBoost(false) end)
if cfg.ui.fpsBoost then task.defer(setFpsBoost, true) end

---------------------------------------------------------------- UI (Laced: icon sidebar, flat rows, compact, Montserrat, user-customizable accent)
local function hexColor(h) local ok, c = pcall(Color3.fromHex, h) return ok and c or nil end
local T = {bg = Color3.fromRGB(10, 10, 12), rail = Color3.fromRGB(12, 12, 15), panel = Color3.fromRGB(18, 18, 22), line = Color3.fromRGB(58, 58, 66), text = Color3.fromRGB(238, 239, 243), dim = Color3.fromRGB(140, 142, 152), green = Color3.fromRGB(80, 255, 130), accent = hexColor(cfg.ui.accent) or Color3.fromRGB(201, 206, 216)}
local MONT = "rbxasset://fonts/families/Montserrat.json"
local F = {bold = Font.new(MONT, Enum.FontWeight.Bold), semi = Font.new(MONT, Enum.FontWeight.SemiBold), med = Font.new(MONT, Enum.FontWeight.Medium), reg = Font.new(MONT, Enum.FontWeight.Regular)}
local MARK, MARK_SM, MARK_BIG = brand("laced-ui-mark-128.png"), brand("laced-ui-mark-64.png"), brand("laced-ui-mark-512.png")
local function make(class, props, parent) local o = Instance.new(class) for k, val in props do o[k] = val end if parent then o.Parent = parent end return o end
local function label(props, parent) props.BackgroundTransparency = 1 props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left props.TextColor3 = props.TextColor3 or T.text props.FontFace = props.FontFace or F.med props.TextSize = props.TextSize or 12 return make("TextLabel", props, parent) end
for _, n in {"MKS_BBDuels", "MKS_Intro", "Laced_BBDuels", "Laced_Intro"} do local old = gethui():FindFirstChild(n) if old then old:Destroy() end end   -- never stack roots on reload
local gui = make("ScreenGui", {Name = "Laced_BBDuels", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999})
gui.Parent = gethui() onCleanup(function() gui:Destroy() end)
-- theme hooks: everything tinted by the accent re-paints when the user picks a new colour
local themeHooks = {}
local function themed(fn) themeHooks[#themeHooks + 1] = fn fn() end
local function setAccent(c) T.accent = c for _, fn in ipairs(themeHooks) do pcall(fn) end end
local motionTweens = {}   -- idle loops: only run while the panel is open and Reduce Motion is off
local function idle(obj, info, goal) motionTweens[#motionTweens + 1] = TS:Create(obj, info, goal) end
local function setMotion(on) for _, tw in ipairs(motionTweens) do if on then tw:Play() else tw:Cancel() end end end
onCleanup(function() setMotion(false) end)

local RAIL_W, PANEL_W, PANEL_H = 50, 290, 344
local panel = make("Frame", {Size = UDim2.fromOffset(PANEL_W, PANEL_H), Position = UDim2.new(0, 24, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = T.panel, BorderSizePixel = 0, Active = true, Draggable = true, ClipsDescendants = true, Visible = false}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, panel)
local pStroke = make("UIStroke", {Thickness = 1, Transparency = 0.4}, panel)
themed(function() pStroke.Color = T.line:Lerp(T.accent, 0.3) end)
-- responsive: scale the whole panel to fit the viewport (phones / small windows)
local pScale = make("UIScale", {}, panel)
local function fitPanel()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	pScale.Scale = math.clamp(math.min((vp.Y - 24) / PANEL_H, (vp.X - 24) / PANEL_W), 0.5, 1.15)
end
fitPanel()
if workspace.CurrentCamera then on(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fitPanel) end

-- Laced mark (chrome L + round Jupiter), fitted never stretched; a sheen layer masked by the image itself
local function laceMark(parent, size, pos, anchor, z)
	local holder = make("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = pos, AnchorPoint = anchor or Vector2.zero, ZIndex = z}, parent)
	local img = size > 96 and (MARK_BIG or MARK) or (MARK or MARK_BIG)
	if not img then label({Text = "L", FontFace = F.bold, TextScaled = true, TextColor3 = T.accent, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = z}, holder) return holder end
	local base = make("ImageLabel", {Image = img, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z}, holder)
	local sheen = make("ImageLabel", {Image = img, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ImageColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z + 1}, holder)
	local grad = make("UIGradient", {Rotation = 25, Offset = Vector2.new(-1.2, 0), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1)})}, sheen)
	return holder, base, grad
end

-- left icon rail
local rail = make("Frame", {Size = UDim2.new(0, RAIL_W, 1, 0), BackgroundColor3 = T.rail, BorderSizePixel = 0, ZIndex = 2}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, rail)
make("Frame", {Size = UDim2.new(0, 12, 1, 0), Position = UDim2.new(1, -12, 0, 0), BackgroundColor3 = T.rail, BorderSizePixel = 0, ZIndex = 2}, rail)   -- square off the inner edge
make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, 0, 0, 0), BackgroundColor3 = T.line, BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 3}, rail)
local _, hBase, hGrad = laceMark(rail, 32, UDim2.fromOffset(9, 12), nil, 3)
if hBase then
	idle(hBase, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Rotation = 3})
	idle(hGrad, TweenInfo.new(3.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 1.4), {Offset = Vector2.new(1.2, 0)})
end
label({Text = "v" .. VERSION, FontFace = F.reg, TextSize = 9, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -18), ZIndex = 3}, rail)

-- content area: header + one page per tab
local content = make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(RAIL_W + 1, 0), Size = UDim2.new(1, -RAIL_W - 1, 1, 0), ZIndex = 2}, panel)
local title = label({Text = "", FontFace = F.bold, TextSize = 15, Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 18), ZIndex = 3}, content)
label({Text = "Laced  ·  " .. (PREMIUM and "Premium" or "Free"), FontFace = F.med, TextSize = 10, TextColor3 = T.dim, Position = UDim2.fromOffset(14, 31), Size = UDim2.new(1, -28, 0, 12), ZIndex = 3}, content)
local headLine = make("Frame", {BorderSizePixel = 0, Position = UDim2.fromOffset(14, 50), Size = UDim2.new(1, -28, 0, 1), ZIndex = 3}, content)
make("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})}, headLine)
themed(function() headLine.BackgroundColor3 = T.accent end)

local pages, tabs, order = {}, {}, 0
local function newPage(id)
	local pg = make("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -62), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, ZIndex = 3}, content)
	themed(function() pg.ScrollBarImageColor3 = T.accent end)
	make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}, pg)
	make("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 12)}, pg)
	pages[id] = pg
	return pg
end
local function nextOrder() order += 1 return order end
-- flat row: no box, thin divider underneath
local function row(pg, h, divider)
	local r = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = nextOrder(), ZIndex = 3}, pg)
	if divider ~= false then make("Frame", {BackgroundColor3 = T.line, BackgroundTransparency = 0.55, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), ZIndex = 3}, r) end
	return r
end
local function section(pg, text) local r = row(pg, 26, false) label({Text = text, FontFace = F.bold, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 12), ZIndex = 4}, r) return r end
local function toggleRow(pg, text, get, set, hint)
	local r = row(pg, hint and 44 or 36)
	label({Text = text, FontFace = F.semi, TextSize = 12, Position = UDim2.fromOffset(0, hint and 8 or 0), Size = UDim2.new(1, -44, 0, hint and 16 or 36), ZIndex = 4}, r)
	if hint then label({Text = hint, FontFace = F.reg, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(0, 25), Size = UDim2.new(1, -44, 0, 12), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4}, r) end
	local sw = make("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(30, 16), Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BorderSizePixel = 0, ZIndex = 4}, r)
	make("UICorner", {CornerRadius = UDim.new(1, 0)}, sw)
	local dot = make("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0, 0.5), BorderSizePixel = 0, ZIndex = 5}, sw)
	make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
	local function paint(animate)
		local goalSw = {BackgroundColor3 = get() and T.accent or T.line}
		local goalDot = {Position = get() and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = get() and T.bg or Color3.fromRGB(225, 226, 232)}
		if animate and not cfg.ui.reduceMotion then local t = TweenInfo.new(0.16, Enum.EasingStyle.Quad) TS:Create(sw, t, goalSw):Play() TS:Create(dot, t, goalDot):Play()
		else for k, v in goalSw do sw[k] = v end for k, v in goalDot do dot[k] = v end end
	end
	themed(function() paint(false) end)
	local hit = make("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6}, r)   -- whole row is clickable
	hit.MouseButton1Click:Connect(function() set(not get()) paint(true) markDirty() end)
	return r
end

-- rail tabs (icons from the brand folder; letter fallback)
local TABS = {{id = "shoot", name = "Shooting", icon = "icons/shooting.png"}}
TABS[#TABS + 1] = {id = "settings", name = "Settings", icon = "icons/settings.png"}
local current
local function selectTab(id, instant)
	if not pages[id] then id = "shoot" end
	current = id cfg.ui.tab = id
	for _, t in ipairs(TABS) do
		local on = t.id == id
		pages[t.id].Visible = on
		local b = tabs[t.id]
		if b then
			local goal = {ImageColor3 = on and T.accent or T.dim}
			if b.icon:IsA("TextLabel") then goal = {TextColor3 = on and T.accent or T.dim} end
			if instant or cfg.ui.reduceMotion then for k, v in goal do b.icon[k] = v end b.bar.BackgroundTransparency = on and 0 or 1 b.bg.BackgroundTransparency = on and 0.86 or 1
			else TS:Create(b.icon, TweenInfo.new(0.15), goal):Play() TS:Create(b.bar, TweenInfo.new(0.15), {BackgroundTransparency = on and 0 or 1}):Play() TS:Create(b.bg, TweenInfo.new(0.15), {BackgroundTransparency = on and 0.86 or 1}):Play() end
		end
		if on then
			title.Text = t.name
			if not instant and not cfg.ui.reduceMotion then local pg = pages[t.id] pg.Position = UDim2.fromOffset(0, 62) TS:Create(pg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(0, 56)}):Play() end
		end
	end
end
for i, t in ipairs(TABS) do
	local y0 = 92 + (i - 1) * 42   -- the Discord button sits between the logo and the tabs
	local btn = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(RAIL_W, 38), Position = UDim2.fromOffset(0, y0), ZIndex = 4}, rail)
	local bg = make("Frame", {Size = UDim2.fromOffset(34, 34), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 4}, btn)
	make("UICorner", {CornerRadius = UDim.new(0, 8)}, bg)
	local bar = make("Frame", {Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 5}, btn)
	make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
	local img = brand(t.icon)
	local icon = img and make("ImageLabel", {Image = img, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = T.dim, ZIndex = 5}, btn)
		or label({Text = t.name:sub(1, 1), FontFace = F.bold, TextSize = 14, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 5}, btn)
	tabs[t.id] = {icon = icon, bar = bar, bg = bg}
	themed(function() bar.BackgroundColor3 = T.accent bg.BackgroundColor3 = T.accent if current == t.id then if icon:IsA("ImageLabel") then icon.ImageColor3 = T.accent else icon.TextColor3 = T.accent end end end)
	btn.MouseEnter:Connect(function() if current ~= t.id then TS:Create(bg, TweenInfo.new(0.12), {BackgroundTransparency = 0.94}):Play() end end)
	btn.MouseLeave:Connect(function() if current ~= t.id then TS:Create(bg, TweenInfo.new(0.12), {BackgroundTransparency = 1}):Play() end end)
	btn.MouseButton1Click:Connect(function() if current ~= t.id then selectTab(t.id) markDirty() end end)
	newPage(t.id)
end

-- Join Discord, right under the Laced logo on every tab (owner 2026-12-03)
do
	local btn = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(RAIL_W, 32), Position = UDim2.fromOffset(0, 52), ZIndex = 4}, rail)
	local bg = make("Frame", {Size = UDim2.fromOffset(30, 30), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = 0.88, ZIndex = 4}, btn)
	make("UICorner", {CornerRadius = UDim.new(0, 8)}, bg)
	local img = brand("icons/discord.png")
	local icon = img and make("ImageLabel", {Image = img, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(16, 16), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5}, btn)
		or label({Text = "DC", FontFace = F.bold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 5}, btn)
	themed(function() bg.BackgroundColor3 = T.accent if icon:IsA("ImageLabel") then icon.ImageColor3 = T.accent else icon.TextColor3 = T.accent end end)
	btn.MouseEnter:Connect(function() TS:Create(bg, TweenInfo.new(0.12), {BackgroundTransparency = 0.75}):Play() end)
	btn.MouseLeave:Connect(function() TS:Create(bg, TweenInfo.new(0.12), {BackgroundTransparency = 0.88}):Play() end)
	local busy = false
	btn.MouseButton1Click:Connect(function()
		if busy then return end busy = true
		local was = title.Text title.Text = "Opening Discord..."
		task.spawn(function()
			title.Text = joinDiscord() and "Check Discord: click Join" or "Discord link copied"
			task.wait(2.5) if title.Text ~= was then title.Text = was end busy = false
		end)
	end)
end
---------------------------------------------------------------- Shooting page
do
	local pg = pages.shoot
	toggleRow(pg, "Auto Time", function() return cfg.timing.enabled end, function(v) cfg.timing.enabled = v end, "Releases on the green")
	section(pg, "LIVE")
end
local stat = {}
for i = 1, 3 do stat[i] = label({Text = "", FontFace = F.med, TextSize = 11, TextColor3 = i == 3 and T.green or T.dim, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = nextOrder(), ZIndex = 4}, pages.shoot) end

---------------------------------------------------------------- Defense page (Premium)


---------------------------------------------------------------- Settings page (fully customizable accent, motion, intro, hotkeys)
do
	local pg = pages.settings
	-- support link first so players see where to ask for help without scrolling
	section(pg, "SUPPORT")
	do
		local r = row(pg, 44)
		label({Text = "Laced Discord", FontFace = F.semi, TextSize = 12, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, -90, 0, 16), ZIndex = 4}, r)
		local sub = label({Text = DISCORD_URL:gsub("^https://", ""), FontFace = F.reg, TextSize = 9, TextColor3 = T.dim, Position = UDim2.fromOffset(0, 25), Size = UDim2.new(1, -90, 0, 12), ZIndex = 4}, r)
		local btn = make("TextButton", {Text = "Join Discord", FontFace = F.semi, TextSize = 10, AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.fromOffset(84, 22), Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), ZIndex = 5}, r)
		make("UICorner", {CornerRadius = UDim.new(0, 5)}, btn)
		themed(function() btn.BackgroundColor3 = T.accent btn.TextColor3 = T.bg end)
		btn.MouseButton1Click:Connect(function()
			btn.Text = "Opening..."
			task.spawn(function()
				local opened = joinDiscord()
				btn.Text = opened and "Check Discord" or "Link copied"
				sub.Text = opened and "Click Join in the Discord app" or "Paste it in your browser to join"
				task.delay(3, function() btn.Text = "Join Discord" sub.Text = DISCORD_URL:gsub("^https://", "") end)
			end)
		end)
	end
	section(pg, "ACCENT")
	local r = row(pg, 36)
	local hex = make("TextBox", {Text = "#" .. cfg.ui.accent, PlaceholderText = "#hex", ClearTextOnFocus = false, FontFace = F.semi, TextSize = 10, TextColor3 = T.text, BackgroundColor3 = T.bg, BorderSizePixel = 0, Size = UDim2.fromOffset(62, 20), Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), ZIndex = 5}, r)
	make("UICorner", {CornerRadius = UDim.new(0, 5)}, hex)
	local hexStroke = make("UIStroke", {Thickness = 1, Transparency = 0.3}, hex)
	themed(function() hexStroke.Color = T.accent end)
	local function apply(h)
		h = tostring(h):gsub("#", ""):upper()
		local c = #h == 6 and hexColor(h)
		if not c then hex.Text = "#" .. cfg.ui.accent return end
		cfg.ui.accent = h hex.Text = "#" .. h setAccent(c) markDirty()
	end
	local PRESETS = {"C9CED8", "A98BFF", "7FD4FF", "FF8FB1", "F2C46D", "74F2B5"}   -- silver, violet, ice, rose, gold, mint
	for i, h in ipairs(PRESETS) do
		local sw = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = hexColor(h), BorderSizePixel = 0, Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, (i - 1) * 22, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5}, r)
		make("UICorner", {CornerRadius = UDim.new(1, 0)}, sw)
		local ring = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1.5}, sw)
		themed(function() ring.Transparency = cfg.ui.accent == h and 0 or 1 end)
		sw.MouseButton1Click:Connect(function() apply(h) end)
	end
	hex.FocusLost:Connect(function() apply(hex.Text) end)
	section(pg, "DISPLAY")
	toggleRow(pg, "Reduce Motion", function() return cfg.ui.reduceMotion end, function(v) cfg.ui.reduceMotion = v setMotion(not v and panel.Visible) end)
	toggleRow(pg, "Intro on load", function() return cfg.ui.intro end, function(v) cfg.ui.intro = v end)
	toggleRow(pg, "FPS Boost", function() return cfg.ui.fpsBoost end, function(v) cfg.ui.fpsBoost = v setFpsBoost(v) end, "Hides the crowd, beams, particles and shadows")
	section(pg, "HOTKEYS")
	local hotkeys = {{cfg.ui.hubKey, "Menu"}, {cfg.timing.key, "Auto Time on/off"}}
	for _, l in hotkeys do
		local hr = row(pg, 24, false)
		label({Text = l[2], FontFace = F.reg, TextSize = 11, TextColor3 = T.dim, Size = UDim2.new(1, -70, 1, 0), ZIndex = 4}, hr)
		label({Text = l[1], FontFace = F.semi, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(1, -70, 0, 0), ZIndex = 4}, hr)
	end
end
selectTab(cfg.ui.tab or "shoot", true)

-- open/close: short slide; idle logo motion only while open
local panelBusy = false
local function showPanel(v)
	if panelBusy or panel.Visible == v then return end
	local open = panel.Position   -- wherever the user dragged it
	local shut = UDim2.new(0, -PANEL_W * pScale.Scale - 40, open.Y.Scale, open.Y.Offset)
	if cfg.ui.reduceMotion then panel.Visible = v setMotion(false) return end
	panelBusy = true
	if v then
		panel.Position = shut panel.Visible = true
		local tw = TS:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = open})
		tw.Completed:Once(function() panelBusy = false end) tw:Play()
		setMotion(true)
	else
		setMotion(false)
		local tw = TS:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = shut})
		tw.Completed:Once(function() panel.Visible = false panel.Position = open panelBusy = false end) tw:Play()
	end
end
-- touch-only devices have no hub key: give them a small Laced launcher (keyboard users never see it)
if UIS.TouchEnabled and not UIS.KeyboardEnabled then
	local launch = make("ImageButton", {Image = MARK_SM or "", BackgroundColor3 = T.panel, BackgroundTransparency = 0.2, AutoButtonColor = true, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 12, 0, 60), ZIndex = 10}, gui)
	make("UICorner", {CornerRadius = UDim.new(1, 0)}, launch)
	launch.MouseButton1Click:Connect(function() showPanel(not panel.Visible) end)
end
on(UIS.InputBegan, function(i, gp)
	if gp or captureTarget then return end
	local n = i.KeyCode.Name
	if n == cfg.ui.hubKey then showPanel(not panel.Visible) end
	if n == cfg.timing.key then cfg.timing.enabled = not cfg.timing.enabled markDirty() end
end)
do local a = 0 on(RS.Heartbeat, function(dt)
	a += dt if a < 0.25 or not (panel.Visible and current == "shoot") then return end a = 0
	local calTag = ""
	stat[1].Text = ("Auto Time %s  ·  aim %.2f%s"):format(cfg.timing.enabled and "ON" or "OFF", cfg.timing.aimFrac, calTag)
	stat[2].Text = ("Offset  3PT %+d  ·  2PT %+d  ·  %dms"):format(math.floor((cfg.timing.cal.tight or 0) * 1000), math.floor((cfg.timing.cal.open or 0) * 1000), math.floor(lastPing))
	stat[3].Text = ("Greens  3PT %d/%d  ·  2PT %d/%d  ·  %d/%d"):format(calG.tight, calN.tight, calG.open, calN.open, greenCount, shotCount)
end) end

---------------------------------------------------------------- animated intro (Laced mark reveal; sized to the viewport)
local function playIntro(onDone)
	local ig = make("ScreenGui", {Name = "Laced_Intro", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100000}, nil)
	ig.Parent = gethui()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local S = math.clamp(math.min(vp.X, vp.Y) * 0.34, 140, 300)   -- mark size: never bigger than a third of the short side
	local bg = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(5, 5, 7), BorderSizePixel = 0}, ig)
	make("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(14, 14, 18), Color3.fromRGB(3, 3, 5))}, bg)
	local holder, base, grad = laceMark(bg, S, UDim2.fromScale(0.5, 0.44), Vector2.new(0.5, 0.5), 2)
	local mScale = make("UIScale", {Scale = 0.82}, holder)
	if base then base.ImageTransparency = 1 end
	local sheenImg = grad and grad.Parent
	if sheenImg then sheenImg.ImageTransparency = 1 end
	local title = make("TextLabel", {Text = "Laced", FontFace = F.bold, TextSize = math.floor(S * 0.13 + 6), TextColor3 = T.text, BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.44, S * 0.5 + 26), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(320, 34), TextTransparency = 1, ZIndex = 3}, bg)
	local sub = make("TextLabel", {Text = "Basketball Duels  ·  " .. (PREMIUM and "Premium" or "Free"), FontFace = F.med, TextSize = 13, TextColor3 = T.dim, BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.44, S * 0.5 + 54), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(320, 18), TextTransparency = 1, ZIndex = 3}, bg)
	local barBg = make("Frame", {Size = UDim2.fromOffset(170, 2), Position = UDim2.new(0.5, 0, 0.44, S * 0.5 + 78), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = T.line, BorderSizePixel = 0, ZIndex = 3}, bg) make("UICorner", {CornerRadius = UDim.new(1, 0)}, barBg)
	local dc = make("TextLabel", {Text = "Need help?  " .. DISCORD_URL:gsub("^https://", ""), FontFace = F.semi, TextSize = 12, TextColor3 = T.accent, BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.44, S * 0.5 + 100), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(320, 18), TextTransparency = 1, ZIndex = 3}, bg)
	local barFill = make("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 4}, barBg) make("UICorner", {CornerRadius = UDim.new(1, 0)}, barFill)
	local q = Enum.EasingStyle.Quart
	if base then TS:Create(base, TweenInfo.new(0.8, q, Enum.EasingDirection.Out), {ImageTransparency = 0}):Play() end
	TS:Create(mScale, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	if sheenImg and not cfg.ui.reduceMotion then task.delay(0.55, function() sheenImg.ImageTransparency = 0 TS:Create(grad, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Offset = Vector2.new(1.2, 0)}):Play() end) end
	task.delay(0.35, function() TS:Create(title, TweenInfo.new(0.6, q), {TextTransparency = 0}):Play() end)
	task.delay(0.5, function() TS:Create(sub, TweenInfo.new(0.6, q), {TextTransparency = 0}):Play() end)
	task.delay(0.65, function() TS:Create(dc, TweenInfo.new(0.6, q), {TextTransparency = 0}):Play() end)
	TS:Create(barFill, TweenInfo.new(1.5, Enum.EasingStyle.Quad), {Size = UDim2.fromScale(1, 1)}):Play()
	task.delay(1.9, function()
		TS:Create(bg, TweenInfo.new(0.55), {BackgroundTransparency = 1}):Play()
		for _, o in ipairs({base, sheenImg, title, sub, dc, barBg, barFill}) do if o then pcall(function() TS:Create(o, TweenInfo.new(0.4), o:IsA("ImageLabel") and {ImageTransparency = 1} or o:IsA("TextLabel") and {TextTransparency = 1} or {BackgroundTransparency = 1}):Play() end) end end
		task.delay(0.6, function() ig:Destroy() if onDone then onDone() end end)
	end)
end
if cfg.ui.intro and not genv.__mksbd_introShown then
	genv.__mksbd_introShown = true
	task.spawn(function() playIntro(function() showPanel(true) end) end)
else
	showPanel(true)
end

genv.__mksbd_kill = function() genv.__mksbd_kill = nil for _, c in conns do pcall(function() c:Disconnect() end) end for idx = #cleanups, 1, -1 do pcall(cleanups[idx]) end for _, n in {"Laced_Intro", "MKS_Intro"} do local ii = gethui():FindFirstChild(n) if ii then ii:Destroy() end end end
return ("Laced · Basketball Duels %s (%s) loaded · executor %s · keys=%s"):format(VERSION, TIER, CAP.executor, tostring(CAP.keys))
