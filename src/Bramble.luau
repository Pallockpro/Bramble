--!nocheck
--[[
	Bramble UI  ·  v1.0.0
	A WinUI-flavoured interface library for Roblox experiences.
	One file, no uploaded assets: icons are drawn from frames, sounds ship with Roblox.
	https://bramble.thyanime.me

	Quick start (run it in your executor):

		local Bramble = loadstring(game:HttpGet("https://bramble.thyanime.me/bramble.luau"))()

		local Window = Bramble:CreateWindow({
			Title = "My Script",
			Subtitle = "v1.0",
			Welcome = true,                         -- intro screen with falling blackberries
		})

		local Player = Window:Tab({ Title = "Player", Icon = "user" })
		local Movement = Player:Section("Movement")
		Movement:Slider({ Title = "Walk speed", Min = 8, Max = 40, Default = 16, Callback = function(v) end })
		Movement:Toggle({ Title = "Auto sprint", Default = false, Callback = function(on) end })

	Full API: https://bramble.thyanime.me/docs/
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local Bramble = {}
Bramble.Version = "1.0.0"
Bramble.Windows = {}

--------------------------------------------------------------------------------
-- Tokens
--------------------------------------------------------------------------------

local FAMILY = "rbxasset://fonts/families/BuilderSans.json"
local Fonts = {
	Regular = Font.new(FAMILY, Enum.FontWeight.Regular),
	Medium = Font.new(FAMILY, Enum.FontWeight.Medium),
	SemiBold = Font.new(FAMILY, Enum.FontWeight.SemiBold),
	Bold = Font.new(FAMILY, Enum.FontWeight.Bold),
	Mono = Font.new("rbxasset://fonts/families/BuilderMono.json", Enum.FontWeight.Regular),
}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local Themes = {
	Dark = {
		Base = rgb(22, 21, 20),
		Content = rgb(29, 28, 26),
		Surface = rgb(36, 34, 32),
		SurfaceHover = rgb(43, 41, 38),
		SurfacePress = rgb(33, 31, 29),
		Control = rgb(49, 47, 44),
		ControlHover = rgb(58, 55, 51),
		NavHover = rgb(31, 30, 28),
		NavActive = rgb(38, 36, 34),
		Thumb = rgb(72, 68, 63),
		Stroke = rgb(45, 43, 40),
		StrokeStrong = rgb(62, 59, 55),
		Text = rgb(238, 234, 227),
		SubText = rgb(170, 163, 153),
		Muted = rgb(120, 114, 106),
		Overlay = rgb(10, 9, 8),
		Success = rgb(125, 190, 122),
		Warning = rgb(232, 182, 84),
		Danger = rgb(222, 90, 78),
		ShadowStrength = 1,
	},
	Light = {
		Base = rgb(234, 231, 226),
		Content = rgb(244, 242, 238),
		Surface = rgb(251, 250, 247),
		SurfaceHover = rgb(243, 241, 236),
		SurfacePress = rgb(236, 233, 228),
		Control = rgb(224, 220, 213),
		ControlHover = rgb(214, 209, 201),
		NavHover = rgb(225, 222, 216),
		NavActive = rgb(218, 214, 207),
		Thumb = rgb(252, 251, 248),
		Stroke = rgb(223, 219, 212),
		StrokeStrong = rgb(203, 198, 190),
		Text = rgb(33, 30, 27),
		SubText = rgb(96, 90, 83),
		Muted = rgb(140, 134, 126),
		Overlay = rgb(40, 34, 30),
		Success = rgb(58, 138, 64),
		Warning = rgb(176, 122, 18),
		Danger = rgb(192, 56, 44),
		ShadowStrength = 0.55,
	},
}

local Accents = {
	Bramble = rgb(196, 82, 136),
	Apricot = rgb(236, 160, 90),
	Moss = rgb(136, 176, 96),
	Tide = rgb(90, 160, 210),
	Bone = rgb(210, 198, 176),
}

Bramble.Themes = Themes
Bramble.Accents = Accents
Bramble.Fonts = Fonts

local State = {
	Theme = Themes.Dark,
	ThemeName = "Dark",
	Accent = Accents.Bramble,
}

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local function luminance(c)
	local function ch(x)
		return x <= 0.03928 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * ch(c.R) + 0.7152 * ch(c.G) + 0.0722 * ch(c.B)
end

-- Resolve a colour token against the current theme and accent.
local function C(key)
	local accent = State.Accent
	if key == "Accent" then
		return accent
	elseif key == "AccentHover" then
		return accent:Lerp(WHITE, 0.12)
	elseif key == "AccentPress" then
		return accent:Lerp(BLACK, 0.14)
	elseif key == "OnAccent" then
		return luminance(accent) > 0.36 and rgb(26, 20, 16) or rgb(255, 250, 247)
	elseif key == "DangerHover" then
		return State.Theme.Danger:Lerp(WHITE, 0.1)
	end
	return State.Theme[key]
end
Bramble.Color = C

--------------------------------------------------------------------------------
-- Instance helpers
--------------------------------------------------------------------------------

local function create(class, props, children)
	local inst = Instance.new(class)
	local parent
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			else
				inst[k] = v
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(r)
	return create("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r) })
end

local FULL = UDim.new(1, 0)

local function stroke(color, thickness, transparency, position)
	local s = create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	if position then
		pcall(function()
			s.BorderStrokePosition = Enum.BorderStrokePosition[position]
		end)
	end
	return s
end

local function pad(l, r, t, b)
	return create("UIPadding", {
		PaddingLeft = UDim.new(0, l),
		PaddingRight = UDim.new(0, r or l),
		PaddingTop = UDim.new(0, t or l),
		PaddingBottom = UDim.new(0, b or t or l),
	})
end

local function list(direction, gap, valign, halign)
	return create("UIListLayout", {
		FillDirection = direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
	})
end

local function label(props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.FontFace = Fonts.Regular
	l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = C("Text")
	l.Text = ""
	local parent = props.Parent
	props.Parent = nil
	for k, v in props do
		l[k] = v
	end
	if parent then
		l.Parent = parent
	end
	return l
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local KeyNames = {
	RightShift = "RShift",
	LeftShift = "LShift",
	RightControl = "RCtrl",
	LeftControl = "LCtrl",
	RightAlt = "RAlt",
	LeftAlt = "LAlt",
	Insert = "Ins",
	Delete = "Del",
	Backquote = "`",
	PageUp = "PgUp",
	PageDown = "PgDn",
	Return = "Enter",
	MouseButton2 = "RMB",
	MouseButton3 = "MMB",
}

local function keyName(key)
	if key == nil or key == Enum.KeyCode.Unknown then
		return "None"
	end
	return KeyNames[key.Name] or key.Name
end

local function toKeyCode(k)
	if typeof(k) == "EnumItem" then
		return k
	elseif type(k) == "string" and k ~= "" and k ~= "None" then
		local ok, v = pcall(function()
			return Enum.KeyCode[k]
		end)
		if ok then
			return v
		end
	end
	return nil
end

local function safeCall(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = xpcall(function()
			fn(table.unpack(args, 1, args.n))
		end, debug.traceback)
		if not ok then
			warn("[Bramble] callback error: " .. tostring(err))
		end
	end)
end

--------------------------------------------------------------------------------
-- Motion
--------------------------------------------------------------------------------

local Motion = { Scale = 1, Reduced = false }
Bramble.Motion = Motion

local infoCache = {}

-- Optional hooks for editions and addons. Hooks.Recolor(obj, color) -> color lets text take a
-- per-window or per-tab colour (Bramble Pro). Unset, it costs one check per tween.
local Hooks = {}

local function tween(obj, props, t, style, direction)
	local recolor = Hooks.Recolor
	if recolor and props.TextColor3 then
		local c = recolor(obj, props.TextColor3)
		if c ~= props.TextColor3 then
			props = table.clone(props)
			props.TextColor3 = c
		end
	end
	t = (t or 0.2) * Motion.Scale
	if Motion.Reduced then
		t = 0
	end
	if t <= 0.001 then
		for k, v in props do
			obj[k] = v
		end
		return nil
	end
	style = style or Enum.EasingStyle.Quint
	direction = direction or Enum.EasingDirection.Out
	local key = string.format("%.3f|%s|%s", t, style.Name, direction.Name)
	local info = infoCache[key]
	if not info then
		info = TweenInfo.new(t, style, direction)
		infoCache[key] = info
	end
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

-- Run fn once the tween finishes normally (not when another tween cancels it).
local function onDone(tw, fn)
	if not tw then
		fn()
		return
	end
	tw.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			fn()
		end
	end)
end

local Stepped = (function()
	local ok, ev = pcall(function()
		return RunService.PreRender
	end)
	return ok and ev or RunService.RenderStepped
end)()

--------------------------------------------------------------------------------
-- Sound
-- Every UI sound is one short click that ships with the Roblox client, pitched
-- per action so it works in any experience. Swap in your own with SoundIds.
--------------------------------------------------------------------------------

local DEFAULT_SOUND = "rbxasset://sounds/volume_slider.ogg"
local SoundKinds = {
	-- { pitch, volume, second-note pitch }
	Click = { 1.0, 0.4 },
	ToggleOn = { 1.22, 0.4 },
	ToggleOff = { 0.9, 0.34 },
	Tab = { 1.1, 0.32 },
	Tick = { 1.0, 0.14 },
	Open = { 0.8, 0.4 },
	Close = { 0.7, 0.36 },
	Notify = { 1.34, 0.38, 1.68 },
	Error = { 0.66, 0.46, 0.56 },
}

local Sound = {}
Sound.__index = Sound

function Sound.new(parent)
	local self = setmetatable({ Enabled = true, Volume = 1, Ids = {}, Pool = {}, Index = 0, Last = {} }, Sound)
	local folder = Instance.new("Folder")
	folder.Name = "Sounds"
	local ok = pcall(function()
		local out = Instance.new("AudioDeviceOutput")
		out.Parent = folder
		for i = 1, 10 do
			local p = Instance.new("AudioPlayer")
			p.Asset = DEFAULT_SOUND
			p.Parent = folder
			local w = Instance.new("Wire")
			w.SourceInstance = p
			w.TargetInstance = out
			w.Parent = p
			self.Pool[i] = p
		end
	end)
	self.Modern = ok
	if not ok then
		table.clear(self.Pool)
		folder:ClearAllChildren()
		for i = 1, 10 do
			self.Pool[i] = create("Sound", { SoundId = DEFAULT_SOUND, Parent = folder })
		end
	end
	folder.Parent = parent
	self.Folder = folder
	return self
end

function Sound:_fire(id, speed, volume)
	self.Index = self.Index % #self.Pool + 1
	local p = self.Pool[self.Index]
	pcall(function()
		p:Stop()
	end)
	pcall(function()
		if self.Modern then
			if p.Asset ~= id then
				p.Asset = id
			end
		elseif p.SoundId ~= id then
			p.SoundId = id
		end
		p.TimePosition = 0
		p.PlaybackSpeed = speed
		p.Volume = volume * self.Volume
		p:Play()
	end)
end

function Sound:Play(kind, pitch)
	if not self.Enabled or self.Volume <= 0 then
		return
	end
	local spec = SoundKinds[kind]
	if not spec then
		return
	end
	local now = os.clock()
	if now - (self.Last[kind] or 0) < 0.04 then
		return
	end
	self.Last[kind] = now
	local custom = self.Ids[kind]
	if custom then
		self:_fire(custom, pitch or 1, spec[2] * 1.4)
		return
	end
	local id = self.Ids.Default or DEFAULT_SOUND
	pitch = pitch or 1
	self:_fire(id, spec[1] * pitch, spec[2])
	if spec[3] then
		task.delay(0.07, function()
			self:_fire(id, spec[3] * pitch, spec[2] * 0.8)
		end)
	end
end

--------------------------------------------------------------------------------
-- Glyphs
-- Icons are drawn on a 24-unit grid from lines, rings, arcs, dots and rects,
-- built out of Frames so they stay sharp at any size and need no image assets.
--------------------------------------------------------------------------------

local function arc(cx, cy, r, side)
	local p = r + 2
	if side == "top" then
		return { "arc", cx, cy, r, cx - p, cy - p, cx + p, cy }
	elseif side == "bottom" then
		return { "arc", cx, cy, r, cx - p, cy, cx + p, cy + p }
	elseif side == "left" then
		return { "arc", cx, cy, r, cx - p, cy - p, cx, cy + p }
	end
	return { "arc", cx, cy, r, cx, cy - p, cx + p, cy + p }
end

local function rays(cx, cy, r1, r2, n, offset)
	local out = {}
	for i = 0, n - 1 do
		local a = math.rad((offset or 0) + i * 360 / n)
		table.insert(out, { "line", cx + math.cos(a) * r1, cy + math.sin(a) * r1, cx + math.cos(a) * r2, cy + math.sin(a) * r2 })
	end
	return out
end

local function join(...)
	local out = {}
	for _, t in { ... } do
		for _, v in t do
			table.insert(out, v)
		end
	end
	return out
end

local function starPoints()
	local pts = {}
	for i = 0, 9 do
		local r = (i % 2 == 0) and 9.5 or 4.1
		local a = math.rad(-90 + i * 36)
		table.insert(pts, 12 + math.cos(a) * r)
		table.insert(pts, 12.8 + math.sin(a) * r)
	end
	return pts
end

local function brambleMark()
	local t = { { "dot", 12, 14.6, 2.55 } }
	for i = 0, 5 do
		local a = math.rad(i * 60 + 30)
		table.insert(t, { "dot", 12 + math.cos(a) * 4.7, 14.6 + math.sin(a) * 4.7, 2.45 })
	end
	table.insert(t, { "line", 12, 8.6, 13.4, 3.2 })
	table.insert(t, { "line", 12, 8.4, 8.2, 6.6 })
	table.insert(t, { "line", 12, 8.4, 15.9, 6.8 })
	return t
end

local Glyphs = {
	bramble = brambleMark(),
	dot = { { "dot", 12, 12, 3 } },
	home = {
		{ "poly", { 3, 11.5, 12, 3.8, 21, 11.5 } },
		{ "poly", { 5.5, 9.8, 5.5, 20.3, 18.5, 20.3, 18.5, 9.8 } },
		{ "poly", { 10, 20.3, 10, 14.5, 14, 14.5, 14, 20.3 } },
	},
	user = { { "ring", 12, 8, 4 }, { "arc", 12, 21, 7.5, 2, 11, 22, 20 } },
	users = {
		{ "ring", 9, 8.5, 3.5 },
		{ "arc", 9, 20.5, 6.5, 0, 12, 18, 19.5 },
		{ "ring", 17, 8, 2.8 },
		{ "arc", 17, 18, 5, 15.5, 11, 24, 17 },
	},
	settings = join({ { "ring", 12, 12, 3 }, { "ring", 12, 12, 7 } }, rays(12, 12, 7.6, 10, 8, 0)),
	sliders = {
		{ "line", 4, 6, 20, 6 },
		{ "line", 4, 12, 20, 12 },
		{ "line", 4, 18, 20, 18 },
		{ "dot", 9, 6, 2.4 },
		{ "dot", 15.5, 12, 2.4 },
		{ "dot", 8, 18, 2.4 },
	},
	eye = { { "arc", 12, 15.64, 10.64, 0, 0, 24, 12 }, { "arc", 12, 8.36, 10.64, 0, 12, 24, 24 }, { "ring", 12, 12, 3 } },
	["eye-off"] = {
		{ "arc", 12, 15.64, 10.64, 0, 0, 24, 12 },
		{ "arc", 12, 8.36, 10.64, 0, 12, 24, 24 },
		{ "ring", 12, 12, 3 },
		{ "line", 4, 4, 20, 20 },
	},
	bell = {
		arc(12, 10, 6, "top"),
		{ "line", 6, 10, 6, 15.5 },
		{ "line", 18, 10, 18, 15.5 },
		{ "poly", { 6, 15.5, 4, 17.5, 20, 17.5, 18, 15.5 } },
		{ "line", 10.5, 20.5, 13.5, 20.5 },
	},
	star = { { "poly", starPoints(), true } },
	heart = {
		{ "arc", 8.25, 9.5, 4.25, 2, 3, 12.5, 9.5 },
		{ "arc", 15.75, 9.5, 4.25, 11.5, 3, 22, 9.5 },
		{ "poly", { 4, 9.5, 12, 19.5, 20, 9.5 } },
	},
	shield = { { "poly", { 12, 3, 19.5, 6, 19.5, 12, 12, 21, 4.5, 12, 4.5, 6 }, true } },
	sword = {
		{ "poly", { 20.5, 3.5, 20.5, 7, 10, 17.5, 6.5, 14 }, true },
		{ "line", 5, 12.5, 11.5, 19 },
		{ "line", 8, 16, 4, 20 },
	},
	zap = { { "poly", { 13, 2.5, 4.5, 13.5, 11.5, 13.5, 10.5, 21.5, 19.5, 10.5, 12.5, 10.5 }, true } },
	search = { { "ring", 10.5, 10.5, 6.5 }, { "line", 15.5, 15.5, 20.5, 20.5 } },
	x = { { "line", 6, 6, 18, 18 }, { "line", 18, 6, 6, 18 } },
	minus = { { "line", 6, 12, 18, 12 } },
	plus = { { "line", 6, 12, 18, 12 }, { "line", 12, 6, 12, 18 } },
	check = { { "poly", { 5, 12.5, 10, 17.5, 19, 7 } } },
	["chevron-down"] = { { "poly", { 6, 9, 12, 15, 18, 9 } } },
	["chevron-up"] = { { "poly", { 6, 15, 12, 9, 18, 15 } } },
	["chevron-right"] = { { "poly", { 9, 6, 15, 12, 9, 18 } } },
	["chevron-left"] = { { "poly", { 15, 6, 9, 12, 15, 18 } } },
	info = { { "ring", 12, 12, 9.5 }, { "line", 12, 11, 12, 16.5 }, { "dot", 12, 7.8, 1.3 } },
	alert = { { "poly", { 12, 3.5, 21.5, 19.5, 2.5, 19.5 }, true }, { "line", 12, 9.5, 12, 13.5 }, { "dot", 12, 16.5, 1.2 } },
	["check-circle"] = { { "ring", 12, 12, 9.5 }, { "poly", { 7.5, 12.5, 10.5, 15.5, 16.5, 9 } } },
	["x-circle"] = { { "ring", 12, 12, 9.5 }, { "line", 9, 9, 15, 15 }, { "line", 15, 9, 9, 15 } },
	palette = {
		{ "ring", 12, 12, 9.5 },
		{ "dot", 7.5, 11, 1.4 },
		{ "dot", 10, 7, 1.4 },
		{ "dot", 14.5, 7, 1.4 },
		{ "dot", 17, 11, 1.4 },
	},
	volume = {
		{ "poly", { 3, 9.5, 7, 9.5, 12, 5, 12, 19, 7, 14.5, 3, 14.5 }, true },
		{ "arc", 13, 12, 4, 13, 0, 24, 24 },
		{ "arc", 13, 12, 8, 13, 4, 24, 20 },
	},
	music = {
		{ "ring", 7, 17.5, 2.5 },
		{ "ring", 17, 15.5, 2.5 },
		{ "line", 9.5, 17.5, 9.5, 5.5 },
		{ "line", 19.5, 15.5, 19.5, 3.5 },
		{ "line", 9.5, 5.5, 19.5, 3.5 },
	},
	crosshair = join({ { "ring", 12, 12, 8 }, { "dot", 12, 12, 1.2 } }, {
		{ "line", 12, 1.5, 12, 6.5 },
		{ "line", 12, 17.5, 12, 22.5 },
		{ "line", 1.5, 12, 6.5, 12 },
		{ "line", 17.5, 12, 22.5, 12 },
	}),
	target = { { "ring", 12, 12, 9 }, { "ring", 12, 12, 5 }, { "dot", 12, 12, 1.6 } },
	box = { { "rect", 3.5, 5.5, 17, 15, 2 }, { "line", 3.5, 10, 20.5, 10 }, { "line", 10, 14, 14, 14 } },
	layers = {
		{ "poly", { 12, 3, 21, 8, 12, 13, 3, 8 }, true },
		{ "poly", { 3, 12.5, 12, 17.5, 21, 12.5 } },
		{ "poly", { 3, 17, 12, 22, 21, 17 } },
	},
	flag = { { "line", 5, 21, 5, 3.5 }, { "poly", { 5, 4, 18.5, 4, 15.5, 8.75, 18.5, 13.5, 5, 13.5 }, true } },
	lock = {
		{ "rect", 5, 11, 14, 10, 2.5 },
		arc(12, 8, 4, "top"),
		{ "line", 8, 8, 8, 11 },
		{ "line", 16, 8, 16, 11 },
		{ "dot", 12, 16, 1.3 },
	},
	sun = join({ { "ring", 12, 12, 4 } }, rays(12, 12, 7, 9.6, 8, 0)),
	code = { { "poly", { 8, 6.5, 2.5, 12, 8, 17.5 } }, { "poly", { 16, 6.5, 21.5, 12, 16, 17.5 } } },
	folder = { { "poly", { 3, 5.5, 10, 5.5, 12, 8.5, 21, 8.5, 21, 19, 3, 19 }, true } },
	clock = { { "ring", 12, 12, 9 }, { "poly", { 12, 7, 12, 12, 15.5, 14 } } },
	cursor = { { "poly", { 5, 3.5, 5, 19, 9.5, 15, 12.5, 21, 15, 20, 12, 14, 18, 14 }, true } },
	keyboard = {
		{ "rect", 2.5, 6, 19, 12, 2.5 },
		{ "dot", 6.5, 10, 1 },
		{ "dot", 10, 10, 1 },
		{ "dot", 13.5, 10, 1 },
		{ "dot", 17, 10, 1 },
		{ "line", 8.5, 14.3, 15.5, 14.3 },
	},
	monitor = { { "rect", 2.5, 4, 19, 13, 2 }, { "line", 12, 17, 12, 20.5 }, { "line", 8, 20.5, 16, 20.5 } },
	gamepad = {
		{ "rect", 2.5, 7, 19, 11, 5 },
		{ "line", 6.5, 12.5, 10.5, 12.5 },
		{ "line", 8.5, 10.5, 8.5, 14.5 },
		{ "dot", 15.5, 11.5, 1.1 },
		{ "dot", 17.5, 13.7, 1.1 },
	},
	compass = { { "ring", 12, 12, 9.5 }, { "poly", { 15.5, 8.5, 13.5, 13.5, 8.5, 15.5, 10.5, 10.5 }, true } },
	map = {
		{ "poly", { 3, 6, 9, 3.5, 15, 6, 21, 3.5, 21, 18, 15, 20.5, 9, 18, 3, 20.5 }, true },
		{ "line", 9, 3.5, 9, 18 },
		{ "line", 15, 6, 15, 20.5 },
	},
	pin = { arc(12, 9.5, 6, "top"), { "poly", { 6, 9.5, 12, 20.5, 18, 9.5 } }, { "ring", 12, 9.5, 2 } },
	trophy = {
		arc(12, 7, 6, "bottom"),
		{ "line", 6, 3.5, 18, 3.5 },
		{ "line", 6, 3.5, 6, 7 },
		{ "line", 18, 3.5, 18, 7 },
		{ "line", 12, 13, 12, 18 },
		{ "line", 8, 20, 16, 20 },
		arc(5, 8, 2.5, "left"),
		arc(19, 8, 2.5, "right"),
	},
	chart = { { "line", 6, 20, 6, 12 }, { "line", 12, 20, 12, 5 }, { "line", 18, 20, 18, 9 } },
	coin = { { "ring", 12, 12, 9 }, { "ring", 12, 12, 5.5 } },
	camera = {
		{ "rect", 3, 7, 18, 13, 2.5 },
		{ "ring", 12, 13.5, 3.5 },
		{ "poly", { 8.5, 7, 10, 4.5, 14, 4.5, 15.5, 7 } },
	},
	message = { { "rect", 3, 4, 18, 13, 2.5 }, { "poly", { 8, 17, 8, 21, 12.5, 17 } } },
	list = {
		{ "dot", 5, 6, 1.3 },
		{ "dot", 5, 12, 1.3 },
		{ "dot", 5, 18, 1.3 },
		{ "line", 9, 6, 20, 6 },
		{ "line", 9, 12, 20, 12 },
		{ "line", 9, 18, 20, 18 },
	},
	grid = {
		{ "rect", 4, 4, 7, 7, 1.5 },
		{ "rect", 13, 4, 7, 7, 1.5 },
		{ "rect", 4, 13, 7, 7, 1.5 },
		{ "rect", 13, 13, 7, 7, 1.5 },
	},
	trash = {
		{ "line", 4, 6.5, 20, 6.5 },
		{ "poly", { 9, 6.5, 9, 4, 15, 4, 15, 6.5 } },
		{ "poly", { 6, 6.5, 7, 20, 17, 20, 18, 6.5 } },
		{ "line", 10, 10.5, 10, 16 },
		{ "line", 14, 10.5, 14, 16 },
	},
	download = { { "line", 12, 3.5, 12, 15 }, { "poly", { 7, 10, 12, 15, 17, 10 } }, { "poly", { 4, 15.5, 4, 20, 20, 20, 20, 15.5 } } },
	upload = { { "line", 12, 15, 12, 3.5 }, { "poly", { 7, 8.5, 12, 3.5, 17, 8.5 } }, { "poly", { 4, 15.5, 4, 20, 20, 20, 20, 15.5 } } },
	copy = { { "rect", 8, 8, 12, 12, 2 }, { "poly", { 16, 8, 16, 4, 4, 4, 4, 16, 8, 16 } } },
	["arrow-right"] = { { "line", 4, 12, 20, 12 }, { "poly", { 14, 6, 20, 12, 14, 18 } } },
	external = {
		{ "poly", { 14, 4, 20, 4, 20, 10 } },
		{ "line", 20, 4, 11, 13 },
		{ "poly", { 17, 14, 17, 20, 4, 20, 4, 7, 10, 7 } },
	},
	menu = { { "line", 4, 6, 20, 6 }, { "line", 4, 12, 20, 12 }, { "line", 4, 18, 20, 18 } },
	more = { { "dot", 6, 12, 1.5 }, { "dot", 12, 12, 1.5 }, { "dot", 18, 12, 1.5 } },
	square = { { "rect", 4, 4, 16, 16, 2.5 } },
}
Bramble.Glyphs = Glyphs

local warned = {}

local function setStrokePos(s)
	pcall(function()
		s.BorderStrokePosition = Enum.BorderStrokePosition.Center
	end)
end

-- Returns { Frame, Parts, SetColor(color, t) }.
local function glyph(name, size, color)
	local holder = create("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
	})
	local parts = {}
	local icon = { Frame = holder, Parts = parts }

	local isImage = type(name) == "number" or (type(name) == "string" and (name:match("^rbx") or name:match("^http")))
	if isImage then
		local img = create("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = type(name) == "number" and ("rbxassetid://" .. name) or name,
			ImageColor3 = color,
			ScaleType = Enum.ScaleType.Fit,
			Parent = holder,
		})
		table.insert(parts, { img, "ImageColor3" })
	else
		local def = Glyphs[name]
		if not def then
			if not warned[name] then
				warned[name] = true
				warn("[Bramble] unknown icon '" .. tostring(name) .. "'")
			end
			def = Glyphs.dot
		end
		local k = size / 24
		local th = math.max(1.5, math.floor(size / 12 * 2 + 0.5) / 2)

		local function line(x1, y1, x2, y2)
			local dx, dy = (x2 - x1) * k, (y2 - y1) * k
			local len = math.sqrt(dx * dx + dy * dy) + th
			-- Thin frames rotated by exactly 90 degrees can vanish at small sizes,
			-- so vertical lines are drawn upright instead of rotated.
			local vertical = math.abs(dx) < 1e-3
			local f = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset((x1 + x2) / 2 * k, (y1 + y2) / 2 * k),
				Size = vertical and UDim2.fromOffset(th, len) or UDim2.fromOffset(len, th),
				Rotation = vertical and 0 or math.deg(math.atan2(dy, dx)),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Parent = holder,
			}, { corner(FULL) })
			table.insert(parts, { f, "BackgroundColor3" })
		end

		local function ring(cx, cy, r, parent)
			local f = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, cy),
				Size = UDim2.fromOffset(r * 2, r * 2),
				BackgroundTransparency = 1,
				Parent = parent,
			}, { corner(FULL) })
			local s = stroke(color, th)
			setStrokePos(s)
			s.Parent = f
			table.insert(parts, { s, "Color" })
		end

		for _, p in def do
			local kind = p[1]
			if kind == "line" then
				line(p[2], p[3], p[4], p[5])
			elseif kind == "poly" then
				local pts = p[2]
				local n = #pts / 2
				for i = 1, n - 1 do
					line(pts[i * 2 - 1], pts[i * 2], pts[i * 2 + 1], pts[i * 2 + 2])
				end
				if p[3] then
					line(pts[n * 2 - 1], pts[n * 2], pts[1], pts[2])
				end
			elseif kind == "ring" then
				ring(p[2] * k, p[3] * k, p[4] * k, holder)
			elseif kind == "dot" then
				local f = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(p[2] * k, p[3] * k),
					Size = UDim2.fromOffset(p[4] * 2 * k, p[4] * 2 * k),
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					Parent = holder,
				}, { corner(FULL) })
				table.insert(parts, { f, "BackgroundColor3" })
			elseif kind == "rect" then
				local f = create("Frame", {
					Position = UDim2.fromOffset(p[2] * k, p[3] * k),
					Size = UDim2.fromOffset(p[4] * k, p[5] * k),
					BackgroundTransparency = 1,
					Parent = holder,
				}, { corner(p[6] * k) })
				local s = stroke(color, th)
				setStrokePos(s)
				s.Parent = f
				table.insert(parts, { s, "Color" })
			elseif kind == "arc" then
				local cx, cy, r, x1, y1, x2, y2 = p[2], p[3], p[4], p[5], p[6], p[7], p[8]
				local clip = create("Frame", {
					Position = UDim2.fromOffset(x1 * k, y1 * k),
					Size = UDim2.fromOffset((x2 - x1) * k, (y2 - y1) * k),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Parent = holder,
				})
				ring((cx - x1) * k, (cy - y1) * k, r * k, clip)
			end
		end
	end

	function icon:SetColor(c, t)
		if Hooks.Recolor then
			c = Hooks.Recolor(holder, c)
		end
		for _, part in parts do
			if t and t > 0 then
				tween(part[1], { [part[2]] = c }, t)
			else
				part[1][part[2]] = c
			end
		end
	end

	return icon
