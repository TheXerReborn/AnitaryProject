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

local function GetWorldNum()
    if World2 then return 2 elseif World3 then return 3 end
    return 1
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
    Auto_Quest                  = false,
    Select_Raid_Chip            = "Flame",
    Auto_Raid                   = false,
    Kill_Aura                   = false,
    Kill_Aura_Radius            = 150,
    Auto_Farm_Money             = false,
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
local currentTweenTarget = nil
local StopTweenFlag  = false
local NotAutoEquip   = false

-- ฟังก์ชันสลับเซิร์ฟเวอร์ (Server Hop)
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = game:GetService("Players").LocalPlayer

local FILE = "NotSameServers.json"
local hopping = false

function Hop()
    if hopping then return end
    hopping = true

    local PlaceID = game.PlaceId
    local hour = os.date("!*t").hour
    local cursor = ""
    local data

    pcall(function()
        data = HttpService:JSONDecode(readfile(FILE))
    end)
    -- ล้างประวัติเมื่อเปลี่ยนชั่วโมง
    if type(data) ~= "table" or data.hour ~= hour or type(data.ids) ~= "table" then
        data = { hour = hour, ids = {} }
    end

    local visited = {}
    for _, id in ipairs(data.ids) do
        visited[id] = true
    end

    local function TPReturner()
        local url = "https://games.roblox.com/v1/games/" .. PlaceID
            .. "/servers/Public?sortOrder=2&excludeFullGames=true&limit=100"
        if cursor ~= "" then
            url = url .. "&cursor=" .. cursor
        end

        local site = HttpService:JSONDecode(game:HttpGet(url))
        assert(site.data, "โหลดรายชื่อเซิร์ฟไม่ได้ (อาจโดน rate limit)")

        for _, server in ipairs(site.data) do
            if server.id ~= game.JobId and not visited[server.id]
                and server.playing and server.playing < server.maxPlayers then
                visited[server.id] = true
                table.insert(data.ids, server.id)
                pcall(function() writefile(FILE, HttpService:JSONEncode(data)) end)
                pcall(function()
                    TeleportService:TeleportToPlaceInstance(PlaceID, server.id, LocalPlayer)
                end)
                task.wait(4)
            end
        end

        -- ไม่มีหน้าถัดไปให้กลับไปหน้าแรก
        cursor = type(site.nextPageCursor) == "string" and site.nextPageCursor or ""
    end

    while true do
        local ok, err = pcall(TPReturner)
        if not ok then warn("Hop:", err) end
        task.wait(ok and 2 or 10)
    end
end

-- Rejoin เซิร์ฟเวอร์เดิม (ลองกลับเซิร์ฟเวอร์เดิมก่อน ถ้าไม่ได้ให้เข้าเกมใหม่)
function Rejoin()
    local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
    if not ok then
        local ok2, err = pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
        if not ok2 then
            warn("Rejoin:", err)
            pcall(function()
                if HubUI and HubUI.Notify then
                    HubUI:Notify("Rejoin", "Rejoin ไม่สำเร็จ กรุณาลองอีกครั้ง", 3)
                end
            end)
        end
    end
end
-- ฟังก์ชันหยุด Tween
function StopTween()
    StopTweenFlag = true
    if currentTween then
        currentTween:Cancel()
        currentTween = nil
    end
    currentTweenTarget = nil
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:FindFirstChild("BodyClip") then
        hrp.BodyClip:Destroy()
    end
    StopTweenFlag = false
end

-- ฟังก์ชันเดินทางแบบ Tween อย่างเดียว (ไม่มีการวาร์ปทันที)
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

    -- ระยะสั้นกว่า Distance_For_Tp = วาร์ปทันที
    if distance <= tpDist then
        if currentTween then currentTween:Cancel() end
        currentTweenTarget = nil
        hrp.CFrame = Pos
        return
    end

    if StopTweenFlag then
        if currentTween then currentTween:Cancel() end
        return
    end

    -- ถ้าจุดหมายเดิมและ tween ยังเล่นอยู่ ไม่ต้องเริ่มใหม่
    if currentTween and currentTween.PlaybackState == Enum.PlaybackState.Playing then
        if currentTweenTarget and (currentTweenTarget.Position - Pos.Position).Magnitude < 1 then
            return
        end
        currentTween:Cancel()
    end

    currentTweenTarget = Pos
    local tweenInfo = TweenInfo.new(tweenTime, Enum.EasingStyle.Linear)
    currentTween = TweenService:Create(hrp, tweenInfo, {CFrame = Pos})
    currentTween:Play()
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
            local active = _G.SST.Auto_Farm_Level or _G.SST.Auto_Farm_Money or _G.SST.Auto_Farm_Boss or _G.SST.Auto_Farm_All_Boss or _G.SST.Auto_Second_Sea or _G.SST.Auto_Third_Sea or _G.SST.Auto_Farm_Material or _G.SST.Auto_Find_Sword
                or (currentTween and currentTween.PlaybackState == Enum.PlaybackState.Playing)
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
            or (currentTween and currentTween.PlaybackState == Enum.PlaybackState.Playing)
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

local function GetAttackTargets(hrp, range)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil, nil end

    local maxRange = tonumber(range) or 60
    local slots = {}
    for _, enemy in ipairs(enemies:GetChildren()) do
        local eHrp = enemy:FindFirstChild("HumanoidRootPart")
        local eHum = enemy:FindFirstChild("Humanoid")
        if eHrp and eHum and eHum.Health > 0 then
            local dist = (eHrp.Position - hrp.Position).Magnitude
            if dist <= maxRange then
                table.insert(slots, { enemy = enemy, part = eHrp, dist = dist })
            end
        end
    end

    if #slots == 0 then return nil, nil end
    table.sort(slots, function(a, b) return a.dist < b.dist end)

    -- ตัวใกล้สุดเป็นเป้าหลัก ที่เหลือใส่ใน targets (ไม่ซ้ำกัน)
    local mainPart
    local targets = {}
    for i, s in ipairs(slots) do
        local part = s.enemy:FindFirstChild("Head") or s.part
        if i == 1 then
            mainPart = part
        else
            table.insert(targets, { s.enemy, part })
        end
    end
    return mainPart, targets
end

function Click(range)
    local success, attacked = pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChild("Humanoid")
        if not char or not hrp or not humanoid then return false end

        if not char:FindFirstChildOfClass("Tool") then return false end

        local mainPart, targets = GetAttackTargets(hrp, range)
        if not mainPart then return false end

        local regAtk, regHit = GetAttackRemotes()
        if not regAtk or not regHit then
            warn("ไม่เจอ remote โจมตี")
            return false
        end

        regAtk:FireServer(0)
        regHit:FireServer(mainPart, targets)
        return true
    end)
    if not success then warn("Click:", attacked) end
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
    -- เก็บข้อมูลเควสไว้ให้ UI (Dynamic Island โหมดเลเวล+เควส) อ่านได้
    _G.CurrentQuest = { Mon = Mon, Level = LevelQuest, Name = NameQuest }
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
        [3] = { Namemon = {"Pirate Millionaire", "Pistol Billionaire"}, CFrameMon = CFrame.new(-364, 116, 5692) },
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
    ["Nightmare Catcher"] = {
        Sea = 3, Namemon = {"Reborn Skeleton", "Living Zombie"},
        CFrameMon = CFrame.new(-9479, 141, 5566),
    },
}

