local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g09-race"
Core.SetActionLabel("ГОНКА НА ВРЕМЯ!")
Core.SetShop("1|Нитро +скорость — 100")
Core.PassId = 0
local cps = {}
for _, c in workspace:WaitForChild("RaceCP"):GetChildren() do table.insert(cps, c) end
table.sort(cps, function(a, b) return tonumber(a.Name) < tonumber(b.Name) end)
local progress, startT = {}, {}
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(char)
		local d = Core.Data[p.UserId]
		char.Humanoid.WalkSpeed = 16 + (d and d.Extra.Nitro or 0) * 20
	end)
end)
for i, cp in cps do
	cp.Touched:Connect(function(hit)
		local p = Players:GetPlayerFromCharacter(hit.Parent)
		if not p then return end
		if i == 1 then startT[p] = tick(); progress[p] = 1
		elseif progress[p] == i - 1 then
			progress[p] = i
			if i == #cps then
				local t = tick() - (startT[p] or tick())
				local d = Core.Data[p.UserId]
				local reward = math.max(50, math.floor(2000 - t * 20))
				if t < 60 then reward *= 2; Core.Notify(p, "Золотая медаль (до 60 сек)! Награда x2") end
				d.Coins += reward
				d.Extra = d.Extra or {}
				if not d.Extra.PB or t < d.Extra.PB then
					d.Extra.PB = t
					Core.Notify(p, string.format("НОВЫЙ РЕКОРД! %.1f сек → +%d монет", t, reward))
				else
					Core.Notify(p, string.format("Финиш! %.1f сек (рекорд %.1f) → +%d", t, d.Extra.PB, reward))
				end
				progress[p] = nil
				Core.Sync(p)
			end
		end
	end)
end
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if id == 1 and d.Coins >= _G.drmPrice(100) then
		d.Coins -= _G.drmPrice(100)
		d.Extra.Nitro = (d.Extra.Nitro or 0) + 1
		if p.Character then p.Character.Humanoid.WalkSpeed += 20 end
		return true
	end
	return false
end

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "ТУРБО" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "Золотая медаль (до 60 сек)"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.Turbo = os.time() + dur
			end
			Core.Notify(p, "ТУРБО-РЕЖИМ! +200 монет каждые 5 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.Turbo = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.Turbo or 0) > os.time() then
				d.Coins += 200 * (d.Extra.X2 and 2 or 1)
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
