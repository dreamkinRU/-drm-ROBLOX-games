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
		if ok then return res end
		task.wait(0.5 * i)
	end
	warn("DataStore: операция не удалась после 3 попыток")
	return nil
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
	local t = ls:FindFirstChild("TutorialDone")
	if not t then t = Instance.new("BoolValue", ls); t.Name = "TutorialDone" end
	t.Value = d.Extra.SeenTutorial == true
	local x = ls:FindFirstChild("X2")
	if not x then x = Instance.new("BoolValue", ls); x.Name = "X2" end
	x.Value = d.Extra.X2 == true
	local e = ls:FindFirstChild("Event")
	if not e then e = Instance.new("StringValue", ls); e.Name = "Event" end
end

function Core.Save(p)
	local d = Core.Data[p.UserId]
	if d then withRetry(function() getDS():SetAsync("u" .. p.UserId, d) end) end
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

Players.PlayerAdded:Connect(function(p)
	local saved = withRetry(function() return getDS():GetAsync("u" .. p.UserId) end)
	if saved then
		saved.Coins = saved.Coins or 0
		saved.Keys = saved.Keys or 0
		saved.Extra = saved.Extra or {}
		saved.Version = 1
	end
	Core.Data[p.UserId] = saved or Core.Defaults()
	Core.Data[p.UserId].Extra = Core.Data[p.UserId].Extra or {}
	Core.Sync(p)
	task.delay(6, function()
		if Core.PassId ~= 0 and not Core.Data[p.UserId].Extra.X2 then
			pcall(function() MPS:PromptGamePassPurchase(p, Core.PassId) end)
		end
	end)
end)
Players.PlayerRemoving:Connect(function(p) Core.Save(p); Core.Data[p.UserId] = nil end)
game:BindToClose(function() for _, p in Players:GetPlayers() do Core.Save(p) end end)

local lastAction = {}
action.OnServerEvent:Connect(function(p)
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

local lastBuy = {}
buy.OnServerInvoke = function(p, id)
	local now = tick()
	if now - (lastBuy[p.UserId] or 0) < 0.1 then return false end
	lastBuy[p.UserId] = now
	local ok = Core.OnBuy(p, id)
	Core.Sync(p)
	return ok
end

askPass.OnServerEvent:Connect(function(p)
	if Core.PassId ~= 0 then pcall(function() MPS:PromptGamePassPurchase(p, Core.PassId) end) end
end)

doneTut.OnServerEvent:Connect(function(p)
	local d = Core.Data[p.UserId]
	if d then d.Extra.SeenTutorial = true; Core.Sync(p) end
end)

MPS.ProcessReceipt = function(info)
	local d = Core.Data[info.PlayerId]
	if not d then return Enum.ProductPurchaseDecision.PurchaseGranted end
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
