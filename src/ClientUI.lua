local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local ev = RS:WaitForChild("GameEvents")

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false

local uis = Instance.new("UIScale", gui)
local function fit()
	local s = math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y)
	uis.Scale = math.clamp(s / 800, 0.7, 1.3)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

local counter = Instance.new("TextLabel", gui)
counter.Size = UDim2.fromOffset(240, 46)
counter.Position = UDim2.new(0.5, -120, 0, 10)
counter.BackgroundColor3 = Color3.fromRGB(25, 20, 50)
counter.TextColor3 = Color3.new(1, 1, 1)
counter.TextSize = 22
counter.Font = Enum.Font.GothamBold

local online = Instance.new("TextLabel", gui)
online.Size = UDim2.fromOffset(150, 26)
online.Position = UDim2.new(0.5, 130, 0, 12)
online.BackgroundTransparency = 1
online.TextColor3 = Color3.fromRGB(150, 160, 200)
online.TextSize = 14
local function updOnline() online.Text = "Онлайн: " .. #Players:GetPlayers() end
task.spawn(function()
	while task.wait(5) do updOnline() end
end)
updOnline()

local fxOn = true
local fxToggle = Instance.new("TextButton", gui)
fxToggle.Size = UDim2.fromOffset(90, 26)
fxToggle.Position = UDim2.new(0.5, 130, 0, 42)
fxToggle.BackgroundColor3 = Color3.fromRGB(40, 30, 80)
fxToggle.TextColor3 = Color3.new(1, 1, 1)
fxToggle.TextSize = 12
fxToggle.Text = "FX: вкл"
fxToggle.MouseButton1Click:Connect(function()
	fxOn = not fxOn
	fxToggle.Text = fxOn and "FX: вкл" or "FX: выкл"
end)

local lb = Instance.new("TextLabel", gui)
lb.Size = UDim2.fromOffset(250, 180)
lb.Position = UDim2.new(0, 10, 0, 64)
lb.BackgroundColor3 = Color3.fromRGB(25, 20, 50)
lb.TextColor3 = Color3.new(1, 1, 1)
lb.TextSize = 13
lb.TextXAlignment = Enum.TextXAlignment.Left
lb.TextYAlignment = Enum.TextYAlignment.Top
lb.Text = "Топ игроков: …"
local function updTop()
	local f = ev:FindFirstChild("GetTop")
	if f then
		local s = f:InvokeServer()
		if s and s ~= "" then lb.Text = "Топ игроков:\n" .. s end
	end
end
task.spawn(function()
	while task.wait(15) do updTop() end
end)
updTop()

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(220, 90)
btn.AnchorPoint = Vector2.new(0.5, 1)
btn.Position = UDim2.new(0.5, 0, 1, -30)
btn.BackgroundColor3 = Color3.fromRGB(255, 200, 40)
btn.TextColor3 = Color3.fromRGB(30, 20, 60)
btn.TextSize = 26
btn.Font = Enum.Font.GothamBold
btn.Text = RS:WaitForChild("ActionLabel").Value
btn.MouseButton1Click:Connect(function()
	ev.Action:FireServer()
	local down = TweenService:Create(btn, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingStyle.Out), {Size = UDim2.fromOffset(195, 82)})
	local up = TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingStyle.Out), {Size = UDim2.fromOffset(220, 90)})
	down:Play()
	down.Completed:Connect(function() up:Play() end)
end)

local toast = Instance.new("TextLabel", gui)
toast.Size = UDim2.fromOffset(340, 40)
toast.Position = UDim2.new(0.5, -170, 0, 64)
toast.BackgroundColor3 = Color3.fromRGB(20, 60, 40)
toast.TextColor3 = Color3.new(1, 1, 1)
toast.TextSize = 16
toast.Visible = false
local function showToast(msg)
	toast.Text = msg
	toast.Visible = true
	task.delay(2.5, function() toast.Visible = false end)
end
ev.Notify.OnClientEvent:Connect(showToast)