end
Bramble.Icon = glyph

--------------------------------------------------------------------------------
-- Shared visuals
--------------------------------------------------------------------------------

local SHADOW = { { 2, 0.86 }, { 6, 0.9 }, { 12, 0.94 }, { 22, 0.97 } }

local function shadow(parent, radius)
	local layers = {}
	for i, spec in SHADOW do
		local grow = spec[1]
		local f = create("Frame", {
			Name = "Shadow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, math.floor(grow * 0.4)),
			Size = UDim2.new(1, grow * 2, 1, grow * 2),
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = parent,
		}, { corner(radius + grow) })
		layers[i] = f
	end
	return layers
end

local function shadowTarget(i)
	return 1 - (1 - SHADOW[i][2]) * State.Theme.ShadowStrength
end

-- Where windows go. Executors (Potassium and others) provide gethui(), a container the game's own
-- scripts can't see or clear; anywhere else it's the player's PlayerGui.
local function guiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	local lp = Players.LocalPlayer
	if lp then
		return lp:WaitForChild("PlayerGui")
	end
	return game:GetService("StarterGui")
end

-- A table shared by every script the executor runs (getgenv), or _G elsewhere.
local function sharedStore()
	local ok, env = pcall(function()
		return getgenv and getgenv()
	end)
	return (ok and type(env) == "table") and env or _G
end

--------------------------------------------------------------------------------
-- Classes
--------------------------------------------------------------------------------

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

local Elements = {}

-- Register a paint function: called now (instantly) and again on theme/accent changes.
function Window:_paint(fn)
	table.insert(self._painters, fn)
	fn(0)
	return fn
end

function Window:_theme(inst, map)
	return self:_paint(function(t)
		local props = {}
		for prop, key in map do
			props[prop] = C(key)
		end
		tween(inst, props, t or 0)
	end)
end

function Window:_repaint(t)
	for _, fn in self._painters do
		fn(t or 0.3)
	end
	for i, layer in self.Shadow do
		if self.Visible then
			layer.BackgroundTransparency = self:_shadowTarget(i)
		end
	end
end

-- The window's drop shadow, or fully clear when Shadow is off.
function Window:_shadowTarget(i)
	return self.ShadowOn and shadowTarget(i) or 1
end

function Window:_conn(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self._conns, c)
	return c
end

function Window:_animate(key, fn)
	self._anims[key] = fn
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

local function resolveAccent(a)
	if typeof(a) == "Color3" then
		return a
	elseif type(a) == "string" then
		if Accents[a] then
			return Accents[a]
		end
		local ok, c = pcall(Color3.fromHex, a)
		if ok then
			return c
		end
	end
	return State.Accent
end

function Bramble:SetTheme(name)
	local theme = Themes[name]
	if not theme then
		warn("[Bramble] unknown theme '" .. tostring(name) .. "'")
		return
	end
	State.Theme = theme
	State.ThemeName = name
	for _, w in Bramble.Windows do
		w:_repaint()
	end
end

function Bramble:SetAccent(accent)
	State.Accent = resolveAccent(accent)
	for _, w in Bramble.Windows do
		w:_repaint()
	end
end

function Bramble:GetTheme()
	return State.ThemeName, State.Accent
end

function Bramble:CreateWindow(config)
	config = config or {}
	local self = setmetatable({}, Window)
	self.Config = config
	self.Title = config.Title or "Bramble"
	self.Tabs = {}
	self.Flags = {}
	self.Visible = false
	self._painters = {}
	self._conns = {}
	self._anims = {}
	self._navOrder = 0
	self._dialogs = 0
	self._toggleKeyListeners = {}
	self._tierListeners = {}
	self._locks = {}
	-- Tiers: with no KeySystem and no Tier, everything is unlocked.
	self.Tier = config.Tier or (config.KeySystem and "Free") or nil
	self.IsPremium = self.Tier == nil or self.Tier ~= "Free"

	local size = config.Size
	if typeof(size) == "UDim2" then
		size = Vector2.new(size.X.Offset, size.Y.Offset)
	end
	self.Size = size or Vector2.new(720, 480)
	self.MinSize = config.MinSize or Vector2.new(560, 380)
	self.SidebarWidth = config.SidebarWidth or 214
	self.ToggleKey = toKeyCode(config.ToggleKey) or Enum.KeyCode.RightShift
	self.ShadowOn = config.Shadow ~= false
	self._shadowListeners = {}

	if config.Theme and Themes[config.Theme] then
		State.Theme = Themes[config.Theme]
		State.ThemeName = config.Theme
	end
	if config.Accent then
		State.Accent = resolveAccent(config.Accent)
	end
	if config.RespectReducedMotion ~= false then
		local ok, reduced = pcall(function()
			return GuiService.ReducedMotionEnabled
		end)
		Motion.Reduced = ok and reduced == true
	end

	-- Root -------------------------------------------------------------------
	local gui = create("ScreenGui", {
		Name = "Bramble",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 50,
	})
	self.Gui = gui

	self.Sound = Sound.new(gui)
	self.Sound.Enabled = config.Sounds ~= false
	self.Sound.Volume = config.SoundVolume or 1
	if config.SoundIds then
		for k, v in config.SoundIds do
			self.Sound.Ids[k] = v
		end
	end

	local holder = create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
	})
	self.Holder = holder
	self.UIScale = create("UIScale", { Parent = holder })
	self.Shadow = shadow(holder, 10)

	local body = create("CanvasGroup", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		GroupTransparency = 1,
		ZIndex = 1,
		Parent = holder,
	}, { corner(10) })
	self.Body = body
	self:_theme(body, { BackgroundColor3 = "Base" })
	local bodyStroke = stroke(C("StrokeStrong"), 1, 0, "Inner")
	bodyStroke.Parent = body
	self:_theme(bodyStroke, { Color = "StrokeStrong" })

	self:_buildTitleBar()
	self:_buildNav()
	self:_buildPanel()
	self:_buildGrip()
	self:_buildPill()

	self.DialogLayer = create("Frame", {
		Name = "Dialogs",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
		Active = true,
		Parent = body,
	})
	self:_theme(self.DialogLayer, { BackgroundColor3 = "Overlay" })

	-- The window joins the game at the end of this frame, not now. Tabs, sections and
	-- elements a script adds right after CreateWindow are then built off-screen and laid
	-- out once, instead of the engine redoing layout for every one of them. No frame is
	-- drawn in between, so nothing looks different.
	local guiTarget = config.Parent or guiParent()
	task.defer(function()
		if not self.Destroyed and gui.Parent == nil then
			gui.Parent = guiTarget
		end
	end)
	table.insert(Bramble.Windows, self)

	-- Running the same script again (common in executors) replaces its old window instead of
	-- leaving two on screen. Windows are matched by title, across runs, through the shared table.
	if config.ReplaceOld ~= false then
		local store = sharedStore()
		local open = rawget(store, "BrambleOpenWindows")
		if type(open) ~= "table" then
			open = {}
			store.BrambleOpenWindows = open
		end
		local key = tostring(config.Title or "Bramble")
		local old = open[key]
		if old and old ~= self and not old.Destroyed and type(old.Destroy) == "function" then
			pcall(old.Destroy, old)
		end
		open[key] = self
	end

	-- Position, scale, smoothing ---------------------------------------------
	local function viewport()
		local v = gui.AbsoluteSize
		if v.X < 2 then
			local cam = workspace.CurrentCamera
			v = cam and cam.ViewportSize or Vector2.new(1280, 720)
		end
		return v
	end
	self._viewport = viewport

	local vp = viewport()
	self._target = vp / 2
	self._pos = self._target
	holder.Position = UDim2.fromOffset(self._pos.X, self._pos.Y)
	self:_rescale()
	self:_conn(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:_rescale()
		if self._moved then
			self._target = self:_clamp(self._target)
		else
			self._target = viewport() / 2
			self._pos = self._target
			holder.Position = UDim2.fromOffset(math.floor(self._pos.X + 0.5), math.floor(self._pos.Y + 0.5))
		end
	end)

	self:_conn(Stepped, function(dt)
		local cur, tgt = self._pos, self._target
		if (cur - tgt).Magnitude > 0.05 then
			cur = cur:Lerp(tgt, 1 - math.exp(-dt * 24))
			self._pos = cur
			holder.Position = UDim2.fromOffset(math.floor(cur.X + 0.5), math.floor(cur.Y + 0.5))
		end
		for key, fn in self._anims do
			if fn(dt) then
				self._anims[key] = nil
			end
		end
	end)

	self:_conn(UserInputService.InputBegan, function(input, processed)
		if processed or self.Destroyed then
			return
		end
		if input.KeyCode == self.ToggleKey and self.ToggleKey ~= Enum.KeyCode.Unknown and not self._welcoming and not self._gated and not self._listening then
			self:Toggle()
		end
	end)

	-- Open -------------------------------------------------------------------
	local function open()
		-- DefaultTab (or a tab made with Default = true) is where the window opens,
		-- after the welcome and key screens, whatever the tier.
		local target = config.DefaultTab or self._defaultTab
		if target ~= nil then
			self:SelectTab(target, true)
		end
		self:SetVisible(true)
	end
	local function gate()
		if config.KeySystem then
			self:_keyScreen(false, open)
		else
			open()
		end
	end
	if config.Welcome then
		self:_welcome(config.Welcome, gate)
	elseif config.Visible ~= false or config.KeySystem then
		task.defer(gate)
	end

	return self
end

function Window:_rescale()
	local vp = self._viewport()
	local fit = math.min(1, (vp.X - 32) / self.Size.X, (vp.Y - 32) / self.Size.Y)
	self.BaseScale = math.clamp(fit, 0.5, 1) * (self.UserScale or self.Config.Scale or 1)
	if self.Visible and not self._animatingScale then
		self.UIScale.Scale = self.BaseScale
	end
end

function Window:_clamp(pos)
	local vp = self._viewport()
	local half = self.Size * self.BaseScale / 2
	local x = math.clamp(pos.X, -half.X + 80, vp.X + half.X - 80)
	local y = math.clamp(pos.Y, half.Y, vp.Y + half.Y - 60)
	return Vector2.new(x, y)
end

