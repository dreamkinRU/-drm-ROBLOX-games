local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Core = require(RS:WaitForChild("Core"))

local DAY = 86400

Players.PlayerAdded:Connect(function(p)
	local d = Core.Data[p.UserId]
	if not d then return end
	d.Extra = d.Extra or {}
	local now = os.time()
	local last = d.Extra.LastDaily or 0
	if now - last >= DAY then
		local streak = (now - last < 2 * DAY) and ((d.Extra.Streak or 0) + 1) or 1
		d.Extra.LastDaily = now
		d.Extra.Streak = streak
		local reward = 50 * streak * (d.Extra.X2 and 2 or 1)
		if streak % 7 == 0 then
			reward *= 7
			Core.Notify(p, string.format("НЕДЕЛЬНЫЙ БОНУС! 7-й день подряд: x7 → +%d монет!", reward))
		else
			Core.Notify(p, string.format("Ежедневная награда: день %d, +%d монет!", streak, reward))
		end
		d.Coins += reward
		Core.Sync(p)
	end
end)

task.spawn(function()
	while true do
		task.wait(60)
		for _, p in Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra.PlayMinutes = (d.Extra.PlayMinutes or 0) + 1
				local m = d.Extra.PlayMinutes
				if m == 5 or m == 30 or m == 60 then
					local bonus = m * 10
					d.Coins += bonus
					Core.Notify(p, string.format("Играешь уже %d мин! +%d монет", m, bonus))
					Core.Sync(p)
				end
			end
		end
	end
end)
