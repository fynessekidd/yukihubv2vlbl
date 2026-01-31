--[[
    Yuki Hub - Volleyball Legends
    Advanced Features & Customization
    v2.0.0 - Major Feature Update
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Configuration
local config = {
    spikeHitbox = 10,
    bumpHitbox = 10,
    diveHitbox = 10,
    setHitbox = 10,
    serveHitbox = 10,
    blockHitbox = 10,
    jumpsetHitbox = 10,
    autoHit = false,
    autoHitRange = 15,
    ballESPColor = Color3.fromRGB(255, 255, 0), -- Yellow
    characterESPColor = Color3.fromRGB(255, 0, 0), -- Red
}

-- ESP Variables
local ballESPEnabled = false
local characterESPEnabled = false
local ballESPObjects = {}
local characterESPObjects = {}

-- ESP Functions
local function createESP(part, color, name)
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "ESP"
    billboardGui.Adornee = part
    billboardGui.Size = UDim2.new(0, 100, 0, 50)
    billboardGui.StudsOffset = Vector3.new(0, 2, 0)
    billboardGui.AlwaysOnTop = true
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1
    frame.Parent = billboardGui
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = color
    textLabel.TextStrokeTransparency = 0
    textLabel.TextScaled = true
    textLabel.Text = name
    textLabel.Parent = frame
    
    billboardGui.Parent = part
    return billboardGui
end

local function createHighlight(part, color)
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.Adornee = part
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Parent = part
    return highlight
end

local ballPrefix = "CLIENT_BALL_"

-- Ball ESP Functions
local function updateBallESP()
    -- Clear old ESP
    for _, espObj in pairs(ballESPObjects) do
        if espObj then
            pcall(function() espObj:Destroy() end)
        end
    end
    ballESPObjects = {}
    
    if not ballESPEnabled then return end
    
    -- Add ESP to balls
    for _, object in pairs(workspace:GetChildren()) do
        if object:IsA("Model") and object.Name:match(ballPrefix) then
            local ballPart = object:FindFirstChild("Sphere.001") or object:FindFirstChild("Cube.001")
            if ballPart then
                local success1, esp = pcall(function() return createESP(ballPart, config.ballESPColor, "Ball") end)
                local success2, highlight = pcall(function() return createHighlight(ballPart, config.ballESPColor) end)
                if success1 then table.insert(ballESPObjects, esp) end
                if success2 then table.insert(ballESPObjects, highlight) end
            end
        end
    end
end

-- Character ESP Functions
local function updateCharacterESP()
    -- Clear old ESP
    for _, espObj in pairs(characterESPObjects) do
        if espObj then
            pcall(function() espObj:Destroy() end)
        end
    end
    characterESPObjects = {}
    
    if not characterESPEnabled then return end
    
    -- Add ESP to characters
    for _, targetPlayer in pairs(game.Players:GetPlayers()) do
        if targetPlayer ~= game.Players.LocalPlayer and targetPlayer.Character then
            local humanoidRootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                local success1, esp = pcall(function() return createESP(humanoidRootPart, config.characterESPColor, targetPlayer.Name) end)
                local success2, highlight = pcall(function() return createHighlight(targetPlayer.Character, config.characterESPColor) end)
                if success1 then table.insert(characterESPObjects, esp) end
                if success2 then table.insert(characterESPObjects, highlight) end
            end
        end
    end
end

-- ESP Update Loop
task.spawn(function()
    while task.wait(1) do
        if ballESPEnabled then
            pcall(updateBallESP)
        end
        if characterESPEnabled then
            pcall(updateCharacterESP)
        end
    end
end)

-- Auto Hit Variables
local autoHitEnabled = false
local VirtualInputManager = game:GetService("VirtualInputManager")
local player = game.Players.LocalPlayer

-- Function to simulate mouse click
local function pressClick()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
end

-- Function to find the ball
local function getBall()
    for _, object in pairs(workspace:GetChildren()) do
        if object:IsA("Model") and object.Name:match(ballPrefix) then
            return object:FindFirstChild("Sphere.001") or object:FindFirstChild("Cube.001")
        end
    end
    return nil
end

-- Auto Hit Loop
task.spawn(function()
    while task.wait(0.1) do
        if autoHitEnabled and player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            local ballPart = getBall()
            
            if ballPart and humanoidRootPart then
                local distance = (ballPart.Position - humanoidRootPart.Position).Magnitude
                
                if distance <= config.autoHitRange then
                    pcall(pressClick)
                end
            end
        end
    end
end)

-- Auto Bump Variables
local autoBumpEnabled = false
local UserInputService = game:GetService("UserInputService")

-- Auto Bump Loop - Holds bump when enabled
task.spawn(function()
    while task.wait(0.05) do
        if autoBumpEnabled and player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            local ballPart = getBall()
            
            if ballPart and humanoidRootPart then
                local distance = (ballPart.Position - humanoidRootPart.Position).Magnitude
                
                -- Auto bump when ball is in range
                if distance <= 20 then
                    pcall(function()
                        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                        task.wait(0.05)
                        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                    end)
                end
            end
        end
    end
end)

-- Create Window
local Window = Rayfield:CreateWindow({
    Name = "⚡ Yuki Hub | Volleyball Legends",
    LoadingTitle = "🏐 Yuki Hub Loading...",
    LoadingSubtitle = "Volleyball Legends Edition",
    ConfigurationSaving = {
        Enabled = false,
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false,
})

-- Create Main Tab
local MainTab = Window:CreateTab("🎯 Main")

-- ========================================
-- AUTO HIT SECTION
-- ========================================
local AutoHitSection = MainTab:CreateSection("🎮 Auto Hit")

-- Auto Hit Toggle
local AutoHitToggle = MainTab:CreateToggle({
    Name = "Auto Hit Ball",
    CurrentValue = config.autoHit,
    Flag = "AutoHit",
    Callback = function(value)
        autoHitEnabled = value
        config.autoHit = value
        print("Auto Hit is now " .. (value and "enabled" or "disabled"))
    end,
})

-- Auto Hit Range Slider
local AutoHitRangeSlider = MainTab:CreateSlider({
    Name = "Auto Hit Range",
    Range = {5, 50},
    Increment = 1,
    CurrentValue = config.autoHitRange,
    Flag = "AutoHitRange",
    Callback = function(value)
        config.autoHitRange = value
        print("Auto Hit Range set to " .. value)
    end,
})

-- Auto Bump Toggle
local AutoBumpToggle = MainTab:CreateToggle({
    Name = "Auto Bump (Hold)",
    CurrentValue = false,
    Flag = "AutoBump",
    Callback = function(value)
        autoBumpEnabled = value
        print("Auto Bump is now " .. (value and "enabled" or "disabled"))
    end,
})

-- ========================================
-- BALL MAGNET SECTION
-- ========================================
local BallMagnetSection = MainTab:CreateSection("🧲 Ball Magnet")

-- Ball Magnet Variables
local ballMagnetEnabled = false
local ballMagnetStrength = 50
local ballMagnetConnection = nil

local function updateBallMagnet()
    if ballMagnetConnection then
        ballMagnetConnection:Disconnect()
    end
    
    if ballMagnetEnabled then
        ballMagnetConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player.Character then
                    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
                    local ballPart = getBall()
                    
                    if ballPart and humanoidRootPart then
                        local direction = (humanoidRootPart.Position - ballPart.Position).Unit
                        local distance = (humanoidRootPart.Position - ballPart.Position).Magnitude
                        
                        -- Pull ball towards player
                        if distance > 3 then
                            ballPart.AssemblyLinearVelocity = direction * ballMagnetStrength
                        end
                    end
                end
            end)
        end)
    end
end

-- Ball Magnet Toggle
local BallMagnetToggle = MainTab:CreateToggle({
    Name = "Ball Magnet",
    CurrentValue = false,
    Flag = "BallMagnet",
    Callback = function(value)
        ballMagnetEnabled = value
        print("Ball Magnet is now " .. (value and "enabled" or "disabled"))
        updateBallMagnet()
    end,
})

-- Ball Magnet Strength Slider
local BallMagnetStrengthSlider = MainTab:CreateSlider({
    Name = "Magnet Strength",
    Range = {10, 200},
    Increment = 5,
    CurrentValue = 50,
    Flag = "BallMagnetStrength",
    Callback = function(value)
        ballMagnetStrength = value
        print("Ball Magnet Strength set to " .. value)
    end,
})

-- ========================================
-- AUTO WIN SECTION
-- ========================================
local AutoWinSection = MainTab:CreateSection("🏆 Auto Win Point")

-- Auto Win Variables
local autoWinEnabled = false
local autoWinConnection = nil

local function updateAutoWin()
    if autoWinConnection then
        autoWinConnection:Disconnect()
    end
    
    if autoWinEnabled then
        autoWinConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player.Character then
                    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
                    local ballPart = getBall()
                    
                    if ballPart and humanoidRootPart then
                        local distance = (ballPart.Position - humanoidRootPart.Position).Magnitude
                        
                        -- Auto spike when ball is close
                        if distance <= 15 then
                            -- Teleport ball slightly in front for perfect spike
                            local lookVector = humanoidRootPart.CFrame.LookVector
                            ballPart.Position = humanoidRootPart.Position + (lookVector * 5) + Vector3.new(0, 3, 0)
                            task.wait(0.05)
                            pressClick()
                        end
                    end
                end
            end)
        end)
    end
