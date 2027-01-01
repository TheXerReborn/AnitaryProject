--[[
    ╔════════════════════════════════════════════════════════════════╗
    ║                         IDEKHERE HUB                           ║
    ║                Complete Blox Fruits Script Hub                 ║
    ╚════════════════════════════════════════════════════════════════╝
]]

-- ================================================================
-- [PART 1] INITIALIZATION & SERVICES
-- ================================================================
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer

-- รอโหลดตัวเกมสมบูรณ์
if not game:IsLoaded() then
    local loadingMsg = Instance.new("Message", workspace)
    loadingMsg.Text = "[IDekhere Hub] รอตัวเกมกำลังโหลด..."
    game.Loaded:Wait()
    loadingMsg:Destroy()
    task.wait(1)
end

-- ดึง Services ที่จำเป็นทั้งหมด
local Players           = game:GetService("Players")
local LocalPlayer       = Players.LocalPlayer
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local TeleportService   = game:GetService("TeleportService")
local HttpService       = game:GetService("HttpService")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui           = game:GetService("CoreGui")

-- ตรวจสอบโลกปัจจุบัน (Sea 1, 2, 3)
local World1, World2, World3 = false, false, false
if game.PlaceId == 2753915549 then
    World1 = true
elseif game.PlaceId == 4442272183 then
    World2 = true
elseif game.PlaceId == 7449423635 then
    World3 = true
end


-- ================================================================
-- [PART 2] CONFIGURATION & SAVE/LOAD SYSTEM
-- ================================================================
local folderName = "IDekHere Hub Data"
local playerName = LocalPlayer.Name:gsub("[^%w_ ]", "")
local fileName   = folderName .. "/Blox Fruit [ " .. playerName .. " ].json"

local defaultSettings = {
    Select_Team                 = "Pirate",
    Auto_Farm_Level             = false,
    Auto_Second_Sea             = false,
    Auto_Third_Sea              = false,
    Select_Materials            = "",
    Auto_Farm_Material          = false,
    Select_Island               = "",
    WayPoint                    = {0, 25, 0},
    Auto_Chest_Island           = false,
    Auto_Collect_Fruit          = false,
    Select_Boss                 = "",
    Auto_Farm_Boss              = false,
    Auto_Farm_All_Boss          = false,
    Auto_Farm_All_Boss_Hop      = false,
    Select_Item_Type            = "Melee",
    Select_Mode_Attack          = "Fast",
    Auto_Attack                 = false,
    Add_Attack_Manual           = false,
    Select_Bring_Distance       = 250,
    Select_Mode_Bring           = "Normal",
    Bring_Mob                   = false,
    Tween_Speed                 = 250,
    Distance_For_Tp             = 150,
    Pos_X                       = 0,
    Pos_Y                       = 25,
    Pos_Z                       = 0,
    Disible_Notifications       = false,
    Auto_Activate_Race_Ability  = false,
    Auto_Activate_RaceV4_Ability= false,
    Select_Stats                = {},
    Select_Point_Stats          = 1,
    Auto_Stats                  = false,
    Auto_Super_Human            = false,
    Auto_Death_Step             = false,
    Auto_Shark_Man              = false,
    Auto_Electric_Claw          = false,
    Auto_Dragon_Talon           = false,
    Auto_God_Human              = false,
    Select_Sword                = "Katana",
    Auto_Find_Sword             = false,
    Auto_Chest                  = false,
    Auto_Random_Fruit           = false,
    Auto_Store_Fruit            = false,
    Auto_Buso                   = true,
    Auto_Ken                    = false,
    Walk_Speed                  = 16,
    Jump_Power                  = 50,
    UI_Accent                   = "Cyan",
    UI_Minimize_Mode            = "Mini",
    UI_Width                    = 600,
    UI_Height                   = 400,
    UI_Transparency             = 0,
    -- ฟีเจอร์จากโค้ดเก่า (ReBornXer Hub)
    Remove_Effect               = false,
    Black_Screen                = false,
    Fly                         = false,
    Full_Bright                 = false,
    Remove_Fog                  = false,
    Walk_Water                  = false,
    Unlock_FPS                  = false,
    FPS_Cap                     = 60,
    Highlight_Mode              = false,
    Gun_Attack                  = false,
    Tp_Fruit_Spawn              = false,
    Select_Code                 = "",
    Select_Haki_State           = "State 0",
}

_G.SST = defaultSettings

if not isfolder(folderName) then
    makefolder(folderName)
end

function loadcheck()
    if not isfile(fileName) then
        _G.SST = defaultSettings
        writefile(fileName, HttpService:JSONEncode(_G.SST))
    end
end

function SS()
    if _G.SST then
        writefile(fileName, HttpService:JSONEncode(_G.SST))
    else
        loadcheck()
    end
end

function LoadSetting()
    if isfile(fileName) then
        local content = readfile(fileName)
        local success, result = pcall(function()
            return HttpService:JSONDecode(content)
        end)

        if success and result then
            for k, v in pairs(defaultSettings) do
                if result[k] == nil then
                    result[k] = v
                end
            end
            _G.SST = result
        else
            _G.SST = defaultSettings
            SS()
        end
    else
        loadcheck()
    end
end

loadcheck()
LoadSetting()


-- ================================================================
-- [PART 3] AUTO SELECT TEAM
-- ================================================================
task.spawn(function()
    local gui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not gui then return end
    local mainMinimal = gui:WaitForChild("Main (minimal)", 10) or gui:WaitForChild("Main", 10)
    if not mainMinimal then return end
    local chooseTeam = mainMinimal:FindFirstChild("ChooseTeam")

    local vim = game:GetService("VirtualInputManager")
    local function ForceClick(btn)
        if not btn then return end
        local pos = btn.AbsolutePosition + (btn.AbsoluteSize / 2)
        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
        task.wait(0.05)
        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
    end

    local Team = _G.SST.Select_Team or "Pirate"
    if chooseTeam then
        repeat
            task.wait(0.5)
            if chooseTeam.Visible then
                if Team == "Pirate" and chooseTeam:FindFirstChild("Container") and chooseTeam.Container:FindFirstChild("Pirates") then
                    ForceClick(chooseTeam.Container.Pirates.Frame.TextButton)
                elseif Team == "Marine" and chooseTeam:FindFirstChild("Container") and chooseTeam.Container:FindFirstChild("Marines") then
                    ForceClick(chooseTeam.Container.Marines.Frame.TextButton)
                elseif chooseTeam:FindFirstChild("Container") and chooseTeam.Container:FindFirstChild("Pirates") then
                    ForceClick(chooseTeam.Container.Pirates.Frame.TextButton)
                end
            end
        until LocalPlayer.Team ~= nil or not chooseTeam.Visible
    end
end)


-- ================================================================
-- [PART 4] CORE UTILITIES & MOVEMENT
-- ================================================================
local currentTween   = nil
local StopTweenFlag  = false
local NotAutoEquip   = false

-- ฟังก์ชันสลับเซิร์ฟเวอร์ (Server Hop)
function Hop()
    local PlaceID = game.PlaceId
    local AllIDs = {}
    local foundAnything = ""
    local actualHour = os.date("!*t").hour

    pcall(function()
        AllIDs = HttpService:JSONDecode(readfile("NotSameServers.json"))
    end)
    if #AllIDs == 0 then
        table.insert(AllIDs, actualHour)
        pcall(function() writefile("NotSameServers.json", HttpService:JSONEncode(AllIDs)) end)
    end

    local function TPReturner()
        local Site
        if foundAnything == "" then
            Site = HttpService:JSONDecode(game:HttpGet('https://games.roblox.com/v1/games/' .. PlaceID .. '/servers/0?sortOrder=2&excludeFullGames=true&limit=100'))
        else
            Site = HttpService:JSONDecode(game:HttpGet('https://games.roblox.com/v1/games/' .. PlaceID .. '/servers/0?sortOrder=2&excludeFullGames=true&limit=100&cursor=' .. foundAnything))
        end
        if Site.nextPageCursor and Site.nextPageCursor ~= "null" and Site.nextPageCursor ~= nil then
            foundAnything = Site.nextPageCursor
        end
        for _, server in pairs(Site.data) do
            local Possible = true
            if server.maxPlayers > server.playing and server.id ~= game.JobId then
                for _, Existing in pairs(AllIDs) do
                    if tostring(server.id) == tostring(Existing) then
                        Possible = false
                    end
                end
                if Possible then
                    table.insert(AllIDs, server.id)
                    pcall(function() writefile("NotSameServers.json", HttpService:JSONEncode(AllIDs)) end)
                    TeleportService:TeleportToPlaceInstance(PlaceID, server.id, LocalPlayer)
                    task.wait(4)
                end
            end
        end
    end
    while task.wait() do
        pcall(TPReturner)
    end
end

-- ฟังก์ชัน Rejoin เซิร์ฟเวอร์เดิม
function Rejoin()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end

-- ฟังก์ชันหยุด Tween
function StopTween()
    StopTweenFlag = true
    if currentTween then
        currentTween:Cancel()
        currentTween = nil
    end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:FindFirstChild("BodyClip") then
        hrp.BodyClip:Destroy()
    end
    StopTweenFlag = false
end

-- ฟังก์ชันเดินทางแบบ Tween & Instant TP
function Tween(Pos)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChild("Humanoid")
    if not hrp or not humanoid then return end

    local distance = (Pos.Position - hrp.Position).Magnitude

    if humanoid.Sit then
        humanoid.Sit = false
    end

    local speed = _G.SST.Tween_Speed or 250
    local tpDist = _G.SST.Distance_For_Tp or 150
    local tweenTime = math.max(distance / speed, 0.05)

    if distance <= tpDist then
        if currentTween then currentTween:Cancel() end
        hrp.CFrame = Pos
        return
    end

    if StopTweenFlag then
        if currentTween then currentTween:Cancel() end
        return
    end

    if not currentTween or (currentTween.PlaybackState ~= Enum.PlaybackState.Playing) then
        local tweenInfo = TweenInfo.new(tweenTime, Enum.EasingStyle.Linear)
        currentTween = TweenService:Create(hrp, tweenInfo, {CFrame = Pos})
        currentTween:Play()
    end
end

-- ฟังก์ชันสวมใส่อาวุธ
function Equip(ToolSe)
    if not NotAutoEquip and ToolSe and ToolSe ~= "" then
        if LocalPlayer.Backpack:FindFirstChild(ToolSe) then
            local Tool = LocalPlayer.Backpack:FindFirstChild(ToolSe)
            task.wait(0.05)
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid:EquipTool(Tool)
            end
        end
    end
end

function UnEquip(Weapon)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(Weapon) then
        NotAutoEquip = true
        task.wait(0.2)
        LocalPlayer.Character:FindFirstChild(Weapon).Parent = LocalPlayer.Backpack
        task.wait(0.1)
        NotAutoEquip = false
    end
end

-- Noclip & Anti-Fall ลอยตัวกันตกโลก
task.spawn(function()
    while task.wait(0.1) do
        pcall(function()
            local active = _G.SST.Auto_Farm_Level or _G.SST.Auto_Farm_Boss or _G.SST.Auto_Farm_All_Boss or _G.SST.Auto_Second_Sea or _G.SST.Auto_Third_Sea or _G.SST.Auto_Farm_Material or _G.SST.Auto_Find_Sword
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if active then
                    if not hrp:FindFirstChild("BodyClip") then
                        local Noclip = Instance.new("BodyVelocity")
                        Noclip.Name = "BodyClip"
                        Noclip.Parent = hrp
                        Noclip.MaxForce = Vector3.new(100000, 100000, 100000)
                        Noclip.Velocity = Vector3.new(0, 0, 0)
                    end
                else
                    local bodyClip = hrp:FindFirstChild("BodyClip")
                    if bodyClip then bodyClip:Destroy() end
                end
            end
        end)
    end
end)

