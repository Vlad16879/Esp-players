-- Поместить в StarterPlayerScripts или в инвентарь игрока

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Создаем интерфейс для карты
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerMapGui"
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.3, 0, 0.3, 0)
frame.Position = UDim2.new(0.7, 0, 0.1, 0)
frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.2)
frame.BackgroundTransparency = 0.5
frame.BorderSizePixel = 2
frame.Parent = screenGui

local mapFrame = Instance.new("Frame")
mapFrame.Size = UDim2.new(0.9, 0, 0.9, 0)
mapFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
mapFrame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.1)
mapFrame.Parent = frame

local title = Instance.new("TextLabel")
title.Text = "Карта игроков"
title.Size = UDim2.new(1, 0, 0.1, 0)
title.Position = UDim2.new(0, 0, -0.1, 0)
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1
title.Parent = frame

-- Таблица для хранения элементов игроков
local playerMarkers = {}

local function updatePlayerMarkers()
    -- Очищаем старые маркеры
    for _, marker in pairs(playerMarkers) do
        marker:Destroy()
    end
    playerMarkers = {}
    
    -- Получаем всех игроков
    local players = Players:GetPlayers()
    
    for _, player in ipairs(players) do
        if player ~= localPlayer and player.Character then
            local character = player.Character
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            
            if humanoid then
                -- Создаем маркер для игрока
                local marker = Instance.new("Frame")
                marker.Size = UDim2.new(0.02, 0, 0.02, 0)
                marker.AnchorPoint = Vector2.new(0.5, 0.5)
                marker.BackgroundColor3 = player.TeamColor.Color
                marker.BorderSizePixel = 0
                marker.Parent = mapFrame
                
                -- Добавляем текст с именем и здоровьем
                local label = Instance.new("TextLabel")
                label.Text = player.Name .. " (" .. humanoid.Health .. "/" .. humanoid.MaxHealth .. ")"
                label.Size = UDim2.new(2, 0, 1, 0)
                label.Position = UDim2.new(1, 0, 0, 0)
                label.TextColor3 = Color3.new(1, 1, 1)
                label.TextScaled = true
                label.BackgroundTransparency = 1
                label.Parent = marker
                
                playerMarkers[player] = marker
            end
        end
    end
end

local function updatePositions()
    if not localPlayer.Character then return end
    
    local localRoot = localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not localRoot then return end
    
    local localPosition = localRoot.Position
    
    for player, marker in pairs(playerMarkers) do
        if player.Character then
            local character = player.Character
            local rootPart = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            
            if rootPart and humanoid then
                -- Обновляем позицию маркера
                local offset = (rootPart.Position - localPosition) / 50 -- Масштабирование
                marker.Position = UDim2.new(0.5, offset.X, 0.5, -offset.Z)
                
                -- Обновляем здоровье
                local label = marker:FindFirstChildOfClass("TextLabel")
                if label then
                    label.Text = player.Name .. " (" .. math.floor(humanoid.Health) .. "/" .. humanoid.MaxHealth .. ")"
                end
            end
        end
    end
end

-- Обновляем маркеры при подключении/отключении игроков
Players.PlayerAdded:Connect(updatePlayerMarkers)
Players.PlayerRemoving:Connect(function(player)
    if playerMarkers[player] then
        playerMarkers[player]:Destroy()
        playerMarkers[player] = nil
    end
end)

-- Первоначальное создание маркеров
updatePlayerMarkers()

-- Обновляем позиции каждые кадр
game:GetService("RunService").RenderStepped:Connect(updatePositions)
