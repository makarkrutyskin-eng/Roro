-- SWILL Invisibility Dragger v1.0
-- Для внедрения через инжектор (Execute)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
if not player then return end

-- Создаём ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SWILL_GUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Главная кнопка
local button = Instance.new("ImageButton")
button.Size = UDim2.new(0, 100, 0, 100)  -- квадрат 100x100
button.Position = UDim2.new(0.5, -50, 0.5, -50) -- строго по центру
button.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
button.BackgroundTransparency = 0.2
button.BorderSizePixel = 0
button.Image = "rbxassetid://1234567890" -- если нет картинки, будет заливка
button.ImageTransparency = 1
button.Parent = screenGui

-- Текст на кнопке
local textLabel = Instance.new("TextLabel")
textLabel.Size = UDim2.new(1, 0, 1, 0)
textLabel.BackgroundTransparency = 1
textLabel.Text = "👻 НЕВИДИМОСТЬ"
textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
textLabel.TextScaled = true
textLabel.Font = Enum.Font.SourceSansBold
textLabel.Parent = button

-- Декоративный круглый ободок
local circle = Instance.new("ImageLabel")
circle.Size = UDim2.new(1, 10, 1, 10)
circle.Position = UDim2.new(0, -5, 0, -5)
circle.BackgroundTransparency = 1
circle.Image = "rbxassetid://5553940851" -- круглый градиент
circle.ImageTransparency = 0.5
circle.Parent = button

-- Состояние невидимости
local isInvisible = false

-- Функция переключения
local function toggleInvisibility()
    isInvisible = not isInvisible
    if player.Character then
        local hum = player.Character:FindFirstChild("Humanoid")
        if hum then
            hum.Visible = not isInvisible
        end
        -- Делаем все части прозрачными, если нужно полное исчезновение
        for _, part in ipairs(player.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = isInvisible and 1 or 0
            end
        end
    end
    -- Меняем цвет кнопки для обратной связи
    button.BackgroundColor3 = isInvisible and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(30, 30, 30)
    textLabel.Text = isInvisible and "🟢 ВКЛ" or "👻 НЕВИДИМОСТЬ"
end

-- Нажатие на кнопку
button.MouseButton1Click:Connect(toggleInvisibility)

-- === ПЕРЕТАСКИВАНИЕ ДЛЯ ТЕЛЕФОНА ===
local dragging = false
local dragStartPos, dragStartMouse, dragStartButtonPos

button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStartPos = input.Position
        dragStartButtonPos = button.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStartPos
        -- Пересчёт в UDim2 с учётом экрана
        local newX = dragStartButtonPos.X.Offset + delta.X
        local newY = dragStartButtonPos.Y.Offset + delta.Y
        button.Position = UDim2.new(0, newX, 0, newY)
    end
end)

-- Чтобы не вылетало за границы (опционально)
button.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Пересоздание при респавне
player.CharacterAdded:Connect(function(char)
    wait(0.5)
    if isInvisible then
        toggleInvisibility() -- сброс, чтобы применить заново
    end
end)

print("SWILL Invisibility Button loaded. Перетаскивай пальцем.")