local panel = Instance.new("Frame", gui)
panel.Position = UDim2.new(1, -240, 0.5, -100)
panel.BackgroundColor3 = Color3.fromRGB(40, 30, 80)
panel.BorderSizePixel = 0
local layout = Instance.new("UIListLayout", panel)
layout.Padding = UDim.new(0, 6)
local n = 0
for item in string.gmatch(RS:WaitForChild("ShopItems").Value, "[^;]+") do
	local id, label = string.match(item, "([^|]+)|(.+)")
	n += 1
	local b = Instance.new("TextButton", panel)
	b.Size = UDim2.new(1, -16, 0, 44)
	b.LayoutOrder = n
	b.BackgroundColor3 = Color3.fromRGB(90, 70, 180)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 14
	b.Text = label
	b.MouseButton1Click:Connect(function() ev.Buy:InvokeServer(tonumber(id)) end)
end
panel.Size = UDim2.fromOffset(230, 16 + n * 50)

local rpanel = Instance.new("Frame", gui)
rpanel.Position = UDim2.new(1, -240, 0, 64)
rpanel.BackgroundColor3 = Color3.fromRGB(60, 45, 10)
rpanel.BorderSizePixel = 0
local rlayout = Instance.new("UIListLayout", rpanel)
rlayout.Padding = UDim.new(0, 6)
local rn = 0
for item in string.gmatch(RS:WaitForChild("RobuxItems").Value, "[^;]+") do
	local id, label = string.match(item, "([^|]+)|(.+)")
	rn += 1
	local b = Instance.new("TextButton", rpanel)
	b.Size = UDim2.new(1, -16, 0, 44)
	b.LayoutOrder = rn
	b.BackgroundColor3 = Color3.fromRGB(255, 190, 40)
	b.TextColor3 = Color3.fromRGB(60, 40, 0)
	b.TextSize = 14
	b.Text = label
	b.MouseButton1Click:Connect(function()
		game:GetService("MarketplaceService"):PromptProductPurchase(player, tonumber(id))
	end)
end
rpanel.Size = UDim2.fromOffset(230, 16 + rn * 50)
rpanel.Visible = rn > 0

local quests = Instance.new("TextLabel", gui)
quests.Size = UDim2.fromOffset(290, 190)
quests.Position = UDim2.new(0, 10, 0.5, -95)
quests.AnchorPoint = Vector2.new(0, 0.5)
quests.BackgroundColor3 = Color3.fromRGB(25, 20, 50)
quests.TextColor3 = Color3.new(1, 1, 1)
quests.TextSize = 12
quests.TextXAlignment = Enum.TextXAlignment.Left
quests.TextYAlignment = Enum.TextYAlignment.Top
quests.Text = "Задания: …"
local function updQuests()
	local f = ev:FindFirstChild("GetQuests")
	if f then
		local s = f:InvokeServer()
		if s and s ~= "" then quests.Text = "Задания:\n" .. s end
	end
end
task.spawn(function()
	while task.wait(10) do updQuests() end
end)
updQuests()

local codeBox = Instance.new("TextBox", gui)
codeBox.Size = UDim2.fromOffset(180, 34)
codeBox.Position = UDim2.new(0, 10, 0.5, 100)
codeBox.AnchorPoint = Vector2.new(0, 0.5)
codeBox.BackgroundColor3 = Color3.fromRGB(25, 20, 50)
codeBox.TextColor3 = Color3.new(1, 1, 1)
codeBox.PlaceholderText = "Промокод..."
codeBox.Text = ""
codeBox.TextSize = 14
local codeBtn = Instance.new("TextButton", gui)
codeBtn.Size = UDim2.fromOffset(90, 34)
codeBtn.Position = UDim2.new(0, 196, 0.5, 100)
codeBtn.AnchorPoint = Vector2.new(0, 0.5)
codeBtn.BackgroundColor3 = Color3.fromRGB(90, 70, 180)
codeBtn.TextColor3 = Color3.new(1, 1, 1)
codeBtn.Text = "OK"
codeBtn.MouseButton1Click:Connect(function()
	local r = ev:FindFirstChild("Redeem")
	if r and codeBox.Text ~= "" then
		showToast(r:InvokeServer(codeBox.Text))
		codeBox.Text = ""
	end
end)

