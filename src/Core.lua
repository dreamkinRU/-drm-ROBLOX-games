local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local DSS = game:GetService("DataStoreService")

local ev = Instance.new("Folder", RS)
ev.Name = "GameEvents"
local action = Instance.new("RemoteEvent", ev); action.Name = "Action"
local buy = Instance.new("RemoteFunction", ev); buy.Name = "Buy"
local askPass = Instance.new("RemoteEvent", ev); askPass.Name = "AskPass"
local notify = Instance.new("RemoteEvent", ev); notify.Name = "Notify"
local doneTut = Instance.new("RemoteEvent", ev); doneTut.Name = "DoneTutorial"

local function strVal(name, val)
	local s = RS:FindFirstChild(name)
	if not s then s = Instance.new("StringValue", RS); s.Name = name end
	s.Value = val
	return s
end

local Core = {}
Core.Data = {}
Core.StoreName = "default"
Core.PassId = 0
Core.Products = {}
Core.OnAction = function(player) end
Core.OnBuy = function(player, id) return false end
Core.OnProduct = function(productId, data) end

local DS
local function getDS()
	if not DS then DS = DSS:GetDataStore("Game_" .. Core.StoreName) end
	return DS
end

local function withRetry(fn, tries)
	tries = tries or 3
	for i = 1, tries do
		local ok, res = pcall(fn)
		if ok then return true, res end
		if i < tries then task.wait(0.5 * i) end
	end
	warn("DataStore: операция не удалась после 3 попыток")
	return false
end

function Core.Defaults() return {Coins = 0, Keys = 0, Extra = {}} end

function Core.Sync(p)
	local d = Core.Data[p.UserId]
	if not d then return end
	local ls = p:FindFirstChild("leaderstats")
	if not ls then ls = Instance.new("Folder", p); ls.Name = "leaderstats" end
	local c = ls:FindFirstChild("Coins")
	if not c then c = Instance.new("IntValue", ls); c.Name = "Coins" end
	c.Value = d.Coins
	p:SetAttribute("Keys", d.Keys)
	local t = ls:FindFirstChild("TutorialDone")
	if not t then t = Instance.new("BoolValue", ls); t.Name = "TutorialDone" end
	t.Value = d.Extra.SeenTutorial == true
	local x = ls:FindFirstChild("X2")
	if not x then x = Instance.new("BoolValue", ls); x.Name = "X2" end
	x.Value = d.Extra.X2 == true
	local e = ls:FindFirstChild("Event")
	if not e then e = Instance.new("StringValue", ls); e.Name = "Event" end
end

-- Serialize writes and keep a departing player's final save ahead of a local rejoin.
local sessions = {}
local function ready(p)
	local session = sessions[p.UserId]
	return session and session.player == p and session.ready and not session.closing
end

local profileReady = Instance.new("BindableEvent")
function Core.OnProfileReady(callback)
	local function invoke(p)
		if ready(p) then callback(p) end
	end
	local connection = profileReady.Event:Connect(invoke)
	for _, session in pairs(sessions) do
		if ready(session.player) then task.defer(invoke, session.player) end
	end
	return connection
end

local function writeProfile(userId, data)
	return withRetry(function() getDS():SetAsync("u" .. userId, data) end)
end

function Core.Save(p)
	local session = sessions[p.UserId]
	if not ready(p) or session.writing then return end
	session.writing = true
	writeProfile(p.UserId, Core.Data[p.UserId])
	session.writing = false
end

function Core.SetActionLabel(t) strVal("ActionLabel", t) end
function Core.SetShop(t) strVal("ShopItems", t) end
function Core.SetRobuxItems(t)
	local parts = {}
	for item in string.gmatch(t, "[^;]+") do
		local id = tonumber(string.match(item, "([^|]+)|"))
		if id and id ~= 0 then table.insert(parts, item) end
	end
	strVal("RobuxItems", table.concat(parts, ";"))
end
function Core.Notify(p, msg) notify:FireClient(p, msg) end

local lastAction = {}
local lastBuy = {}
local shuttingDown = false

