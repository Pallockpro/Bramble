--[[
	Bramble UI example
	Put Bramble.luau in ReplicatedStorage as a ModuleScript named "Bramble",
	then put this LocalScript in StarterPlayer > StarterPlayerScripts.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bramble = require(ReplicatedStorage:WaitForChild("Bramble"))

local player = Players.LocalPlayer

local function humanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local Window = Bramble:CreateWindow({
	Title = "Bramble",
	Subtitle = "v" .. Bramble.Version,
	Icon = "bramble",
	Size = Vector2.new(720, 480),
	ToggleKey = Enum.KeyCode.RightShift,
	Welcome = {
		Title = "Bramble",
		Subtitle = "A small interface kit for Roblox experiences",
		ButtonText = "Get started",
	},
	-- Where the window opens after the welcome and key screens (Free or Premium alike).
	DefaultTab = "Home",
	-- Key system: shown after the welcome screen. Anything marked Premium = true
	-- stays locked until a key returns a Premium tier. Free/Premium shows in the title bar.
	KeySystem = {
		Title = "Enter your key",
		Note = "Free unlocks the basics. A Premium key unlocks everything.",
		GetKeyLink = "https://example.com/get-key", -- your key page
		-- true shows "Continue free". Set it to false to require a key, e.g. when your key
		-- service gives out both free keys and premium keys.
		FreeButton = true,
		-- Demo only: replace with Validate below once your key service is set up.
		Keys = {
			["BRAMBLE-FREE-DEMO"] = "Free",
			["BRAMBLE-PREMIUM-DEMO"] = "Premium",
		},
		-- Validate = function(key)
		-- 	-- Check the key with your provider here. Return:
		-- 	--   true, "Premium"        -> unlocked as Premium
		-- 	--   true, "Free"           -> a valid free key
		-- 	--   false, "Key expired"   -> message shown under the field
		-- end,
	},
})

-- Optional addons: put addon ModuleScripts in a Folder named "BrambleAddons"
-- in ReplicatedStorage and they're loaded here.
local addonFolder = ReplicatedStorage:FindFirstChild("BrambleAddons")
local function useAddon(name, options)
	local module = addonFolder and addonFolder:FindFirstChild(name)
	return module and Window:Use(module, options)
end
useAddon("Swatches")

--------------------------------------------------------------------------------
local Home = Window:Tab({ Title = "Home", Icon = "home" })
Home:Hero({
	Icon = "bramble",
	Title = "Welcome, {name}",
	Desc = "You're on <b>{tier}</b>. Pick a tab on the left to get started, or press RightShift to hide this menu.",
})
local Start = Home:Section("Get started")
Start:Button({
	Title = "Movement settings",
	Desc = "Walk speed, jump height and sprint.",
	Icon = "user",
	Callback = function()
		Window:SelectTab("Player")
	end,
})
Start:Button({
	Title = "Change the menu key",
	Desc = "Or click the key next to your name.",
	Icon = "keyboard",
	Callback = function()
		Window:SelectTab("Settings")
	end,
})

--------------------------------------------------------------------------------
Window:Section("Game")

local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })

local Movement = PlayerTab:Section("Movement")
Movement:Slider({
	Title = "Walk speed",
	Desc = "Studs per second. Roblox's default is 16.",
	Icon = "zap",
	Min = 8,
	Max = 40,
	Default = 16,
	Flag = "WalkSpeed",
	Callback = function(value)
		local h = humanoid()
		if h then
			h.WalkSpeed = value
		end
	end,
})
Movement:Slider({
	Title = "Jump height",
	Icon = "chevron-up",
	Min = 2,
	Max = 20,
	Step = 0.5,
	Default = 7.2,
	Suffix = " studs",
	Callback = function(value)
		local h = humanoid()
		if h then
			h.UseJumpPower = false
			h.JumpHeight = value
		end
	end,
})
Movement:Toggle({
	Title = "Double jump",
	Desc = "Jump again in mid-air.",
	Icon = "star",
	Premium = true,
	Callback = function(on)
		print("Double jump:", on)
	end,
})
Movement:Toggle({
	Title = "Auto sprint",
	Desc = "Run whenever you move, no key held.",
	Icon = "arrow-right",
	Default = false,
	Keybind = "X", -- press X to flip it, even with the menu closed. Players can rebind it from the chip.
	Callback = function(on)
		print("Auto sprint:", on)
	end,
})

local CameraSection = PlayerTab:Section("Camera")
CameraSection:Slider({
	Title = "Field of view",
	Icon = "camera",
	Min = 60,
	Max = 110,
	Default = 70,
	Suffix = "°",
	Callback = function(value)
		workspace.CurrentCamera.FieldOfView = value
	end,
})
CameraSection:Toggle({
	Title = "Camera shake",
	Desc = "Shake on explosions and heavy landings.",
	Default = true,
})

local Spawn = PlayerTab:Section("Spawn")
Spawn:Button({
	Title = "Respawn",
	Desc = "Reset your character at the nearest spawn.",
	Icon = "pin",
	ButtonText = "Respawn",
	Callback = function()
		local h = humanoid()
		if h then
			h.Health = 0
		end
	end,
})

--------------------------------------------------------------------------------
local Visuals = Window:Tab({ Title = "Visuals", Icon = "eye" })

local Crosshair = Visuals:Section("Crosshair")
Crosshair:Dropdown({
	Title = "Style",
	Icon = "crosshair",
	Values = { "Dot", "Cross", "Circle", "T-shape" },
	Default = "Cross",
	Callback = function(style)
		print("Crosshair style:", style)
	end,
})
Crosshair:Slider({ Title = "Size", Min = 4, Max = 32, Default = 12, Suffix = " px" })
Crosshair:Slider({ Title = "Opacity", Min = 0, Max = 1, Step = 0.05, Default = 0.85 })