RunService.Stepped:Connect(function()
    pcall(function()
        local active = _G.SST.Auto_Farm_Level or _G.SST.Auto_Farm_Boss or _G.SST.Auto_Farm_All_Boss or _G.SST.Auto_Second_Sea or _G.SST.Auto_Third_Sea or _G.SST.Auto_Farm_Material or _G.SST.Auto_Find_Sword
        if active and LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end)
end)


-- ================================================================
-- [PART 5] COMBAT ENGINE
-- ================================================================
_G.SpeedAttack = 0.05

-- ฟังก์ชันเปิดใช้งานฮาคิเกราะ (Buso)
function AutoHaki()
    pcall(function()
        if _G.SST.Auto_Buso and not LocalPlayer.Character:FindFirstChild("HasBuso") then
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end
    end)
end

-- หา remote โจมตี (Modules.Net ก่อน ถ้าไม่เจอค่อยค้นทั้ง ReplicatedStorage)
local _cachedAtk, _cachedHit
local function GetAttackRemotes()
    if _cachedAtk and _cachedAtk.Parent and _cachedHit and _cachedHit.Parent then
        return _cachedAtk, _cachedHit
    end
    local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
    if net then
        local a = net:FindFirstChild("RE/RegisterAttack")
        local h = net:FindFirstChild("RE/RegisterHit")
        if a and h then
            _cachedAtk, _cachedHit = a, h
            return a, h
        end
    end
    local foundA, foundH
    for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
        if d.Name == "RE/RegisterAttack" then foundA = d
        elseif d.Name == "RE/RegisterHit" then foundH = d end
    end
    _cachedAtk, _cachedHit = foundA, foundH
    return foundA, foundH
end

-- Fast Attack: เลือกศัตรูทุกตัวใน workspace.Enemies ที่ยังมีชีวิต (แบบเดียวกับโค้ดเก่า)
-- ส่ง HumanoidRootPart ของตัวใกล้สุดเป็นเป้าหมายหลัก, each entry = { enemy, HumanoidRootPart }
local function GetAttackTargets(hrp)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil, nil end

    local slots = {}
    for _, enemy in ipairs(enemies:GetChildren()) do
        local eHrp = enemy:FindFirstChild("HumanoidRootPart")
        local eHum = enemy:FindFirstChild("Humanoid")
        if eHrp and eHum and eHum.Health > 0 then
            local dist = (eHrp.Position - hrp.Position).Magnitude
            table.insert(slots, { enemy = enemy, part = eHrp, dist = dist })
        end
    end

    if #slots == 0 then return nil, nil end
    table.sort(slots, function(a, b) return a.dist < b.dist end)

    local mainPart = slots[1].part
    local targets = {}
    for _, s in ipairs(slots) do
        table.insert(targets, { s.enemy, s.part })
    end
    return mainPart, targets
end

function Click()
    local success, attacked = pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChild("Humanoid")
        if not char or not hrp or not humanoid then return false end

        -- ใส่เครื่องมือที่เลือกจาก Backpack ถ้ายังไม่ได้ถือ
        local wanted = _G.ItemName
        local itemType = _G.SST and _G.SST.Select_Item_Type or "Melee"
        local function isRightType(v)
            if not v:IsA("Tool") then return false end
            local tip = v.ToolTip
            if tip == itemType then return true end
            if itemType == "Blox Fruit" and (tip == "Fruit" or tip == "Blox Fruit") then return true end
            return false
        end
        -- ถ้าไอเทมที่จำไว้ไม่ตรงประเภทที่เลือก ให้หาใหม่
        local toolInBag = wanted and wanted ~= "" and LocalPlayer.Backpack:FindFirstChild(wanted) or nil
        local toolInChar = wanted and wanted ~= "" and char:FindFirstChild(wanted) or nil
        local heldTool = char:FindFirstChildOfClass("Tool")
        local wantedOk = (toolInBag and isRightType(toolInBag)) or (toolInChar and isRightType(toolInChar)) or (heldTool and isRightType(heldTool))
        if not wantedOk then
            wanted = nil
            for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if isRightType(v) then
                    wanted = v.Name
                    _G.ItemName = wanted
                    break
                end
            end
            if not wanted then
                for _, v in ipairs(char:GetChildren()) do
                    if isRightType(v) then
                        wanted = v.Name
                        _G.ItemName = wanted
                        break
                    end
                end
            end
            -- ถ้าไม่เจอของตรงประเภท ให้ถือ Tool ไหนก็ได้ที่ยังมี (กันเซิร์ฟเวอร์ไม่ให้ตีเพราะมือเปล่า)
            if not wanted then
                for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
                    if v:IsA("Tool") then wanted = v.Name break end
                end
            end
        end
        if wanted and wanted ~= "" then
            local toolInChar = char:FindFirstChild(wanted)
            if not toolInChar then
                local toolInBag = LocalPlayer.Backpack:FindFirstChild(wanted)
                if toolInBag then
                    pcall(function() humanoid:EquipTool(toolInBag) end)
                    task.wait() -- รอ 1 frame ให้ Tool ถูกย้ายเข้า Character
                end
            end
        end

        local mainPart, targets = GetAttackTargets(hrp)
        if not mainPart then return false end

        local fired = false
        local regAtk, regHit = GetAttackRemotes()
        if regAtk then
            pcall(function() regAtk:FireServer(1) end)
            fired = true
        end
        if regHit then
            pcall(function() regHit:FireServer(mainPart, targets) end)
            fired = true
        end

        -- Activate Tool ด้วย (ถ้าไอเทมเป็น Tool จริง)
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function() tool:Activate() end)
            fired = true
        end

        return fired
    end)
    return success and attacked == true
end


-- ================================================================
-- [PART 6] QUEST & FARMING DATABASE
-- ================================================================
local Mon, LevelQuest, NameQuest, NameMon, CFrameQuest, PUK
local PosMon = nil

