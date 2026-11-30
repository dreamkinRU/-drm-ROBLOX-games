local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))
Core.StoreName = "g02-lava-obby"
Core.SetActionLabel("ДОЙТИ ДО ФИНИША!")
Core.SetShop("1|Сохранить чекпоинт — 150;2|Пропустить чекпоинт — 300")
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
	if id == 2 and d.Coins >= 300 then
		d.Coins -= 300
		local char = p.Character
		if char and char.PrimaryPart then
			for _, cp in workspace.Checkpoints:GetChildren() do
				if not cp:FindFirstChild("u" .. p.UserId) then
					char:SetPrimaryPartCFrame(cp.CFrame * CFrame.new(0, 3, 0))
					Core.Notify(p, "Чекпоинт пропущен!")
					break
				end
			end
		end
		return true
	end
	return false
end

for _, part in workspace:GetDescendants() do
	if part:IsA("BasePart") and part.Name == "Lava" then
		part.Touched:Connect(function(hit)
			local pl = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
			if pl and pl.Character then
				local h = pl.Character:FindFirstChild("Humanoid")
				if h then h.Health = 0 end
			end
		end)
	end
end

local PROD_COINS = 0
local PROD_PACK = 0
Core.SetRobuxItems(PROD_COINS .. "|+1 000 монет — 99 R$;" .. PROD_PACK .. "|Стартовый пак +10 000 — 299 R$")
Core.Products[PROD_COINS] = function(d) d.Coins += 1000 * (d.Extra.X2 and 2 or 1) end
Core.Products[PROD_PACK] = function(d) d.Coins += 10000 * (d.Extra.X2 and 2 or 1) end

-- AA fun: случайный ивент "ВУЛКАН" (эксперимент; журнал: docs/IDEAS.md; монетизация: Game Pass/Dev Product, без лутбоксов)
task.spawn(function()
	while true do
		local delay = math.random(240, 420)
		Core.NextEventAt = os.time() + delay
		Core.NextEventName = "Финиш"
		task.wait(delay)
		local dur = 20
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				d.Extra = d.Extra or {}
				d.Extra.Volcano = os.time() + dur
			end
			Core.Notify(p, "ВУЛКАН ИЗВЕРГАЕТСЯ! +150 монет каждые 5 сек!")
		end
		task.wait(dur)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and d.Extra then d.Extra.Volcano = nil end
		end
	end
end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in game.Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d and (d.Extra.Volcano or 0) > os.time() then
				d.Coins += 150 * (d.Extra.X2 and 2 or 1)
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
