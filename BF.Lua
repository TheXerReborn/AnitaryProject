--[[
    ╔════════════════════════════════════════════════════════════════╗
    ║                         IDEKHERE HUB                           ║
    ║          Complete Blox Fruits Script Hub (Main Loader)         ║
    ╚════════════════════════════════════════════════════════════════╝

    โครงสร้างไฟล์:
    - Functions.lua : ฟังก์ชันหลัก, ระบบตั้งค่า, ข้อมูลเควส/บอส/วัสดุ/ดาบ และ Loops
    - UI.lua        : ตัว UI Engine (เปลี่ยนไฟล์นี้เมื่อต้องการทำ UI ใหม่)
    - BF.Lua        : ไฟล์หลักที่โหลด Functions + UI แล้วนำมาเชื่อมกัน
]]

local BASE_URL = "https://raw.githubusercontent.com/TheXerReborn/AnitaryProject/refs/heads/main/"

local Core   = loadstring(game:HttpGet(BASE_URL .. "Functions.lua"))()
local Update = loadstring(game:HttpGet(BASE_URL .. "UI.lua"))()

-- Shortcuts
local SS            = Core.SaveSettings
local StopTween     = Core.StopTween
_G.SST_Save         = SS
_G.SST_StopTween    = StopTween
local Hop           = Core.Hop
local Rejoin        = Core.Rejoin
local World1        = Core.World1
local World2        = Core.World2
local World3        = Core.World3
local MatList       = Core.MatList
local BossList      = Core.BossList
local SwordList     = Core.SwordList

-- ค่าที่เคยเลือกไว้ต้องอยู่ในลิสต์ของโลกปัจจุบัน ถ้าไม่ใช่ให้ล้างค่า
local function InList(list, v)
    for _, x in ipairs(list) do
        if x == v then return true end
    end
    return false
end
if not InList(MatList, _G.SST.Select_Materials) then _G.SST.Select_Materials = "" end
if not InList(BossList, _G.SST.Select_Boss) then _G.SST.Select_Boss = "" end
local SpinFruit     = Core.SpinFruit
local SetWalkSpeed  = Core.SetWalkSpeed
local SetJumpPower  = Core.SetJumpPower
_G.FarmStats = Core.FarmStats

-- ================================================================
-- BUILD INTERFACE
-- ================================================================
local HubUI = Update:AddWindow("IDekhere Hub", "", Enum.KeyCode.RightControl)

local DB = HubUI:AddTab("Dashboard", "")
local MS = HubUI:AddTab("Main - Setting", "")
local IE = HubUI:AddTab("Item - Event", "")
local RS = HubUI:AddTab("Race - Sea", "")
local FS = HubUI:AddTab("Fruit - Shop", "")
local TR = HubUI:AddTab("Teleport - Raid", "")
local PM = HubUI:AddTab("Player - Misc", "")

-- ----------------------------------------------------------------
-- TAB 0: DASHBOARD (หน้าแรก)
-- ----------------------------------------------------------------
DB:AddBannerL("IDEKHERE HUB", "Blox Fruits • Live Dashboard")
DB:AddSeperatorL("Player")
local dbPlayer = DB:AddLabelL("Player: --")
local dbExp    = DB:AddProgressL("EXP Progress")
local dbBeli   = DB:AddStatL("Beli (Session)")
local dbRate   = DB:AddStatL("EXP Rate")
local dbQuest  = DB:AddLabelL("Quest: --")

DB:AddSeperatorL("Quick Toggle")
local qLevel = DB:AddToggleL("Auto Farm Level", _G.SST.Auto_Farm_Level, function(vu)
    _G.SST.Auto_Farm_Level = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapBossSpawn() end
end)
local qAttack = DB:AddToggleL("Auto Attack", _G.SST.Auto_Attack, function(vu)
    _G.SST.Auto_Attack = vu
    SS()
end)
local qAura = DB:AddToggleL("Kill Aura", _G.SST.Kill_Aura, function(vu)
    _G.SST.Kill_Aura = vu
    SS()
end)
local qBring = DB:AddToggleL("Bring Mob", _G.SST.Bring_Mob, function(vu)
    _G.SST.Bring_Mob = vu
    SS()
end)
local qChest = DB:AddToggleL("Auto Chest", _G.SST.Auto_Chest, function(vu)
    _G.SST.Auto_Chest = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapChest() end
end)