-- หาข้อมูลวัสดุตามโลกปัจจุบัน (ถ้าไม่มี البياناتของโลกนี้ ใช้Sea หลัก)
local function GetMaterialInfo(mat, world)
    if not mat then return nil end
    local info = mat[world]
    if info then return info end
    return { Namemon = mat.Namemon, CFrameMon = mat.CFrameMon, Sea = mat.Sea }
end

-- ================================================================
-- ข้อมูลบอส (อัปเดตตามตัวเกมปัจจุบัน)
-- Sea = โลกที่บอสอยู่, Pos = จุดเกิด (ใช้ตอนบอสยังไม่เกิด), Alias = ชื่อเดิม (เผื่อตัวเกมยังใช้ชื่อเก่า)
-- ================================================================
local Bosses = {
    -- Sea 1
    ["The Gorilla King"] = { Sea = 1, Pos = CFrame.new(-1128, 6, -451) },
    ["Chef"]             = { Sea = 1, Pos = CFrame.new(-1131, 14, 4080), Alias = { "Bobby" } },
    ["The Saw"]          = { Sea = 1, Pos = CFrame.new(-1120, 40, -1580) },
    ["Yeti"]             = { Sea = 1, Pos = CFrame.new(1185, 106, -1518) },
    ["Mob Boss"]         = { Sea = 1, Pos = CFrame.new(-1100, 105, -1200), Alias = { "Mob Leader" } },
    ["Vice Admiral"]     = { Sea = 1, Pos = CFrame.new(-4807, 21, 4360) },
    ["Saber Expert"]     = { Sea = 1, Pos = CFrame.new(-1400, 50, 2300) },
    ["Warden"]           = { Sea = 1, Pos = CFrame.new(5230, 4, 749) },
    ["Magma General"]    = { Sea = 1, Pos = CFrame.new(-5694, 18, 8735), Alias = { "Magma Admiral" } },
    ["Fishman Lord"]     = { Sea = 1, Pos = CFrame.new(61350, 31, 1095) },
    ["Sky Warlord"]      = { Sea = 1, Pos = CFrame.new(-7927, 5551, -637), Alias = { "Wysper" } },
    ["Lightning God"]    = { Sea = 1, Pos = CFrame.new(-7751, 5607, -2315), Alias = { "Thunder God" } },
    ["Cyborg"]           = { Sea = 1, Pos = CFrame.new(6138, 10, 3939) },
    ["Ice Admiral"]      = { Sea = 1, Pos = CFrame.new(520, 20, 2600) },
    -- Sea 2
    ["Diamond"]             = { Sea = 2, Pos = CFrame.new(-1569, 199, -31) },
    ["Jeremy"]              = { Sea = 2, Pos = CFrame.new(2316, 449, 787) },
    ["Orbitus"]             = { Sea = 2, Pos = CFrame.new(-2086, 73, -4208), Alias = { "Fajita" } },
    ["Don Swan"]            = { Sea = 2, Pos = CFrame.new(2289, 15, 808) },
    ["Smoke Admiral"]       = { Sea = 2, Pos = CFrame.new(-5078, 24, -5352) },
    ["Awakened Ice Admiral"]= { Sea = 2, Pos = CFrame.new(6473, 297, -6944) },
    ["Tide Keeper"]         = { Sea = 2, Pos = CFrame.new(-3711, 77, -11469) },
    ["Order"]               = { Sea = 2, Pos = CFrame.new(3180, 10, 6800) },
    ["Darkbeard"]           = { Sea = 2, Pos = CFrame.new(-5229, 20, -5297) },
    ["rip_indra"]           = { Sea = 2, Pos = CFrame.new(-1300, 20, 4500) },
    -- Sea 3
    ["Stone"]               = { Sea = 3, Pos = CFrame.new(-1049, 40, 6791) },
    ["Hydra Leader"]        = { Sea = 3, Pos = CFrame.new(5836, 1019, -83), Alias = { "Island Empress" } },
    ["Kilo Admiral"]        = { Sea = 3, Pos = CFrame.new(2904, 509, -7349) },
    ["Captain Elephant"]    = { Sea = 3, Pos = CFrame.new(-13393, 319, -8423) },
    ["Beautiful Pirate"]    = { Sea = 3, Pos = CFrame.new(5241, 23, 129) },
    ["Longma"]              = { Sea = 3, Pos = CFrame.new(-10218, 333, -9444) },
    ["Cake Queen"]          = { Sea = 3, Pos = CFrame.new(-710, 382, -11150) },
    ["Soul Reaper"]         = { Sea = 3, Pos = CFrame.new(-9524, 315, 6655) },
}

-- แยกรายการวัสดุ/บอสตามโลก (Sea 1/2/3)
local MatListBySea = { [1] = {}, [2] = {}, [3] = {} }
for name, mat in pairs(Materials) do
    for sea = 1, 3 do
        if mat[sea] or mat.Sea == sea then
            table.insert(MatListBySea[sea], name)
        end
    end
end
local BossListBySea = { [1] = {}, [2] = {}, [3] = {} }
for name, info in pairs(Bosses) do
    table.insert(BossListBySea[info.Sea], name)
end
for sea = 1, 3 do
    table.sort(MatListBySea[sea])
    table.sort(BossListBySea[sea])
end

-- Dropdown โชว์เฉพาะวัสดุ/บอสของโลกที่ผู้เล่นอยู่ตอนนี้
local MatList = MatListBySea[GetWorldNum()]
local BossList = BossListBySea[GetWorldNum()]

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

-- 2b. Kill Aura Loop (โจมตีมอนทุกตัวรอบตัวภายในระยะที่ตั้ง)
local auraAccum = 0
RunService.Heartbeat:Connect(function(dt)
    if not _G.SST or not _G.SST.Kill_Aura then
        auraAccum = 0
        return
    end

    local delay = 0.1
    local mode = _G.SST.Select_Mode_Attack
    if mode == "Fast" then
        delay = 0.01
    elseif mode == "Slow" then
        delay = 0.25
    end
    local custom = tonumber(_G.SpeedAttack)
    if custom and custom > 0 then delay = custom end

    auraAccum = auraAccum + dt
    if auraAccum >= delay then
        auraAccum = auraAccum % delay
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            if not char:FindFirstChildOfClass("Tool") then Equip(_G.ItemName) end
            AutoHaki()
            Click(_G.SST.Kill_Aura_Radius or 150)
        end)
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

