local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local ev = RS:WaitForChild("GameEvents")

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false

local counter = Instance.new("TextLabel", gui)
counter.Size = UDim2.fromOffset(240, 46)
counter.Position = UDim2.new(0.5, -120, 0, 10)
counter.BackgroundColor3 = Color3.fromRGB(25, 20, 50)
counter.TextColor3 = Color3.new(1, 1, 1)
counter.TextSize = 22
counter.Font = Enum.Font.GothamBold

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(220, 90)
btn.AnchorPoint = Vector2.new(0.5, 1)
btn.Position = UDim2.new(0.5, 0, 1, -30)
btn.BackgroundColor3 = Color3.fromRGB(255, 200, 40)
btn.TextColor3 = Color3.fromRGB(30, 20, 60)
btn.TextSize = 26
btn.Font = Enum.Font.GothamBold
btn.Text = RS:WaitForChild("ActionLabel").Value
btn.MouseButton1Click:Connect(function() ev.Action:FireServer() end)

local toast = Instance.new("TextLabel", gui)
toast.Size = UDim2.fromOffset(340, 40)
toast.Position = UDim2.new(0.5, -170, 0, 64)
toast.BackgroundColor3 = Color3.fromRGB(20, 60, 40)
toast.TextColor3 = Color3.new(1, 1, 1)
toast.TextSize = 16
toast.Visible = false
ev.Notify.OnClientEvent:Connect(function(msg)
	toast.Text = msg
	toast.Visible = true
	task.delay(2, function() toast.Visible = false end)
end)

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

local function upd()
	local ls = player:FindFirstChild("leaderstats")
	counter.Text = "Монеты: " .. (ls and ls:FindFirstChild("Coins") and ls.Coins.Value or 0)
end
player:WaitForChild("leaderstats").Coins.Changed:Connect(upd)
upd()
