local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g02-lava-obby"
Core.SetActionLabel("ДОЙТИ ДО ФИНИША!")
Core.SetShop("1|Сохранить чекпоинт — 150")
Core.PassId = 0
for _, cp in workspace:WaitForChild("Checkpoints"):GetChildren() do
	cp.Touched:Connect(function(hit)
		local p = Players:GetPlayerFromCharacter(hit.Parent)
		if p and not cp:FindFirstChild("u" .. p.UserId) then
			local m = Instance.new("ObjectValue", cp)
			m.Name = "u" .. p.UserId
			p.RespawnLocation = cp
			Core.Data[p.UserId].Coins += 25
			Core.Sync(p)
		end
	end)
end
workspace:WaitForChild("Finish").Touched:Connect(function(hit)
	local p = Players:GetPlayerFromCharacter(hit.Parent)
	if p then
		Core.Data[p.UserId].Coins += 1000
		Core.Notify(p, "Финиш! +1000 монет")
		Core.Sync(p)
	end
end)
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 1 and d.Coins >= 150 then d.Coins -= 150; d.Extra.SavedCp = true; return true end
	return false
end
