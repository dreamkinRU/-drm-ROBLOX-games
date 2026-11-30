local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))

task.spawn(function()
	while true do
		local delay = math.random(60, 120)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "Золотой ливень"
		task.wait(delay)
		local dur = 15
		for _, p in Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.Frenzy = os.time() + dur
			end
			Core.Notify(p, "ЗОЛОТОЙ ЛИВЕНЬ! x10 на " .. dur .. " сек!")
		end
		task.wait(dur)
		for _, p in Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.Frenzy = nil end
		end
	end
end)