local lastCoins = 0
local function upd()
	local ls = player:FindFirstChild("leaderstats")
	local c = ls and ls:FindFirstChild("Coins") and ls.Coins.Value or 0
	counter.Text = "Монеты: " .. c
	local delta = c - lastCoins
	lastCoins = c
	if delta > 0 and fxOn then
		local f = Instance.new("TextLabel", gui)
		f.BackgroundTransparency = 1
		f.Text = "+" .. delta
		f.TextColor3 = Color3.fromRGB(120, 255, 140)
		f.TextStrokeTransparency = 0.3
		f.TextSize = 28
		f.Font = Enum.Font.GothamBold
		f.Size = UDim2.fromOffset(140, 40)
		f.Position = UDim2.new(0.5, math.random(-100, 60), 0.72, math.random(-12, 12))
		local tw = TweenService:Create(f, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingStyle.Out), {Position = UDim2.new(0.5, f.Position.X.Offset, 0.5, 0), TextTransparency = 1})
		tw:Play()
		tw.Completed:Connect(function() f:Destroy() end)
	end
end
player:WaitForChild("leaderstats").Coins.Changed:Connect(upd)
upd()

local function showTutorial()
	local ls = player:WaitForChild("leaderstats")
	local td = ls:WaitForChild("TutorialDone", 10)
	if td and td.Value then return end
	local ov = Instance.new("Frame", gui)
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundColor3 = Color3.fromRGB(10, 8, 25)
	ov.BackgroundTransparency = 0.35
	ov.ZIndex = 10
	local box = Instance.new("Frame", ov)
	box.Size = UDim2.fromOffset(380, 240)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.new(0.5, 0, 0.5, 0)
	box.BackgroundColor3 = Color3.fromRGB(30, 25, 60)
	local txt = Instance.new("TextLabel", box)
	txt.Size = UDim2.new(1, -24, 1, -70)
	txt.Position = UDim2.fromOffset(12, 12)
	txt.BackgroundTransparency = 1
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.TextSize = 16
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextYAlignment = Enum.TextYAlignment.Top
	txt.Text = "Добро пожаловать!\n1. Жми большую кнопку снизу — получаешь монеты.\n2. Справа — магазин улучшений за монеты и золотой блок за R$.\n3. Слева — задания дня/недели и топ игроков.\n4. Заходи каждый день: 7-й день подряд даёт бонус x7!"
	local ok = Instance.new("TextButton", box)
	ok.Size = UDim2.fromOffset(170, 46)
	ok.AnchorPoint = Vector2.new(0.5, 1)
	ok.Position = UDim2.new(0.5, 0, 1, -12)
	ok.BackgroundColor3 = Color3.fromRGB(255, 200, 40)
	ok.TextColor3 = Color3.fromRGB(30, 20, 60)
	ok.Text = "Понятно!"
	ok.TextSize = 18
	ok.Font = Enum.Font.GothamBold
	ok.MouseButton1Click:Connect(function()
		local d = ev:FindFirstChild("DoneTutorial")
		if d then d:FireServer() end
		ov:Destroy()
	end)
end
task.delay(1, showTutorial)

local function updVip()
	local ls = player:FindFirstChild("leaderstats")
	local c = ls and ls:FindFirstChild("Coins") and ls.Coins.Value or 0
	local vip = ls and ls:FindFirstChild("X2") and ls.X2.Value
	counter.Text = (vip and "👑 " or "") .. "Монеты: " .. c
end
player:WaitForChild("leaderstats").Coins.Changed:Connect(updVip)
local x2v = player:WaitForChild("leaderstats"):WaitForChild("X2", 10)
if x2v then x2v.Changed:Connect(updVip) end
updVip()

