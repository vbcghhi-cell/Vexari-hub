
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "vexari",
    Icon = "door-open", -- lucide icon. optional
    Author = "เขตความรุนแรง", -- optional
})

local main = Window:Section({
    Title = "หลัก",
    Icon = "house",
    Opened = true,
})

local vis = main:Tab({
    Title = "ตาทิพย์",
    Icon = "eye", -- optional
    Locked = false,
})

local com = main:Tab({
    Title = "ต่อสู้",
    Icon = "swords", -- optional
    Locked = false,
})

--
--
--
--

-- ==========================================
-- Logic: Team ESP + Charm
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local EspEnabled = false

local function updateESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            
            if plr.Team and head then
                local teamColor = plr.TeamColor.Color
                
                -- 1. สร้างข้อความ ESP
                local esp = head:FindFirstChild("TeamESP")
                if not esp then
                    esp = Instance.new("BillboardGui")
                    esp.Name = "TeamESP"
                    esp.Size = UDim2.new(0, 150, 0, 40)
                    esp.StudsOffset = Vector3.new(0, 3, 0)
                    esp.AlwaysOnTop = true -- มองทะลุกำแพง
                    esp.Parent = head
                    
                    local label = Instance.new("TextLabel")
                    label.Name = "Label"
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.Font = Enum.Font.GothamBold
                    label.TextSize = 16
                    label.TextStrokeTransparency = 0
                    label.Parent = esp
                end
                
                local label = esp:FindFirstChild("Label")
                if label then
                    label.Text = "[" .. plr.Team.Name .. "] " .. plr.Name
                    label.TextColor3 = teamColor
                    label.TextStrokeColor3 = Color3.new(teamColor.R * 0.3, teamColor.G * 0.3, teamColor.B * 0.3)
                end
                
                -- 2. สร้าง Charm (Highlight ตัวละคร)
                local highlight = plr.Character:FindFirstChild("TeamHighlight")
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "TeamHighlight"
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- มองทะลุกำแพง
                    highlight.Parent = plr.Character
                end
                
                highlight.FillColor = teamColor
                highlight.OutlineColor = teamColor
                highlight.FillTransparency = 0.8 -- ตัวโปร่งใส 80%
                highlight.OutlineTransparency = 0 -- ขอบทึบ
                
            else
                -- ถ้าไม่มีทีมให้ลบออก
                if head and head:FindFirstChild("TeamESP") then head.TeamESP:Destroy() end
                if plr.Character:FindFirstChild("TeamHighlight") then plr.Character.TeamHighlight:Destroy() end
            end
        end
    end
end

-- อัปเดตตลอดเวลา (Real-time)
RunService.RenderStepped:Connect(function()
    if EspEnabled then
        pcall(updateESP) 
    end
end)

-- ลบ ESP ทั้งหมดเมื่อปิด
local function clearAllESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character then
            if plr.Character:FindFirstChild("TeamHighlight") then plr.Character.TeamHighlight:Destroy() end
            if plr.Character:FindFirstChild("Head") and plr.Character.Head:FindFirstChild("TeamESP") then plr.Character.Head.TeamESP:Destroy() end
        end
    end
end

-- ==========================================
-- Toggle (เอาไปวางใน Section ของพี่)
-- ==========================================
vis:Toggle({
    Title = "Team ESP + Charm",
    Desc = "มองทะลุกำแพง + เรืองแสงตามสีทีม",
    Value = false,
    Callback = function(state)
        EspEnabled = state
        if state then
            updateESP()
        else
            clearAllESP()
        end
    end
})

-- ==========================================
-- Wind UI + Auto Parry (Smart KysHub Logic)
-- ==========================================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- 1. Auto Parry Logic (จาก KysHub)
-- ==========================================
local VD_ATTACK_ANIMS = {
    ["rbxassetid://113255068724446"] = "Attack1",
    ["rbxassetid://74968262036854"]  = "Attack2",
    ["rbxassetid://110355011987939"] = "Attack3",
    ["rbxassetid://139369275981139"] = "Attack4",
    ["rbxassetid://132817836308238"] = "Attack5",
    ["rbxassetid://129784271201071"] = "Attack6",
    ["rbxassetid://133963973694098"] = "Attack7",
    ["rbxassetid://117042998468241"] = "Attack8",
    ["rbxassetid://105374834496520"] = "Attack9",
    ["rbxassetid://111920872708571"] = "Attack10",
    ["rbxassetid://78432063483146"]  = "Attack11",
    ["rbxassetid://118907603246885"] = "Attack12",
    ["rbxassetid://138720291317243"] = "Attack13",
    ["rbxassetid://115244153053858"] = "Attack14",
    ["rbxassetid://130593238885843"] = "Attack15",
    ["rbxassetid://122812055447896"] = "Attack16",
    ["rbxassetid://78935059863801"]  = "Attack17",
    ["rbxassetid://135002183282873"] = "Attack18",
    ["rbxassetid://121216847022485"] = "Attack19",
}

