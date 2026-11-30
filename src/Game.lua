local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g06-pizza-sim"
Core.SetActionLabel("ОТДАТЬ ЗАКАЗ!")
Core.SetShop("1|Новая печь — 200;2|Курьер — 800")
Core.PassId = 0
local orders = {}
task.spawn(function()
	while true do
		task.wait(12)
		for _, p in Players:GetPlayers() do
			if not orders[p] then
				orders[p] = true
				Core.Notify(p, "Новый заказ! Успей за 30 сек!")
				task.delay(30, function()
					if orders[p] then
						orders[p] = nil
						Core.Notify(p, "Заказ сгорел!")
					end
				end)
			end
		end
	end
end)
function Core.OnAction(p)
	if not orders[p] then Core.Notify(p, "Сначала дождись заказа"); return end
	orders[p] = nil
	local d = Core.Data[p.UserId]
	d.Extra.Orders = (d.Extra.Orders or 0) + 1
	local base = 20 * (d.Extra.X2 and 2 or 1) + (d.Extra.Courier or 0) * 30 + (d.Extra.Oven or 0) * 5
	if d.Extra.Orders % 3 == 0 then
		d.Coins += base * 5
		Core.Notify(p, "VIP-заказ! x5 → +" .. (base * 5) .. " монет!")
	else
		d.Coins += base
		Core.Notify(p, "Заказ доставлен! +" .. base)
	end
end
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 1 and d.Coins >= 200 then d.Coins -= 200; d.Extra.Oven = (d.Extra.Oven or 0) + 1; return true end
	if id == 2 and d.Coins >= 800 then d.Coins -= 800; d.Extra.Courier = (d.Extra.Courier or 0) + 1; return true end
	return false
end

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "ЗОЛОТОЙ ЗАКАЗ" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "Новый заказ"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.GoldenOrder = os.time() + dur
			end
			Core.Notify(p, "ЗОЛОТОЙ VIP-ЗАКАЗ! +350 монет каждые 5 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.GoldenOrder = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.GoldenOrder or 0) > os.time() then
				d.Coins += 350 * (d.Extra.X2 and 2 or 1)
				Core.Sync(p)
			end
		end
	end
end)