-- 7. Mob Bringer Routine (แบบเดิม)
task.spawn(function()
    while task.wait(0.1) do
        pcall(function()
            if _G.SST.Bring_Mob and PosMon and NameMon then
                if sethiddenproperty then
                    sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                end
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local enemies = workspace:FindFirstChild("Enemies")
                if hrp and enemies then
                    local count = 0
                    for _, v in pairs(enemies:GetChildren()) do
                        if (v.Name == NameMon or string.find(v.Name, NameMon)) and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") and v.Humanoid.Health > 0 then
                            local mobHrp = v.HumanoidRootPart
                            local mobHum = v.Humanoid
                            local dist = (mobHrp.Position - PosMon.Position).Magnitude
                            if dist <= (_G.SST.Select_Bring_Distance or 250) then
                                local canPull = true
                                if isnetworkowner then
                                    local ok, owned = pcall(isnetworkowner, mobHrp)
                                    if ok and not owned then canPull = false end
                                end
                                if canPull then
                                    mobHrp.CFrame = PosMon
                                    mobHrp.Velocity = Vector3.new(0, 0, 0)
                                    mobHrp.CanCollide = false
                                    if v:FindFirstChild("Head") then v.Head.CanCollide = false end
                                    mobHum.WalkSpeed = 0
                                    mobHum.JumpPower = 0
                                    if mobHum:FindFirstChild("Animator") then
                                        mobHum.Animator:Destroy()
                                    end
                                    count = count + 1
                                    if count >= 4 then break end
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- สถิติการฟาร์ม (ใช้แสดงบน Dynamic Island)
local FarmStats = { startTime = 0, kills = 0 }

-- 7b. Auto Farm Material Loop (ใช้วิธีเดียวกับ Auto Farm Level)
-- หามอนของวัสดุที่เลือก -> บินไปหา -> ตีตรงเป้า -> รอเกิดใหม่ที่จุดเกิด
local matSelected = nil
local matSeaWarned = false

task.spawn(function()
    while task.wait(0.05) do
        if _G.SST.Auto_Farm_Material then
            pcall(function()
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

                local world = GetWorldNum()
                local info = GetMaterialInfo(mat, world)
                local names = info and info.Namemon or {}
                local spawnPos = info and info.CFrameMon or mat.CFrameMon

                -- วัสดุนี้ไม่ได้อยู่ในโลกปัจจุบัน แจ้งเตือนครั้งเดียว
                if info and info.Sea and info.Sea ~= world and not matSeaWarned then
                    matSeaWarned = true
                    pcall(function() HubUI:Notify("Auto Farm Material", "วัสดุนี้ดรอปใน Sea " .. tostring(info.Sea) .. " ไม่ใช่ Sea " .. tostring(world), 4) end)
                end

                local function isMatMob(v)
                    if not (v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart")) then return false end
                    if v.Humanoid.Health <= 0 then return false end
                    for _, n in ipairs(names) do
                        if v.Name == n or string.find(v.Name, n, 1, true) then return true end
                    end
                    return false
                end

                -- หามอนวัสดุที่ใกล้ที่สุด
                local enemies = workspace:FindFirstChild("Enemies")
                local targetMob = nil
                if enemies then
                    local best = math.huge
                    for _, v in pairs(enemies:GetChildren()) do
                        if isMatMob(v) then
                            local d = (v.HumanoidRootPart.Position - hrp.Position).Magnitude
                            if d < best then best = d; targetMob = v end
                        end
                    end
                end

                if targetMob then
                    _G.HubFarmState = "farm"
                    PosMon = targetMob.HumanoidRootPart.CFrame
                    -- ตีมอนวัสดุแบบเดียวกับ Auto Farm Level
                    local mHrp = targetMob:FindFirstChild("HumanoidRootPart")
                    local mHum = targetMob:FindFirstChild("Humanoid")
                    if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - hrp.Position).Magnitude <= 150 then
                        Equip(_G.ItemName)
                        AutoHaki()
                        local targets = { { targetMob, mHrp } }
                        local hitRange = math.max(50, _G.SST.Distance_For_Tp or 150)
                        if enemies then
                            for _, v in ipairs(enemies:GetChildren()) do
                                if v ~= targetMob and isMatMob(v) then
                                    local vHrp = v:FindFirstChild("HumanoidRootPart")
                                    local vHum = v:FindFirstChild("Humanoid")
                                    if vHrp and vHum and vHum.Health > 0 and (vHrp.Position - mHrp.Position).Magnitude <= hitRange then
                                        table.insert(targets, { v, vHrp })
                                    end
                                end
                            end
                        end
                        local mainPart = targetMob:FindFirstChild("Head") or mHrp
                        local regAtk, regHit = GetAttackRemotes()
                        if regAtk then pcall(function() regAtk:FireServer(1) end) end
                        if regHit then
                            pcall(function() regHit:FireServer(mainPart, targets) end)
                            for i = 2, #targets do
                                local e, p = targets[i][1], targets[i][2]
                                local eh = e:FindFirstChild("Head") or p
                                pcall(function() regHit:FireServer(eh, { { e, p } }) end)
                            end
                        end
                        local held = char and char:FindFirstChildOfClass("Tool")
                        if held then pcall(function() held:Activate() end) end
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
                        end
                    until not _G.SST.Auto_Farm_Material or not targetMob.Parent or not targetMob:FindFirstChild("Humanoid") or targetMob.Humanoid.Health <= 0
                    if targetMob and targetMob:FindFirstChild("Humanoid") and targetMob.Humanoid.Health <= 0 then
                        FarmStats.kills = FarmStats.kills + 1
                    end
                else
                    _G.HubFarmState = "wait"
                    PosMon = nil
                    if spawnPos then Tween(spawnPos) end
                end
            end)
        end
    end
end)

-- 7c. Auto Farm Boss Loop (บอสเดี่ยว / ทุกบอสในโลก)
local bossWarned = false
local bossHopAt = 0

local function IsMobAlive(v)
    return v and v.Parent and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") and v.Humanoid.Health > 0
end

local function FindBossModel(name)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies or not name or name == "" then return nil end
    local wanted = { name }
    local data = Bosses[name]
    if data and data.Alias then
        for _, a in ipairs(data.Alias) do table.insert(wanted, a) end
    end
    for _, w in ipairs(wanted) do
        for _, v in ipairs(enemies:GetChildren()) do
            if v.Name == w and IsMobAlive(v) then return v end
        end
    end
    return nil
end

task.spawn(function()
    while task.wait(0.05) do
        local allMode = _G.SST.Auto_Farm_All_Boss
        if _G.SST.Auto_Farm_Boss or allMode then
            pcall(function()
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local bossName, targetMob
                if allMode then
                    for _, n in ipairs(BossList) do
                        local m = FindBossModel(n)
                        if m then bossName = n; targetMob = m; break end
                    end
                    if not targetMob then
                        _G.HubFarmState = "wait"
                        PosMon = nil
                        if _G.SST.Auto_Farm_All_Boss_Hop then
                            if os.clock() - bossHopAt > 5 then
                                bossHopAt = os.clock()
                                pcall(Hop)
                            end
                            return
                        end
                        local first = BossList[1]
                        if first and Bosses[first] then Tween(Bosses[first].Pos) end
                        return
                    end
                else
                    bossName = _G.SST.Select_Boss
                    if not bossName or bossName == "" then
                        if not bossWarned then
                            bossWarned = true
                            pcall(function() HubUI:Notify("Auto Farm Boss", "กรุณาเลือกบอสก่อน (Select Boss)", 3) end)
                        end
                        return
                    end
                    targetMob = FindBossModel(bossName)
                    if not targetMob then
                        _G.HubFarmState = "wait"
                        PosMon = nil
                        local data = Bosses[bossName]
                        if data and data.Pos then Tween(data.Pos) end
                        return
                    end
                end

                local bHrp = targetMob:FindFirstChild("HumanoidRootPart")
                local bHum = targetMob:FindFirstChild("Humanoid")
                if not bHrp or not bHum or bHum.Health <= 0 then return end
                _G.HubFarmState = "farm"
                PosMon = bHrp.CFrame

                -- ตีบอสแบบเดียวกับ Auto Farm Level
                if (bHrp.Position - hrp.Position).Magnitude <= 150 then
                    Equip(_G.ItemName)
                    AutoHaki()
                    local mainPart = targetMob:FindFirstChild("Head") or bHrp
                    local regAtk, regHit = GetAttackRemotes()
                    if regAtk then pcall(function() regAtk:FireServer(1) end) end
                    if regHit then pcall(function() regHit:FireServer(mainPart, { { targetMob, bHrp } }) end) end
                    local held = char and char:FindFirstChildOfClass("Tool")
                    if held then pcall(function() held:Activate() end) end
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
                    end
                until (not _G.SST.Auto_Farm_Boss and not _G.SST.Auto_Farm_All_Boss) or not targetMob.Parent
                    or not targetMob:FindFirstChild("Humanoid") or targetMob.Humanoid.Health <= 0

                if targetMob and targetMob:FindFirstChild("Humanoid") and targetMob.Humanoid.Health <= 0 then
                    FarmStats.kills = FarmStats.kills + 1
                end
            end)
        end
    end
end)

-- 8. Auto Farm Level Main Loop
task.spawn(function()
    while task.wait(0.05) do
        if _G.SST.Auto_Farm_Level or _G.SST.Auto_Farm_Money then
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
                    _G.HubFarmState = "farm"
                    PosMon = targetMob.HumanoidRootPart.CFrame
                    -- ตีมอนในเควสโดยตรง (Auto Farm Level ไม่ได้เรียก Click เอง)
                    if _G.SST.Auto_Attack or _G.SST.Add_Attack_Manual then
                        local mHrp = targetMob:FindFirstChild("HumanoidRootPart")
                        local mHum = targetMob:FindFirstChild("Humanoid")
                        local hitPart = targetMob:FindFirstChild("Head") or mHrp
                        if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - hrp.Position).Magnitude <= 150 then
                            Equip(_G.ItemName)
                            AutoHaki()
                            -- เก็บมอนทุกตัวที่อยู่ใกล้ (ทุกชนิด) เป็นเป้าหมายให้ตีพร้อมกัน
                            local targets = { { targetMob, mHrp } }
                            local hitRange = math.max(50, _G.SST.Distance_For_Tp or 150)
                            if enemies then
                                for _, v in ipairs(enemies:GetChildren()) do
                                    if v ~= targetMob then
                                        local vHrp = v:FindFirstChild("HumanoidRootPart")
                                        local vHum = v:FindFirstChild("Humanoid")
                                        if vHrp and vHum and vHum.Health > 0 and (vHrp.Position - mHrp.Position).Magnitude <= hitRange then
                                            table.insert(targets, { v, vHrp })
                                        end
                                    end
                                end
                            end
                            local mainPart = targetMob:FindFirstChild("Head") or mHrp
                            local regAtk, regHit = GetAttackRemotes()
                            if regAtk then pcall(function() regAtk:FireServer(1) end) end
                            if regHit then
                                pcall(function() regHit:FireServer(mainPart, targets) end)
                                -- ยิงรายตัวเพิ่มสำหรับมอนตัวที่เหลือ
                                for i = 2, #targets do
                                    local e, p = targets[i][1], targets[i][2]
                                    local eh = e:FindFirstChild("Head") or p
                                    pcall(function() regHit:FireServer(eh, { { e, p } }) end)
                                end
                            end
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
                        end
                    until not _G.SST.Auto_Farm_Level or not targetMob.Parent or not targetMob:FindFirstChild("Humanoid") or targetMob.Humanoid.Health <= 0 or not questGui.Visible
                    -- นับยอดมอนที่ตาย
                    if targetMob and targetMob:FindFirstChild("Humanoid") and targetMob.Humanoid.Health <= 0 then
                        FarmStats.kills = FarmStats.kills + 1
                    end
                else
                    _G.HubFarmState = "wait"
                    -- ถ้ามอนยังไม่เกิด ให้บินไปรอที่จุด Spawn
                    if PUK then
                        Tween(PUK)
                    end
                end
            end)
        end
    end
end)