-- ข้อมูลเควสและการฟาร์ม (โลก 1, 2, 3)
function QuestFunction()
    local MyLevel = LocalPlayer.Data.Level.Value
    if World1 then
        if MyLevel <= 9 then
            Mon, LevelQuest, NameQuest, NameMon = "Bandit", 1, "BanditQuest1", "Bandit"
            PUK = CFrame.new(1216, 56, 1606)
            CFrameQuest = CFrame.new(1059, 15, 1550)
        elseif MyLevel <= 14 then
            Mon, LevelQuest, NameQuest, NameMon = "Monkey", 1, "JungleQuest", "Monkey"
            PUK = CFrame.new(-1496, 63, 35)
            CFrameQuest = CFrame.new(-1598, 35, 153)
        elseif MyLevel <= 29 then
            Mon, LevelQuest, NameQuest, NameMon = "Gorilla", 2, "JungleQuest", "Gorilla"
            PUK = CFrame.new(-1257, 65, -499)
            CFrameQuest = CFrame.new(-1598, 35, 153)
        elseif MyLevel <= 39 then
            Mon, LevelQuest, NameQuest, NameMon = "Pirate", 1, "BuggyQuest1", "Pirate"
            PUK = CFrame.new(-1178, 65, 3889)
            CFrameQuest = CFrame.new(-1141, 4, 3831)
        elseif MyLevel <= 59 then
            Mon, LevelQuest, NameQuest, NameMon = "Brute", 2, "BuggyQuest1", "Brute"
            PUK = CFrame.new(-1144, 90, 4307)
            CFrameQuest = CFrame.new(-1141, 4, 3831)
        elseif MyLevel <= 74 then
            Mon, LevelQuest, NameQuest, NameMon = "Desert Bandit", 1, "DesertQuest", "Desert Bandit"
            PUK = CFrame.new(919, 69, 4487)
            CFrameQuest = CFrame.new(894, 5, 4392)
        elseif MyLevel <= 89 then
            Mon, LevelQuest, NameQuest, NameMon = "Desert Officer", 2, "DesertQuest", "Desert Officer"
            PUK = CFrame.new(1580, 4, 4366)
            CFrameQuest = CFrame.new(894, 5, 4392)
        elseif MyLevel <= 99 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Bandit", 1, "SnowQuest", "Snow Bandit"
            PUK = CFrame.new(1365, 124, -1364)
            CFrameQuest = CFrame.new(1389, 88, -1298)
        elseif MyLevel <= 119 then
            Mon, LevelQuest, NameQuest, NameMon = "Snowman", 2, "SnowQuest", "Snowman"
            PUK = CFrame.new(1122, 143, -1539)
            CFrameQuest = CFrame.new(1389, 88, -1298)
        elseif MyLevel <= 149 then
            Mon, LevelQuest, NameQuest, NameMon = "Chief Petty Officer", 1, "MarineQuest2", "Chief Petty Officer"
            PUK = CFrame.new(-4882, 22, 4255)
            CFrameQuest = CFrame.new(-5039, 27, 4324)
        elseif MyLevel <= 174 then
            Mon, LevelQuest, NameQuest, NameMon = "Sky Bandit", 1, "SkyQuest", "Sky Bandit"
            PUK = CFrame.new(-4970, 294, -2890)
            CFrameQuest = CFrame.new(-4839, 716, -2619)
        elseif MyLevel <= 189 then
            Mon, LevelQuest, NameQuest, NameMon = "Dark Master", 2, "SkyQuest", "Dark Master"
            PUK = CFrame.new(-5220, 430, -2278)
            CFrameQuest = CFrame.new(-4839, 716, -2619)
        elseif MyLevel <= 209 then
            Mon, LevelQuest, NameQuest, NameMon = "Prisoner", 1, "PrisonerQuest", "Prisoner"
            PUK = CFrame.new(5308, 1, 475)
            CFrameQuest = CFrame.new(5308, 1, 475)
        elseif MyLevel <= 249 then
            Mon, LevelQuest, NameQuest, NameMon = "Dangerous Prisoner", 2, "PrisonerQuest", "Dangerous Prisoner"
            PUK = CFrame.new(5563, 67, 832)
            CFrameQuest = CFrame.new(5308, 1, 475)
        elseif MyLevel <= 299 then
            Mon, LevelQuest, NameQuest, NameMon = "Toga Warrior", 1, "ColosseumQuest", "Toga Warrior"
            PUK = CFrame.new(-1848, 42, -2794)
            CFrameQuest = CFrame.new(-1580, 6, -2986)
        elseif MyLevel <= 324 then
            Mon, LevelQuest, NameQuest, NameMon = "Military Soldier", 1, "MagmaQuest", "Military Soldier"
            PUK = CFrame.new(-5461, 44, 8457)
            CFrameQuest = CFrame.new(-5313, 10, 8515)
        elseif MyLevel <= 374 then
            Mon, LevelQuest, NameQuest, NameMon = "Military Spy", 2, "MagmaQuest", "Military Spy"
            PUK = CFrame.new(-5872, 143, 8790)
            CFrameQuest = CFrame.new(-5313, 10, 8515)
        elseif MyLevel <= 399 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Warrior", 1, "FishmanQuest", "Fishman Warrior"
            PUK = CFrame.new(60875, 35, 1434)
            CFrameQuest = CFrame.new(61122, 18, 1569)
        elseif MyLevel <= 449 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Commando", 2, "FishmanQuest", "Fishman Commando"
            PUK = CFrame.new(61914, 82, 1461)
            CFrameQuest = CFrame.new(61122, 18, 1569)
        elseif MyLevel <= 474 then
            Mon, LevelQuest, NameQuest, NameMon = "God's Guard", 1, "SkyExp1Quest", "God's Guard"
            PUK = CFrame.new(-4721, 843, -1949)
            CFrameQuest = CFrame.new(-4721, 843, -1949)
        elseif MyLevel <= 524 then
            Mon, LevelQuest, NameQuest, NameMon = "Shanda", 2, "SkyExp1Quest", "Shanda"
            PUK = CFrame.new(-7658, 5605, -529)
            CFrameQuest = CFrame.new(-7859, 5544, -381)
        elseif MyLevel <= 549 then
            Mon, LevelQuest, NameQuest, NameMon = "Royal Squad", 1, "SkyExp2Quest", "Royal Squad"
            PUK = CFrame.new(-7669, 5638, -1448)
            CFrameQuest = CFrame.new(-7906, 5634, -1411)
        elseif MyLevel <= 624 then
            Mon, LevelQuest, NameQuest, NameMon = "Royal Soldier", 2, "SkyExp2Quest", "Royal Soldier"
            PUK = CFrame.new(-7839, 5681, -1717)
            CFrameQuest = CFrame.new(-7906, 5634, -1411)
        elseif MyLevel <= 649 then
            Mon, LevelQuest, NameQuest, NameMon = "Galley Pirate", 1, "FountainQuest", "Galley Pirate"
            PUK = CFrame.new(5566, 71, 3964)
            CFrameQuest = CFrame.new(5259, 37, 4050)
        else
            Mon, LevelQuest, NameQuest, NameMon = "Galley Captain", 2, "FountainQuest", "Galley Captain"
            PUK = CFrame.new(5344, 104, 4821)
            CFrameQuest = CFrame.new(5259, 37, 4050)
        end
    elseif World2 then
        if MyLevel <= 724 then
            Mon, LevelQuest, NameQuest, NameMon = "Raider", 1, "Area1Quest", "Raider"
            PUK = CFrame.new(-737, 39, 2392)
            CFrameQuest = CFrame.new(-429, 71, 1836)
        elseif MyLevel <= 774 then
            Mon, LevelQuest, NameQuest, NameMon = "Mercenary", 2, "Area1Quest", "Mercenary"
            PUK = CFrame.new(-1016, 133, 1433)
            CFrameQuest = CFrame.new(-429, 71, 1836)
        elseif MyLevel <= 874 then
            Mon, LevelQuest, NameQuest, NameMon = "Swan Pirate", 1, "Area2Quest", "Swan Pirate"
            PUK = CFrame.new(970, 142, 1217)
            CFrameQuest = CFrame.new(638, 71, 918)
        elseif MyLevel <= 899 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Lieutenant", 1, "MarineQuest3", "Marine Lieutenant"
            PUK = CFrame.new(-2929, 163, -3027)
            CFrameQuest = CFrame.new(-2440, 71, -3216)
        elseif MyLevel <= 949 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Captain", 2, "MarineQuest3", "Marine Captain"
            PUK = CFrame.new(-1932, 131, -3291)
            CFrameQuest = CFrame.new(-2440, 71, -3216)
        elseif MyLevel <= 999 then
            Mon, LevelQuest, NameQuest, NameMon = "Zombie", 1, "ZombieQuest", "Zombie"
            PUK = CFrame.new(-5695, 124, -775)
            CFrameQuest = CFrame.new(-5497, 47, -795)
        elseif MyLevel <= 1049 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Trooper", 1, "SnowMountainQuest", "Snow Trooper"
            PUK = CFrame.new(535, 401, -5329)
            CFrameQuest = CFrame.new(609, 400, -5372)
        elseif MyLevel <= 1099 then
            Mon, LevelQuest, NameQuest, NameMon = "Winter Warrior", 2, "SnowMountainQuest", "Winter Warrior"
            PUK = CFrame.new(1223, 454, -5170)
            CFrameQuest = CFrame.new(609, 400, -5372)
        elseif MyLevel <= 1124 then
            Mon, LevelQuest, NameQuest, NameMon = "Lab Subordinate", 1, "IceSideQuest", "Lab Subordinate"
            PUK = CFrame.new(-6060, 15, -4904)
            CFrameQuest = CFrame.new(-6064, 15, -4902)
        elseif MyLevel <= 1174 then
            Mon, LevelQuest, NameQuest, NameMon = "Horned Warrior", 2, "IceSideQuest", "Horned Warrior"
            PUK = CFrame.new(-6400, 24, -5818)
            CFrameQuest = CFrame.new(-6064, 15, -4902)
        elseif MyLevel <= 1199 then
            Mon, LevelQuest, NameQuest, NameMon = "Magma Ninja", 1, "FireSideQuest", "Magma Ninja"
            PUK = CFrame.new(-5496, 58, -5929)
            CFrameQuest = CFrame.new(-5428, 15, -5299)
        elseif MyLevel <= 1249 then
            Mon, LevelQuest, NameQuest, NameMon = "Lava Pirate", 2, "FireSideQuest", "Lava Pirate"
            PUK = CFrame.new(-5169, 34, -4669)
            CFrameQuest = CFrame.new(-5428, 15, -5299)
        elseif MyLevel <= 1274 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Deckhand", 1, "ShipQuest1", "Ship Deckhand"
            PUK = CFrame.new(1181, 130, 33005)
            CFrameQuest = CFrame.new(1037, 125, 32911)
        elseif MyLevel <= 1299 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Engineer", 2, "ShipQuest1", "Ship Engineer"
            PUK = CFrame.new(919, 43, 32781)
            CFrameQuest = CFrame.new(1037, 125, 32911)
        elseif MyLevel <= 1324 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Steward", 1, "ShipQuest2", "Ship Steward"
            PUK = CFrame.new(917, 129, 33441)
            CFrameQuest = CFrame.new(968, 125, 33244)
        elseif MyLevel <= 1349 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Officer", 2, "ShipQuest2", "Ship Officer"
            PUK = CFrame.new(1201, 181, 33308)
            CFrameQuest = CFrame.new(968, 125, 33244)
        elseif MyLevel <= 1374 then
            Mon, LevelQuest, NameQuest, NameMon = "Arctic Warrior", 1, "FrostQuest", "Arctic Warrior"
            PUK = CFrame.new(5667, 26, -6486)
            CFrameQuest = CFrame.new(5667, 26, -6486)
        elseif MyLevel <= 1424 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Lurker", 2, "FrostQuest", "Snow Lurker"
            PUK = CFrame.new(5518, 60, -6828)
            CFrameQuest = CFrame.new(5667, 26, -6486)
        elseif MyLevel <= 1449 then
            Mon, LevelQuest, NameQuest, NameMon = "Sea Soldier", 1, "ForgottenQuest", "Sea Soldier"
            PUK = CFrame.new(-3366, 47, -9704)
            CFrameQuest = CFrame.new(-3054, 235, -10142)
        else
            Mon, LevelQuest, NameQuest, NameMon = "Water Fighter", 2, "ForgottenQuest", "Water Fighter"
            PUK = CFrame.new(-3436, 290, -10503)
            CFrameQuest = CFrame.new(-3054, 235, -10142)
        end
    elseif World3 then
        if MyLevel <= 1524 then
            Mon, LevelQuest, NameQuest, NameMon = "Pirate Millionaire", 1, "PiratePortQuest", "Pirate Millionaire"
            PUK = CFrame.new(-290, 34, 5417)
            CFrameQuest = CFrame.new(-290, 42, 5581)
        elseif MyLevel <= 1574 then
            Mon, LevelQuest, NameQuest, NameMon = "Pistol Billionaire", 2, "PiratePortQuest", "Pistol Billionaire"
            PUK = CFrame.new(-387, 74, 5851)
            CFrameQuest = CFrame.new(-290, 42, 5581)
        elseif MyLevel <= 1599 then
            Mon, LevelQuest, NameQuest, NameMon = "Dragon Crew Warrior", 1, "AmazonQuest", "Dragon Crew Warrior"
            PUK = CFrame.new(6241, 51, -1243)
            CFrameQuest = CFrame.new(5832, 51, -1101)
        elseif MyLevel <= 1624 then
            Mon, LevelQuest, NameQuest, NameMon = "Dragon Crew Archer", 2, "AmazonQuest", "Dragon Crew Archer"
            PUK = CFrame.new(6788, 462, 164)
            CFrameQuest = CFrame.new(5833, 51, -1103)
        elseif MyLevel <= 1649 then
            Mon, LevelQuest, NameQuest, NameMon = "Female Islander", 1, "AmazonQuest2", "Female Islander"
            PUK = CFrame.new(5763, 848, 1082)
            CFrameQuest = CFrame.new(5446, 601, 749)
        elseif MyLevel <= 1699 then
            Mon, LevelQuest, NameQuest, NameMon = "Giant Islander", 2, "AmazonQuest2", "Giant Islander"
            PUK = CFrame.new(4784, 708, 466)
            CFrameQuest = CFrame.new(5446, 601, 749)
        elseif MyLevel <= 1724 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Commodore", 1, "MarineTreeIsland", "Marine Commodore"
            PUK = CFrame.new(2490, 190, -7160)
            CFrameQuest = CFrame.new(2180, 27, -6741)
        elseif MyLevel <= 1774 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Rear Admiral", 2, "MarineTreeIsland", "Marine Rear Admiral"
            PUK = CFrame.new(3951, 229, -6912)
            CFrameQuest = CFrame.new(2179, 28, -6740)
        elseif MyLevel <= 1799 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Raider", 1, "DeepForestIsland3", "Fishman Raider"
            PUK = CFrame.new(-10322, 390, -8580)
            CFrameQuest = CFrame.new(-10581, 330, -8761)
        elseif MyLevel <= 1824 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Captain", 2, "DeepForestIsland3", "Fishman Captain"
            PUK = CFrame.new(-11194, 442, -8608)
            CFrameQuest = CFrame.new(-10581, 330, -8761)
        elseif MyLevel <= 1849 then
            Mon, LevelQuest, NameQuest, NameMon = "Forest Pirate", 1, "DeepForestIsland", "Forest Pirate"
            PUK = CFrame.new(-13225, 428, -7753)
            CFrameQuest = CFrame.new(-13234, 331, -7625)
        elseif MyLevel <= 1899 then
            Mon, LevelQuest, NameQuest, NameMon = "Mythological Pirate", 2, "DeepForestIsland", "Mythological Pirate"
            PUK = CFrame.new(-13869, 564, -7084)
            CFrameQuest = CFrame.new(-13234, 331, -7625)
        elseif MyLevel <= 1924 then
            Mon, LevelQuest, NameQuest, NameMon = "Jungle Pirate", 1, "DeepForestIsland2", "Jungle Pirate"
            PUK = CFrame.new(-11982, 376, -10451)
            CFrameQuest = CFrame.new(-12680, 389, -9902)
        elseif MyLevel <= 1974 then
            Mon, LevelQuest, NameQuest, NameMon = "Musketeer Pirate", 2, "DeepForestIsland2", "Musketeer Pirate"
            PUK = CFrame.new(-13282, 496, -9565)
            CFrameQuest = CFrame.new(-12680, 389, -9902)
        elseif MyLevel <= 1999 then
            Mon, LevelQuest, NameQuest, NameMon = "Reborn Skeleton", 1, "HauntedQuest1", "Reborn Skeleton"
            PUK = CFrame.new(-8817, 191, 6298)
            CFrameQuest = CFrame.new(-9479, 141, 5566)
        elseif MyLevel <= 2024 then
            Mon, LevelQuest, NameQuest, NameMon = "Living Zombie", 2, "HauntedQuest1", "Living Zombie"
            PUK = CFrame.new(-10125, 183, 6242)
            CFrameQuest = CFrame.new(-9479, 141, 5566)
        elseif MyLevel <= 2049 then
            Mon, LevelQuest, NameQuest, NameMon = "Demonic Soul", 1, "HauntedQuest2", "Demonic Soul"
            PUK = CFrame.new(-9712, 204, 6193)
            CFrameQuest = CFrame.new(-9516, 172, 6078)
        elseif MyLevel <= 2074 then
            Mon, LevelQuest, NameQuest, NameMon = "Posessed Mummy", 2, "HauntedQuest2", "Posessed Mummy"
            PUK = CFrame.new(-9545, 69, 6339)
            CFrameQuest = CFrame.new(-9516, 172, 6078)
        elseif MyLevel <= 2099 then
            Mon, LevelQuest, NameQuest, NameMon = "Peanut Scout", 1, "NutsIslandQuest", "Peanut Scout"
            PUK = CFrame.new(-2265, 89, -10261)
            CFrameQuest = CFrame.new(-2104, 38, -10194)
        elseif MyLevel <= 2124 then
            Mon, LevelQuest, NameQuest, NameMon = "Peanut President", 2, "NutsIslandQuest", "Peanut President"
            PUK = CFrame.new(-2062, 86, -10481)
            CFrameQuest = CFrame.new(-2104, 38, -10194)
        elseif MyLevel <= 2149 then
            Mon, LevelQuest, NameQuest, NameMon = "Ice Cream Chef", 1, "IceCreamIslandQuest", "Ice Cream Chef"
            PUK = CFrame.new(-875, 107, -11253)
            CFrameQuest = CFrame.new(-820, 65, -10965)
        elseif MyLevel <= 2199 then
            Mon, LevelQuest, NameQuest, NameMon = "Ice Cream Commander", 2, "IceCreamIslandQuest", "Ice Cream Commander"
            PUK = CFrame.new(-643, 140, -11334)
            CFrameQuest = CFrame.new(-820, 65, -10965)
        elseif MyLevel <= 2224 then
            Mon, LevelQuest, NameQuest, NameMon = "Cookie Crafter", 1, "CakeQuest1", "Cookie Crafter"
            PUK = CFrame.new(-2437, 133, -12122)
            CFrameQuest = CFrame.new(-2021, 37, -12028)
        elseif MyLevel <= 2249 then
            Mon, LevelQuest, NameQuest, NameMon = "Cake Guard", 2, "CakeQuest1", "Cake Guard"
            PUK = CFrame.new(-1595, 44, -12252)
            CFrameQuest = CFrame.new(-2021, 37, -12028)
        elseif MyLevel <= 2274 then
            Mon, LevelQuest, NameQuest, NameMon = "Baking Staff", 1, "CakeQuest2", "Baking Staff"
            PUK = CFrame.new(-1817, 93, -12885)
            CFrameQuest = CFrame.new(-1927, 37, -12842)
        elseif MyLevel <= 2299 then
            Mon, LevelQuest, NameQuest, NameMon = "Head Baker", 2, "CakeQuest2", "Head Baker"
            PUK = CFrame.new(-2263, 156, -12776)
            CFrameQuest = CFrame.new(-1927, 37, -12842)
        elseif MyLevel <= 2324 then
            Mon, LevelQuest, NameQuest, NameMon = "Cocoa Warrior", 1, "ChocQuest1", "Cocoa Warrior"
            PUK = CFrame.new(-103, 141, -12260)
            CFrameQuest = CFrame.new(231, 25, -12199)
        elseif MyLevel <= 2349 then
            Mon, LevelQuest, NameQuest, NameMon = "Chocolate Bar Battler", 2, "ChocQuest1", "Chocolate Bar Battler"
            PUK = CFrame.new(617, 80, -12580)
            CFrameQuest = CFrame.new(231, 25, -12199)
        elseif MyLevel <= 2374 then
            Mon, LevelQuest, NameQuest, NameMon = "Sweet Thief", 1, "ChocQuest2", "Sweet Thief"
            PUK = CFrame.new(72, 77, -12640)
            CFrameQuest = CFrame.new(149, 24, -12775)
        elseif MyLevel <= 2399 then
            Mon, LevelQuest, NameQuest, NameMon = "Candy Rebel", 2, "ChocQuest2", "Candy Rebel"
            PUK = CFrame.new(420, 109, -12989)
            CFrameQuest = CFrame.new(149, 24, -12775)
        elseif MyLevel <= 2424 then
            Mon, LevelQuest, NameQuest, NameMon = "Candy Pirate", 1, "CandyQuest1", "Candy Pirate"
            PUK = CFrame.new(-1218, 174, -14536)
            CFrameQuest = CFrame.new(-1147, 16, -14445)
        elseif MyLevel <= 2449 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Demon", 2, "CandyQuest1", "Snow Demon"
            PUK = CFrame.new(-989, 142, -14594)
            CFrameQuest = CFrame.new(-1147, 16, -14445)
        elseif MyLevel <= 2474 then
            Mon, LevelQuest, NameQuest, NameMon = "Isle Outlaw", 1, "TikiQuest1", "Isle Outlaw"
            PUK = CFrame.new(-16548, 55, -172)
            CFrameQuest = CFrame.new(-16548, 55, -172)
        elseif MyLevel <= 2524 then
            Mon, LevelQuest, NameQuest, NameMon = "Island Boy", 2, "TikiQuest1", "Island Boy"
            PUK = CFrame.new(-16548, 55, -172)
            CFrameQuest = CFrame.new(-16548, 55, -172)
        elseif MyLevel <= 2549 then
            Mon, LevelQuest, NameQuest, NameMon = "Isle Champion", 2, "TikiQuest2", "Isle Champion"
            PUK = CFrame.new(-16541, 54, 1051)
            CFrameQuest = CFrame.new(-16541, 54, 1051)
        elseif MyLevel <= 2574 then
            Mon, LevelQuest, NameQuest, NameMon = "Serpent Hunter", 1, "TikiQuest3", "Serpent Hunter"
            PUK = CFrame.new(-16665, 104, 1579)
            CFrameQuest = CFrame.new(-16665, 104, 1579)
        else
            Mon, LevelQuest, NameQuest, NameMon = "Skull Slayer", 2, "TikiQuest3", "Skull Slayer"
            PUK = CFrame.new(-16665, 104, 1579)
            CFrameQuest = CFrame.new(-16665, 104, 1579)
        end
    end
