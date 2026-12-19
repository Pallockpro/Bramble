--[[
	Bramble addon: Stats
	Adds a tab with live frame rate, ping and player count.

		Window:Use(require(path.to.Stats), { Title = "Stats" })
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Stats = {
	Name = "Stats",
	Version = "1.0.0",
}

function Stats.Init(window, options, Bramble)
	local player = Players.LocalPlayer

	local tab = window:Tab({
		Title = options.Title or "Stats",
		Icon = options.Icon or "chart",
		Premium = options.Premium,
	})

	local live = tab:Section("Live")
	local fps = live:Paragraph({ Title = "Frame rate", Desc = "Measuring…", Icon = "monitor" })
	local ping = live:Paragraph({ Title = "Ping", Desc = "Measuring…", Icon = "zap" })
	local count = live:Paragraph({ Title = "Players in this server", Desc = "…", Icon = "users" })

	local frames, elapsed = 0, 0
	window:Connect(RunService.Heartbeat, function(dt)
		frames += 1
		elapsed += dt
		if elapsed < 0.5 then
			return
		end
		fps:SetDesc(string.format("%d fps", math.floor(frames / elapsed + 0.5)))
		local ok, seconds = pcall(function()
			return player:GetNetworkPing()
		end)
		ping:SetDesc(ok and string.format("%d ms", math.floor(seconds * 1000 + 0.5)) or "Unavailable")
		count:SetDesc(string.format("%d of %d", #Players:GetPlayers(), Players.MaxPlayers))
		frames, elapsed = 0, 0
	end)

	return { Tab = tab }
end

return Stats
