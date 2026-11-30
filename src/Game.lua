local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g11-lunnaya-masterskaya"
Core.SetActionLabel("КЛИКАТЬ!")
Core.SetShop("1|x2 сила — 100;2|Авто +5/с — 500;3|x10 сила — 2500;4|Ребирт — 10000;5|Крит +15% — 5000")
Core.PassId = 0
local UP = {[1] = {cost = 100, mult = 2}, [2] = {cost = 500, auto = 5}, [3] = {cost = 2500, mult = 10}, [5] = {cost = 5000, crit = 1}}
function Core.OnAction(p)
	local d = Core.Data[p.UserId]
	local rb = 1 + 0.5 * (d.Extra.Rebirths or 0)
	if (d.Extra.Frenzy or 0) > os.time() or (d.Extra.ServerFrenzy or 0) > os.time() then rb *= (_G.DRMCFG and _G.DRMCFG.frenzyMult or 10) end
	local crit = math.random(1, 100) <= 10 + (d.Extra.Crit or 0) * 15
	if crit then rb *= 5 end
	local gain = math.floor((d.Extra.Power or 1) * rb * (d.Extra.X2 and 2 or 1))
	d.Coins += gain
	if crit then Core.Notify(p, "КРИТ x5! +" .. gain) end
end
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 4 then
		local rb = d.Extra.Rebirths or 0
		local cost = 10000 * (rb + 1)
		if d.Coins < cost then return false end
		d.Coins = 0
		d.Extra.Power = 1
		d.Extra.Auto = 0
		d.Extra.Rebirths = rb + 1
		Core.Notify(p, "Ребирт " .. (rb + 1) .. "! +50% к доходу навсегда")
		return true
	end
	local u = UP[id]
	if not u or d.Coins < math.floor(u.cost * (_G.DRMCFG.shopMult or 1)) then return false end
	d.Coins -= math.floor(u.cost * (_G.DRMCFG.shopMult or 1))
	if u.mult then d.Extra.Power = (d.Extra.Power or 1) * u.mult end
	if u.auto then d.Extra.Auto = (d.Extra.Auto or 0) + u.auto end
	if u.crit then d.Extra.Crit = (d.Extra.Crit or 0) + u.crit end
	return true
end
Core.OnProduct = function(pid, d) if pid == 0 then d.Extra.Auto = (d.Extra.Auto or 0) + 10 end end
task.spawn(function()
	while true do
		task.wait(1)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.Auto or 0) > 0 then d.Coins += d.Extra.Auto * (1 + 0.5 * (d.Extra.Rebirths or 0)); Core.Sync(p) end
		end
	end
end)

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "МЕТЕОРИТ" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "КРИТ x5"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.Meteor = os.time() + dur
			end
			Core.Notify(p, "МЕТЕОРИТ! +200 монет каждые 5 сек на 20 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.Meteor = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.Meteor or 0) > os.time() then
				d.Coins += 200 * (d.Extra.X2 and 2 or 1)
				Core.Sync(p)
			end
		end
	end
end)

-- Cloud events: Open Cloud MessagingService, topic "drm/events" (ключ владельца в env ROBLOX_CLOUD_KEY, см. tools/opencloud.sh, ветка vibe/studio-panel-2fbc9b)
_G.DRMCFG = _G.DRMCFG or {}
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