end

-- Auto Win Toggle
local AutoWinToggle = MainTab:CreateToggle({
    Name = "Auto Win Point (Experimental)",
    CurrentValue = false,
    Flag = "AutoWin",
    Callback = function(value)
        autoWinEnabled = value
        print("Auto Win Point is now " .. (value and "enabled" or "disabled"))
        updateAutoWin()
    end,
})

-- ========================================
-- HITBOX SETTINGS SECTION
-- ========================================
local HitboxSettingsSection = MainTab:CreateSection("⚙️ Hitbox Settings")

-- Hitbox Transparency Slider
local HitboxTransparencySlider = MainTab:CreateSlider({
    Name = "Hitbox Transparency",
    Range = {0, 1},
    Increment = 0.1,
    CurrentValue = 0.5,
    Flag = "HitboxTransparency",
    Callback = function(value)
        pcall(function()
            -- Update transparency for all hitboxes
            local hitboxes = {
                game:GetService("ReplicatedStorage").Assets.Hitboxes.Spike,
                game:GetService("ReplicatedStorage").Assets.Hitboxes.JumpSet,
                game:GetService("ReplicatedStorage").Assets.Hitboxes.Set,
                game:GetService("ReplicatedStorage").Assets.Hitboxes.Serve,
                game:GetService("ReplicatedStorage").Assets.Hitboxes.Dive,
                game:GetService("ReplicatedStorage").Assets.Hitboxes.Bump,
                game:GetService("ReplicatedStorage").Assets.Hitboxes.Block
            }
            
            for _, hitbox in pairs(hitboxes) do
                local part = hitbox:FindFirstChild("Part")
                if part and part:IsA("BasePart") then
                    part.Transparency = value
                end
            end
            
            print("Hitbox Transparency updated to " .. value)
        end)
    end,
})

-- ========================================
-- OFFENSIVE HITBOXES SECTION
-- ========================================
local OffensiveHitboxSection = MainTab:CreateSection("⚡ Offensive Hitboxes")

-- Spike Hitbox Slider
local SpikeSlider = MainTab:CreateSlider({
    Name = "Spike Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.spikeHitbox,
    Flag = "SpikeHitbox",
    Callback = function(value)
        pcall(function()
            local spikeHitbox = game:GetService("ReplicatedStorage").Assets.Hitboxes.Spike
            local part = spikeHitbox:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Spike Hitbox size updated to " .. tostring(part.Size))
                config.spikeHitbox = value
            else
                warn("Part not found in Spike hitbox!")
            end
        end)
    end,
})

-- Serve Hitbox Slider
local ServeSlider = MainTab:CreateSlider({
    Name = "Serve Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.serveHitbox,
    Flag = "ServeHitbox",
    Callback = function(value)
        pcall(function()
            local serveHitbox = game:GetService("ReplicatedStorage").Assets.Hitboxes.Serve
            local part = serveHitbox:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Serve Hitbox size updated to " .. tostring(part.Size))
                config.serveHitbox = value
            else
                warn("Part not found in Serve hitbox!")
            end
        end)
    end,
})

-- ========================================
-- SETTING HITBOXES SECTION
-- ========================================
local SettingHitboxSection = MainTab:CreateSection("🏐 Setting Hitboxes")

-- Set Hitbox Slider
local SetSlider = MainTab:CreateSlider({
    Name = "Set Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.setHitbox,
    Flag = "SetHitbox",
    Callback = function(value)
        pcall(function()
            local setHitbox = game:GetService("ReplicatedStorage").Assets.Hitboxes.Set
            local part = setHitbox:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Set Hitbox size updated to " .. tostring(part.Size))
                config.setHitbox = value
            else
                warn("Part not found in Set hitbox!")
            end
        end)
    end,
})

-- Jump Set Hitbox Slider
local JumpSetSlider = MainTab:CreateSlider({
    Name = "Jump Set Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.jumpsetHitbox,
    Flag = "JumpSetHitbox",
    Callback = function(value)
        pcall(function()
            local jumpset = game:GetService("ReplicatedStorage").Assets.Hitboxes.JumpSet
            local part = jumpset:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Jump Set Hitbox size updated to " .. tostring(part.Size))
                config.jumpsetHitbox = value
            else
                warn("Part not found in Jump Set hitbox!")
            end
        end)
    end,
})

-- ========================================
-- DEFENSIVE HITBOXES SECTION
-- ========================================
local DefensiveHitboxSection = MainTab:CreateSection("🛡️ Defensive Hitboxes")

-- Block Hitbox Slider
local BlockSlider = MainTab:CreateSlider({
    Name = "Block Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.blockHitbox,
    Flag = "BlockHitbox",
    Callback = function(value)
        pcall(function()
            local blockHitbox = game:GetService("ReplicatedStorage").Assets.Hitboxes.Block
            local part = blockHitbox:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Block Hitbox size updated to " .. tostring(part.Size))
                config.blockHitbox = value
            else
                warn("Part not found in Block hitbox!")
            end
        end)
    end,
})