local Hud = Visuals:Section("HUD")
Hud:Dropdown({
	Title = "Show on screen",
	Desc = "Pick any number.",
	Icon = "layers",
	Multi = true,
	Values = { "Damage numbers", "Kill feed", "Minimap", "Ping", "FPS" },
	Default = { "Kill feed", "Minimap" },
	Callback = function(list)
		print("HUD:", table.concat(list, ", "))
	end,
})
Hud:Toggle({ Title = "Hit marker sound", Icon = "volume", Default = true })

--------------------------------------------------------------------------------
local Controls = Window:Tab({ Title = "Controls", Icon = "keyboard" })

local Binds = Controls:Section("Key binds")
Binds:Keybind({
	Title = "Sprint",
	Desc = "Hold to run.",
	Default = Enum.KeyCode.LeftShift,
	Mode = "Hold",
	Callback = function(down)
		local h = humanoid()
		if h then
			h.WalkSpeed = down and 26 or Window.Flags.WalkSpeed:Get()
		end
	end,
})
Binds:Keybind({
	Title = "Emote wheel",
	Default = Enum.KeyCode.B,
	Callback = function()
		Bramble:Notify({ Title = "Emote wheel", Content = "This is where your emote wheel would open." })
	end,
})

local Chat = Controls:Section("Chat")
Chat:Input({
	Title = "Quick message",
	Desc = "Sent when you press the chat key twice.",
	Placeholder = "gg",
	Callback = function(text)
		print("Quick message:", text)
	end,
})

--------------------------------------------------------------------------------
-- Built the first time it's opened. While Load runs (here it waits as if fetching
-- data), shimmering placeholder rows show instead, then wipe to the real content.
Window:Tab({
	Title = "Server",
	Icon = "monitor",
	Load = function(tab)
		task.wait(1.2)
		local info = tab:Section("This server")
		info:Paragraph({
			Title = "Players",
			Desc = string.format("%d of %d", #Players:GetPlayers(), Players.MaxPlayers),
			Icon = "users",
		})
		info:Paragraph({ Title = "Place version", Desc = tostring(game.PlaceVersion), Icon = "box" })
		info:Paragraph({
			Title = "Up for",
			Desc = string.format("%d minutes", math.floor(workspace.DistributedGameTime / 60)),
			Icon = "clock",
		})
	end,
})

Window:Section("Menu")

local Settings = Window:Tab({ Title = "Settings", Icon = "settings" })

local Look = Settings:Section("Appearance")
Look:Dropdown({
	Title = "Theme",
	Icon = "sun",
	Values = { "Dark", "Light" },
	Default = "Dark",
	Callback = function(name)
		Bramble:SetTheme(name)
	end,
})
if Look.Swatches then
	-- Provided by the Swatches addon.
	local A = Bramble.Accents
	Look:Swatches({
		Title = "Accent colour",
		Icon = "palette",
		Colors = { A.Bramble, A.Apricot, A.Moss, A.Tide, A.Bone },
		Default = A.Bramble,
		Callback = function(color)
			Bramble:SetAccent(color)
		end,
	})
else
	Look:Dropdown({
		Title = "Accent colour",
		Icon = "palette",
		Values = { "Bramble", "Apricot", "Moss", "Tide", "Bone" },
		Default = "Bramble",
		Callback = function(name)
			Bramble:SetAccent(name)
		end,
	})
end

local Audio = Settings:Section("Sound")
Audio:Toggle({
	Title = "Interface sounds",
	Icon = "music",
	Default = true,
	Callback = function(on)
		Window.Sound.Enabled = on
	end,
})
Audio:Slider({
	Title = "Interface volume",
	Min = 0,
	Max = 100,
	Default = 100,
	Suffix = "%",
	Callback = function(v)
		Window.Sound.Volume = v / 100
	end,
})

local Menu = Settings:Section("Menu")
Menu:Keybind({
	Title = "Show or hide menu",
	Desc = "You can also click the key next to your name.",
	MenuKey = true, -- stays in sync with the window's show/hide key
})
Menu:Button({
	Title = "Test notification",
	Desc = "Shows each notification type.",
	Icon = "bell",
	Callback = function()
		Bramble:Notify({ Title = "Saved", Content = "Your settings were saved.", Type = "Success" })
		task.wait(0.35)
		Bramble:Notify({ Title = "Low frame rate", Content = "Try turning off the minimap.", Type = "Warning" })
		task.wait(0.35)
		Bramble:Notify({ Title = "Round starting", Content = "Teleporting in 10 seconds.", Duration = 6 })
	end,
})
Menu:Button({
	Title = "Reset everything",
	Desc = "Puts every setting back to its default.",
	ButtonText = "Reset",
	Style = "Danger",
	Callback = function()
		Window:Dialog({
			Title = "Reset all settings?",
			Content = "Walk speed, camera, crosshair and key binds go back to their defaults. This can't be undone.",
			Buttons = {
				{ Title = "Cancel" },
				{
					Title = "Reset",
					Style = "Danger",
					Callback = function()
						Window.Flags.WalkSpeed:Set(16)
						Bramble:Notify({ Title = "Settings reset", Type = "Success" })
					end,
				},
			},
		})
	end,
})

useAddon("Stats", { Premium = true })

local About = Window:Tab({ Title = "About", Icon = "info" })
About:Section("Bramble UI")
About:Paragraph({
	Title = "Version " .. Bramble.Version,
	Desc = "Icons are drawn from frames and the sounds ship with Roblox, so nothing needs uploading.",
})
About:Paragraph({
	Title = "Source",
	Desc = "github.com/Pallockpro/Bramble",
})
