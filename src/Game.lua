local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g05-tower-defense"
Core.SetActionLabel("ЗАЩИЩАЙ БАЗУ!")
Core.SetShop("1|Башня — 50;2|Пушка — 300;3|Лазер — 2000")
Core.PassId = 0
local COST = {[1] = 50, [2] = 300, [3] = 2000}
local towers = {}
local path = {}
for _, w in workspace:WaitForChild("Path"):GetChildren() do table.insert(path, w) end
table.sort(path, function(a, b) return tonumber(a.Name) < tonumber(b.Name) end)
function Core.OnBuy(p, id)
	local d = Core.Data[p.UserId]
	if not COST[id] or d.Coins < COST[id] then return false end
	d.Coins -= _G.drmPrice(COST[id])
	local t = Instance.new("Part", workspace)
	t.Name = "Tower"
	t.Size = Vector3.new(2, 6, 2)
	t.Anchored = true
	t.Color = Color3.fromRGB(80, 120, 255)
	t.Position = Vector3.new(math.random(-25, 25), 3, math.random(-25, 25))
	table.insert(towers, {part = t, dmg = id * 3, range = 15 + id * 10})
	return true
end
local wave = 0
task.spawn(function()
	while true do
		task.wait(6)
		wave += 1
		for i = 1, wave * 2 do
			task.spawn(function()
				local e = Instance.new("Part", workspace)
				e.Name = "Enemy"
				e.Size = Vector3.new(2, 2, 2)
				e.Anchored = true
				e.Color = Color3.fromRGB(220, 50, 50)
				e.Position = path[1].Position + Vector3.new(0, 1, 0)
				local hp = (wave % 5 == 0) and wave * 150 or wave * 15
				local wi = 1
				while hp > 0 and e.Parent do
					if wi < #path then
						local target = path[wi + 1].Position
						e.Position += (target - e.Position).Unit * 2.5
						if (e.Position - target).Magnitude < 3 then wi += 1 end
					else
						e:Destroy()
						for _, pl in Players:GetPlayers() do
							local dd = Core.Data[pl.UserId]
							if dd then
								dd.Extra = dd.Extra or {}
								dd.Extra.Lives = (dd.Extra.Lives or 20) - 1
								Core.Notify(pl, "Враг прорвался! Жизней осталось: " .. dd.Extra.Lives)
								if dd.Extra.Lives <= 0 then
									dd.Extra.Lives = 20
									dd.Coins = 0
									Core.Notify(pl, "База пала! Монеты обнулены, 20 жизней восстановлено")
								end
								Core.Sync(pl)
							end
						end
					end
					for _, t in towers do
						if (e.Position - t.part.Position).Magnitude < t.range then hp -= t.dmg end
					end
					task.wait(0.2)
				end
				if e.Parent then e:Destroy() end
				if hp <= 0 then
					for _, p in Players:GetPlayers() do
						local d = Core.Data[p.UserId]
						d.Coins += (wave % 5 == 0) and wave * 50 or 10 + wave
						Core.Sync(p)
					end
				end
			end)
		end
	end
end)

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "МЕТЕОРНЫЙ ДОЖДЬ" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "МЕТЕОРНЫЙ ДОЖДЬ"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.MeteorShower = os.time() + dur
			end
			Core.Notify(p, "МЕТЕОРНЫЙ ДОЖДЬ! +400 монет каждые 5 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.MeteorShower = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.MeteorShower or 0) > os.time() then
				d.Coins += 400 * (d.Extra.X2 and 2 or 1)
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