-- Bump Hitbox Slider
local BumpSlider = MainTab:CreateSlider({
    Name = "Bump Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.bumpHitbox,
    Flag = "BumpHitbox",
    Callback = function(value)
        pcall(function()
            local bumpHitbox = game:GetService("ReplicatedStorage").Assets.Hitboxes.Bump
            local part = bumpHitbox:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Bump Hitbox size updated to " .. tostring(part.Size))
                config.bumpHitbox = value
            else
                warn("Part not found in Bump hitbox!")
            end
        end)
    end,
})

-- Dive Hitbox Slider
local DiveSlider = MainTab:CreateSlider({
    Name = "Dive Hitbox Size",
    Range = {1, 100},
    Increment = 0.1,
    CurrentValue = config.diveHitbox,
    Flag = "DiveHitbox",
    Callback = function(value)
        pcall(function()
            local diveHitbox = game:GetService("ReplicatedStorage").Assets.Hitboxes.Dive
            local part = diveHitbox:FindFirstChild("Part")

            if part and part:IsA("BasePart") then
                part.Size = Vector3.new(value, value, value)
                print("Dive Hitbox size updated to " .. tostring(part.Size))
                config.diveHitbox = value
            else
                warn("Part not found in Dive hitbox!")
            end
        end)
    end,
})

-- ========================================
-- PLAYER TAB - REORGANIZED
-- ========================================
local PlayerTab = Window:CreateTab("👤 Player")

-- ========================================
-- MOVEMENT SECTION
-- ========================================
local MovementSection = PlayerTab:CreateSection("🏃 Movement")

-- Walk Speed Slider
local currentWalkSpeed = 16
local walkSpeedConnection = nil

local WalkSpeedSlider = PlayerTab:CreateSlider({
    Name = "Walk Speed",
    Range = {16, 100},
    Increment = 1,
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(value)
        currentWalkSpeed = value
        
        if walkSpeedConnection then
            walkSpeedConnection:Disconnect()
        end
        
        walkSpeedConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player.Character then
                    local humanoid = player.Character:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid.WalkSpeed = currentWalkSpeed
                    end
                end
            end)
        end)
        
        print("Walk Speed set to " .. value)
    end,
})

-- Dive Speed Slider
local currentDiveSpeed = 1
local diveSpeedConnection = nil

local DiveSpeedSlider = PlayerTab:CreateSlider({
    Name = "Dive Speed",
    Range = {1, 20},
    Increment = 0.1,
    CurrentValue = 1,
    Flag = "DiveSpeed",
    Callback = function(value)
        currentDiveSpeed = value
        
        if diveSpeedConnection then
            diveSpeedConnection:Disconnect()
        end
        
        diveSpeedConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameDiveSpeedMultiplier", currentDiveSpeed)
                end
            end)
        end)
        
        print("Dive Speed set to " .. value)
    end,
})

-- Mid Air Speed Slider
local currentMidAirSpeed = 1
local midAirSpeedConnection = nil

local MidAirSpeedSlider = PlayerTab:CreateSlider({
    Name = "Mid Air Speed",
    Range = {1, 20},
    Increment = 0.1,
    CurrentValue = 1,
    Flag = "MidAirSpeed",
    Callback = function(value)
        currentMidAirSpeed = value
        
        if midAirSpeedConnection then
            midAirSpeedConnection:Disconnect()
        end
        
        midAirSpeedConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameMidAirSpeedMultiplier", currentMidAirSpeed)
                end
            end)
        end)
        
        print("Mid Air Speed set to " .. value)
    end,
})

-- Jump Power Slider
local currentJumpPower = 1
local jumpPowerConnection = nil
local lastJumpState = false

local JumpPowerSlider = PlayerTab:CreateSlider({
    Name = "Jump Power",
    Range = {1, 10},
    Increment = 0.1,
    CurrentValue = 1,
    Flag = "JumpPower",
    Callback = function(value)
        currentJumpPower = value
        
        if jumpPowerConnection then
            jumpPowerConnection:Disconnect()
        end
        
        jumpPowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player and player.Character then
                    local humanoid = player.Character:FindFirstChild("Humanoid")
                    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
                    
                    if humanoid and humanoidRootPart then
                        player:SetAttribute("GameJumpPowerMultiplier", currentJumpPower)
                        
                        local isJumping = humanoid:GetState() == Enum.HumanoidStateType.Jumping
                        
                        if isJumping and not lastJumpState then
                            local velocity = humanoidRootPart.AssemblyLinearVelocity
                            humanoidRootPart.AssemblyLinearVelocity = Vector3.new(
                                velocity.X,
                                50 * currentJumpPower,
                                velocity.Z
                            )
                        end
                        
                        lastJumpState = isJumping
                    end
                end
            end)
        end)
        
        print("Jump Power set to " .. value)
    end,
})

-- Directional Jump Feature
local directionalJumpEnabled = false
local jumpConnection = nil

local DirectionalJumpToggle = PlayerTab:CreateToggle({
    Name = "Directional Jump",
    CurrentValue = false,
    Flag = "DirectionalJump",
    Callback = function(value)
        directionalJumpEnabled = value
        print("Directional Jump is now " .. (value and "enabled" or "disabled"))
        
        if value then
            if jumpConnection then
                jumpConnection:Disconnect()
            end
            
            jumpConnection = UserInputService.JumpRequest:Connect(function()
                pcall(function()
                    if player.Character then
                        local humanoid = player.Character:FindFirstChild("Humanoid")
                        local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
                        
                        if humanoid and humanoidRootPart and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
                            local camera = workspace.CurrentCamera
                            local cameraCFrame = camera.CFrame
                            
                            local moveDirection = Vector3.new(0, 0, 0)
                            
                            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                                moveDirection = moveDirection - cameraCFrame.LookVector
                            end
                            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                                moveDirection = moveDirection + cameraCFrame.LookVector
                            end
                            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                                moveDirection = moveDirection - cameraCFrame.RightVector
                            end
                            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                                moveDirection = moveDirection + cameraCFrame.RightVector
                            end
                            
                            if moveDirection.Magnitude > 0 then
                                moveDirection = moveDirection.Unit
                            end
                            
                            local jumpPower = 50 * currentJumpPower
                            local horizontalBoost = 20 * currentJumpPower
                            
                            humanoidRootPart.AssemblyLinearVelocity = Vector3.new(
                                moveDirection.X * horizontalBoost,
                                jumpPower,
                                moveDirection.Z * horizontalBoost
                            )
                        end
                    end
                end)
            end)
        else
            if jumpConnection then
                jumpConnection:Disconnect()
                jumpConnection = nil
            end
        end
    end,
})

-- ========================================
-- OFFENSIVE POWERS SECTION
-- ========================================
local OffensivePowersSection = PlayerTab:CreateSection("⚡ Offensive Powers")

-- Spike Power Slider
local currentSpikePower = 1
local spikePowerConnection = nil

local SpikePowerSlider = PlayerTab:CreateSlider({
    Name = "Spike Power",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Flag = "SpikePower",
    Callback = function(value)
        currentSpikePower = value
        
        if spikePowerConnection then
            spikePowerConnection:Disconnect()
        end
        
        spikePowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameSpikePowerMultiplier", currentSpikePower)
                end
            end)
        end)
        
        print("Spike Power updated to " .. value)
    end,
})

-- Tilt Power Slider
local currentTiltPower = 1
local tiltPowerConnection = nil