local function loadPlayer(p)
	local id = p.UserId
	while sessions[id] and sessions[id].closing do
		task.wait()
	end
	if shuttingDown or sessions[id] or p.Parent ~= Players then return end
	local session = {player = p}
	sessions[id] = session
	local ok, saved = withRetry(function() return getDS():GetAsync("u" .. id) end)
	if sessions[id] ~= session or p.Parent ~= Players or shuttingDown then return end
	if not ok or (saved ~= nil and type(saved) ~= "table") then
		p:Kick("Не удалось загрузить прогресс. Пожалуйста, зайдите снова.")
		return
	end
	if saved then
		saved.Coins = saved.Coins or 0
		saved.Keys = saved.Keys or 0
		saved.Extra = saved.Extra or {}
		saved.Version = 1
	end
	Core.Data[p.UserId] = saved or Core.Defaults()
	session.ready = true
	Core.Sync(p)
	profileReady:Fire(p)
	task.delay(6, function()
		if ready(p) and Core.PassId ~= 0 and not Core.Data[p.UserId].Extra.X2 then
			pcall(function() MPS:PromptGamePassPurchase(p, Core.PassId) end)
		end
	end)
end
Players.PlayerAdded:Connect(loadPlayer)
for _, p in Players:GetPlayers() do task.defer(loadPlayer, p) end

local function closePlayer(p)
	local id = p.UserId
	local session = sessions[id]
	if not session or session.player ~= p or session.closing then return end
	session.closing = true
	local data = session.ready and Core.Data[id]
	if data then data.Extra.LastSeen = os.time() end
	Core.Data[id] = nil
	lastAction[id] = nil
	lastBuy[id] = nil
	while session.writing do task.wait() end
	if data then writeProfile(id, data) end
	sessions[id] = nil
end

Players.PlayerRemoving:Connect(closePlayer)
game:BindToClose(function()
	shuttingDown = true
	local pending = {}
	for _, session in pairs(sessions) do table.insert(pending, session.player) end
	for _, p in ipairs(pending) do task.spawn(closePlayer, p) end
	while next(sessions) do task.wait() end
end)

action.OnServerEvent:Connect(function(p)
	if not ready(p) then return end
	local now = tick()
	if now - (lastAction[p.UserId] or 0) < 0.05 then return end
	lastAction[p.UserId] = now
	local d = Core.Data[p.UserId]
	if d then
		d.Extra = d.Extra or {}
		d.Extra.Actions = (d.Extra.Actions or 0) + 1
	end
	Core.OnAction(p)
	Core.Sync(p)
end)

buy.OnServerInvoke = function(p, id)
	if not ready(p) then return false end
	local now = tick()
	if now - (lastBuy[p.UserId] or 0) < 0.1 then return false end
	lastBuy[p.UserId] = now
	local ok = Core.OnBuy(p, id)
	Core.Sync(p)
	return ok
end

askPass.OnServerEvent:Connect(function(p)
	if ready(p) and Core.PassId ~= 0 then pcall(function() MPS:PromptGamePassPurchase(p, Core.PassId) end) end
end)

doneTut.OnServerEvent:Connect(function(p)
	local d = Core.Data[p.UserId]
	if d then d.Extra.SeenTutorial = true; Core.Sync(p) end
end)

MPS.ProcessReceipt = function(info)
	local d = Core.Data[info.PlayerId]
	if not d then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if info.ProductType == Enum.ProductType.GamePass and info.ProductId == Core.PassId then
		d.Extra.X2 = true
	elseif info.ProductType == Enum.ProductType.DeveloperProduct then
		local f = Core.Products[info.ProductId]
		if f then pcall(f, d) end
		Core.OnProduct(info.ProductId, d)
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

task.spawn(function()
	while true do
		task.wait(30)
		for _, p in Players:GetPlayers() do Core.Save(p) end
	end
end)

local resetMe = Instance.new("RemoteEvent", ev); resetMe.Name = "ResetMe"
resetMe.OnServerEvent:Connect(function(p)
	if not ready(p) then return end
	Core.Data[p.UserId] = Core.Defaults()
	Core.Sync(p)
	Core.Notify(p, "Прогресс сброшен")
end)
Core.NextEventAt = 0
Core.NextEventName = ""
task.spawn(function()
	while true do
		task.wait(1)
		local now = os.time()
		for _, p in Players:GetPlayers() do
			local d = Core.Data[p.UserId]
			local ls = p:FindFirstChild("leaderstats")
			local e = ls and ls:FindFirstChild("Event")
			if d and e then
				local best, bestRem = nil, 0
				for k, v in pairs(d.Extra or {}) do
					if type(v) == "number" and v > 1000000000 and v > now then
						local rem = v - now
						if rem > bestRem then best, bestRem = k, rem end
					end
				end
				if best then
					e.Value = "A|" .. best .. "|" .. bestRem
				elseif Core.NextEventAt > now then
					e.Value = "N|" .. (Core.NextEventAt - now)
				else
					e.Value = ""
				end
			end
		end
	end
end)
return Core