DB:AddBannerR("FARM STATUS", "Real-time farm monitor")
DB:AddSeperatorR("Status")
local dbState  = DB:AddStatusR("Idle")
local dbActive = DB:AddStatR("Active Features")
local dbKills  = DB:AddStatR("Kills")
local dbTime   = DB:AddStatR("Farm Time")
local dbIsland = DB:AddStatR("Now")
local dbSea    = DB:AddStatR("Sea")

-- ----------------------------------------------------------------
-- TAB 1: MAIN - SETTING
-- ----------------------------------------------------------------
MS:AddSeperatorL("Farm Level")
MS:AddToggleL("Auto Farm Level", _G.SST.Auto_Farm_Level, function(vu)
    _G.SST.Auto_Farm_Level = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapBossSpawn() end
end)

MS:AddSeperatorL("Farm Material")
MS:AddDropdownL("Select Materials", MatList, _G.SST.Select_Materials, function(v)
    _G.SST.Select_Materials = v
    SS()
end)

MS:AddToggleL("Auto Farm Material", _G.SST.Auto_Farm_Material, function(v)
    _G.SST.Auto_Farm_Material = v
    SS()
    if not v then StopTween() end
    if v then
        if not _G.SST.Select_Materials or _G.SST.Select_Materials == "" then
            HubUI:Notify("Auto Farm Material", "กรุณาเลือกวัสดุก่อน (Select Materials)", 3)
        else
            Core.SnapMaterial()
        end
    end
end)

if World1 or World2 then
    MS:AddSeperatorL("Next World Quest")
end

if World1 then
    MS:AddToggleL("Auto Second Sea", _G.SST.Auto_Second_Sea, function(vu)
        _G.SST.Auto_Second_Sea = vu
        SS()
        if not vu then StopTween() end
    end)
elseif World2 then
    MS:AddToggleL("Auto Third Sea", _G.SST.Auto_Third_Sea, function(vu)
        _G.SST.Auto_Third_Sea = vu
        SS()
        if not vu then StopTween() end
    end)
end

-- Bosses List
MS:AddSeperatorL("Boss Hunting")
MS:AddDropdownL("Select Boss", BossList, _G.SST.Select_Boss, function(vu)
    _G.SST.Select_Boss = vu
    SS()
end)

MS:AddToggleL("Auto Farm Boss", _G.SST.Auto_Farm_Boss, function(vu)
    _G.SST.Auto_Farm_Boss = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapBoss() end
end)

MS:AddToggleL("Auto Farm All Boss", _G.SST.Auto_Farm_All_Boss, function(vu)
    _G.SST.Auto_Farm_All_Boss = vu
    SS()
    if not vu then StopTween() end
end)

MS:AddToggleL("Auto Farm All Boss Hop", _G.SST.Auto_Farm_All_Boss_Hop, function(vu)
    _G.SST.Auto_Farm_All_Boss_Hop = vu
    SS()
end)

MS:AddSeperatorL("Quest & Chest")
MS:AddToggleL("Auto Quest", _G.SST.Auto_Quest, function(vu)
    _G.SST.Auto_Quest = vu
    SS()
    if not vu then StopTween() end
end)

MS:AddToggleL("Auto Chest (Beta)", _G.SST.Auto_Chest, function(vu)
    _G.SST.Auto_Chest = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapChest() end
end)

-- Right Column (MS)
MS:AddSeperatorR("Weapon & Attack")
MS:AddDropdownR("Select Weapon Type", {"Melee", "Sword", "Gun", "Blox Fruit"}, _G.SST.Select_Item_Type, function(vu)
    _G.SST.Select_Item_Type = vu
    SS()
end)

MS:AddDropdownR("Attack Speed", {"Fast", "Normal", "Slow"}, _G.SST.Select_Mode_Attack, function(vu)
    _G.SST.Select_Mode_Attack = vu
    SS()
    if vu == "Fast" then _G.SpeedAttack = 0.01
    elseif vu == "Normal" then _G.SpeedAttack = 0.1
    elseif vu == "Slow" then _G.SpeedAttack = 0.25 end
end)

MS:AddToggleR("Auto Attack", _G.SST.Auto_Attack, function(vu)
    _G.SST.Auto_Attack = vu
    SS()
end)

