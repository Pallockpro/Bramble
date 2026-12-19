--[[
	Bramble addon: Swatches
	Registers a new element type, so every Tab and Section gets :Swatches({...}).

		Window:Use(require(path.to.Swatches))
		Section:Swatches({
			Title = "Accent colour",
			Colors = { Color3.fromRGB(196, 82, 136), Color3.fromRGB(236, 160, 90) },
			Default = Color3.fromRGB(196, 82, 136),
			Callback = function(color) end,
		})
]]

local Swatches = {
	Name = "Swatches",
	Version = "1.0.0",
}

function Swatches.Init(window, options, Bramble)
	if Bramble.Elements and Bramble.Elements.Swatches then
		return
	end

	Bramble:Element("Swatches", function(section, cfg, kit)
		local row = kit.row(section, cfg)
		local el = kit.element(section, row, cfg)
		el.Type = "Swatches"

		local colors = cfg.Colors or {}
		local value = cfg.Value or cfg.Default
		el.Value = value

		local holder = kit.create("Frame", {
			Name = "Swatches",
			Size = UDim2.fromOffset(0, 26),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Parent = row.Main,
		}, { kit.list(Enum.FillDirection.Horizontal, 8, Enum.VerticalAlignment.Center) })

		local chips = {}

		local function paint(t)
			for _, chip in chips do
				local on = chip.Color == value
				kit.tween(chip.Ring, { Color = kit.color("Text"), Transparency = on and 0 or 1 }, t or 0.16)
				kit.tween(chip.Scale, { Scale = on and 1 or 0.86 }, t or 0.2)
			end
		end

		for i, color in colors do
			local button = kit.create("TextButton", {
				Name = "Swatch" .. i,
				Text = "",
				AutoButtonColor = false,
				Size = UDim2.fromOffset(22, 22),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				LayoutOrder = i,
				Parent = holder,
			}, { kit.corner(UDim.new(1, 0)) })
			local ring = kit.stroke(kit.color("Text"), 2, 1, "Outer")
			ring.Parent = button
			local scale = kit.create("UIScale", { Scale = 0.86, Parent = button })
			table.insert(chips, { Color = color, Ring = ring, Scale = scale })

			button.MouseEnter:Connect(function()
				if color ~= value then
					kit.tween(scale, { Scale = 0.94 }, 0.14)
				end
			end)
			button.MouseLeave:Connect(function()
				if color ~= value then
					kit.tween(scale, { Scale = 0.86 }, 0.18)
				end
			end)
			button.Activated:Connect(function()
				section.Window.Sound:Play("Click")
				el:Set(color)
			end)
		end

		section.Window:Paint(paint)

		function el:Set(color, silent)
			value = color
			el.Value = color
			paint()
			if not silent then
				kit.safeCall(cfg.Callback, color)
			end
		end

		function el:Get()
			return value
		end

		return el
	end)
end

return Swatches