local TiltPowerSlider = PlayerTab:CreateSlider({
    Name = "Tilt Power",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Flag = "TiltPower",
    Callback = function(value)
        currentTiltPower = value
        
        if tiltPowerConnection then
            tiltPowerConnection:Disconnect()
        end
        
        tiltPowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameTiltPowerMultiplier", currentTiltPower)
                end
            end)
        end)
        
        print("Tilt Power updated to " .. value)
    end,
})

-- Serve Power Slider
local currentServePower = 1
local servePowerConnection = nil

local ServePowerSlider = PlayerTab:CreateSlider({
    Name = "Serve Power",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Flag = "ServePower",
    Callback = function(value)
        currentServePower = value
        
        if servePowerConnection then
            servePowerConnection:Disconnect()
        end
        
        servePowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameServePowerMultiplier", currentServePower)
                end
            end)
        end)
        
        print("Serve Power updated to " .. value)
    end,
})

-- ========================================
-- SETTING POWERS SECTION
-- ========================================
local SettingPowersSection = PlayerTab:CreateSection("🏐 Setting Powers")

-- Set Power Slider
local currentSetPower = 1
local setPowerConnection = nil

local SetPowerSlider = PlayerTab:CreateSlider({
    Name = "Set Power",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Flag = "SetPower",
    Callback = function(value)
        currentSetPower = value
        
        if setPowerConnection then
            setPowerConnection:Disconnect()
        end
        
        setPowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameSetPowerMultiplier", currentSetPower)
                end
            end)
        end)
        
        print("Set Power updated to " .. value)
    end,
})

-- ========================================
-- DEFENSIVE POWERS SECTION
-- ========================================
local DefensivePowersSection = PlayerTab:CreateSection("🛡️ Defensive Powers")

-- Bump Power Slider
local currentBumpPower = 1
local bumpPowerConnection = nil

local BumpPowerSlider = PlayerTab:CreateSlider({
    Name = "Bump Power",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Flag = "BumpPower",
    Callback = function(value)
        currentBumpPower = value
        
        if bumpPowerConnection then
            bumpPowerConnection:Disconnect()
        end
        
        bumpPowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameBumpPowerMultiplier", currentBumpPower)
                end
            end)
        end)
        
        print("Bump Power updated to " .. value)
    end,
})

-- Block Power Slider
local currentBlockPower = 1
local blockPowerConnection = nil

local BlockPowerSlider = PlayerTab:CreateSlider({
    Name = "Block Power",
    Range = {1, 1000},
    Increment = 1,
    CurrentValue = 1,
    Flag = "BlockPower",
    Callback = function(value)
        currentBlockPower = value
        
        if blockPowerConnection then
            blockPowerConnection:Disconnect()
        end
        
        blockPowerConnection = game:GetService("RunService").Heartbeat:Connect(function()
            pcall(function()
                if player then
                    player:SetAttribute("GameBlockPowerMultiplier", currentBlockPower)
                end
            end)
        end)
        
        print("Block Power updated to " .. value)
    end,
})

-- ========================================
-- PLAYER ACTIONS SECTION
-- ========================================
local PlayerActionsSection = PlayerTab:CreateSection("🎮 Player Actions")

-- No Cooldown Toggle
local noCooldownEnabled = false
local cooldownConnection = nil

local function enableNoCooldown()
    if cooldownConnection then
        cooldownConnection:Disconnect()
    end
    
    cooldownConnection = game:GetService("RunService").Heartbeat:Connect(function()
        pcall(function()
            if noCooldownEnabled and player then
                -- Set all action cooldowns to 0
                player:SetAttribute("GameSpikeCooldown", 0)
                player:SetAttribute("GameBumpCooldown", 0)
                player:SetAttribute("GameSetCooldown", 0)
                player:SetAttribute("GameDiveCooldown", 0)
                player:SetAttribute("GameBlockCooldown", 0)
                player:SetAttribute("GameServeCooldown", 0)
                player:SetAttribute("GameJumpSetCooldown", 0)
                player:SetAttribute("GameTiltCooldown", 0)
                
                -- Also set cooldown timers to 0
                player:SetAttribute("SpikeCooldownTimer", 0)
                player:SetAttribute("BumpCooldownTimer", 0)
                player:SetAttribute("SetCooldownTimer", 0)
                player:SetAttribute("DiveCooldownTimer", 0)
                player:SetAttribute("BlockCooldownTimer", 0)
                player:SetAttribute("ServeCooldownTimer", 0)
                player:SetAttribute("JumpSetCooldownTimer", 0)
                player:SetAttribute("TiltCooldownTimer", 0)
                
                -- Set can perform actions to true
                player:SetAttribute("CanSpike", true)
                player:SetAttribute("CanBump", true)
                player:SetAttribute("CanSet", true)
                player:SetAttribute("CanDive", true)
                player:SetAttribute("CanBlock", true)
                player:SetAttribute("CanServe", true)
                player:SetAttribute("CanJumpSet", true)
                player:SetAttribute("CanTilt", true)
            end
        end)
    end)
end

local function disableNoCooldown()
    if cooldownConnection then
        cooldownConnection:Disconnect()
        cooldownConnection = nil
    end
end

local NoCooldownToggle = PlayerTab:CreateToggle({
    Name = "No Cooldown (Not Working)",
    CurrentValue = false,
    Flag = "NoCooldown",
    Callback = function(value)
        noCooldownEnabled = value
        print("No Cooldown is now " .. (value and "enabled" or "disabled"))
        
        if value then
            enableNoCooldown()
        else
            disableNoCooldown()
        end
    end,
})

-- Instant Serve Toggle
local instantServeEnabled = false

local InstantServeToggle = PlayerTab:CreateToggle({
    Name = "Instant Serve (Press Z)",
    CurrentValue = false,
    Flag = "InstantServe",
    Callback = function(value)
        instantServeEnabled = value
        print("Instant Serve is now " .. (value and "enabled" or "disabled"))
    end,
})

-- No Foot Fault Toggle
local noFootFaultEnabled = false
local footFaultConnection = nil

local function enableNoFootFault()
    if footFaultConnection then
        footFaultConnection:Disconnect()
    end
    
    footFaultConnection = game:GetService("RunService").Heartbeat:Connect(function()
        pcall(function()
            if noFootFaultEnabled and player.Character then
                local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
                if humanoidRootPart then
                    local isServing = player:GetAttribute("IsServing")
                    if isServing then
                        humanoidRootPart.Anchored = true
                        task.wait(0.1)
                        humanoidRootPart.Anchored = false
                    end
                end
            end
        end)
    end)
end

local function disableNoFootFault()
    if footFaultConnection then
        footFaultConnection:Disconnect()
        footFaultConnection = nil
    end
    
    pcall(function()
        if player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                humanoidRootPart.Anchored = false
            end
        end
    end)
end

local NoFootFaultToggle = PlayerTab:CreateToggle({
    Name = "No Foot Fault",
    CurrentValue = false,
    Flag = "NoFootFault",
    Callback = function(value)
        noFootFaultEnabled = value
        print("No Foot Fault is now " .. (value and "enabled" or "disabled"))
        
        if value then
            enableNoFootFault()
        else
            disableNoFootFault()
        end
    end,
})

-- Infinite Stamina Toggle
local infiniteStaminaEnabled = false
local staminaConnection = nil

