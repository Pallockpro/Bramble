# Bramble UI — Documentation

Bramble is a single-file Luau UI library for Roblox. Everything runs on the client: one
`loadstring`, no image assets, no server code. Icons are drawn from
frames, the font is Builder Sans, and the sounds use the built-in Roblox UI click.

- [Loading Bramble](#loading-bramble)
- [How it fits together](#how-it-fits-together)
- [Window](#window)
- [Tabs and sections](#tabs-and-sections)
- [Elements](#elements)
- [Key binds](#key-binds)
- [Hiding, minimizing and the menu key](#hiding-minimizing-and-the-menu-key)
- [Welcome page and default tab](#welcome-page-and-default-tab)
- [Lazy tabs and skeleton loading](#lazy-tabs-and-skeleton-loading)
- [Key system and Premium](#key-system-and-premium)
- [Notifications and dialogs](#notifications-and-dialogs)
- [Theming](#theming)
- [Flags](#flags)
- [Icons](#icons)
- [Sounds](#sounds)
- [Motion and accessibility](#motion-and-accessibility)

Writing your own tabs or elements? See [ADDONS.md](ADDONS.md).

---

## Loading Bramble

Put this line at the top of your script and run the script in your executor:

```lua
local Bramble = loadstring(game:HttpGet("https://bramble.thyanime.me/bramble.luau"))()
```

`game:HttpGet` downloads the library from the website, `loadstring` turns the text into a
function, and the `()` at the end runs it. What comes back is `Bramble`, which you build
windows from:

```lua
local Window = Bramble:CreateWindow({ Title = "My Script" })
local Main = Window:Tab({ Title = "Main", Icon = "home" })
Main:Section("Player"):Toggle({ Title = "Auto sprint", Callback = function(on) end })
```

Everything runs on the client; nothing is installed or saved. In executors that have `gethui()`
(Potassium and most others) the window goes there, out of reach of the game's own scripts.
Running the script again replaces the old window. **Bramble Pro** launches the same way, with
a second line for your key: see [Loading Pro](PRO.md#loading-pro).

The website always serves the latest release.

Addons load the same way. Each addon file returns a table, so you can pass the result straight
to `Window:Use`:

```lua
local Stats = loadstring(game:HttpGet("https://bramble.thyanime.me/addons/Stats.luau"))()
Window:Use(Stats)
```

---

## How it fits together

```
Bramble                      -- the library
└─ Window                    -- Bramble:CreateWindow{...}
   ├─ Window:Section("Game") -- optional header in the sidebar
   └─ Tab                    -- Window:Tab{ Title, Icon }
      └─ Section             -- Tab:Section("Movement")
         └─ Elements         -- Section:Toggle{...}, Section:Slider{...}, ...
```

Elements can also be added straight to a Tab (`Tab:Toggle{...}`); they go into an untitled
section. Every element call returns an element object with `:Set`, `:Get`, `:SetTitle`,
`:SetDesc`, `:SetVisible` and `:Destroy`.

A minimal window:

```lua
local Window = Bramble:CreateWindow({ Title = "My game" })

local Main = Window:Tab({ Title = "Main", Icon = "home" })
local General = Main:Section("General")

General:Toggle({
	Title = "Music",
	Default = true,
	Callback = function(on)
		print("music", on)
	end,
})
```

---

## Window

```lua
local Window = Bramble:CreateWindow(config)
```

| Key | Type | Default | What it does |
|---|---|---|---|
| `Title` | string | `"Bramble"` | Title bar text |
| `Subtitle` | string | — | Small muted text after the title (a version, say) |
| `Icon` | string / number | `"bramble"` | Title bar icon: a glyph name, or an image id |
| `Size` | Vector2 / UDim2 | `720×480` | Starting size |
| `MinSize` | Vector2 | `560×380` | Smallest size the resize grip allows |
| `SidebarWidth` | number | `214` | Sidebar width in pixels |
| `ToggleKey` | KeyCode / string | `RightShift` | Shows/hides the window. Players can change it; see [the menu key](#hiding-minimizing-and-the-menu-key). `Enum.KeyCode.Unknown` turns it off |
| `DefaultTab` | string / number / Tab | first tab | Tab the window opens on, after the welcome and key screens. See [Welcome page](#welcome-page-and-default-tab) |
| `Theme` | string | `"Dark"` | `"Dark"`, `"Light"`, or a theme you registered |
| `Accent` | string / Color3 | `"Bramble"` | Accent name (`Bramble`, `Apricot`, `Moss`, `Tide`, `Bone`) or any Color3 |
| `Resizable` | bool | `true` | Shows the resize grip in the bottom-right corner |
| `Shadow` | bool | `true` | The soft shadow around the window. Players can turn it off with a [shadow toggle](#toggle) |
| `ReplaceOld` | bool | `true` | Running the script again closes the window it opened last time (same `Title`) instead of leaving two |
| `Scale` | number | auto | Fixed UI scale. Leave it out to scale with the screen |
| `Profile` | false / table | your avatar | `false` hides it. A table can override `UserId`, `DisplayName`, `Name` |
| `Welcome` | true / table | — | Shows the falling-berry welcome screen first. See below |
| `KeySystem` | table | — | Key screen and Free/Premium tiers. See [Key system](#key-system-and-premium) |
| `Tier` | string | — | Starting tier without a key screen, e.g. `"Free"` |
| `ConfirmClose` | bool | `true` | Ask before closing |
| `RestoreButton` | bool | `true` | Shows a small pill at the top of the screen when the window is hidden. The window minimizes into it and grows back out of it. `false` fades in place instead |
| `KeybindChips` | bool | `true` | Shows the "Bind" chip on toggles and buttons so players can set their own keys. See [Key binds](#key-binds) |
| `KeybindToasts` | bool | `true` | When a bound toggle is pressed with the menu hidden, show a small "On/Off" toast |
| `Sounds` | bool | `true` | UI sounds on or off |
| `SoundVolume` | number | `1` | 0–1 |
| `SoundIds` | table | — | Swap the sound for any kind, e.g. `{ Click = "rbxassetid://..." }` |
| `RespectReducedMotion` | bool | `true` | Follows Roblox's Reduce Motion setting |
| `Visible` | bool | `true` | Open straight away |
| `Parent` | Instance | PlayerGui | Where the ScreenGui goes |
| `DisplayOrder` | number | `50` | ScreenGui DisplayOrder |
| `OnClose` | function | — | Called after the window is closed |
| `OnTabChanged` | function(title) | — | Called when the selected tab changes |
| `OnTierChanged` | function(tier) | — | Called when the tier changes |
| `OnToggleKeyChanged` | function(key) | — | Called when the show/hide key changes (from code or by the player) |
| `OnShadowChanged` | function(on) | — | Called when the window shadow is turned on or off |

**Welcome screen** (`Welcome = { ... }`): `Title`, `Subtitle`, `ButtonText`, `Icon`,
`Background` (a Color3), `Duration` (seconds before it closes on its own; leave it out to wait
for the button).

The window can be dragged by its title bar and resized from the grip in the bottom-right
corner. It stays inside the screen and keeps its place when the screen size changes.

### Window methods

| Method | |
|---|---|
| `Window:Tab(config)` | Adds a tab. See below |
| `Window:Section(title)` | Adds a header to the sidebar; tabs after it sit under it |
| `Window:SelectTab(tab)` | Switches to a tab |
| `Window:Show()` / `:Hide()` / `:Toggle()` / `:SetVisible(bool)` | |
| `Window:SetTitle(text)` | |
| `Window:SetToggleKey(key)` | Changes the show/hide key everywhere it's shown |
| `Window:SetShadow(bool)` | Turns the shadow around the window on or off. Read it from `Window.ShadowOn` |
| `Window:SetTheme(name)` / `:SetAccent(accent)` | Same as the `Bramble:` versions |
| `Window:Notify(config)` | Toast. See below |
| `Window:Dialog(config)` | Modal dialog. See below |
| `Window:Confirm(config)` | Go back / Continue question. See [Confirm](#confirm) |
| `Window:SetTier(tier)` / `:GetTier()` | `"Free"`, `"Premium"`, or your own name |
| `Window:PromptKey()` | Opens the key screen again |
| `Window:Use(addon, options)` | Loads an addon. See [ADDONS.md](ADDONS.md) |
| `Window:Destroy()` | Removes everything and disconnects all events |

`Window.Flags`, `Window.Tabs`, `Window.Active`, `Window.Tier`, `Window.IsPremium` and
`Window.Key` (the key that was accepted) are readable fields.

---

## Tabs and sections

```lua
local Combat = Window:Tab({
	Title = "Combat",
	Icon = "sword",
	Premium = false,      -- true locks the whole tab on the Free tier
	LockedText = nil,     -- text on the locked tab page
	Default = false,      -- true: the window opens on this tab
	Load = nil,           -- function(tab): build the content the first time it's opened
})

local Aim = Combat:Section("Aim")   -- titled group of rows
Combat:Space(16)                    -- vertical gap
Combat:Hero({ Title = "...", Desc = "..." })  -- large heading block (see Welcome page)
Combat:Select()                     -- switch to this tab
Combat:SetLoading(true)             -- show skeleton rows until SetLoading(false)
```

`Section:SetVisible(bool)` hides a whole section.

Switching tabs fades the old page out, then wipes the new one in from the direction the
selection moved in the sidebar, with the header sliding the same way.

---

## Elements

Every element takes these common keys:

| Key | |
|---|---|
| `Title` | Row title |
| `Desc` | Smaller second line |
| `Icon` | Glyph name or image id on the left |
| `Flag` | Registers the element in `Window.Flags[Flag]` |
| `Premium` | `true` locks the row on the Free tier |
| `Callback` | Called with the new value |
| `Keybind` | Toggles and Buttons only: a key that flips the toggle / presses the button. See [Key binds](#key-binds) |
| `Confirm` | Buttons, Toggles and Dropdowns: ask before it happens. See [Confirm](#confirm) |

and return an element with `:SetTitle(text)`, `:SetDesc(text)`, `:SetVisible(bool)`,
`:Destroy()`, plus the methods below.

### Paragraph
Text only.
```lua
Section:Paragraph({ Title = "Heads up", Desc = "Changes save when you leave." })
```

### Button
```lua
Section:Button({
	Title = "Respawn",
	Desc = "Puts you back at spawn.",
	Icon = "pin",
	ButtonText = "Respawn",  -- optional: shows an inline button instead of a whole clickable row
	Style = "Primary",       -- "Primary" | "Secondary" | "Danger" (inline button only)
	Callback = function() end,
})
```
Methods: `:Fire()`, `:SetButtonText(text)`. Add `Confirm = true` to ask first, see [Confirm](#confirm).

### Toggle
```lua
local t = Section:Toggle({ Title = "Auto sprint", Default = false, Callback = function(on) end })
t:Set(true)          -- fires Callback
t:Set(false, true)   -- silent: no Callback
t:Get()
```
`FireOnStart = true` calls the callback once with the default value.

Add `WindowShadow = true` to make a Toggle switch the window's shadow. It starts in the current
state, calls `Window:SetShadow`, and stays in sync when the shadow is changed anywhere else:

```lua
Settings:Section("Menu"):Toggle({ Title = "Window shadow", WindowShadow = true })
```

### Slider
```lua
Section:Slider({
	Title = "Walk speed",
	Min = 8, Max = 40, Default = 16,
	Step = 1,            -- or Increment
	Decimals = 0,
	Suffix = " studs",
	Callback = function(v) end,
})
```
The value box is editable: click the number and type. Methods: `:Set`, `:Get`,
`:SetRange(min, max)`.

### Dropdown
```lua
Section:Dropdown({
	Title = "Crosshair",
	Values = { "Dot", "Cross", "Circle" },  -- or Options
	Default = "Dot",
	Multi = false,         -- true: Default/Value is a list, Callback gets a list
	AllowNone = false,
	Placeholder = "Select…",
	MaxVisible = 6,
	Callback = function(value) end,
})
```
Methods: `:Set`, `:Get`, `:Refresh(newValues, keepSelection)`, `:Open()`, `:Close()`.

### Input
```lua
Section:Input({
	Title = "Message",
	Placeholder = "Type here",
	Numeric = false,       -- only numbers
	Live = false,          -- true: Callback on every keystroke, not just on Enter/blur
	ClearOnFocus = false,
	Callback = function(text) end,
})
```

### Keybind
```lua
Section:Keybind({
	Title = "Sprint",
	Default = Enum.KeyCode.LeftShift,   -- or "LeftShift"
	Mode = "Hold",                     -- "Press": Callback() on press. "Hold": Callback(true/false)
	Changed = function(newKey) end,    -- when the user rebinds it
	Callback = function(held) end,
})
```
Click the key chip, then press a key. Escape cancels; Backspace clears.

Add `MenuKey = true` to make a Keybind control the window's show/hide key. It shows the current
key, changing it calls `Window:SetToggleKey`, and it stays in sync when the key is changed
anywhere else:

```lua
Settings:Section("Menu"):Keybind({ Title = "Show or hide menu", MenuKey = true })
```

---

## Key binds

Any Toggle or Button can be driven by a key, even while the menu is hidden.

```lua
Movement:Toggle({
	Title = "Auto sprint",
	Keybind = "X",              -- preset key (KeyCode or name); leave out for none
	KeyMode = "Toggle",         -- "Toggle": each press flips it. "Hold": on only while held
	Bindable = true,            -- false hides the Bind chip for this row
	KeyChanged = function(key) end,  -- the player picked a new key (nil when cleared)
	Callback = function(on) end,
})

Spawn:Button({ Title = "Respawn", Keybind = "B", Callback = respawn })
```

**Players can bind their own keys.** Hovering a toggle or button shows a small **Bind** chip
next to its control. Click it, press a key, done. Escape cancels and Backspace clears the bind.
Bound keys stay visible on the chip, and the chip flashes when its key is pressed. The menu's
own show/hide key can't be taken.

- When the menu is hidden and a bound toggle is pressed, a short "On/Off" toast confirms it
  (`KeybindToasts = false` turns that off).
- Bound keys don't fire while the player is typing in chat or a text box, during the key
  screen, while another key is being picked, or when the row is locked to Premium.
- From code: `el:SetKey("F")`, `el:SetKey(nil)`, `el:GetKey()`. `el.Key` is the current key,
  which is handy for saving.
- `KeybindChips = false` in the window config hides every Bind chip (preset `Keybind`s still work).

---

## Hiding, minimizing and the menu key

The **minimize** button in the title bar and the show/hide key (RightShift by default) both
hide the window. It shrinks and travels up into a small restore pill at the top of the screen;
clicking the pill or pressing the key again grows it back out of the pill. With
`RestoreButton = false` it fades in place instead.

Players can change the show/hide key in two places:

- **Click the key chip** next to their name at the bottom of the sidebar, then press a key.
  Escape cancels.
- A **Keybind with `MenuKey = true`**, usually on a Settings tab (see above).

From code, `Window:SetToggleKey("M")` changes it. Every place the key is shown (the profile
chip, the restore pill, MenuKey keybinds) updates, and `OnToggleKeyChanged` is called.

```lua
Window:Hide()        -- minimize
Window:Show()         -- restore
Window:Toggle()
Window:SetToggleKey(Enum.KeyCode.M)
```

---

## Welcome page and default tab

Use `DefaultTab` to choose where the window opens. It applies after the welcome screen and the
key screen, whatever the tier, so it's the natural place for a "Welcome to my script" page:

```lua
local Window = Bramble:CreateWindow({
	Title = "My script",
	KeySystem = { ... },
	DefaultTab = "Home",   -- a tab title, an index, or the tab object
})

local Home = Window:Tab({ Title = "Home", Icon = "home" })   -- or { ..., Default = true }
Home:Hero({
	Icon = "bramble",
	Title = "Welcome to my script, {name}",
	Desc = "You're on <b>{tier}</b>. Press RightShift to hide this menu.",
})
Home:Section("News"):Paragraph({ Title = "v1.2", Desc = "Added auto sprint." })
```

`Tab:Hero` draws a large heading block: an optional icon, a big title and a description
(rich text allowed). `{name}` becomes the player's display name and `{tier}` the current tier.
Both update by themselves, so the text changes when a key unlocks Premium. It returns an object
with `:SetTitle(text)` and `:SetDesc(text)`.

---

## Lazy tabs and skeleton loading

Give a tab a `Load` function and its content is built the first time the player opens it:

```lua
Window:Tab({
	Title = "Server",
	Icon = "monitor",
	Load = function(tab)
		local data = fetchServerInfo()   -- can yield: HTTP requests, waiting for data...
		tab:Section("This server"):Paragraph({ Title = "Players", Desc = data.players })
	end,
})
```

While `Load` is running, the tab shows **skeleton rows**: grey placeholder rows in the
same layout as real ones, with a soft shimmer. When `Load` returns, they wipe away to the real
content. If `Load` finishes without yielding, no skeleton is shown at all. If it errors, the
error is printed and the tab shows whatever was built.

For data you refresh yourself, toggle it by hand:

```lua
Stats:SetLoading(true)
-- ...rebuild or update rows...
Stats:SetLoading(false)
```

With Reduce Motion on, the skeleton stays still instead of shimmering.

---

## Key system and Premium

Add `KeySystem` to the window config to show a key screen before the window opens (after
the welcome screen, if you have one). The title bar then shows a **Free** or **Premium**
badge, and anything marked `Premium = true` stays locked until a key gives a Premium tier.

```lua
local Window = Bramble:CreateWindow({
	Title = "My hub",
	KeySystem = {
		Title = "Enter your key",
		Note = "Free unlocks the basics. A Premium key unlocks everything.",
		GetKeyLink = "https://your-site/get-key",  -- shown when "Get key" is pressed, ready to copy
		FreeButton = true,                        -- false hides "Continue free" (key required)
		Key = nil,                                -- a saved key: checked straight away

		-- Return ok, tierOrMessage. Can yield (HTTP requests are fine).
		Validate = function(key)
			-- check the key with your key provider here
			return false, "That key isn't valid."
		end,

		OnSuccess = function(key, tier) end,
		OnFail = function(key, message) end,
		OnGetKey = function(link) end,            -- e.g. copy the link with your own clipboard function
	},
})
```

**What `Validate` returns**

| Return | Result |
|---|---|
| `true` | Unlocked as `"Premium"` |
| `true, "Premium"` / `true, "Lifetime"` | Unlocked with that tier name (anything but `"Free"` counts as premium) |
| `true, "Free"` | A valid free key: the window opens on the Free tier |
| `false, "Key expired"` | Stays on the screen and shows the message in red |
| an error | Shows "Couldn't check the key right now" and logs the error |

For quick tests you can skip `Validate` and list keys. A plain list makes every key Premium;
a map gives each key its own tier:

```lua
Keys = { "TEST-KEY" }                                          -- all Premium
Keys = { ["FREE-TEST"] = "Free", ["PRO-TEST"] = "Premium" }    -- per key
```

**Free keys and premium keys (key required)**

Some key services, such as Panda Auth, give out both free keys and premium keys. To make
everyone enter a key, hide the free button with `FreeButton = false`. The screen then shows
only **Get key** and **Unlock**, and the note reads "Paste your key to continue." unless you
set your own `Note`. Return the key's tier from `Validate`:

```lua
KeySystem = {
	FreeButton = false,
	GetKeyLink = "https://your-site/get-key",
	Validate = function(key)
		local info = checkWithYourProvider(key)   -- your HTTP call
		if not info.valid then
			return false, "That key isn't valid."
		end
		return true, info.premium and "Premium" or "Free"
	end,
}
```

Free-key players can still upgrade later: the **Enter key** button on any locked tab or row
opens the key screen again, this time with a **Not now** button.

`AllowFree = false` (the older name) does the same as `FreeButton = false`.

When the key screen closes, the window opens on `DefaultTab` (see
[Welcome page](#welcome-page-and-default-tab)) whether the player unlocked Premium or chose Free.

The key screen gives feedback as it goes: a spinner in the Unlock button while `Validate` runs,
a short shake and a red edge on the field for a wrong key, and a check mark and green edge for a
good one.

**Locking things**

```lua
Window:Tab({ Title = "Extras", Icon = "star", Premium = true })      -- whole tab
Section:Toggle({ Title = "Double jump", Premium = true })            -- one row
Window:Use(Stats, { Premium = true })                               -- an addon that passes it on
```

A locked tab shows a lock in the sidebar and a "Premium tab" page with an **Enter key** button.
A locked row is dimmed with a **Premium** badge; clicking it opens the key screen again.
`Window:SetTier("Premium")` unlocks everything immediately. `Window.IsPremium` tells you the
current state from your own code.

**Hooking up a key service.** `Validate` is where your provider's check goes, such as a
Panda Auth key check. Call their API there and return `true, "Premium"` when the key is good.
Keep in mind that a check that only runs on the client can be edited out by anyone who
changes the script, so treat it as a gate for the UI, not as protection for anything valuable.
In a normal Roblox game, a LocalScript can't make HTTP requests; do the check on the server
through a RemoteFunction and call that from `Validate`.

---

## Notifications and dialogs

```lua
Bramble:Notify({
	Title = "Saved",
	Content = "Your settings were saved.",   -- or Desc
	Type = "Success",                        -- "Info" | "Success" | "Warning" | "Error"
	Duration = 4,
	Icon = "check-circle",                   -- optional override
})
```
Toasts stack in the bottom-right corner. Hovering one pauses its timer.

```lua
Window:Dialog({
	Title = "Reset everything?",
	Content = "This puts every setting back to its default.",
	Buttons = {
		{ Title = "Cancel" },
		{ Title = "Reset", Style = "Danger", Callback = function() end },
	},
})
```
`Style` is `"Primary"`, `"Secondary"` or `"Danger"`. Any button closes the dialog.

### Confirm

A question with **Go back** and **Continue**, for anything you want to double-check first.
You choose the title, the description and the button text.

```lua
Window:Confirm({
	Title = "Teleport to the boss?",
	Desc = "You'll leave your current area.",   -- or Content
	Continue = "Teleport",                     -- default "Continue"
	Back = "Stay here",                        -- default "Go back"
	Danger = false,                            -- true makes Continue red
	Callback = function(ok)
		if ok then
			-- teleport
		end
	end,
})
```

Without a `Callback` it waits for the answer and returns `true` or `false`:

```lua
if Window:Confirm({ Title = "Reset all settings?", Desc = "This can't be undone.", Danger = true }) then
	-- reset
end
```

`OnContinue` and `OnBack` are also called if you set them. If the window is hidden, it opens so
the question can be seen.

**On elements.** Add `Confirm` to a Button, Toggle or Dropdown and it asks before running the
callback. If the player picks Go back, nothing changes.

```lua
-- Title becomes "Server hop?"
Section:Button({ Title = "Server hop", Confirm = true, Callback = function() end })

-- A string is the description
Section:Button({ Title = "Reset settings", Confirm = "Puts every setting back to its default.", Callback = reset })

-- A table sets everything; When = "On" asks only before turning it on ("Off", or "Both" by default)
Section:Toggle({
	Title = "Auto farm",
	Confirm = { Title = "Start auto farm?", Desc = "It keeps running until you turn it off.", Continue = "Start", When = "On" },
	Callback = function(on) end,
})

-- Asks "Mode: Rage?" before switching
Section:Dropdown({ Title = "Mode", Values = { "Legit", "Rage" }, Confirm = true, Callback = function(v) end })
```

A Toggle's or Button's key bind asks the same question (a hold-to-use bind doesn't). `:Set()` and
`:Fire()` from your own code never ask.

---

## Theming

```lua
Bramble:SetTheme("Light")                      -- "Dark" | "Light" | your own
Bramble:SetAccent("Moss")                      -- a named accent
Bramble:SetAccent(Color3.fromRGB(90, 140, 220))  -- or any colour
```

Text on accent-coloured buttons switches between dark and light automatically, so any accent
stays readable. Every open window repaints with a short cross-fade.

Register your own theme by overriding some tokens; the rest are copied from `Inherit`:

```lua
Bramble:Theme("Midnight", {
	Inherit = "Dark",
	Base = Color3.fromRGB(12, 13, 18),
	Content = Color3.fromRGB(20, 21, 28),
})
Bramble:SetTheme("Midnight")
```

Theme tokens (Color3 unless noted): `Base` (window and sidebar), `Content` (panel), `Surface`
(rows), `SurfaceHover`, `SurfacePress`, `Control`, `ControlHover`, `NavHover`, `NavActive`,
`Thumb`, `Stroke`, `StrokeStrong`, `Text`, `SubText`, `Muted`, `Overlay`, `Success`, `Warning`,
`Danger`, and `ShadowStrength` (a number). The accent adds `Accent`,
`AccentHover`, `AccentPress` and `OnAccent`.

---

## Flags

Give an element a `Flag` and it shows up in `Window.Flags`:

```lua
Section:Slider({ Title = "FOV", Min = 50, Max = 120, Default = 70, Flag = "FOV" })

print(Window.Flags.FOV:Get())
Window.Flags.FOV:Set(90)
```

That makes saving easy. Collect `:Get()` from every flag and store the result however you like.

---

## Icons

Pass a glyph name anywhere an `Icon` is accepted:

`bramble home user users settings sliders eye eye-off bell star heart shield sword zap search x
minus plus check chevron-right chevron-left chevron-down chevron-up info alert check-circle
x-circle palette volume music crosshair target box layers flag lock sun code folder clock cursor
keyboard monitor gamepad compass map pin trophy chart coin camera message list grid trash
download upload copy arrow-right external menu more square dot`

Or pass an image: `Icon = "rbxassetid://123456"` or `Icon = 123456`. To add your own glyphs, see
[ADDONS.md](ADDONS.md#icons).

---

## Sounds

Each interaction plays the built-in Roblox UI click at a different pitch, so nothing needs to
be uploaded. Kinds: `Click`, `ToggleOn`, `ToggleOff`, `Tab`, `Tick` (slider steps), `Open`,
`Close`, `Notify`, `Error`.

Swap any of them for your own uploaded audio:

```lua
Bramble:CreateWindow({ SoundIds = { Click = "rbxassetid://...", Notify = "rbxassetid://..." } })
```

`assets/sounds/` in this repo has matching `.ogg` files you can upload to Roblox if you want
the same sounds as uploaded assets.

---

## Motion and accessibility

- Motion uses short Quint/Quad easing with no bounce. Things fade and move once; the only
  loops are the welcome screen berries, the key-check spinner and the skeleton shimmer.
- When the player turns on **Reduce Motion** in Roblox settings, Bramble skips animations and
  just shows the end state (no shake on a wrong key, no skeleton shimmer). Set `RespectReducedMotion = false` to ignore it.
- The window scales down on small screens so it always fits.