function Window:_buildTitleBar()
	local bar = create("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = self.Body,
	})
	self.TitleBar = bar

	local heading = create("Frame", {
		Name = "Heading",
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -120, 1, 0),
		BackgroundTransparency = 1,
		Parent = bar,
	}, { list(Enum.FillDirection.Horizontal, 10, Enum.VerticalAlignment.Center) })

	local logo = glyph(self.Config.Icon or "bramble", 18, C("Accent"))
	logo.Frame.LayoutOrder = 1
	logo.Frame.Parent = heading
	self:_paint(function(t)
		logo:SetColor(C("Accent"), t)
	end)

	local title = label({
		Text = self.Title,
		FontFace = Fonts.SemiBold,
		TextSize = 14,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		LayoutOrder = 2,
		Parent = heading,
	})
	self:_theme(title, { TextColor3 = "Text" })

	if self.Config.Subtitle then
		local sub = label({
			Text = self.Config.Subtitle,
			TextSize = 13,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			LayoutOrder = 3,
			Parent = heading,
		})
		self:_theme(sub, { TextColor3 = "Muted" })
	end

	if self.Tier then
		local chip = label({
			Name = "Tier",
			Text = self.Tier,
			FontFace = Fonts.SemiBold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center,
			BackgroundTransparency = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			LayoutOrder = 4,
			Parent = heading,
		})
		corner(FULL).Parent = chip
		pad(9, 9, 0, 0).Parent = chip
		self.TierScale = create("UIScale", { Parent = chip })
		self.TierChip = chip
		self:_paint(function(t)
			self:_paintTier(t)
		end)
	end

	local caption = create("Frame", {
		Name = "Caption",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 7),
		Size = UDim2.fromOffset(84, 32),
		BackgroundTransparency = 1,
		Parent = bar,
	}, { list(Enum.FillDirection.Horizontal, 4, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right) })

	local function captionButton(iconName, order, danger, onClick)
		local b = create("TextButton", {
			Name = iconName,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(40, 32),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Parent = caption,
		}, { corner(6) })
		local ic = glyph(iconName, 14, C("SubText"))
		ic.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Frame.Position = UDim2.fromScale(0.5, 0.5)
		ic.Frame.Parent = b
		local hovered = false
		local function paint(t)
			t = t or 0.14
			local bg = danger and C("Danger") or C("SurfaceHover")
			tween(b, { BackgroundColor3 = bg, BackgroundTransparency = hovered and 0 or 1 }, t)
			ic:SetColor(hovered and (danger and rgb(255, 248, 245) or C("Text")) or C("SubText"), t)
		end
		self:_paint(paint)
		b.MouseEnter:Connect(function()
			hovered = true
			paint()
		end)
		b.MouseLeave:Connect(function()
			hovered = false
			paint()
		end)
		b.Activated:Connect(onClick)
		return b
	end

	captionButton("minus", 1, false, function()
		self.Sound:Play("Click")
		self:SetVisible(false)
	end)
	captionButton("x", 2, true, function()
		self.Sound:Play("Click")
		self:_requestClose()
	end)

	-- Dragging (title bar), smoothed in the Stepped loop.
	local dragInput, dragStart, startPos
	bar.InputBegan:Connect(function(input)
		if isPress(input) then
			dragInput = input
			dragStart = input.Position
			startPos = self._target
		end
	end)
	self:_conn(UserInputService.InputChanged, function(input)
		if dragInput and isMove(input) and (input.UserInputType ~= Enum.UserInputType.Touch or input == dragInput) then
			local d = input.Position - dragStart
			self._moved = true
			self._target = self:_clamp(startPos + Vector2.new(d.X, d.Y))
		end
	end)
	self:_conn(UserInputService.InputEnded, function(input)
		if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
			dragInput = nil
		end
	end)
end

function Window:_buildNav()
	local nav = create("Frame", {
		Name = "Nav",
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(0, self.SidebarWidth, 1, -46),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = self.Body,
	})
	self.Nav = nav

	local profileHeight = self.Config.Profile == false and 0 or 66
	local scroll = create("ScrollingFrame", {
		Name = "Tabs",
		Size = UDim2.new(1, 0, 1, -profileHeight),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		Parent = nav,
	})
	self:_theme(scroll, { ScrollBarImageColor3 = "StrokeStrong" })

	self.NavItems = create("Frame", {
		Name = "Items",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = scroll,
	}, { pad(8, 8, 4, 8), list(Enum.FillDirection.Vertical, 2) })

	self.Indicator = create("Frame", {
		Name = "Indicator",
		Size = UDim2.fromOffset(3, 16),
		Position = UDim2.fromOffset(10, 0),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = scroll,
	}, { corner(FULL) })
	self:_theme(self.Indicator, { BackgroundColor3 = "Accent" })

	if profileHeight > 0 then
		self:_buildProfile(nav, profileHeight)
	end
end

function Window:_buildProfile(nav, height)
	local cfg = type(self.Config.Profile) == "table" and self.Config.Profile or {}
	local lp = Players.LocalPlayer
	local userId = cfg.UserId or (lp and lp.UserId) or 1
	local display = cfg.DisplayName or (lp and lp.DisplayName) or "Player"
	local name = cfg.Name or (lp and lp.Name) or "player"

	local card = create("Frame", {
		Name = "Profile",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		Parent = nav,
	})
	self.ProfileCard = card

	local rule = create("Frame", {
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.fromOffset(12, 0),
		BorderSizePixel = 0,
		Parent = card,
	})
	self:_theme(rule, { BackgroundColor3 = "Stroke" })

	local avatar = create("Frame", {
		Name = "Avatar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BorderSizePixel = 0,
		Parent = card,
	}, { corner(FULL) })
	self:_theme(avatar, { BackgroundColor3 = "Control" })

	local initials = label({
		Text = string.upper(string.sub(display, 1, 1)),
		FontFace = Fonts.SemiBold,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = avatar,
	})
	self:_theme(initials, { TextColor3 = "SubText" })

	local img = create("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId),
		ImageTransparency = 1,
		Parent = avatar,
	}, { corner(FULL) })
	-- Roblox skips fetching images that are fully transparent, so preload the
	-- headshot explicitly and fade it in once it arrives.
	task.spawn(function()
		local ok = false
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync({ img }, function(_, status)
				ok = status == Enum.AssetFetchStatus.Success
			end)
		end)
		if img.Parent and ok then
			tween(img, { ImageTransparency = 0 }, 0.45)
			tween(initials, { TextTransparency = 1 }, 0.3)
		end
	end)

	local chipWidth = 0
	local preferTouch = false
	pcall(function()
		preferTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end)
	if not preferTouch and self.ToggleKey ~= Enum.KeyCode.Unknown then
		-- Shows the show/hide key. Click it, then press a key to change it.
		local chip = create("TextButton", {
			Name = "Key",
			Text = keyName(self.ToggleKey),
			AutoButtonColor = false,
			FontFace = Fonts.Mono,
			TextSize = 11,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			Parent = card,
		}, { corner(4), pad(6, 6, 0, 0), create("UISizeConstraint", { MinSize = Vector2.new(30, 20) }) })
		local cs = stroke(C("Stroke"), 1, 0, "Inner")
		cs.Parent = chip
		self.KeyChip = chip
		chipWidth = 58
		local listening, hovered = false, false
		local function paintChip(t)
			t = t or 0.14
			tween(chip, {
				TextColor3 = listening and C("Accent") or (hovered and C("SubText") or C("Muted")),
				BackgroundTransparency = (listening or hovered) and 0 or 1,
				BackgroundColor3 = listening and C("Base") or C("Control"),
			}, t)
			tween(cs, { Color = listening and C("Accent") or C("StrokeStrong") }, t)
		end
		self:_paint(paintChip)
		chip.MouseEnter:Connect(function()
			hovered = true
			paintChip()
		end)
		chip.MouseLeave:Connect(function()
			hovered = false
			paintChip()
		end)
		local function stop()
			listening = false
			chip.Text = keyName(self.ToggleKey)
			task.defer(function()
				if self._listening == chip then
					self._listening = nil
				end
			end)
			paintChip()
		end
		chip.Activated:Connect(function()
			if listening then
				stop()
				return
			end
			if self._listening then
				return
			end
			listening = true
			self._listening = chip
			chip.Text = "..."
			self.Sound:Play("Click")
			paintChip()
		end)
		self:_conn(UserInputService.InputBegan, function(input)
			if not listening or input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local kc = input.KeyCode
			if kc ~= Enum.KeyCode.Escape and kc ~= Enum.KeyCode.Backspace and kc ~= Enum.KeyCode.Delete then
				self:SetToggleKey(kc)
				self.Sound:Play("ToggleOn")
			end
			stop()
		end)
	end

	local names = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 62, 0.5, 0),
		Size = UDim2.new(1, -62 - 14 - chipWidth, 0, 36),
		BackgroundTransparency = 1,
		Parent = card,
	})
	local dn = label({
		Text = display,
		FontFace = Fonts.SemiBold,
		TextSize = 14,
		Size = UDim2.new(1, 0, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = names,
	})
	self:_theme(dn, { TextColor3 = "Text" })
	local un = label({
		Text = "@" .. name,
		TextSize = 12,
		Position = UDim2.fromOffset(0, 19),
		Size = UDim2.new(1, 0, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = names,
	})
	self:_theme(un, { TextColor3 = "Muted" })
end

function Window:_buildPanel()
	local w = self.SidebarWidth
	local panel = create("Frame", {
		Name = "Panel",
		Position = UDim2.fromOffset(w, 46),
		Size = UDim2.new(1, -w + 12, 1, -46 + 12),
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = self.Body,
	}, { corner(8) })
	self.Panel = panel
	self:_theme(panel, { BackgroundColor3 = "Content" })
	local ps = stroke(C("Stroke"), 1, 0, "Inner")
	ps.Parent = panel
	self:_theme(ps, { Color = "Stroke" })

	self.HeaderLabel = label({
		Name = "Header",
		Text = "",
		FontFace = Fonts.SemiBold,
		TextSize = 24,
		Position = UDim2.fromOffset(28, 20),
		Size = UDim2.new(1, -68, 0, 30),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = panel,
	})
	self:_theme(self.HeaderLabel, { TextColor3 = "Text" })

	self.Pages = create("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, -12, 1, -62 - 12),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = panel,
	})

	-- Covers the pages area during a tab switch: fades in over the old page, then a soft
	-- gradient edge wipes away in the direction of travel to reveal the new one.
	self.Cover = create("Frame", {
		Name = "Cover",
		Position = UDim2.fromOffset(1, 56),
		Size = UDim2.new(1, -14, 1, -56 - 13),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
		Parent = panel,
	})
	self.CoverGradient = create("UIGradient", { Rotation = 90, Parent = self.Cover })
	self:_theme(self.Cover, { BackgroundColor3 = "Content" })
end

function Window:_buildGrip()
	if self.Config.Resizable == false then
		return
	end
	local grip = create("TextButton", {
		Name = "Resize",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		ZIndex = 40,
		Parent = self.Body,
	})
	local dots = {}
	for i, p in { { 13, 7 }, { 13, 13 }, { 7, 13 } } do
		dots[i] = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(p[1], p[2]),
			Size = UDim2.fromOffset(3, 3),
			BorderSizePixel = 0,
			Parent = grip,
		}, { corner(FULL) })
	end
	local hovered, active = false, false
	local function paint(t)
		for _, d in dots do
			tween(d, { BackgroundColor3 = (hovered or active) and C("SubText") or C("Muted"), BackgroundTransparency = (hovered or active) and 0 or 0.35 }, t or 0.15)
		end
	end
	self:_paint(paint)
	grip.MouseEnter:Connect(function()
		hovered = true
		paint()
	end)
	grip.MouseLeave:Connect(function()
		hovered = false
		paint()
	end)

	local input0, start, startSize, startPos
	grip.InputBegan:Connect(function(input)
		if isPress(input) then
			input0, start, startSize, startPos = input, input.Position, self.Size, self._target
			active = true
			paint()
		end
	end)
	self:_conn(UserInputService.InputChanged, function(input)
		if not input0 or not isMove(input) then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch and input ~= input0 then
			return
		end
		local scale = self.UIScale.Scale
		local d = (input.Position - start) / scale
		local vp = self._viewport() / scale
		local nx = math.clamp(startSize.X + d.X, self.MinSize.X, math.max(self.MinSize.X, vp.X - 16))
		local ny = math.clamp(startSize.Y + d.Y, self.MinSize.Y, math.max(self.MinSize.Y, vp.Y - 16))
		local newSize = Vector2.new(math.floor(nx), math.floor(ny))
		self.Size = newSize
		self.Holder.Size = UDim2.fromOffset(newSize.X, newSize.Y)
		local pos = startPos + (newSize - startSize) * scale / 2
		self._moved = true
		self._target, self._pos = pos, pos
		self.Holder.Position = UDim2.fromOffset(math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5))
	end)
	self:_conn(UserInputService.InputEnded, function(input)
		if input0 and (input == input0 or input.UserInputType == Enum.UserInputType.MouseButton1) then
			input0 = nil
			active = false
			paint()
		end
	end)
end

function Window:_buildPill()
	local pill = create("TextButton", {
		Name = "Restore",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -64),
		Size = UDim2.fromOffset(0, 38),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = false,
		ZIndex = 30,
		Parent = self.Gui,
	}, {
		corner(FULL),
		pad(14, 14, 0, 0),
		list(Enum.FillDirection.Horizontal, 9, Enum.VerticalAlignment.Center),
	})
	self.Pill = pill
	self:_theme(pill, { BackgroundColor3 = "Content" })
	local s = stroke(C("StrokeStrong"), 1, 0, "Inner")
	s.Parent = pill
	self:_theme(s, { Color = "StrokeStrong" })

	local ic = glyph(self.Config.Icon or "bramble", 16, C("Accent"))
	ic.Frame.LayoutOrder = 1
	ic.Frame.Parent = pill
	self:_paint(function(t)
		ic:SetColor(C("Accent"), t)
	end)
	local t = label({
		Text = self.Title,
		FontFace = Fonts.Medium,
		TextSize = 14,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		LayoutOrder = 2,
		Parent = pill,
	})
	self:_theme(t, { TextColor3 = "Text" })
	local hint = label({
		Text = "Open",
		TextSize = 12,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		LayoutOrder = 3,
		Parent = pill,
	})
	self:_theme(hint, { TextColor3 = "Muted" })
	self.PillHint = hint

	pill.MouseEnter:Connect(function()
		tween(pill, { BackgroundColor3 = C("SurfaceHover") }, 0.14)
	end)
	pill.MouseLeave:Connect(function()
		tween(pill, { BackgroundColor3 = C("Content") }, 0.2)
	end)
	pill.Activated:Connect(function()
		self:SetVisible(true)
	end)
end

function Window:_showPill(show)
	local pill = self.Pill
	if self.Config.RestoreButton == false then
		return
	end
	self.PillHint.Text = self.ToggleKey ~= Enum.KeyCode.Unknown and ("Open · " .. keyName(self.ToggleKey)) or "Open"
	if show then
		pill.Visible = true
		local sc = pill:FindFirstChildOfClass("UIScale") or create("UIScale", { Parent = pill })
		sc.Scale = 0.92
		tween(pill, { Position = UDim2.new(0.5, 0, 0, 14) }, 0.45)
		task.delay(0.26, function()
			if not self.Visible then
				tween(sc, { Scale = 1 }, 0.4)
			end
		end)
	else
		onDone(tween(pill, { Position = UDim2.new(0.5, 0, 0, -64) }, 0.25, Enum.EasingStyle.Quad), function()
			if self.Visible then
				pill.Visible = false
			end
		end)
	end
end

-- Centre of the restore pill, in the same space as the window holder.
function Window:_pillCenter()
	return Vector2.new(self._viewport().X / 2, 14 + 19)
end

