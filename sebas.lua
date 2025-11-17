-- Client: StarterGui > LocalScript
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Sebas_SpawnFake")

local AutoOnPickup = false -- si true, se activa automáticamente al agarrar el Tool llamado "Brainrot"
local active = false      -- si la "falsa reputación" está activa
local currentFakeInfo = nil -- guarda info si quieres borrar después

-- UTIL: hacer al jugador local invisible (pero manteniendo control)
local function setLocalInvisible(state)
    local char = player.Character
    if not char then return end
    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            if state then
                part.LocalTransparencyModifier = 1
                part.CanCollide = false
            else
                part.LocalTransparencyModifier = 0
                part.CanCollide = true
            end
        elseif part:IsA("Decal") or part:IsA("Texture") then
            if state then
                -- opcional: ocultar decals
                pcall(function() part.Transparency = 1 end)
            else
                pcall(function() part.Transparency = 0 end)
            end
        end
    end
end

-- ACTIVAR: solicita al servidor crear la réplica en la posición actual (o en la posición donde se agarró)
local function activateAtPosition(pos)
    if active then return end
    active = true
    setLocalInvisible(true)
    remote:FireServer(pos)
end

-- DESACTIVAR: restaura visibilidad local
local function deactivate()
    if not active then return end
    active = false
    setLocalInvisible(false)
end

-- DETECCIÓN: al tomar un Tool llamado "Brainrot" (ajusta el nombre si tu item se llama distinto)
local function onToolAdded(tool)
    if not tool or not tool:IsA("Tool") then return end
    local lower = tool.Name:lower()
    if lower:find("brainrot") or lower:find("brain") or lower:find("rot") then
        -- si AutoOnPickup activado, activar automáticamente
        if AutoOnPickup then
            -- Usamos la posición actual del HumanoidRootPart al momento de pickup
            local char = player.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    activateAtPosition(hrp.Position)
                end
            end
        end
    end
end

-- Conectar detección en Backpack y Character (para detectar pick up y equip)
player.Backpack.ChildAdded:Connect(onToolAdded)
player.CharacterAdded:Connect(function(char)
    char.ChildAdded:Connect(onToolAdded)
end)

-- ========== GUI (SEBAS HUB) ==========

local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.ResetOnSpawn = false
screenGui.Name = "SebasHub"

-- Botón movible (cuando está cerrado)
local openBtn = Instance.new("ImageButton", screenGui)
openBtn.Size = UDim2.new(0,130,0,50)
openBtn.Position = UDim2.new(0.05,0,0.25,0)
openBtn.Image = "rbxassetid://8045196294"
openBtn.ScaleType = Enum.ScaleType.Crop
openBtn.AutoButtonColor = true

local btnText = Instance.new("TextLabel", openBtn)
btnText.Size = UDim2.fromScale(1,1)
btnText.BackgroundTransparency = 1
btnText.Text = "SEBAS HUB"
btnText.Font = Enum.Font.GothamBold
btnText.TextColor3 = Color3.fromRGB(255,255,0)
btnText.TextScaled = true

-- Hacer movible el botón
do
    local dragging, dragStart, startPos
    openBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = openBtn.Position
        end
    end)
    openBtn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            openBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Frame principal (movible)
local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0,300,0,200)
frame.Position = UDim2.new(0.12,0,0.25,0)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Visible = false
Instance.new("UICorner", frame)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "SEBAS HUB"
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255,255,0)
title.TextScaled = true

-- Hacer movible el frame
do
    local dragging, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    frame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

openBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

-- Botones en el frame
local autoToggle = Instance.new("TextButton", frame)
autoToggle.Size = UDim2.new(0,220,0,40)
autoToggle.Position = UDim2.new(0.5,-110,0.3,0)
autoToggle.Text = "AutoOnPickup: OFF"
autoToggle.Font = Enum.Font.GothamBold
autoToggle.TextScaled = true
Instance.new("UICorner", autoToggle)
autoToggle.BackgroundColor3 = Color3.fromRGB(70,70,70)

local activateBtn = Instance.new("TextButton", frame)
activateBtn.Size = UDim2.new(0,220,0,40)
activateBtn.Position = UDim2.new(0.5,-110,0.55,0)
activateBtn.Text = "Activar ahora"
activateBtn.Font = Enum.Font.GothamBold
activateBtn.TextScaled = true
Instance.new("UICorner", activateBtn)
activateBtn.BackgroundColor3 = Color3.fromRGB(100,100,100)

local deactivateBtn = Instance.new("TextButton", frame)
deactivateBtn.Size = UDim2.new(0,220,0,30)
deactivateBtn.Position = UDim2.new(0.5,-110,0.82,0)
deactivateBtn.Text = "Desactivar"
deactivateBtn.Font = Enum.Font.GothamBold
deactivateBtn.TextScaled = true
Instance.new("UICorner", deactivateBtn)
deactivateBtn.BackgroundColor3 = Color3.fromRGB(140,60,60)

autoToggle.MouseButton1Click:Connect(function()
    AutoOnPickup = not AutoOnPickup
    autoToggle.Text = "AutoOnPickup: " .. (AutoOnPickup and "ON" or "OFF")
end)

activateBtn.MouseButton1Click:Connect(function()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    -- activamos en la posición actual
    activateAtPosition(hrp.Position)
end)

deactivateBtn.MouseButton1Click:Connect(deactivate)