MS:AddSeperatorR("Kill Aura")
MS:AddSliderR("Aura Radius", 30, 500, _G.SST.Kill_Aura_Radius or 150, function(vu)
    _G.SST.Kill_Aura_Radius = vu
    SS()
end)

MS:AddToggleR("Kill Aura", _G.SST.Kill_Aura, function(vu)
    _G.SST.Kill_Aura = vu
    SS()
end)

MS:AddSeperatorR("Mob Bringer")
MS:AddSliderR("Bring Distance", 0, 500, _G.SST.Select_Bring_Distance, function(vu)
    _G.SST.Select_Bring_Distance = vu
    SS()
end)

MS:AddToggleR("Bring Mob", _G.SST.Bring_Mob, function(vu)
    _G.SST.Bring_Mob = vu
    SS()
end)

MS:AddSeperatorR("Tween Settings")
MS:AddSliderR("Tween Speed", 100, 350, _G.SST.Tween_Speed, function(vu)
    _G.SST.Tween_Speed = vu
    SS()
end)

MS:AddSliderR("Distance for TP", 50, 400, _G.SST.Distance_For_Tp, function(vu)
    _G.SST.Distance_For_Tp = vu
    SS()
end)

MS:AddSliderR("Farm Height (Pos Y)", 0, 60, _G.SST.Pos_Y, function(vu)
    _G.SST.Pos_Y = vu
    SS()
end)

MS:AddSeperatorR("Stats Upgrades")
MS:AddMultiDropdownR("Select Stats", {"Melee", "Defense", "Sword", "Gun", "Demon Fruit"}, _G.SST.Select_Stats, function(vu)
    _G.SST.Select_Stats = vu
    SS()
end)

MS:AddSliderR("Points Per Upgrade", 1, 100, _G.SST.Select_Point_Stats, function(vu)
    _G.SST.Select_Point_Stats = vu
    SS()
end)

MS:AddToggleR("Auto Stats", _G.SST.Auto_Stats, function(vu)
    _G.SST.Auto_Stats = vu
    SS()
end)

-- ----------------------------------------------------------------
-- TAB 2: ITEM - EVENT (MELEES & SWORDS)
-- ----------------------------------------------------------------
IE:AddSeperatorL("Fighting Styles (Melee)")
IE:AddToggleL("Auto Superhuman", _G.SST.Auto_Super_Human, function(vu)
    _G.SST.Auto_Super_Human = vu
    SS()
end)

IE:AddToggleL("Auto Death Step", _G.SST.Auto_Death_Step, function(vu)
    _G.SST.Auto_Death_Step = vu
    SS()
end)

IE:AddToggleL("Auto Sharkman Karate", _G.SST.Auto_Shark_Man, function(vu)
    _G.SST.Auto_Shark_Man = vu
    SS()
end)

IE:AddToggleL("Auto Electric Claw", _G.SST.Auto_Electric_Claw, function(vu)
    _G.SST.Auto_Electric_Claw = vu
    SS()
end)

IE:AddToggleL("Auto Dragon Talon", _G.SST.Auto_Dragon_Talon, function(vu)
    _G.SST.Auto_Dragon_Talon = vu
    SS()
end)

IE:AddToggleL("Auto Godhuman", _G.SST.Auto_God_Human, function(vu)
    _G.SST.Auto_God_Human = vu
    SS()
end)

IE:AddSeperatorR("Swords Hunting")
IE:AddDropdownR("Select Sword", SwordList, _G.SST.Select_Sword, function(vu)
    _G.SST.Select_Sword = vu
    SS()
end)

IE:AddToggleR("Auto Get / Farm Sword", _G.SST.Auto_Find_Sword, function(vu)
    _G.SST.Auto_Find_Sword = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapSword() end
end)

-- ----------------------------------------------------------------
-- TAB 3: RACE - SEA
-- ----------------------------------------------------------------
RS:AddSeperatorL("Race Awakening")
RS:AddToggleL("Auto Activate Race V3", _G.SST.Auto_Activate_Race_Ability, function(vu)
    _G.SST.Auto_Activate_Race_Ability = vu
    SS()
end)

RS:AddToggleL("Auto Activate Race V4", _G.SST.Auto_Activate_RaceV4_Ability, function(vu)
    _G.SST.Auto_Activate_RaceV4_Ability = vu
    SS()
end)

-- ----------------------------------------------------------------
-- TAB 4: FRUIT & SHOP
-- ----------------------------------------------------------------
FS:AddSeperatorL("Devil Fruit Actions")
FS:AddButtonL("Random Fruit (Spin)", function()
    SpinFruit()
end)

