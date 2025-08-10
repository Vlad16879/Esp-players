local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Настройки карты
local currentZoom = 50 -- Базовая дистанция масштабирования (чем меньше, тем ближе)
local minZoom = 20 -- Минимальное приближение
local maxZoom = 100 -- Максимальное отдаление

-- Создаем интерфейс
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerMapGui"
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.35, 0, 0.4, 0)
frame.Position = UDim2.new(0.6, 0, 0.05, 0)
frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.2)
frame.BackgroundTransparency = 0.5
frame.BorderSizePixel = 2
frame.Parent = screenGui

local mapFrame = Instance.new("Frame")
mapFrame.Size = UDim2.new(0.9, 0, 0.8, 0)
mapFrame.Position = UDim2.new(0.05, 0, 0.15, 0)
mapFrame.BackgroundColor3 = Color3.new(0.05, 0.05, 0.1)
mapFrame.ClipsDescendants = true -- Обрезаем маркеры за пределами
mapFrame.Parent = frame

-- Кнопки для зума (для мобильных устройств)
local zoomInButton = Instance.new("TextButton")
zoomInButton.Text = "+"
zoomInButton.Size = UDim2.new(0.1, 0, 0.1, 0)
zoomInButton.Position = UDim2.new(0.8, 0, 0.05, 0)
zoomInButton.Parent = frame

local zoomOutButton = Instance.new("TextButton")
zoomOutButton.Text = "-"
zoomOutButton.Size = UDim2.new(0.1, 0, 0.1, 0)
zoomOutButton.Position = UDim2.new(0.9, 0, 0.05, 0)
zoomOutButton.Parent = frame

-- Остальной код (маркеры игроков) остается как в предыдущем скрипте...

-- Функция обновления позиций с учетом зума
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
                local offset = (rootPart.Position - localPosition) / currentZoom -- Используем переменную зума!
                marker.Position = UDim2.new(0.5, offset.X, 0.5, -offset.Z)
                
                local label = marker:FindFirstChildOfClass("TextLabel")
                if label then
                    label.Text = player.Name .. " ("..math.floor(humanoid.Health).."/"..humanoid.MaxHealth..")"
                end
            end
        end
    end
end

-- Управление зумом на ПК (колесико мыши)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseWheel then
        currentZoom = math.clamp(currentZoom - input.Position.Z*5, minZoom, maxZoom)
    end
end)

-- Управление зумом на мобильных устройствах
zoomInButton.MouseButton1Click:Connect(function()
    currentZoom = math.clamp(currentZoom - 5, minZoom, maxZoom)
end)

zoomOutButton.MouseButton1Click:Connect(function()
    currentZoom = math.clamp(currentZoom + 5, minZoom, maxZoom)
end)

-- Жесты для зума (двумя пальцами)
local touchStartDistance = nil
local function handleTouchInput(input, processed)
    if not processed and input.UserInputType == Enum.UserInputType.Touch then
        local touches = UserInputService:GetTouchInputs()
        
        if #touches == 2 then
            local pos1 = touches[1].Position
            local pos2 = touches[2].Position
            local currentDistance = (pos1 - pos2).Magnitude
            
            if input.UserInputState == Enum.UserInputState.Begin then
                touchStartDistance = currentDistance
            elseif input.UserInputState == Enum.UserInputState.Change and touchStartDistance then
                local delta = currentDistance - touchStartDistance
                currentZoom = math.clamp(currentZoom - delta/10, minZoom, maxZoom)
                touchStartDistance = currentDistance
            end
        end
    end
end

UserInputService.InputChanged:Connect(handleTouchInput)