local InfiniteStaminaToggle = PlayerTab:CreateToggle({
    Name = "Infinite Stamina",
    CurrentValue = false,
    Flag = "InfiniteStamina",
    Callback = function(value)
        infiniteStaminaEnabled = value
        print("Infinite Stamina is now " .. (value and "enabled" or "disabled"))
        
        if value then
            if staminaConnection then
                staminaConnection:Disconnect()
            end
            
            staminaConnection = game:GetService("RunService").Heartbeat:Connect(function()
                pcall(function()
                    if player then
                        player:SetAttribute("GameStamina", 100)
                        player:SetAttribute("Stamina", 100)
                        player:SetAttribute("MaxStamina", 100)
                    end
                end)
            end)
        else
            if staminaConnection then
                staminaConnection:Disconnect()
                staminaConnection = nil
            end
        end
    end,
})

-- Anti-AFK Toggle
local antiAFKEnabled = false
local antiAFKConnection = nil

local AntiAFKToggle = PlayerTab:CreateToggle({
    Name = "Anti-AFK",
    CurrentValue = false,
    Flag = "AntiAFK",
    Callback = function(value)
        antiAFKEnabled = value
        print("Anti-AFK is now " .. (value and "enabled" or "disabled"))
        
        if value then
            -- Disable AFK detection
            task.spawn(function()
                while antiAFKEnabled do
                    pcall(function()
                        for _, connection in pairs(getconnections(player.Idled)) do
                            connection:Disable()
                        end
                    end)
                    task.wait(1)
                end
            end)
        else
            -- Re-enable AFK detection
            pcall(function()
                for _, connection in pairs(getconnections(player.Idled)) do
                    connection:Enable()
                end
            end)
        end
    end,
})

-- Instant Serve Key Listener
UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if not gameProcessedEvent and input.KeyCode == Enum.KeyCode.Z then
        if instantServeEnabled then
            pcall(function()
                game:GetService("ReplicatedStorage").Packages._Index["sleitnick_knit@1.7.0"].knit.Services.GameService.RF.Serve:InvokeServer(Vector3.new(0, 0, 0), math.huge)
                print("Instant Serve activated!")
            end)
        end
    end
end)

-- Create Visual Tab
local VisualTab = Window:CreateTab("👁️ Visual")

-- ========================================
-- BALL ESP SECTION
-- ========================================
local BallESPSection = VisualTab:CreateSection("🏐 Ball ESP")

-- Ball ESP Toggle
local BallESPToggle = VisualTab:CreateToggle({
    Name = "Enable Ball ESP",
    CurrentValue = false,
    Flag = "BallESP",
    Callback = function(value)
        ballESPEnabled = value
        print("Ball ESP is now " .. (value and "enabled" or "disabled"))
        if value then
            updateBallESP()
        else
            for _, espObj in pairs(ballESPObjects) do
                if espObj then
                    pcall(function() espObj:Destroy() end)
                end
            end
            ballESPObjects = {}
        end
    end,
})

-- Ball ESP Color Picker
local BallESPColorPicker = VisualTab:CreateColorPicker({
    Name = "Ball ESP Color",
    Color = config.ballESPColor,
    Flag = "BallESPColor",
    Callback = function(value)
        config.ballESPColor = value
        print("Ball ESP Color changed")
        
        if ballESPEnabled then
            updateBallESP()
        end
    end
})

-- ========================================
-- PLAYER ESP SECTION
-- ========================================
local PlayerESPSection = VisualTab:CreateSection("👤 Player ESP")

-- Character ESP Toggle
local CharacterESPToggle = VisualTab:CreateToggle({
    Name = "Enable Player ESP",
    CurrentValue = false,
    Flag = "CharacterESP",
    Callback = function(value)
        characterESPEnabled = value
        print("Character ESP is now " .. (value and "enabled" or "disabled"))
        if value then
            updateCharacterESP()
        else
            for _, espObj in pairs(characterESPObjects) do
                if espObj then
                    pcall(function() espObj:Destroy() end)
                end
            end
            characterESPObjects = {}
        end
    end,
})

-- Character ESP Color Picker
local CharacterESPColorPicker = VisualTab:CreateColorPicker({
    Name = "Player ESP Color",
    Color = config.characterESPColor,
    Flag = "CharacterESPColor",
    Callback = function(value)
        config.characterESPColor = value
        print("Character ESP Color changed")
        
        if characterESPEnabled then
            updateCharacterESP()
        end
    end
})

-- ========================================
-- CURRENCY DISPLAY SECTION
-- ========================================
local CurrencySection = VisualTab:CreateSection("💰 Currency Display")

-- Currency modification variables
local customCurrencyEnabled = false
local customCurrencyAmount = 1000
local currencyLabel = nil
local originalCurrencyText = ""

-- ========================================
-- BALL TRAJECTORY SECTION
-- ========================================
local TrajectorySection = VisualTab:CreateSection("📈 Ball Trajectory")

-- Trajectory Variables
local trajectoryEnabled = false
local trajectoryParts = {}

local function clearTrajectory()
    for _, part in pairs(trajectoryParts) do
        pcall(function() part:Destroy() end)
    end
    trajectoryParts = {}
end

local function createTrajectoryPoint(position)
    local part = Instance.new("Part")
    part.Size = Vector3.new(0.5, 0.5, 0.5)
    part.Position = position
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Color = Color3.fromRGB(0, 255, 0)
    part.Transparency = 0.3
    part.Shape = Enum.PartType.Ball
    part.Parent = workspace
    table.insert(trajectoryParts, part)
    
    task.delay(2, function()
        pcall(function() part:Destroy() end)
    end)
end

-- Trajectory Loop
task.spawn(function()
    while task.wait(0.1) do
        if trajectoryEnabled then
            pcall(function()
                local ballPart = getBall()
                if ballPart then
                    local velocity = ballPart.AssemblyLinearVelocity
                    local position = ballPart.Position
                    
                    -- Predict trajectory
                    for i = 1, 10 do
                        local time = i * 0.2
                        local futurePos = position + (velocity * time) + (Vector3.new(0, -workspace.Gravity * time * time / 2, 0))
                        createTrajectoryPoint(futurePos)
                    end
                end
            end)
        else
            clearTrajectory()
        end
    end
end)

-- Ball Trajectory Toggle
local TrajectoryToggle = VisualTab:CreateToggle({
    Name = "Ball Trajectory Predictor",
    CurrentValue = false,
    Flag = "BallTrajectory",
    Callback = function(value)
        trajectoryEnabled = value
        print("Ball Trajectory is now " .. (value and "enabled" or "disabled"))
        if not value then
            clearTrajectory()
        end
    end,
})

-- Function to format currency
local function formatCurrency(amount)
    if amount >= 1000000000 then
        return string.format("%.1fb", amount / 1000000000)
    elseif amount >= 1000000 then
        return string.format("%.1fm", amount / 1000000)
    elseif amount >= 1000 then
        return string.format("%.1fk", amount / 1000)
    else
        return tostring(amount)
    end
end