local ParryState = {
    Enabled = false,
    Cooldown = false,
    CooldownThread = nil,
    Attached = {},
    Distance = 10,
}

local function IsDowned(char)
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return true end
    local state = char:GetAttribute("State")
    return state == "Downed" or state == "Dead"
end

local function GetParryRemote()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local items = remotes and remotes:FindFirstChild("Items")
    local dagger = items and items:FindFirstChild("Parrying Dagger")
    return dagger and dagger:FindFirstChild("parry")
end

local function TapMobileParryButton()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local survivorMob = playerGui:FindFirstChild("Survivor-mob")
    local parryBtn = survivorMob and survivorMob:FindFirstChild("Controls") and survivorMob.Controls:FindFirstChild("Gui-mob")

    if parryBtn and parryBtn.Visible then
        if firesignal then
            pcall(function()
                firesignal(parryBtn.MouseButton1Down)
                task.wait(0.01)
                firesignal(parryBtn.MouseButton1Up)
            end)
        end
    else
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 0)
            task.wait(0.01)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 0)
        end)
    end
end

local function ExecuteParry()
    if ParryState.Cooldown then return end
    pcall(function()
        local parryRemote = GetParryRemote()
        if parryRemote then
            for i = 1, 10 do parryRemote:FireServer() end
        end
        task.spawn(TapMobileParryButton)
    end)
end

local function ListenToParryResult()
    task.spawn(function()
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local dagger = remotes and remotes:WaitForChild("Items", 5):WaitForChild("Parrying Dagger", 5)
        local parryResult = dagger and dagger:WaitForChild("parryResult", 5)
        
        if parryResult then
            parryResult.OnClientEvent:Connect(function(success, cdTime)
                local cd = tonumber(cdTime) or (success and 90 or 60)
                ParryState.Cooldown = true
                if ParryState.CooldownThread then task.cancel(ParryState.CooldownThread) end
                ParryState.CooldownThread = task.delay(cd, function()
                    ParryState.Cooldown = false
                end)
            end)
        end
    end)
end
ListenToParryResult()

local function AttachParrySensor(killerChar)
    if not killerChar or ParryState.Attached[killerChar] then return end
    ParryState.Attached[killerChar] = true
    
    local humanoid = killerChar:FindFirstChild("Humanoid") or killerChar:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 5)
    if not animator then return end
    
    humanoid.ChildAdded:Connect(function(child)
        if child:IsA("Animator") then
            ParryState.Attached[killerChar] = nil
            AttachParrySensor(killerChar)
        end
    end)
    killerChar.AncestryChanged:Connect(function(_, parent)
        if not parent then ParryState.Attached[killerChar] = nil end
    end)
    
    animator.AnimationPlayed:Connect(function(track)
        if not ParryState.Enabled or ParryState.Cooldown then return end
        
        local animId = track.Animation and track.Animation.AnimationId or ""
        if not VD_ATTACK_ANIMS[animId] then return end
        
        local myChar = LocalPlayer.Character
        if not myChar or IsDowned(myChar) then return end
        
        local myHRP = myChar:FindFirstChild("HumanoidRootPart")
        local kHRP = killerChar:FindFirstChild("HumanoidRootPart")
        if not myHRP or not kHRP then return end
        
        local delta = myHRP.Position - kHRP.Position
        if delta.Magnitude > ParryState.Distance then return end
        
        local flatDelta = Vector3.new(delta.X, 0, delta.Z)
        if flatDelta.Magnitude > 0 then
            local isFacing = Vector3.new(kHRP.CFrame.LookVector.X, 0, kHRP.CFrame.LookVector.Z).Unit:Dot(flatDelta.Unit)
            if isFacing < 0.6 then return end -- Killer ต้องหันหน้าเข้าหาเรา
        end
        
        ExecuteParry()
    end)
end

local function TryAttachKiller(plr)
    if plr == LocalPlayer then return end
    if plr.Team and plr.Team.Name == "Killer" and plr.Character then
        AttachParrySensor(plr.Character)
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    plr.CharacterAdded:Connect(function() TryAttachKiller(plr) end)
    plr:GetPropertyChangedSignal("Team"):Connect(function() TryAttachKiller(plr) end)
    TryAttachKiller(plr)
end
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function() TryAttachKiller(plr) end)
    plr:GetPropertyChangedSignal("Team"):Connect(function() TryAttachKiller(plr) end)
end)

