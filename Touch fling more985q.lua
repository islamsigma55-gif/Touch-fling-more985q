local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local flingEnabled = false
local connections = {}

-- Создаём GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlingGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 100)
Frame.Position = UDim2.new(0.5, -100, 0.1, 0)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "Touch Fling"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.9, 0, 0, 50)
ToggleButton.Position = UDim2.new(0.05, 0, 0.4, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
ToggleButton.Text = "ВКЛЮЧИТЬ FLING"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextScaled = true
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.Parent = Frame

-- Функция fling
local function flingCharacter(targetChar)
    if not targetChar or not targetChar:FindFirstChild("HumanoidRootPart") then return end
    if targetChar == player.Character then return end
    
    local root = targetChar.HumanoidRootPart
    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) -- сброс
    
    -- Мощный импульс
    root.AssemblyLinearVelocity = root.CFrame.LookVector * -100000000 + Vector3.new(0, 50000000, 0)
    
    -- Дополнительный BodyVelocity для надёжности
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.new(math.random(-50000000, 50000000), 100000000, math.random(-50000000, 50000000))
    bv.Parent = root
    game.Debris:AddItem(bv, 1)
end

-- Обработка касания
local function onCharacterAdded(char)
    if not char then return end
    
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            local conn = part.Touched:Connect(function(hit)
                if not flingEnabled then return end
                
                local targetChar = hit.Parent
                if targetChar and targetChar:FindFirstChild("Humanoid") then
                    flingCharacter(targetChar)
                end
            end)
            table.insert(connections, conn)
        end
    end
end

-- Переключение
ToggleButton.MouseButton1Click:Connect(function()
    flingEnabled = not flingEnabled
    
    if flingEnabled then
        ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        ToggleButton.Text = "FLING ВКЛЮЧЁН"
        print("Touch Fling ВКЛЮЧЁН | Сила: 100000000")
    else
        ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        ToggleButton.Text = "FLING ВЫКЛЮЧЕН"
        print("Touch Fling ВЫКЛЮЧЕН")
    end
end)

-- Инициализация
player.CharacterAdded:Connect(onCharacterAdded)

-- Если персонаж уже есть
if player.Character then
    onCharacterAdded(player.Character)
end

-- Очистка при выключении скрипта
ScreenGui.Destroying:Connect(function()
    for _, conn in pairs(connections) do
        conn:Disconnect()
    end
end)
