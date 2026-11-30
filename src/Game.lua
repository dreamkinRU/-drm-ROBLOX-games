local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g03-egg-hatch"
Core.SetActionLabel("ПОГЛАДИТЬ ПИТОМЦА!")
Core.SetShop("1|Обычное яйцо — 100;2|Редкое — 1000;3|Легендарное — 10000")
Core.PassId = 0
local EGGS = {[1] = {cost = 100, pets = {"Пёсик", "Котик"}}, [2] = {cost = 1000, pets = {"Лисёнок", "Сова"}}, [3] = {cost = 10000, pets = {"Дракончик"}}}
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	local e = EGGS[id]
	if not e or d.Coins < e.cost then return false end
	d.Coins -= e.cost
	local pet = e.pets[math.random(#e.pets)]
	local hatchTime = {[1] = 2, [2] = 10, [3] = 30}[id] or 5
	Core.Notify(p, "Яйцо треснуло! Вылупление через " .. hatchTime .. " сек...")
	task.delay(hatchTime, function()
		local char = p.Character
		local m
		if char and char.PrimaryPart then
			m = Instance.new("Part", workspace)
			m.Name = pet
			m.Size = Vector3.new(1.2, 1.2, 1.2)
			m.Anchored = true
			m.Color = Color3.fromRGB(math.random(80, 255), math.random(80, 255), math.random(80, 255))
			m.Position = char.PrimaryPart.Position + Vector3.new(2, 1, 0)
		end
		if m then
			task.spawn(function()
				while m.Parent and p.Character and p.Character.PrimaryPart do
					m.Position = p.Character.PrimaryPart.Position + Vector3.new(2, 1, 0)
					task.wait(0.3)
				end
			end)
		end
		d.Extra.Pets = (d.Extra.Pets or 0) + 1
		Core.Notify(p, "Вылупился: " .. pet .. "! Он следует за тобой!")
		Core.Sync(p)
	end)
	return true
end
function Core.OnAction(p)
	local d = Core.Data[p.UserId]
	d.Coins += (d.Extra.Pets or 0) * 5 * (d.Extra.X2 and 2 or 1)
end

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "ЗОЛОТОЕ ЯЙЦО" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "Яйцо треснуло"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.GoldenEgg = os.time() + dur
			end
			Core.Notify(p, "ЗОЛОТОЕ ЯЙЦО! +250 монет каждые 5 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.GoldenEgg = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.GoldenEgg or 0) > os.time() then
				d.Coins += 250 * (d.Extra.X2 and 2 or 1)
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
