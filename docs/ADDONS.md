# Writing Bramble addons

An addon is a table with a `Name` and an `Init` function. A window loads it with `Window:Use`,
and from `Init` it can add tabs, register new element types, add icons and add themes. The two
addons in [`addons/`](../addons) are complete, working examples:

- [`Stats.luau`](../addons/Stats.luau) adds a tab with live FPS, ping and player count.
- [`Swatches.luau`](../addons/Swatches.luau) adds a new element type, `Section:Swatches{...}`.

## The shape of an addon

```lua
local MyAddon = {
	Name = "MyAddon",     -- used to stop the same addon loading twice in one window
	Version = "1.0.0",
}

function MyAddon.Init(window, options, Bramble)
	-- window:  the Window that called :Use
	-- options: the second argument to :Use (always a table)
	-- Bramble: the library, so the addon never has to require it
	local tab = window:Tab({ Title = options.Title or "My tab", Icon = "star" })
	-- ...
	return { Tab = tab }  -- whatever you return is what :Use returns
end

return MyAddon
```

Loading it:

```lua
local MyAddon = loadstring(game:HttpGet("https://your-site.com/MyAddon.luau"))()
local result = Window:Use(MyAddon, { Title = "Extras" })
```

If `Init` errors, Bramble prints a warning with the traceback and keeps running. Your addon
can't take the window down with it.

---

## Adding a tab

Use the same calls a script would. Pass `Premium` through if you want the host script to be
able to lock your tab:

```lua
function Stats.Init(window, options)
	local tab = window:Tab({
		Title = options.Title or "Stats",
		Icon = options.Icon or "chart",
		Premium = options.Premium,
	})
	local live = tab:Section("Live")
	local fps = live:Paragraph({ Title = "Frame rate", Desc = "Measuring…", Icon = "monitor" })

	-- window:Connect disconnects for you when the window is destroyed
	local frames, elapsed = 0, 0
	window:Connect(game:GetService("RunService").Heartbeat, function(dt)
		frames += 1
		elapsed += dt
		if elapsed >= 0.5 then
			fps:SetDesc(string.format("%d fps", frames / elapsed))
			frames, elapsed = 0, 0
		end
	end)

	return { Tab = tab }
end
```

---

### Tabs that load slowly

If your addon's tab needs data before it can show anything, build it in `Load` instead of
straight away. Bramble shows skeleton rows until `Load` returns:

```lua
function Leaderboard.Init(window, options)
	local tab = window:Tab({
		Title = "Leaderboard",
		Icon = "trophy",
		Load = function(tab)
			local rows = fetchTopPlayers()   -- may yield
			local top = tab:Section("Top players")
			for i, row in rows do
				top:Paragraph({ Title = i .. ". " .. row.name, Desc = row.score .. " points" })
			end
		end,
	})
	return { Tab = tab }
end
```

---

## Adding a new element type

`Bramble:Element(name, build)` adds a method called `name` to every Tab and Section, in every
window, including ones created later. Register it once, usually from your addon's `Init`:

```lua
Bramble:Element("Counter", function(section, cfg, kit)
	-- 1. A standard row: title, description, icon, divider, hover, and Premium locking
	local row = kit.row(section, cfg)

	-- 2. A standard element object: SetTitle / SetDesc / SetVisible / Destroy, plus Flag support
	local el = kit.element(section, row, cfg)
	local value = cfg.Default or 0

	-- 3. Your control, placed in row.Main (a horizontal list; your control sits on the right)
	local button = kit.create("TextButton", {
		Text = tostring(value),
		FontFace = kit.fonts.Medium,
		TextSize = 14,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(56, 30),
		LayoutOrder = 3,
		Parent = row.Main,
	}, { kit.corner(6) })

	-- 4. Colours come from theme tokens, so the control follows theme and accent changes
	section.Window:Bind(button, { BackgroundColor3 = "Control", TextColor3 = "Text" })

	button.Activated:Connect(function()
		section.Window.Sound:Play("Click")
		el:Set(value + 1)
	end)

	-- 5. Set / Get, with the same `silent` convention as the built-in elements
	function el:Set(v, silent)
		value = v
		button.Text = tostring(v)
		if not silent then
			kit.safeCall(cfg.Callback, v)
		end
	end
	function el:Get()
		return value
	end

	return el
end)

-- Now any section can use it:
Section:Counter({ Title = "Coins", Default = 3, Flag = "Coins", Callback = print })
```

Because it goes through `kit.row`, `Premium = true` locks your element on the Free tier with no
extra work, and `Flag` registers it in `Window.Flags`.

To let players bind a key to it, add one line before `return el`:

```lua
	kit.keybind(section, row, el, cfg, button, function()
		el:Set(value + 1)
	end)
```

Names used by Bramble itself (`Section`, `Space`, `Select` and anything starting with `_`) are
reserved.

### What `kit.row` gives you

`kit.row(section, cfg, opts)` returns a table:

| Field | |
|---|---|
| `Row` | The row frame (full width, height grows with content) |
| `Main` | Horizontal list holding the icon, the text stack and your control. Use `LayoutOrder = 3` or higher |
| `Stack` | Vertical list with the title and description |
| `Title`, `Desc` | The text labels |
| `Hit`, `OnHover`, `OnPress` | Only with `opts.Interactive = true`: a full-row button and hover/press hooks |