end


-- ================================================================
-- [PART 7] DATA LISTS & HELPER ACTIONS
-- ================================================================
-- แต่ละวัสดุมีจุดเกิด (Sea) ตามโลกที่เลือก
-- Namemon = ชื่อมอนที่ดรอป, Sea = โลกที่ฟาร์ม (1/2/3)
-- CFrameMon = จุดเกิดมอน (ใช้ตอนไม่มีมอนอยู่)
local Materials = {
    ["Leather"] = {
        Sea = 1, Namemon = {"Pirate", "Brute"},
        CFrameMon = CFrame.new(-1257, 54, 4091),
        [2] = { Namemon = {"Mercenary"}, CFrameMon = CFrame.new(-1026, 73, 1375) },
    },
    ["Scrap Metal"] = {
        Sea = 1, Namemon = {"Pirate", "Brute"},
        CFrameMon = CFrame.new(-1257, 54, 4091),
        [2] = { Namemon = {"Mercenary"}, CFrameMon = CFrame.new(-1026, 73, 1375) },
        [3] = { Namemon = {"Pirate Millionaire"}, CFrameMon = CFrame.new(-364, 116, 5692) },
    },
    ["Angel Wings"] = {
        Sea = 1, Namemon = {"Royal Soldier", "Royal Squad"},
        CFrameMon = CFrame.new(-7742, 5634, -1564),
    },
    ["Fish Tail"] = {
        Sea = 1, Namemon = {"Fishman Warrior", "Fishman Commando"},
        CFrameMon = CFrame.new(60931, 19, 1574),
        [3] = { Namemon = {"Fishman Raider", "Fishman Captain"}, CFrameMon = CFrame.new(-10679, 398, -8975) },
    },
    ["Magma Ore"] = {
        Sea = 1, Namemon = {"Military Soldier", "Military Spy"},
        CFrameMon = CFrame.new(-5408, 11, 8456),
        [2] = { Namemon = {"Lava Pirate", "Magma Ninja"}, CFrameMon = CFrame.new(-5241, 50, -4713) },
    },
    ["Bones"] = {
        Sea = 3, Namemon = {"Posessed Mummy", "Demonic Soul", "Living Zombie", "Reborn Skeleton"},
        CFrameMon = CFrame.new(-9479, 141, 5566),
    },
    ["Dragon Scale"] = {
        Sea = 3, Namemon = {"Dragon Crew Warrior", "Dragon Crew Archer"},
        CFrameMon = CFrame.new(6689, 378, 331),
    },
    ["Mini Tusk"] = {
        Sea = 3, Namemon = {"Mythological Pirate"},
        CFrameMon = CFrame.new(-13510, 584, -6986),
    },
    ["Demonic Wisp"] = {
        Sea = 3, Namemon = {"Demonic Soul"},
        CFrameMon = CFrame.new(-9495, 453, 5977),
    },
    ["Vampire Fang"] = {
        Sea = 2, Namemon = {"Vampire"},
        CFrameMon = CFrame.new(-6030, 6, -1281),
    },
    ["Yeti Fur"] = {
        Sea = 1, Namemon = {"Yeti"},
        CFrameMon = CFrame.new(1255, 120, -1200),
    },
    ["Ectoplasm"] = {
        Sea = 2, Namemon = {"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"},
        CFrameMon = CFrame.new(920, 125, 32800),
    },
    ["Mystic Droplet"] = {
        Sea = 2, Namemon = {"Sea Soldier", "Water Fighter"},
        CFrameMon = CFrame.new(-3350, 282, -10527),
    },
    ["Radioactive Material"] = {
        Sea = 2, Namemon = {"Factory Staff"},
        CFrameMon = CFrame.new(-73, 149, -112),
    },
    ["Gunpowder"] = {
        Sea = 3, Namemon = {"Pistol Billionaire"},
        CFrameMon = CFrame.new(-394, 135, 5981),
    },
    ["Conjured Cocoa"] = {
        Sea = 3, Namemon = {"Cocoa Warrior", "Chocolate Bar Battler"},
        CFrameMon = CFrame.new(400, 81, -12257),
    },
}

-- หาข้อมูลวัสดุตามโลกปัจจุบัน (ถ้าไม่มี البياناتของโลกนี้ ใช้Sea หลัก)
local function GetMaterialInfo(mat, world)
    if not mat then return nil end
    local info = mat[world]
    if info then return info end
    return { Namemon = mat.Namemon, CFrameMon = mat.CFrameMon, Sea = mat.Sea }
end

local MatList = {}
for k, _ in pairs(Materials) do table.insert(MatList, k) end

local BossList = {
    "The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral", "Warden",
    "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg",
    "Ice Admiral", "Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral",
    "Awakened Ice Admiral", "Tide Keeper", "Order", "Darkbeard", "rip_indra", "Stone",
    "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Soul Reaper"
}

local SwordList = {
    "Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana", "Pipe", "Dual Headed Blade",
    "Shark Saw", "Twin Hooks", "Bisento", "Soul Cane", "Saber", "Warden Sword", "Trident",
    "Gravity Cane", "Longsword", "Jitte", "Shisui", "Wando", "Saddi", "True Triple Katana",
    "Rengoku", "Dragon Trident", "Midnight Blade", "Yama", "Tushita", "Cursed Dual Katana",
    "Canvander", "Buddy Sword", "Spikey Trident", "Hallow Scythe", "Dark Dagger", "Shark Anchor"
}

local function SpinFruit()
    ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy")
end

local function SetWalkSpeed(v)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v
    end
end

local function SetJumpPower(v)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = v
    end
end

-- ================================================================
-- [PART 8] BACKGROUND RUNTIME LOOPS
-- ================================================================

-- 1. Auto Equip Weapon Detective
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            for _, v in pairs(LocalPlayer.Backpack:GetChildren()) do
                if v:IsA("Tool") and (v.ToolTip == _G.SST.Select_Item_Type or (_G.SST.Select_Item_Type == "Blox Fruit" and v.ToolTip == "Fruit")) then
                    _G.ItemName = v.Name
                end
            end
        end)
    end