-- 8b. Auto Quest Loop (รับเควสอัตโนมัติเมื่อไม่มีเควส หรือเควสไม่ตรงเลเวล)
task.spawn(function()
    while task.wait(0.5) do
        if _G.SST.Auto_Quest and not _G.SST.Auto_Farm_Level then
            pcall(function()
                local player = LocalPlayer
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local pGui = player:FindFirstChild("PlayerGui")
                local hudRoot = pGui and pGui:FindFirstChild("HUDRoot")
                local questGui = (hudRoot and hudRoot:FindFirstChild("Root") and hudRoot.Root:FindFirstChild("HUD") and hudRoot.Root.HUD:FindFirstChild("CoreSafeArea") and hudRoot.Root.HUD.CoreSafeArea:FindFirstChild("QuestWindow"))
                    or (pGui and pGui:FindFirstChild("Main") and pGui.Main:FindFirstChild("Quest"))
                QuestFunction()

                if questGui and questGui.Visible then
                    -- เควสค้างจากเลเวลเดิม: ทิ้งแล้วรับใหม่ให้ตรงเลเวล
                    local title = pGui:FindFirstChild("Main") and pGui.Main:FindFirstChild("Quest") and pGui.Main.Quest:FindFirstChild("Container") and pGui.Main.Quest.Container:FindFirstChild("QuestTitle") and pGui.Main.Quest.Container.QuestTitle:FindFirstChild("Title")
                    if title and NameMon and NameMon ~= "" and not string.find(tostring(title.Text), NameMon, 1, true) then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("AbandonQuest")
                        task.wait(0.3)
                        return
                    end
                    return
                end

                if CFrameQuest then
                    if (CFrameQuest.Position - hrp.Position).Magnitude > 5 then
                        Tween(CFrameQuest)
                    else
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", NameQuest, LevelQuest)
                        task.wait(0.5)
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

-- 10b. Auto Farm Money (Beta) - ใช้ตรรกะเดียวกับ Auto Farm Level (มอนสเตอร์ให้ Beli)
-- (ควบคุมผ่านเงื่อนไขใน Auto Farm Level loop)

-- 11. Auto Chest Loop (Beta - เดินเก็บกล่องทุกเกาะในโลกปัจจุบัน)
local visitedChests = setmetatable({}, { __mode = "k" })
local chestNames = { Chest1 = true, Chest2 = true, Chest3 = true }
local CollectionService = game:GetService("CollectionService")

local function IsChestPart(obj)
    if not obj or not obj:IsA("BasePart") then return false end
    if obj:GetAttribute("IsDisabled") then return false end
    if chestNames[obj.Name] then return true end
    return CollectionService:HasTag(obj, "_ChestTagged")
end

-- หีบที่โหลดอยู่ในระยะจากจุด center
local function GetChestList(center, radius)
    local list, seen = {}, {}
    local function Add(obj)
        if seen[obj] or not IsChestPart(obj) then return end
        seen[obj] = true
        if not center or (obj.Position - center).Magnitude <= radius then
            table.insert(list, obj)
        end
    end
    for _, obj in ipairs(CollectionService:GetTagged("_ChestTagged")) do
        if typeof(obj) == "Instance" and obj:IsA("BasePart") then Add(obj) end
    end
    local models = workspace:FindFirstChild("ChestModels")
    if models then
        for _, m in ipairs(models:GetChildren()) do
            if m:IsA("BasePart") then
                if chestNames[m.Name] then Add(m) end
            elseif chestNames[m.Name] then
                local p = m:FindFirstChildWhichIsA("BasePart", true)
                if p then Add(p) end
            end
        end
    end
    local map = workspace:FindFirstChild("Map")
    if map then
        for _, d in ipairs(map:GetDescendants()) do
            if d:IsA("BasePart") and chestNames[d.Name] then Add(d) end
        end
    end
    return list
end

-- จุดกลางเกาะทั้งหมดในโลกปัจจุบัน (อ่านจาก _WorldOrigin.Locations ของเกม)
local function GetLocationFolder()
    local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
    local locs = (worldOrigin and worldOrigin:FindFirstChild("Locations")) or ReplicatedStorage:FindFirstChild("Locations")
    return locs
end

local function GetIslandPoints()
    local pts, seenPos = {}, {}
    local function AddPos(pos)
        if not pos then return end
        for _, q in ipairs(seenPos) do
            if (q - pos).Magnitude < 80 then return end
        end
        table.insert(seenPos, pos)
        table.insert(pts, pos)
    end
    local locs = GetLocationFolder()
    if locs then
        for _, part in ipairs(locs:GetChildren()) do
            if part:IsA("BasePart") and not string.match(part.Name, "^Island %d+$") then
                AddPos(part.Position)
            end
        end
    end
    if #pts == 0 then
        local map = workspace:FindFirstChild("Map")
        if map then
            for _, m in ipairs(map:GetChildren()) do
                if m:IsA("Model") or m:IsA("BasePart") then
                    local ok, pos = pcall(function()
                        if m:IsA("BasePart") then return m.Position end
                        return m:GetPivot().Position
                    end)
                    if ok then AddPos(pos) end
                end
            end
        end
    end
    return pts
end

task.spawn(function()
    local islandPts, islandIndex = nil, 0
    while task.wait(0.2) do
        if _G.SST.Auto_Chest then
            local ok, err = pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end

                -- หาหีบที่โหลดอยู่ใกล้ตัวและยังไม่ถูกเก็บ
                local chests = GetChestList(hrp.Position, 900)
                local nearest, minDist = nil, math.huge
                for _, c in ipairs(chests) do
                    if visitedChests[c] == nil or os.clock() - visitedChests[c] > 60 then
                        local d = (c.Position - hrp.Position).Magnitude
                        if d < minDist then minDist = d; nearest = c end
                    end
                end

                if not nearest then
                    -- ไม่มีหีบในระยะโหลด: เดินไปเกาะถัดไปเพื่อให้หีบโหลด
                    if not islandPts or #islandPts == 0 then
                        islandPts = GetIslandPoints()
                        islandIndex = 0
                    end
                    if #islandPts == 0 then return end
                    islandIndex = islandIndex + 1
                    if islandIndex > #islandPts then islandIndex = 1 end
                    local p = islandPts[islandIndex]
                    if (p - hrp.Position).Magnitude > 150 then
                        Tween(CFrame.new(p + Vector3.new(0, 30, 0)))
                        task.wait(1.5)
                    else
                        task.wait(0.4)
                    end
                    return
                end

                local start = os.clock()
                while _G.SST.Auto_Chest and nearest.Parent and not nearest:GetAttribute("IsDisabled")
                    and os.clock() - start < 15 do
                    char = LocalPlayer.Character
                    hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if not hrp then return end -- ตาย: ยังไม่นับว่าเก็บแล้ว
                    local dist = (hrp.Position - nearest.Position).Magnitude
                    if dist <= 6 then
                        -- แตะกล่องตรงๆ เพื่อให้เก็บติด
                        pcall(function()
                            if firetouchinterest then
                                firetouchinterest(hrp, nearest, 0)
                                firetouchinterest(hrp, nearest, 1)
                            end
                        end)
                        task.wait(0.25)
                        if nearest:GetAttribute("IsDisabled") or not nearest.Parent then
                            break
                        end
                    else
                        Tween(nearest.CFrame + Vector3.new(0, 2, 0))
                    end
                    task.wait(0.05)
                end

                StopTween()
                if _G.SST.Auto_Chest and nearest then
                    visitedChests[nearest] = os.clock()
                end
            end)
            if not ok then warn("Auto_Chest:", err) end
        else
            islandPts, islandIndex = nil, 0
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
-- ย้ายตัวละครไปจุดหมายด้วย Tween เท่านั้น (ไม่วาร์ปทันที)
local function SnapTo(CFrame)
    StopTween()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not hrp then return end
    if hum then hum.Sit = false end
    currentTweenTarget = nil
    StopTweenFlag = false
    Tween(CFrame)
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
    local found = FindBossModel(_G.SST.Select_Boss)
    if found then
        SnapTo(found.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0))
    else
        local data = Bosses[_G.SST.Select_Boss]
        if data and data.Pos then SnapTo(data.Pos) end
    end
end

local function SnapBossSpawn()
    local data = Bosses[_G.SST.Select_Boss]
    if data and data.Pos then SnapTo(data.Pos) end
end

local SwordSpawnPoints = {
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
local function SnapSword()
    local p = SwordSpawnPoints[_G.SST.Select_Sword]
    if p then SnapTo(p) end
end

local function SnapChest()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local nearest, minDist = nil, math.huge
    for _, obj in ipairs(GetChestList(nil, math.huge)) do
        if not obj:GetAttribute("IsDisabled") then
            local d = (obj.Position - hrp.Position).Magnitude
            if d < minDist then minDist = d; nearest = obj end
        end
    end
    if nearest then SnapTo(nearest.CFrame + Vector3.new(0, 2, 0)) end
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
-- ISLAND TELEPORT
-- อ่านชื่อและพิกัดเกาะจาก workspace._WorldOrigin.Locations ของโลกปัจจุบันโดยตรง
-- ทุกเกาะในเกมจึงครบและตรงตามเซิร์ฟเวอร์เสมอ
-- ================================================================
local IslandList = { [1] = {}, [2] = {}, [3] = {} }

-- รายชื่อเกาะของโลกปัจจุบัน (ตัดเกาะ Raid "Island 1..5" ออก)
local function GetIslandList(sea)
    local names, seen = {}, {}
    local locs = GetLocationFolder()
    if locs then
        for _, part in ipairs(locs:GetChildren()) do
            if part:IsA("BasePart") and not string.match(part.Name, "^Island %d+$") and not seen[part.Name] then
                seen[part.Name] = true
                table.insert(names, part.Name)
            end
        end
    end
    table.sort(names)
    sea = sea or GetWorldNum()
    IslandList[sea] = names
    return names
end
GetIslandList()

local function FindIsland(name, sea)
    if not name or name == "" then return nil end
    local locs = GetLocationFolder()
    if locs then
        for _, part in ipairs(locs:GetChildren()) do
            if part:IsA("BasePart") and string.lower(part.Name) == string.lower(name) then
                return part.CFrame + Vector3.new(0, 30, 0)
            end
        end
    end
    return nil
end

-- Teleport ไปเกาะที่เลือก (ใช้ Select_Island + Sea ปัจจุบัน)
local function TeleportIsland(name, sea)
    name = name or _G.SST.Select_Island
    local pos = FindIsland(name, sea)
    if not pos then return false end
    SnapTo(pos)
    return true
end

-- ================================================================
-- RAID
-- ================================================================
local RaidChips = { "Flame", "Ice", "Sand", "Dark", "Light", "Magma", "Quake", "Buddha", "Spider", "Rumble", "Phoenix", "Dough" }
local RaidLobby = {
    [2] = CFrame.new(-6438, 250, -4501),
    [3] = CFrame.new(-5036, 315, -3179),
}

-- ซื้อ Microchip จาก Mysterious Scientist (ใช้ Beli)
local function BuyRaidChip(chip)
    chip = chip or _G.SST.Select_Raid_Chip or "Flame"
    local ok, res = pcall(function()
        return ReplicatedStorage.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", chip, "Beli", nil)
    end)
    return ok, res
end

-- ปุ่มเริ่ม Raid (ปุ่มเขียวในห้อง Raid)
local function GetRaidClickDetector()
    local map = workspace:FindFirstChild("Map")
    if not map then return nil end
    local paths = {
        { "CircleIsland", "RaidSummon2", "Button", "Main", "ClickDetector" },
        { "CircleIsland", "RaidSummon", "Button", "Main", "ClickDetector" },
        { "Boat Castle", "RaidSummon2", "Button", "Main", "ClickDetector" },
        { "Boat Castle", "RaidSummon", "Button", "Main", "ClickDetector" },
    }
    for _, path in ipairs(paths) do
        local obj = map
        for _, n in ipairs(path) do
            obj = obj and obj:FindFirstChild(n)
        end
        if obj and obj:IsA("ClickDetector") then return obj end
    end
    return nil
end

local function StartRaid()
    local cd = GetRaidClickDetector()
    if not cd or not fireclickdetector then return false end
    local ok = pcall(fireclickdetector, cd)
    return ok
end

local function TeleportRaidLobby()
    local pos = RaidLobby[GetWorldNum()]
    if not pos then return false end
    SnapTo(pos)
    return true
end

-- ไปเกาะ Raid ที่ไกลสุดที่โหลดอยู่ (Island 1..5)
local function TeleportRaidIsland()
    local locs = GetLocationFolder()
    if not locs then return false end
    local target
    for i = 5, 1, -1 do
        local p = locs:FindFirstChild("Island " .. i)
        if p and p:IsA("BasePart") then target = p; break end
    end
    if not target then return false end
    SnapTo(target.CFrame + Vector3.new(0, 30, 0))
    return true
end

-- ================================================================
-- AUTO RAID
-- จัดการให้ทุกอย่าง: ซื้อ chip -> ไปห้อง Raid -> กดเริ่ม -> ตีทุกเกาะจนจบ
-- ================================================================
local RaidState = { state = "idle", clearedAt = 0, lastMsg = 0, lastBuy = 0, lastClick = 0, lastIsland = 0, doneAt = 0 }

local function RaidNotify(msg, dur)
    pcall(function()
        if HubUI and HubUI.Notify then HubUI:Notify("Auto Raid", msg, dur or 3) end
    end)
end

-- มี Microchip อยู่ในกระเป๋าหรือมือ
local function HasRaidChip()
    local function scan(container)
        if not container then return false end
        for _, item in ipairs(container:GetChildren()) do
            if string.find(string.lower(tostring(item.Name)), "microchip", 1, true) then return true end
        end
        return false
    end
    local char = LocalPlayer.Character
    return scan(LocalPlayer:FindFirstChild("Backpack")) or scan(char)
end

-- เกาะ Raid ปัจจุบัน = เกาะเลขมากสุดที่อยู่ใกล้ผู้เล่น (Island 1..5)
local function GetRaidIsland()
    local locs = GetLocationFolder()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not locs or not hrp then return nil, 0 end
    for i = 5, 1, -1 do
        local part = locs:FindFirstChild("Island " .. i)
        if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude <= 3500 then
            return part, i
        end
    end
    return nil, 0
end

-- เช็คว่ากำลังอยู่ใน Raid (ใช้ตัวจับเวลาบนจอของเกม)
local function IsInRaid()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local hud = main and main:FindFirstChild("TopHUDList")
    local timer = hud and hud:FindFirstChild("RaidTimer")
    if timer then return timer.Visible == true end
    -- สำรอง: ไม่เจอ GUI ให้ดูจากมอนที่อยู่ใกล้เกาะ Raid
    local part = GetRaidIsland()
    if not part then return false end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, e in ipairs(enemies:GetChildren()) do
            local eHrp = e:FindFirstChild("HumanoidRootPart")
            local eHum = e:FindFirstChild("Humanoid")
            if eHrp and eHum and eHum.Health > 0 and (eHrp.Position - part.Position).Magnitude <= 2500 then
                return true
            end
        end
    end
    return false
end

-- เก็บอาวุธ/chip เข้ากระเป๋าให้มือว่างก่อนกดเริ่ม Raid
local function UnequipAllTools()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum:UnequipTools() end
    end)
end

-- ตีมอนใน Raid ทีละตัว (หาตัวใกล้สุด -> บินไป -> ยิงโจมตีทุกตัวในระยะ)
local function RaidCombatTick(hrp, char)
    local enemies = workspace:FindFirstChild("Enemies")
    local target, best = nil, math.huge
    if enemies then
        for _, e in ipairs(enemies:GetChildren()) do
            local eHrp = e:FindFirstChild("HumanoidRootPart")
            local eHum = e:FindFirstChild("Humanoid")
            if eHrp and eHum and eHum.Health > 0 then
                local d = (eHrp.Position - hrp.Position).Magnitude
                if d < best then best = d; target = e end
            end
        end
    end

    if target then
        RaidState.clearedAt = 0
        _G.HubFarmState = "farm"
        local mHrp = target:FindFirstChild("HumanoidRootPart")
        local mHum = target:FindFirstChild("Humanoid")
        if not mHrp or not mHum then return end
        PosMon = mHrp.CFrame
        Equip(_G.ItemName)
        AutoHaki()
        if best > 8 then
            Tween(mHrp.CFrame * CFrame.new(0, 4, 0))
        end
        if mHum.Health > 0 and best <= 150 then
            local targets = { { target, mHrp } }
            local hitRange = math.max(50, _G.SST.Distance_For_Tp or 150)
            if enemies then
                for _, v in ipairs(enemies:GetChildren()) do
                    if v ~= target then
                        local vHrp = v:FindFirstChild("HumanoidRootPart")
                        local vHum = v:FindFirstChild("Humanoid")
                        if vHrp and vHum and vHum.Health > 0 and (vHrp.Position - mHrp.Position).Magnitude <= hitRange then
                            table.insert(targets, { v, vHrp })
                        end
                    end
                end
            end
            local mainPart = target:FindFirstChild("Head") or mHrp
            local regAtk, regHit = GetAttackRemotes()
            if regAtk then pcall(function() regAtk:FireServer(1) end) end
            if regHit then
                pcall(function() regHit:FireServer(mainPart, targets) end)
                for i = 2, #targets do
                    local e, p = targets[i][1], targets[i][2]
                    local eh = e:FindFirstChild("Head") or p
                    pcall(function() regHit:FireServer(eh, { { e, p } }) end)
                end
            end
            local held = char and char:FindFirstChildOfClass("Tool")
            if held then pcall(function() held:Activate() end) end
        end
        return
    end

    -- ไม่มีมอนเหลือ: รอ wave เพิ่มก่อน แล้วไปเกาะถัดไป
    if RaidState.clearedAt == 0 then RaidState.clearedAt = os.clock() end
    if os.clock() - RaidState.clearedAt < 3 then return end
    local part, idx = nil, 0
    local locs = GetLocationFolder()
    if locs then
        for i = 5, 1, -1 do
            local p = locs:FindFirstChild("Island " .. i)
            if p and p:IsA("BasePart") and (p.Position - hrp.Position).Magnitude <= 5000 then
                part, idx = p, i
                break
            end
        end
    end
    if part then
        RaidState.lastIsland = idx
        local center = part.CFrame + Vector3.new(0, 30, 0)
        if (center.Position - hrp.Position).Magnitude > 80 then
            Tween(center)
        end
    end
end

task.spawn(function()
    while task.wait(0.2) do
        if _G.SST.Auto_Raid then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end

                if IsInRaid() then
                    RaidState.state = "raid"
                    RaidState.lastBuy = 0
                    RaidState.lastClick = 0
                    RaidState.doneAt = 0
                    RaidCombatTick(hrp, char)
                    return
                end

                -- ไม่ได้อยู่ใน Raid
                if RaidState.state == "raid" then
                    -- เพิ่งจบ Raid: รอระบบส่งกลับก่อน
                    RaidState.state = "done"
                    RaidState.doneAt = os.clock()
                    RaidState.clearedAt = 0
                    RaidNotify("จบ Raid แล้ว กำลังเตรียมรอบถัดไป...", 3)
                    return
                end
                if RaidState.doneAt > 0 and os.clock() - RaidState.doneAt < 6 then return end
                RaidState.doneAt = 0

                local world = GetWorldNum()
                if not RaidLobby[world] then
                    if os.clock() - RaidState.lastMsg > 30 then
                        RaidState.lastMsg = os.clock()
                        RaidNotify("Raid มีเฉพาะ Sea 2 และ Sea 3", 4)
                    end
                    return
                end

                -- ไม่มี chip: ซื้อให้อัตโนมัติ
                if not HasRaidChip() then
                    local lvl = 0
                    pcall(function() lvl = LocalPlayer.Data.Level.Value end)
                    if lvl < 1100 then
                        if os.clock() - RaidState.lastMsg > 30 then
                            RaidState.lastMsg = os.clock()
                            RaidNotify("Auto Raid ต้องเลเวล 1100 ขึ้นไป", 4)
                        end
                        return
                    end
                    if os.clock() - RaidState.lastBuy < 20 then return end
                    RaidState.lastBuy = os.clock()
                    RaidState.state = "buy"
                    BuyRaidChip()
                    task.wait(2)
                    if not HasRaidChip() and os.clock() - RaidState.lastMsg > 15 then
                        RaidState.lastMsg = os.clock()
                        RaidNotify("ซื้อ chip ไม่ได้ (Beli คูลดาวน์ 2 ชม. หรือ Beli ไม่พอ)", 4)
                    end
                    return
                end

                -- มี chip: ไปห้อง Raid แล้วกดปุ่มเริ่ม
                local lobby = RaidLobby[world]
                if (hrp.Position - lobby.Position).Magnitude > 40 then
                    RaidState.state = "going"
                    Tween(lobby)
                    return
                end
                RaidState.state = "start"
                UnequipAllTools()
                if os.clock() - RaidState.lastClick < 4 then return end
                RaidState.lastClick = os.clock()
                StartRaid()
            end)
        elseif RaidState.state ~= "idle" then
            RaidState.state = "idle"
            RaidState.clearedAt = 0
            RaidState.doneAt = 0
            PosMon = nil
        end
    end
end)

