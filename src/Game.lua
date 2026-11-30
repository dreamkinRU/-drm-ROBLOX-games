local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g04-factory"
Core.SetActionLabel("ПРОДАТЬ ГРУЗ!")
Core.SetShop("1|Дрель +1/с — 100;2|Пресс +5/с — 500;3|Комбайн +25/с — 5000;4|Робот +100/с — 25000;5|Лазерный резак +500/с — 100000")
Core.PassId = 0
local MACHINES = {[1] = {cost = 100, rate = 1}, [2] = {cost = 500, rate = 5}, [3] = {cost = 5000, rate = 25}, [4] = {cost = 25000, rate = 100}, [5] = {cost = 100000, rate = 500}}
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	local m = MACHINES[id]
	if not m or d.Coins < m.cost then return false end
	d.Coins -= m.cost
	d.Extra.Rate = (d.Extra.Rate or 0) + m.rate
	local mv = Instance.new("Part", workspace)
	mv.Name = "Machine"
	mv.Size = Vector3.new(4, 4, 4)
	mv.Anchored = true
	mv.Color = Color3.fromRGB(255, 140, 40)
	mv.Position = Vector3.new(math.random(-15, 15), 2, math.random(-15, 15))
	Core.Notify(p, "Машина куплена! Она видна на фабрике")
	return true
end
function Core.OnAction(p)
	local d = Core.Data[p.UserId]
	d.Coins += (d.Extra.Cargo or 0) * 10
	d.Extra.Cargo = 0
end
workspace:WaitForChild("CargoZone").Touched:Connect(function(hit)
	local p = Players:GetPlayerFromCharacter(hit.Parent)
	if p then Core.Data[p.UserId].Extra.Cargo = (Core.Data[p.UserId].Extra.Cargo or 0) + 1 end
end)
task.spawn(function()
	while true do
		task.wait(1)
		for _, p in Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.Rate or 0) > 0 then d.Extra.Cargo = (d.Extra.Cargo or 0) + d.Extra.Rate end
		end
	end
end)

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "СВЕРХУРОЧКА" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "Машина куплена"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.Overtime = os.time() + dur
			end
			Core.Notify(p, "СВЕРХУРОЧКА НА ФАБРИКЕ! +300 монет каждые 5 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.Overtime = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.Overtime or 0) > os.time() then
				d.Coins += 300 * (d.Extra.X2 and 2 or 1)
				Core.Sync(p)
			end
		end
	end
end)

-- Cloud events: Open Cloud MessagingService, topic "drm/events" (ключ владельца в env ROBLOX_CLOUD_KEY, см. tools/opencloud.sh на ветке vibe/studio-panel-2fbc9b)
pcall(function()
	local MS = game:GetService("MessagingService")
	local HS = game:GetService("HttpService")
	MS:SubscribeAsync("drm/events", function(msg)
		local ok, data = pcall(function() return HS:JSONDecode(msg.Data) end)
		if not (ok and data and data.type) then return end
		if data.type == "frenzy" then
			local dur = tonumber(data.dur) or 60
			for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do
				local d = Core.Data[pl.UserId]
				if d then d.Extra = d.Extra or {}; d.Extra.ServerFrenzy = os.time() + dur end
				Core.Notify(pl, "Server Frenzy (cloud)! x10 на " .. dur .. " сек")
				Core.Sync(pl)
			end
		end
	end)
end)

-- Meta-stats для панели: раз в 60с пишем ключ "meta" (читается через tools/opencloud.sh stats <slug>, ветка vibe/studio-panel-2fbc9b)
local metaJoins = 0
game:GetService("Players").PlayerAdded:Connect(function() metaJoins += 1 end)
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
				old.ts = os.time()
				return old
			end)
		end)
	end
end)
