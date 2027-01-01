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
local MatList       = Core.MatList
local BossList      = Core.BossList
local SwordList     = Core.SwordList
local SpinFruit     = Core.SpinFruit
local SetWalkSpeed  = Core.SetWalkSpeed
local SetJumpPower  = Core.SetJumpPower
local Old           = Core.Old

-- ================================================================
-- BUILD INTERFACE
-- ================================================================
local HubUI = Update:AddWindow("IDekhere Hub", "", Enum.KeyCode.RightControl)

local MS = HubUI:AddTab("Main - Setting", "")
local IE = HubUI:AddTab("Item - Event", "")
local RS = HubUI:AddTab("Race - Sea", "")
local TR = HubUI:AddTab("Teleport", "")
local FS = HubUI:AddTab("Fruit - Shop", "")
local PM = HubUI:AddTab("Player - Misc", "")

-- ----------------------------------------------------------------
-- TAB 1: MAIN - SETTING
-- ----------------------------------------------------------------
MS:AddSeperatorL("Info")
MS:AddLabelL("Welcome To IDekhere Hub")
MS:AddLabelL("Game: Blox Fruits")
MS:AddLabelL("Date: " .. os.date("%d %B %Y"))
MS:AddLineL()

MS:AddSeperatorL("Farm Level")
MS:AddToggleL("Auto Farm Level", _G.SST.Auto_Farm_Level, function(vu)
    _G.SST.Auto_Farm_Level = vu
    SS()
    if not vu then StopTween() end
    if vu then Core.SnapBossSpawn() end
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

MS:AddToggleR("Gun Attack", _G.SST.Gun_Attack, function(vu)
    _G.SST.Gun_Attack = vu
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
-- TAB 3.5: TELEPORT (ISLAND / WAYPOINT / FARM)
-- ----------------------------------------------------------------
local currentSea = World2 and 2 or (World3 and 3 or 1)
local IslandList = Core.IslandList[currentSea] or {}

-- คอลัมน์ซ้าย: เกาะ + เควส
TR:AddSeperatorL("Island Teleport")
TR:AddDropdownL("Select Island", IslandList, _G.SST.Select_Island, function(v)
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

TR:AddToggleL("Auto Collect Fruit", _G.SST.Auto_Collect_Fruit, function(v)
    _G.SST.Auto_Collect_Fruit = v
    SS()
    if not v then StopTween() end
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

-- คอลัมน์ขวา: waypoint + ย้ายโลก + จุดพิเศษ + ผลไม้
TR:AddSeperatorR("Waypoint")
TR:AddButtonR("Save Waypoint (จุดที่ยืน)", function()
    if Core.SaveWaypoint() then
        HubUI:Notify("Waypoint", "บันทึกจุดนี้แล้ว", 1.8)
    end
end)

TR:AddButtonR("Go to Waypoint", function()
    if not Core.GoWaypoint() then
        HubUI:Notify("Waypoint", "ยังไม่มีจุดที่บันทึกไว้", 2.5)
    end
end)

TR:AddSeperatorR("Teleport World")
TR:AddButtonR("World 1", function() Old.TravelWorld(1) end)
TR:AddButtonR("World 2", function() Old.TravelWorld(2) end)
TR:AddButtonR("World 3", function() Old.TravelWorld(3) end)

TR:AddSeperatorR("Special TP")
TR:AddButtonR("TP To Lab", function() Old.TpLab() end)
TR:AddButtonR("TP To Awaken Room", function() Old.TpAwakenRoom() end)
TR:AddButtonR("TP To Next Island", function() Old.TpNextIsland() end)

TR:AddSeperatorR("Fruit Spawn")
TR:AddToggleR("TP To Fruit Spawn", _G.SST.Tp_Fruit_Spawn, function(v)
    _G.SST.Tp_Fruit_Spawn = v
    SS()
    if not v then StopTween() end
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

-- ร้านค้า (โค้ดเก่า ReBornXer Hub): บันทึกผ่าน CommF_
local function ShopBuy(label, ...)
    local args = table.pack(...)
    return function()
        Old.CommF(table.unpack(args, 1, args.n))
        HubUI:Notify("Shop", "ส่งคำขอซื้อ: " .. label, 1.5)
    end
end

-- คอลัมน์ซ้าย: สายต่อสู้ + ดาบ
FS:AddSeperatorL("Fighting Style")
FS:AddButtonL("Buy Black Leg", ShopBuy("Black Leg", "BuyBlackLeg"))
FS:AddButtonL("Buy Electro", ShopBuy("Electro", "BuyElectro"))
FS:AddButtonL("Buy Fishman Karate", ShopBuy("Fishman Karate", "BuyFishmanKarate"))
FS:AddButtonL("Buy Dragon Claw", function()
    Old.CommF("BlackbeardReward", "DragonClaw", "1")
    Old.CommF("BlackbeardReward", "DragonClaw", "2")
    HubUI:Notify("Shop", "ส่งคำขอซื้อ: Dragon Claw", 1.5)
end)
FS:AddButtonL("Buy Superhuman", ShopBuy("Superhuman", "BuySuperhuman"))
FS:AddButtonL("Buy Death Step", ShopBuy("Death Step", "BuyDeathStep"))
FS:AddButtonL("Buy Sharkman Karate", function()
    Old.CommF("BuySharkmanKarate", true)
    Old.CommF("BuySharkmanKarate")
    HubUI:Notify("Shop", "ส่งคำขอซื้อ: Sharkman Karate", 1.5)
end)
FS:AddButtonL("Buy Electric Claw", ShopBuy("Electric Claw", "BuyElectricClaw"))
FS:AddButtonL("Buy Dragon Talon", ShopBuy("Dragon Talon", "BuyDragonTalon"))
FS:AddButtonL("Buy God Human", ShopBuy("God Human", "BuyGodhuman"))

FS:AddSeperatorL("Sword")
FS:AddButtonL("Cutlass", ShopBuy("Cutlass", "BuyItem", "Cutlass"))
FS:AddButtonL("Katana", ShopBuy("Katana", "BuyItem", "Katana"))
FS:AddButtonL("Iron Mace", ShopBuy("Iron Mace", "BuyItem", "Iron Mace"))
FS:AddButtonL("Duel Katana", ShopBuy("Duel Katana", "BuyItem", "Duel Katana"))
FS:AddButtonL("Triple Katana", ShopBuy("Triple Katana", "BuyItem", "Triple Katana"))
FS:AddButtonL("Pipe", ShopBuy("Pipe", "BuyItem", "Pipe"))
FS:AddButtonL("Dual-Headed Blade", ShopBuy("Dual-Headed Blade", "BuyItem", "Dual-Headed Blade"))
FS:AddButtonL("Bisento", ShopBuy("Bisento", "BuyItem", "Bisento"))
FS:AddButtonL("Soul Cane", ShopBuy("Soul Cane", "BuyItem", "Soul Cane"))

-- คอลัมน์ขวา: Haki + เครื่องประดับ + ปืน + Fragment/Race
FS:AddSeperatorR("Abilities")
FS:AddButtonR("Buy Geppo", ShopBuy("Geppo", "BuyHaki", "Geppo"))
FS:AddButtonR("Buy Buso Haki", ShopBuy("Buso Haki", "BuyHaki", "Buso"))
FS:AddButtonR("Buy Soru", ShopBuy("Soru", "BuyHaki", "Soru"))
FS:AddButtonR("Buy Observation (Ken) Haki", ShopBuy("Ken Haki", "KenTalk", "Buy"))

FS:AddSeperatorR("Accessory")
FS:AddButtonR("Tomoe Ring", ShopBuy("Tomoe Ring", "BuyItem", "Tomoe Ring"))
FS:AddButtonR("Black Cape", ShopBuy("Black Cape", "BuyItem", "Black Cape"))
FS:AddButtonR("Swordsman Hat", ShopBuy("Swordsman Hat", "BuyItem", "Swordsman Hat"))

FS:AddSeperatorR("Gun")
FS:AddButtonR("Slingshot", ShopBuy("Slingshot", "BuyItem", "Slingshot"))
FS:AddButtonR("Musket", ShopBuy("Musket", "BuyItem", "Musket"))
FS:AddButtonR("Flintlock", ShopBuy("Flintlock", "BuyItem", "Flintlock"))
FS:AddButtonR("Refined Flintlock", ShopBuy("Refined Flintlock", "BuyItem", "Refined Flintlock"))
FS:AddButtonR("Cannon", ShopBuy("Cannon", "BuyItem", "Cannon"))
FS:AddButtonR("Kabucha", function()
    Old.CommF("BlackbeardReward", "Slingshot", "1")
    Old.CommF("BlackbeardReward", "Slingshot", "2")
    HubUI:Notify("Shop", "ส่งคำขอซื้อ: Kabucha", 1.5)
end)

FS:AddSeperatorR("Fragments & Race")
FS:AddButtonR("Buy Refund Stat", function()
    Old.CommF("BlackbeardReward", "Refund", "1")
    Old.CommF("BlackbeardReward", "Refund", "2")
    HubUI:Notify("Shop", "ส่งคำขอ: Refund Stat", 1.5)
end)
FS:AddButtonR("Buy Random Race", ShopBuy("Random Race", "BlackbeardReward", "Reroll", "2"))
FS:AddButtonR("Ghoul", function()
    Old.CommF("Ectoplasm", "Change", 4)
    Old.CommF("Ectoplasm", "BuyCheck", 4)
    HubUI:Notify("Shop", "ส่งคำขอ: Ghoul", 1.5)
end)
FS:AddButtonR("Cyborg", ShopBuy("Cyborg", "CyborgTrainer", "Buy"))
FS:AddButtonR("Buy Surprise (Bones)", ShopBuy("Surprise (Bones)", "Bones", "Buy", 1, 1))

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

-- ================================================================
-- ฟีเจอร์จากโค้ดเก่า (ReBornXer Hub / BFTest)
-- ================================================================
-- คอลัมน์ซ้าย: Graphic + Player Tools
PM:AddSeperatorL("Graphic (Old)")
PM:AddToggleL("Remove Effect", _G.SST.Remove_Effect, function(v)
    _G.SST.Remove_Effect = v
    SS()
end)
PM:AddToggleL("Black Screen", _G.SST.Black_Screen, function(v)
    _G.SST.Black_Screen = v
    SS()
    Old.ApplyBlackScreen(v)
end)
PM:AddToggleL("Full Bright Mode", _G.SST.Full_Bright, function(v)
    _G.SST.Full_Bright = v
    SS()
    Old.ApplyFullBright(v)
end)
PM:AddToggleL("Remove Fog", _G.SST.Remove_Fog, function(v)
    _G.SST.Remove_Fog = v
    SS()
end)
PM:AddToggleL("Walk in Water", _G.SST.Walk_Water, function(v)
    _G.SST.Walk_Water = v
    SS()
    Old.SetWalkWater(v)
end)
PM:AddButtonL("FPS Boost", function()
    Old.FPSBoost()
    HubUI:Notify("FPS Boost", "ลดกราฟิกเพื่อเพิ่ม FPS แล้ว", 1.8)
end)
PM:AddToggleL("Unlock FPS", _G.SST.Unlock_FPS, function(v)
    _G.SST.Unlock_FPS = v
    SS()
end)
PM:AddSliderL("FPS Cap", 0, 240, _G.SST.FPS_Cap or 60, function(v)
    _G.SST.FPS_Cap = v
    SS()
end)
PM:AddButtonL("Max Zoom", function()
    Old.MaxZoom()
    HubUI:Notify("Zoom", "ตั้งระยะซูมสูงสุดแล้ว", 1.5)
end)

PM:AddSeperatorR("Player Tools (Old)")
PM:AddToggleR("Fly (WASD / Space ขึ้น)", _G.SST.Fly, function(v)
    _G.SST.Fly = v
    SS()
end)
PM:AddToggleR("Highlight Mode (ซ่อน HUD)", _G.SST.Highlight_Mode, function(v)
    _G.SST.Highlight_Mode = v
    SS()
    Old.ApplyHighlightMode(v)
end)
PM:AddButtonR("Invisible", function()
    Old.Invisible()
    HubUI:Notify("Invisible", "ลบ LowerTorso แล้ว (เหมือนโค้ดเก่า)", 1.8)
end)
PM:AddButtonR("Click TP Tool", function()
    Old.ClickTPTool()
    HubUI:Notify("Click TP", "เพิ่ม Tool \"Click To Tp\" ในกระเป๋าแล้ว", 1.8)
end)
PM:AddButtonR("Remove Rocks", function()
    Old.RemoveRocks()
    HubUI:Notify("Remove Rocks", "ลบ Rocks แล้ว (ถ้ามี)", 1.5)
end)

-- คอลัมน์ขวา: Open UI + Team/Haki + Codes + Server
PM:AddSeperatorR("Open UI (Old)")
PM:AddButtonR("Open Devil Shop", function() Old.OpenUI("DevilShop") end)
PM:AddButtonR("Open Inventory", function() Old.OpenUI("Inventory") end)
PM:AddButtonR("Open Inventory Fruit", function() Old.OpenUI("FruitInventory") end)
PM:AddButtonR("Open Colors Haki", function() Old.OpenUI("Colors") end)
PM:AddButtonR("Open Upgrade Item Gun", function() Old.OpenUI("Craft") end)
PM:AddButtonR("Open Party Shop", function() Old.OpenUI("PartyShop") end)

PM:AddSeperatorR("Team & Haki State (Old)")
PM:AddButtonR("Join Pirates Team", function()
    Old.CommF("SetTeam", "Pirates")
    HubUI:Notify("Team", "ส่งคำขอเข้าทีม Pirates", 1.5)
end)
PM:AddButtonR("Join Marines Team", function()
    Old.CommF("SetTeam", "Marines")
    HubUI:Notify("Team", "ส่งคำขอเข้าทีม Marines", 1.5)
end)
PM:AddDropdownR("Select Haki State", {"State 0", "State 1", "State 2", "State 3", "State 4", "State 5"}, _G.SST.Select_Haki_State, function(v)
    _G.SST.Select_Haki_State = v
    SS()
end)
PM:AddButtonR("Change Buso Haki State", function()
    local stage = tonumber(string.match(tostring(_G.SST.Select_Haki_State or ""), "%d+%")) or 0
    Old.CommF("ChangeBusoStage", stage)
    HubUI:Notify("Haki", "เปลี่ยน Buso เป็น State " .. stage, 1.5)
end)

PM:AddSeperatorR("Codes (Old)")
PM:AddButtonR("Redeem All Codes", function()
    Old.RedeemAllCodes()
    HubUI:Notify("Codes", "ส่งโค้ดทั้งหมดแล้ว", 2)
end)
PM:AddDropdownR("Select Code", Old.CODE_LIST, _G.SST.Select_Code, function(v)
    _G.SST.Select_Code = v
    SS()
end)
PM:AddButtonR("Redeem Code", function()
    if _G.SST.Select_Code and _G.SST.Select_Code ~= "" then
        Old.RedeemCode(_G.SST.Select_Code)
        HubUI:Notify("Codes", "ส่งโค้ด: " .. tostring(_G.SST.Select_Code), 1.8)
    else
        HubUI:Notify("Codes", "กรุณาเลือกโค้ดก่อน", 2)
    end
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
-- Auto Farm Material (Beta): ย้ายมาไว้ในแท็บ Secret
SC:AddDropdownL("Select Materials", MatList, _G.SST.Select_Materials, function(v)
    _G.SST.Select_Materials = v
    SS()
end)

SC:AddToggleL("Auto Farm Material (Beta)", _G.SST.Auto_Farm_Material, function(v)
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
        end)
    end
end)

HubUI:Notify("IDekhere Hub", "โหลดสคริปต์สำเร็จ พร้อมใช้งาน!", 3)
print("[IDekhere Hub] โหลดสคริปต์สำเร็จ 100% พร้อมใช้งาน!")