function Window:SetVisible(visible)
	visible = visible and true or false
	if self.Destroyed or visible == self.Visible then
		return
	end
	self.Visible = visible
	local holder, body, scale = self.Holder, self.Body, self.UIScale
	local toPill = self.Config.RestoreButton ~= false
	self._animatingScale = true
	-- Stop the drag glide from writing the position while we animate it ourselves.
	self._pos = self._target
	if visible then
		self.Sound:Play("Open")
		if not self._moved then
			self._target = self._viewport() / 2
			self._pos = self._target
		end
		holder.Visible = true
		body.GroupTransparency = 1
		local target = UDim2.fromOffset(math.floor(self._target.X + 0.5), math.floor(self._target.Y + 0.5))
		if self._minimized and toPill then
			-- Grow back out of the restore pill.
			local from = self:_pillCenter()
			holder.Position = UDim2.fromOffset(from.X, from.Y)
			scale.Scale = self.BaseScale * 0.4
			tween(holder, { Position = target }, 0.5)
			onDone(tween(scale, { Scale = self.BaseScale }, 0.5), function()
				self._animatingScale = false
			end)
			tween(body, { GroupTransparency = self.WindowTransparency or 0 }, 0.2, Enum.EasingStyle.Quad)
		else
			-- First open: rise into place.
			holder.Position = target + UDim2.fromOffset(0, 16)
			scale.Scale = self.BaseScale * 0.955
			tween(holder, { Position = target }, 0.5)
			onDone(tween(scale, { Scale = self.BaseScale }, 0.5), function()
				self._animatingScale = false
			end)
			tween(body, { GroupTransparency = self.WindowTransparency or 0 }, 0.24, Enum.EasingStyle.Quad)
		end
		self._minimized = false
		for i, layer in self.Shadow do
			layer.BackgroundTransparency = 1
			tween(layer, { BackgroundTransparency = self:_shadowTarget(i) }, 0.45)
		end
		self:_showPill(false)
	else
		self.Sound:Play("Close")
		for _, layer in self.Shadow do
			tween(layer, { BackgroundTransparency = 1 }, 0.16)
		end
		local finish = function()
			if not self.Visible then
				holder.Visible = false
				self._animatingScale = false
			end
		end
		if toPill then
			-- Minimise: shrink and travel up into the restore pill. The fade starts a beat
			-- later so the trip is visible, and finishes as it reaches the pill.
			self._minimized = true
			local to = self:_pillCenter()
			tween(holder, { Position = UDim2.fromOffset(to.X, to.Y) }, 0.42, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
			tween(scale, { Scale = self.BaseScale * 0.4 }, 0.42, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
			task.delay(Motion.Reduced and 0 or 0.15, function()
				if self.Visible then
					return
				end
				onDone(tween(body, { GroupTransparency = 1 }, 0.27, Enum.EasingStyle.Quad, Enum.EasingDirection.In), finish)
			end)
		else
			tween(scale, { Scale = self.BaseScale * 0.965 }, 0.2, Enum.EasingStyle.Quad)
			onDone(tween(body, { GroupTransparency = 1 }, 0.18, Enum.EasingStyle.Quad), finish)
		end
		self:_showPill(true)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:Show()
	self:SetVisible(true)
end

function Window:Hide()
	self:SetVisible(false)
end

function Window:SetToggleKey(key)
	local new = toKeyCode(key) or Enum.KeyCode.Unknown
	if new == self.ToggleKey then
		return
	end
	self.ToggleKey = new
	if self.KeyChip then
		self.KeyChip.Text = keyName(new)
	end
	if self.PillHint then
		self.PillHint.Text = new ~= Enum.KeyCode.Unknown and ("Open · " .. keyName(new)) or "Open"
	end
	for _, fn in self._toggleKeyListeners do
		fn(new)
	end
	safeCall(self.Config.OnToggleKeyChanged, new)
end

-- Turns the soft shadow around the window on or off.
function Window:SetShadow(on)
	on = on ~= false
	if on == self.ShadowOn then
		return
	end
	self.ShadowOn = on
	if self.Visible then
		for i, layer in self.Shadow do
			tween(layer, { BackgroundTransparency = self:_shadowTarget(i) }, 0.3)
		end
	end
	for _, fn in self._shadowListeners do
		fn(on)
	end
	safeCall(self.Config.OnShadowChanged, on)
end

function Window:SetTitle(text)
	self.Title = text
end

function Window:SetAccent(accent)
	Bramble:SetAccent(accent)
end

function Window:SetTheme(name)
	Bramble:SetTheme(name)
end

function Window:Notify(cfg)
	return Bramble:Notify(cfg)
end

function Window:_requestClose()
	if self.Config.ConfirmClose == false then
		self:Destroy()
		return
	end
	local how = self.ToggleKey ~= Enum.KeyCode.Unknown and ("press " .. keyName(self.ToggleKey) .. " or use the button at the top of the screen")
		or "use the button at the top of the screen"
	self:Dialog({
		Title = "Close " .. self.Title .. "?",
		Content = "Hide keeps everything running; " .. how .. " to bring it back. Close removes the menu until you rejoin.",
		Buttons = {
			{ Title = "Cancel" },
			{
				Title = "Hide",
				Callback = function()
					self:SetVisible(false)
				end,
			},
			{
				Title = "Close",
				Style = "Danger",
				Callback = function()
					self:Destroy()
				end,
			},
		},
	})
end

function Window:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	for _, c in self._conns do
		c:Disconnect()
	end
	table.clear(self._conns)
	-- Pages that were never opened aren't inside the window yet, so they go separately.
	for _, t in self.Tabs do
		if t.Page and t.Page.Parent == nil then
			t.Page:Destroy()
		end
	end
	local idx = table.find(Bramble.Windows, self)
	if idx then
		table.remove(Bramble.Windows, idx)
	end
	if self.Visible then
		self.Sound:Play("Close")
		tween(self.UIScale, { Scale = self.BaseScale * 0.95 }, 0.22, Enum.EasingStyle.Quad)
		for _, layer in self.Shadow do
			tween(layer, { BackgroundTransparency = 1 }, 0.16)
		end
		tween(self.Pill, { Position = UDim2.new(0.5, 0, 0, -64) }, 0.2)
		onDone(tween(self.Body, { GroupTransparency = 1 }, 0.2, Enum.EasingStyle.Quad), function()
			self.Gui:Destroy()
		end)
	else
		self.Gui:Destroy()
	end
	safeCall(self.Config.OnClose)
end

--------------------------------------------------------------------------------
-- Navigation
--------------------------------------------------------------------------------

function Window:Section(title)
	self._navOrder += 1
	local holder = create("Frame", {
		Name = "NavSection",
		Size = UDim2.new(1, 0, 0, self._navOrder == 1 and 24 or 34),
		BackgroundTransparency = 1,
		LayoutOrder = self._navOrder,
		Parent = self.NavItems,
	})
	local l = label({
		Text = title,
		FontFace = Fonts.SemiBold,
		TextSize = 12,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -5),
		Size = UDim2.new(1, -20, 0, 14),
		Parent = holder,
	})
	self:_theme(l, { TextColor3 = "Muted" })
	return holder
end

function Window:_navY(target)
	local items = {}
	for _, child in self.NavItems:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(items, child)
		end
	end
	table.sort(items, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	local y = 4
	for _, child in items do
		if child == target then
			return y
		end
		y += child.Size.Y.Offset + 2
	end
	return y
end

function Window:_moveIndicator(tab, instant)
	local ind = self.Indicator
	local h = 16
	local y = self:_navY(tab.NavButton) + (38 - h) / 2
	if self._indTween then
		self._indTween:Cancel()
		self._indTween = nil
	end
	if instant or not ind.Visible then
		ind.Visible = true
		ind.Position = UDim2.fromOffset(10, y)
		ind.Size = UDim2.fromOffset(3, h)
		return
	end
	local curY, curH = ind.Position.Y.Offset, ind.Size.Y.Offset
	if y > curY then
		-- Moving down: stretch the bottom edge first, then pull the top in.
		local t1 = tween(ind, { Size = UDim2.fromOffset(3, (y + h) - curY) }, 0.12, Enum.EasingStyle.Quad)
		self._indTween = t1
		onDone(t1, function()
			self._indTween = tween(ind, { Position = UDim2.fromOffset(10, y), Size = UDim2.fromOffset(3, h) }, 0.24)
		end)
	else
		local t1 = tween(ind, { Position = UDim2.fromOffset(10, y), Size = UDim2.fromOffset(3, (curY + curH) - y) }, 0.12, Enum.EasingStyle.Quad)
		self._indTween = t1
		onDone(t1, function()
			self._indTween = tween(ind, { Size = UDim2.fromOffset(3, h) }, 0.24)
		end)
	end
end

function Window:Tab(cfg)
	if type(cfg) == "string" then
		cfg = { Title = cfg }
	end
	cfg = cfg or {}
	local tab = setmetatable({
		Window = self,
		Title = cfg.Title or "Tab",
		Icon = cfg.Icon,
		_order = 0,
		_sections = 0,
		_loadFn = type(cfg.Load) == "function" and cfg.Load or nil,
	}, Tab)
	if cfg.Default then
		self._defaultTab = tab
	end
	self._navOrder += 1

	local btn = create("TextButton", {
		Name = "Tab_" .. tab.Title,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = self._navOrder,
		Parent = self.NavItems,
	}, { corner(6) })
	tab.NavButton = btn

	local ic
	if cfg.Icon then
		ic = glyph(cfg.Icon, 18, C("SubText"))
		ic.Frame.AnchorPoint = Vector2.new(0, 0.5)
		ic.Frame.Position = UDim2.new(0, 14, 0.5, 0)
		ic.Frame.Parent = btn
	end
	local lbl = label({
		Text = tab.Title,
		FontFace = Fonts.Medium,
		TextSize = 14,
		Position = UDim2.fromOffset(ic and 44 or 18, 0),
		Size = UDim2.new(1, -(ic and 52 or 26), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = btn,
	})

	local hovered = false
	local function paintNav(t)
		t = t or 0.16
		local active = self.Active == tab
		tween(btn, {
			BackgroundColor3 = active and C("NavActive") or C("NavHover"),
			BackgroundTransparency = (active or hovered) and 0 or 1,
		}, t)
		tween(lbl, { TextColor3 = active and C("Text") or C("SubText") }, t)
		if ic then
			ic:SetColor(active and C("Text") or C("SubText"), t)
		end
	end
	tab._paintNav = paintNav
	self:_paint(paintNav)

	btn.MouseEnter:Connect(function()
		hovered = true
		paintNav()
	end)
	btn.MouseLeave:Connect(function()
		hovered = false
		paintNav()
	end)
	btn.Activated:Connect(function()
		self:SelectTab(tab)
	end)

	local page = create("ScrollingFrame", {
		Name = "Page_" .. tab.Title,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		Visible = false,
		-- No parent yet: a page joins the window the first time its tab opens (_mountPage),
		-- so tabs nobody has looked at cost the engine nothing.
	}, { pad(28, 20, 2, 28), list(Enum.FillDirection.Vertical, 6) })
	self:_theme(page, { ScrollBarImageColor3 = "StrokeStrong" })
	tab.Page = page

	tab.Empty = label({
		Name = "Empty",
		Text = cfg.EmptyText or "Nothing in this tab yet.",
		TextSize = 14,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = 0,
		Parent = page,
	})
	self:_theme(tab.Empty, { TextColor3 = "Muted" })

	tab.Premium = cfg.Premium == true
	if tab.Premium then
		local lock = glyph("lock", 13, C("Muted"))
		lock.Frame.AnchorPoint = Vector2.new(1, 0.5)
		lock.Frame.Position = UDim2.new(1, -12, 0.5, 0)
		lock.Frame.Visible = not self.IsPremium
		lock.Frame.Parent = btn
		self:_paint(function(t)
			lock:SetColor(C("Muted"), t)
		end)
		tab.NavLock = lock
		lbl.Size = UDim2.new(1, -(ic and 52 or 26) - 18, 1, 0)
		tab.LockPanel = self:_lockPanel(tab, cfg)
	end

	table.insert(self.Tabs, tab)
	if not self.Active then
		self:SelectTab(tab, true)
	end
	return tab
end

--------------------------------------------------------------------------------
-- Skeleton loading
-- A tab with Load = function(tab) ... end builds its content the first time it opens.
-- If Load yields (an HTTP request, waiting for data), placeholder rows shimmer until it
-- returns, then wipe to the real content. tab:SetLoading(true/false) does it by hand.
--------------------------------------------------------------------------------

function Window:_buildSkeleton()
	local sk = create("Frame", {
		Name = "Skeleton",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.Pages,
	}, { pad(28, 20, 2, 28), list(Enum.FillDirection.Vertical, 6) })
	local grads = {}
	local function bar(parent, size, radius)
		local f = create("Frame", {
			Size = size,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = parent,
		}, { corner(radius or 4) })
		table.insert(grads, create("UIGradient", { Parent = f }))
		return f
	end

	local order = 0
	for si, rows in { 3, 2 } do
		order += 1
		local head = create("Frame", {
			Size = UDim2.new(1, 0, 0, si == 1 and 24 or 44),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Parent = sk,
		})
		local hb = bar(head, UDim2.fromOffset(si == 1 and 112 or 84, 11))
		hb.AnchorPoint = Vector2.new(0, 1)
		hb.Position = UDim2.new(0, 2, 1, -9)

		order += 1
		local card = create("Frame", {
			Size = UDim2.new(1, 0, 0, rows * 60),
			BorderSizePixel = 0,
			LayoutOrder = order,
			Parent = sk,
		}, { corner(7) })
		self:_theme(card, { BackgroundColor3 = "Surface" })
		local cs = stroke(C("Stroke"), 1, 0, "Inner")
		cs.Parent = card
		self:_theme(cs, { Color = "Stroke" })
		for ri = 1, rows do
			local y = (ri - 1) * 60
			if ri > 1 then
				local div = create("Frame", {
					Position = UDim2.fromOffset(16, y),
					Size = UDim2.new(1, -32, 0, 1),
					BorderSizePixel = 0,
					Parent = card,
				})
				self:_theme(div, { BackgroundColor3 = "Stroke" })
			end
			bar(card, UDim2.fromOffset(18, 18), 9).Position = UDim2.fromOffset(16, y + 21)
			bar(card, UDim2.new(0.34 - ri * 0.04, 0, 0, 10)).Position = UDim2.fromOffset(48, y + 18)
			bar(card, UDim2.new(0.52 - ri * 0.05, 0, 0, 8)).Position = UDim2.fromOffset(48, y + 35)
			local ctl = bar(card, UDim2.fromOffset(42, 22), 11)
			ctl.AnchorPoint = Vector2.new(1, 0)
			ctl.Position = UDim2.new(1, -16, 0, y + 19)
		end
	end

	-- Colour comes from the gradient (bars are white), so it follows theme changes.
	self:_paint(function()
		local base = C("Control")
		local hi = base:Lerp(C("Text"), 0.07)
		local seq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, base),
			ColorSequenceKeypoint.new(0.38, base),
			ColorSequenceKeypoint.new(0.5, hi),
			ColorSequenceKeypoint.new(0.62, base),
			ColorSequenceKeypoint.new(1, base),
		})
		for _, g in grads do
			g.Color = seq
			g.Offset = Vector2.new(-0.8, 0)
		end
	end)
	return sk, grads
end

-- One soft highlight sweeps across the bars, then a short pause. Static with Reduce Motion.
function Window:_skeletonAnim()
	if self._skelRunning or Motion.Reduced then
		return
	end
	local function anyVisible()
		for _, t in self.Tabs do
			if t.Skeleton and t.Skeleton.Visible then
				return true
			end
		end
		return false
	end
	if not anyVisible() then
		return
	end
	self._skelRunning = true
	local phase = 0
	self:_animate("skeleton", function(dt)
		phase = (phase + dt / 1.5) % 1
		local off = -0.8 + phase * 2.1
		local still = false
		for _, t in self.Tabs do
			if t.Skeleton and t.Skeleton.Visible then
				still = true
				for _, g in t.SkeletonGradients do
					g.Offset = Vector2.new(off, 0)
				end
			end
		end
		if not still then
			self._skelRunning = false
		end
		return not still
	end)
end

function Window:_startLoad(tab)
	tab._loadStarted = true
	tab.Loading = true
	local finished = false
	task.spawn(function()
		local ok, err = xpcall(tab._loadFn, debug.traceback, tab)
		if not ok then
			warn("[Bramble] tab '" .. tab.Title .. "' failed to load: " .. tostring(err))
		end
		finished = true
		if tab._skeletonShown then
			tab:SetLoading(false)
		else
			tab.Loading = false
		end
	end)
	-- Load returned without yielding: no skeleton needed at all.
	if not finished then
		tab._skeletonShown = true
		if not tab.Skeleton then
			tab.Skeleton, tab.SkeletonGradients = self:_buildSkeleton()
		end
	end
end

function Tab:SetLoading(on)
	on = on and true or false
	local w = self.Window
	if on and not self.Skeleton then
		self.Skeleton, self.SkeletonGradients = w:_buildSkeleton()
	end
	if self.Loading == on then
		return
	end
	self.Loading = on
	if w.Active == self and w.Visible and not on then
		-- Wipe from the placeholders to the real content.
		w:_transition(1, false)
	else
		w:_showActive()
	end
end

-- Pages are kept out of the window until their tab is first opened (see Window:Tab).
function Window:_mountPage(t)
	if t.Page.Parent == nil and not self.Destroyed then
		t.Page.Parent = self.Pages
	end
end

function Window:_showActive()
	for _, t in self.Tabs do
		local active = t == self.Active
		local locked = t.Premium and not self.IsPremium
		local loading = t.Loading and t.Skeleton ~= nil and not locked
		local shown = active and not locked and not loading
		t.Page.Visible = shown
		if shown then
			self:_mountPage(t)
		end
		if t.LockPanel then
			t.LockPanel.Visible = active and locked
		end
		if t.Skeleton then
			t.Skeleton.Visible = active and loading
		end
	end
	if self.Active then
		self.HeaderLabel.Text = self.Active.Title
	end
	self:_skeletonAnim()
end

function Window:SelectTab(tab, instant)
	if type(tab) == "number" then
		tab = self.Tabs[tab]
	elseif type(tab) == "string" then
		for _, t in self.Tabs do
			if t.Title == tab then
				tab = t
				break
			end
		end
	end
	if type(tab) ~= "table" or self.Active == tab then
		return
	end
	local prev = self.Active
	self.Active = tab
	if tab._loadFn and not tab._loadStarted then
		self:_startLoad(tab)
	end
	-- Attach the page now, still hidden, so its one-time setup lands while the old page
	-- fades out rather than on the frame the new one slides in.
	if not (tab.Premium and not self.IsPremium) then
		self:_mountPage(tab)
	end
	for _, t in self.Tabs do
		t._paintNav(instant and 0 or nil)
	end
	self:_moveIndicator(tab, instant or prev == nil)

	if instant or not prev then
		self:_showActive()
		return
	end
	self.Sound:Play("Tab")
	-- Content travels the same way the selection moved in the sidebar.
	local dir = (table.find(self.Tabs, tab) or 0) < (table.find(self.Tabs, prev) or 0) and -1 or 1
	self:_transition(dir, true)
	safeCall(self.Config.OnTabChanged, tab.Title)
end

local WIPE_DOWN = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.4, 1),
	NumberSequenceKeypoint.new(0.6, 0),
	NumberSequenceKeypoint.new(1, 0),
})
local WIPE_UP = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.4, 0),
	NumberSequenceKeypoint.new(0.6, 1),
	NumberSequenceKeypoint.new(1, 1),
})

-- Old page fades under the cover, the page swaps, then the new page slides in while the
-- cover wipes away from the leading edge, so the top (or bottom) rows land first.
function Window:_transition(dir, headerToo)
	self._switch = (self._switch or 0) + 1
	local id = self._switch
	local cover, grad, header = self.Cover, self.CoverGradient, self.HeaderLabel
	local headerY = 20

	grad.Transparency = dir > 0 and WIPE_DOWN or WIPE_UP
	grad.Offset = Vector2.new(0, dir > 0 and -0.62 or 0.62)
	local out = tween(cover, { BackgroundTransparency = 0 }, 0.09, Enum.EasingStyle.Quad)
	if headerToo then
		tween(header, { TextTransparency = 1, Position = UDim2.fromOffset(28, headerY - 5 * dir) }, 0.09, Enum.EasingStyle.Quad)
	end

	onDone(out, function()
		if self._switch ~= id then
			return
		end
		self:_showActive()
		local active = self.Active
		local page = (active.LockPanel and active.LockPanel.Visible and active.LockPanel)
			or (active.Skeleton and active.Skeleton.Visible and active.Skeleton)
			or active.Page
		page.Position = UDim2.fromOffset(0, 18 * dir)
		tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.44)
		onDone(tween(grad, { Offset = Vector2.new(0, dir > 0 and 0.62 or -0.62) }, 0.4, Enum.EasingStyle.Quart), function()
			if self._switch == id then
				cover.BackgroundTransparency = 1
			end
		end)
		if headerToo then
			header.Position = UDim2.fromOffset(28, headerY + 7 * dir)
			tween(header, { TextTransparency = 0, Position = UDim2.fromOffset(28, headerY) }, 0.36)
		end
	end)
end

--------------------------------------------------------------------------------
-- Tabs & sections
--------------------------------------------------------------------------------

-- A large heading block for the top of a tab, e.g. a welcome page.
-- {name} becomes the player's display name and {tier} the current tier; both stay current.
function Tab:Hero(cfg)
	cfg = cfg or {}
	local w = self.Window
	self.Empty.Visible = false
	local frame = create("Frame", {
		Name = "Hero",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self:_next(),
		Parent = self.Page,
	}, { pad(2, 8, 4, 12), list(Enum.FillDirection.Vertical, 6) })
	if cfg.Icon then
		local ic = glyph(cfg.Icon, 30, C("Accent"))
		ic.Frame.LayoutOrder = 1
		ic.Frame.Parent = frame
		w:_paint(function(t)
			ic:SetColor(C("Accent"), t)
		end)
		create("Frame", { Size = UDim2.fromOffset(1, 4), BackgroundTransparency = 1, LayoutOrder = 2, Parent = frame })
	end
	local title = label({
		Name = "Title",
		FontFace = Fonts.SemiBold,
		TextSize = 26,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
		Parent = frame,
	})
	w:_theme(title, { TextColor3 = "Text" })
	local desc = label({
		Name = "Desc",
		TextSize = 15,
		RichText = true,
		TextWrapped = true,
		LineHeight = 1.15,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 4,
		Parent = frame,
	})
	w:_theme(desc, { TextColor3 = "SubText" })

	local texts = { Title = cfg.Title or "", Desc = cfg.Desc }
	local function fill(text)
		local player = Players.LocalPlayer
		local profile = type(w.Config.Profile) == "table" and w.Config.Profile or {}
		text = string.gsub(text, "{name}", function()
			return profile.DisplayName or (player and player.DisplayName) or ""
		end)
		text = string.gsub(text, "{tier}", function()
			return w.Tier or "Free"
		end)
		return text
	end
	local function render()
		title.Text = fill(texts.Title)
		desc.Visible = texts.Desc ~= nil and texts.Desc ~= ""
		desc.Text = fill(texts.Desc or "")
	end
	render()
	table.insert(w._tierListeners, render)

	local hero = { Frame = frame }
	function hero:SetTitle(text)
		texts.Title = text
		render()
	end
	function hero:SetDesc(text)
		texts.Desc = text
		render()
	end
	return hero
end

function Tab:_next()
	self._order += 1
	return self._order
end

function Tab:Section(title)
	if type(title) == "table" then
		title = title.Title
	end
	local w = self.Window
	local first = self._sections == 0
	self._sections += 1

	local header
	if title and title ~= "" then
		header = create("Frame", {
			Name = "Header_" .. title,
			Size = UDim2.new(1, 0, 0, first and 24 or 44),
			BackgroundTransparency = 1,
			LayoutOrder = self:_next(),
			Parent = self.Page,
		})
		local l = label({
			Text = title,
			FontFace = Fonts.SemiBold,
			TextSize = 15,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 2, 1, -2),
			Size = UDim2.new(1, -4, 0, 18),
			Parent = header,
		})
		w:_theme(l, { TextColor3 = "Text" })
	elseif not first then
		header = create("Frame", {
			Name = "Gap",
			Size = UDim2.new(1, 0, 0, 10),
			BackgroundTransparency = 1,
			LayoutOrder = self:_next(),
			Parent = self.Page,
		})
	end

	local group = create("Frame", {
		Name = "Group",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		LayoutOrder = self:_next(),
		Visible = false,
		Parent = self.Page,
	}, { corner(7), list(Enum.FillDirection.Vertical, 0) })
	w:_theme(group, { BackgroundColor3 = "Surface" })
	local gs = stroke(C("Stroke"), 1, 0, "Inner")
	gs.Parent = group
	w:_theme(gs, { Color = "Stroke" })

	local section = setmetatable({
		Window = w,
		Tab = self,
		Frame = group,
		Header = header,
		Count = 0,
		Rows = {},
	}, Section)
	self._current = section
	return section
end

function Tab:_group()
	if not self._current then
		self:Section(nil)
	end
	return self._current
end

function Tab:Space(px)
	create("Frame", {
		Name = "Space",
		Size = UDim2.new(1, 0, 0, px or 12),
		BackgroundTransparency = 1,
		LayoutOrder = self:_next(),
		Parent = self.Page,
	})
	self._current = nil
end

function Tab:Select()
	self.Window:SelectTab(self)
end

function Section:_group()
	return self
end

function Section:SetVisible(v)
	if self.Header then
		self.Header.Visible = v
	end
	self.Frame.Visible = v and self:_anyVisible()
end

function Section:_anyVisible()
	for _, r in self.Rows do
		if r.Row.Parent and r.Row.Visible then
			return true
		end
	end
	return false
end

function Section:_reflow()
	local first = true
	for _, r in self.Rows do
		if r.Row.Parent and r.Row.Visible then
			r.Divider.Visible = not first
			first = false
		end
	end
	self.Frame.Visible = not first
	self.Tab.Empty.Visible = false
end