task.spawn(function()
    while true do
        task.wait(5)
        if ParryState.Enabled then
            for _, plr in ipairs(Players:GetPlayers()) do TryAttachKiller(plr) end
        end
    end
end)

com:Toggle({
    Title = "ตีโต้",
    Desc = "บล็อกอัตโนมัติเมื่อ Killer เงื้อมือ",
    Icon = "shield-check",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        ParryState.Enabled = state
        if not state then
            ParryState.Cooldown = false
            if ParryState.CooldownThread then
                task.cancel(ParryState.CooldownThread)
                ParryState.CooldownThread = nil
            end
        end
        
        WindUI:Notify({
            Title = "Auto Parry",
            Content = state and "เปิดระบบป้องกันอัตโนมัติแล้ว" or "ปิดระบบป้องกัน",
            Duration = 2,
        })
    end,
})
-- ==========================================
-- Auto Skillcheck Logic
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local AutoSkill = {
    Enabled = false,
    Mode = "Perfect", -- "Normal", "Perfect", "Instant"
    LastGoalRotation = nil,
    HasClickedThisGoal = false,
    LastLineRotation = nil,
    LastTick = nil,
    WasActive = false,
    PerfectLastGoalRotation = nil,
    PerfectHasClickedThisGoal = false,
    PerfectLastLineRotation = nil,
    PerfectLastTick = nil,
    PerfectWasActive = false,
    InstantHasClicked = false,
}

local function PressSkill()
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    if isMobile then
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        local btn = playerGui and playerGui:FindFirstChild("check", true)
        if btn and btn:IsA("GuiObject") then
            local pos = btn.AbsolutePosition
            local size = btn.AbsoluteSize
            local inset = GuiService:GetGuiInset()
            local x = pos.X + (size.X / 2) + inset.X
            local y = pos.Y + (size.Y / 2) + inset.Y
            pcall(function() VirtualInputManager:SendTouchEvent(8822, Enum.UserInputState.Begin.Value, x, y) end)
            task.wait(0.01)
            pcall(function() VirtualInputManager:SendTouchEvent(8822, Enum.UserInputState.End.Value, x, y) end)
            pcall(function()
                if firesignal and btn.MouseButton1Click then firesignal(btn.MouseButton1Click) end
            end)
        end
    else
        pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game) end)
        task.wait(0.01)
        pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game) end)
    end
end

local function GetSkillCheck()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return nil end
    for _, guiName in ipairs({ "SkillCheckPromptGui", "SkillCheckPromptGui-con" }) do
        local gui = playerGui:FindFirstChild(guiName, true)
        if gui then
            local check = gui:FindFirstChild("Check", true)
            if check and check.Visible then
                local line = check:FindFirstChild("Line", true)
                local goal = check:FindFirstChild("Goal", true)
                if line and goal then return line, goal end
            end
        end
    end
    return nil
end

local function AngularDelta(from, to)
    local d = to - from
    if d > 180 then d = d - 360 end
    if d < -180 then d = d + 360 end
    return d
end

local function CrossedZone(prevLr, lr, startPos, endPos)
    local function inZone(r)
        if startPos > endPos then return r >= startPos or r <= endPos end
        return r >= startPos and r <= endPos
    end
    if inZone(lr) then return true end
    if prevLr == nil then return false end
    local delta = AngularDelta(prevLr, lr)
    local steps = math.abs(math.floor(delta))
    if steps < 2 then return false end
    local stepSize = delta / steps
    for i = 1, steps do
        if inZone((prevLr + stepSize * i) % 360) then return true end
    end
    return false
end

local function NormalSkillcheckUpdate()
    local line, goal = GetSkillCheck()
    if not (line and goal) then
        AutoSkill.LastGoalRotation, AutoSkill.HasClickedThisGoal, AutoSkill.LastLineRotation, AutoSkill.LastTick, AutoSkill.WasActive = nil, false, nil, nil, false
        return
    end
    local lr, gr, now = line.Rotation % 360, goal.Rotation % 360, os.clock()
    if not AutoSkill.WasActive then
        AutoSkill.WasActive = true
        AutoSkill.HasClickedThisGoal = false
        AutoSkill.LastGoalRotation = gr
        AutoSkill.LastLineRotation = lr
        AutoSkill.LastTick = now
        return
    end
    if AutoSkill.LastGoalRotation and math.abs(AngularDelta(AutoSkill.LastGoalRotation, gr)) > 5 then
        AutoSkill.HasClickedThisGoal = false
        AutoSkill.LastLineRotation = nil
        AutoSkill.LastTick = nil
    end
    AutoSkill.LastGoalRotation = gr
    if AutoSkill.HasClickedThisGoal then
        AutoSkill.LastLineRotation = lr
        AutoSkill.LastTick = now
        return
    end
    if AutoSkill.LastLineRotation and AutoSkill.LastTick then
        local dt = now - AutoSkill.LastTick
        if dt > 0 then
            local lineSpeed = AngularDelta(AutoSkill.LastLineRotation, lr) / dt
            local predicted = (lr + lineSpeed * dt * 0) % 360
            if CrossedZone(AutoSkill.LastLineRotation, predicted, (gr + 104) % 360, (gr + 109) % 360) then
                AutoSkill.HasClickedThisGoal = true
                task.spawn(function() task.wait(0.03) PressSkill() end)
            end
        end
    end
    AutoSkill.LastLineRotation = lr
    AutoSkill.LastTick = now
