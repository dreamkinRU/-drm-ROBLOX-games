local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local BadgeService = game:GetService("BadgeService")
local Core = require(RS:WaitForChild("Core"))

local BADGES = {FirstAction = 0, Rich10k = 0}

local QUESTS = {
	{id = "act100", desc = "Сделать 100 действий", target = 100, reward = 500, kind = "actions"},
	{id = "min15", desc = " провести 15 минут в игре", target = 15, reward = 300, kind = "minutes"},
	{id = "coins10k", desc = "иметь 10 000 монет", target = 10000, reward = 1000, kind = "coins"},
}

local function questProgress(d, q)
	if q.kind == "actions" then return d.Extra.Actions or 0
	elseif q.kind == "minutes" then return d.Extra.PlayMinutes or 0
	else return d.Coins end
end

local function questsString(p)
	local d = Core.Data[p.UserId]
	if not d then return "" end
	local done = d.Extra.QuestDone or {}
	local lines = {}
	for _, q in QUESTS do
		local mark = done[q.id] and "✔" or (math.min(questProgress(d, q), q.target) .. "/" .. q.target)
		table.insert(lines, q.desc .. " → +" .. q.reward .. " [" .. mark .. "]")
	end
	return table.concat(lines, "\n")
end

local gq = Instance.new("RemoteFunction", RS.GameEvents)
gq.Name = "GetQuests"
gq.OnServerInvoke = function(p) return questsString(p) end

Players.PlayerAdded:Connect(function(p)
	task.delay(2, function()
		local d = Core.Data[p.UserId]
		if not d then return end
		d.Extra = d.Extra or {}
		local now = os.time()
		local lastSeen = d.Extra.LastSeen or now
		d.Extra.LastSeen = now
		local away = math.min(now - lastSeen, 2 * 3600)
		if away > 60 and (d.Extra.Auto or 0) > 0 then
			local gain = math.floor(d.Extra.Auto * away * 0.5)
			d.Coins += gain
			Core.Notify(p, string.format("Пока тебя не было (~%d мин): +%d монет", math.floor(away / 60), gain))
			Core.Sync(p)
		end
	end)
end)

Players.PlayerRemoving:Connect(function(p)
	local d = Core.Data[p.UserId]
	if d then d.Extra.LastSeen = os.time() end
end)

local function checkQuests(p)
	local d = Core.Data[p.UserId]
	if not d then return end
	d.Extra = d.Extra or {}
	local today = os.date("%Y-%m-%d")
	if d.Extra.QuestDate ~= today then
		d.Extra.QuestDate = today
		d.Extra.QuestDone = {}
	end
	d.Extra.QuestDone = d.Extra.QuestDone or {}
	for _, q in QUESTS do
		if not d.Extra.QuestDone[q.id] and questProgress(d, q) >= q.target then
			d.Extra.QuestDone[q.id] = true
			d.Coins += q.reward
			Core.Notify(p, "Задание выполнено: " .. q.desc .. " → +" .. q.reward)
			Core.Sync(p)
		end
	end
	if BADGES.FirstAction ~= 0 and (d.Extra.Actions or 0) >= 1 then
		pcall(function() BadgeService:AwardBadge(p, BADGES.FirstAction) end)
	end
	if BADGES.Rich10k ~= 0 and d.Coins >= 10000 then
		pcall(function() BadgeService:AwardBadge(p, BADGES.Rich10k) end)
	end
end

local LB
local function getLB()
	if not LB then LB = DSS:GetOrderedDataStore("LB_" .. Core.StoreName) end
	return LB
end

task.spawn(function()
	while true do
		task.wait(5)
		for _, p in Players:GetPlayers() do checkQuests(p) end
	end
end)

task.spawn(function()
	while true do
		task.wait(30)
		for _, p in Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			if d then
				checkQuests(p)
				pcall(function() getLB():SetAsync(p.UserId, d.Coins) end)
			end
		end
	end
end)
