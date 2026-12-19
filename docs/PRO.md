# Bramble Pro

Bramble Pro is the paid edition of Bramble UI. It is the same single file and the same API, so
any script written for the free version runs on Pro without changes. Pro adds more looks, more
sounds, more icons, two new elements, saved configs and a ready-made settings page.

- [Loading Pro](#loading-pro)
- [Window options](#window-options)
- [Themes and accents](#themes-and-accents)
- [Appearance](#appearance)
- [Sounds](#sounds)
- [Icons](#icons)
- [ColorPicker](#colorpicker)
- [Progress](#progress)
- [Configs](#configs)
- [Settings tab](#settings-tab)
- [Watermark](#watermark)

## Loading Pro

To buy Pro, join the [Discord](https://discord.gg/8Bc9jXXEFw) and open a ticket. Once you've
paid, you get a Pro key in the ticket.

Pro launches from a loadstring like the free version, with your key on the second line. Put
these two lines at the top of your script, in place of the free loadstring:

```lua
local Pro = loadstring(game:HttpGet("https://bramble.thyanime.me/pro.luau"))()
local Bramble = Pro("YOUR-KEY")
print(Bramble.Edition) --> "Pro"
```

What happens when it runs:

1. Line 1 downloads the Pro loader from the website.
2. Line 2 gives it your key. The loader downloads the encrypted Pro build and checks the key.
   A wrong key stops the script with "that key didn't work". Keys aren't case-sensitive.
3. The right key unlocks Pro in memory and returns it as `Bramble`, the same object the free
   version gives you, so the rest of your script stays the same.

Enter your key at [bramble.thyanime.me/pro](https://bramble.thyanime.me/pro/) to get the
loadstring with your key filled in and a full example.

If you share your script, obfuscate it first, since the key is in it. Please don't post or
resell your key.

## Window options

Everything from [DOCS.md](DOCS.md) still works. Pro adds these options to `CreateWindow`:

| Option | Type | What it does |
| --- | --- | --- |
| `Appearance` | table | Starting look, same shape as `Window:GetAppearance()` (see below). |
| `SoundPack` | string | `"Classic"`, `"Soft"`, `"Crisp"`, `"Deep"`, `"Chime"` or `"Arcade"`. |
| `HoverSounds` | boolean | A faint tick when the pointer moves over a row. |
| `StartupSound` | boolean | Plays a short rising chord the first time the window opens. |
| `Watermark` | boolean or table | Shows the watermark. A table is passed to `Window:Watermark`. |
| `AutoLoad` | boolean | Loads the config the player marked "Load on start". |
| `ConfigFolder` | string | Where configs are saved. Default `Bramble/<Title>`. |
| `OnConfigSaved` | function(name) | Called after a config is saved. |
| `OnConfigLoaded` | function(name) | Called after a config is loaded. |
| `OnAppearanceChanged` | function(what, value) | Called when transparency, roundness, font, scale or the shadow changes. |

```lua
local Window = Bramble:CreateWindow({
	Title = "My Script",
	SoundPack = "Chime",
	StartupSound = true,
	AutoLoad = true,
	Appearance = { Theme = "Midnight", Accent = "#7C9CFF", Roundness = 1.4, Font = "Montserrat" },
})
Window:SettingsTab()
```

## Themes and accents

Pro adds eight themes to Dark and Light:

| Dark | Light |
| --- | --- |
| Midnight, Mocha, Forest, Ocean, Plum, OLED | Paper, Frost |

And six accents to the free five: Lilac, Ember, Mint, Gold, Sky, Coral.

```lua
Bramble:SetTheme("Mocha")
Bramble:SetAccent("Gold")      -- a name
Bramble:SetAccent("#FF7A59")   -- or any hex / Color3
```

`Bramble.ThemeList` and `Bramble.AccentList` hold the names in display order, handy for your
own dropdowns.

## Appearance

| Method | Range | Notes |
| --- | --- | --- |
| `Window:SetTransparency(alpha)` | 0 to 0.6 | Fades the whole window. |
| `Window:SetRoundness(scale)` | 0 to 2.5 | Multiplies every corner radius. 0 is square. |
| `Window:SetFont(name)` | see below | Changes the body font everywhere. Code text stays monospace. |
| `Window:SetScale(scale)` | 0.6 to 1.4 | On top of the automatic small-screen scaling. |
| `Window:SetShadow(on)` | true / false | The soft shadow around the window. Saved in configs. |
| `Window:GetAppearance()` | | Returns a table you can save. |
| `Window:SetAppearance(t)` | | Applies a table from `GetAppearance`. Missing keys are left alone. |

Fonts: Builder Sans, Gotham, Montserrat, Nunito, Roboto, Source Sans, Ubuntu, Titillium
(`Bramble.FontList`).

```lua
local look = Window:GetAppearance()
-- { Theme, Accent (hex), Transparency, Roundness, Font, Scale, Shadow, SoundPack, Volume }
```

Elements added later pick up the current roundness and font automatically.

## Sounds

Pro adds eleven sounds. All of them are built from Roblox's own UI click at different pitches
and timings, so nothing needs to be uploaded.

| Sound | Where it plays |
| --- | --- |
| `Success` | Success notifications |
| `Warning` | Warning notifications |
| `Unlock` | Yours to use, for example after a key is accepted |
| `Hover` | Rows, when hover sounds are on |
| `Pop`, `Select`, `Back`, `Copy` | Yours to use |
| `Save`, `Delete` | The config buttons in the settings tab |
| `Startup` | First open, when `StartupSound = true` |

```lua
Window:PlaySound("Unlock")
Window:SetSoundPack("Arcade")
Window:SetVolume(0.8)          -- 0 to 2
Window:SetHoverSounds(true)
```

**Sound packs** change the pitch, loudness and speed of every sound at once: Classic, Soft,
Crisp, Deep, Chime (adds a soft harmony) and Arcade (high and quick).

**Your own sounds:**

```lua
-- A chord built from the default click: each note is { pitch, delay, volume }
Bramble:AddSound("LevelUp", { Volume = 0.3, Notes = { { 1, 0 }, { 1.26, 0.08 }, { 1.5, 0.16 } } })

-- Or your own audio asset
Bramble:AddSound("Coin", { Id = "rbxassetid://1234567890", Volume = 0.4 })

Window:PlaySound("LevelUp")
```

## Icons

Pro adds 56 icons. Use them anywhere an `Icon` is accepted.

```
ban battery bookmark bug calendar cart columns cpu crown droplet edit expand filter flame
gauge gem ghost gift globe hash headphones help image inbox infinity key link logout medal
mic move pause percent play power radar refresh rocket send server share sidebar signal
skip snowflake sparkles stop tag terminal toggle type unlock user-plus wallet wand wifi
```

`Bramble.ProIcons` is the sorted list.

## ColorPicker

```lua
local Picker = Section:ColorPicker({
	Title = "ESP colour",
	Desc = "Click the swatch to open.",
	Default = "#4FB0FF",        -- Color3, hex, or an accent name
	Flag = "EspColour",
	Presets = { "#FF5C5C", "#FFD166", Color3.new(1, 1, 1) }, -- optional
	Callback = function(color) end,
})

Picker:Set(Color3.fromRGB(255, 0, 0))
Picker:Get()       --> Color3
Picker:Open()
Picker:Close()
```

It has a saturation and brightness square, a hue bar, a hex box and preset dots. While
dragging, the callback runs at most 30 times a second.

## Progress

```lua
local Bar = Section:Progress({ Title = "Loading assets", Value = 0, Max = 100 })
Bar:Set(42)
Bar:SetMax(250)
Bar:Get()

-- Custom readout
Section:Progress({ Title = "Farm", Max = 500, Format = function(v, max) return v .. " / " .. max end })
```

## Configs

Configs save every element that has a `Flag`, its key bind, the window's look and the menu key.
In an executor they are JSON files under `ConfigFolder`. In Studio, where there is no file
access, they are kept in memory until you stop (`Bramble.ConfigStorage` is `"files"` or
`"memory"`).

```lua
Window:SaveConfig("legit")
Window:LoadConfig("legit")
Window:DeleteConfig("legit")
Window:ListConfigs()          --> { "legit", "rage" }
Window:SetAutoload("legit")   -- nil to clear
Window:GetAutoload()
Window:LoadAutoload()
```

`SaveConfig` and `LoadConfig` return `true`, or `false` and a message you can show the player.

## Settings tab

One line builds a full settings page:

```lua
local Settings = Window:SettingsTab({
	Title = "Settings",      -- optional
	Icon = "settings",       -- optional
	Appearance = true,       -- theme, accent, font, transparency, roundness, size, shadow
	Interface = true,        -- menu key, sounds, sound pack, volume, hover sounds, watermark, key pop-ups
	Configs = true,          -- name box, save, list, load, delete, load on start
	Watermark = { Text = "{title} · {fps} fps" }, -- used when the player turns the watermark on
})
```

Turn off any group with `false`. You can keep adding your own sections to the tab it returns,
and `Settings.Controls` gives you the built-in controls (`Theme`, `Accent`, `Font`,
`Transparency`, `Roundness`, `Scale`, `Shadow`, `SoundPack`, `Volume`).

## Watermark

A small draggable pill showing live info.

```lua
local Mark = Window:Watermark({
	Text = "{title}  ·  {fps} fps  ·  {ping} ms  ·  {time}",
	Position = "BottomLeft",   -- TopLeft, TopRight, BottomLeft, BottomRight
})
Mark:SetText("{name} · {tier}")
Mark:SetVisible(false)
Mark:Destroy()
```

Tokens: `{title}` `{fps}` `{ping}` `{time}` `{name}` `{tier}` `{players}`.