-- Auto Second Sea Loop (World1, level >= 700)
task.spawn(function()
    local lastTravel = 0
    while task.wait(0.2) do
        if _G.SST.Auto_Second_Sea then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local level = 0
                pcall(function() level = LocalPlayer.Data.Level.Value end)
                if not World1 or level < 700 then return end

                local iceDoor = nil
                pcall(function()
                    iceDoor = workspace.Map.Ice.Door
                end)
                local doorClosed = iceDoor and iceDoor.CanCollide == true and iceDoor.Transparency == 0

                if doorClosed then
                    local c1 = CFrame.new(4849.29883, 5.65138149, 719.611877)
                    if (c1.Position - hrp.Position).Magnitude > 3 then
                        Tween(c1)
                        return
                    end
                    task.wait(1.1)
                    pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective") end)
                    task.wait(0.5)
                    pcall(function()
                        if LocalPlayer.Backpack:FindFirstChild("Key") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                            LocalPlayer.Character.Humanoid:EquipTool(LocalPlayer.Backpack:FindFirstChild("Key"))
                        end
                    end)
                    local c2 = CFrame.new(1347.7124, 37.3751602, -1325.6488)
                    if (c2.Position - hrp.Position).Magnitude > 3 then
                        Tween(c2)
                        return
                    end
                    task.wait(0.5)
                    return
                end

                -- ประตูเปิด: ฟาร์ม Ice Admiral
                local enemies = workspace:FindFirstChild("Enemies")
                local iceAdmiral = nil
                if enemies then
                    for _, v in ipairs(enemies:GetChildren()) do
                        if v.Name == "Ice Admiral" and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                            iceAdmiral = v
                            break
                        end
                    end
                end

                if iceAdmiral then
                    local bHrp = iceAdmiral:FindFirstChild("HumanoidRootPart")
                    local bHum = iceAdmiral:FindFirstChild("Humanoid")
                    if bHrp and bHum and bHum.Health > 0 then
                        _G.HubFarmState = "farm"
                        PosMon = bHrp.CFrame
                        if (bHrp.Position - hrp.Position).Magnitude <= 150 then
                            Equip(_G.ItemName)
                            AutoHaki()
                            local mainPart = iceAdmiral:FindFirstChild("Head") or bHrp
                            local regAtk, regHit = GetAttackRemotes()
                            if regAtk then pcall(function() regAtk:FireServer(1) end) end
                            if regHit then pcall(function() regHit:FireServer(mainPart, { { iceAdmiral, bHrp } }) end) end
                            local held = char and char:FindFirstChildOfClass("Tool")
                            if held then pcall(function() held:Activate() end) end
                        end
                        bHum.WalkSpeed = 0
                        bHrp.CanCollide = false
                        if iceAdmiral:FindFirstChild("Head") then iceAdmiral.Head.CanCollide = false end
                        Tween(bHrp.CFrame * CFrame.new(5, 10, 7))
                    end
                    return
                end

                local rsIce = ReplicatedStorage:FindFirstChild("Ice Admiral")
                if rsIce and rsIce:FindFirstChild("HumanoidRootPart") then
                    Tween(rsIce.HumanoidRootPart.CFrame * CFrame.new(0, 45, 0))
                    return
                end

                if os.clock() - lastTravel > 5 then
                    lastTravel = os.clock()
                    pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelDressrosa") end)
                end
            end)
        end
    end