FS:AddToggleL("Auto Store Fruit", _G.SST.Auto_Store_Fruit, function(vu)
    _G.SST.Auto_Store_Fruit = vu
    SS()
end)


-- ----------------------------------------------------------------
-- TAB: TELEPORT - RAID
-- ----------------------------------------------------------------
TR:AddSeperatorL("Island Teleport")
local islandNames = (Core.GetIslandList and Core.GetIslandList()) or {}
local savedIsland = _G.SST.Select_Island or ""
if not InList(islandNames, savedIsland) then
    savedIsland = ""
    _G.SST.Select_Island = ""
end

TR:AddDropdownL("Select Island", islandNames, savedIsland, function(v)
    _G.SST.Select_Island = v
    SS()
end)

TR:AddButtonL("Teleport to Island", function()
    if Core.TeleportIsland() then
        HubUI:Notify("Teleport", "ไปที่ " .. tostring(_G.SST.Select_Island), 1.8)
    else
        HubUI:Notify("Teleport", "กรุณาเลือกเกาะก่อน (Select Island)", 2.5)
    end
end)

TR:AddButtonL("Return to Boat / Dock", function()
    if Core.ReturnToBoat() then
        HubUI:Notify("Teleport", "กลับเรือ / จุดเกิดแล้ว", 1.8)
    else
        HubUI:Notify("Teleport", "ไม่พบเรือและจุดเกิด", 2.5)
    end
end)

TR:AddSeperatorL("Waypoint")
TR:AddButtonL("Save Waypoint (จุดที่ยืน)", function()
    if Core.SaveWaypoint() then
        HubUI:Notify("Waypoint", "บันทึกจุดนี้แล้ว", 1.8)
    end
end)

TR:AddButtonL("Go to Waypoint", function()
    if not Core.GoWaypoint() then
        HubUI:Notify("Waypoint", "ยังไม่มีจุดที่บันทึกไว้", 2.5)
    end
end)

TR:AddSeperatorL("Quest (ตามเลเวล)")
TR:AddButtonL("Snap จุดเกิดมอน", function()
    if Core.SnapSpawnPoint() then
        HubUI:Notify("Quest", "ไปจุดเกิดมอนของเควสนี้แล้ว", 1.8)
    end
end)

TR:AddButtonL("Snap จุดรับเควส", function()
    if Core.SnapQuestPoint() then
        HubUI:Notify("Quest", "ไปจุดรับเควสแล้ว", 1.8)
    end
end)

TR:AddSeperatorL("Island Farm")
TR:AddToggleL("Auto Chest on Island", _G.SST.Auto_Chest_Island, function(v)
    _G.SST.Auto_Chest_Island = v
    SS()
    if not v then StopTween() end
    if v then
        if not _G.SST.Select_Island or _G.SST.Select_Island == "" then
            HubUI:Notify("Auto Chest on Island", "กรุณาเลือกเกาะก่อน (Select Island)", 3)
        else
            Core.TeleportIsland()
        end
    end
end)

TR:AddSeperatorR("Raid")
local raidChips = Core.RaidChips or { "Flame", "Ice", "Sand", "Dark", "Light", "Magma", "Quake", "Buddha", "Spider", "Rumble", "Phoenix", "Dough" }
local savedChip = _G.SST.Select_Raid_Chip or "Flame"
if not InList(raidChips, savedChip) then
    savedChip = "Flame"
    _G.SST.Select_Raid_Chip = savedChip
end

TR:AddToggleR("Auto Raid", _G.SST.Auto_Raid, function(v)
    _G.SST.Auto_Raid = v
    SS()
    if not v then StopTween() end
    if v and World1 then
        HubUI:Notify("Auto Raid", "Raid มีเฉพาะ Sea 2 และ Sea 3", 3)
    end
end)

TR:AddDropdownR("Select Raid Chip", raidChips, savedChip, function(v)
    _G.SST.Select_Raid_Chip = v
    SS()
end)

TR:AddButtonR("Buy Raid Chip (Beli)", function()
    local ok, res = Core.BuyRaidChip()
    if ok then
        HubUI:Notify("Raid", "ส่งคำสั่งซื้อไมโครชิป " .. tostring(_G.SST.Select_Raid_Chip) .. " แล้ว (ต้องเลเวล 1100+)", 3)
    else
        HubUI:Notify("Raid", "ซื้อไมโครชิปไม่สำเร็จ", 2.5)
    end
end)