For something that should sit under the title instead of to its right (like the slider track),
parent it to `Row` and give it a `LayoutOrder` after `Main`.

### The kit

`Bramble.Kit` (also passed to `build` as `kit`) holds the helpers the built-in elements use:

| Helper | |
|---|---|
| `kit.create(class, props, children)` | `Instance.new` with properties and children |
| `kit.corner(radius)` | `UICorner`; a number or a UDim |
| `kit.stroke(color, thickness, transparency, position)` | `UIStroke`; position `"Inner"`, `"Center"` or `"Outer"` |
| `kit.pad(left, right, top, bottom)` | `UIPadding` |
| `kit.list(direction, gap, vAlign, hAlign)` | `UIListLayout` |
| `kit.label(props)` | `TextLabel` with Bramble's font and defaults |
| `kit.tween(inst, props, time, style, direction)` | Tween that respects Reduce Motion. Returns nil if instant |
| `kit.onDone(tween, fn)` | Runs `fn` when the tween completes (or right away if it was instant) |
| `kit.glyph(name, size, color)` | Icon: `{ Frame, SetColor(color, time) }` |
| `kit.color(token)` | Current colour for a theme token (`"Surface"`, `"Accent"`, `"Text"`…) |
| `kit.fonts` | `Regular`, `Medium`, `SemiBold`, `Bold`, `Mono` |
| `kit.safeCall(fn, ...)` | Calls a user callback in its own thread; errors are printed, never thrown |
| `kit.isPress(input)` / `kit.isMove(input)` | Mouse-or-touch checks |
| `kit.keyName(keycode)` | Short display name for a key |
| `kit.keybind(section, row, el, cfg, control, trigger)` | Gives your element the same key binds as toggles and buttons: a Bind chip placed before `control`, `cfg.Keybind` / `KeyMode` / `Bindable` / `KeyChanged`, `el:SetKey` / `el:GetKey`. `trigger(down, isHold)` runs when the key is pressed (and released, in Hold mode) |

### Window helpers for addons

| Method | |
|---|---|
| `window:Bind(inst, { Prop = "Token" })` | Keeps properties in sync with theme tokens |
| `window:Paint(function(t) end)` | Runs now and again on every theme/accent change. `t` is the fade time |
| `window:Connect(signal, fn)` | Connection cleaned up when the window is destroyed |
| `window:Animate(key, function(dt) return done end)` | Per-frame step; return `true` to stop. Same key replaces the old one |
| `window:SetToggleKey(key)` / `window.ToggleKey` | The show/hide key |
| `window.Sound:Play(kind, pitch)` | Play a UI sound: `Click`, `ToggleOn`, `ToggleOff`, `Tab`, `Tick`, `Notify`, `Error` |
| `window.IsPremium`, `window.Tier` | Current tier, if you want to gate something yourself |

### Hooks

`Bramble.Hooks.Recolor = function(obj, color) return color end` is called for every text colour
Bramble paints, with the object and the colour it was about to use. Return a different colour to
change it. Bramble Pro's text colours use this hook, so leave it alone if you run Pro.

---

## Icons

Icons are drawn on a 24×24 grid from these primitives:

| Primitive | Arguments |
|---|---|
| `{ "line", x1, y1, x2, y2 }` | A stroke between two points |
| `{ "ring", cx, cy, r }` | Circle outline |
| `{ "dot", cx, cy, r }` | Filled circle |
| `{ "rect", x, y, w, h, radius }` | Rectangle outline |
| `{ "poly", { x1, y1, x2, y2, ... } }` | Connected strokes through the points (note the inner table) |
| `{ "arc", cx, cy, r, x1, y1, x2, y2 }` | The part of a ring inside the box `x1,y1`–`x2,y2` |

```lua
Bramble:Icon("diamond", {
	{ "poly", { 12, 3, 21, 12, 12, 21, 3, 12, 12, 3 } },
})

Window:Tab({ Title = "Shop", Icon = "diamond" })
```

Look at the `Glyphs` table near the top of `src/Bramble.luau` for more examples. An image id
works anywhere an icon name does, if you'd rather use artwork.

---

## Themes

```lua
Bramble:Theme("Forest", {
	Inherit = "Dark",
	Base = Color3.fromRGB(16, 20, 17),
	Content = Color3.fromRGB(22, 27, 23),
	Surface = Color3.fromRGB(29, 35, 30),
})
Bramble:SetTheme("Forest")
```

Tokens you leave out are copied from `Inherit`. See [DOCS.md](DOCS.md#theming) for the token list.

---

## Checklist for a good addon

- Read every colour through `kit.color`, `window:Bind` or `window:Paint`, never a fixed Color3,
  so it works in Light theme and with any accent.
- Use `window:Connect` for anything that fires repeatedly, so nothing leaks after `Destroy`.
- Call user callbacks with `kit.safeCall`.
- Accept `options` for anything a user might want to rename (tab title, icon, Premium).
- Return something useful from `Init` (the tab, or a small API) so scripts can reach it.