end)

-- Auto Third Sea Loop (World2, level >= 1500)
task.spawn(function()
    while task.wait(0.2) do
        if _G.SST.Auto_Third_Sea then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local level = 0
                pcall(function() level = LocalPlayer.Data.Level.Value end)
                if not World2 or level < 1500 then return end

                local check = 0
                pcall(function()
                    check = ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Check")
                end)

                if check == 0 then
                    local c = CFrame.new(-1926.3221435547, 12.819851875305, 1738.3092041016)
                    if (c.Position - hrp.Position).Magnitude > 10 then
                        Tween(c)
                        return
                    end
                    task.wait(1.5)
                    pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("ZQuestProgress", "Begin") end)
                    task.wait(1.8)
                    return
                end

                local enemies = workspace:FindFirstChild("Enemies")
                local rip = nil
                if enemies then
                    for _, v in ipairs(enemies:GetChildren()) do
                        if v.Name == "rip_indra" and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                            rip = v
                            break
                        end
                    end
                end

                if rip then
                    local bHrp = rip:FindFirstChild("HumanoidRootPart")
                    local bHum = rip:FindFirstChild("Humanoid")
                    if bHrp and bHum and bHum.Health > 0 then
                        _G.HubFarmState = "farm"
                        PosMon = bHrp.CFrame
                        if (bHrp.Position - hrp.Position).Magnitude <= 150 then
                            Equip(_G.ItemName)
                            AutoHaki()
                            local mainPart = rip:FindFirstChild("Head") or bHrp
                            local regAtk, regHit = GetAttackRemotes()
                            if regAtk then pcall(function() regAtk:FireServer(1) end) end
                            if regHit then pcall(function() regHit:FireServer(mainPart, { { rip, bHrp } }) end) end
                            local held = char and char:FindFirstChildOfClass("Tool")
                            if held then pcall(function() held:Activate() end) end
                        end
                        bHum.WalkSpeed = 0
                        bHrp.CanCollide = false
                        if rip:FindFirstChild("Head") then rip.Head.CanCollide = false end
                        Tween(bHrp.CFrame * CFrame.new(5, 10, 7))
                    end
                    return
                end

                local spawnC = CFrame.new(-26880.93359375, 22.848554611206, 473.18951416016)
                if (spawnC.Position - hrp.Position).Magnitude <= 1000 then
                    Tween(spawnC)
                    return
                end

                pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelZou") end)
            end)
        end
    end