-- Builds a settings row: [icon] title/description ........ [control]
function Section:_row(cfg, opts)
	opts = opts or {}
	local w = self.Window
	self.Count += 1

	local row = create("Frame", {
		Name = "Row_" .. tostring(cfg.Title or self.Count),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self.Count,
		Parent = self.Frame,
	})
	local divider = create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -32, 0, 1),
		Position = UDim2.fromOffset(16, 0),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = row,
	})
	w:_theme(divider, { BackgroundColor3 = "Stroke" })
	local hover = create("Frame", {
		Name = "Hover",
		Position = UDim2.fromOffset(4, 3),
		Size = UDim2.new(1, -8, 1, -6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = row,
	}, { corner(5) })
	w:_theme(hover, { BackgroundColor3 = "SurfaceHover" })

	local stack = create("Frame", {
		Name = "Stack",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		-- Above the row's click area (5) so key-bind chips get their own clicks; the
		-- rest is non-interactive, so clicks still fall through to the row. Below locks (8).
		ZIndex = 6,
		Parent = row,
	}, { list(Enum.FillDirection.Vertical, 0) })

	local main = create("Frame", {
		Name = "Main",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = stack,
	}, {
		pad(16, 16, 12, opts.BottomPad or 12),
		list(Enum.FillDirection.Horizontal, 12, Enum.VerticalAlignment.Center),
	})

	local r = { Row = row, Divider = divider, Hover = hover, Stack = stack, Main = main }

	if cfg.Icon then
		local ic = glyph(cfg.Icon, 18, C("SubText"))
		ic.Frame.LayoutOrder = 1
		ic.Frame.Parent = main
		w:_paint(function(t)
			ic:SetColor(C("SubText"), t)
		end)
		r.Icon = ic
	end

	local textFrame = create("Frame", {
		Name = "Text",
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = main,
	}, { list(Enum.FillDirection.Vertical, 3), create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })

	local descText = cfg.Desc or cfg.Description or cfg.Content
	r.Title = label({
		Name = "Title",
		Text = cfg.Title or "",
		FontFace = Fonts.Medium,
		TextSize = 15,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Visible = cfg.Title ~= nil and cfg.Title ~= "",
		Parent = textFrame,
	})
	w:_theme(r.Title, { TextColor3 = "Text" })
	r.Desc = label({
		Name = "Desc",
		Text = descText or "",
		TextSize = 13,
		RichText = true,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Visible = descText ~= nil and descText ~= "",
		Parent = textFrame,
	})
	w:_theme(r.Desc, { TextColor3 = "SubText" })

	if opts.Interactive then
		local hit = create("TextButton", {
			Name = "Hit",
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = row,
		})
		r.Hit = hit
		local function setPressed(p)
			r.Pressed = p
			if p then
				tween(hover, { BackgroundColor3 = C("SurfacePress"), BackgroundTransparency = 0 }, 0.08)
			else
				tween(hover, { BackgroundColor3 = C("SurfaceHover"), BackgroundTransparency = r.Hovered and 0 or 1 }, 0.18)
			end
			if r.OnPress then
				r.OnPress(p)
			end
		end
		hit.MouseEnter:Connect(function()
			r.Hovered = true
			tween(hover, { BackgroundTransparency = 0 }, 0.14)
			if r.OnHover then
				r.OnHover(true)
			end
		end)
		hit.MouseLeave:Connect(function()
			r.Hovered = false
			if r.Pressed then
				setPressed(false)
			end
			tween(hover, { BackgroundTransparency = 1 }, 0.2)
			if r.OnHover then
				r.OnHover(false)
			end
		end)
		hit.InputBegan:Connect(function(input)
			if isPress(input) then
				setPressed(true)
			end
		end)
		hit.InputEnded:Connect(function(input)
			if isPress(input) and r.Pressed then
				setPressed(false)
			end
		end)
	end

	table.insert(self.Rows, r)
	if cfg.Premium then
		w:_lockRow(r)
	end
	self:_reflow()
	return r
end

-- Common element API.
local function element(section, r, cfg)
	local el = { Row = r.Row, Type = "Element" }
	function el:SetTitle(text)
		r.Title.Text = text or ""
		r.Title.Visible = text ~= nil and text ~= ""
	end
	function el:SetDesc(text)
		r.Desc.Text = text or ""
		r.Desc.Visible = text ~= nil and text ~= ""
	end
	function el:SetVisible(v)
		r.Row.Visible = v
		section:_reflow()
	end
	function el:Destroy()
		r.Row:Destroy()
		local i = table.find(section.Rows, r)
		if i then
			table.remove(section.Rows, i)
		end
		section:_reflow()
	end
	if cfg.Flag then
		section.Window.Flags[cfg.Flag] = el
	end
	return el
end

--------------------------------------------------------------------------------
-- Elements
--------------------------------------------------------------------------------

function Elements:Paragraph(cfg)
	if type(cfg) == "string" then
		cfg = { Title = cfg }
	end
	local s = self:_group()
	local r = s:_row(cfg)
	local el = element(s, r, cfg)
	el.Type = "Paragraph"
	return el
end

-- Key binds for toggles and buttons.
-- cfg.Keybind sets a key up front; the "Bind" chip (shown on row hover) lets the player pick
-- one: click it, press a key. Escape cancels, Backspace clears. cfg.KeyMode = "Hold" makes a
-- toggle stay on only while the key is held.
local function attachKeybind(s, r, el, cfg, control, trigger)
	local w = s.Window
	local key = toKeyCode(cfg.Keybind)
	local hold = cfg.KeyMode == "Hold"
	local listening, hovered, held = false, false, false
	el.Key = key

	local chip, cs
	local function label_()
		return key and keyName(key) or "Bind"
	end
	local function paint(t)
		if not chip then
			return
		end
		t = t or 0.16
		local shown = key ~= nil or hovered or listening
		tween(chip, {
			BackgroundTransparency = shown and 0 or 1,
			TextTransparency = shown and 0 or 1,
			BackgroundColor3 = listening and C("Base") or C("Control"),
			TextColor3 = listening and C("Accent") or (key and C("SubText") or C("Muted")),
		}, t)
		tween(cs, {
			Transparency = shown and 0 or 1,
			Color = listening and C("Accent") or C("Stroke"),
		}, t)
	end
	local function stopListening()
		listening = false
		-- Cleared a frame later so the key that was just bound doesn't also trigger things.
		task.defer(function()
			if w._listening == chip then
				w._listening = nil
			end
		end)
	end

	if cfg.Bindable ~= false and w.Config.KeybindChips ~= false then
		control.LayoutOrder = 4
		chip = create("TextButton", {
			Name = "Bind",
			Text = label_(),
			AutoButtonColor = false,
			FontFace = Fonts.Mono,
			TextSize = 12,
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BorderSizePixel = 0,
			ZIndex = 3,
			LayoutOrder = 3,
			Parent = r.Main,
		}, { corner(5), pad(8, 8, 0, 0), create("UISizeConstraint", { MinSize = Vector2.new(40, 24) }) })
		cs = stroke(C("Stroke"), 1, 0, "Inner")
		cs.Parent = chip
		w:_paint(paint)
		r.Row.MouseEnter:Connect(function()
			hovered = true
			paint()
		end)
		r.Row.MouseLeave:Connect(function()
			hovered = false
			paint()
		end)
		chip.Activated:Connect(function()
			if r.Lock and r.Lock.Visible then
				return
			end
			if listening then
				stopListening()
				chip.Text = label_()
			else
				if w._listening and w._listening ~= chip then
					return
				end
				listening = true
				w._listening = chip
				chip.Text = "Press a key"
			end
			w.Sound:Play("Click")
			paint()
		end)
	end

	function el:SetKey(k, silent)
		key = toKeyCode(k)
		el.Key = key
		if chip then
			chip.Text = label_()
		end
		paint()
		if not silent then
			safeCall(cfg.KeyChanged, key)
		end
	end
	function el:GetKey()
		return key
	end

	w:_conn(UserInputService.InputBegan, function(input, processed)
		if listening then
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local kc = input.KeyCode
			if kc == w.ToggleKey then
				-- Taken by the menu itself.
				w.Sound:Play("Error")
				chip.Text = "In use"
				return
			end
			stopListening()
			if kc == Enum.KeyCode.Escape then
				chip.Text = label_()
				paint()
			elseif kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
				el:SetKey(nil)
			else
				el:SetKey(kc)
			end
			w.Sound:Play("ToggleOn")
			return
		end
		if processed or not key or input.KeyCode ~= key then
			return
		end
		if w._gated or w._listening or w.Destroyed or (r.Lock and r.Lock.Visible) then
			return
		end
		held = true
		trigger(true, hold)
		if chip and w.Visible then
			-- Brief accent flash on the chip so you can see which bind fired.
			chip.BackgroundColor3 = C("Accent")
			chip.TextColor3 = C("OnAccent")
			paint(0.4)
		end
	end)
	if hold then
		w:_conn(UserInputService.InputEnded, function(input)
			if held and key and input.KeyCode == key then
				held = false
				trigger(false, true)
			end
		end)
	end
end

-- An element's Confirm option as Confirm's settings. Confirm = true, a string (the description)
-- or a table; the title defaults to the element's title as a question.
local function confirmSettings(cfg)
	local c = cfg.Confirm
	local out = type(c) == "table" and table.clone(c) or {}
	if type(c) == "string" then
		out.Desc = c
	end
	out.Title = out.Title or (cfg.Title and (tostring(cfg.Title) .. "?")) or "Are you sure?"
	out.Callback = nil
	return out
end

function Elements:Button(cfg)
	local s = self:_group()
	local w = s.Window
	local inline = cfg.ButtonText ~= nil
	local r = s:_row(cfg, { Interactive = not inline })
	local el = element(s, r, cfg)
	el.Type = "Button"

	local function fire()
		w.Sound:Play("Click")
		if cfg.Confirm then
			w:Confirm(confirmSettings(cfg), function(ok)
				if ok then
					safeCall(cfg.Callback)
				end
			end)
			return
		end
		safeCall(cfg.Callback)
	end
	local control

	if inline then
		local style = cfg.Style or "Secondary"
		local btn = create("TextButton", {
			Name = "Action",
			Text = cfg.ButtonText,
			AutoButtonColor = false,
			FontFace = Fonts.Medium,
			TextSize = 14,
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 3,
			Parent = r.Main,
		}, { corner(5), pad(16, 16, 0, 0) })
		local bs = stroke(C("Stroke"), 1, 0, "Inner")
		bs.Parent = btn
		local hovered, pressed = false, false
		local scale = create("UIScale", { Parent = btn })
		local function paint(t)
			t = t or 0.14
			local bg, fg
			if style == "Primary" then
				bg = pressed and C("AccentPress") or (hovered and C("AccentHover") or C("Accent"))
				fg = C("OnAccent")
			elseif style == "Danger" then
				bg = pressed and C("Danger"):Lerp(BLACK, 0.12) or (hovered and C("DangerHover") or C("Danger"))
				fg = rgb(255, 248, 245)
			else
				bg = pressed and C("SurfacePress") or (hovered and C("ControlHover") or C("Control"))
				fg = C("Text")
			end
			tween(btn, { BackgroundColor3 = bg, TextColor3 = fg }, t)
			tween(bs, { Color = C("StrokeStrong"), Transparency = style == "Secondary" and 0 or 1 }, t)
		end
		w:_paint(paint)
		btn.MouseEnter:Connect(function()
			hovered = true
			paint()
		end)
		btn.MouseLeave:Connect(function()
			hovered, pressed = false, false
			paint()
			tween(scale, { Scale = 1 }, 0.2)
		end)
		btn.InputBegan:Connect(function(input)
			if isPress(input) then
				pressed = true
				paint(0.06)
				tween(scale, { Scale = 0.96 }, 0.08, Enum.EasingStyle.Quad)
			end
		end)
		btn.InputEnded:Connect(function(input)
			if isPress(input) then
				pressed = false
				paint()
				tween(scale, { Scale = 1 }, 0.25)
			end
		end)
		btn.Activated:Connect(fire)
		el.Button = btn
		control = btn
		function el:SetButtonText(text)
			btn.Text = text
		end
	else
		local chev = glyph(cfg.TrailingIcon or "chevron-right", 16, C("Muted"))
		chev.Frame.LayoutOrder = 3
		chev.Frame.Parent = r.Main
		control = chev.Frame
		w:_paint(function(t)
			chev:SetColor(C("Muted"), t)
		end)
		r.OnHover = function(h)
			chev:SetColor(h and C("SubText") or C("Muted"), 0.14)
		end
		r.Hit.Activated:Connect(fire)
	end
	attachKeybind(s, r, el, cfg, control, function()
		fire()
	end)

	-- From your own code: runs the callback without asking, like Toggle's Set.
	function el:Fire()
		w.Sound:Play("Click")
		safeCall(cfg.Callback)
	end
	return el
end

function Elements:Toggle(cfg)
	local s = self:_group()
	local w = s.Window
	local r = s:_row(cfg, { Interactive = true })
	local el = element(s, r, cfg)
	el.Type = "Toggle"

	local value = cfg.Value
	if value == nil then
		value = cfg.Default == true
	end
	if cfg.WindowShadow then
		value = w.ShadowOn
	end
	el.Value = value

	local track = create("Frame", {
		Name = "Switch",
		Size = UDim2.fromOffset(42, 22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = r.Main,
	}, { corner(FULL) })
	local ts = stroke(C("SubText"), 1, 0, "Inner")
	ts.Parent = track
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 11, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		Parent = track,
	}, { corner(FULL) })

	local hovered, pressed = false, false
	local function paint(t)
		t = t or 0.24
		local on = value
		local kw = pressed and 17 or (hovered and 14 or 12)
		local kh = (pressed or hovered) and 14 or 12
		local x = on and 31 or 11
		if pressed then
			x += on and -2.5 or 2.5
		end
		tween(knob, {
			Position = UDim2.new(0, x, 0.5, 0),
			Size = UDim2.fromOffset(kw, kh),
			BackgroundColor3 = on and C("OnAccent") or C("SubText"),
		}, t)
		tween(track, {
			BackgroundColor3 = on and (hovered and C("AccentHover") or C("Accent")) or C("Control"),
			BackgroundTransparency = on and 0 or (hovered and 0.4 or 1),
		}, t)
		tween(ts, { Color = on and C("Accent") or C("SubText"), Transparency = on and 1 or 0 }, t)
	end
	w:_paint(paint)

	r.OnHover = function(h)
		hovered = h
		paint(0.16)
	end
	r.OnPress = function(p)
		pressed = p
		paint(0.16)
	end

	function el:Set(v, silent)
		v = v and true or false
		if v == value then
			return
		end
		value = v
		el.Value = v
		paint()
		if not silent then
			if cfg.WindowShadow then
				w:SetShadow(v)
			end
			safeCall(cfg.Callback, v)
		end
	end
	function el:Get()
		return value
	end
	if cfg.WindowShadow then
		table.insert(w._shadowListeners, function(on)
			el:Set(on, true)
		end)
	end

	-- Confirm = true asks before every change the player makes; Confirm = { When = "On" } only
	-- before turning it on ("Off" only before turning it off). Set() from code never asks.
	local function asks(v)
		if not cfg.Confirm then
			return false
		end
		local when = type(cfg.Confirm) == "table" and cfg.Confirm.When or "Both"
		return when == "Both" or (when == "On" and v) or (when == "Off" and not v)
	end
	local function change(v)
		if asks(v) then
			w:Confirm(confirmSettings(cfg), function(ok)
				if ok then
					el:Set(v)
				end
			end)
		else
			el:Set(v)
		end
	end

	r.Hit.Activated:Connect(function()
		w.Sound:Play(value and "ToggleOff" or "ToggleOn")
		change(not value)
	end)

	attachKeybind(s, r, el, cfg, track, function(down, hold)
		local v
		if hold then
			v = down
		else
			v = not value
		end
		if v == value then
			return
		end
		w.Sound:Play(v and "ToggleOn" or "ToggleOff")
		if not hold and asks(v) then
			change(v)
			return
		end
		el:Set(v)
		-- With the menu hidden, a small toast confirms what the key did.
		if not hold and not w.Visible and w.Config.KeybindToasts ~= false then
			Bramble:Notify({ Title = cfg.Title or "Toggle", Content = v and "On" or "Off", Duration = 1.6 })
		end
	end)

	if value and cfg.FireOnStart then
		safeCall(cfg.Callback, value)
	end
	return el
end

function Elements:Slider(cfg)
	local s = self:_group()
	local w = s.Window
	local r = s:_row(cfg, { BottomPad = 2 })
	local el = element(s, r, cfg)
	el.Type = "Slider"

	local min, max = cfg.Min or 0, cfg.Max or 100
	if max <= min then
		max = min + 1
	end
	local step = cfg.Step or cfg.Increment or 1
	local decimals = cfg.Decimals
	if not decimals then
		local str = tostring(step)
		local dot = string.find(str, ".", 1, true)
		decimals = dot and (#str - dot) or 0
	end
	local suffix = cfg.Suffix or ""

	local function snap(v)
		v = math.clamp(v, min, max)
		if step > 0 then
			v = min + math.floor((v - min) / step + 0.5) * step
		end
		local m = 10 ^ decimals
		return math.clamp(math.floor(v * m + 0.5) / m, min, max)
	end
	local function fmt(v)
		return string.format("%." .. decimals .. "f", v) .. suffix
	end

	local value = snap(cfg.Value or cfg.Default or min)
	el.Value = value

	-- Value field (editable)
	local box = create("TextBox", {
		Name = "Value",
		Text = fmt(value),
		ClearTextOnFocus = false,
		FontFace = Fonts.Medium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.fromOffset(72, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = r.Main,
	}, { corner(5), pad(8, 8, 0, 0) })
	w:_theme(box, { TextColor3 = "Text", BackgroundColor3 = "Control" })
	box.MouseEnter:Connect(function()
		if not box:IsFocused() then
			tween(box, { BackgroundTransparency = 0.5 }, 0.12)
		end
	end)
	box.MouseLeave:Connect(function()
		if not box:IsFocused() then
			tween(box, { BackgroundTransparency = 1 }, 0.18)
		end
	end)
	box.Focused:Connect(function()
		box.Text = string.format("%." .. decimals .. "f", value)
		tween(box, { BackgroundTransparency = 0 }, 0.12)
	end)

	-- Track
	local area = create("TextButton", {
		Name = "TrackArea",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = r.Stack,
	})
	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0, 14),
		Size = UDim2.new(1, -32, 0, 4),
		BorderSizePixel = 0,
		Parent = area,
	}, { corner(FULL) })
	w:_theme(track, { BackgroundColor3 = "Control" })
	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Parent = track,
	}, { corner(FULL) })
	w:_theme(fill, { BackgroundColor3 = "Accent" })
	local thumb = create("Frame", {
		Name = "Thumb",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(20, 20),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = track,
	}, { corner(FULL) })
	w:_theme(thumb, { BackgroundColor3 = "Thumb" })
	local thumbStroke = stroke(C("StrokeStrong"), 1, 0, "Inner")
	thumbStroke.Parent = thumb
	w:_theme(thumbStroke, { Color = "StrokeStrong" })
	local inner = create("Frame", {
		Name = "Inner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = thumb,
	}, { corner(FULL) })
	w:_theme(inner, { BackgroundColor3 = "Accent" })

	local shown = (value - min) / (max - min)
	local function place(a)
		fill.Size = UDim2.fromScale(a, 1)
		thumb.Position = UDim2.fromScale(a, 0.5)
	end
	place(shown)

	local function glide()
		w:_animate(el, function(dt)
			local target = (value - min) / (max - min)
			shown += (target - shown) * (1 - math.exp(-dt * 22))
			if math.abs(target - shown) < 0.0005 then
				shown = target
				place(shown)
				return true
			end
			place(shown)
			return false
		end)
	end

	local hovered, dragging = false, nil
	local function paintThumb()
		local d = dragging and 8 or (hovered and 13 or 10)
		tween(inner, { Size = UDim2.fromOffset(d, d) }, 0.16)
	end

	function el:Set(v, silent)
		local nv = snap(tonumber(v) or value)
		if not box:IsFocused() then
			box.Text = fmt(nv)
		end
		if nv == value then
			return
		end
		value = nv
		el.Value = nv
		glide()
		if not silent then
			safeCall(cfg.Callback, nv)
		end
	end
	function el:Get()
		return value
	end
	function el:SetRange(newMin, newMax)
		min, max = newMin, math.max(newMax, newMin + 1)
		el:Set(value, true)
		glide()
	end

	local function fromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local before = value
		el:Set(min + a * (max - min))
		if value ~= before then
			w.Sound:Play("Tick", 0.85 + 0.45 * ((value - min) / (max - min)))
		end
	end

	area.MouseEnter:Connect(function()
		hovered = true
		paintThumb()
	end)
	area.MouseLeave:Connect(function()
		hovered = false
		paintThumb()
	end)
	area.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = input
			paintThumb()
			fromX(input.Position.X)
		end
	end)
	w:_conn(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) and (input.UserInputType ~= Enum.UserInputType.Touch or input == dragging) then
			fromX(input.Position.X)
		end
	end)
	w:_conn(UserInputService.InputEnded, function(input)
		if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1) then
			dragging = nil
			paintThumb()
		end
	end)

	box.FocusLost:Connect(function()
		local n = tonumber((string.gsub(box.Text, "[^%d%.%-]", "")))
		tween(box, { BackgroundTransparency = 1 }, 0.18)
		if n then
			el:Set(n)
		end
		box.Text = fmt(value)
	end)

	return el
