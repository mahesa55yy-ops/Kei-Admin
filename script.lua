-- ==========================================
-- CHYPS ADMIN (Custom Roblox Script)
-- Fitur: Command Bar, UI, Movement, Teleport, Anti-AFK
-- ==========================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

-- ==========================================
-- 1. UI & GUI SETUP
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChypsAdmin"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Dynamic Island (Kotak Hitam Atas)
local Island = Instance.new("TextLabel")
Island.Size = UDim2.new(0, 200, 0, 30)
Island.Position = UDim2.new(0.5, -100, 0, 10)
Island.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Island.BackgroundTransparency = 0.2
Island.TextColor3 = Color3.fromRGB(255, 255, 255)
Island.Text = "Chyps Admin Loaded"
Island.Font = Enum.Font.GothamBold
Island.TextSize = 12
Island.Parent = ScreenGui
Instance.new("UICorner", Island).CornerRadius = UDim.new(1, 0)

local function Notify(msg)
    Island.Text = msg
    task.wait(3)
    if Island.Text == msg then
        Island.Text = "Chyps Admin"
    end
end

-- Command Bar (Chat TextBox)
local CmdBar = Instance.new("TextBox")
CmdBar.Size = UDim2.new(0, 300, 0, 40)
CmdBar.Position = UDim2.new(0.5, -150, 1, -60)
CmdBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
CmdBar.TextColor3 = Color3.fromRGB(0, 255, 100)
CmdBar.PlaceholderText = "Ketik command di sini... (!help)"
CmdBar.Text = ""
CmdBar.Font = Enum.Font.Code
CmdBar.TextSize = 14
CmdBar.Parent = ScreenGui
Instance.new("UICorner", CmdBar).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 2. MOVEMENT & PLAYER MODS
-- ==========================================
local noclip = false
local fly = false
local flySpeed = 50

local function getChar()
    return LocalPlayer.Character
end

-- Speed
local function setSpeed(speed)
    local char = getChar()
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = speed
        Notify("Speed set to " .. speed)
    end
end

-- Jump
local function setJump(power)
    local char = getChar()
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = power
        char.Humanoid.UseJumpPower = true
        Notify("Jump set to " .. power)
    end
end

-- Noclip loop
RunService.Stepped:Connect(function()
    if noclip then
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

-- Fly loop
RunService.RenderStepped:Connect(function()
    if fly then
        local char = getChar()
        if char and char:FindFirstChild("HumanoidRootPart") then
            local root = char.HumanoidRootPart
            root.Velocity = Vector3.zero
            local cam = workspace.CurrentCamera
            local moveDir = Vector3.zero
            
            if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0,1,0) end
            
            if moveDir.Magnitude > 0 then
                root.CFrame = root.CFrame + (moveDir.Unit * flySpeed * (1/60))
            end
        end
    end
end)

-- ==========================================
-- 3. TELEPORT & ESP
-- ==========================================
local function tpToPlayer(name)
    for _, p in pairs(Players:GetPlayers()) do
        if p.Name:lower():find(name:lower()) and p ~= LocalPlayer then
            if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                getChar().HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                Notify("Teleported to " .. p.Name)
                return
            end
        end
    end
    Notify("Player not found")
end

local function toggleESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local highlight = p.Character:FindFirstChild("ESP_Highlight")
            if highlight then
                highlight:Destroy()
            else
                local h = Instance.new("Highlight")
                h.Name = "ESP_Highlight"
                h.Adornee = p.Character
                h.FillColor = Color3.fromRGB(255, 0, 0)
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.Parent = p.Character
            end
        end
    end
    Notify("ESP Toggled")
end

-- ==========================================
-- 4. ANTI-AFK
-- ==========================================
LocalPlayer.Idled:Connect(function()
    local VirtualUser = game:GetService("VirtualUser")
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
    Notify("Anti-AFK Triggered")
end)

-- ==========================================
-- 5. COMMAND PARSER (Otak Script)
-- ==========================================
CmdBar.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local text = CmdBar.Text
        CmdBar.Text = ""
        
        local args = text:split(" ")
        local cmd = args[1]:lower()
        
        if cmd == "!help" then
            Notify("Commands: !ws, !jp, !fly, !noclip, !tp, !esp")
        elseif cmd == "!ws" then
            setSpeed(tonumber(args[2]) or 16)
        elseif cmd == "!jp" then
            setJump(tonumber(args[2]) or 50)
        elseif cmd == "!fly" then
            fly = not fly
            Notify("Fly: " .. tostring(fly))
        elseif cmd == "!noclip" then
            noclip = not noclip
            Notify("Noclip: " .. tostring(noclip))
        elseif cmd == "!tp" then
            if args[2] then tpToPlayer(args[2]) else Notify("Ketik nama player") end
        elseif cmd == "!esp" then
            toggleESP()
        else
            Notify("Command tidak dikenal.")
        end
    end
end)

Notify("Chyps Admin Siap! Ketik !help di bar bawah.")
