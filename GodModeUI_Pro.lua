-- ======================================
--        GOD MODE UI - PRO CLEAN
-- ======================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- SETTINGS
local Settings = {
    Aimbot = false,
    ESP = false,
    Fly = false,
    NoClip = false,
    WallCheck = true
}

-- UI BASE
local gui = Instance.new("ScreenGui")
gui.Name = "GodUI"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = game.CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- MAIN FRAME
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 260, 0, 340)
main.Position = UDim2.new(0.5, -130, 0.5, -170)
main.BackgroundColor3 = Color3.fromRGB(18,18,30)
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

-- TITLE
local title = Instance.new("TextLabel")
title.Parent = main
title.Size = UDim2.new(1,0,0,40)
title.BackgroundColor3 = Color3.fromRGB(25,25,40)
title.Text = "GOD MODE"
title.TextColor3 = Color3.fromRGB(0,200,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16

-- DRAG
local dragging, dragStart, startPos
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = i.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- BUTTON CREATOR
local function createToggle(text, y, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = main
    btn.Size = UDim2.new(1,-20,0,40)
    btn.Position = UDim2.new(0,10,0,y)
    btn.BackgroundColor3 = Color3.fromRGB(30,30,50)
    btn.Text = text.." [OFF]"
    btn.TextColor3 = Color3.fromRGB(200,200,255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = text.." ["..(state and "ON" or "OFF").."]"
        TweenService:Create(btn, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Color3.fromRGB(0,200,120) or Color3.fromRGB(30,30,50)
        }):Play()
        callback(state)
    end)
end

-- BUTTONS
createToggle("Aimbot", 60, function(v) Settings.Aimbot = v end)
createToggle("ESP", 110, function(v) Settings.ESP = v end)
createToggle("Fly", 160, function(v) Settings.Fly = v end)
createToggle("NoClip", 210, function(v) Settings.NoClip = v end)

-- AIMBOT WITH WALL CHECK
local function isVisible(part, character)
    if not Settings.WallCheck then return true end
    local origin = Camera.CFrame.Position
    local direction = (part.Position - origin)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist

    local result = workspace:Raycast(origin, direction, rayParams)
    if result then
        return result.Instance:IsDescendantOf(character)
    end
    return true
end

local function getTarget()
    local closest, dist = nil, math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local head = p.Character:FindFirstChild("Head")
            if head and isVisible(head, p.Character) then
                local mag = (head.Position - Camera.CFrame.Position).Magnitude
                if mag < dist then
                    dist = mag
                    closest = head
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if Settings.Aimbot and UIS:IsKeyDown(Enum.KeyCode.RightControl) then
        local t = getTarget()
        if t then
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.new(Camera.CFrame.Position, t.Position), 0.2
            )
        end
    end
end)

-- ESP
RunService.Heartbeat:Connect(function()
    if Settings.ESP then
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and not p.Character:FindFirstChild("ESP") then
                local bill = Instance.new("BillboardGui")
                bill.Name = "ESP"
                bill.Size = UDim2.new(0,100,0,20)
                bill.Adornee = p.Character:FindFirstChild("Head")
                bill.AlwaysOnTop = true
                bill.Parent = p.Character

                local txt = Instance.new("TextLabel")
                txt.Parent = bill
                txt.Size = UDim2.new(1,0,1,0)
                txt.BackgroundTransparency = 1
                txt.Text = p.Name
                txt.TextColor3 = Color3.fromRGB(0,200,255)
                txt.Font = Enum.Font.GothamBold
                txt.TextSize = 12
            end
        end
    end
end)

-- FLY
RunService.Heartbeat:Connect(function()
    if Settings.Fly then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.Velocity = Camera.CFrame.LookVector * 60
        end
    end
end)

-- NOCLIP
RunService.Stepped:Connect(function()
    if Settings.NoClip then
        local char = LocalPlayer.Character
        if char then
            for _,v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end
end)

print("[GOD MODE PRO] Loaded")
