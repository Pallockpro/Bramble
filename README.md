<p align="center">
  <img src="logo/banner.png" alt="Bramble UI" width="640">
</p>

<p align="center">
  A client-side interface library for Roblox, in one Luau file.<br>
  Tabs, sliders, toggles, dropdowns, keybinds, notifications, a key system and addons.
</p>

<p align="center">
  <a href="https://bramble.thyanime.me/"><b>Website</b></a> ·
  <a href="https://bramble.thyanime.me/docs/"><b>Docs</b></a> ·
  <a href="https://bramble.thyanime.me/#pricing"><b>Bramble Pro</b></a>
</p>

<p align="center">
  <img src="media/welcome.gif" alt="Bramble welcome screen" width="720">
</p>

## Features

- **One file, no assets.** Icons are drawn from frames, the font is Builder Sans, and sounds use
  the built-in Roblox UI click. Drop it in as a ModuleScript or load it with `loadstring`.
- **Window you can move and size.** Drag by the title bar, resize from the corner. It scales
  down on small screens and remembers where you put it.
- **Tabs with sidebar sections**, a sliding selection indicator, and your avatar, display name
  and @username at the bottom of the sidebar.
- **Elements:** Button, Toggle, Slider (type a value or drag), Dropdown (single or multi),
  Input, Keybind (press or hold), Paragraph, and a large Hero heading for welcome pages.
- **Key binds on anything:** players hover a toggle or button, click **Bind** and press a key.
  It then works even with the menu hidden. Hold mode is supported too.
- **Minimize into a pill:** hiding shrinks the window into a small pill at the top of the
  screen, and it grows back out of it. Players can change the show/hide key by clicking it
  next to their name.
- **Lazy tabs with skeleton loading:** a tab can build itself on first open, with shimmering
  placeholder rows until the data is ready.
- **Key system** with a **Free / Premium** badge in the title bar. Mark any tab or element
  `Premium = true` and it stays locked until a key unlocks it. Players can continue free, or
  you can hide that button and require a key, with free and premium keys. `DefaultTab` picks where the
  window lands afterwards, such as a "Welcome to my script" page.
- **Addons:** add your own tabs, element types, icons and themes. See [ADDONS.md](docs/ADDONS.md).
- **Themes:** Dark and Light, five accents or any Color3, and custom themes.
- **Welcome screen** with falling blackberries.
- **Notifications** and **dialogs**.
- **Motion** that respects the player's Reduce Motion setting.

<p align="center">
  <img src="media/window.jpg" alt="Bramble window" width="720">
</p>

## Quick start

**Option 1: loadstring (executors).** Put this at the top of your script. It downloads the
library from the website, runs it, and gives you `Bramble`:

```lua
local Bramble = loadstring(game:HttpGet("https://bramble.thyanime.me/bramble.luau"))()
```

**Option 2: ModuleScript (Studio).** Copy [`src/Bramble.luau`](src/Bramble.luau) into a
ModuleScript named `Bramble` in `ReplicatedStorage`, then in a LocalScript:

```lua
local Bramble = require(game.ReplicatedStorage.Bramble)
```

Then build a window:

```lua
local Window = Bramble:CreateWindow({
	Title = "My game",
	Subtitle = "v1.0",
	Welcome = true,
	DefaultTab = "Home",
})

local Home = Window:Tab({ Title = "Home", Icon = "home" })
Home:Hero({ Title = "Welcome, {name}", Desc = "Thanks for using my script." })

local Player = Window:Tab({ Title = "Player", Icon = "user" })
local Movement = Player:Section("Movement")

Movement:Slider({
	Title = "Walk speed",
	Min = 8, Max = 40, Default = 16,
	Callback = function(v)
		local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = v end
	end,
})

Movement:Toggle({
	Title = "Auto sprint",
	Keybind = "X",   -- optional; players can also bind their own key from the row
	Callback = function(on) print("auto sprint", on) end,
})

Bramble:Notify({ Title = "Loaded", Content = "Press RightShift to hide the menu.", Type = "Success" })
```

[`examples/Example.client.luau`](examples/Example.client.luau) is a full demo with every element,
the key system and both addons.

## Key system

<p align="center">
  <img src="media/key-screen.jpg" alt="Key screen" width="560">
</p>

```lua
local Window = Bramble:CreateWindow({
	Title = "My hub",
	KeySystem = {
		GetKeyLink = "https://your-site/get-key",
		Validate = function(key)
			-- check the key with your key service here
			return true, "Premium"   -- or: return false, "Key expired"
		end,
	},
})

Window:Tab({ Title = "Extras", Icon = "star", Premium = true })
```

The title bar shows **Free** or **Premium**. Locked tabs show a lock in the sidebar, and locked
rows show a Premium badge that reopens the key screen. Full details are in
[DOCS.md](docs/DOCS.md#key-system-and-premium).

## Addons

```lua
Window:Use(loadstring(game:HttpGet("https://bramble.thyanime.me/addons/Stats.luau"))())
```

| Addon | What it adds |
|---|---|
| [Stats](addons/Stats.luau) | A tab with live FPS, ping and player count |
| [Swatches](addons/Swatches.luau) | A colour-picker row: `Section:Swatches{ Colors = {...} }` |

To write your own, read [docs/ADDONS.md](docs/ADDONS.md).

## Bramble Pro

Pro is the paid edition: the same file and API, with more on top. Scripts written for the free
version run on Pro unchanged.

- Eight more themes (Midnight, Mocha, Forest, Ocean, Plum, OLED, Paper, Frost) and six more accents
- ColorPicker and Progress elements
- Saved configs with load on start, and a ready-made Settings tab in one line
- Fonts, corner roundness, transparency and interface size
- 56 more icons, 11 more sounds and 6 sound packs
- A draggable watermark with fps, ping and time

To buy it, join the [Discord](https://discord.gg/8Bc9jXXEFw) and open a ticket. You get a key,
and Pro launches from the same kind of loadstring with the key on a second line:

```lua
local Pro = loadstring(game:HttpGet("https://bramble.thyanime.me/pro.luau"))()
local Bramble = Pro("YOUR-KEY")
```

See
[docs/PRO.md](docs/PRO.md) or the [website](https://bramble.thyanime.me/#pricing) for
everything it adds. The free version stays free and complete.

## Docs

The docs are also on the [website](https://bramble.thyanime.me/docs/).

- [docs/DOCS.md](docs/DOCS.md): every window option, element, method, theme token and icon name
- [docs/ADDONS.md](docs/ADDONS.md): writing tabs, elements, icons and themes as addons
- [docs/PRO.md](docs/PRO.md): everything Bramble Pro adds

## Repo layout

```
src/Bramble.luau            the library
addons/                     optional addons
examples/                   demo LocalScript
docs/                       documentation
site/                       the website (Next.js, deployed to GitHub Pages)
logo/                       logo (SVG, PNG) and banner
assets/sounds/              UI sounds as .ogg, if you'd rather upload your own
media/                      screenshots, GIF and demo video
```

## License

MIT. See [LICENSE](LICENSE).
