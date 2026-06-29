-- ============================================
-- SILENT AIM + ESP - SOUTH BRONX
-- Version: 3.0 (Full Feature)
-- Compatible: Xeno, Solara, Wave, Delta
-- ============================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Drawing = Drawing or require(game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("DrawLib"))

-- ============================================
-- KONFIGURASI
-- ============================================
local CONFIG = {
    FOV_RADIUS = 350,
    AIM_BONE = "Head",
    TOGGLE_KEY = Enum.KeyCode.LeftControl,
    ESP_ENABLED = true,
    ESP_COLOR = Color3.fromRGB(0, 255, 0),
    ESP_BOX = true,
    ESP_LINE = true,
    ESP_HEALTH = true,
}

-- ============================================
-- VARIABEL GLOBAL
-- ============================================
local closestPlayer = nil
local silentAimEnabled = true
local espEnabled = true
local mousePos = Vector2.new()
local espObjects = {}

-- ============================================
-- TOGGLE UI (On/Off Display)
-- ============================================
local function CreateToggleUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AimESPUI"
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    -- Main Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 220, 0, 100)
    MainFrame.Position = UDim2.new(0, 10, 0, 50)
    MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    MainFrame.BackgroundTransparency = 0.15
    MainFrame.BorderSizePixel = 1
    MainFrame.BorderColor3 = Color3.fromRGB(0, 255, 200)
    MainFrame.Parent = ScreenGui
    
    -- Title
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 25)
    Title.BackgroundTransparency = 1
    Title.Text = "⚡ Silent Aim + ESP"
    Title.TextColor3 = Color3.fromRGB(0, 255, 200)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MainFrame
    
    -- Silent Aim Toggle
    local SA_Button = Instance.new("TextButton")
    SA_Button.Size = UDim2.new(0, 100, 0, 30)
    SA_Button.Position = UDim2.new(0, 10, 0, 30)
    SA_Button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    SA_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
    SA_Button.Text = "🔴 Silent Aim: ON"
    SA_Button.TextScaled = true
    SA_Button.Font = Enum.Font.GothamBold
    SA_Button.BorderSizePixel = 0
    SA_Button.Parent = MainFrame
    
    -- ESP Toggle
    local ESP_Button = Instance.new("TextButton")
    ESP_Button.Size = UDim2.new(0, 100, 0, 30)
    ESP_Button.Position = UDim2.new(0, 115, 0, 30)
    ESP_Button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    ESP_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
    ESP_Button.Text = "🔴 ESP: ON"
    ESP_Button.TextScaled = true
    ESP_Button.Font = Enum.Font.GothamBold
    ESP_Button.BorderSizePixel = 0
    ESP_Button.Parent = MainFrame
    
    -- FOV Circle
    local FOVCircle = Instance.new("Frame")
    FOVCircle.Size = UDim2.new(0, CONFIG.FOV_RADIUS * 2, 0, CONFIG.FOV_RADIUS * 2)
    FOVCircle.Position = UDim2.new(0.5, -CONFIG.FOV_RADIUS, 0.5, -CONFIG.FOV_RADIUS)
    FOVCircle.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    FOVCircle.BackgroundTransparency = 0.9
    FOVCircle.BorderSizePixel = 1
    FOVCircle.BorderColor3 = Color3.fromRGB(255, 0, 0)
    FOVCircle.Visible = true
    FOVCircle.Parent = ScreenGui
    
    -- Toggle Logic
    SA_Button.MouseButton1Click:Connect(function()
        silentAimEnabled = not silentAimEnabled
        SA_Button.Text = silentAimEnabled and "🔴 Silent Aim: ON" or "⚪ Silent Aim: OFF"
        SA_Button.BackgroundColor3 = silentAimEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        FOVCircle.Visible = silentAimEnabled
        print("[SA] Silent Aim:", silentAimEnabled and "ON" or "OFF")
    end)
    
    ESP_Button.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        ESP_Button.Text = espEnabled and "🔴 ESP: ON" or "⚪ ESP: OFF"
        ESP_Button.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        if not espEnabled then
            for _, obj in pairs(espObjects) do
                if obj and obj.Remove then obj:Remove() end
            end
            espObjects = {}
        end
        print("[ESP] ESP:", espEnabled and "ON" or "OFF")
    end)
    
    return { SA_Button, ESP_Button, FOVCircle, MainFrame }
end

local ui = CreateToggleUI()

