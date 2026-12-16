-- ============================================================
--  Labubu Money Control — DELTA EXECUTOR EDITION (Client-Side)
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local ADMIN_ID = 5607929151
local MAX_MONEY = 9000000000000

local Amounts = {
    ["1K MONEY"] = 1000,
    ["10K MONEY"] = 10000,
    ["100K MONEY"] = 100000,
    ["1M MONEY"] = 1000000,
    ["5M MONEY"] = 5000000,
    ["50M MONEY"] = 50000000,
    ["1B MONEY"] = 1000000000,
    ["MAX MONEY"] = MAX_MONEY
}

local remote = ReplicatedStorage:FindFirstChild("LabubuMoneyEvent")
if not remote then
    pcall(function()
        remote = Instance.new("RemoteEvent")
        remote.Name = "LabubuMoneyEvent"
        remote.Parent = ReplicatedStorage
    end)
end

local function getMoney()
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    if not stats then
        stats = Instance.new("Folder")
        stats.Name = "leaderstats"
        stats.Parent = LocalPlayer
    end
    local money = stats:FindFirstChild("Money")
    if not money then
        money = Instance.new("IntValue")
        money.Name = "Money"
        money.Parent = stats
    end
    return money
end

local money = getMoney()

local gui = Instance.new("ScreenGui")
gui.Name = "LabubuMoneyGUI"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 430)
main.Position = UDim2.new(0.5, -150, 0.5, -215)
main.BackgroundColor3 = Color3.fromRGB(8, 12, 10)
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 255, 100)
stroke.Thickness = 2
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 45)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "MONEY CONTROL"
title.TextColor3 = Color3.fromRGB(0, 255, 100)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 30)
close.Position = UDim2.new(1, -42, 0, 7)
close.Text = "X"
close.Parent = main

local balance = Instance.new("TextLabel")
balance.Size = UDim2.new(1, -20, 0, 55)
balance.Position = UDim2.fromOffset(10, 52)
balance.BackgroundColor3 = Color3.fromRGB(15, 30, 20)
balance.TextColor3 = Color3.fromRGB(0, 255, 100)
balance.Font = Enum.Font.GothamBold
balance.TextSize = 19
balance.Parent = main

local container = Instance.new("ScrollingFrame")
container.Size = UDim2.new(1, -20, 1, -125)
container.Position = UDim2.fromOffset(10, 115)
container.BackgroundTransparency = 1
container.AutomaticCanvasSize = Enum.AutomaticSize.Y
container.Parent = main

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0.48, 0, 0, 58)
grid.CellPadding = UDim2.fromOffset(8, 8)
grid.Parent = container

local function addMoney(name)
    if LocalPlayer.UserId ~= ADMIN_ID then
        return
    end

    local amount = Amounts[name]
    if not amount then return end

    if name == "MAX MONEY" then
        money.Value = MAX_MONEY
    else
        money.Value = math.min(MAX_MONEY, money.Value + amount)
    end

    if remote then
        pcall(function()
            remote:FireServer(name)
        end)
    end
end

for name in pairs(Amounts) do
    local button = Instance.new("TextButton")
    button.Text = name
    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = Color3.fromRGB(12, 85, 43)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = container

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)

    button.Activated:Connect(function()
        addMoney(name)
    end)
end

local function update()
    balance.Text = "MONEY: " .. tostring(money.Value)
end

money:GetPropertyChangedSignal("Value"):Connect(update)
update()

close.Activated:Connect(function()
    gui:Destroy()
end)