local loadOv = Instance.new("Frame", gui)
loadOv.Size = UDim2.fromScale(1, 1)
loadOv.BackgroundColor3 = Color3.fromRGB(10, 8, 25)
loadOv.ZIndex = 20
local loadTxt = Instance.new("TextLabel", loadOv)
loadTxt.Size = UDim2.fromOffset(320, 50)
loadTxt.AnchorPoint = Vector2.new(0.5, 0.5)
loadTxt.Position = UDim2.new(0.5, 0, 0.5, 0)
loadTxt.BackgroundTransparency = 1
loadTxt.TextColor3 = Color3.new(1, 1, 1)
loadTxt.TextSize = 24
loadTxt.Font = Enum.Font.GothamBold
loadTxt.Text = "Загрузка..."
task.spawn(function()
	player:WaitForChild("leaderstats")
	RS:WaitForChild("ActionLabel")
	loadOv:Destroy()
end)

local flash = Instance.new("Frame", gui)
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = Color3.fromRGB(255, 240, 150)
flash.BackgroundTransparency = 1
flash.ZIndex = 5
local lastC2 = 0
player:WaitForChild("leaderstats").Coins.Changed:Connect(function()
	local ls = player:FindFirstChild("leaderstats")
	local c = ls and ls:FindFirstChild("Coins") and ls.Coins.Value or 0
	local delta = c - lastC2
	lastC2 = c
	if delta >= 100 then
		flash.BackgroundTransparency = 0.75
		local tw = TweenService:Create(flash, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingStyle.Out), {BackgroundTransparency = 1})
		tw:Play()
	end
end)

local resetBtn = Instance.new("TextButton", gui)
resetBtn.Size = UDim2.fromOffset(130, 30)
resetBtn.AnchorPoint = Vector2.new(1, 1)
resetBtn.Position = UDim2.new(1, -10, 1, -10)
resetBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 40)
resetBtn.TextColor3 = Color3.new(1, 1, 1)
resetBtn.TextSize = 12
resetBtn.Text = "Сбросить"
local armed = false
resetBtn.MouseButton1Click:Connect(function()
	if not armed then
		armed = true
		resetBtn.Text = "Точно? ещё раз"
		task.delay(5, function() armed = false; resetBtn.Text = "Сбросить" end)
	else
		local r = ev:FindFirstChild("ResetMe")
		if r then r:FireServer() end
		armed = false
		resetBtn.Text = "Сбросить"
	end
end)

local function fmtT(s) return string.format("%d:%02d", math.floor(s / 60), s % 60) end

local evLbl = Instance.new("TextLabel", gui)
evLbl.Size = UDim2.fromOffset(320, 26)
evLbl.AnchorPoint = Vector2.new(0.5, 0)
evLbl.Position = UDim2.new(0.5, 0, 0, 60)
evLbl.BackgroundColor3 = Color3.fromRGB(30, 20, 50)
evLbl.BackgroundTransparency = 0.35
evLbl.TextColor3 = Color3.fromRGB(255, 230, 120)
evLbl.TextSize = 15
evLbl.Font = Enum.Font.GothamBold
evLbl.Text = ""

local function updEv()
	local ls = player:FindFirstChild("leaderstats")
	local e = ls and ls:FindFirstChild("Event")
	local v = e and e.Value or ""
	local parts = string.split(v, "|")
	if parts[1] == "A" then
		evLbl.Text = "⚡ " .. tostring(parts[2]) .. " — осталось " .. tostring(parts[3]) .. "с"
		evLbl.TextColor3 = Color3.fromRGB(255, 220, 90)
	elseif parts[1] == "N" then
		evLbl.Text = "Следующий ивент через " .. fmtT(tonumber(parts[2]) or 0)
		evLbl.TextColor3 = Color3.fromRGB(160, 200, 255)
	else
		evLbl.Text = ""
	end
end
task.spawn(function()
	while true do task.wait(1) updEv() end
end)

local sesLbl = Instance.new("TextLabel", gui)
sesLbl.Size = UDim2.fromOffset(120, 22)
sesLbl.AnchorPoint = Vector2.new(0, 1)
sesLbl.Position = UDim2.new(0, 10, 1, -46)
sesLbl.BackgroundTransparency = 1
sesLbl.TextColor3 = Color3.fromRGB(200, 200, 210)
sesLbl.TextSize = 12
sesLbl.Text = ""
local t0 = os.time()
task.spawn(function()
	while true do
		task.wait(1)
		sesLbl.Text = "Сессия " .. fmtT(os.time() - t0)
	end
end)