TR:AddButtonR("Teleport to Raid Lobby", function()
    if Core.TeleportRaidLobby() then
        HubUI:Notify("Raid", "ไปห้อง Raid แล้ว", 1.8)
    else
        HubUI:Notify("Raid", "ไม่มีห้อง Raid ใน Sea นี้ (Sea 2 หรือ Sea 3 เท่านั้น)", 3)
    end
end)

TR:AddButtonR("Teleport to Raid Island", function()
    if Core.TeleportRaidIsland() then
        HubUI:Notify("Raid", "ไปเกาะ Raid แล้ว", 1.8)
    else
        HubUI:Notify("Raid", "ไม่ได้อยู่ใน Raid หรือยังไม่พบเกาะ Raid", 2.5)
    end
end)

TR:AddButtonR("Start Raid", function()
    if Core.StartRaid() then
        HubUI:Notify("Raid", "กดปุ่มเริ่ม Raid แล้ว (ต้องมี Chip และยืนในห้อง)", 3)
    else
        HubUI:Notify("Raid", "ไม่พบปุ่มเริ่ม Raid", 2.5)
    end
end)

-- ----------------------------------------------------------------
-- TAB 5: PLAYER - MISC
-- ----------------------------------------------------------------
PM:AddSeperatorL("Player Modifications")
local savedWalk = _G.SST.Walk_Speed or 16
local savedJump = _G.SST.Jump_Power or 50
SetWalkSpeed(savedWalk)
SetJumpPower(savedJump)

if _G.SST.Select_Mode_Attack == "Fast" then _G.SpeedAttack = 0.01
elseif _G.SST.Select_Mode_Attack == "Normal" then _G.SpeedAttack = 0.1
elseif _G.SST.Select_Mode_Attack == "Slow" then _G.SpeedAttack = 0.25 end

-- Fast Attack Hotkey (F): เปิด/ปิดโจมตีเร็วมากชั่วคราว โดยไม่ต้องเปิด Auto Attack
local UIS = game:GetService("UserInputService")
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then
        _G.SST.Add_Attack_Manual = not _G.SST.Add_Attack_Manual
    end
end)

PM:AddSliderL("WalkSpeed", 16, 250, savedWalk, function(v)
    _G.SST.Walk_Speed = v
    SS()
    SetWalkSpeed(v)
end)

PM:AddSliderL("JumpPower", 50, 300, savedJump, function(v)
    _G.SST.Jump_Power = v
    SS()
    SetJumpPower(v)
end)

PM:AddToggleL("Auto Buso Haki", _G.SST.Auto_Buso, function(v)
    _G.SST.Auto_Buso = v
    SS()
end)

PM:AddToggleL("Auto Observation Haki", _G.SST.Auto_Ken, function(v)
    _G.SST.Auto_Ken = v
    SS()
end)

PM:AddSeperatorR("Server Utilities")
PM:AddButtonR("Server Hop", function() Hop() end)
PM:AddButtonR("Rejoin Current Server", function() Rejoin() end)
PM:AddButtonR("Reset Settings", function()
    if Core.ResetSettings then Core.ResetSettings() end
    HubUI:SetSize(600, 400)
    HubUI:SetTransparency(0)
    HubUI:SetMinimizeMode("Mini")
    HubUI:Notify("Settings", "รีเซ็ตการตั้งค่ากลับเป็นค่าเริ่มต้นแล้ว", 2.5)
end)

-- ----------------------------------------------------------------
-- TAB 6 (SECRET): BETA FUNCTION & UI CUSTOMIZATION
-- คลิกชื่อ "IDekhere Hub" ด้านบนซ้าย 5 ครั้ง แล้วใส่รหัสผ่าน (ค่าเริ่มต้น: 1234)
-- ----------------------------------------------------------------
local SC = HubUI:AddSecretTab("Secret", "1234")

SC:AddSeperatorL("Beta Function")
SC:AddToggleL("Auto Farm Money (Beta)", _G.SST.Auto_Farm_Money, function(v)
    _G.SST.Auto_Farm_Money = v
    SS()
end)

SC:AddToggleL("Auto Random Fruit (Beta)", _G.SST.Auto_Random_Fruit, function(v)
    _G.SST.Auto_Random_Fruit = v
    SS()
end)

