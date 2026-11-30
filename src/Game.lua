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
	if id == 1 and d.Coins >= _G.drmPrice(200) then d.Coins -= _G.drmPrice(200); d.Extra.Oven = (d.Extra.Oven or 0) + 1; return true end
	if id == 2 and d.Coins >= _G.drmPrice(800) then d.Coins -= _G.drmPrice(800); d.Extra.Courier = (d.Extra.Courier or 0) + 1; return true end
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

-- Cloud events: Open Cloud MessagingService, topic "drm/events" (ключ владельца в env ROBLOX_CLOUD_KEY, см. tools/opencloud.sh, ветка vibe/studio-panel-2fbc9b)
_G.DRMCFG = _G.DRMCFG or {}
_G.drmPrice = function(c) return math.floor(c * ((_G.DRMCFG and _G.DRMCFG.shopMult) or 1)) end
pcall(function()
	local MS = game:GetService("MessagingService")
	local HS = game:GetService("HttpService")
	MS:SubscribeAsync("drm/events", function(msg)
		local ok, data = pcall(function() return HS:JSONDecode(msg.Data) end)
		if not (ok and data and data.type) then return end
		local Players = game:GetService("Players")
		if data.type == "frenzy" then
			local dur = tonumber(data.dur) or 60
			local mult = _G.DRMCFG.frenzyMult or 10
			for _, pl in ipairs(Players:GetPlayers()) do
				local d = Core.Data[pl.UserId]
				if d then d.Extra = d.Extra or {}; d.Extra.ServerFrenzy = os.time() + dur end
				Core.Notify(pl, "Server Frenzy (cloud)! x" .. mult .. " на " .. dur .. " сек")
				Core.Sync(pl)
			end
		elseif data.type == "notice" then
			for _, pl in ipairs(Players:GetPlayers()) do Core.Notify(pl, tostring(data.text or "")) end
		elseif data.type == "config" then
			for k, v in pairs(data) do if k ~= "type" then _G.DRMCFG[k] = v end end
			for _, pl in ipairs(Players:GetPlayers()) do Core.Notify(pl, "Конфиг обновлён (cloud)") end
		end
	end)
end)

-- Meta-stats + A/B + анти-cheat flags для панели: ключ "meta" (читается через tools/opencloud.sh stats <slug>, ветка vibe/studio-panel-2fbc9b)
local metaJoins = 0
local abBuys = {}
game:GetService("Players").PlayerAdded:Connect(function() metaJoins += 1 end)
for k, fn in pairs(Core.Products or {}) do
	local orig = fn
	Core.Products[k] = function(d, ...) abBuys[tostring(k)] = (abBuys[tostring(k)] or 0) + 1; return orig(d, ...) end
end
local lastCoins = nil
task.spawn(function()
	while task.wait(60) do
		local pls = game:GetService("Players"):GetPlayers()
		local sum = 0
		for _, pl in ipairs(pls) do local d = Core.Data[pl.UserId]; if d then sum += d.Coins or 0 end end
		pcall(function()
			game:GetService("DataStoreService"):GetDataStore(Core.StoreName):UpdateAsync("meta", function(old)
				old = type(old) == "table" and old or {}
				old.joins = (old.joins or 0) + metaJoins; metaJoins = 0
				old.coins_online = sum
				old.peak = math.max(old.peak or 0, #pls)
				if lastCoins and sum - lastCoins > 50000 then old.flags = (old.flags or 0) + 1 end
				lastCoins = sum
				old.day_code = "DRM" .. string.format("%06d", (os.time() // 86400) % 1000000)
				for k, v in pairs(abBuys) do old["ab_buys_" .. k] = (old["ab_buys_" .. k] or 0) + v; abBuys[k] = 0 end
				old.ts = os.time()
				return old
			end)
		end)
	end
end)
