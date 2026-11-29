local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local BadgeService = game:GetService("BadgeService")
local Core = require(RS:WaitForChild("Core"))

local DAY = 86400
local BADGES = {FirstAction = 0, Rich10k = 0}
local CODES = {WELCOME = 500, BOOST = 1000, STAR = 2500}
local TIPS = {
	"Не забывай про ежедневные задания слева!",
	"Промокод WELCOME даёт +500 монет!",
	"Купи x2 — и весь доход удвоится.",
	"Заходи каждый день: бонус за возвращение до 7 дней!",
	"Выполняй квесты — награды суммируются.",
}

local QUESTS = {
	{id = "act100", desc = "Сделать 100 действий", target = 100, reward = 500, kind = "actions"},
	{id = "min15", desc = "провести 15 минут в игре", target = 15, reward = 300, kind = "minutes"},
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

local redeem = Instance.new("RemoteFunction", RS.GameEvents)
redeem.Name = "Redeem"
redeem.OnServerInvoke = function(p, code)
	local d = Core.Data[p.UserId]
	if not d then return "Ошибка данных" end
	code = string.upper(string.gsub(tostring(code), "%s", ""))
	local reward = CODES[code]
	if not reward then return "Неверный код" end
	d.Extra.Codes = d.Extra.Codes or {}
	if d.Extra.Codes[code] then return "Код уже использован" end
	d.Extra.Codes[code] = true
	d.Coins += reward * (d.Extra.X2 and 2 or 1)
	Core.Sync(p)
	return "Код принят! +" .. reward
end

local LB
local function getLB()
	if not LB then LB = DSS:GetOrderedDataStore("LB_" .. Core.StoreName) end
	return LB
end

local top = Instance.new("RemoteFunction", RS.GameEvents)
top.Name = "GetTop"
top.OnServerInvoke = function(p)
	local ok, pages = pcall(function() return getLB():GetSortedAsync(false, 10) end)
	if not ok then return "" end
	local lines = {}
	local i = 0
	for _, entry in pages:GetCurrentPage() do
		i += 1
		local name = tostring(entry.key)
		pcall(function() name = Players:GetNameFromUserIdAsync(entry.key) end)
		table.insert(lines, i .. ". " .. name .. " — " .. entry.value)
	end
	return table.concat(lines, "\n")
end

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
		local fullAway = now - lastSeen
		if fullAway > DAY then
			local days = math.min(math.floor(fullAway / DAY), 7)
			local bonus = 1000 * days * (d.Extra.X2 and 2 or 1)
			d.Coins += bonus
			Core.Notify(p, "С возвращением! Бонус за " .. days .. " дн. пропуска: +" .. bonus)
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

task.spawn(function()
	local i = 0
	while true do
		task.wait(180)
		i = (i % #TIPS) + 1
		for _, p in Players:GetPlayers() do Core.Notify(p, "Совет: " .. TIPS[i]) end
	end
end)
