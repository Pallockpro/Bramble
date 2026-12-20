# Bramble Pro

Bramble Pro is the paid edition of Bramble UI. It is the same single file and the same API, so
any script written for the free version runs on Pro without changes. Pro adds more looks, more
sounds, more icons, two new elements, GIF backgrounds, text colours, saved configs, a ready-made
settings page and an AI chat.

- [Loading Pro](#loading-pro)
- [Window options](#window-options)
- [Themes and accents](#themes-and-accents)
- [Appearance](#appearance)
- [Backgrounds](#backgrounds)
- [Text colours](#text-colours)
- [Sounds](#sounds)
- [Icons](#icons)
- [ColorPicker](#colorpicker)
- [Progress](#progress)
- [Configs](#configs)
- [Settings tab](#settings-tab)
- [Watermark](#watermark)
- [AI](#ai)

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
| `Background` | string or table | A GIF or image behind the window. See [Backgrounds](#backgrounds). |
| `TextColor` / `DescColor` | Color3 or hex | Text colours for the whole window. See [Text colours](#text-colours). |
| `SoundPack` | string | `"Classic"`, `"Soft"`, `"Crisp"`, `"Deep"`, `"Chime"`, `"Arcade"`, or a sample pack: `"Wood"`, `"Glass"`, `"Bubble"`, `"Keys"`, `"Marimba"`, `"Droplet"`, `"Kalimba"`, `"Felt"`. |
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
-- { Theme, Accent (hex), Transparency, Roundness, Font, Scale, Shadow, SoundPack, Volume, Background }
```

Elements added later pick up the current roundness and font automatically.

## Backgrounds

A GIF can go behind the whole window, behind one tab, or behind single elements. Use a Tenor
link (the page, a short link or a media link), a direct `.gif`, `.png` or `.jpg` link, or an
`rbxassetid`.

```lua
local Window = Bramble:CreateWindow({
	Title = "My Script",
	Background = {
		Source = "https://tenor.com/view/...",
		Blur = { Sidebar = 2, Content = 0 }, -- blur the sidebar, keep the tab area sharp
		Dim = 0.45,
	},
})
```

`Window:SetBackground(cfg)` does the same at any time. A plain link works in place of the table.

| Option | Default | What it does |
| --- | --- | --- |
| `Source` | | The link. |
| `Blur` | `0` | `0`, `1` or `2` (or `"None"`, `"Soft"`, `"Strong"`). `{ Sidebar = n, Content = n }` blurs one part and not the other. |
| `Dim` | `0.45` | How much the theme colour covers the picture, 0 to 1. |
| `ContentDim` | `0` | Extra cover behind the tab area only. |
| `Sync` | `true` | When the two parts have different blur, the copies line up so the picture runs straight across the seam. `false` fits each part on its own. |
| `Fit` | `"Crop"` | `"Crop"` fills the area and cuts off the edges, `"Fit"` shows all of it, `"Stretch"` squashes it. |
| `Elements` | `true` | Buttons, toggles, sliders and every other element show the same picture, lined up with the window. |
| `Gaps` | `false` | `true` puts each element's picture in its own rounded tile, with gaps between them. |
| `Playback` | auto | `"Frames"` or `"Video"`. See [How it plays](#how-it-plays). |
| `Video` | `false` | `true` when `Source` is an uploaded rbxassetid video. |
| `Callback` | | `function(ok, err)` once it has loaded or failed. |

Calling it again with only `Dim` changed fades the cover without loading anything, so a slider
can drive it. `Window:ClearBackground()` takes the background away.

### Tabs

```lua
local Visuals = Window:Tab({
	Title = "Visuals",
	Icon = "eye",
	Background = { Source = "https://tenor.com/view/...", Blur = 1, Dim = 0.35 },
})
Visuals:SetBackground(nil) -- remove it
```

It shows behind that tab's page while the tab is open, and fades in and out when you switch.
It takes `Source`, `Blur` (a number), `Dim` (default `0.35`), `Sync`, `Fit`, `Playback` and
`Callback`. With `Sync` on and the same link as the window, it lines up with the window's picture.

### Elements

With a window background, every element shows it unless you say otherwise. To give one element
a picture of its own, or none:

```lua
Section:Button({ Title = "Respawn", Background = "https://tenor.com/view/...", Callback = respawn })

Toggle:SetBackground(true)                            -- the window's GIF, lined up
Toggle:SetBackground({ Source = "...", Dim = 0.5 })   -- its own GIF
Toggle:SetBackground(false)                           -- no picture
```

An element's own picture takes `Source`, `Blur`, `Dim` (default `0.5`), `Fit`, `Sync` (`true`
lines it up with the window instead of fitting it to the row), `Gaps` (`false` fills the row
edge to edge), `Playback` and `Callback`.

### How it plays

Roblox can't show GIFs, so Pro plays them itself:

- **In a game** (where executors run), the GIF is downloaded once and its frames are put
  together into one image, which Pro steps through at the GIF's own speed. Doing this takes a
  second or two the first time. It runs in small slices, so the game doesn't stutter. The result
  is saved in `Bramble/media`, so the next run loads it straight away.
- **In Studio**, Tenor's video copy of the GIF plays instead, at full size. Roblox only plays
  videos saved on the computer while in Studio, which is why games use frames. Roblox also plays
  two videos at a time at most: the ones that matter most play and the rest hold still.

Tenor links use Tenor's small GIF copies, stretched to fit, which keeps that first step quick.
The blur is a smaller copy stretched further. Other GIF links are shrunk to 256 pixels across,
and a very long or very large GIF is refused with a message asking for its Tenor link.

Pictures stop moving while the window is hidden or their tab isn't open. Backgrounds need an
executor with `getcustomasset`, `writefile`, `readfile` and `isfile`.

`Bramble:PreloadBackground(link or table)` gets a background ready ahead of time (during a key
screen, say), so it shows at once later. It takes `Source`, `Blur`, `Playback` and `Callback`.

## Text colours

```lua
Window:SetTextColor(Color3.fromRGB(255, 236, 160))           -- titles
Window:SetTextColor("#FFECA0", "#C9BE8F")                    -- titles and descriptions
Visuals:SetTextColor({ Text = "#FFECA0", Desc = "#C9BE8F" }) -- one tab: its page, sidebar label and header
Window:SetTextColor(nil)                                     -- back to the theme's colours
```

`TextColor` and `DescColor` also work as options in `CreateWindow` and `Window:Tab`. Without a
description colour, descriptions use a softer shade of the text colour. The colours stay when
the theme changes.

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

**Sample packs** swap the click for a short recorded hit, played through the same notes, so
each sound keeps its shape and only the timbre changes: Wood, Glass, Bubble, Keys, Marimba,
Droplet, Kalimba and Felt.

```lua
Window:SetSoundPack("Kalimba")
```

The samples (about 60 KB in all) download the first time a sample pack is used and are saved to
`Bramble/sounds` in your executor's workspace, so later runs load them from disk. This needs an
executor with `writefile` and `getcustomasset`. Without those, or for the moment before the
download finishes, a sample pack plays the normal click instead, so nothing goes silent.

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
	Background = true,       -- GIF link, blur, where to blur, behind elements, no gaps, darken
	Watermark = { Text = "{title} · {fps} fps" }, -- used when the player turns the watermark on
})
```

Turn off any group with `false`. You can keep adding your own sections to the tab it returns,
and `Settings.Controls` gives you the built-in controls (`Theme`, `Accent`, `Font`,
`Transparency`, `Roundness`, `Scale`, `Shadow`, `SoundPack`, `Volume`, `Background`,
`BackgroundBlur`, `BackgroundBlurArea`, `BackgroundElements`, `BackgroundGaps`, `BackgroundDim`).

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

## AI

Pro can talk to an AI model with no setup: it comes with a key for
[Groq](https://groq.com), which runs the models. Requests go from the player's executor straight
to Groq, which needs `request` (or `http_request`); most executors have it.

**A whole tab in one line:**

```lua
Window:AITab({
	Title = "Assistant",                -- tab name
	Greeting = "Hi. Ask me about this script.",
	System = "You help players use My Script. Keep answers short.",
})
```

The chat fills the page and follows the window when it's resized. Pass `Height` to fix it.

**Or put a chat in any section:**

```lua
local Chat = Section:AIChat({
	Title = "Ask the AI",
	Desc = "Replies can be wrong.",
	Greeting = "Hi. What can I help with?",
	System = "You are a helpful assistant.",   -- instructions the model follows
	Placeholder = "Ask anything…",
	Height = 260,                              -- height of the message area
	MaxHistory = 16,                           -- messages it remembers
	Callback = function(reply, question) end,
})

Chat:Send("How do I hide the menu?")
Chat:Push("assistant", "Something you want shown as a reply")
Chat:Clear()
Chat:SetSystem("New instructions")
local history = Chat:GetHistory()           -- { { role, content }, ... }
```

Replies type themselves out, and `**bold**`, `` `code` ``, headings and bullet lists show as
formatting.

**From your own code** (these wait for the reply, so call them inside `task.spawn` if you don't
want your script to pause):

```lua
local reply, err = Bramble.AI:Ask("Give me a random pet name.")
if reply then
	print(reply)
else
	warn(err)
end

-- With a conversation and options
local reply = Bramble.AI:Chat({
	{ role = "user", content = "My name is Sam." },
	{ role = "assistant", content = "Hi Sam." },
	{ role = "user", content = "What's my name?" },
}, { System = "Answer in one word.", Temperature = 0.2, MaxTokens = 50 })

-- Without waiting
Bramble.AI:AskAsync("Say hi", function(reply, err) end)
```

| Setting | Default | |
| --- | --- | --- |
| `Bramble.AI.Model` | `"openai/gpt-oss-120b"` | Change with `Bramble.AI:SetModel(name)`. |
| `Bramble.AI.Fallbacks` | `gpt-oss-20b`, `qwen3.8-27b` | Used when the model is missing or overloaded. |
| `Bramble.AI.System` | short and helpful | Default instructions for every request. |
| `Bramble.AI.Cooldown` | `1` | Seconds between requests from one player. |
| `Bramble.AI.MaxTokens` | `800` | Longest reply. |

**Your own key.** To use your own Groq account instead (free keys at console.groq.com):

```lua
Bramble.AI:SetKey("gsk_...")
```
