local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g07-prison-escape"
Core.SetActionLabel("ИЩИ КЛЮЧ!")
Core.SetShop("1|Отмычка — 100;2|Двойной ключ — 250")
Core.PassId = 0
task.spawn(function()
	while true do
		task.wait(8)
		local keyCount = 0
		for _, k in workspace:GetChildren() do
			if k.Name == "Key" then keyCount += 1 end
		end
		if keyCount < 3 then
			local k = Instance.new("Part", workspace)
			k.Name = "Key"
			k.Size = Vector3.new(1, 1, 1)
			k.Anchored = true
			k.Color = Color3.fromRGB(255, 215, 0)
			k.Position = Vector3.new(math.random(-30, 30), 2, math.random(-30, 30))
			k.Touched:Connect(function(hit)
				local p = Players:GetPlayerFromCharacter(hit.Parent)
				if p then
					local d = Core.Data[p.UserId]
					d.Keys += 1
					d.Coins += 25
					Core.Notify(p, "Ключ найден! +1 ключ, +25 монет")
					Core.Sync(p)
					k:Destroy()
				end
			end)
		end
	end
end)
workspace:WaitForChild("ExitDoor").Touched:Connect(function(hit)
	local p = Players:GetPlayerFromCharacter(hit.Parent)
	if not p then return end
	local d = Core.Data[p.UserId]
	if d.Keys > 0 then
		d.Keys -= 1
		d.Coins += 500 * (d.Extra.X2 and 2 or 1)
		Core.Notify(p, "ПОБЕГ! +500 монет")
		Core.Sync(p)
	else
		Core.Notify(p, "Нужен ключ!")
	end
end)
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 1 and d.Coins >= 100 then d.Coins -= 100; d.Keys += 1; return true end
	if id == 2 and d.Coins >= 250 then d.Coins -= 250; d.Keys += 2; return true end
	return false
end

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end