-- Function to scan all UI elements
local function scanAllUI()
    print("=== Scanning ALL UI Elements ===")
    local count = 0
    
    pcall(function()
        for _, gui in pairs(player.PlayerGui:GetDescendants()) do
            if gui:IsA("TextLabel") or gui:IsA("TextButton") then
                local text = gui.Text
                local name = gui.Name
                
                -- Print everything with numbers or currency-related text
                if text ~= "" and (text:match("%d") or name:match("[Cc]urrency") or name:match("[Mm]oney") or name:match("[Yy]en") or name:match("[Cc]ash")) then
                    count = count + 1
                    print(string.format("[%d] Name: %s | Text: '%s' | Parent: %s", count, name, text, gui.Parent.Name))
                end
            end
        end
    end)
    
    print("=== Found " .. count .. " potential elements ===")
    return count
end

-- Function to find currency label by checking common patterns
local function findCurrencyLabel()
    currencyLabel = nil
    local foundLabels = {}
    
    pcall(function()
        for _, gui in pairs(player.PlayerGui:GetDescendants()) do
            if gui:IsA("TextLabel") or gui:IsA("TextButton") then
                local text = gui.Text
                local name = gui.Name
                
                -- Prioritize "Amount" name with number pattern (like 1.7k)
                if name == "Amount" and text:match("%d") then
                    currencyLabel = gui
                    originalCurrencyText = text
                    print("✓ Found currency label: " .. name .. " = " .. text)
                    return true
                end
                
                -- Check for various currency patterns as backup
                if text:match("¥") or text:match("💴") or 
                   name:match("[Cc]urrency") or name:match("[Mm]oney") or 
                   name:match("[Yy]en") or name:match("[Cc]ash") or
                   text:match("%d+%.%d+[kKmMbB]") or -- Numbers with decimals and k, m, b
                   (name:match("Value") and text:match("^%d")) or
                   (name:match("Amount") and text:match("^%d")) then
                    
                    table.insert(foundLabels, {
                        label = gui,
                        text = text,
                        name = name
                    })
                end
            end
        end
        
        -- If "Amount" wasn't found, try other matches
        if not currencyLabel and #foundLabels > 0 then
            -- Prioritize labels with ¥ or specific names
            for _, data in pairs(foundLabels) do
                if data.text:match("¥") or data.text:match("💴") then
                    currencyLabel = data.label
                    originalCurrencyText = data.text
                    print("✓ Selected currency label (¥ match): " .. data.name)
                    return true
                end
            end
            
            -- Fall back to first currency-named element
            for _, data in pairs(foundLabels) do
                if data.name:match("[Cc]urrency") or data.name:match("[Mm]oney") or data.name:match("[Yy]en") then
                    currencyLabel = data.label
                    originalCurrencyText = data.text
                    print("✓ Selected currency label (name match): " .. data.name)
                    return true
                end
            end
            
            -- Last resort: use first found
            if #foundLabels > 0 then
                currencyLabel = foundLabels[1].label
                originalCurrencyText = foundLabels[1].text
                print("✓ Selected currency label (first found): " .. foundLabels[1].name)
                return true
            end
        end
        
        if currencyLabel then
            return true
        end
    end)
    
    return currencyLabel ~= nil
end

-- Function to update currency display
local function updateCurrencyDisplay()
    if not currencyLabel or not currencyLabel.Parent then
        return
    end
    
    pcall(function()
        if customCurrencyEnabled then
            local formatted = formatCurrency(customCurrencyAmount)
            
            -- Update the Amount label with the custom value
            currencyLabel.Text = formatted
            print("💰 Updated currency display to: " .. formatted)
        else
            -- Restore original
            if originalCurrencyText ~= "" then
                currencyLabel.Text = originalCurrencyText
                print("🔄 Restored original currency: " .. originalCurrencyText)
            end
        end
    end)
end

-- Continuous update loop
task.spawn(function()
    while task.wait(0.2) do
        if customCurrencyEnabled then
            if not currencyLabel or not currencyLabel.Parent then
                findCurrencyLabel()
            end
            updateCurrencyDisplay()
        end
    end
end)

-- Custom Currency Toggle
local CustomCurrencyToggle = VisualTab:CreateToggle({
    Name = "Visual Money",
    CurrentValue = false,
    Flag = "CustomCurrency",
    Callback = function(value)
        customCurrencyEnabled = value
        print("Visual Money is now " .. (value and "enabled" or "disabled"))
        
        if value then
            local found = findCurrencyLabel()
            if found then
                print("Currency label found and ready!")
                updateCurrencyDisplay()
            else
                print("No currency label found - check console output")
            end
        else
            updateCurrencyDisplay()
        end
    end,
})

-- Currency Amount Slider
local CurrencySlider = VisualTab:CreateSlider({
    Name = "Currency Amount",
    Range = {0, 999999999},
    Increment = 1000,
    CurrentValue = 1000,
    Flag = "CurrencyAmount",
    Callback = function(value)
        customCurrencyAmount = value
        print("Currency Amount set to " .. formatCurrency(value))
        
        if customCurrencyEnabled then
            updateCurrencyDisplay()
        end
    end,
})

-- Scan All UI Button (for debugging)
local ScanUIButton = VisualTab:CreateButton({
    Name = "🔍 Scan All UI (Debug)",
    Callback = function()
        local count = scanAllUI()
        Rayfield:Notify({
            Title = "UI Scanner",
            Content = "Found " .. count .. " elements. Check console (F9)",
            Duration = 5,
        })
    end,
})

-- Manual Refresh Button
local RefreshCurrencyButton = VisualTab:CreateButton({
    Name = "🔄 Refresh Currency Display",
    Callback = function()
        local found = findCurrencyLabel()
        if found then
            updateCurrencyDisplay()
            Rayfield:Notify({
                Title = "Currency Display",
                Content = "Currency label found and updated!",
                Duration = 3,
            })
        else
            Rayfield:Notify({
                Title = "Currency Display",
                Content = "No currency label found. Use 'Scan All UI'",
                Duration = 5,
            })
        end
    end,
})

-- ========================================
-- PLAYER NAMETAG SECTION
-- ========================================
local NametagSection = VisualTab:CreateSection("🏷️ Nametag Removal")

-- Hide My Nametag Toggle (duplicate in Visual tab for convenience)
local hideMyNametagEnabled = false
local myNametagConnections = {}

local function hideMyNametag()
    pcall(function()
        if player.Character then
            for _, descendant in pairs(player.Character:GetDescendants()) do
                if descendant:IsA("BillboardGui") and descendant.Name ~= "ESP" then
                    descendant.Enabled = false
                end
            end
        end
    end)
end

local function showMyNametag()
    pcall(function()
        if player.Character then
            for _, descendant in pairs(player.Character:GetDescendants()) do
                if descendant:IsA("BillboardGui") and descendant.Name ~= "ESP" then
                    descendant.Enabled = true
                end
            end
        end
    end)
end

local function setupMyNametagMonitoring()
    for _, connection in pairs(myNametagConnections) do
        connection:Disconnect()
    end
    myNametagConnections = {}
    
    pcall(function()
        if player.Character and hideMyNametagEnabled then
            table.insert(myNametagConnections, player.Character.DescendantAdded:Connect(function(descendant)
                if hideMyNametagEnabled and descendant:IsA("BillboardGui") and descendant.Name ~= "ESP" then
                    task.wait(0.05)
                    descendant.Enabled = false
                end
            end))
        end
    end)
end

task.spawn(function()
    while task.wait(0.05) do
        if hideMyNametagEnabled then
            hideMyNametag()
        end
    end
end)