end)

-- 2. Fast Attack Loop
-- ใช้ Heartbeat และ accum เวลาเอง จึงไม่โดน task.wait clamp
local attackAccum = 0
RunService.Heartbeat:Connect(function(dt)
    if not _G.SST or (not _G.SST.Auto_Attack and not _G.SST.Add_Attack_Manual) then
        attackAccum = 0
        return
    end

    local delay = 0.05
    local mode = _G.SST.Select_Mode_Attack
    if mode == "Fast" then
        delay = 0.01
    elseif mode == "Normal" then
        delay = 0.1
    elseif mode == "Slow" then
        delay = 0.25
    end
    local custom = tonumber(_G.SpeedAttack)
    if custom and custom > 0 then delay = custom end

    attackAccum = attackAccum + dt
    if attackAccum >= delay then
        attackAccum = attackAccum % delay
        Click()
    end
end)

-- 3. Auto Stats Loop
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if _G.SST.Auto_Stats and _G.SST.Select_Stats and #_G.SST.Select_Stats > 0 then
                local pts = LocalPlayer.Data.Points.Value
                if pts > 0 then
                    for _, stat in ipairs(_G.SST.Select_Stats) do
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", stat, _G.SST.Select_Point_Stats or 1)
                    end
                end
            end
        end)
    end
end)

-- 4. Melee Automation Loop
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if _G.SST.Auto_Super_Human then ReplicatedStorage.Remotes.CommF_:InvokeServer("BuySuperhuman") end
            if _G.SST.Auto_Death_Step then ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyDeathStep") end
            if _G.SST.Auto_Shark_Man then ReplicatedStorage.Remotes.CommF_:InvokeServer("BuySharkmanKarate") end
            if _G.SST.Auto_Electric_Claw then ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyElectricClaw") end
            if _G.SST.Auto_Dragon_Talon then ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyDragonTalon") end
            if _G.SST.Auto_God_Human then ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyGodhuman") end
        end)
    end
end)

-- 5. Auto Store Fruit Loop
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if _G.SST.Auto_Store_Fruit then
                for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if string.find(item.Name, "Fruit") then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", item:GetAttribute("OriginalName") or item.Name, item)
                    end
                end
                if LocalPlayer.Character then
                    for _, item in pairs(LocalPlayer.Character:GetChildren()) do
                        if string.find(item.Name, "Fruit") then
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", item:GetAttribute("OriginalName") or item.Name, item)
                        end
                    end
                end
            end
        end)
    end
end)

-- 6. Race Abilities Loop
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if _G.SST.Auto_Activate_Race_Ability then
                ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility")
            end
            if _G.SST.Auto_Activate_RaceV4_Ability and LocalPlayer.Backpack:FindFirstChild("Awakening") then
                LocalPlayer.Backpack.Awakening.RemoteFunction:InvokeServer(true)
            end
        end)
    end
end)

-- 7. Mob Bringer (Bring Mob)
-- ใช้ได้ทุกโหมดฟาร์ม: ส่งรายชื่อมอน (names) และจุดปลายทาง (center) เข้ามา
-- ระยะดึงใช้ค่าจากสไลเดอร์ "Bring Distance" (0-500)
function BringMobs(names, center)
    if not _G.SST.Bring_Mob then return 0 end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return 0 end
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return 0 end
    center = center or hrp.CFrame

    -- ขยาย SimulationRadius ให้มอนโหลดไกลขึ้น (ถ้า executor รองรับ)
    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
        end
    end)
    pcall(function()
        if setsimulationradius then
            setsimulationradius(math.huge, math.huge)
        end
    end)

    local limit = _G.SST.Select_Bring_Distance or 250
    if limit <= 0 then return 0 end
    local count = 0
    for _, v in ipairs(enemies:GetChildren()) do
        local hum = v:FindFirstChildOfClass("Humanoid")
        local mobHrp = v:FindFirstChild("HumanoidRootPart")
        if hum and mobHrp and hum.Health > 0 then
            local match = false
            if names and #names > 0 then
                for _, n in ipairs(names) do
                    if n and (v.Name == n or string.find(v.Name, n, 1, true)) then
                        match = true
                        break
                    end
                end
            end
            if match then
                local dist = (mobHrp.Position - hrp.Position).Magnitude
                if dist <= limit and dist > 3 then
                    pcall(function()
                        mobHrp.CFrame = center
                        mobHrp.Velocity = Vector3.new(0, 0, 0)
                        mobHrp.RotVelocity = Vector3.new(0, 0, 0)
                        mobHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        mobHrp.CanCollide = false
                        if v:FindFirstChild("Head") then v.Head.CanCollide = false end
                        hum.WalkSpeed = 0
                        hum.JumpPower = 0
                        hum.JumpHeight = 0
                    end)
                    count = count + 1
                end
            end
        end
    end
    return count
end

-- สถิติการฟาร์ม (ใช้แสดงบน Dynamic Island)
local FarmStats = { startTime = 0, kills = 0 }

-- 7b. Auto Farm Material Loop (ใช้ข้อมูล Materials + ตีด้วย Fast Attack)
local matPhase = "move"        -- move | fight
local matTarget = nil
local matDeadAt = 0
local matSelected = nil
local matLastKill = 0
local matSeaWarned = false

task.spawn(function()
    while task.wait(0.1) do
        pcall(function()
            if not _G.SST.Auto_Farm_Material then
                matPhase, matTarget, matDeadAt, matSelected = "move", nil, 0, nil
                return
            end
            if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            local mat = Materials[_G.SST.Select_Materials]
            if not mat then
                if matSelected ~= "__none__" then
                    matSelected = "__none__"
                    pcall(function() HubUI:Notify("Auto Farm Material", "กรุณาเลือกวัสดุก่อน (Select Materials)", 3) end)
                end
                return
            end
            matSelected = _G.SST.Select_Materials

            -- เลือกข้อมูลของโลกปัจจุบัน (1/2/3) ถ้าโลกนี้ไม่มีข้อมูลวัสดุนี้ จะใช้ Sea หลัก
            local world = 1
            if World2 then world = 2 elseif World3 then world = 3 end
            local info = GetMaterialInfo(mat, world)
            local names = info and info.Namemon or {}
            local spawnPos = info and info.CFrameMon or mat.CFrameMon
            local function isMatMob(v)
                if not (v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart")) then return false end
                if v.Humanoid.Health <= 0 then return false end
                for _, n in ipairs(names) do
                    if v.Name == n or string.find(v.Name, n, 1, true) then return true end
                end
                return false
            end

            -- โลกไม่ตรงกับ Sea ของวัสดุ แจ้งเตือนครั้งเดียว
            if info and info.Sea and info.Sea ~= world and not matSeaWarned then
                matSeaWarned = true
                pcall(function() HubUI:Notify("Auto Farm Material", "วัสดุนี้ดรอปใน Sea " .. tostring(info.Sea) .. " ไม่ใช่ Sea " .. tostring(world), 4) end)
            end

            local enemies = workspace:FindFirstChild("Enemies")

            if matPhase == "fight" then
                -- เป้าหมายตายแล้ว รอเกิดใหม่ที่จุดเดิมสักครู่ ถ้าไม่เกิดค่อยเดินกลับไปจุดเกิดมอน
                if not matTarget or not matTarget.Parent or not matTarget:FindFirstChild("Humanoid") or matTarget.Humanoid.Health <= 0 then
                    -- นับยอดมอนที่ตาย (นับครั้งเดียวต่อเป้าหมาย)
                    if matTarget and matTarget:FindFirstChild("Humanoid") and matTarget.Humanoid.Health <= 0 and matDeadAt == 0 then
                        FarmStats.kills = FarmStats.kills + 1
                    end
                    matTarget = nil
                    if matDeadAt == 0 then matDeadAt = os.clock() end
                    if os.clock() - matDeadAt > 3 then
                        matPhase = "move"
                        matDeadAt = 0
                    end
                    -- ระหว่างรอ ตีตัวอื่นที่อยู่ใกล้ด้วย
                    if enemies then
                        for _, v in ipairs(enemies:GetChildren()) do
                            if isMatMob(v) then matTarget = v; matDeadAt = 0; break end
                        end
                    end
                    if not matTarget then return end
                end
                local mHrp = matTarget:FindFirstChild("HumanoidRootPart")
                local mHum = matTarget:FindFirstChild("Humanoid")
                if not mHrp or not mHum then matTarget = nil; return end
                local PosEnemy = mHrp.CFrame
                PosMon = PosEnemy
                -- Bring Mob: ดึงมอนวัสดุตัวอื่นที่อยู่ในระยะ Distance for TP มารวมที่เป้าหมาย
                BringMobs(names, PosEnemy)
                local dist = (PosEnemy.Position - hrp.Position).Magnitude
                if dist > 25 then
                    Tween(PosEnemy * CFrame.new(0, 8, 0))
                elseif dist < 8 then
                    Tween(PosEnemy * CFrame.new(0, 10, 12))
                end
                Equip(_G.ItemName)
                AutoHaki()
                -- ตีเป้าหมายโดยตรง
                if (mHrp.Position - hrp.Position).Magnitude <= 150 then
                    local regAtk, regHit = GetAttackRemotes()
                    if regAtk then pcall(function() regAtk:FireServer(1) end) end
                    if regHit then pcall(function() regHit:FireServer(mHrp, { { matTarget, mHrp } }) end) end
                    local held = char and char:FindFirstChildOfClass("Tool")
                    if held then pcall(function() held:Activate() end) end
                    matLastKill = os.clock()
                end
            else
                -- หาเป้าหมายตามชื่อมอนของวัสดุ
                local found = nil
                if enemies then
                    local best = math.huge
                    for _, v in ipairs(enemies:GetChildren()) do
                        if isMatMob(v) then
                            local d = (v.HumanoidRootPart.Position - hrp.Position).Magnitude
                            if d < best then best = d; found = v end
                        end
                    end
                end
                if found then
                    matTarget = found
                    PosMon = found.HumanoidRootPart.CFrame
                    matPhase = "fight"
                    matDeadAt = 0
                else
                    PosMon = nil
                    Tween(spawnPos)
                end
            end
        end)
    end
end)

-- 8. Auto Farm Level Main Loop
task.spawn(function()
    while task.wait(0.05) do
        if _G.SST.Auto_Farm_Level then
            pcall(function()
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local player = LocalPlayer
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local pGui = player:FindFirstChild("PlayerGui")
                local hudRoot = pGui and pGui:FindFirstChild("HUDRoot")
                local questGui = (hudRoot and hudRoot:FindFirstChild("Root") and hudRoot.Root:FindFirstChild("HUD") and hudRoot.Root.HUD:FindFirstChild("CoreSafeArea") and hudRoot.Root.HUD.CoreSafeArea:FindFirstChild("QuestWindow"))
                    or (pGui and pGui:FindFirstChild("Main") and pGui.Main:FindFirstChild("Quest"))
                QuestFunction()

                -- ถ้ายังไม่ได้รับเควส ให้ไปรับเควสก่อน
                if not questGui or not questGui.Visible then
                    PosMon = nil
                    if CFrameQuest then
                        local dist = (CFrameQuest.Position - hrp.Position).Magnitude
                        if dist > 5 then
                            Tween(CFrameQuest)
                        else
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", NameQuest, LevelQuest)
                            task.wait(0.5)
                        end
                    end
                    return
                end

                -- หาเป้าหมายมอนสเตอร์ที่ตรงกับเควส
                local enemies = workspace:FindFirstChild("Enemies")
                local targetMob = nil

                if enemies then
                    for _, v in pairs(enemies:GetChildren()) do
                        if (v.Name == Mon or string.find(v.Name, NameMon)) and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") and v.Humanoid.Health > 0 then
                            targetMob = v
                            break
                        end
                    end
                end

                if targetMob then
                    PosMon = targetMob.HumanoidRootPart.CFrame
                    -- ตีมอนในเควสโดยตรง (Auto Farm Level ไม่ได้เรียก Click เอง)
                    if _G.SST.Auto_Attack or _G.SST.Add_Attack_Manual then
                        local mHrp = targetMob:FindFirstChild("HumanoidRootPart")
                        local mHum = targetMob:FindFirstChild("Humanoid")
                        local hitPart = targetMob:FindFirstChild("Head") or mHrp
                        if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - hrp.Position).Magnitude <= 150 then
                            Equip(_G.ItemName)
                            AutoHaki()
                            local regAtk, regHit = GetAttackRemotes()
                            if regAtk then pcall(function() regAtk:FireServer(1) end) end
                            if regHit then pcall(function() regHit:FireServer(mHrp, { { targetMob, mHrp } }) end) end
                            local held = char and char:FindFirstChildOfClass("Tool")
                            if held then pcall(function() held:Activate() end) end
                        end
                    end
                    repeat
                        task.wait()
                        Equip(_G.ItemName)
                        AutoHaki()
                        if targetMob:FindFirstChild("HumanoidRootPart") and targetMob:FindFirstChild("Humanoid") then
                            local farmPos = targetMob.HumanoidRootPart.CFrame * CFrame.new(_G.SST.Pos_X or 0, _G.SST.Pos_Y or 25, _G.SST.Pos_Z or 0)
                            Tween(farmPos)
                            targetMob.Humanoid.WalkSpeed = 0
                            targetMob.HumanoidRootPart.CanCollide = false
                            if targetMob:FindFirstChild("Head") then targetMob.Head.CanCollide = false end
                            -- Bring Mob: ดึงมอนเควสตัวอื่นในระยะ Distance for TP มารวมที่เป้าหมาย
                            if _G.SST.Bring_Mob then
                                BringMobs({ NameMon, Mon }, targetMob.HumanoidRootPart.CFrame)
                            end
                        end
                    until not _G.SST.Auto_Farm_Level or not targetMob.Parent or not targetMob:FindFirstChild("Humanoid") or targetMob.Humanoid.Health <= 0 or not questGui.Visible
                    -- นับยอดมอนที่ตาย
                    if targetMob and targetMob:FindFirstChild("Humanoid") and targetMob.Humanoid.Health <= 0 then
                        FarmStats.kills = FarmStats.kills + 1
                    end
                else
                    -- ถ้ามอนยังไม่เกิด ให้บินไปรอที่จุด Spawn
                    if PUK then
                        Tween(PUK)
                    end
                end
            end)
        end
    end
end)

