-- ============================================================
--  Labubu Money Control — Standalone Loadstring Edition
--  URL: https://narenalzy.github.io/labubu-script-v2/labubu.lua
-- ============================================================

local System = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local ADMIN_ID = 5607929151
local MAX_MONEY = 9000000000000
local Store = DataStoreService:GetDataStore("LabubuMoney_V4")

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

local remote
local _started = false

function System.Start()
    if _started then return System end
    _started = true

    remote = ReplicatedStorage:FindFirstChild("LabubuMoneyEvent")

    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = "LabubuMoneyEvent"
        remote.Parent = ReplicatedStorage
    end

    local loaded = {}
    local loading = {}
    local cooldown = {}
    local saving = {}

    local function save(player)
        if not loaded[player] then return end
        if saving[player] then return end

        local stats = player:FindFirstChild("leaderstats")
        local money = stats and stats:FindFirstChild("Money")
        if not money then return end

        saving[player] = true

        local ok, err = pcall(function()
            Store:UpdateAsync("Player_" .. player.UserId, function(oldValue)
                if typeof(oldValue) == "number" then
                    return math.clamp(math.floor(money.Value), 0, MAX_MONEY)
                end
                return math.clamp(math.floor(money.Value), 0, MAX_MONEY)
            end)
        end)

        saving[player] = nil

        if not ok then
            warn("Save failed:", err)
        end
    end

    local function saveSync(player)
        if not loaded[player] then return end

        local stats = player:FindFirstChild("leaderstats")
        local money = stats and stats:FindFirstChild("Money")
        if not money then return end

        local ok, err = pcall(function()
            Store:UpdateAsync("Player_" .. player.UserId, function(oldValue)
                if typeof(oldValue) == "number" then
                    return math.clamp(math.floor(money.Value), 0, MAX_MONEY)
                end
                return math.clamp(math.floor(money.Value), 0, MAX_MONEY)
            end)
        end)

        if not ok then
            warn("Save failed:", err)
        end
    end

    local function createGUI(player)
        local gui = Instance.new("ScreenGui")
        gui.Name = "LabubuMoneyGUI"
        gui.ResetOnSpawn = false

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
                remote:FireServer(name)
            end)
        end

        local money = player:WaitForChild("leaderstats"):WaitForChild("Money")

        local function update()
            balance.Text = "MONEY: " .. tostring(money.Value)
        end

        money:GetPropertyChangedSignal("Value"):Connect(update)
        update()

        close.Activated:Connect(function()
            gui:Destroy()
        end)

        gui.Parent = player:WaitForChild("PlayerGui")
    end

    Players.PlayerAdded:Connect(function(player)
        local stats = Instance.new("Folder")
        stats.Name = "leaderstats"
        stats.Parent = player

        local money = Instance.new("IntValue")
        money.Name = "Money"
        money.Parent = stats

        loading[player] = true

        local ok, data = pcall(function()
            return Store:GetAsync("Player_" .. player.UserId)
        end)

        if not ok then
            loading[player] = nil
            player:Kick("Money data failed to load. Rejoin.")
            return
        end

        money.Value = typeof(data) == "number"
            and math.clamp(math.floor(data), 0, MAX_MONEY)
            or 0

        loading[player] = nil
        loaded[player] = true

        createGUI(player)
    end)

    remote.OnServerEvent:Connect(function(player, request)
        if player.UserId ~= ADMIN_ID then return end
        if not loaded[player] then return end
        if typeof(request) ~= "string" then return end

        local now = os.clock()
        if cooldown[player] and now - cooldown[player] < 0.3 then
            return
        end
        cooldown[player] = now

        local amount = Amounts[request]
        if not amount then return end

        local money = player.leaderstats:FindFirstChild("Money")
        if not money then return end

        if request == "MAX MONEY" then
            money.Value = MAX_MONEY
        else
            money.Value = math.min(MAX_MONEY, money.Value + amount)
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        if loading[player] then
            local waited = 0
            while loading[player] and waited < 5 do
                task.wait(0.1)
                waited += 0.1
            end
        end

        saveSync(player)

        loaded[player] = nil
        loading[player] = nil
        cooldown[player] = nil
        saving[player] = nil
    end)

    task.spawn(function()
        while _started do
            task.wait(60)
            for _, player in ipairs(Players:GetPlayers()) do
                task.spawn(save, player)
            end
        end
    end)

    game:BindToClose(function()
        local pending = 0

        for _, player in ipairs(Players:GetPlayers()) do
            pending += 1
            task.spawn(function()
                if loading[player] then
                    local waited = 0
                    while loading[player] and waited < 5 do
                        task.wait(0.1)
                        waited += 0.1
                    end
                end

                saveSync(player)
                pending -= 1
            end)
        end

        local waited = 0
        while pending > 0 and waited < 25 do
            task.wait(0.1)
            waited += 0.1
        end
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            if not loaded[player] and not loading[player] then
                warn("Player already present during initialization:", player.Name)
            end
        end)
    end

    return System
end

function System.Stop()
    _started = false
    remote = nil
end

function System.IsStarted()
    return _started
end

function System.GetRemote()
    return remote
end

function System.GetConfig()
    return {
        ADMIN_ID = ADMIN_ID,
        MAX_MONEY = MAX_MONEY,
        Amounts = Amounts,
        StoreName = "LabubuMoney_V4"
    }
end

if not _G.LABUBU_NO_AUTOSTART and not _started then
    System.Start()
end

return System
