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
local PM = HubUI:AddTab("Player - Misc", "")

-- ----------------------------------------------------------------
-- TAB 0: DASHBOARD (หน้าแรก)
-- ----------------------------------------------------------------
DB:AddSeperatorL("Player")
local dbPlayer = DB:AddLabelL("Player: --")
local dbLevel  = DB:AddLabelL("Level: --")
local dbExp    = DB:AddLabelL("EXP: --")
local dbQuest  = DB:AddLabelL("Quest: --")
local dbSea    = DB:AddLabelL("Sea: --")

DB:AddSeperatorR("Farm Status")
local dbState  = DB:AddLabelR("State: Idle")
local dbActive = DB:AddLabelR("Active: 0")
local dbKills  = DB:AddLabelR("Kills: 0")
local dbTime   = DB:AddLabelR("Farm Time: 00:00")
local dbIsland = DB:AddLabelR("Island: --")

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
SC:AddToggleL("Auto Chest (Beta)", _G.SST.Auto_Chest, function(v)
    _G.SST.Auto_Chest = v
    SS()
    if not v then StopTween() end
    if v then Core.SnapChest() end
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
            dbLevel:Set("Level: " .. tostring(lv))
            dbExp:Set("EXP: " .. tostring(exp) .. " / " .. tostring(need) .. " (" .. pct .. "%)")
            local q = _G.CurrentQuest
            dbQuest:Set("Quest: " .. ((q and q.Mon) and (tostring(q.Mon) .. " (Q" .. tostring(q.Level or "-") .. ")") or "--"))
            dbSea:Set("Sea: " .. (World2 and "Second Sea" or (World3 and "Third Sea" or "First Sea")))
            local n = 0
            for _, k in ipairs({ "Auto_Farm_Level", "Auto_Farm_Material", "Auto_Farm_Boss", "Auto_Farm_All_Boss", "Auto_Chest", "Auto_Chest_Island", "Auto_Collect_Fruit", "Auto_Attack" }) do
                if _G.SST[k] then n = n + 1 end
            end
            dbActive:Set("Active: " .. tostring(n))
            dbState:Set("State: " .. (n > 0 and (_G.HubFarmState == "wait" and "Waiting" or "Farming") or "Idle"))
            dbKills:Set("Kills: " .. tostring(Stats.kills or 0))
            local ft = 0
            if Stats.startTime and Stats.startTime > 0 then ft = math.max(0, os.clock() - Stats.startTime) end
            dbTime:Set("Farm Time: " .. FormatFarmTime(ft))
            dbIsland:Set("Now: " .. tostring(active or "Idle"))
        end)
    end
end)

HubUI:Notify("IDekhere Hub", "โหลดสคริปต์สำเร็จ พร้อมใช้งาน!", 3)
print("[IDekhere Hub] โหลดสคริปต์สำเร็จ 100% พร้อมใช้งาน!")