end

function Elements:Dropdown(cfg)
	local s = self:_group()
	local w = s.Window
	local r = s:_row(cfg)
	local el = element(s, r, cfg)
	el.Type = "Dropdown"

	local options = table.clone(cfg.Values or cfg.Options or {})
	local multi = cfg.Multi == true
	local selected = {}
	local value

	local initial = cfg.Value
	if initial == nil then
		initial = cfg.Default
	end
	if multi then
		for _, v in (type(initial) == "table" and initial or {}) do
			selected[v] = true
		end
	else
		value = initial
	end

	local OPTION_H = 34
	local open = false

	local sel = create("TextButton", {
		Name = "Selector",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(cfg.Width or 184, 32),
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = r.Main,
	}, { corner(5) })
	local selStroke = stroke(C("Stroke"), 1, 0, "Inner")
	selStroke.Parent = sel
	w:_theme(selStroke, { Color = "StrokeStrong" })
	local selText = label({
		Text = "",
		FontFace = Fonts.Medium,
		TextSize = 14,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -40, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = sel,
	})
	local chev = glyph("chevron-down", 14, C("SubText"))
	chev.Frame.AnchorPoint = Vector2.new(1, 0.5)
	chev.Frame.Position = UDim2.new(1, -11, 0.5, 0)
	chev.Frame.Parent = sel

	local selHover = false
	local function paintSel(t)
		t = t or 0.14
		tween(sel, { BackgroundColor3 = (selHover or open) and C("ControlHover") or C("Control") }, t)
		chev:SetColor(C("SubText"), t)
	end
	w:_paint(paintSel)

	local drawer = create("Frame", {
		Name = "Drawer",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 2,
		Parent = r.Stack,
	})
	local scroller = create("ScrollingFrame", {
		Name = "Options",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, -10),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		Parent = drawer,
	}, { list(Enum.FillDirection.Vertical, 2) })
	w:_theme(scroller, { ScrollBarImageColor3 = "StrokeStrong" })

	local optionViews = {}

	local function isSelected(opt)
		if multi then
			return selected[opt] == true
		end
		return value == opt
	end

	local function displayText()
		if multi then
			local picked = {}
			for _, o in options do
				if selected[o] then
					table.insert(picked, tostring(o))
				end
			end
			return #picked > 0 and table.concat(picked, ", ") or nil
		end
		return value ~= nil and tostring(value) or nil
	end

	local function paintSelText(t)
		local text = displayText()
		selText.Text = text or (cfg.Placeholder or "Select…")
		tween(selText, { TextColor3 = text and C("Text") or C("Muted") }, t or 0.14)
	end
	w:_paint(paintSelText)

	local function drawerHeight()
		local n = math.min(#options, cfg.MaxVisible or 6)
		if n == 0 then
			return 0
		end
		return n * (OPTION_H + 2) - 2 + 10
	end

	-- Option rows are made the first time the list opens. Until then the drawer is closed
	-- (zero height, clipped), so nobody can see the difference.
	local built = false
	local build

	local function setOpen(o)
		open = o
		if o and not built then
			build()
		end
		paintSel()
		tween(chev.Frame, { Rotation = o and 180 or 0 }, 0.28)
		tween(drawer, { Size = UDim2.new(1, 0, 0, o and drawerHeight() or 0) }, o and 0.32 or 0.22)
		w.Sound:Play("Click", o and 1.05 or 0.95)
	end

	local function paintOptions(t)
		for _, v in optionViews do
			v.Paint(t)
		end
	end

	local function emit()
		if multi then
			local out = {}
			for _, o in options do
				if selected[o] then
					table.insert(out, o)
				end
			end
			el.Value = out
			safeCall(cfg.Callback, out)
		else
			el.Value = value
			safeCall(cfg.Callback, value)
		end
	end

	function build()
		built = true
		for _, v in optionViews do
			v.Button:Destroy()
		end
		table.clear(optionViews)
		for i, opt in options do
			local b = create("TextButton", {
				Name = "Option",
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.new(1, -4, 0, OPTION_H),
				BackgroundTransparency = 1,
				LayoutOrder = i,
				Parent = scroller,
			}, { corner(5) })
			local mark
			local check
			if multi then
				check = glyph("check", 14, C("Accent"))
				check.Frame.AnchorPoint = Vector2.new(0, 0.5)
				check.Frame.Position = UDim2.new(0, 12, 0.5, 0)
				check.Frame.Parent = b
			else
				mark = create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 6, 0.5, 0),
					Size = UDim2.fromOffset(3, 14),
					BorderSizePixel = 0,
					Parent = b,
				}, { corner(FULL) })
			end
			local t = label({
				Text = tostring(opt),
				TextSize = 14,
				Position = UDim2.fromOffset(multi and 34 or 18, 0),
				Size = UDim2.new(1, -(multi and 44 or 28), 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = b,
			})
			local hov = false
			local view = { Button = b }
			function view.Paint(dur)
				dur = dur or 0.14
				local on = isSelected(opt)
				tween(b, { BackgroundColor3 = on and C("SurfaceHover") or C("SurfaceHover"), BackgroundTransparency = (on or hov) and 0 or 1 }, dur)
				tween(t, { TextColor3 = on and C("Text") or C("SubText") }, dur)
				if mark then
					tween(mark, { BackgroundColor3 = C("Accent"), BackgroundTransparency = on and 0 or 1 }, dur)
				end
				if check then
					for _, part in check.Parts do
						tween(part[1], { [part[2]] = C("Accent"), [part[2] == "Color" and "Transparency" or "BackgroundTransparency"] = on and 0 or 1 }, dur)
					end
				end
			end
			b.MouseEnter:Connect(function()
				hov = true
				view.Paint()
			end)
			b.MouseLeave:Connect(function()
				hov = false
				view.Paint()
			end)
			b.Activated:Connect(function()
				local function apply()
					if multi then
						selected[opt] = not selected[opt] or nil
						paintOptions()
						paintSelText()
						emit()
					else
						if value == opt and cfg.AllowNone then
							value = nil
						else
							value = opt
						end
						paintOptions()
						paintSelText()
						emit()
						setOpen(false)
					end
				end
				if multi then
					w.Sound:Play(selected[opt] and "ToggleOff" or "ToggleOn")
				end
				-- Confirm asks before a pick changes anything (picking the current value again doesn't ask).
				if cfg.Confirm and (multi or value ~= opt) then
					local c = confirmSettings(cfg)
					if type(cfg.Confirm) ~= "table" or not cfg.Confirm.Title then
						c.Title = (cfg.Title and (tostring(cfg.Title) .. ": ") or "") .. tostring(opt) .. "?"
					end
					w:Confirm(c, function(ok)
						if ok then
							apply()
						end
					end)
				else
					apply()
				end
			end)
			view.Paint(0)
			table.insert(optionViews, view)
		end
		if open then
			tween(drawer, { Size = UDim2.new(1, 0, 0, drawerHeight()) }, 0.25)
		end
	end
	w:_paint(paintOptions)

	sel.MouseEnter:Connect(function()
		selHover = true
		paintSel()
	end)
	sel.MouseLeave:Connect(function()
		selHover = false
		paintSel()
	end)
	sel.Activated:Connect(function()
		setOpen(not open)
	end)

	el.Value = multi and (function()
		local out = {}
		for _, o in options do
			if selected[o] then
				table.insert(out, o)
			end
		end
		return out
	end)() or value

	function el:Set(v, silent)
		if multi then
			table.clear(selected)
			for _, o in (type(v) == "table" and v or { v }) do
				selected[o] = true
			end
		else
			value = v
		end
		paintOptions()
		paintSelText()
		if not silent then
			emit()
		else
			el.Value = multi and v or value
		end
	end
	function el:Get()
		return el.Value
	end
	function el:Refresh(newOptions, keep)
		options = table.clone(newOptions or {})
		if not keep then
			table.clear(selected)
			value = nil
		end
		if built then
			build()
		end
		paintSelText()
	end
	function el:Open()
		setOpen(true)
	end
	function el:Close()
		setOpen(false)
	end
	return el
end

function Elements:Input(cfg)
	local s = self:_group()
	local w = s.Window
	local r = s:_row(cfg)
	local el = element(s, r, cfg)
	el.Type = "Input"

	local field = create("Frame", {
		Name = "Field",
		Size = UDim2.fromOffset(cfg.Width or 196, 32),
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = r.Main,
	}, { corner(5) })
	local fs = stroke(C("Stroke"), 1, 0, "Inner")
	fs.Parent = field
	local box = create("TextBox", {
		Name = "Box",
		Text = tostring(cfg.Value or cfg.Default or ""),
		PlaceholderText = cfg.Placeholder or "",
		ClearTextOnFocus = cfg.ClearOnFocus == true,
		FontFace = Fonts.Regular,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -22, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = field,
	})
	local underline = create("Frame", {
		Name = "Focus",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(0, 0, 0, 2),
		BorderSizePixel = 0,
		Parent = field,
	}, { corner(FULL) })

	local hovered, focused = false, false
	local function paint(t)
		t = t or 0.16
		tween(field, { BackgroundColor3 = focused and C("Base") or (hovered and C("ControlHover") or C("Control")) }, t)
		tween(fs, { Color = C("StrokeStrong") }, t)
		tween(box, { TextColor3 = C("Text"), PlaceholderColor3 = C("Muted") }, t)
		underline.BackgroundColor3 = C("Accent")
	end
	w:_paint(paint)

	field.MouseEnter:Connect(function()
		hovered = true
		paint()
	end)
	field.MouseLeave:Connect(function()
		hovered = false
		paint()
	end)

	el.Value = box.Text

	if cfg.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local clean = string.gsub(box.Text, "[^%d%.%-]", "")
			if clean ~= box.Text then
				box.Text = clean
			end
		end)
	end

	box.Focused:Connect(function()
		focused = true
		paint()
		tween(underline, { Size = UDim2.new(1, -10, 0, 2) }, 0.3)
	end)
	box.FocusLost:Connect(function(enter)
		focused = false
		paint()
		tween(underline, { Size = UDim2.new(0, 0, 0, 2) }, 0.2)
		local v = cfg.Numeric and tonumber(box.Text) or box.Text
		el.Value = v
		if not cfg.Live then
			safeCall(cfg.Callback, v, enter)
		end
	end)
	if cfg.Live then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local v = cfg.Numeric and tonumber(box.Text) or box.Text
			el.Value = v
			safeCall(cfg.Callback, v, false)
		end)
	end

	function el:Set(v, silent)
		box.Text = tostring(v or "")
		el.Value = v
		if not silent and not cfg.Live then
			safeCall(cfg.Callback, v, false)
		end
	end
	function el:Get()
		return el.Value
	end
	el.TextBox = box
	return el
end

function Elements:Keybind(cfg)
	local s = self:_group()
	local w = s.Window
	local r = s:_row(cfg)
	local el = element(s, r, cfg)
	el.Type = "Keybind"

	local key = toKeyCode(cfg.Value or cfg.Default)
	if cfg.MenuKey then
		key = w.ToggleKey ~= Enum.KeyCode.Unknown and w.ToggleKey or nil
	end
	local listening = false
	local holding = false
	el.Value = key

	local chip = create("TextButton", {
		Name = "Key",
		Text = keyName(key),
		AutoButtonColor = false,
		FontFace = Fonts.Mono,
		TextSize = 13,
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = r.Main,
	}, { corner(5), pad(12, 12, 0, 0), create("UISizeConstraint", { MinSize = Vector2.new(64, 30) }) })
	local cs = stroke(C("Stroke"), 1, 0, "Inner")
	cs.Parent = chip

	local hovered = false
	local function paint(t)
		t = t or 0.14
		tween(chip, {
			BackgroundColor3 = listening and C("Base") or (hovered and C("ControlHover") or C("Control")),
			TextColor3 = listening and C("Accent") or C("Text"),
		}, t)
		tween(cs, { Color = listening and C("Accent") or C("StrokeStrong") }, t)
	end
	w:_paint(paint)

	chip.MouseEnter:Connect(function()
		hovered = true
		paint()
	end)
	chip.MouseLeave:Connect(function()
		hovered = false
		paint()
	end)
	chip.Activated:Connect(function()
		if w._listening and w._listening ~= chip then
			return
		end
		listening = true
		w._listening = chip
		chip.Text = "Press a key"
		w.Sound:Play("Click")
		paint()
	end)

	function el:Set(k, silent)
		key = toKeyCode(k)
		if key == Enum.KeyCode.Unknown then
			key = nil
		end
		el.Value = key
		chip.Text = keyName(key)
		if not silent then
			if cfg.MenuKey then
				w:SetToggleKey(key)
			end
			safeCall(cfg.Changed or cfg.ChangedCallback, key)
		end
	end
	if cfg.MenuKey then
		table.insert(w._toggleKeyListeners, function(k)
			el:Set(k, true)
		end)
	end
	function el:Get()
		return key
	end

	w:_conn(UserInputService.InputBegan, function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				task.defer(function()
					if w._listening == chip then
						w._listening = nil
					end
				end)
				if input.KeyCode == Enum.KeyCode.Escape then
					chip.Text = keyName(key)
				elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
					el:Set(nil)
				else
					el:Set(input.KeyCode)
				end
				w.Sound:Play("ToggleOn")
				paint()
			end
			return
		end
		if processed or not key or input.KeyCode ~= key or w._listening or w._gated or cfg.MenuKey then
			return
		end
		if cfg.Mode == "Hold" then
			holding = true
			safeCall(cfg.Callback, true)
		else
			safeCall(cfg.Callback, key)
		end
	end)
	w:_conn(UserInputService.InputEnded, function(input)
		if holding and key and input.KeyCode == key then
			holding = false
			safeCall(cfg.Callback, false)
		end
	end)

	return el
end

for name, fn in Elements do
	Tab[name] = fn
	Section[name] = fn
end

--------------------------------------------------------------------------------
-- Addons
-- An addon is a ModuleScript returning { Name, Init = function(window, options, Bramble) }.
-- It can add tabs, register new element types, icons and themes. See docs/ADDONS.md.
--------------------------------------------------------------------------------

-- Public names for the window helpers addons need.
Window.Paint = Window._paint -- window:Paint(function(t) ... end): runs now and on every theme/accent change
Window.Bind = Window._theme -- window:Bind(instance, { BackgroundColor3 = "Surface" })
Window.Connect = Window._conn -- window:Connect(signal, fn): disconnected when the window is destroyed
Window.Animate = Window._animate -- window:Animate(key, function(dt) return done end)

-- Building blocks, so addon elements look and behave like the built-in ones.
Bramble.Kit = {
	create = create,
	corner = corner,
	stroke = stroke,
	pad = pad,
	list = list,
	label = label,
	tween = tween,
	onDone = onDone,
	glyph = glyph,
	color = C,
	fonts = Fonts,
	safeCall = safeCall,
	isPress = isPress,
	isMove = isMove,
	keyName = keyName,
	-- kit.row(section, cfg, { Interactive = bool }) -> { Row, Main, Stack, Title, Desc, Hit?, OnHover?, OnPress? }
	row = function(section, cfg, opts)
		return section:_row(cfg or {}, opts)
	end,
	-- kit.element(section, row, cfg) -> element with SetTitle / SetDesc / SetVisible / Destroy and Flag support
	element = element,
	-- kit.keybind(section, row, el, cfg, control, trigger): adds a Bind chip before `control` and calls
	-- trigger(down, isHold) when the key is pressed. Honours cfg.Keybind / KeyMode / Bindable / KeyChanged.
	keybind = attachKeybind,
}

Bramble.Addons = {}
Bramble.Hooks = Hooks
Bramble.Elements = Elements
-- The classes themselves, for addons that add methods (e.g. function Bramble.Window:MyThing()).
Bramble.Window = Window
Bramble.Tab = Tab
Bramble.Section = Section
Bramble.SoundClass = Sound
Bramble.SoundKinds = SoundKinds
Bramble.DefaultSound = DEFAULT_SOUND

local RESERVED = { Section = true, Space = true, Select = true, _group = true, _next = true, _row = true, _reflow = true }

-- Register a new element type: every Tab and Section gains a method with this name.
function Bramble:Element(name, build)
	assert(type(name) == "string" and type(build) == "function", "Bramble:Element(name, build) expects a string and a function")
	assert(not RESERVED[name], "'" .. name .. "' is reserved")
	local method = function(container, cfg)
		cfg = cfg or {}
		local section = container:_group()
		local el = build(section, cfg, Bramble.Kit)
		if type(el) == "table" and cfg.Flag and not section.Window.Flags[cfg.Flag] then
			section.Window.Flags[cfg.Flag] = el
		end
		return el
	end
	Elements[name] = method
	Tab[name] = method
	Section[name] = method
	return method
end

-- Register an icon drawn on the 24-unit grid (see Glyphs above for the primitive format).
function Bramble:Icon(name, primitives)
	Glyphs[name] = primitives
end

-- Register a theme. Missing tokens are taken from `tokens.Inherit` (default "Dark").
function Bramble:Theme(name, tokens)
	local theme = table.clone(Themes[tokens.Inherit or "Dark"] or Themes.Dark)
	for k, v in tokens do
		if k ~= "Inherit" then
			theme[k] = v
		end
	end
	Themes[name] = theme
	return theme
end

