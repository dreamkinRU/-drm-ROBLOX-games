local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g10-lucky-chests"
Core.SetActionLabel("ОТКРЫТЬ СУНДУК!")
Core.SetShop("1|Золотой ключ — 200")
Core.PassId = 0
function Core.OnAction(p)
	local d = Core.Data[p.UserId]
	local reward = math.random(10, 100) * (d.Extra.X2 and 2 or 1)
	if d.Extra.GoldenKey then reward *= 3 end
	d.Extra.Chests = (d.Extra.Chests or 0) + 1
	if d.Extra.Chests % 10 == 0 then
		reward *= 5
		Core.Notify(p, "Каждый 10-й сундук! x5 → +" .. reward .. " монет!")
	else
		Core.Notify(p, "+" .. reward .. " монет!")
	end
	d.Coins += reward
end
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 1 and d.Coins >= 200 then d.Coins -= 200; d.Extra.GoldenKey = true; return true end
	return false
end