-- 9. Anti-AFK (ป้องกันโดนเตะเมื่อเปิดฟาร์มยาว)
pcall(function()
    local vu = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

-- 10. Auto Random Fruit Loop (Beta)
task.spawn(function()
    while task.wait(30) do
        if _G.SST.Auto_Random_Fruit then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy")
            end)
        end
    end
end)

-- 11. Auto Chest Loop (Beta - ใช้ Tween เก็บต่อเนื่องจนกว่าจะปิด)
task.spawn(function()
    while task.wait(0.15) do
        if _G.SST.Auto_Chest then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local nearest, minDist = nil, math.huge
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if (obj.Name == "Chest1" or obj.Name == "Chest2" or obj.Name == "Chest3") and obj:IsA("BasePart") then
                        local d = (obj.Position - hrp.Position).Magnitude
                        if d < minDist then
                            minDist = d
                            nearest = obj
                        end
                    end
                end

                if nearest and nearest.Parent then
                    repeat
                        task.wait(0.05)
                        char = LocalPlayer.Character
                        hrp = char and char:FindFirstChild("HumanoidRootPart")
                        if not hrp or not nearest or not nearest.Parent then break end
                        Tween(nearest.CFrame)
                    until not _G.SST.Auto_Chest or not nearest.Parent or (hrp.Position - nearest.Position).Magnitude <= 6
                    StopTween()
                    task.wait(0.1)
                end
            end)
        end
    end
end)

-- Helper: รีเซ็ตการตั้งค่ากลับเป็นค่าเริ่มต้น
local function ResetSettings()
    for k, v in pairs(defaultSettings) do
        _G.SST[k] = v
    end
    SS()
end

-- ฟังก์ชันเดี่ยวๆ ที่ปุ่มใน BF.Lua เรียกใช้ (สร้างเมนูแล้ว Snap ตามที่เลือก แทนการรอ loop)
local function SnapTo(CFrame)
    StopTween()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not hrp then return end
    if hum then hum.Sit = false end
    hrp.CFrame = CFrame
    hrp.Velocity = Vector3.new(0, 0, 0)
end

local function SnapMaterial()
    local mat = Materials[_G.SST.Select_Materials]
    if not mat then return end
    local world = 1
    if World2 then world = 2 elseif World3 then world = 3 end
    local info = GetMaterialInfo(mat, world)
    SnapTo((info and info.CFrameMon) or mat.CFrameMon)
end

local function SnapBoss()
    local found = nil
    local ok = pcall(function()
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, v in ipairs(enemies:GetChildren()) do
                if v.Name == _G.SST.Select_Boss and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                    found = v; break
                end
            end
        end
    end)
    if found then
        SnapTo(found.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0))
    end
end

local function SnapBossSpawn()
    local spawns = {
        ["The Gorilla King"] = CFrame.new(-1135, 12, -515),
        ["Bobby"] = CFrame.new(-1135, 12, -515),
        ["The Saw"] = CFrame.new(-1120, 40, -1580),
        ["Yeti"] = CFrame.new(1255, 120, -1200),
        ["Mob Leader"] = CFrame.new(-1100, 105, -1200),
        ["Vice Admiral"] = CFrame.new(-5050, 20, 4300),
        ["Warden"] = CFrame.new(5290, 5, 500),
        ["Chief Warden"] = CFrame.new(5700, 70, 900),
        ["Swan"] = CFrame.new(400, 100, 1300),
        ["Magma Admiral"] = CFrame.new(-5313, 50, 8515),
        ["Fishman Lord"] = CFrame.new(61122, 30, 1569),
        ["Wysper"] = CFrame.new(-7658, 5605, -529),
        ["Thunder God"] = CFrame.new(-7839, 5681, -1717),
        ["Cyborg"] = CFrame.new(-5461, 50, 8457),
        ["Ice Admiral"] = CFrame.new(520, 20, 2600),
        ["Diamond"] = CFrame.new(1450, 50, 1500),
        ["Jeremy"] = CFrame.new(1200, 17, 3100),
        ["Fajita"] = CFrame.new(2200, 50, 3200),
        ["Don Swan"] = CFrame.new(200, 120, 1100),
        ["Smoke Admiral"] = CFrame.new(-430, 80, 1836),
        ["Awakened Ice Admiral"] = CFrame.new(520, 20, 2600),
        ["Tide Keeper"] = CFrame.new(-13869, 564, -7084),
        ["Order"] = CFrame.new(3180, 10, 6800),
        ["Darkbeard"] = CFrame.new(-5229, 20, -5297),
        ["rip_indra"] = CFrame.new(-1300, 20, 4500),
        ["Stone"] = CFrame.new(-9500, 170, 5800),
        ["Island Empress"] = CFrame.new(-16548, 55, -172),
        ["Kilo Admiral"] = CFrame.new(5600, 100, 3900),
        ["Captain Elephant"] = CFrame.new(6241, 51, -1243),
        ["Beautiful Pirate"] = CFrame.new(-13869, 564, -7084),
        ["Cake Queen"] = CFrame.new(-2000, 30, -800),
        ["Soul Reaper"] = CFrame.new(-9515, 164, 5786),
    }
    local p = spawns[_G.SST.Select_Boss]
    if p then SnapTo(p) end
end

local function SnapSword()
    local swordSpawns = {
        Katana = CFrame.new(-1400, 40, 2300),
        Cutlass = CFrame.new(379, 8, 1510),
        ["Dual Katana"] = CFrame.new(-1250, 40, 2300),
        ["Iron Mace"] = CFrame.new(1820, 10, 1700),
        ["Triple Katana"] = CFrame.new(1220, 5, 2000),
        Pipe = CFrame.new(-1430, 40, 2300),
        ["Dual Headed Blade"] = CFrame.new(-1700, 60, 2300),
        ["Shark Saw"] = CFrame.new(-2500, 20, 4700),
        ["Twin Hooks"] = CFrame.new(3800, 12, 3200),
        Bisento = CFrame.new(2000, 50, 3200),
        ["Soul Cane"] = CFrame.new(6000, 100, 3000),
        Saber = CFrame.new(5600, 50, -1200),
        ["Warden Sword"] = CFrame.new(5300, 20, 500),
        Trident = CFrame.new(61500, 50, 1500),
        ["Gravity Cane"] = CFrame.new(1100, 40, 1200),
        Longsword = CFrame.new(-13300, 70, -7000),
        Jitte = CFrame.new(-14000, 70, -7000),
        Shisui = CFrame.new(-1100, 50, 1100),
        Wando = CFrame.new(5200, 60, 1200),
        Saddi = CFrame.new(1900, 40, 1900),
        ["True Triple Katana"] = CFrame.new(-16500, 60, -200),
        Rengoku = CFrame.new(1440, 20, 2900),
        ["Dragon Trident"] = CFrame.new(5450, 60, 3000),
        ["Midnight Blade"] = CFrame.new(-1400, 60, 2300),
        Yama = CFrame.new(1700, 80, 2300),
        Tushita = CFrame.new(1500, 70, 2300),
        ["Cursed Dual Katana"] = CFrame.new(-1550, 70, 2300),
        Canvander = CFrame.new(5600, 50, 3900),
        ["Buddy Sword"] = CFrame.new(6000, 60, 3000),
        ["Spikey Trident"] = CFrame.new(1100, 40, 1200),
        ["Hallow Scythe"] = CFrame.new(-9800, 170, 5800),
        ["Dark Dagger"] = CFrame.new(6241, 51, -1243),
        ["Shark Anchor"] = CFrame.new(61200, 40, 1500),
    }
    local p = swordSpawns[_G.SST.Select_Sword]
    if p then SnapTo(p) end
end

local function SnapChest()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local nearest, minDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj.Name == "Chest1" or obj.Name == "Chest2" or obj.Name == "Chest3") and obj:IsA("BasePart") then
            local d = (obj.Position - hrp.Position).Magnitude
            if d < minDist then minDist = d; nearest = obj end
        end
    end
    if nearest then SnapTo(nearest.CFrame) end
end

local function SnapFruit()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local nearest, minDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") and (string.find(obj.Name, "Fruit") or obj:GetAttribute("IsFruit")) then
            local d = (obj.Position - hrp.Position).Magnitude
            if d < minDist then minDist = d; nearest = obj end
        end
    end
    if nearest then SnapTo(nearest.CFrame) end
end

