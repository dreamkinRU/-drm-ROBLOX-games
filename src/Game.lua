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
	if id == 1 and d.Coins >= 100 then
		d.Coins -= 100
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