local HideMyNametagToggle = VisualTab:CreateToggle({
    Name = "Hide My Nametag",
    CurrentValue = false,
    Flag = "HideMyNametag",
    Callback = function(value)
        hideMyNametagEnabled = value
        print("Hide My Nametag is now " .. (value and "enabled" or "disabled"))
        
        if value then
            hideMyNametag()
            setupMyNametagMonitoring()
        else
            showMyNametag()
            for _, connection in pairs(myNametagConnections) do
                connection:Disconnect()
            end
            myNametagConnections = {}
        end
    end,
})

player.CharacterAdded:Connect(function(character)
    task.wait(1)
    if hideMyNametagEnabled then
        hideMyNametag()
        setupMyNametagMonitoring()
    end
end)

-- Remove All Nametags Toggle
local removeAllNametagsEnabled = false

local function removeAllNametags()
    pcall(function()
        for _, targetPlayer in pairs(game.Players:GetPlayers()) do
            if targetPlayer.Character then
                for _, descendant in pairs(targetPlayer.Character:GetDescendants()) do
                    if descendant:IsA("BillboardGui") and descendant.Name ~= "ESP" then
                        descendant.Enabled = false
                    end
                end
            end
        end
    end)
end

local function restoreAllNametags()
    pcall(function()
        for _, targetPlayer in pairs(game.Players:GetPlayers()) do
            if targetPlayer.Character then
                for _, descendant in pairs(targetPlayer.Character:GetDescendants()) do
                    if descendant:IsA("BillboardGui") and descendant.Name ~= "ESP" then
                        descendant.Enabled = true
                    end
                end
            end
        end
    end)
end

task.spawn(function()
    while task.wait(0.1) do
        if removeAllNametagsEnabled then
            removeAllNametags()
        end
    end
end)

local RemoveAllNametagsToggle = VisualTab:CreateToggle({
    Name = "Remove All Player Nametags",
    CurrentValue = false,
    Flag = "RemoveAllNametags",
    Callback = function(value)
        removeAllNametagsEnabled = value
        print("Remove All Nametags is now " .. (value and "enabled" or "disabled"))
        
        if value then
            removeAllNametags()
        else
            restoreAllNametags()
        end
    end,
})

game.Players.PlayerAdded:Connect(function(newPlayer)
    newPlayer.CharacterAdded:Connect(function(character)
        task.wait(1)
        if removeAllNametagsEnabled then
            pcall(function()
                for _, descendant in pairs(character:GetDescendants()) do
                    if descendant:IsA("BillboardGui") and descendant.Name ~= "ESP" then
                        descendant.Enabled = false
                    end
                end
            end)
        end
    end)
end)

-- ========================================
-- CHANGELOG TAB - UPDATED
-- ========================================
local ChangelogTab = Window:CreateTab("📋 Changelog")

-- Version Info Section
local VersionSection = ChangelogTab:CreateSection("ℹ️ Version Information")

local VersionLabel = ChangelogTab:CreateParagraph({
    Title = "Current Version",
    Content = "Yuki Hub v2.0.0 - Major Feature Update 🚀\nRelease Date: January 31, 2025\n\nMassive Update:\n• Complete feature overhaul\n• New automation systems\n• Advanced visual tools\n• Performance optimizations\n• Quality of life improvements"
})

-- Update Details Section
local UpdateDetailsSection = ChangelogTab:CreateSection("🎉 v2.0.0 - What's New")

local UpdateDetails = ChangelogTab:CreateParagraph({
    Title = "Major Features",
    Content = "🧲 BALL MAGNET:\nPull the volleyball directly to you with adjustable magnetic force. Perfect for controlling the game flow.\n\n🏆 AUTO WIN POINT:\nExperimental feature that automatically positions the ball and executes perfect spikes to score points.\n\n📈 BALL TRAJECTORY:\nReal-time prediction system showing exactly where the ball will land. Green indicators mark the path.\n\n💰 VISUAL MONEY:\nDisplay any currency amount you want (client-side only). Flex with billions!"
})

local QualityOfLife = ChangelogTab:CreateParagraph({
    Title = "Quality of Life",
    Content = "⚡ INFINITE STAMINA:\nNever worry about running out of energy. Stay at maximum stamina forever.\n\n🛡️ ANTI-AFK:\nPrevent getting kicked for being idle. Perfect for farming or staying in lobbies.\n\n🚀 FPS BOOSTER:\nOptimize game graphics for better performance. Includes live FPS counter.\n\n❌ NO COOLDOWN (NOT WORKING):\nMarked for future fix. Coming in next update!"
})

local OrganizedUI = ChangelogTab:CreateParagraph({
    Title = "Organized Interface",
    Content = "📱 REORGANIZED PLAYER TAB:\nAll features now grouped by category:\n• Movement (Speed, Jump, Dive)\n• Offensive Powers (Spike, Serve, Tilt)\n• Setting Powers (Set)\n• Defensive Powers (Bump, Block)\n• Player Actions (Stamina, AFK, etc)\n\nMuch easier to find what you need!"
})

-- Main Features Section
local MainFeaturesSection = ChangelogTab:CreateSection("⭐ Core Features")

local AutoFeatures = ChangelogTab:CreateParagraph({
    Title = "🤖 Automation Systems",
    Content = "• Auto Hit Ball - Automatically hit when in range (5-50 units)\n• Auto Bump - Hold bump automatically when ball nearby\n• Ball Magnet - Pull ball towards you (10-200 strength)\n• Auto Win Point - Experimental auto-scoring system\n• Smart detection and tracking"
})

local HitboxFeaturesList = ChangelogTab:CreateParagraph({
    Title = "📦 Hitbox Extenders",
    Content = "Expand all volleyball action hitboxes:\n• Offensive: Spike, Serve\n• Setting: Set, Jump Set\n• Defensive: Block, Bump, Dive\n• Range: 1-100 units each\n• Transparency control: 0-1\n• Real-time size adjustments"
})

-- Player Features Summary
local PlayerFeaturesSection = ChangelogTab:CreateSection("👤 Player Enhancements")

local MovementFeatures = ChangelogTab:CreateParagraph({
    Title = "🏃 Movement & Control",
    Content = "• Walk Speed: 16-100 (2x-6x faster)\n• Dive Speed: 1-20x multiplier\n• Mid Air Speed: 1-20x multiplier\n• Jump Power: 1-10x with velocity boost\n• Directional Jump: Control jump direction with WASD\n• Smooth and responsive controls"
})

local PowerFeatures = ChangelogTab:CreateParagraph({
    Title = "💪 Power Multipliers",
    Content = "Boost all your actions (1-1000x):\n• Spike Power - One-hit kills\n• Tilt Power - Angled devastation\n• Serve Power - Unstoppable serves\n• Set Power - Perfect positioning\n• Bump Power - Super receives\n• Block Power - Impenetrable defense"
})

local ActionFeatures = ChangelogTab:CreateParagraph({
    Title = "🎮 Special Actions",
    Content = "• Infinite Stamina - Never tire out\n• Anti-AFK - Stay in game forever\n• Instant Serve - Press Z for instant serve\n• No Foot Fault - Perfect serve line\n• No Cooldown (Not Working) - Being fixed\n• Hide Nametag - Complete anonymity"
})

-- Visual Features Section
local VisualFeaturesSection = ChangelogTab:CreateSection("👁️ Visual & ESP")