-- Load an addon into this window. `addon` is a table or a ModuleScript that returns one.
function Window:Use(addon, options)
	if typeof(addon) == "Instance" then
		addon = require(addon)
	end
	if type(addon) ~= "table" or type(addon.Init) ~= "function" then
		warn("[Bramble] Window:Use expects a table with an Init function")
		return nil
	end
	local name = addon.Name or ("Addon" .. tostring(#Bramble.Addons + 1))
	self.Addons = self.Addons or {}
	if self.Addons[name] ~= nil then
		return self.Addons[name]
	end
	if not Bramble.Addons[name] then
		Bramble.Addons[name] = addon
		table.insert(Bramble.Addons, addon)
	end
	local ok, result = xpcall(addon.Init, debug.traceback, self, options or {}, Bramble)
	if not ok then
		warn("[Bramble] addon '" .. name .. "' failed to load: " .. tostring(result))
		return nil
	end
	self.Addons[name] = result == nil and true or result
	return result
end

--------------------------------------------------------------------------------
-- Dialog
--------------------------------------------------------------------------------

local FADE_PROPS = {
	Frame = { "BackgroundTransparency" },
	TextLabel = { "BackgroundTransparency", "TextTransparency" },
	TextButton = { "BackgroundTransparency", "TextTransparency" },
	TextBox = { "BackgroundTransparency", "TextTransparency" },
	UIStroke = { "Transparency" },
}

local function captureFade(root)
	local list_ = {}
	local function add(inst)
		local props = FADE_PROPS[inst.ClassName]
		if props then
			for _, p in props do
				table.insert(list_, { inst, p, inst[p] })
			end
		end
	end
	add(root)
	for _, d in root:GetDescendants() do
		add(d)
	end
	return list_
end

local function applyFade(captured, visible, t)
	for _, entry in captured do
		local inst, prop, base = entry[1], entry[2], entry[3]
		local target = visible and base or 1
		if t then
			tween(inst, { [prop] = target }, t, Enum.EasingStyle.Quad)
		else
			inst[prop] = target
		end
	end
end

function Window:Dialog(cfg)
	cfg = cfg or {}
	local layer = self.DialogLayer
	self._dialogs += 1
	layer.Visible = true
	tween(layer, { BackgroundTransparency = 0.45 }, 0.2, Enum.EasingStyle.Quad)

	local card = create("Frame", {
		Name = "Dialog",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(cfg.Width or 400, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C("Content"),
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = layer,
	}, { corner(9), list(Enum.FillDirection.Vertical, 0, nil, Enum.HorizontalAlignment.Center) })
	stroke(C("StrokeStrong"), 1, 0, "Inner").Parent = card
	local scale = create("UIScale", { Scale = 1.04, Parent = card })

	local bodyFrame = create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = card,
	}, { pad(24, 24, 22, 22), list(Enum.FillDirection.Vertical, 10) })
	label({
		Text = cfg.Title or "",
		FontFace = Fonts.SemiBold,
		TextSize = 19,
		TextColor3 = C("Text"),
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = bodyFrame,
	})
	if cfg.Content then
		label({
			Text = cfg.Content,
			TextSize = 14,
			RichText = true,
			TextColor3 = C("SubText"),
			TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Parent = bodyFrame,
		})
	end

	local footer = create("Frame", {
		Name = "Footer",
		Size = UDim2.new(1, -2, 0, 66),
		BackgroundColor3 = C("Base"),
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = card,
	}, { corner(9) })
	-- Square off the footer's top corners.
	create("Frame", { Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = C("Base"), BorderSizePixel = 0, Parent = footer })
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C("Stroke"),
		BorderSizePixel = 0,
		Parent = footer,
	})
	local row = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = footer,
	}, { pad(20, 20, 0, 0), list(Enum.FillDirection.Horizontal, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right) })

	create("Frame", { Name = "Edge", Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1, LayoutOrder = 3, Parent = card })

	local captured
	local closed = false
	local function close()
		if closed then
			return
		end
		closed = true
		self._dialogs -= 1
		applyFade(captured, false, 0.14)
		onDone(tween(scale, { Scale = 0.98 }, 0.16, Enum.EasingStyle.Quad), function()
			card:Destroy()
		end)
		if self._dialogs <= 0 then
			self._dialogs = 0
			onDone(tween(layer, { BackgroundTransparency = 1 }, 0.18, Enum.EasingStyle.Quad), function()
				if self._dialogs == 0 then
					layer.Visible = false
				end
			end)
		end
	end

	local buttons = cfg.Buttons or { { Title = "OK", Style = "Primary" } }
	for i, b in buttons do
		local style = b.Style or "Secondary"
		local btn = create("TextButton", {
			Text = b.Title or "OK",
			AutoButtonColor = false,
			FontFace = Fonts.Medium,
			TextSize = 14,
			Size = UDim2.fromOffset(0, 34),
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = row,
		}, { corner(5), create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })
		local base, hoverC, fg
		if style == "Primary" then
			base, hoverC, fg = C("Accent"), C("AccentHover"), C("OnAccent")
		elseif style == "Danger" then
			base, hoverC, fg = C("Danger"), C("DangerHover"), rgb(255, 248, 245)
		else
			base, hoverC, fg = C("Control"), C("ControlHover"), C("Text")
		end
		btn.BackgroundColor3 = base
		btn.TextColor3 = fg
		if style == "Secondary" then
			stroke(C("StrokeStrong"), 1, 0, "Inner").Parent = btn
		end
		btn.MouseEnter:Connect(function()
			tween(btn, { BackgroundColor3 = hoverC }, 0.12)
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, { BackgroundColor3 = base }, 0.16)
		end)
		btn.Activated:Connect(function()
			self.Sound:Play("Click")
			close()
			safeCall(b.Callback)
		end)
	end

	captured = captureFade(card)
	applyFade(captured, false)
	applyFade(captured, true, 0.18)
	tween(scale, { Scale = 1 }, 0.32)

	return { Close = close, Frame = card }
end

-- A yes/no question before something happens, with Go back and Continue.
--   Window:Confirm({ Title = "Reset settings?", Desc = "This can't be undone.", Callback = function(ok) end })
--   if Window:Confirm({ Title = "Teleport?" }) then ... end   -- with no Callback it waits for the answer
-- Keys: Title, Desc (or Content), Continue / Back (button text), Danger (red Continue button),
-- Callback(ok), OnContinue(), OnBack(), Width.
function Window:Confirm(cfg, callback)
	if type(cfg) == "string" then
		cfg = { Title = cfg }
	end
	cfg = cfg or {}
	callback = callback or cfg.Callback
	if self.Destroyed then
		safeCall(cfg.OnBack)
		safeCall(callback, false)
		return false
	end
	-- A question nobody can see would never be answered, so a hidden window opens first.
	if not self.Visible and not self.Destroyed then
		self:SetVisible(true)
	end

	local answered, waiting = false, nil
	local function answer(ok)
		if answered then
			return
		end
		answered = true
		if ok then
			safeCall(cfg.OnContinue)
		else
			safeCall(cfg.OnBack)
		end
		safeCall(callback, ok)
		if waiting then
			task.spawn(waiting, ok)
		end
	end

	local dialog = self:Dialog({
		Title = cfg.Title or "Are you sure?",
		Content = cfg.Desc or cfg.Content or cfg.Description,
		Width = cfg.Width,
		Buttons = {
			{
				Title = cfg.Back or cfg.BackText or "Go back",
				Callback = function()
					answer(false)
				end,
			},
			{
				Title = cfg.Continue or cfg.ContinueText or "Continue",
				Style = cfg.Danger and "Danger" or "Primary",
				Callback = function()
					answer(true)
				end,
			},
		},
	})
	-- If the window goes away first, the answer is "go back".
	dialog.Frame.Destroying:Connect(function()
		answer(false)
	end)

	if not callback and coroutine.isyieldable() then
		waiting = coroutine.running()
		return coroutine.yield()
	end
	return dialog
end

--------------------------------------------------------------------------------
-- Key system & tiers
-- KeySystem = { Validate = function(key) return ok, tierOrMessage end, ... }
-- Mark any tab or element with Premium = true to lock it for the Free tier.
--------------------------------------------------------------------------------

local function actionButton(parent, text, style, order)
	local btn = create("TextButton", {
		Text = text,
		AutoButtonColor = false,
		FontFace = Fonts.Medium,
		TextSize = 14,
		Size = UDim2.fromOffset(0, 36),
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = parent,
	}, { corner(6), create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })
	local st = stroke(C("StrokeStrong"), 1, 0, "Inner")
	st.Parent = btn
	local scale = create("UIScale", { Parent = btn })
	local hovered, pressed = false, false
	local function paint(t)
		t = t or 0.14
		local bg, fg
		if style == "Primary" then
			bg = pressed and C("AccentPress") or (hovered and C("AccentHover") or C("Accent"))
			fg = C("OnAccent")
		else
			bg = pressed and C("SurfacePress") or (hovered and C("ControlHover") or C("Control"))
			fg = C("Text")
		end
		tween(btn, { BackgroundColor3 = bg, TextColor3 = fg }, t)
		tween(st, { Color = C("StrokeStrong"), Transparency = style == "Primary" and 1 or 0 }, t)
	end
	paint(0)
	btn.MouseEnter:Connect(function()
		hovered = true
		paint()
	end)
	btn.MouseLeave:Connect(function()
		hovered, pressed = false, false
		paint()
		tween(scale, { Scale = 1 }, 0.2)
	end)
	btn.InputBegan:Connect(function(input)
		if isPress(input) then
			pressed = true
			paint(0.06)
			tween(scale, { Scale = 0.97 }, 0.08, Enum.EasingStyle.Quad)
		end
	end)
	btn.InputEnded:Connect(function(input)
		if isPress(input) then
			pressed = false
			paint()
			tween(scale, { Scale = 1 }, 0.25)
		end
	end)
	return btn
end

function Window:SetTier(tier)
	local changed = self.Tier ~= (tier or "Free")
	self.Tier = tier or "Free"
	self.IsPremium = self.Tier ~= "Free"
	self:_paintTier(0.35)
	for _, fn in self._tierListeners do
		fn(self.Tier)
	end
	if changed and self.TierScale then
		self.TierScale.Scale = 0.82
		tween(self.TierScale, { Scale = 1 }, 0.5)
		self.TierChip.TextTransparency = 1
		tween(self.TierChip, { TextTransparency = 0 }, 0.3, Enum.EasingStyle.Quad)
	end
	self:_refreshLocks()
	safeCall(self.Config.OnTierChanged, self.Tier)
end

function Window:GetTier()
	return self.Tier
end

function Window:_paintTier(t)
	local chip = self.TierChip
	if not chip then
		return
	end
	chip.Text = self.Tier or ""
	tween(chip, {
		BackgroundColor3 = self.IsPremium and C("Accent") or C("Control"),
		TextColor3 = self.IsPremium and C("OnAccent") or C("SubText"),
	}, t or 0)
end

function Window:_refreshLocks()
	local animate = self.Visible
	for _, r in self._locks do
		local cover = r.Lock
		if cover and cover.Parent then
			local show = not self.IsPremium
			if not show and cover.Visible and animate then
				-- Fade the lock away, then restore its look for next time.
				local captured = captureFade(cover)
				applyFade(captured, false, 0.3)
				task.delay(0.32, function()
					if self.IsPremium and cover.Parent then
						cover.Visible = false
						applyFade(captured, true)
					end
				end)
			else
				cover.Visible = show
			end
		end
	end
	for _, tab in self.Tabs do
		local lock = tab.NavLock
		if lock then
			if self.IsPremium and lock.Frame.Visible and animate then
				local sc = create("UIScale", { Parent = lock.Frame })
				onDone(tween(sc, { Scale = 0 }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), function()
					lock.Frame.Visible = false
					sc:Destroy()
				end)
			else
				lock.Frame.Visible = not self.IsPremium
			end
		end
	end
	local active = self.Active
	if animate and active and active.LockPanel and active.LockPanel.Visible == self.IsPremium then
		self:_transition(1, false)
	else
		self:_showActive()
	end
end

function Window:_lockRow(r)
	local cover = create("TextButton", {
		Name = "Locked",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 8,
		Visible = not self.IsPremium,
		Parent = r.Row,
	}, { corner(6) })
	self:_theme(cover, { BackgroundColor3 = "Surface" })
	-- Dim on the left, solid on the right so the locked control doesn't show through the chip.
	-- (A gradient on the cover itself: a full-height child here would feed back into the
	-- row's AutomaticSize and make it grow.)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(0.45, 0.3),
			NumberSequenceKeypoint.new(0.72, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Parent = cover,
	})
	local chip = create("Frame", {
		Name = "Chip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -15, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		Parent = cover,
	}, { corner(FULL), pad(9, 11, 0, 0), list(Enum.FillDirection.Horizontal, 6, Enum.VerticalAlignment.Center) })
	self:_theme(chip, { BackgroundColor3 = "Control" })
	local cs = stroke(C("StrokeStrong"), 1, 0, "Inner")
	cs.Parent = chip
	self:_theme(cs, { Color = "StrokeStrong" })
	local lock = glyph("lock", 12, C("SubText"))
	lock.Frame.LayoutOrder = 1
	lock.Frame.Parent = chip
	self:_paint(function(t)
		lock:SetColor(C("SubText"), t)
	end)
	local l = label({
		Text = "Premium",
		FontFace = Fonts.SemiBold,
		TextSize = 12,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 16),
		LayoutOrder = 2,
		Parent = chip,
	})
	self:_theme(l, { TextColor3 = "Text" })
	cover.Activated:Connect(function()
		self.Sound:Play("Error")
		if self.Config.KeySystem then
			self:PromptKey()
		else
			Bramble:Notify({ Title = "Premium feature", Content = "This needs a Premium key.", Type = "Warning" })
		end
	end)
	r.Lock = cover
	table.insert(self._locks, r)
end

function Window:_lockPanel(tab, cfg)
	local panel = create("Frame", {
		Name = "Locked_" .. tab.Title,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.Pages,
	})
	local col = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(320, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = panel,
	}, { list(Enum.FillDirection.Vertical, 8, nil, Enum.HorizontalAlignment.Center) })
	local lock = glyph("lock", 30, C("Muted"))
	lock.Frame.LayoutOrder = 1
	lock.Frame.Parent = col
	self:_paint(function(t)
		lock:SetColor(C("Muted"), t)
	end)
	local title = label({
		Text = "Premium tab",
		FontFace = Fonts.SemiBold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 24),
		LayoutOrder = 2,
		Parent = col,
	})
	self:_theme(title, { TextColor3 = "Text" })
	local desc = label({
		Text = cfg.LockedText or ("Enter a Premium key to use " .. tab.Title .. "."),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
		Parent = col,
	})
	self:_theme(desc, { TextColor3 = "SubText" })
	if self.Config.KeySystem then
		create("Frame", { Size = UDim2.fromOffset(1, 6), BackgroundTransparency = 1, LayoutOrder = 4, Parent = col })
		local holder = create("Frame", {
			Size = UDim2.fromOffset(150, 36),
			BackgroundTransparency = 1,
			LayoutOrder = 5,
			Parent = col,
		}, { list(Enum.FillDirection.Horizontal, 0) })
		local b = actionButton(holder, "Enter key", "Primary", 1)
		self:_paint(function()
			b.BackgroundColor3 = C("Accent")
			b.TextColor3 = C("OnAccent")
		end)
		b.Activated:Connect(function()
			self.Sound:Play("Click")
			self:PromptKey()
		end)
	end
	return panel
end

function Window:PromptKey()
	if self._keyOpen or not self.Config.KeySystem or self.Destroyed then
		return
	end
	self:_keyScreen(true, function() end)
end