SC:AddToggleL("Disable Notifications (Beta)", _G.SST.Disible_Notifications, function(v)
    _G.SST.Disible_Notifications = v
    SS()
end)

SC:AddSeperatorR("UI Customization")
local AccentColors = {
    ["Cyan"]   = Color3.fromRGB(0, 255, 255),
    ["Purple"] = Color3.fromRGB(175, 110, 255),
    ["Green"]  = Color3.fromRGB(52, 199, 89),
    ["Gold"]   = Color3.fromRGB(255, 204, 0),
    ["Red"]    = Color3.fromRGB(255, 85, 85),
}

local savedAccent = _G.SST.UI_Accent or "Cyan"
local savedMinMode = _G.SST.UI_Minimize_Mode or "Mini"
local uiWidth = _G.SST.UI_Width or 600
local uiHeight = _G.SST.UI_Height or 400
local savedTrans = _G.SST.UI_Transparency or 0

-- โหลดค่าการปรับแต่ง UI ที่เคยบันทึกไว้
if AccentColors[savedAccent] then HubUI:SetAccentColor(AccentColors[savedAccent]) end
HubUI:SetMinimizeMode(savedMinMode)
HubUI:SetSize(uiWidth, uiHeight)
HubUI:SetTransparency(savedTrans)

SC:AddDropdownR("Accent Color", {"Cyan", "Purple", "Green", "Gold", "Red"}, savedAccent, function(choice)
    if AccentColors[choice] then
        _G.SST.UI_Accent = choice
        SS()
        HubUI:SetAccentColor(AccentColors[choice])
        HubUI:Notify("UI Theme", "เปลี่ยนสีเป็น " .. choice, 1.8)
    end
end)

SC:AddDropdownR("Minimize Mode", {"Mini", "Dynamic Island"}, savedMinMode, function(mode)
    _G.SST.UI_Minimize_Mode = mode
    SS()
    HubUI:SetMinimizeMode(mode)
    HubUI:Notify("Minimize Mode", "ตั้งเป็นโหมด " .. mode, 1.8)
end)

SC:AddSliderR("UI Width", 420, 900, uiWidth, function(v)
    uiWidth = v
    _G.SST.UI_Width = v
    SS()
    HubUI:SetSize(uiWidth, uiHeight)
end)

SC:AddSliderR("UI Height", 280, 650, uiHeight, function(v)
    uiHeight = v
    _G.SST.UI_Height = v
    SS()
    HubUI:SetSize(uiWidth, uiHeight)
end)

SC:AddSliderR("Window Transparency (%)", 0, 50, savedTrans, function(v)
    _G.SST.UI_Transparency = v
    SS()
    HubUI:SetTransparency(v)
end)

SC:AddButtonR("Reset UI Position", function()
    HubUI:ResetPosition()
    HubUI:Notify("UI", "รีเซ็ตตำแหน่งหน้าต่างแล้ว", 1.8)
end)

SC:AddButtonR("Lock Secret Tab", function()
    HubUI:LockSecretTab()
    HubUI:Notify("Secret Tab", "ล็อกแท็บลับเรียบร้อย", 1.8)
end)

-- อัปเดตสถานะบน Dynamic Island แบบสดๆ (โชว์งานที่ทำ + เวลาฟาร์ม + จำนวนมอนที่ตาย)
local function FormatFarmTime(sec)
    sec = math.floor(sec or 0)
    return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end

local function FormatShort(n)
    n = math.floor(n or 0)
    if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
    if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(n)
end