local ESPFeatures = ChangelogTab:CreateParagraph({
    Title = "🔍 ESP Systems",
    Content = "• Ball ESP - Track volleyball position\n• Player ESP - See all opponents through walls\n• Ball Trajectory - Predict exact ball path\n• Custom colors for all ESP\n• Highlight system with name labels\n• Real-time updates"
})

local VisualCustomization = ChangelogTab:CreateParagraph({
    Title = "🎨 Visual Customization",
    Content = "• Visual Money - Display any currency amount\n• Hide My Nametag - Personal invisibility\n• Remove All Nametags - Hide everyone\n• Ball trajectory indicators\n• Color pickers for ESP\n• Adjustable transparency"
})

-- Performance Section
local PerformanceSection = ChangelogTab:CreateSection("⚡ Performance & Stability")

local PerformanceInfo = ChangelogTab:CreateParagraph({
    Title = "🚀 Optimization",
    Content = "• FPS Booster - Graphics optimization\n• Live FPS Counter - Monitor performance\n• All functions error-protected with pcall\n• Smooth 60+ FPS gameplay\n• Minimal lag impact\n• Efficient update loops\n• Resource-friendly design\n• Stable across all devices"
})

local StabilityInfo = ChangelogTab:CreateParagraph({
    Title = "🛡️ Stability Features",
    Content = "• Anti-crash protection\n• Automatic error recovery\n• Memory leak prevention\n• Connection monitoring\n• Safe disconnection handling\n• Clean code architecture"
})

-- Credits Section
local CreditsSection = ChangelogTab:CreateSection("💫 Credits & Info")

local CreditsInfo = ChangelogTab:CreateParagraph({
    Title = "👨‍💻 Development Team",
    Content = "Lead Developer: Yuki Hub Team\nUI Framework: Rayfield Interface Suite\nGame: Volleyball Legends by VLGC\nVersion: 2.0.0 - Major Update\n\nHuge thanks to:\n• Our amazing community\n• Feature suggestion contributors\n• Beta testers and bug reporters\n• Everyone who supports the project!\n\n🏐 Thank you for using Yuki Hub! 🏐"
})

local SupportInfo = ChangelogTab:CreateParagraph({
    Title = "📢 Coming Soon",
    Content = "🔮 Planned Features:\n• Fixed No Cooldown system\n• Advanced auto-play modes\n• Custom keybinds\n• Config save/load system\n• More ESP options\n• Team coordination tools\n\nStay tuned for updates!\nEnjoy dominating the court! 🎮✨"
})

-- Create Misc Tab
local MiscTab = Window:CreateTab("⚙️ Misc")

-- ========================================
-- PERFORMANCE SECTION
-- ========================================
local PerformanceSection = MiscTab:CreateSection("⚡ Performance")

-- FPS Booster Variables
local fpsBoosterEnabled = false

-- FPS Booster Toggle
local FPSBoosterToggle = MiscTab:CreateToggle({
    Name = "FPS Booster",
    CurrentValue = false,
    Flag = "FPSBooster",
    Callback = function(value)
        fpsBoosterEnabled = value
        print("FPS Booster is now " .. (value and "enabled" or "disabled"))
        
        pcall(function()
            local lighting = game:GetService("Lighting")
            local terrain = workspace.Terrain
            
            if value then
                -- Optimize graphics
                lighting.GlobalShadows = false
                lighting.FogEnd = 9e9
                lighting.Brightness = 0
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 0
                
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                
                -- Reduce part detail
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("BasePart") and not v:IsA("MeshPart") then
                        v.Material = Enum.Material.SmoothPlastic
                        v.Reflectance = 0
                    elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                        v.Enabled = false
                    elseif v:IsA("Explosion") then
                        v.BlastPressure = 1
                        v.BlastRadius = 1
                    end
                end
                
                Rayfield:Notify({
                    Title = "FPS Booster",
                    Content = "Graphics optimized for performance!",
                    Duration = 3,
                })
            else
                -- Restore graphics
                lighting.GlobalShadows = true
                lighting.Brightness = 2
                terrain.WaterWaveSize = 0.05
                terrain.WaterWaveSpeed = 8
                terrain.WaterReflectance = 0.4
                terrain.WaterTransparency = 0.3
                
                settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
                
                Rayfield:Notify({
                    Title = "FPS Booster",
                    Content = "Graphics restored to default!",
                    Duration = 3,
                })
            end
        end)
    end,
})

-- FPS Counter
local fpsLabel = MiscTab:CreateLabel("FPS: Calculating...")

task.spawn(function()
    local lastTime = tick()
    local fps = 0
    
    while task.wait(1) do
        local currentTime = tick()
        fps = math.floor(1 / (currentTime - lastTime))
        lastTime = currentTime
        
        pcall(function()
            fpsLabel:Set("FPS: " .. tostring(fps))
        end)
    end
end)

-- GUI Customization Section
local GUICustomSection = MiscTab:CreateSection("🎨 GUI Theme")

-- Theme Buttons
local DefaultThemeButton = MiscTab:CreateButton({
    Name = "Default Theme",
    Callback = function()
        Window.ModifyTheme('Default')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Default theme activated!",
            Duration = 3,
        })
    end,
})

local LightThemeButton = MiscTab:CreateButton({
    Name = "Light Theme",
    Callback = function()
        Window.ModifyTheme('Light')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Light theme activated!",
            Duration = 3,
        })
    end,
})

local DarkThemeButton = MiscTab:CreateButton({
    Name = "Dark Theme",
    Callback = function()
        Window.ModifyTheme('Dark')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Dark theme activated!",
            Duration = 3,
        })
    end,
})

local AmberThemeButton = MiscTab:CreateButton({
    Name = "Amber Theme",
    Callback = function()
        Window.ModifyTheme('Amber')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Amber theme activated!",
            Duration = 3,
        })
    end,
})

local AmethystThemeButton = MiscTab:CreateButton({
    Name = "Amethyst Theme",
    Callback = function()
        Window.ModifyTheme('Amethyst')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Amethyst theme activated!",
            Duration = 3,
        })
    end,
})

local BloomThemeButton = MiscTab:CreateButton({
    Name = "Bloom Theme",
    Callback = function()
        Window.ModifyTheme('Bloom')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Bloom theme activated!",
            Duration = 3,
        })
    end,
})

local GreenThemeButton = MiscTab:CreateButton({
    Name = "Green Theme",
    Callback = function()
        Window.ModifyTheme('Green')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Green theme activated!",
            Duration = 3,
        })
    end,
})

local OceanThemeButton = MiscTab:CreateButton({
    Name = "Ocean Theme",
    Callback = function()
        Window.ModifyTheme('Ocean')
        Rayfield:Notify({
            Title = "Theme Applied",
            Content = "Ocean theme activated!",
            Duration = 3,
        })
    end,
})

-- Notification on load
Rayfield:Notify({
    Title = "⚡ Yuki Hub v2.0.0 Loaded!",
    Content = "Major Update - New Features! 🚀🏐",
    Duration = 5,
    Image = 4483362458,
})

print("⚡ Yuki Hub v2.0.0 - Volleyball Legends Loaded Successfully!")
print("🎉 Major Update: Ball Magnet, Auto Win, Trajectory, Infinite Stamina & More!")
print("📋 Check the Changelog tab for full details!")
