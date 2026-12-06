-- ==========================================
-- CHYPS MENU UI (Roblox Script)
-- ==========================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Hapus UI lama kalau ada
if LocalPlayer.PlayerGui:FindFirstChild("ChypsMenu") then
    LocalPlayer.PlayerGui.ChypsMenu:Destroy()
end

-- ==========================================
-- 1. GUI SETUP (Bikin Jendela Menu)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChypsMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 250, 0, 350)
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Biar bisa digeser
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- Judul Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "CHYPS MENU"
Title.TextColor3 = Color3.fromRGB(255, 180, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Container buat isi menu (Tombol)
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -20, 1, -60)
Content.Position = UDim2.new(0, 10, 0, 50)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 2
Content.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = Content

-- ==========================================
-- 2. FUNGSI BUAT NAMBAH FITUR
-- ==========================================
local function getChar()
    return LocalPlayer.Character
end

local function createButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 35)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Text = text
    btn.Parent = Content
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    btn.MouseButton1Click:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
        task.wait(0.1)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        callback()
    end)
end

local function createSlider(text, min, max, default, callback)
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, 0, 0, 50)
    sliderFrame.BackgroundTransparency = 1
    sliderFrame.Parent = Content

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. default
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 5)
    bar.Position = UDim2.new(0, 0, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    bar.Parent = sliderFrame

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
    fill.Parent = bar

    local dragBtn = Instance.new("TextButton")
    dragBtn.Size = UDim2.new(1, 0, 1, 20)
    dragBtn.BackgroundTransparency = 1
    dragBtn.Text = ""
    dragBtn.Parent = sliderFrame
    
    dragBtn.MouseButton1Down:Connect(function()
        local dragging = true
        UIS.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local mouseX = input.Position.X
                local barAbsPos = bar.AbsolutePosition.X
                local barAbsSize = bar.AbsoluteSize.X
                local percent = math.clamp((mouseX - barAbsPos) / barAbsSize, 0, 1)
                fill.Size = UDim2.new(percent, 0, 1, 0)
                local val = math.floor(min + (max - min) * percent)
                label.Text = text .. ": " .. val
                callback(val)
            end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end)
end

-- ==========================================
-- 3. MASUKIN FITUR KE DALAM MENU
-- ==========================================

-- Fitur Movement
createButton("Toggle Fly", function()
    -- Logika Fly disini
    local char = getChar()
    if char and char:FindFirstChild("HumanoidRootPart") then
        local root = char.HumanoidRootPart
        local flying = not root:GetAttribute("Flying")
        root:SetAttribute("Flying", flying)
        
        if flying then
            local bv = Instance.new("BodyVelocity", root)
            bv.Name = "FlyVel"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            RunService.RenderStepped:Connect(function()
                if root:GetAttribute("Flying") then
                    local cam = workspace.CurrentCamera
                    bv.Velocity = cam.CFrame.LookVector * 50
                else
                    if root:FindFirstChild("FlyVel") then root.FlyVel:Destroy() end
                end
            end)
        else
            if root:FindFirstChild("FlyVel") then root.FlyVel:Destroy() end
        end
    end
end)

createButton("Toggle Noclip", function()
    -- Logika Noclip disini
    local noclip = not (LocalPlayer:GetAttribute("Noclip") or false)
    LocalPlayer:SetAttribute("Noclip", noclip)
    RunService.Stepped:Connect(function()
        if LocalPlayer:GetAttribute("Noclip") then
            local char = getChar()
            if char then
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") and v.CanCollide then
                        v.CanCollide = false
                    end
                end
            end
        end
    end)
end)

-- Fitur Slider (Kecepatan)
createSlider("WalkSpeed", 16, 200, 16, function(val)
    local char = getChar()
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = val
    end
end)

createSlider("JumpPower", 50, 300, 50, function(val)
    local char = getChar()
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = val
        char.Humanoid.UseJumpPower = true
    end
end)

-- Fitur Teleport
createButton("TP Ke Random Player", function()
    local players = Players:GetPlayers()
    local target = players[math.random(1, #players)]
    if target ~= LocalPlayer and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        getChar().HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
    end
end)

-- Bawah: Tombol Close
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -30, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 4)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)