-- ตัวนับรายได้ต่อชั่วโมงสำหรับ Dashboard
local sessionStart = os.clock()
local lastBeli, lastExp = nil, nil
local totalBeliGain, totalExpGain = 0, 0

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local Stats = Core.FarmStats or { startTime = 0, kills = 0 }
            local active = nil
            if _G.SST.Auto_Farm_Level then
                active = "Farm Lv " .. tostring(game:GetService("Players").LocalPlayer.Data.Level.Value)
            elseif _G.SST.Auto_Farm_Material then
                active = "Farm Mat"
            elseif _G.SST.Auto_Farm_Boss or _G.SST.Auto_Farm_All_Boss then
                active = "Farm Boss"
            elseif _G.SST.Auto_Chest_Island then
                active = "Chest Island"
            elseif _G.SST.Auto_Chest then
                active = "Auto Chest"
            elseif _G.SST.Auto_Raid then
                active = "Auto Raid"
            elseif _G.SST.Auto_Second_Sea then
                active = "Second Sea"
            elseif _G.SST.Auto_Third_Sea then
                active = "Third Sea"
            elseif _G.SST.Auto_Find_Sword then
                active = "Find Sword"
            elseif _G.SST.Auto_Farm_Money then
                active = "Farm Money"
            elseif _G.SST.Auto_Collect_Fruit then
                active = "Collect Fruit"
            end
            if active then
                if Stats.startTime == 0 then Stats.startTime = os.clock() end
                HubUI:SetIslandStatus(active .. " • " .. FormatFarmTime(os.clock() - Stats.startTime) .. " • " .. tostring(Stats.kills) .. " K")
            else
                Stats.startTime = 0
                Stats.kills = 0
                HubUI:SetIslandStatus("")
            end

            -- อัปเดตหน้า Dashboard
            local plr = game:GetService("Players").LocalPlayer
            dbPlayer:Set("Player: " .. tostring(plr.Name))
            local data = plr.Data
            local lv = data.Level.Value
            local exp = data.Exp.Value
            local need = math.max(1, math.ceil(2 * (lv ^ 2.3) + 84))
            local pct = math.floor(math.clamp(exp / need, 0, 1) * 100)
            dbExp:Set(pct, "Lv " .. tostring(lv) .. " • " .. tostring(pct) .. "%")
            -- Stat Tracker: Beli และ EXP ที่ได้ต่อชั่วโมง
            local beli = 0
            pcall(function() beli = data.Beli.Value end)
            if lastBeli then totalBeliGain = totalBeliGain + math.max(0, beli - lastBeli) end
            if lastExp then
                local dExp = exp - lastExp
                if dExp >= 0 then totalExpGain = totalExpGain + dExp end
            end
            lastBeli, lastExp = beli, exp
            local hours = math.max((os.clock() - sessionStart) / 3600, 1 / 3600)
            dbBeli:Set(FormatShort(beli) .. "  (+" .. FormatShort(math.floor(totalBeliGain / hours)) .. " /h)")
            dbRate:Set("+" .. FormatShort(math.floor(totalExpGain / hours)) .. " EXP /h")
            -- Sync ปุ่ม Quick Toggle ให้ตรงกับค่าจริง
            qLevel:Set(_G.SST.Auto_Farm_Level)
            qAttack:Set(_G.SST.Auto_Attack)
            qAura:Set(_G.SST.Kill_Aura)
            qBring:Set(_G.SST.Bring_Mob)
            qChest:Set(_G.SST.Auto_Chest)
            local q = _G.CurrentQuest
            dbQuest:Set("Quest: " .. ((q and q.Mon) and (tostring(q.Mon) .. " (Q" .. tostring(q.Level or "-") .. ")") or "--"))
            dbSea:Set(World2 and "Second Sea" or (World3 and "Third Sea" or "First Sea"))
            local n = 0
            for _, k in ipairs({ "Auto_Farm_Level", "Auto_Farm_Material", "Auto_Farm_Boss", "Auto_Farm_All_Boss", "Auto_Second_Sea", "Auto_Third_Sea", "Auto_Find_Sword", "Auto_Farm_Money", "Auto_Chest", "Auto_Chest_Island", "Auto_Collect_Fruit", "Auto_Raid", "Auto_Attack", "Kill_Aura", "Auto_Quest" }) do
                if _G.SST[k] then n = n + 1 end
            end
            dbActive:Set(tostring(n) .. " Active")
            dbState:Set((n > 0 and (_G.HubFarmState == "wait" and "Waiting" or "Farming") or "Idle"), n > 0)
            dbKills:Set(tostring(Stats.kills or 0))
            local ft = 0
            if Stats.startTime and Stats.startTime > 0 then ft = math.max(0, os.clock() - Stats.startTime) end
            dbTime:Set(FormatFarmTime(ft))
            dbIsland:Set(tostring(active or "Idle"))
        end)
    end
end)

HubUI:Notify("IDekhere Hub", "โหลดสคริปต์สำเร็จ พร้อมใช้งาน!", 3)
print("[IDekhere Hub] โหลดสคริปต์สำเร็จ 100% พร้อมใช้งาน!")