-- ================================================================
-- ISLAND TELEPORT (ข้อมูลเกาะจาก Redz Hub V2 — แยกตาม Sea)
-- ================================================================
local Islands = {
    [1] = {
        { "Starter Island (Pirate)", 889, 17, 1434 },
        { "Starter Island (Marine)", -2728, 25, 2056 },
        { "Middle Town", -688, 15, 1585 },
        { "Jungle", -1614, 37, 146 },
        { "Pirate Village", -1173, 45, 3837 },
        { "Desert", 897, 6, 4389 },
        { "Frozen Village", 1298, 87, -1344 },
        { "Marine Fortress", -4810, 21, 4359 },
        { "Skylands", -4814, 718, -2551 },
        { "Upper Skylands", -4652, 873, -1754 },
        { "Second Skyland (Top)", -7895, 5547, -380 },
        { "Prison", 4870, 6, 736 },
        { "Colosseum", -1535, 7, -3014 },
        { "Magma Village", -5290, 9, 8349 },
        { "Underwater City", 61164, 5, 1820 },
        { "Fountain City", 5258, 39, 4052 },
    },
    [2] = {
        { "Kingdom of Rose (Spawn)", -11, 29, 2771 },
        { "Kingdom of Rose (Town)", -427, 73, 1835 },
        { "Cafe", -382, 73, 290 },
        { "Green Zone", -2258, 73, -2696 },
        { "Graveyard", -5552, 194, -776 },
        { "Snow Mountain", 752, 408, -5277 },
        { "Hot and Cold", -5897, 18, -5096 },
        { "Cursed Ship", 919, 125, 32869 },
        { "Ice Castle", 5505, 40, -6178 },
        { "Forgotten Island", -3050, 240, -10178 },
        { "Dark Arena", 3494, 13, -3259 },
        { "Flamingo Mansion", -317, 331, 597 },
        { "Flamingo Room", 2285, 15, 905 },
        { "Usopp Island", 4816, 8, 2863 },
    },
    [3] = {
        { "Port Town", -334, 7, 5300 },
        { "Hydra Island", 5756, 610, -282 },
        { "Great Tree", 2681, 1682, -7190 },
        { "Great Tree (Base)", 2180, 29, -6738 },
        { "Castle on the Sea", -5073, 315, -3153 },
        { "Floating Turtle (Mansion)", -12471, 374, -7551 },
        { "Floating Turtle (Forest)", -12528, 332, -8658 },
        { "Haunted Castle", -9517, 142, 5528 },
        { "Peanut Island", -2062, 50, -10232 },
        { "Ice Cream Island", -902, 79, -10988 },
        { "Cake Island", -1897, 14, -11576 },
        { "Candy Cane Island", -1038, 10, -14076 },
        { "Chocolate Island", 150, 25, -12777 },
        { "Tiki Outpost", -16224, 9, 439 },
        { "Musketeer Pirate", 5241, 23, 129 },
    },
}

local function GetWorldNum()
    if World2 then return 2 elseif World3 then return 3 end
    return 1
end

-- รายชื่อเกาะสำหรับ Dropdown: IslandList[1..3] = { ชื่อเกาะ, ... }
local IslandList = { [1] = {}, [2] = {}, [3] = {} }
for sea, list in pairs(Islands) do
    for _, info in ipairs(list) do
        table.insert(IslandList[sea], info[1])
    end
end

local function FindIsland(name, sea)
    sea = sea or GetWorldNum()
    local list = Islands[sea]
    if not list or not name or name == "" then return nil end
    for _, info in ipairs(list) do
        if info[1] == name then
            return CFrame.new(info[2], info[3] + 5, info[4])
        end
    end
    return nil
end

-- Teleport ไปเกาะที่เลือก (ใช้ Select_Island + Sea ปัจจุบัน)
local function TeleportIsland(name, sea)
    name = name or _G.SST.Select_Island
    sea = sea or GetWorldNum()
    local pos = FindIsland(name, sea)
    if not pos then return false end
    SnapTo(pos)
    return true
end

-- บันทึกจุดที่ยืนอยู่ (Waypoint)
local function SaveWaypoint()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local p = hrp.Position
    _G.SST.WayPoint = { p.X, p.Y, p.Z }
    SS()
    return true
end

local function GoWaypoint()
    local wp = _G.SST.WayPoint
    if type(wp) == "table" and wp[1] and wp[2] and wp[3] then
        SnapTo(CFrame.new(wp[1], wp[2] + 3, wp[3]))
        return true
    end
    return false
end

-- Snap จุดเกิดมอนของเควสเลเวลปัจจุบัน
local function SnapSpawnPoint()
    QuestFunction()
    if PUK then
        SnapTo(PUK)
        return true
    end
    return false
end

-- Snap จุดรับเควสของเลเวลปัจจุบัน
local function SnapQuestPoint()
    QuestFunction()
    if CFrameQuest then
        SnapTo(CFrameQuest)
        return true
    end
    return false
end

-- กลับเรือ (ถ้าไม่เจอเรือ จะกลับจุดเกิดของ Sea ปัจจุบัน)
local function ReturnToBoat()
    local boatPart = nil
    pcall(function()
        for _, v in ipairs(workspace:GetChildren()) do
            if v:IsA("Model") and type(v.Name) == "string"
                and string.find(string.lower(v.Name), "boat", 1, true) and v.PrimaryPart then
                boatPart = v.PrimaryPart
                break
            end
        end
    end)
    if boatPart then
        SnapTo(boatPart.CFrame + Vector3.new(0, 5, 0))
        return true
    end
    local dock = {
        [1] = "Starter Island (Pirate)",
        [2] = "Kingdom of Rose (Spawn)",
        [3] = "Port Town",
    }
    local sea = GetWorldNum()
    local pos = FindIsland(dock[sea], sea)
    if pos then
        SnapTo(pos)
        return true
    end
    return false
end

-- 12. Auto Chest on Island Loop (เก็บ Chest รอบเกาะที่เลือก)
task.spawn(function()
    while task.wait(0.2) do
        if _G.SST.Auto_Chest_Island then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local center = FindIsland(_G.SST.Select_Island)
                if not center then return end
                -- ถ้าอยู่ไกลจากเกาะ ให้ไปที่เกาะก่อน
                if (hrp.Position - center.Position).Magnitude > 450 then
                    Tween(center)
                    return
                end
                local nearest, minDist = nil, math.huge
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if (obj.Name == "Chest1" or obj.Name == "Chest2" or obj.Name == "Chest3") and obj:IsA("BasePart") then
                        if (obj.Position - center.Position).Magnitude <= 450 then
                            local pd = (obj.Position - hrp.Position).Magnitude
                            if pd < minDist then minDist = pd; nearest = obj end
                        end
                    end
                end
                if nearest then
                    Tween(nearest.CFrame + Vector3.new(0, 3, 0))
                end
            end)
        end
    end
end)

-- 13. Auto Collect Fruit Loop (หา Fruit ที่เกิดในโลกแล้ว Tween ไปเก็บ)
task.spawn(function()
    while task.wait(0.25) do
        if _G.SST.Auto_Collect_Fruit then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local target, minDist = nil, math.huge
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("Tool") and (string.find(obj.Name, "Fruit") or obj:GetAttribute("IsFruit")) then
                        local ok, d = pcall(function()
                            return (obj.Position - hrp.Position).Magnitude
                        end)
                        if ok and d and d < minDist then minDist = d; target = obj end
                    end
                end
                if target then
                    Tween(target.CFrame + Vector3.new(0, 2, 0))
                end
            end)
        end
    end
end)

-- ================================================================
-- [PART 9] FEATURES FROM OLD SCRIPT (ReBornXer Hub / BFTest)
-- ================================================================

-- ยิงคำสั่งไปยัง Remote CommF_ (ร้านค้า / ทีม / โค้ด / เปลี่ยนสถานะฮาคิ)
local function CommF(...)
    local args = table.pack(...)
    local ok, res = pcall(function()
        return ReplicatedStorage.Remotes.CommF_:InvokeServer(table.unpack(args, 1, args.n))
    end)
    return ok and res or nil
end

-- ---- Remove Effect: ลบ FX ใน ReplicatedStorage ชั่วคราว ----
local originalFX = nil
task.spawn(function()
    while task.wait() do
        pcall(function()
            if _G.SST.Remove_Effect then
                local fx = ReplicatedStorage:FindFirstChild("FX")
                if fx then
                    originalFX = fx:Clone()
                    fx:Destroy()
                end
            elseif not ReplicatedStorage:FindFirstChild("FX") and originalFX then
                originalFX.Parent = ReplicatedStorage
                originalFX = nil
            end
        end)
    end
end)

-- ---- Black Screen ----
local function SetBlackScreen(enable)
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("OldBlackScreen")
    if not enable then
        if old then old:Destroy() end
        return
    end
    if old then return end
    local gui = Instance.new("ScreenGui", playerGui)
    gui.Name = "OldBlackScreen"
    gui.DisplayOrder = -727
    local f = Instance.new("Frame", gui)
    f.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    f.Size = UDim2.new(0, 72727, 0, 72727)
    f.Position = UDim2.new(0, 0, -5, 0)
end

local function ApplyBlackScreen(enable)
    pcall(function() RunService:Set3dRenderingEnabled(not enable) end)
    SetBlackScreen(enable)
end

-- ลบเอฟเฟคตี/ดาเมจ ตอนเปิด Black Screen (เหมือนโค้ดเก่า)
task.spawn(function()
    while task.wait(0.2) do
        if _G.SST.Black_Screen then
            pcall(function()
                local origin = workspace:FindFirstChild("_WorldOrigin")
                if origin then
                    for _, v in ipairs(origin:GetChildren()) do
                        if v.Name == "CurvedRing" or v.Name == "SlashHit" or v.Name == "DamageCounter" or v.Name == "SwordSlash" or v.Name == "SlashTail" then
                            v:Destroy()
                        end
                    end
                end
            end)
        end
    end
end)

-- ---- Fly (WASD บิน, Space ขึ้น) ----
local flyPos, flyGyro
task.spawn(function()
    while task.wait() do
        pcall(function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if _G.SST.Fly and hrp and hum then
                if not flyPos or flyPos.Parent ~= hrp then
                    if flyPos then flyPos:Destroy() end
                    if flyGyro then flyGyro:Destroy() end
                    flyPos = Instance.new("BodyPosition", hrp)
                    flyPos.Name = "FlyBodyPos"
                    flyPos.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    flyPos.Position = hrp.Position
                    flyGyro = Instance.new("BodyGyro", hrp)
                    flyGyro.Name = "FlyBodyGyro"
                    flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                    flyGyro.CFrame = hrp.CFrame
                end
                hum.PlatformStand = true
                local cam = workspace.CurrentCamera
                local dir = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
                if dir.Magnitude > 0 then
                    flyPos.Position = flyPos.Position + dir.Unit * 2
                end
                flyGyro.CFrame = cam.CFrame
            elseif flyPos then
                if flyPos then flyPos:Destroy() end
                if flyGyro then flyGyro:Destroy() end
                flyPos, flyGyro = nil, nil
                if hum then hum.PlatformStand = false end
            end
        end)
    end
end)

-- ---- Full Bright Mode ----
local oldLighting = nil
local function ApplyFullBright(enable)
    local lighting = game:GetService("Lighting")
    if enable then
        if not oldLighting then
            oldLighting = {
                Ambient = lighting.Ambient,
                Brightness = lighting.Brightness,
                ColorShift_Top = lighting.ColorShift_Top,
                FogEnd = lighting.FogEnd,
            }
        end
    elseif oldLighting then
        lighting.Ambient = oldLighting.Ambient
        lighting.Brightness = oldLighting.Brightness
        lighting.ColorShift_Top = oldLighting.ColorShift_Top
        lighting.FogEnd = oldLighting.FogEnd
        oldLighting = nil
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local pl = hrp:FindFirstChild("OldPointLight")
            if pl then pl:Destroy() end
        end
    end
end

task.spawn(function()
    while task.wait(0.2) do
        pcall(function()
            if _G.SST.Full_Bright then
                local lighting = game:GetService("Lighting")
                lighting.Ambient = Color3.fromRGB(255, 255, 255)
                lighting.Brightness = 2
                lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
                lighting.ColorShift_Bottom = Color3.fromRGB(255, 255, 255)
                lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255)
                lighting.FogEnd = 1e6
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp and not hrp:FindFirstChild("OldPointLight") then
                    local pl = Instance.new("PointLight", hrp)
                    pl.Name = "OldPointLight"
                    pl.Brightness = 2
                    pl.Range = 100
                    pl.Color = Color3.fromRGB(255, 255, 255)
                end
            end
        end)
    end
end)

