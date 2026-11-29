local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g10-lucky-chests"
Core.SetActionLabel("ОТКРЫТЬ СУНДУК!")
Core.SetShop("1|Золотой ключ — 200")
Core.PassId = 0
function Core.OnAction(p)
	local d = Core.Data[p.UserId]
	local roll = math.random(1, 100)
	local mult, tname = 1, "обычный"
	if roll <= 5 then mult, tname = 20, "ЛЕГЕНДАРНЫЙ"
	elseif roll <= 20 then mult, tname = 8, "эпический"
	elseif roll <= 50 then mult, tname = 3, "редкий" end
	local reward = math.random(10, 100) * mult * (d.Extra.X2 and 2 or 1)
	if d.Extra.GoldenKey then reward *= 3 end
	d.Extra.Chests = (d.Extra.Chests or 0) + 1
	if d.Extra.Chests % 10 == 0 then reward *= 5 end
	d.Coins += reward
	Core.Notify(p, "Сундук: " .. tname .. " x" .. mult .. " → +" .. reward .. " монет")
end
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 1 and d.Coins >= 200 then d.Coins -= 200; d.Extra.GoldenKey = true; return true end
	return false
end

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end