end

local function PerfectSkillcheckUpdate()
    local line, goal = GetSkillCheck()
    if not (line and goal) then
        AutoSkill.PerfectLastGoalRotation, AutoSkill.PerfectHasClickedThisGoal, AutoSkill.PerfectLastLineRotation, AutoSkill.PerfectLastTick, AutoSkill.PerfectWasActive = nil, false, nil, nil, false
        return
    end
    local lr, gr, now = line.Rotation % 360, goal.Rotation % 360, os.clock()
    if not AutoSkill.PerfectWasActive then
        AutoSkill.PerfectWasActive = true
        AutoSkill.PerfectHasClickedThisGoal = false
        AutoSkill.PerfectLastGoalRotation = gr
        AutoSkill.PerfectLastLineRotation = lr
        AutoSkill.PerfectLastTick = now
        return
    end
    if AutoSkill.PerfectLastGoalRotation and math.abs(AngularDelta(AutoSkill.PerfectLastGoalRotation, gr)) > 5 then
        AutoSkill.PerfectHasClickedThisGoal = false
        AutoSkill.PerfectLastLineRotation = nil
        AutoSkill.PerfectLastTick = nil
    end
    AutoSkill.PerfectLastGoalRotation = gr
    if AutoSkill.PerfectHasClickedThisGoal then
        AutoSkill.PerfectLastLineRotation = lr
        AutoSkill.PerfectLastTick = now
        return
    end
    if AutoSkill.PerfectLastLineRotation and AutoSkill.PerfectLastTick then
        local dt = now - AutoSkill.PerfectLastTick
        if dt > 0 then
            local lineSpeed = AngularDelta(AutoSkill.PerfectLastLineRotation, lr) / dt
            local predicted = (lr + lineSpeed * dt * 0) % 360
            if CrossedZone(AutoSkill.PerfectLastLineRotation, predicted, (gr + 104) % 360, (gr + 108) % 360) then
                AutoSkill.PerfectHasClickedThisGoal = true
                PressSkill()
            end
        end
    end
    AutoSkill.PerfectLastLineRotation = lr
    AutoSkill.PerfectLastTick = now
end

local function InstantSkillcheckUpdate()
    if AutoSkill.InstantHasClicked then return end
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local prompt = playerGui and (playerGui:FindFirstChild("SkillCheckPromptGui") or playerGui:FindFirstChild("SkillCheckPromptGui-con"))
    if not prompt then return end
    local check = prompt:FindFirstChild("Check")
    if not check or not check.Visible then return end
    local line = check:FindFirstChild("Line")
    local goal = check:FindFirstChild("Goal")
    if not line or not goal then return end
    line.Rotation = goal.Rotation + 109
    AutoSkill.InstantHasClicked = true
    task.spawn(function()
        PressSkill()
        task.wait(0.2)
        AutoSkill.InstantHasClicked = false
    end)
end

RunService.RenderStepped:Connect(function()
    if not AutoSkill.Enabled then return end
    if AutoSkill.Mode == "Perfect" then
        PerfectSkillcheckUpdate()
    elseif AutoSkill.Mode == "Instant" then
        InstantSkillcheckUpdate()
    else
        NormalSkillcheckUpdate()
    end
end)

-- ==========================================
-- UI (เอาไปแปะใน Tab ของพี่)
-- ==========================================
local SkillSection = Tab:Section({ Title = "Auto Skillcheck", Side = "Right" })

com:Toggle({
    Title = "กด Skillcheck",
    Desc = "กดสกิลเช็คอัตโนมัติ",
    Icon = "target",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AutoSkill.Enabled = state
    end,
})

com:Dropdown({
    Title = "โหมดการกด",
    Desc = "Perfect = แม่นยำ, Instant = โกงความเร็ว",
    Values = { "Normal", "Perfect", "Instant" },
    Default = "Perfect",
    Callback = function(selected)
        AutoSkill.Mode = selected
    end,
})