-- ---- Remove Fog ----
local removedFogObjects = {}
task.spawn(function()
    while task.wait() do
        pcall(function()
            local lighting = game:GetService("Lighting")
            if _G.SST.Remove_Fog then
                lighting.FogEnd = 1e6
                local seaTerror = lighting:FindFirstChild("SeaTerrorCC")
                if seaTerror then
                    removedFogObjects["SeaTerrorCC"] = seaTerror:Clone()
                    seaTerror:Destroy()
                end
                local layers = lighting:FindFirstChild("LightingLayers")
                if layers then
                    for _, v in ipairs(layers:GetChildren()) do
                        if v.Name == "Atmosphere" or v.Name == "MirageFog" or v.Name == "DarkFog" or v.Name == "PrehistoricFog" or v.Name == "KitsuneFog" then
                            removedFogObjects[v.Name] = v:Clone()
                            v:Destroy()
                        end
                    end
                end
            else
                lighting.FogEnd = 2500
                if not lighting:FindFirstChild("SeaTerrorCC") and removedFogObjects["SeaTerrorCC"] then
                    removedFogObjects["SeaTerrorCC"].Parent = lighting
                    removedFogObjects["SeaTerrorCC"] = nil
                end
                local layers = lighting:FindFirstChild("LightingLayers")
                if layers then
                    for name, obj in pairs(removedFogObjects) do
                        if name ~= "SeaTerrorCC" and not layers:FindFirstChild(name) then
                            obj.Parent = layers
                            removedFogObjects[name] = nil
                        end
                    end
                end
            end
        end)
    end
end)

-- ---- Walk in Water ----
local function SetWalkWater(enable)
    pcall(function()
        local plane = workspace.Map:FindFirstChild("WaterBase-Plane")
        if plane then
            plane.Size = enable and Vector3.new(1000, 114, 1000) or Vector3.new(1000, 80, 1000)
        end
    end)
end

-- ---- FPS Boost ----
local function FPSBoost()
    pcall(function()
        local w = workspace
        local l = game:GetService("Lighting")
        local t = w.Terrain
        if t then
            t.WaterWaveSize = 0
            t.WaterWaveSpeed = 0
            t.WaterReflectance = 0
            t.WaterTransparency = 0
        end
        l.GlobalShadows = false
        l.FogEnd = 9e9
        l.Brightness = 0
        pcall(function() settings().Rendering.QualityLevel = "Level01" end)
        for _, v in ipairs(game:GetDescendants()) do
            if v:IsA("Part") or v:IsA("Union") or v:IsA("CornerWedgePart") or v:IsA("TrussPart") then
                v.Material = Enum.Material.Plastic
                v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Lifetime = NumberRange.new(0)
            elseif v:IsA("Explosion") then
                v.BlastPressure = 1
                v.BlastRadius = 1
            elseif v:IsA("Fire") or v:IsA("SpotLight") or v:IsA("Smoke") or v:IsA("Sparkles") then
                v.Enabled = false
            elseif v:IsA("MeshPart") then
                v.Material = Enum.Material.Plastic
                v.Reflectance = 0
            end
        end
        for _, e in ipairs(l:GetChildren()) do
            if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                e.Enabled = false
            end
        end
    end)
end

-- ---- Unlock FPS ----
task.spawn(function()
    while task.wait(1) do
        if _G.SST.Unlock_FPS then
            pcall(function()
                setfpscap(tonumber(_G.SST.FPS_Cap) or 60)
            end)
        end
    end
end)

-- ---- Max Zoom / Invisible / Click TP Tool / Remove Rocks ----
local function MaxZoom()
    pcall(function()
        LocalPlayer.CameraMaxZoomDistance = 100000
    end)
end

local function Invisible()
    pcall(function()
        LocalPlayer.Character.LowerTorso:Destroy()
    end)
end

local function ClickTPTool()
    local tool = Instance.new("Tool")
    tool.RequiresHandle = false
    tool.Name = "Click To Tp"
    tool.Activated:Connect(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local pos = LocalPlayer:GetMouse().Hit.Position + Vector3.new(0, 2.5, 0)
            root.CFrame = root.CFrame + (pos - root.Position)
        end
    end)
    tool.Parent = LocalPlayer.Backpack
end

local function RemoveRocks()
    pcall(function()
        workspace:FindFirstChild("Rocks"):Destroy()
    end)
end

-- ---- Highlight Mode: ซ่อน HUD ของเกม ----
local HUD_NAMES = {"Beli", "HP", "Energy", "StatsButton", "ShopButton", "Skills", "Level", "MenuButton", "Code", "Settings", "Mute", "CrewButton"}
local function ApplyHighlightMode(enable)
    pcall(function()
        local main = LocalPlayer.PlayerGui:FindFirstChild("Main")
        if not main then return end
        for _, name in ipairs(HUD_NAMES) do
            local el = main:FindFirstChild(name)
            if el then el.Visible = not enable end
        end
    end)
end

-- ---- เปิดหน้าต่าง UI ของเกม ----
local function OpenUI(kind)
    pcall(function()
        local main = LocalPlayer.PlayerGui.Main
        if kind == "DevilShop" then
            CommF("GetFruits")
            main.FruitShopAndDealer.Root.Shop.Enabled = true
        elseif kind == "Inventory" then
            CommF("getInventoryWeapons")
            main.Inventory.Visible = true
        elseif kind == "FruitInventory" then
            CommF("getInventoryFruits")
            main.FruitInventory.Visible = true
        elseif kind == "Colors" then
            CommF("getColors")
            main.Colors.Visible = true
        elseif kind == "Craft" then
            CommF("Backpack", "GetChildren")
            main.Craft.Visible = true
        elseif kind == "PartyShop" then
            CommF("GetStore")
            main.CelebrationShop.Visible = true
        end
    end)
end

-- ---- Codes ----
local CODE_LIST = {"KITT_RESET", "Sub2UncleKizaru", "SUB2GAMERROBOT_RESET1", "Sub2OfficialNoobie", "Axiore", "Bluxxy", "Enyu_is_Pro", "JCWK", "KittGaming", "Magicbus", "Starcodeheo", "StrawHatMaine", "Sub2CaptainMaui", "Sub2Daigrock", "Sub2Fer999", "Sub2NoobMaster123", "TantaiGaming", "TheGreatAce", "3BVISITS", "UPD16"}

local function RedeemCode(code)
    pcall(function()
        ReplicatedStorage.Remotes.Redeem:InvokeServer(code)
    end)
end

local function RedeemAllCodes()
    for _, code in ipairs(CODE_LIST) do
        RedeemCode(code)
    end
end

-- ---- Teleport World / พิเศษ ----
local function TravelWorld(n)
    if n == 1 then CommF("TravelMain")
    elseif n == 2 then CommF("TravelDressrosa")
    elseif n == 3 then CommF("TravelZou") end
end

local function TpLab()
    if World2 then Tween(CFrame.new(-6438.73535, 250.645355, -4501.50684))
    elseif World3 then Tween(CFrame.new(-5017.40869, 314.844055, -2823.0127)) end
end

local function TpAwakenRoom()
    if World2 then Tween(CFrame.new(266.227783, 1.39509034, 1857.00732))
    elseif World3 then Tween(CFrame.new(-11571.440429688, 49.172668457031, -7574.7368164062)) end
end

local function TpNextIsland()
    local origin = workspace:FindFirstChild("_WorldOrigin")
    local locs = origin and origin:FindFirstChild("Locations")
    if not locs then return end
    for i = 5, 1, -1 do
        local isl = locs:FindFirstChild("Island " .. i)
        if isl then
            Tween(isl.CFrame * CFrame.new(0, 70, 100))
            return
        end
    end
end

-- ---- TP To Fruit Spawn ----
task.spawn(function()
    while task.wait(0.5) do
        if _G.SST.Tp_Fruit_Spawn then
            pcall(function()
                local fruit = workspace:FindFirstChild("Fruit ")
                local handle = fruit and fruit:FindFirstChild("Handle")
                if handle then
                    Tween(CFrame.new(handle.Position))
                end
            end)
        end
    end
end)

-- ---- Gun Attack (ยิงปืนใส่มอนทุกตัว + ยิงสุ่ม) ----
task.spawn(function()
    while task.wait(0.3) do
        if _G.SST.Gun_Attack then
            pcall(function()
                local shoot = ReplicatedStorage.Modules.Net:FindFirstChild("RE/ShootGunEvent")
                local enemies = workspace:FindFirstChild("Enemies")
                if not shoot or not enemies then return end
                for _, enemy in ipairs(enemies:GetChildren()) do
                    if enemy:FindFirstChild("HumanoidRootPart") then
                        local acc = enemy:FindFirstChildOfClass("Accessory")
                        local targetPart = (acc and acc:FindFirstChild("Handle")) or enemy.HumanoidRootPart
                        if targetPart then
                            shoot:FireServer(enemy.HumanoidRootPart.Position, { targetPart })
                        end
                    end
                    if enemy:FindFirstChild("Body") then
                        for _, ship in ipairs(enemy.Body:GetChildren()) do
                            shoot:FireServer(ship.Position, { ship })
                        end
                    end
                end
                local randomCFrame = CFrame.new(math.random(-2000, 2000), math.random(50, 150), math.random(-2000, 2000))
                shoot:FireServer(randomCFrame, {})
            end)
        end
    end
end)

local OldFeatures = {
    CommF = CommF,
    ApplyBlackScreen = ApplyBlackScreen,
    ApplyFullBright = ApplyFullBright,
    ApplyHighlightMode = ApplyHighlightMode,
    SetWalkWater = SetWalkWater,
    FPSBoost = FPSBoost,
    MaxZoom = MaxZoom,
    Invisible = Invisible,
    ClickTPTool = ClickTPTool,
    RemoveRocks = RemoveRocks,
    OpenUI = OpenUI,
    CODE_LIST = CODE_LIST,
    RedeemCode = RedeemCode,
    RedeemAllCodes = RedeemAllCodes,
    TravelWorld = TravelWorld,
    TpLab = TpLab,
    TpAwakenRoom = TpAwakenRoom,
    TpNextIsland = TpNextIsland,
}

return {
    Old             = OldFeatures,
    -- World Flags
    World1          = World1,
    World2          = World2,
    World3          = World3,
    FarmStats       = FarmStats,
    IslandList      = IslandList,

    -- Settings & Save/Load
    Settings        = _G.SST,
    SaveSettings    = SS,
    LoadSetting     = LoadSetting,
    ResetSettings   = ResetSettings,

    -- Data Lists
    Materials       = Materials,
    MatList         = MatList,
    BossList        = BossList,
    SwordList       = SwordList,

    -- Utility & Movement Functions
    Hop             = Hop,
    Rejoin          = Rejoin,
    StopTween       = StopTween,
    Tween           = Tween,
    Equip           = Equip,
    UnEquip         = UnEquip,

    -- Combat & Player Actions
    AutoHaki        = AutoHaki,
    Click           = Click,
    QuestFunction   = QuestFunction,
    SpinFruit       = SpinFruit,
    SetWalkSpeed    = SetWalkSpeed,
    SetJumpPower    = SetJumpPower,

    -- Snap actions for buttons
    SnapTo          = SnapTo,
    SnapMaterial    = SnapMaterial,
    SnapBoss        = SnapBoss,
    SnapBossSpawn   = SnapBossSpawn,
    SnapSword       = SnapSword,
    SnapChest       = SnapChest,
    SnapFruit       = SnapFruit,

    -- Island / Teleport actions
    TeleportIsland  = TeleportIsland,
    SaveWaypoint    = SaveWaypoint,
    GoWaypoint      = GoWaypoint,
    SnapSpawnPoint  = SnapSpawnPoint,
    SnapQuestPoint  = SnapQuestPoint,
    ReturnToBoat    = ReturnToBoat,
}