end)

-- Auto Find Sword Loop (farm at selected sword spawn)
task.spawn(function()
    while task.wait(0.2) do
        if _G.SST.Auto_Find_Sword then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if FarmStats.startTime == 0 then FarmStats.startTime = os.clock() end
                local sel = _G.SST.Select_Sword
                local p = SwordSpawnPoints and SwordSpawnPoints[sel]
                if not p then return end

                if (p.Position - hrp.Position).Magnitude > 60 then
                    Tween(p)
                    return
                end

                -- farm nearest enemy at spawn
                local enemies = workspace:FindFirstChild("Enemies")
                local target = nil
                if enemies then
                    for _, v in ipairs(enemies:GetChildren()) do
                        local vHrp = v:FindFirstChild("HumanoidRootPart")
                        local vHum = v:FindFirstChild("Humanoid")
                        if vHrp and vHum and vHum.Health > 0 and (vHrp.Position - hrp.Position).Magnitude <= 300 then
                            target = v
                            break
                        end
                    end
                end
                if not target then return end

                local tHrp = target:FindFirstChild("HumanoidRootPart")
                local tHum = target:FindFirstChild("Humanoid")
                if not tHrp or not tHum or tHum.Health <= 0 then return end
                _G.HubFarmState = "farm"
                PosMon = tHrp.CFrame
                if (tHrp.Position - hrp.Position).Magnitude <= 150 then
                    Equip(_G.ItemName)
                    AutoHaki()
                    local mainPart = target:FindFirstChild("Head") or tHrp
                    local regAtk, regHit = GetAttackRemotes()
                    if regAtk then pcall(function() regAtk:FireServer(1) end) end
                    if regHit then pcall(function() regHit:FireServer(mainPart, { { target, tHrp } }) end) end
                    local held = char and char:FindFirstChildOfClass("Tool")
                    if held then pcall(function() held:Activate() end) end
                end
                tHum.WalkSpeed = 0
                tHrp.CanCollide = false
                if target:FindFirstChild("Head") then target.Head.CanCollide = false end
                Tween(tHrp.CFrame * CFrame.new(0, _G.SST.Pos_Y or 25, 0))
            end)
        end
    end
end)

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
    -- ไม่เจอเรือ: กลับจุดเกิด/จุดกลางเกาะแรกของโลกปัจจุบัน
    local locs = GetLocationFolder()
    if locs then
        for _, part in ipairs(locs:GetChildren()) do
            if part:IsA("BasePart") and not string.match(part.Name, "^Island %d+$") then
                SnapTo(part.CFrame + Vector3.new(0, 30, 0))
                return true
            end
        end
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

return {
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
    RaidChips       = RaidChips,
    GetIslandList   = GetIslandList,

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

    -- Raid actions
    BuyRaidChip        = BuyRaidChip,
    StartRaid          = StartRaid,
    AutoRaidState      = RaidState,
    TeleportRaidLobby  = TeleportRaidLobby,
    TeleportRaidIsland = TeleportRaidIsland,
}