-- ============================================
-- ESP SYSTEM (Drawing Library)
-- ============================================
local function CreateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character then
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                local headPart = character:FindFirstChild("Head")
                
                if rootPart and headPart then
                    -- Box ESP
                    local box = Drawing.new("Square")
                    box.Thickness = 1
                    box.Color = CONFIG.ESP_COLOR
                    box.Filled = false
                    box.Visible = false
                    
                    -- Line to player
                    local line = Drawing.new("Line")
                    line.Thickness = 1
                    line.Color = Color3.fromRGB(255, 255, 255)
                    line.Visible = false
                    
                    -- Health Bar
                    local healthBar = Drawing.new("Line")
                    healthBar.Thickness = 3
                    healthBar.Color = Color3.fromRGB(0, 255, 0)
                    healthBar.Visible = false
                    
                    espObjects[player] = {
                        Box = box,
                        Line = line,
                        Health = healthBar,
                        Character = character,
                        Root = rootPart,
                        Head = headPart,
                    }
                end
            end
        end
    end
end

-- Update ESP setiap frame
RunService.RenderStepped:Connect(function()
    if not espEnabled then return end
    
    local players = Players:GetPlayers()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in ipairs(players) do
        if player ~= LocalPlayer then
            local data = espObjects[player]
            if data and data.Character and data.Root then
                local screenPos, onScreen = Camera:WorldToViewportPoint(data.Root.Position)
                
                if onScreen then
                    -- Update Box
                    local scale = 4 / (screenPos.Z or 1)
                    local size = Vector2.new(40 * scale, 60 * scale)
                    local pos = Vector2.new(screenPos.X - size.X / 2, screenPos.Y - size.Y)
                    
                    data.Box.Position = pos
                    data.Box.Size = size
                    data.Box.Visible = true
                    data.Box.Color = CONFIG.ESP_COLOR
                    
                    -- Update Line
                    data.Line.From = Vector2.new(center.X, center.Y + 100)
                    data.Line.To = Vector2.new(screenPos.X, screenPos.Y - 30)
                    data.Line.Visible = true
                    
                    -- Update Health
                    local humanoid = data.Character:FindFirstChild("Humanoid")
                    if humanoid then
                        local healthPercent = humanoid.Health / humanoid.MaxHealth
                        local healthColor = Color3.fromRGB(255 * (1 - healthPercent), 255 * healthPercent, 0)
                        data.Health.Color = healthColor
                        
                        local healthPos = Vector2.new(screenPos.X - 20 * scale, screenPos.Y - 30 * scale)
                        data.Health.From = healthPos
                        data.Health.To = Vector2.new(healthPos.X + 40 * scale * healthPercent, healthPos.Y)
                        data.Health.Visible = true
                    end
                else
                    data.Box.Visible = false
                    data.Line.Visible = false
                    data.Health.Visible = false
                end
            end
        end
    end
    
    -- Bersihkan ESP untuk player yang sudah tidak ada
    for player, data in pairs(espObjects) do
        if not player.Parent or not player.Character then
            if data.Box then data.Box:Remove() end
            if data.Line then data.Line:Remove() end
            if data.Health then data.Health:Remove() end
            espObjects[player] = nil
        end
    end
end)

-- ============================================
-- SILENT AIM CORE
-- ============================================
local function GetClosestPlayer()
    local closestDist = CONFIG.FOV_RADIUS
    local target = nil
    mousePos = UserInputService:GetMouseLocation()
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character then
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                    if onScreen then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                        if distance < closestDist then
                            closestDist = distance
                            target = player
                        end
                    end
                end
            end
        end
    end
    return target
end

-- Update target
RunService.RenderStepped:Connect(function()
    if silentAimEnabled then
        closestPlayer = GetClosestPlayer()
    else
        closestPlayer = nil
    end
end)

-- ============================================
-- FIX UNTUK EXECUTOR
-- ============================================
if not hookmetamethod then
    hookmetamethod = function(...) 
        print("[SA] hookmetamethod not supported, skipping...") 
        return function(...) end 
    end
end
if not getnamecallmethod then
    getnamecallmethod = function() return "FireServer" end
end

-- ============================================
-- HOOK FIRESERVER
-- ============================================
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local args = {...}
    local method = getnamecallmethod()
    
    if silentAimEnabled and method == "FireServer" then
        if type(self) == "Instance" and self.Name:match("Shoot") then
            local target = closestPlayer
            if target and target.Character then
                local targetPart = target.Character:FindFirstChild(CONFIG.AIM_BONE) 
                    or target.Character:FindFirstChild("HumanoidRootPart")
                if targetPart and args[2] and type(args[2]) == "Vector3" then
                    args[2] = targetPart.Position
                end
            end
        end
    end
    
    return oldNamecall(self, unpack(args))
end)

-- ============================================
-- INIT ESP
-- ============================================
Players.PlayerAdded:Connect(function(player)
    task.wait(0.5)
    if player ~= LocalPlayer then
        CreateESP()
    end
end)

CreateESP()

-- ============================================
-- PRINT INIT
-- ============================================
print("========================================")
print("[SA+ESP] Script Loaded Successfully!")
print("[SA+ESP] Press Left Control to toggle Silent Aim")
print("[SA+ESP] Click buttons on UI to toggle features")
print("========================================")