function Window:_keyScreen(reprompt, done)
	local ks = type(self.Config.KeySystem) == "table" and self.Config.KeySystem or {}
	-- FreeButton = false hides "Continue free": a key is required to get in, e.g. when your
	-- key service hands out both free and premium keys. (AllowFree is the older name.)
	local showFree = ks.FreeButton
	if showFree == nil then
		showFree = ks.AllowFree ~= false
	end
	self._keyOpen = true
	self._gated = not reprompt

	local layer = create("Frame", {
		Name = "KeySystem",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C("Overlay"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 90,
		Parent = self.Gui,
	})
	tween(layer, { BackgroundTransparency = 0.4 }, 0.25, Enum.EasingStyle.Quad)

	local holder = create("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(ks.Width or 420, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 91,
		Parent = layer,
	})
	-- Enter: rises a little and settles while the overlay dims.
	holder.Position = UDim2.new(0.5, 0, 0.5, 16)
	tween(holder, { Position = UDim2.fromScale(0.5, 0.5) }, 0.55)
	local scale = create("UIScale", { Scale = self.BaseScale * 0.97, Parent = holder })
	tween(scale, { Scale = self.BaseScale }, 0.55)
	local shadows = shadow(holder, 10)
	for i, l in shadows do
		tween(l, { BackgroundTransparency = self:_shadowTarget(i) }, 0.35)
	end

	local card = create("Frame", {
		Name = "Card",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C("Content"),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = holder,
	}, { corner(10), pad(28, 28, 26, 24), list(Enum.FillDirection.Vertical, 12) })
	local cardStroke = stroke(C("StrokeStrong"), 1, 0, "Inner")
	cardStroke.Parent = card

	local head = create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = card,
	}, { list(Enum.FillDirection.Horizontal, 10, Enum.VerticalAlignment.Center) })
	local mark = glyph(self.Config.Icon or "bramble", 20, C("Accent"))
	mark.Frame.LayoutOrder = 1
	mark.Frame.Parent = head
	label({
		Text = ks.Title or "Enter your key",
		FontFace = Fonts.SemiBold,
		TextSize = 20,
		TextColor3 = C("Text"),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 26),
		LayoutOrder = 2,
		Parent = head,
	})
	label({
		Text = ks.Note
			or (showFree and "Paste your key to unlock Premium, or carry on with the free features.")
			or "Paste your key to continue.",
		TextSize = 14,
		RichText = true,
		TextWrapped = true,
		TextColor3 = C("SubText"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = card,
	})

	local field = create("Frame", {
		Name = "Field",
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C("Control"),
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = card,
	}, { corner(6) })
	local fieldStroke = stroke(C("StrokeStrong"), 1, 0, "Inner")
	fieldStroke.Parent = field
	local box = create("TextBox", {
		Name = "Key",
		Text = ks.Key or "",
		PlaceholderText = ks.Placeholder or "Paste your key",
		PlaceholderColor3 = C("Muted"),
		TextColor3 = C("Text"),
		FontFace = Fonts.Mono,
		TextSize = 14,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		ClipsDescendants = true,
		Parent = field,
	})
	local underline = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(0, 0, 0, 2),
		BackgroundColor3 = C("Accent"),
		BorderSizePixel = 0,
		Parent = field,
	}, { corner(FULL) })

	-- Always takes one line, so the card doesn't jump when a message appears.
	local status = label({
		Name = "Status",
		Text = "",
		TextSize = 13,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 4,
		Parent = card,
	})

	local linkBox
	if ks.GetKeyLink then
		linkBox = create("TextBox", {
			Name = "Link",
			Text = ks.GetKeyLink,
			TextEditable = false,
			ClearTextOnFocus = false,
			FontFace = Fonts.Mono,
			TextSize = 12,
			TextColor3 = C("SubText"),
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = C("Base"),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 32),
			ClipsDescendants = true,
			Visible = false,
			LayoutOrder = 5,
			Parent = card,
		}, { corner(6), pad(12, 12, 0, 0) })
	end

	local buttons = create("Frame", {
		Name = "Buttons",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = 7,
		Parent = card,
	}, { list(Enum.FillDirection.Horizontal, 8, Enum.VerticalAlignment.Center) })
	local n = 0
	local getBtn, freeBtn
	if ks.GetKeyLink or ks.OnGetKey then
		n += 1
		getBtn = actionButton(buttons, "Get key", "Secondary", n)
	end
	if reprompt or showFree then
		n += 1
		freeBtn = actionButton(buttons, reprompt and "Not now" or "Continue free", "Secondary", n)
	end
	local unlock = actionButton(buttons, "Unlock", "Primary", n + 1)

	-- Spinner and check mark that live inside the Unlock button.
	local spinner = create("Frame", {
		Name = "Spinner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = unlock,
	}, { corner(FULL) })
	local spinStroke = stroke(C("OnAccent"), 2, 0)
	spinStroke.Parent = spinner
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.15),
			NumberSequenceKeypoint.new(0.75, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = spinStroke,
	})
	local check = glyph("check", 18, C("OnAccent"))
	check.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	check.Frame.Position = UDim2.fromScale(0.5, 0.5)
	check.Frame.Visible = false
	check.Frame.Parent = unlock
	local checkScale = create("UIScale", { Parent = check.Frame })

	-- Staggered entrance: the card surface first, then each row in order.
	card.BackgroundTransparency = 1
	cardStroke.Transparency = 1
	tween(card, { BackgroundTransparency = 0 }, 0.3, Enum.EasingStyle.Quad)
	tween(cardStroke, { Transparency = 0 }, 0.3, Enum.EasingStyle.Quad)
	local rows = {}
	for _, child in card:GetChildren() do
		if child:IsA("GuiObject") then
			table.insert(rows, child)
		end
	end
	table.sort(rows, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i, child in rows do
		local cap = captureFade(child)
		applyFade(cap, false)
		task.delay(0.07 + i * 0.045, function()
			applyFade(cap, true, 0.3)
		end)
	end
	if not (ks.Key and ks.Key ~= "") then
		-- Ready to paste straight away on keyboard setups.
		task.delay(0.4, function()
			local okInput, pref = pcall(function()
				return UserInputService.PreferredInput
			end)
			local keyboard = not okInput or pref == Enum.PreferredInput.KeyboardAndMouse
			if keyboard and box.Parent and box.Text == "" and self._keyOpen then
				box:CaptureFocus()
			end
		end)
	end

	local function setStatus(text, tone)
		status.Text = text or ""
		status.TextColor3 = C(tone or "SubText")
		status.TextTransparency = 1
		tween(status, { TextTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
	end

	local function setButton(mode)
		-- mode: "idle" | "busy" | "done"
		local busyNow, doneNow = mode == "busy", mode == "done"
		unlock.Text = (busyNow or doneNow) and "" or "Unlock"
		spinner.Visible = busyNow
		if busyNow then
			spinStroke.Transparency = 1
			tween(spinStroke, { Transparency = 0 }, 0.15)
			self:_animate("keySpin", function(dt)
				spinner.Rotation = (spinner.Rotation + dt * 520) % 360
				return not spinner.Visible or not spinner.Parent
			end)
		end
		check.Frame.Visible = doneNow
		if doneNow then
			checkScale.Scale = 0.5
			tween(checkScale, { Scale = 1 }, 0.4)
		end
	end

	-- Damped horizontal shake for a wrong key, plus a red edge that eases back.
	local function shake()
		if Motion.Reduced then
			return
		end
		local t = 0
		self:_animate("keyShake", function(dt)
			t += dt
			local x = 11 * math.exp(-t * 6.5) * math.sin(t * 40)
			if t > 0.75 or not holder.Parent then
				holder.Position = UDim2.fromScale(0.5, 0.5)
				return true
			end
			holder.Position = UDim2.new(0.5, x, 0.5, 0)
			return false
		end)
	end
	local function flash(tone)
		fieldStroke.Color = C(tone)
		underline.BackgroundColor3 = C(tone)
		tween(underline, { Size = UDim2.new(1, -12, 0, 2) }, 0.25)
		if tone ~= "Success" then
			task.delay(0.9, function()
				if field.Parent then
					tween(fieldStroke, { Color = C("StrokeStrong") }, 0.5, Enum.EasingStyle.Quad)
					tween(underline, { BackgroundColor3 = C("Accent") }, 0.5, Enum.EasingStyle.Quad)
					if not box:IsFocused() then
						tween(underline, { Size = UDim2.new(0, 0, 0, 2) }, 0.35)
					end
				end
			end)
		end
	end

	local closed = false
	local function close(tier)
		if closed then
			return
		end
		closed = true
		if tier then
			self:SetTier(tier)
		end
		self._keyOpen = false
		self._gated = false
		box:ReleaseFocus()
		self._anims.keyShake = nil
		-- Exit: lifts away and fades; the window comes up into its place just after.
		tween(holder, { Position = UDim2.new(0.5, 0, 0.5, -12) }, 0.3, Enum.EasingStyle.Quad)
		tween(scale, { Scale = self.BaseScale * 0.985 }, 0.3, Enum.EasingStyle.Quad)
		for _, l in shadows do
			tween(l, { BackgroundTransparency = 1 }, 0.16)
		end
		applyFade(captureFade(card), false, 0.2)
		onDone(tween(layer, { BackgroundTransparency = 1 }, 0.32, Enum.EasingStyle.Quad), function()
			layer:Destroy()
		end)
		task.delay(0.08, done)
	end

	-- Without Validate, Keys is checked locally (for testing). Either a list, where every
	-- key is Premium, or a map from key to tier: { ["FREE-1"] = "Free", ["PRO-1"] = "Premium" }.
	local validate = ks.Validate
		or function(key)
			for k, v in ks.Keys or {} do
				if type(k) == "number" and v == key then
					return true, "Premium"
				elseif k == key then
					return true, type(v) == "string" and v or "Premium"
				end
			end
			return false, "That key isn't valid. Check it and try again."
		end

	local busy = false
	local function submit()
		if busy or closed then
			return
		end
		local key = string.match(box.Text, "^%s*(.-)%s*$") or ""
		if key == "" then
			setStatus("Paste a key first.", "Warning")
			self.Sound:Play("Error")
			flash("Warning")
			shake()
			return
		end
		busy = true
		setButton("busy")
		setStatus("Checking your key…", "Muted")
		task.spawn(function()
			local ok, valid, info = pcall(validate, key)
			busy = false
			if closed then
				return
			end
			if ok and valid then
				local tier = (type(info) == "string" and info) or (type(valid) == "string" and valid) or "Premium"
				self.Key = key
				setButton("done")
				flash("Success")
				setStatus(tier == "Free" and "Key accepted." or ("Key accepted. " .. tier .. " unlocked."), "Success")
				self.Sound:Play("ToggleOn")
				safeCall(ks.OnSuccess, key, tier)
				task.wait(0.6)
				close(tier)
			else
				if not ok then
					warn("[Bramble] key check errored: " .. tostring(valid))
				end
				local msg = (not ok and "Couldn't check the key right now. Try again in a moment.")
					or (type(info) == "string" and info)
					or "That key didn't work. Check it and try again."
				setButton("idle")
				setStatus(msg, "Danger")
				self.Sound:Play("Error")
				flash("Danger")
				shake()
				safeCall(ks.OnFail, key, msg)
			end
		end)
	end

	box.Focused:Connect(function()
		tween(underline, { Size = UDim2.new(1, -12, 0, 2) }, 0.3)
		tween(field, { BackgroundColor3 = C("Base") }, 0.16)
	end)
	box.FocusLost:Connect(function(enter)
		if not closed and not busy then
			tween(underline, { Size = UDim2.new(0, 0, 0, 2) }, 0.2)
		end
		tween(field, { BackgroundColor3 = C("Control") }, 0.16)
		if enter then
			submit()
		end
	end)
	unlock.Activated:Connect(function()
		self.Sound:Play("Click")
		submit()
	end)
	if freeBtn then
		freeBtn.Activated:Connect(function()
			self.Sound:Play("Click")
			close(not reprompt and "Free" or nil)
		end)
	end
	if getBtn then
		getBtn.Activated:Connect(function()
			self.Sound:Play("Click")
			-- Executors can write to the clipboard, so the link is copied for the player.
			local copied = false
			if ks.GetKeyLink then
				local clip = (type(setclipboard) == "function" and setclipboard)
					or (type(toclipboard) == "function" and toclipboard)
				if clip then
					copied = pcall(clip, ks.GetKeyLink)
				end
			end
			if copied then
				setStatus("Key link copied. Open it in your browser, then paste your key above.", "SubText")
			elseif linkBox then
				if not linkBox.Visible then
					-- Opens downwards instead of popping in.
					linkBox.Visible = true
					linkBox.Size = UDim2.new(1, 0, 0, 0)
					linkBox.TextTransparency = 1
					linkBox.BackgroundTransparency = 0
					tween(linkBox, { Size = UDim2.new(1, 0, 0, 32) }, 0.3)
					tween(linkBox, { TextTransparency = 0 }, 0.25, Enum.EasingStyle.Quad)
				end
				setStatus("Copy the link below (Ctrl+C) to get a key, then paste it above.", "SubText")
				linkBox:CaptureFocus()
				linkBox.SelectionStart = 1
				linkBox.CursorPosition = #linkBox.Text + 1
			end
			safeCall(ks.OnGetKey, ks.GetKeyLink)
		end)
	end
	if ks.Key and ks.Key ~= "" then
		task.defer(submit)
	end
end

--------------------------------------------------------------------------------
-- Notifications
--------------------------------------------------------------------------------

local Toasts = { List = {} }

local function toastGui()
	if Toasts.Gui and Toasts.Gui.Parent then
		return Toasts.Gui
	end
	local w = Bramble.Windows[#Bramble.Windows]
	local parent = (w and w.Gui.Parent) or guiParent()
	Toasts.Gui = create("ScreenGui", {
		Name = "BrambleToasts",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 200,
		Parent = parent,
	})
	Toasts.Sound = Sound.new(Toasts.Gui)
	Toasts.Loop = Stepped:Connect(function(dt)
		-- Nothing on screen: skip the copy so an idle frame allocates nothing.
		if #Toasts.List == 0 then
			return
		end
		for _, t in table.clone(Toasts.List) do
			if not t.Hovered and not t.Closing then
				t.Left -= dt
				t.Bar.Size = UDim2.new(math.max(0, t.Left / t.Duration), 0, 1, 0)
				if t.Left <= 0 then
					t.Close()
				end
			end
		end
	end)
	return Toasts.Gui
end

local function layoutToasts()
	local y = -20
	for i = #Toasts.List, 1, -1 do
		local t = Toasts.List[i]
		t.Y = y
		if t.Shown then
			tween(t.Slot, { Position = UDim2.new(1, -20, 1, y) }, 0.34)
		end
		y -= t.Card.AbsoluteSize.Y + 10
	end
end

function Bramble:Notify(cfg)
	if type(cfg) == "string" then
		cfg = { Title = cfg }
	end
	cfg = cfg or {}
	local gui = toastGui()
	local w = Bramble.Windows[#Bramble.Windows]
	local kind = cfg.Type or "Info"
	local tint = (kind == "Success" and C("Success"))
		or (kind == "Warning" and C("Warning"))
		or (kind == "Error" and C("Danger"))
		or C("Accent")
	local iconName = cfg.Icon
		or (kind == "Success" and "check-circle")
		or (kind == "Warning" and "alert")
		or (kind == "Error" and "x-circle")
		or "info"
	local width = cfg.Width or 330

	local slot = create("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, width + 60, 1, -20),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local layers = shadow(slot, 9)
	for i, layer in layers do
		layer.BackgroundTransparency = shadowTarget(i)
	end
	local card = create("Frame", {
		Name = "Card",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C("Content"),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = slot,
	}, { corner(9) })
	stroke(C("StrokeStrong"), 1, 0, "Inner").Parent = card

	local inner = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = card,
	}, { pad(14, 36, 13, 16), list(Enum.FillDirection.Horizontal, 12) })
	local ic = glyph(iconName, 18, tint)
	ic.Frame.LayoutOrder = 1
	ic.Frame.Parent = inner
	local col = create("Frame", {
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = inner,
	}, { list(Enum.FillDirection.Vertical, 3), create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })
	label({
		Text = cfg.Title or "Notice",
		FontFace = Fonts.SemiBold,
		TextSize = 14,
		TextColor3 = C("Text"),
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = col,
	})
	if cfg.Content or cfg.Desc then
		label({
			Text = cfg.Content or cfg.Desc,
			TextSize = 13,
			RichText = true,
			TextColor3 = C("SubText"),
			TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Parent = col,
		})
	end

	local closeBtn = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 9),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C("SurfaceHover"),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = card,
	}, { corner(5) })
	local x = glyph("x", 12, C("Muted"))
	x.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	x.Frame.Position = UDim2.fromScale(0.5, 0.5)
	x.Frame.Parent = closeBtn

	local barTrack = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -6),
		Size = UDim2.new(1, -28, 0, 2),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = card,
	})
	local bar = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = tint,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = barTrack,
	}, { corner(FULL) })

	local toast = {
		Slot = slot,
		Card = card,
		Bar = bar,
		Duration = cfg.Duration or 5,
		Left = cfg.Duration or 5,
		Hovered = false,
	}
	toast.Close = function()
		if toast.Closing then
			return
		end
		toast.Closing = true
		local i = table.find(Toasts.List, toast)
		if i then
			table.remove(Toasts.List, i)
		end
		onDone(tween(slot, { Position = UDim2.new(1, width + 60, 1, toast.Y or -20) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), function()
			slot:Destroy()
		end)
		layoutToasts()
		safeCall(cfg.OnClose)
	end

	card.MouseEnter:Connect(function()
		toast.Hovered = true
		tween(closeBtn, { BackgroundTransparency = 0.4 }, 0.12)
		x:SetColor(C("Text"), 0.12)
	end)
	card.MouseLeave:Connect(function()
		toast.Hovered = false
		tween(closeBtn, { BackgroundTransparency = 1 }, 0.16)
		x:SetColor(C("Muted"), 0.16)
	end)
	closeBtn.Activated:Connect(toast.Close)

	table.insert(Toasts.List, toast)
	while #Toasts.List > (cfg.MaxVisible or 5) do
		Toasts.List[1].Close()
	end

	local sound = (w and w.Sound) or Toasts.Sound
	sound:Play(kind == "Error" and "Error" or "Notify")

	task.defer(function()
		RunService.Heartbeat:Wait()
		layoutToasts()
		slot.Position = UDim2.new(1, width + 60, 1, toast.Y or -20)
		toast.Shown = true
		tween(slot, { Position = UDim2.new(1, -20, 1, toast.Y or -20) }, 0.46)
	end)

	return toast
end

--------------------------------------------------------------------------------
-- Welcome screen: blackberries tumbling through the dark, drawn from frames.
--------------------------------------------------------------------------------

local DRUPES = {
	{ 0.36, 0.36 }, { 0.5, 0.35 }, { 0.64, 0.36 },
	{ 0.29, 0.5 }, { 0.43, 0.5 }, { 0.57, 0.5 }, { 0.71, 0.5 },
	{ 0.29, 0.64 }, { 0.43, 0.64 }, { 0.57, 0.64 }, { 0.71, 0.64 },
	{ 0.36, 0.78 }, { 0.5, 0.78 }, { 0.64, 0.78 },
	{ 0.43, 0.9 }, { 0.57, 0.9 },
}

local function makeBerry(size, depth, bg)
	-- depth 0 = nearest (full colour), 1 = far (mostly background)
	local function shade(c)
		return c:Lerp(bg, depth)
	end
	local berry = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.63),
		Size = UDim2.fromScale(0.52, 0.62),
		BackgroundColor3 = shade(rgb(24, 12, 28)),
		BorderSizePixel = 0,
		Parent = berry,
	}, { corner(FULL) })
	local light, mid, dark = shade(rgb(132, 84, 146)), shade(rgb(58, 28, 66)), shade(rgb(20, 8, 24))
	local seq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, light),
		ColorSequenceKeypoint.new(0.45, mid),
		ColorSequenceKeypoint.new(1, dark),
	})
	for _, p in DRUPES do
		local d = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(p[1], p[2]),
			Size = UDim2.fromScale(0.3, 0.3),
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = berry,
		}, { corner(FULL), create("UIGradient", { Color = seq, Rotation = 55 }) })
		if size >= 40 then
			create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.34, 0.32),
				Size = UDim2.fromScale(0.24, 0.24),
				BackgroundColor3 = shade(rgb(226, 200, 232)),
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				Parent = d,
			}, { corner(FULL) })
		end
	end
	local leaf = shade(rgb(92, 124, 66))
	for _, rot in { -150, -110, -70, -30 } do
		create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0.5, 0.25),
			Size = UDim2.fromScale(0.24, 0.075),
			Rotation = rot,
			BackgroundColor3 = leaf,
			BorderSizePixel = 0,
			Parent = berry,
		}, { corner(FULL) })
	end
	create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.53, 0.25),
		Size = UDim2.fromScale(0.05, 0.16),
		Rotation = 14,
		BackgroundColor3 = shade(rgb(104, 136, 74)),
		BorderSizePixel = 0,
		Parent = berry,
	}, { corner(FULL) })
	return berry
end
Bramble.MakeBerry = makeBerry

function Window:_welcome(cfg, done)
	cfg = type(cfg) == "table" and cfg or {}
	self._welcoming = true
	local gui = self.Gui
	local bg = cfg.Background or rgb(15, 11, 16)

	local root = create("CanvasGroup", {
		Name = "Welcome",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		ZIndex = 100,
		Parent = gui,
	})
	local field = create("Frame", { Name = "Field", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = root })

	local vp = self._viewport()
	local berries = {}
	local layers = {
		{ n = 10, min = 18, max = 26, v0 = 30, v1 = 48, depth = 0.72 },
		{ n = 8, min = 32, max = 44, v0 = 62, v1 = 92, depth = 0.4 },
		{ n = 4, min = 64, max = 92, v0 = 130, v1 = 170, depth = 0 },
	}
	for li, L in layers do
		for _ = 1, L.n do
			local sz = math.random(L.min, L.max)
			local f = makeBerry(sz, L.depth, bg)
			f.ZIndex = li
			f.Parent = field
			table.insert(berries, {
				F = f,
				S = sz,
				X = math.random() * vp.X,
				Y = math.random() * (vp.Y + sz * 2) - sz,
				V = L.v0 + math.random() * (L.v1 - L.v0),
				R = math.random() * 360,
				Spin = (math.random() - 0.5) * 60,
				Sway = math.random() * math.pi * 2,
				Amp = 4 + math.random() * 12,
			})
		end
	end

	-- Vignette keeps the eye on the centre.
	for _, rot in { 0, 90 } do
		create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = BLACK,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = root,
		}, {
			create("UIGradient", {
				Rotation = rot,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.25),
					NumberSequenceKeypoint.new(0.28, 1),
					NumberSequenceKeypoint.new(0.72, 1),
					NumberSequenceKeypoint.new(1, 0.25),
				}),
			}),
		})
	end
	local center = create("Frame", {
		Name = "Content",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(560, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 12,
		Parent = root,
	}, { list(Enum.FillDirection.Vertical, 10, nil, Enum.HorizontalAlignment.Center) })

	local items = {}
	local mark = glyph(cfg.Icon or self.Config.Icon or "bramble", 44, C("Accent"))
	mark.Frame.LayoutOrder = 1
	mark.Frame.Parent = center
	table.insert(items, mark.Frame)

	local titleText = cfg.Title or self.Title
	local title = label({
		Text = titleText,
		FontFace = Fonts.Bold,
		TextSize = 40,
		TextColor3 = rgb(244, 238, 230),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 46),
		LayoutOrder = 2,
		Parent = center,
	})
	table.insert(items, title)

	local subtitle = label({
		Text = cfg.Subtitle or self.Config.Subtitle or "",
		TextSize = 17,
		TextColor3 = rgb(178, 166, 172),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
		Visible = (cfg.Subtitle or self.Config.Subtitle) ~= nil,
		Parent = center,
	})
	table.insert(items, subtitle)

	create("Frame", { Size = UDim2.fromOffset(1, 8), BackgroundTransparency = 1, LayoutOrder = 4, Parent = center })

	local button = create("TextButton", {
		Name = "GetStarted",
		Text = cfg.ButtonText or "Get started",
		AutoButtonColor = false,
		FontFace = Fonts.SemiBold,
		TextSize = 15,
		TextColor3 = C("OnAccent"),
		BackgroundColor3 = C("Accent"),
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		LayoutOrder = 5,
		Parent = center,
	}, { corner(6), pad(24, 24, 0, 0) })
	local bscale = create("UIScale", { Parent = button })
	table.insert(items, button)

	local hint = label({
		Text = self.ToggleKey ~= Enum.KeyCode.Unknown and ("Press " .. keyName(self.ToggleKey) .. " any time to show or hide the menu") or "",
		TextSize = 13,
		TextColor3 = rgb(130, 120, 126),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 6,
		Parent = center,
	})
	table.insert(items, hint)

	-- Intro: background fades up, then content rises in, one line after another.
	local offsets = {}
	for i, it in items do
		local uiscale = it:FindFirstChildOfClass("UIScale")
		offsets[i] = uiscale
		if it:IsA("TextLabel") then
			it.TextTransparency = 1
		elseif it:IsA("TextButton") then
			it.TextTransparency = 1
			it.BackgroundTransparency = 1
		else
			mark:SetColor(C("Accent"))
			for _, part in mark.Parts do
				local p = part[2] == "Color" and "Transparency" or "BackgroundTransparency"
				part[1][p] = 1
			end
		end
	end
	center.Position = UDim2.new(0.5, 0, 0.5, 18)

	local speed = 1
	local conn = Stepped:Connect(function(dt)
		local size = self._viewport()
		for _, b in berries do
			b.Y += b.V * dt * speed
			b.R += b.Spin * dt * (0.6 + speed * 0.4)
			b.Sway += dt * 0.7
			if b.Y > size.Y + b.S then
				b.Y = -b.S
				b.X = math.random() * size.X
			end
			b.F.Position = UDim2.fromOffset(b.X + math.sin(b.Sway) * b.Amp, b.Y)
			b.F.Rotation = b.R
		end
	end)
	table.insert(self._conns, conn)

	self.Sound:Play("Open")
	tween(root, { GroupTransparency = 0 }, 0.7, Enum.EasingStyle.Quad)
	tween(center, { Position = UDim2.fromScale(0.5, 0.5) }, 1.1)
	for i, it in items do
		task.delay(0.25 + i * 0.09, function()
			if it:IsA("TextLabel") then
				tween(it, { TextTransparency = 0 }, 0.5, Enum.EasingStyle.Quad)
			elseif it:IsA("TextButton") then
				tween(it, { TextTransparency = 0, BackgroundTransparency = 0 }, 0.5, Enum.EasingStyle.Quad)
			else
				for _, part in mark.Parts do
					local p = part[2] == "Color" and "Transparency" or "BackgroundTransparency"
					tween(part[1], { [p] = 0 }, 0.5, Enum.EasingStyle.Quad)
				end
			end
		end)
	end

	button.MouseEnter:Connect(function()
		tween(button, { BackgroundColor3 = C("AccentHover") }, 0.14)
	end)
	button.MouseLeave:Connect(function()
		tween(button, { BackgroundColor3 = C("Accent") }, 0.2)
		tween(bscale, { Scale = 1 }, 0.2)
	end)
	button.InputBegan:Connect(function(input)
		if isPress(input) then
			tween(bscale, { Scale = 0.96 }, 0.08, Enum.EasingStyle.Quad)
		end
	end)
	button.InputEnded:Connect(function(input)
		if isPress(input) then
			tween(bscale, { Scale = 1 }, 0.25)
		end
	end)

	local leaving = false
	local function leave()
		if leaving then
			return
		end
		leaving = true
		self.Sound:Play("Click")
		-- Berries rush past as the scene fades out.
		local t0 = os.clock()
		self:_animate("welcome", function()
			local k = math.clamp((os.clock() - t0) / 0.6, 0, 1)
			speed = 1 + 5 * k * k
			return k >= 1
		end)
		tween(center, { Position = UDim2.new(0.5, 0, 0.5, -16) }, 0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		onDone(tween(root, { GroupTransparency = 1 }, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), function()
			conn:Disconnect()
			root:Destroy()
		end)
		task.delay(0.32, function()
			self._welcoming = false
			done()
		end)
	end
	button.Activated:Connect(leave)
	if cfg.Duration then
		task.delay(cfg.Duration, leave)
	end
end

return Bramble
