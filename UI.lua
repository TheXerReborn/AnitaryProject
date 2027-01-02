--[[
    ╔════════════════════════════════════════════════════════════════╗
    ║                    IDEKHERE HUB - UI ENGINE                    ║
    ║                 macOS Theme UI Library (Standalone)            ║
    ╚════════════════════════════════════════════════════════════════╝
]]

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")

-- ================================================================
-- [PART 7] UI ENGINE (macOS THEME)
-- ================================================================
local oldGui = CoreGui:FindFirstChild("IDekhere Hub")
if oldGui then oldGui:Destroy() end

local Update = {}

function Update:AddWindow(hubName, logo, keybind)
    local keybind = keybind or Enum.KeyCode.RightControl

    local IDekhere_Hub = Instance.new("ScreenGui")
    IDekhere_Hub.Name = "IDekhere Hub"
    IDekhere_Hub.Parent = CoreGui
    IDekhere_Hub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    IDekhere_Hub.IgnoreGuiInset = true

    local Main = Instance.new("Frame")
    local WindowStrokemain = Instance.new("UIStroke")
    Main.Name = "Main"
    Main.Parent = IDekhere_Hub
    Main.ClipsDescendants = true
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.Size = UDim2.new(0, 600, 0, 400)

    WindowStrokemain.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    WindowStrokemain.Color = Color3.fromRGB(255, 255, 255)
    WindowStrokemain.Thickness = 1
    WindowStrokemain.Parent = Main

    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

    local Top = Instance.new("Frame", Main)
    Top.Name = "Top"
    Top.Size = UDim2.new(1, 0, 0, 32)
    Top.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Instance.new("UICorner", Top).CornerRadius = UDim.new(0, 8)

    Main.Active = true
    Top.Active = true

    -- ฟังก์ชันทำให้หน้าต่างลากได้ (รองรับทั้ง PC และ Mobile/Touch)
    local function MakeDraggable(handle, object)
        local dragging = false
        local dragStart = nil
        local startPos = nil

        handle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = object.Position
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                object.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
    end
    MakeDraggable(Top, Main)
    MakeDraggable(Main, Main)

    -- ปุ่ม macOS 3 สี (Close, Minimize, Maximize)
    local function createMacButton(name, color, posX, onClick)
        local button = Instance.new("TextButton", Top)
        button.Name = name
        button.BackgroundColor3 = color
        button.Size = UDim2.new(0, 14, 0, 14)
        button.Position = UDim2.new(0, posX, 0, 9)
        button.Text = ""
        button.AutoButtonColor = false
        Instance.new("UICorner", button).CornerRadius = UDim.new(1, 0)
        button.MouseButton1Click:Connect(onClick)
        return button
    end

    -- 🔴 ปุ่มปิด (Close)
    createMacButton("CloseBtn", Color3.fromRGB(255, 59, 48), 10, function()
        if IDekhere_Hub:FindFirstChild("ConfirmFrame") then return end

        local confirmFrame = Instance.new("Frame", IDekhere_Hub)
        confirmFrame.Name = "ConfirmFrame"
        confirmFrame.Size = UDim2.new(0, 300, 0, 140)
        confirmFrame.Position = UDim2.new(0.5, -150, 0.5, -70)
        confirmFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        confirmFrame.ZIndex = 9999
        Instance.new("UICorner", confirmFrame).CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke", confirmFrame)
        stroke.Color = Color3.fromRGB(255, 59, 48)

        local label = Instance.new("TextLabel", confirmFrame)
        label.Size = UDim2.new(1, -20, 0, 50)
        label.Position = UDim2.new(0, 10, 0, 15)
        label.Text = "คุณต้องการปิด IDekhere Hub จริงหรือไม่?"
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.Code
        label.TextSize = 14
        label.ZIndex = 10000

        local yesBtn = Instance.new("TextButton", confirmFrame)
        yesBtn.Size = UDim2.new(0.4, 0, 0, 32)
        yesBtn.Position = UDim2.new(0.08, 0, 1, -45)
        yesBtn.Text = "ตกลง"
        yesBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 100)
        yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        yesBtn.Font = Enum.Font.Code
        yesBtn.ZIndex = 10000
        Instance.new("UICorner", yesBtn).CornerRadius = UDim.new(0, 6)

        local noBtn = Instance.new("TextButton", confirmFrame)
        noBtn.Size = UDim2.new(0.4, 0, 0, 32)
        noBtn.Position = UDim2.new(0.52, 0, 1, -45)
        noBtn.Text = "ยกเลิก"
        noBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        noBtn.Font = Enum.Font.Code
        noBtn.ZIndex = 10000
        Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 6)

        yesBtn.MouseButton1Click:Connect(function() IDekhere_Hub:Destroy() end)
        noBtn.MouseButton1Click:Connect(function() confirmFrame:Destroy() end)
    end)

    -- 🟡 ปุ่มย่อลง Dock (Minimize: Mini หรือ Dynamic Island)
    local originalSize = UDim2.new(0, 600, 0, 400)
    local originalPos = UDim2.new(0.5, 0, 0.5, 0)
    local isMinimized = false
    local minimizeMode = "Mini"
    local accentColor = Color3.fromRGB(0, 255, 255)
    local islandStatus = ""
    local islandView = 1
    local islandFps = 0
    local islandPing = 0
    local islandApi = {}

    -- สไตล์ Liquid Glass: แก้วโปร่งแสง ขอบขาวบาง และไฮไลต์ด้านบน
    local function applyLiquidGlass(frame, bgTransparency, strokeName)
        frame.BackgroundColor3 = Color3.fromRGB(210, 220, 245)
        frame.BackgroundTransparency = bgTransparency or 0.55
        local grad = Instance.new("UIGradient", frame)
        grad.Rotation = 90
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(176, 196, 235)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 128, 170)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 40, 62))
        })
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.25),
            NumberSequenceKeypoint.new(0.45, 0.72),
            NumberSequenceKeypoint.new(0.55, 0.8),
            NumberSequenceKeypoint.new(1, 0.45)
        })
        local stroke = Instance.new("UIStroke", frame)
        if strokeName then stroke.Name = strokeName end
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Thickness = 1.3
        stroke.Transparency = 0.3
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        return grad, stroke
    end

    local function toggleRestore()
        local restoreBtn = IDekhere_Hub:FindFirstChild("RestoreButton")
        local mainCorner = Main:FindFirstChildOfClass("UICorner")
        local pageCont = Main:FindFirstChild("PageContainer")
        local miniMenu = IDekhere_Hub:FindFirstChild("MiniQuickMenu")
        if miniMenu then miniMenu:Destroy() end
        if isMinimized and restoreBtn then
            if minimizeMode == "Dynamic Island" then
                restoreBtn:Destroy()
                Main.Visible = true
                Main.Size = UDim2.new(0, 210, 0, 32)
                Main.Position = UDim2.new(0.5, 0, 0, 28)
                Main.BackgroundTransparency = 0
                if mainCorner then
                    TweenService:Create(mainCorner, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        CornerRadius = UDim.new(0, 8)
                    }):Play()
                end
                local expandTween = TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = originalSize,
                    Position = originalPos,
                    BackgroundTransparency = 0
                })
                expandTween:Play()
                expandTween.Completed:Connect(function()
                    Top.Visible = true
                    if pageCont then pageCont.Visible = true end
                end)
            else
                Main.Visible = true
                Top.Visible = true
                if pageCont then pageCont.Visible = true end
                if mainCorner then mainCorner.CornerRadius = UDim.new(0, 8) end
                TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = originalSize,
                    Position = originalPos,
                    BackgroundTransparency = 0
                }):Play()
                restoreBtn:Destroy()
            end
            isMinimized = false
        elseif not isMinimized then
            originalSize = Main.Size
            originalPos = Main.Position
            isMinimized = true

            if minimizeMode == "Dynamic Island" then
                Top.Visible = false
                if pageCont then pageCont.Visible = false end
                if mainCorner then
                    TweenService:Create(mainCorner, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
                        CornerRadius = UDim.new(1, 0)
                    }):Play()
                end
                local morphTween = TweenService:Create(Main, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
                    Size = UDim2.new(0, 210, 0, 32),
                    Position = UDim2.new(0.5, 0, 0, 28),
                    BackgroundTransparency = 0
                })
                morphTween:Play()
                morphTween.Completed:Connect(function()
                    Main.Visible = false
                    local existing = IDekhere_Hub:FindFirstChild("RestoreButton")
                    if existing then existing:Destroy() end

                    local pill = Instance.new("Frame", IDekhere_Hub)
                    pill.Name = "RestoreButton"
                    pill.AnchorPoint = Vector2.new(0.5, 0)
                    pill.Size = UDim2.new(0, 210, 0, 28)
                    pill.Position = UDim2.new(0.5, 0, 0, 6)
                    pill.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
                    pill.ClipsDescendants = true
                    pill.Active = true
                    pill.ZIndex = 9999

                    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 17)

                    local grad = Instance.new("UIGradient", pill)
                    grad.Rotation = 90
                    grad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 32, 38)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 14))
                    })

                    local s = Instance.new("UIStroke", pill)
                    s.Name = "IslandStroke"
                    s.Color = accentColor
                    s.Thickness = 1.2
                    s.Transparency = 0.25

                    -- Header bar (always visible)
                    local header = Instance.new("TextButton", pill)
                    header.Name = "HeaderBtn"
                    header.Size = UDim2.new(1, -34, 0, 34)
                    header.Position = UDim2.new(0, 0, 0, 0)
                    header.BackgroundTransparency = 1
                    header.Text = ""
                    header.ZIndex = 10000

                    local dot = Instance.new("Frame", header)
                    dot.Name = "StatusDot"
                    dot.AnchorPoint = Vector2.new(0, 0.5)
                    dot.Position = UDim2.new(0, 14, 0.5, 0)
                    dot.Size = UDim2.new(0, 9, 0, 9)
                    dot.BackgroundColor3 = accentColor
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 10001
                    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

                    local pLbl = Instance.new("TextLabel", header)
                    pLbl.Name = "StatusLabel"
                    pLbl.BackgroundTransparency = 1
                    pLbl.Position = UDim2.new(0, 29, 0, 0)
                    pLbl.Size = UDim2.new(0.58, -29, 1, 0)
                    pLbl.Font = Enum.Font.GothamBold
                    pLbl.Text = (islandStatus ~= "" and islandStatus or hubName)
                    pLbl.TextColor3 = Color3.fromRGB(245, 245, 250)
                    pLbl.TextSize = 11
                    pLbl.TextXAlignment = Enum.TextXAlignment.Left
                    pLbl.TextTruncate = Enum.TextTruncate.AtEnd
                    pLbl.ZIndex = 10001

                    local statsLbl = Instance.new("TextLabel", header)
                    statsLbl.Name = "StatsLabel"
                    statsLbl.BackgroundTransparency = 1
                    statsLbl.Position = UDim2.new(0.56, 0, 0, 0)
                    statsLbl.Size = UDim2.new(0.44, -2, 1, 0)
                    statsLbl.Font = Enum.Font.Code
                    statsLbl.Text = "-- FPS"
                    statsLbl.TextColor3 = accentColor
                    statsLbl.TextSize = 10
                    statsLbl.TextXAlignment = Enum.TextXAlignment.Right
                    statsLbl.ZIndex = 10001

                    -- Expand Quick Controls button
                    local expanded = false
                    local expandBtn = Instance.new("TextButton", pill)
                    expandBtn.Name = "ExpandBtn"
                    expandBtn.Size = UDim2.new(0, 28, 0, 34)
                    expandBtn.Position = UDim2.new(1, -30, 0, 0)
                    expandBtn.BackgroundTransparency = 1
                    expandBtn.Text = "▾"
                    expandBtn.Font = Enum.Font.GothamBold
                    expandBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
                    expandBtn.TextSize = 13
                    expandBtn.ZIndex = 10001

                    -- Quick Controls panel
                    local qPanel = Instance.new("Frame", pill)
                    qPanel.Name = "QuickPanel"
                    qPanel.Position = UDim2.new(0, 10, 0, 40)
                    qPanel.Size = UDim2.new(1, -20, 0, 36)
                    qPanel.BackgroundTransparency = 1
                    qPanel.Visible = false
                    qPanel.ZIndex = 10000

                    local qLayout = Instance.new("UIListLayout", qPanel)
                    qLayout.FillDirection = Enum.FillDirection.Horizontal
                    qLayout.Padding = UDim.new(0, 4)
                    qLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

                    local quickBtns = {}
                    local function makeQuickBtn(text, color, onClick, key)
                        local qb = Instance.new("TextButton", qPanel)
                        qb.Size = UDim2.new(0, 46, 0, 28)
                        qb.BackgroundColor3 = key and color:Lerp(Color3.new(0, 0, 0), 0.55) or color
                        qb.Text = text
                        qb.Font = Enum.Font.GothamBold
                        qb.TextColor3 = Color3.fromRGB(255, 255, 255)
                        qb.TextSize = 10
                        qb.ZIndex = 10001
                        Instance.new("UICorner", qb).CornerRadius = UDim.new(0, 8)
                        qb.MouseButton1Click:Connect(onClick)
                        if key then
                            table.insert(quickBtns, { btn = qb, color = color, key = key })
                        end
                        return qb
                    end

                    makeQuickBtn("Open", Color3.fromRGB(45, 45, 55), toggleRestore)
                    makeQuickBtn("Farm", Color3.fromRGB(0, 145, 90), function()
                        if _G.SST then
                            _G.SST.Auto_Farm_Level = not _G.SST.Auto_Farm_Level
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                    end, "Auto_Farm_Level")
                    makeQuickBtn("Atk", Color3.fromRGB(0, 110, 170), function()
                        if _G.SST then
                            _G.SST.Auto_Attack = not _G.SST.Auto_Attack
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                    end, "Auto_Attack")
                    makeQuickBtn("Bring", Color3.fromRGB(110, 75, 190), function()
                        if _G.SST then
                            _G.SST.Bring_Mob = not _G.SST.Bring_Mob
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                    end, "Bring_Mob")
                    makeQuickBtn("Island", Color3.fromRGB(0, 130, 140), function()
                        if _G.HubTeleportIsland then
                            _G.HubTeleportIsland()
                        else
                            pcall(function() HubUI:Notify("Teleport", "กรุณาเลือกเกาะก่อน (Select Island)", 2.5) end)
                        end
                    end)
                    makeQuickBtn("Chest", Color3.fromRGB(185, 130, 0), function()
                        if _G.SST then
                            _G.SST.Auto_Chest = not _G.SST.Auto_Chest
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                    end, "Auto_Chest")
                    makeQuickBtn("Stop", Color3.fromRGB(185, 50, 50), function()
                        if _G.SST then
                            _G.SST.Auto_Farm_Level = false
                            _G.SST.Auto_Farm_Material = false
                            _G.SST.Auto_Chest = false
                            _G.SST.Auto_Chest_Island = false
                            _G.SST.Auto_Collect_Fruit = false
                            _G.SST.Auto_Attack = false
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                        if _G.SST_StopTween then pcall(_G.SST_StopTween) end
                    end)

                    -- สถานะสีขอบ: เขียว=กำลังฟาร์ม, ส้ม=รอเกิดมอน, แดง=หยุด
                    local function farmStateColor()
                        local st = _G.SST
                        local active = st and (st.Auto_Farm_Level or st.Auto_Farm_Material or st.Auto_Chest or st.Auto_Chest_Island or st.Auto_Collect_Fruit or st.Auto_Attack)
                        if not active then return Color3.fromRGB(235, 80, 80), 0.35 end
                        if _G.HubFarmState == "wait" then return Color3.fromRGB(255, 165, 0), 0.1 end
                        return Color3.fromRGB(52, 199, 89), 0
                    end

                    -- มุมมอง 3 แบบ: 1=สถานะฟาร์ม  2=เลเวล+เควส  3=FPS+ปิง
                    local function refreshIsland()
                        if not pill or not pill.Parent then return end
                        if islandView == 2 then
                            local lv = 0
                            pcall(function() lv = game:GetService("Players").LocalPlayer.Data.Level.Value end)
                            local q = _G.CurrentQuest
                            local qText = (q and q.Mon) and (tostring(q.Mon) .. " (Q" .. tostring(q.Level or "") .. ")") or "Quest --"
                            pLbl.Text = "Lv " .. tostring(lv) .. " • " .. qText
                            pLbl.Size = UDim2.new(0.86, -29, 1, 0)
                            statsLbl.Visible = false
                        elseif islandView == 3 then
                            pLbl.Text = tostring(islandFps) .. " FPS • " .. tostring(islandPing) .. " ms"
                            pLbl.Size = UDim2.new(0.86, -29, 1, 0)
                            statsLbl.Visible = false
                        else
                            pLbl.Text = (islandStatus ~= "" and islandStatus or hubName)
                            pLbl.Size = UDim2.new(0.58, -29, 1, 0)
                            statsLbl.Visible = true
                        end
                    end
                    islandApi.refresh = refreshIsland

                    -- เมนูวงกลมครึ่งวงกลมด้านล่าง Island: แตะ Island อีกครั้ง = กลับสู่สภาพเดิม
                    local islandMenu = nil
                    local islandMenuBtns = {}
                    local function closeIslandMenu(instant)
                        local m = islandMenu
                        if not m then return end
                        islandMenu = nil
                        islandMenuBtns = {}
                        if instant == true then
                            if m.Parent then m:Destroy() end
                            return
                        end
                        for _, c in ipairs(m:GetChildren()) do
                            if c:IsA("TextButton") then
                                TweenService:Create(c, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                    Size = UDim2.new(0, 0, 0, 0)
                                }):Play()
                            end
                        end
                        task.delay(0.16, function()
                            if m and m.Parent then m:Destroy() end
                        end)
                    end
                    local function toggleSetting(key)
                        if _G.SST then
                            _G.SST[key] = not _G.SST[key]
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                    end
                    local function openIslandMenu()
                        if islandMenu and islandMenu.Parent then
                            closeIslandMenu()
                            return
                        end
                        local cx = pill.AbsolutePosition.X + pill.AbsoluteSize.X / 2
                        local topY = pill.AbsolutePosition.Y + pill.AbsoluteSize.Y
                        local holder = Instance.new("Frame", IDekhere_Hub)
                        holder.Name = "IslandRoundMenu"
                        holder.AnchorPoint = Vector2.new(0.5, 0)
                        holder.Position = UDim2.new(0, cx, 0, topY + 2)
                        holder.Size = UDim2.new(0, 0, 0, 0)
                        holder.BackgroundTransparency = 1
                        holder.ZIndex = 10002
                        islandMenu = holder
                        local itemIndex = 0
                        local radius = 112
                        local spread = 150
                        local function addRound(name, text, color, onClick, key)
                            itemIndex = itemIndex + 1
                            local deg = (spread / 2) - ((itemIndex - 1) * (spread / 7))
                            local ang = math.rad(deg)
                            local dx = math.cos(ang) * radius
                            local dy = math.sin(ang) * radius
                            local b = Instance.new("TextButton", holder)
                            b.Name = "IslandBtn_" .. name
                            b.AnchorPoint = Vector2.new(0.5, 0.5)
                            b.Position = UDim2.new(0, dx, 0, dy)
                            b.Size = UDim2.new(0, 0, 0, 0)
                            b.AutoButtonColor = false
                            b.Text = ""
                            b.ZIndex = 10003
                            b.BackgroundColor3 = key and color:Lerp(Color3.fromRGB(36, 36, 44), 0.6) or color
                            Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
                            local grad = Instance.new("UIGradient", b)
                            grad.Rotation = 90
                            grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.76, 0.76, 0.76))
                            local st2 = Instance.new("UIStroke", b)
                            st2.Color = Color3.fromRGB(255, 255, 255)
                            st2.Thickness = 1
                            st2.Transparency = 0.78
                            local lbl = Instance.new("TextLabel", b)
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Text = text
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                            lbl.TextSize = 9
                            lbl.ZIndex = 10004
                            b.MouseEnter:Connect(function()
                                TweenService:Create(b, TweenInfo.new(0.12), { Size = UDim2.new(0, 48, 0, 48) }):Play()
                                st2.Transparency = 0.2
                            end)
                            b.MouseLeave:Connect(function()
                                TweenService:Create(b, TweenInfo.new(0.12), { Size = UDim2.new(0, 44, 0, 44) }):Play()
                                st2.Transparency = 0.78
                            end)
                            b.MouseButton1Click:Connect(onClick)
                            task.delay((itemIndex - 1) * 0.025, function()
                                if b and b.Parent then
                                    TweenService:Create(b, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                        Size = UDim2.new(0, 44, 0, 44)
                                    }):Play()
                                end
                            end)
                            if key then
                                table.insert(islandMenuBtns, { btn = b, color = color, key = key })
                            end
                        end
                        addRound("View", "View", Color3.fromRGB(70, 70, 85), function()
                            islandView = islandView % 3 + 1
                            refreshIsland()
                            closeIslandMenu()
                        end)
                        addRound("Open", "Open", Color3.fromRGB(45, 45, 55), function()
                            closeIslandMenu()
                            toggleRestore()
                        end)
                        addRound("Farm", "Farm", Color3.fromRGB(0, 145, 90), function() toggleSetting("Auto_Farm_Level") end, "Auto_Farm_Level")
                        addRound("Atk", "Atk", Color3.fromRGB(0, 110, 170), function() toggleSetting("Auto_Attack") end, "Auto_Attack")
                        addRound("Bring", "Bring", Color3.fromRGB(110, 75, 190), function() toggleSetting("Bring_Mob") end, "Bring_Mob")
                        addRound("Island", "Island", Color3.fromRGB(0, 130, 140), function()
                            closeIslandMenu()
                            if _G.HubTeleportIsland then _G.HubTeleportIsland() end
                        end)
                        addRound("Chest", "Chest", Color3.fromRGB(185, 130, 0), function() toggleSetting("Auto_Chest") end, "Auto_Chest")
                        addRound("Stop", "Stop", Color3.fromRGB(185, 50, 50), function()
                            if _G.SST then
                                _G.SST.Auto_Farm_Level = false
                                _G.SST.Auto_Farm_Material = false
                                _G.SST.Auto_Chest = false
                                _G.SST.Auto_Chest_Island = false
                                _G.SST.Auto_Collect_Fruit = false
                                _G.SST.Auto_Attack = false
                                if _G.SST_Save then pcall(_G.SST_Save) end
                            end
                            if _G.SST_StopTween then pcall(_G.SST_StopTween) end
                            closeIslandMenu()
                        end)
                    end
                    -- Pulse animation on StatusDot + ขอบเปลี่ยนสีตามสถานะ + สีปุ่มลัด
                    task.spawn(function()
                        while pill and pill.Parent do
                            local stateColor, strokeAlpha = farmStateColor()
                            dot.BackgroundColor3 = stateColor
                            s.Color = stateColor
                            s.Transparency = strokeAlpha
                            for _, q in ipairs(quickBtns) do
                                local on = _G.SST and _G.SST[q.key]
                                q.btn.BackgroundColor3 = on and q.color or q.color:Lerp(Color3.new(0, 0, 0), 0.55)
                            end
                            for _, q in ipairs(islandMenuBtns) do
                                local on = _G.SST and _G.SST[q.key]
                                q.btn.BackgroundColor3 = on and q.color or q.color:Lerp(Color3.fromRGB(36, 36, 44), 0.6)
                                q.btn.BackgroundTransparency = 0
                            end
                            TweenService:Create(dot, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                                BackgroundTransparency = 0.65
                            }):Play()
                            task.wait(0.6)
                            if not pill or not pill.Parent then break end
                            TweenService:Create(dot, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                                BackgroundTransparency = 0
                            }):Play()
                            task.wait(0.6)
                        end
                    end)

                    -- Live FPS & Ping updater + อัปเดตข้อความตามมุมมอง
                    task.spawn(function()
                        local frames = 0
                        local conn = game:GetService("RunService").RenderStepped:Connect(function()
                            frames = frames + 1
                        end)
                        while pill and pill.Parent do
                            frames = 0
                            task.wait(0.5)
                            if not pill or not pill.Parent then break end
                            islandFps = math.floor(frames / 0.5)
                            pcall(function()
                                islandPing = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
                            end)
                            if islandView == 1 then
                                statsLbl.Text = tostring(islandFps) .. "FPS " .. tostring(islandPing) .. "ms"
                            end
                            refreshIsland()
                        end
                        if conn then conn:Disconnect() end
                    end)

                    expandBtn.MouseButton1Click:Connect(function()
                        expanded = not expanded
                        expandBtn.Text = expanded and "▴" or "▾"
                        qPanel.Visible = expanded
                        if expanded then closeIslandMenu() end
                        TweenService:Create(pill, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                            Size = expanded and UDim2.new(0, 390, 0, 82) or UDim2.new(0, 390, 0, 34)
                        }):Play()
                    end)

                    TweenService:Create(pill, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, 390, 0, 34)
                    }):Play()

                    -- แตะที่ Island หนึ่งครั้ง = เปิดเมนูวงกลม / แตะอีกครั้ง = กลับสู่สภาพเดิม
                    header.MouseButton1Click:Connect(function()
                        openIslandMenu()
                    end)
                end)
            else
                local shrinkTween = TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Size = UDim2.new(0, 0, 0, 0),
                    Position = UDim2.new(0, 34, 0, 90),
                    BackgroundTransparency = 1
                })
                shrinkTween:Play()
                shrinkTween.Completed:Connect(function()
                    Main.Visible = false
                    local restoreBtn = Instance.new("ImageButton", IDekhere_Hub)
                    restoreBtn.Name = "RestoreButton"
                    restoreBtn.Size = UDim2.new(0, 45, 0, 45)
                    restoreBtn.Position = UDim2.new(0, 12, 0, 68)
                    restoreBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                    restoreBtn.Image = "rbxassetid://108287073891881"
                    restoreBtn.ZIndex = 9999
                    restoreBtn.Draggable = false

                    Instance.new("UICorner", restoreBtn).CornerRadius = UDim.new(0, 10)
                    local s = Instance.new("UIStroke", restoreBtn)
                    s.Color = Color3.fromRGB(255, 204, 0)
                    s.Thickness = 1.5

                    -- ลูกเล่น Mini: ป๊อปตอนชี้, ยุบตอนกด, โยกเบา ๆ, ขอบเรืองแสงตามสถานะ, ป้ายตัวเลขฟีเจอร์ที่เปิด
                    local baseSize = 45
                    local hovered = false
                    local docked = false
                    local function scaleMini(px)
                        if docked then return end
                        TweenService:Create(restoreBtn, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                            Size = UDim2.new(0, px, 0, px)
                        }):Play()
                    end
                    restoreBtn.MouseEnter:Connect(function()
                        hovered = true
                        scaleMini(50)
                    end)
                    restoreBtn.MouseLeave:Connect(function()
                        hovered = false
                        scaleMini(baseSize)
                    end)

                    -- ลากชิดขอบจอ = ปุ่มหดครึ่ง, แตะ = เด้งกลับ
                    local function setDocked(v)
                        if docked == v then return end
                        docked = v
                        if v then
                            TweenService:Create(restoreBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Size = UDim2.new(0, 26, 0, 26),
                                BackgroundTransparency = 0.3
                            }):Play()
                        else
                            TweenService:Create(restoreBtn, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                Size = UDim2.new(0, 45, 0, 45),
                                BackgroundTransparency = 0
                            }):Play()
                        end
                    end
                    task.spawn(function()
                        local lastPos = restoreBtn.Position
                        local stable = 0
                        while restoreBtn and restoreBtn.Parent do
                            task.wait(0.15)
                            if restoreBtn.Position == lastPos then
                                stable = stable + 0.15
                            else
                                lastPos = restoreBtn.Position
                                stable = 0
                            end
                            if stable >= 0.3 then
                                local cam = workspace.CurrentCamera
                                local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                                local ap = restoreBtn.AbsolutePosition
                                local sz = restoreBtn.AbsoluteSize
                                local nearEdge = (ap.X <= 2) or (ap.Y <= 2) or (ap.X + sz.X >= vp.X - 2) or (ap.Y + sz.Y >= vp.Y - 2)
                                setDocked(nearEdge)
                            end
                        end
                    end)

                    -- Bubble สั้น ๆ ตอนแตะ: โชว์เลเวล + ยอดมอนที่ตาย
                    local function showMiniBubble()
                        local oldBub = IDekhere_Hub:FindFirstChild("MiniBubble")
                        if oldBub then oldBub:Destroy() end
                        local lv = 0
                        pcall(function() lv = game:GetService("Players").LocalPlayer.Data.Level.Value end)
                        local st = _G.SST
                        local active = st and (st.Auto_Farm_Level or st.Auto_Farm_Material or st.Auto_Chest or st.Auto_Chest_Island or st.Auto_Collect_Fruit)
                        local kills, t = 0, 0
                        if _G.FarmStats then
                            kills = _G.FarmStats.kills or 0
                            if _G.FarmStats.startTime and _G.FarmStats.startTime > 0 then
                                t = math.max(0, os.clock() - _G.FarmStats.startTime)
                            end
                        end
                        local text
                        if active then
                            text = string.format("Farm Lv %d • %d K • %02d:%02d", lv, kills, math.floor(t / 60), math.floor(t % 60))
                        else
                            text = "Lv " .. tostring(lv) .. " • พร้อมฟาร์ม"
                        end
                        local bub = Instance.new("TextLabel", IDekhere_Hub)
                        bub.Name = "MiniBubble"
                        bub.AutomaticSize = Enum.AutomaticSize.X
                        bub.Size = UDim2.new(0, 0, 0, 24)
                        bub.Position = UDim2.new(0, restoreBtn.AbsolutePosition.X + 50, 0, restoreBtn.AbsolutePosition.Y + 10)
                        bub.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
                        bub.Text = "  " .. text .. "  "
                        bub.Font = Enum.Font.Code
                        bub.TextColor3 = Color3.fromRGB(240, 240, 240)
                        bub.TextSize = 11
                        bub.ZIndex = 10002
                        Instance.new("UICorner", bub).CornerRadius = UDim.new(0, 8)
                        local bs = Instance.new("UIStroke", bub)
                        bs.Color = Color3.fromRGB(255, 204, 0)
                        bs.Thickness = 1
                        task.delay(1.6, function()
                            if bub and bub.Parent then
                                local out = TweenService:Create(bub, TweenInfo.new(0.25), {
                                    BackgroundTransparency = 1,
                                    TextTransparency = 1
                                })
                                out:Play()
                                out.Completed:Connect(function()
                                    if bub then bub:Destroy() end
                                end)
                            end
                        end)
                    end

                    -- ป้ายตัวเลขฟีเจอร์ที่กำลังทำงาน
                    local badge = Instance.new("TextLabel", restoreBtn)
                    badge.Name = "MiniBadge"
                    badge.AnchorPoint = Vector2.new(1, 0)
                    badge.Position = UDim2.new(1, 4, 0, -4)
                    badge.Size = UDim2.new(0, 18, 0, 18)
                    badge.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
                    badge.Text = "0"
                    badge.Font = Enum.Font.GothamBold
                    badge.TextColor3 = Color3.fromRGB(255, 255, 255)
                    badge.TextSize = 10
                    badge.Visible = false
                    badge.ZIndex = 10000
                    Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

                    local function countActive()
                        local n = 0
                        local st = _G.SST
                        if st then
                            if st.Auto_Farm_Level then n = n + 1 end
                            if st.Auto_Farm_Material then n = n + 1 end
                            if st.Auto_Chest then n = n + 1 end
                            if st.Auto_Chest_Island then n = n + 1 end
                            if st.Auto_Collect_Fruit then n = n + 1 end
                            if st.Auto_Attack then n = n + 1 end
                        end
                        return n
                    end

                    -- ปุ่มโยกเบา ๆ ขอบเรืองแสงตามสถานะ ตัวเลขอัปเดตทุกวินาที
                    task.spawn(function()
                        local tilt = 1
                        while restoreBtn and restoreBtn.Parent do
                            local n = countActive()
                            badge.Visible = n > 0
                            badge.Text = tostring(n)
                            s.Color = n > 0 and Color3.fromRGB(52, 199, 89) or Color3.fromRGB(255, 204, 0)
                            TweenService:Create(s, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                                Transparency = n > 0 and 0 or 0.55
                            }):Play()
                            if not hovered then
                                tilt = -tilt
                                TweenService:Create(restoreBtn, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                                    Rotation = 5 * tilt
                                }):Play()
                            end
                            task.wait(0.9)
                        end
                    end)

                    -- คลิก = เปิดหน้าต่าง, กดค้าง 0.5 วิ = เปิดเมนูลัด (Mini Quick Menu)
                    local function toggleMiniSetting(key)
                        if _G.SST then
                            _G.SST[key] = not _G.SST[key]
                            if _G.SST_Save then pcall(_G.SST_Save) end
                        end
                    end

                    local function openMiniQuickMenu()
                        local old = IDekhere_Hub:FindFirstChild("MiniQuickMenu")
                        if old then old:Destroy() end
                        local menu = Instance.new("Frame", IDekhere_Hub)
                        menu.Name = "MiniQuickMenu"
                        menu.Size = UDim2.new(0, 64, 0, 168)
                        menu.Position = UDim2.new(0, restoreBtn.Position.X.Offset + 52, 0, restoreBtn.Position.Y.Offset)
                        menu.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
                        menu.ZIndex = 9998
                        Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 8)
                        local st = Instance.new("UIStroke", menu)
                        st.Color = Color3.fromRGB(255, 204, 0)
                        st.Thickness = 1
                        local list = Instance.new("UIListLayout", menu)
                        list.Padding = UDim.new(0, 4)
                        list.HorizontalAlignment = Enum.HorizontalAlignment.Center
                        list.VerticalAlignment = Enum.VerticalAlignment.Center

                        local function addBtn(text, color, fn)
                            local b = Instance.new("TextButton", menu)
                            b.Size = UDim2.new(1, -8, 0, 26)
                            b.BackgroundColor3 = color
                            b.Text = text
                            b.Font = Enum.Font.GothamBold
                            b.TextColor3 = Color3.fromRGB(255, 255, 255)
                            b.TextSize = 10
                            b.ZIndex = 9999
                            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
                            b.MouseButton1Click:Connect(function()
                                fn()
                                if menu and menu.Parent then menu:Destroy() end
                            end)
                        end

                        addBtn("Farm", Color3.fromRGB(0, 145, 90), function()
                            toggleMiniSetting("Auto_Farm_Level")
                        end)
                        addBtn("Atk", Color3.fromRGB(0, 110, 170), function()
                            toggleMiniSetting("Auto_Attack")
                        end)
                        addBtn("Bring", Color3.fromRGB(110, 75, 190), function()
                            toggleMiniSetting("Bring_Mob")
                        end)
                        addBtn("Island", Color3.fromRGB(0, 130, 140), function()
                            if _G.HubTeleportIsland then _G.HubTeleportIsland() end
                        end)
                        addBtn("Stop", Color3.fromRGB(185, 50, 50), function()
                            if _G.SST then
                                _G.SST.Auto_Farm_Level = false
                                _G.SST.Auto_Farm_Material = false
                                _G.SST.Auto_Chest = false
                                _G.SST.Auto_Chest_Island = false
                                _G.SST.Auto_Collect_Fruit = false
                                _G.SST.Auto_Attack = false
                                if _G.SST_Save then pcall(_G.SST_Save) end
                            end
                            if _G.SST_StopTween then pcall(_G.SST_StopTween) end
                        end)
                    end

                    -- กดค้าง = วงกลมรอบปุ่ม ลากนิ้วไปวางบนวงกลมเพื่อเปิด/ปิดฟีเจอร์
                    local radialMenu = nil
                    local radialHint = nil
                    local radialItems = {}
                    local radialOpen = false
                    local pressed = false
                    local dragging = false
                    local longPressDone = false
                    local pressAt = 0
                    local startPointer = Vector2.new(0, 0)
                    local lastPointer = Vector2.new(0, 0)
                    local startBtnPos = UDim2.new(0, 0, 0, 0)

                    local function closeRadial()
                        radialOpen = false
                        radialItems = {}
                        radialHint = nil
                        if radialMenu and radialMenu.Parent then radialMenu:Destroy() end
                        radialMenu = nil
                    end

                    local function openRadial()
                        closeRadial()
                        radialOpen = true
                        local cam = workspace.CurrentCamera
                        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                        local ap = restoreBtn.AbsolutePosition
                        local sz = restoreBtn.AbsoluteSize
                        local c = ap + sz / 2
                        c = Vector2.new(math.clamp(c.X, 100, math.max(100, vp.X - 100)), math.clamp(c.Y, 100, math.max(100, vp.Y - 100)))
                        local ring = Instance.new("Frame", IDekhere_Hub)
                        ring.Name = "MiniRadial"
                        ring.AnchorPoint = Vector2.new(0.5, 0.5)
                        ring.Position = UDim2.new(0, c.X, 0, c.Y)
                        ring.Size = UDim2.new(0, 16, 0, 16)
                        ring.ZIndex = 10001
                        Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
                        local _, ringStroke = applyLiquidGlass(ring, 0.5)
                        ringStroke.Color = Color3.fromRGB(255, 214, 110)
                        ringStroke.Thickness = 1.5
                        ringStroke.Transparency = 0.2
                        TweenService:Create(ring, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                            Size = UDim2.new(0, 214, 0, 214)
                        }):Play()
                        local inner = Instance.new("Frame", ring)
                        inner.Name = "InnerRing"
                        inner.AnchorPoint = Vector2.new(0.5, 0.5)
                        inner.Position = UDim2.new(0.5, 0, 0.5, 0)
                        inner.Size = UDim2.new(0, 108, 0, 108)
                        inner.BackgroundTransparency = 1
                        inner.ZIndex = 10001
                        Instance.new("UICorner", inner).CornerRadius = UDim.new(1, 0)
                        local innerStroke = Instance.new("UIStroke", inner)
                        innerStroke.Color = Color3.fromRGB(255, 255, 255)
                        innerStroke.Thickness = 1
                        innerStroke.Transparency = 0.86
                        -- ไอคอนอยู่ตรงกลางวงกลม
                        local centerIcon = Instance.new("ImageLabel", ring)
                        centerIcon.Name = "CenterIcon"
                        centerIcon.AnchorPoint = Vector2.new(0.5, 0.5)
                        centerIcon.Position = UDim2.new(0.5, 0, 0.5, -8)
                        centerIcon.Size = UDim2.new(0, 52, 0, 52)
                        centerIcon.BackgroundColor3 = Color3.fromRGB(34, 40, 60)
                        centerIcon.BackgroundTransparency = 0.2
                        centerIcon.Image = "rbxassetid://108287073891881"
                        centerIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                        centerIcon.ZIndex = 10003
                        Instance.new("UICorner", centerIcon).CornerRadius = UDim.new(1, 0)
                        local ciStroke = Instance.new("UIStroke", centerIcon)
                        ciStroke.Color = Color3.fromRGB(255, 220, 130)
                        ciStroke.Thickness = 1.2
                        ciStroke.Transparency = 0.25
                        local hint = Instance.new("TextLabel", ring)
                        hint.AnchorPoint = Vector2.new(0.5, 0.5)
                        hint.Position = UDim2.new(0.5, 0, 0.5, 30)
                        hint.Size = UDim2.new(0, 96, 0, 24)
                        hint.BackgroundTransparency = 1
                        hint.Text = "ลากมาวางบนปุ่ม"
                        hint.Font = Enum.Font.Gotham
                        hint.TextColor3 = Color3.fromRGB(225, 230, 245)
                        hint.TextSize = 9
                        hint.TextWrapped = true
                        hint.ZIndex = 10002
                        radialHint = hint
                        radialMenu = ring
                        local defs = {
                            { text = "Farm", color = Color3.fromRGB(0, 160, 100), key = "Auto_Farm_Level" },
                            { text = "Atk", color = Color3.fromRGB(0, 120, 185), key = "Auto_Attack" },
                            { text = "Bring", color = Color3.fromRGB(120, 80, 200), key = "Bring_Mob" },
                            { text = "Chest", color = Color3.fromRGB(200, 145, 0), key = "Auto_Chest" },
                            { text = "Island", color = Color3.fromRGB(0, 140, 155), fn = function()
                                if _G.HubTeleportIsland then _G.HubTeleportIsland() end
                            end },
                            { text = "Stop", color = Color3.fromRGB(200, 60, 60), fn = function()
                                if _G.SST then
                                    _G.SST.Auto_Farm_Level = false
                                    _G.SST.Auto_Farm_Material = false
                                    _G.SST.Auto_Chest = false
                                    _G.SST.Auto_Chest_Island = false
                                    _G.SST.Auto_Collect_Fruit = false
                                    _G.SST.Auto_Attack = false
                                    if _G.SST_Save then pcall(_G.SST_Save) end
                                end
                                if _G.SST_StopTween then pcall(_G.SST_StopTween) end
                            end },
                        }
                        local n = #defs
                        for i, d in ipairs(defs) do
                            local ang = -math.pi / 2 + (i - 1) * (2 * math.pi / n)
                            local dx = math.cos(ang) * 84
                            local dy = math.sin(ang) * 84
                            local b = Instance.new("TextButton", ring)
                            b.AnchorPoint = Vector2.new(0.5, 0.5)
                            b.Position = UDim2.new(0.5, dx, 0.5, dy)
                            b.Size = UDim2.new(0, 0, 0, 0)
                            local on = d.key and _G.SST and _G.SST[d.key]
                            b.BackgroundColor3 = on and d.color or d.color:Lerp(Color3.fromRGB(60, 68, 92), 0.6)
                            b.BackgroundTransparency = on and 0.1 or 0.4
                            b.Text = ""
                            b.AutoButtonColor = false
                            b.ZIndex = 10002
                            Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
                            local bg = Instance.new("UIGradient", b)
                            bg.Rotation = 90
                            bg.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.76, 0.76, 0.76))
                            local bs = Instance.new("UIStroke", b)
                            bs.Color = Color3.fromRGB(255, 255, 255)
                            bs.Thickness = 1
                            bs.Transparency = 0.78
                            local lbl = Instance.new("TextLabel", b)
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Text = d.text
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                            lbl.TextSize = 10
                            lbl.ZIndex = 10003
                            table.insert(radialItems, {
                                btn = b,
                                stroke = bs,
                                color = d.color,
                                key = d.key,
                                fn = d.fn,
                                name = d.text,
                                center = c + Vector2.new(dx, dy)
                            })
                            task.delay(0.03 + (i - 1) * 0.025, function()
                                if b and b.Parent then
                                    TweenService:Create(b, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                        Size = UDim2.new(0, 48, 0, 48)
                                    }):Play()
                                end
                            end)
                        end
                    end

                    local function updateRadialHover(ptr)
                        local hoveredName = nil
                        for _, it in ipairs(radialItems) do
                            local near = (ptr - it.center).Magnitude <= 30
                            if near then hoveredName = it.name end
                            local on = it.key and _G.SST and _G.SST[it.key]
                            local bright = near or on
                            it.btn.BackgroundColor3 = bright and it.color or it.color:Lerp(Color3.fromRGB(60, 68, 92), 0.6)
                            it.btn.BackgroundTransparency = near and 0.05 or (on and 0.25 or 0.4)
                            it.stroke.Transparency = near and 0 or (on and 0.45 or 0.78)
                            TweenService:Create(it.btn, TweenInfo.new(0.12), {
                                Size = UDim2.new(0, near and 58 or 48, 0, near and 58 or 48)
                            }):Play()
                        end
                        if radialHint then
                            radialHint.Text = hoveredName and ("ปล่อย: " .. hoveredName) or "ลากมาวางบนปุ่ม"
                        end
                    end

                    local function finishRadial(ptr)
                        local hit = nil
                        for _, it in ipairs(radialItems) do
                            if (ptr - it.center).Magnitude <= 32 then
                                hit = it
                                break
                            end
                        end
                        closeRadial()
                        if hit then
                            if hit.key then
                                toggleMiniSetting(hit.key)
                            elseif hit.fn then
                                hit.fn()
                            end
                        end
                    end

                    local function pressStart(pos)
                        pressed = true
                        dragging = false
                        longPressDone = false
                        pressAt = os.clock()
                        startPointer = pos
                        lastPointer = pos
                        startBtnPos = restoreBtn.Position
                        scaleMini(40)
                        task.spawn(function()
                            task.wait(0.5)
                            if pressed and not dragging and not longPressDone and restoreBtn and restoreBtn.Parent then
                                longPressDone = true
                                openRadial()
                                lastPointer = startPointer
                                updateRadialHover(lastPointer)
                            end
                        end)
                    end

                    local function pressMove(pos)
                        if not pressed then return end
                        lastPointer = pos
                        if radialOpen then
                            updateRadialHover(pos)
                            return
                        end
                        if not longPressDone then
                            local delta = pos - startPointer
                            if delta.Magnitude > 8 then
                                dragging = true
                                restoreBtn.Position = UDim2.new(
                                    startBtnPos.X.Scale, startBtnPos.X.Offset + delta.X,
                                    startBtnPos.Y.Scale, startBtnPos.Y.Offset + delta.Y
                                )
                            end
                        end
                    end

                    local function pressEnd()
                        if not pressed then return end
                        pressed = false
                        local wasRadial = radialOpen
                        local wasLong = longPressDone
                        local wasDrag = dragging
                        local held = pressAt > 0 and (os.clock() - pressAt) or 0
                        pressAt = 0
                        longPressDone = false
                        dragging = false
                        if wasRadial then
                            finishRadial(lastPointer)
                            scaleMini(baseSize)
                        elseif wasDrag then
                            closeRadial()
                            scaleMini(baseSize)
                            -- ลากปล่อยใกล้ขอบจอ = ดูดติดขอบ
                            local cam = workspace.CurrentCamera
                            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                            local ap = restoreBtn.AbsolutePosition
                            local sz = restoreBtn.AbsoluteSize
                            local edgeDist = 40
                            if ap.X <= edgeDist or ap.X + sz.X >= vp.X - edgeDist or ap.Y <= edgeDist or ap.Y + sz.Y >= vp.Y - edgeDist then
                                local tx = restoreBtn.Position.X.Offset
                                local ty = restoreBtn.Position.Y.Offset
                                if ap.X + sz.X / 2 < vp.X / 2 then
                                    tx = 0
                                else
                                    tx = vp.X - sz.X
                                end
                                ty = math.clamp(ty, 0, math.max(0, vp.Y - sz.Y))
                                TweenService:Create(restoreBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Position = UDim2.new(0, tx, 0, ty)
                                }):Play()
                                setDocked(true)
                            end
                        elseif wasLong or held >= 0.5 then
                            closeRadial()
                            scaleMini(baseSize)
                        elseif docked then
                            -- ปุ่มหดอยู่ที่ขอบจอ แตะครั้งแรก = เด้งกลับแล้วเปิด Hub
                            setDocked(false)
                            showMiniBubble()
                            toggleRestore()
                        else
                            scaleMini(hovered and 50 or baseSize)
                            showMiniBubble()
                            toggleRestore()
                        end
                    end

                    UserInputService.InputBegan:Connect(function(input, gp)
                        if not restoreBtn or not restoreBtn.Parent then return end
                        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                        local p = Vector2.new(input.Position.X, input.Position.Y)
                        local ap = restoreBtn.AbsolutePosition
                        local sz = restoreBtn.AbsoluteSize
                        if p.X >= ap.X and p.X <= ap.X + sz.X and p.Y >= ap.Y and p.Y <= ap.Y + sz.Y then
                            pressStart(p)
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input, gp)
                        if not pressed then return end
                        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                        pressMove(Vector2.new(input.Position.X, input.Position.Y))
                    end)
                    UserInputService.InputEnded:Connect(function(input, gp)
                        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                        if pressed then
                            pressMove(Vector2.new(input.Position.X, input.Position.Y))
                            pressEnd()
                        end
                    end)
                end)
            end
        end
    end

    createMacButton("MinimizeBtn", Color3.fromRGB(255, 204, 0), 28, toggleRestore)

    -- 🟢 ปุ่มขยายเต็มจอ (Maximize)
    local isMaximized = false
    createMacButton("MaximizeBtn", Color3.fromRGB(52, 199, 89), 46, function()
        if not isMaximized then
            originalSize = Main.Size
            originalPos = Main.Position
            Main:TweenSizeAndPosition(UDim2.new(0.95, 0, 0.9, 0), UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
            isMaximized = true
        else
            Main:TweenSizeAndPosition(originalSize, originalPos, "Out", "Quad", 0.3, true)
            isMaximized = false
        end
    end)

    -- ป้ายชื่อ Hub (คลิก 5 ครั้งเพื่อเปิดหน้าใส่รหัสลับ)
    local NameLabel = Instance.new("TextButton", Top)
    NameLabel.Name = "HubNameBtn"
    NameLabel.BackgroundTransparency = 1
    NameLabel.Position = UDim2.new(0, 70, 0, 0)
    NameLabel.Size = UDim2.new(0, 120, 1, 0)
    NameLabel.Font = Enum.Font.Code
    NameLabel.Text = hubName
    NameLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
    NameLabel.TextSize = 13
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.AutoButtonColor = false

    -- Hotkey Toggle UI
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == keybind then
            if isMinimized then
                toggleRestore()
            else
                Main.Visible = not Main.Visible
            end
        end
    end)

    -- แถบ Tab และ Container
    local TabBar = Instance.new("ScrollingFrame", Top)
    TabBar.Name = "TabBar"
    TabBar.Position = UDim2.new(0, 190, 0, 2)
    TabBar.Size = UDim2.new(1, -200, 1, -4)
    TabBar.BackgroundTransparency = 1
    TabBar.ScrollBarThickness = 0
    TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)

    local TabListLayout = Instance.new("UIListLayout", TabBar)
    TabListLayout.FillDirection = Enum.FillDirection.Horizontal
    TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabListLayout.Padding = UDim.new(0, 4)

    local PageContainer = Instance.new("Frame", Main)
    PageContainer.Name = "PageContainer"
    PageContainer.Position = UDim2.new(0, 0, 0, 35)
    PageContainer.Size = UDim2.new(1, 0, 1, -35)
    PageContainer.BackgroundTransparency = 1

    local PageLayout = Instance.new("UIPageLayout", PageContainer)
    PageLayout.EasingStyle = Enum.EasingStyle.Quad
    PageLayout.EasingDirection = Enum.EasingDirection.Out
    PageLayout.TweenTime = 0.25
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local uitab = {}
    local firstTab = true
    local tabOrder = 0
    local secretTabBtn = nil
    local secretPasscode = "1234"
    local secretUnlocked = false
    local clickCount = 0
    local lastClickTime = 0

    -- Helper: อัปเดตข้อความสถานะบน Dynamic Island
    function uitab:SetIslandStatus(text)
        islandStatus = tostring(text or "")
        if islandApi.refresh then islandApi.refresh() end
    end

    -- Helper: Toast Notification สไตล์ macOS (เด้งบน Dynamic Island ถ้าย่ออยู่)
    function uitab:Notify(title, msg, duration)
        if _G.SST and _G.SST.Disible_Notifications then return end
        duration = duration or 2.5
        task.spawn(function()
            local pill = IDekhere_Hub:FindFirstChild("RestoreButton")
            if isMinimized and minimizeMode == "Dynamic Island" and pill and pill:FindFirstChild("StatusLabel", true) then
                local lbl = pill:FindFirstChild("StatusLabel", true)
                local oldText = lbl.Text
                lbl.Text = tostring(msg or title)
                TweenService:Create(pill, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, 330, 0, 38)
                }):Play()
                task.wait(duration)
                if pill and pill.Parent and lbl and lbl.Parent then
                    if islandApi.refresh then islandApi.refresh() else lbl.Text = (islandStatus ~= "" and islandStatus or oldText) end
                    TweenService:Create(pill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, 290, 0, 34)
                    }):Play()
                end
                return
            end

            local existing = IDekhere_Hub:FindFirstChild("ToastNotif")
            if existing then existing:Destroy() end

            local toast = Instance.new("Frame", IDekhere_Hub)
            toast.Name = "ToastNotif"
            toast.AnchorPoint = Vector2.new(1, 1)
            toast.Position = UDim2.new(1, 260, 1, -18)
            toast.Size = UDim2.new(0, 240, 0, 52)
            toast.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
            toast.ZIndex = 10000
            Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 8)
            local stroke = Instance.new("UIStroke", toast)
            stroke.Color = accentColor
            stroke.Thickness = 1

            local tLbl = Instance.new("TextLabel", toast)
            tLbl.Size = UDim2.new(1, -16, 0, 20)
            tLbl.Position = UDim2.new(0, 10, 0, 6)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = tostring(title or hubName)
            tLbl.Font = Enum.Font.Code
            tLbl.TextColor3 = accentColor
            tLbl.TextSize = 12
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.ZIndex = 10001

            local mLbl = Instance.new("TextLabel", toast)
            mLbl.Size = UDim2.new(1, -16, 0, 20)
            mLbl.Position = UDim2.new(0, 10, 0, 26)
            mLbl.BackgroundTransparency = 1
            mLbl.Text = tostring(msg or "")
            mLbl.Font = Enum.Font.Code
            mLbl.TextColor3 = Color3.fromRGB(225, 225, 225)
            mLbl.TextSize = 11
            mLbl.TextXAlignment = Enum.TextXAlignment.Left
            mLbl.TextTruncate = Enum.TextTruncate.AtEnd
            mLbl.ZIndex = 10001

            TweenService:Create(toast, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(1, -16, 1, -18)
            }):Play()

            task.wait(duration)
            if toast and toast.Parent then
                local out = TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Position = UDim2.new(1, 260, 1, -18)
                })
                out:Play()
                out.Completed:Connect(function()
                    if toast then toast:Destroy() end
                end)
            end
        end)
    end

    -- Helper: อัปเดตสี Accent ทั้ง UI
    function uitab:SetAccentColor(color)
        accentColor = color
        NameLabel.TextColor3 = color
        for _, obj in ipairs(IDekhere_Hub:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                if obj.TextColor3 == Color3.fromRGB(0, 255, 255) or obj.Name == "AccentText" then
                    obj.TextColor3 = color
                end
            elseif obj:IsA("Frame") and obj.BackgroundColor3 == Color3.fromRGB(0, 255, 255) then
                obj.BackgroundColor3 = color
            end
        end
    end

    -- Helper: ปรับความโปร่งใสของหน้าต่างหลัก (0 - 50)
    function uitab:SetTransparency(percent)
        local t = math.clamp((percent or 0) / 100, 0, 0.7)
        Main.BackgroundTransparency = t
        Top.BackgroundTransparency = t * 0.6
    end

    -- Helper: รีเซ็ตตำแหน่งหน้าต่างกลับกลางจอ
    function uitab:ResetPosition()
        isMaximized = false
        originalSize = UDim2.new(0, 600, 0, 400)
        Main:TweenSizeAndPosition(UDim2.new(0, 600, 0, 400), UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
    end

    -- Helper: ปรับขนาดหน้าต่างหลัก (กว้าง x สูง)
    function uitab:SetSize(width, height)
        local w = math.clamp(width or Main.Size.X.Offset, 420, 950)
        local h = math.clamp(height or Main.Size.Y.Offset, 280, 650)
        isMaximized = false
        originalSize = UDim2.new(0, w, 0, h)
        Main.Size = originalSize
    end

    -- Helper: สลับโหมดย่อหน้าต่าง ("Mini" หรือ "Dynamic Island")
    function uitab:SetMinimizeMode(mode)
        if mode == "Dynamic Island" or mode == "Mini" then
            minimizeMode = mode
        end
    end

    -- Helper: ล็อกแท็บลับกลับคืน
    function uitab:LockSecretTab()
        secretUnlocked = false
        if secretTabBtn then
            secretTabBtn.Visible = false
        end
    end

    -- กล่องใส่รหัสลับ (Passcode Modal)
    local function openPasscodeModal()
        if IDekhere_Hub:FindFirstChild("SecretModal") then return end

        local modal = Instance.new("Frame", IDekhere_Hub)
        modal.Name = "SecretModal"
        modal.Size = UDim2.new(0, 300, 0, 155)
        modal.Position = UDim2.new(0.5, -150, 0.5, -77)
        modal.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
        modal.ZIndex = 9999
        Instance.new("UICorner", modal).CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke", modal)
        stroke.Color = accentColor

        local title = Instance.new("TextLabel", modal)
        title.Size = UDim2.new(1, -20, 0, 30)
        title.Position = UDim2.new(0, 10, 0, 10)
        title.BackgroundTransparency = 1
        title.Text = "🔒 Secret Access"
        title.Font = Enum.Font.Code
        title.TextColor3 = accentColor
        title.TextSize = 14
        title.ZIndex = 10000

        local input = Instance.new("TextBox", modal)
        input.Size = UDim2.new(1, -28, 0, 32)
        input.Position = UDim2.new(0, 14, 0, 48)
        input.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        input.TextColor3 = Color3.fromRGB(255, 255, 255)
        input.PlaceholderText = "ใส่รหัสลับ..."
        input.Text = ""
        input.Font = Enum.Font.Code
        input.TextSize = 13
        input.ClearTextOnFocus = false
        input.ZIndex = 10000
        Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)

        local status = Instance.new("TextLabel", modal)
        status.Size = UDim2.new(1, -20, 0, 18)
        status.Position = UDim2.new(0, 10, 0, 84)
        status.BackgroundTransparency = 1
        status.Text = ""
        status.Font = Enum.Font.Code
        status.TextColor3 = Color3.fromRGB(255, 90, 90)
        status.TextSize = 11
        status.ZIndex = 10000

        local okBtn = Instance.new("TextButton", modal)
        okBtn.Size = UDim2.new(0.42, 0, 0, 30)
        okBtn.Position = UDim2.new(0.06, 0, 1, -42)
        okBtn.Text = "ปลดล็อก"
        okBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 100)
        okBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        okBtn.Font = Enum.Font.Code
        okBtn.ZIndex = 10000
        Instance.new("UICorner", okBtn).CornerRadius = UDim.new(0, 6)

        local cancelBtn = Instance.new("TextButton", modal)
        cancelBtn.Size = UDim2.new(0.42, 0, 0, 30)
        cancelBtn.Position = UDim2.new(0.52, 0, 1, -42)
        cancelBtn.Text = "ยกเลิก"
        cancelBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 50)
        cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        cancelBtn.Font = Enum.Font.Code
        cancelBtn.ZIndex = 10000
        Instance.new("UICorner", cancelBtn).CornerRadius = UDim.new(0, 6)

        okBtn.MouseButton1Click:Connect(function()
            if input.Text == secretPasscode then
                secretUnlocked = true
                if secretTabBtn then
                    secretTabBtn.Visible = true
                end
                modal:Destroy()
            else
                status.Text = "รหัสไม่ถูกต้อง!"
                input.Text = ""
            end
        end)

        cancelBtn.MouseButton1Click:Connect(function()
            modal:Destroy()
        end)
    end

    -- จับการคลิกชื่อ Hub 5 ครั้งติดกัน
    NameLabel.MouseButton1Click:Connect(function()
        if not secretTabBtn or secretUnlocked then return end
        local now = tick()
        if now - lastClickTime > 2 then
            clickCount = 0
        end
        lastClickTime = now
        clickCount = clickCount + 1
        if clickCount >= 5 then
            clickCount = 0
            openPasscodeModal()
        end
    end)

    function uitab:AddSecretTab(title, passcode)
        secretPasscode = tostring(passcode or "1234")
        local elems = self:AddTab(title, "")
        secretTabBtn = TabBar:FindFirstChild(title .. "_Btn")
        if secretTabBtn then
            secretTabBtn.Visible = false
            secretTabBtn.Text = "🔒 " .. title
        end
        return elems
    end

    function uitab:AddTab(title, icon)
        tabOrder = tabOrder + 1

        local TabButton = Instance.new("TextButton", TabBar)
        TabButton.Name = title .. "_Btn"
        TabButton.LayoutOrder = tabOrder
        TabButton.Text = title
        TabButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        TabButton.Size = UDim2.new(0, 95, 1, 0)
        TabButton.Font = Enum.Font.Code
        TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
        TabButton.TextSize = 11
        Instance.new("UICorner", TabButton).CornerRadius = UDim.new(0, 6)

        local PageFrame = Instance.new("Frame", PageContainer)
        PageFrame.Name = title .. "_Page"
        PageFrame.LayoutOrder = tabOrder
        PageFrame.Size = UDim2.new(1, 0, 1, 0)
        PageFrame.BackgroundTransparency = 1

        -- คอลัมน์ซ้าย (Left Column)
        local MainFramePage = Instance.new("ScrollingFrame", PageFrame)
        MainFramePage.Name = "LeftCol"
        MainFramePage.Position = UDim2.new(0, 8, 0, 5)
        MainFramePage.Size = UDim2.new(0.48, 0, 0.96, 0)
        MainFramePage.BackgroundTransparency = 1
        MainFramePage.ScrollBarThickness = 2

        -- คอลัมน์ขวา (Right Column)
        local MainFramePage2 = Instance.new("ScrollingFrame", PageFrame)
        MainFramePage2.Name = "RightCol"
        MainFramePage2.Position = UDim2.new(0.51, 0, 0, 5)
        MainFramePage2.Size = UDim2.new(0.48, 0, 0.96, 0)
        MainFramePage2.BackgroundTransparency = 1
        MainFramePage2.ScrollBarThickness = 2

        local LayoutL = Instance.new("UIListLayout", MainFramePage)
        LayoutL.Padding = UDim.new(0, 5)
        local LayoutR = Instance.new("UIListLayout", MainFramePage2)
        LayoutR.Padding = UDim.new(0, 5)

        LayoutL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            MainFramePage.CanvasSize = UDim2.new(0, 0, 0, LayoutL.AbsoluteContentSize.Y + 15)
        end)
        LayoutR:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            MainFramePage2.CanvasSize = UDim2.new(0, 0, 0, LayoutR.AbsoluteContentSize.Y + 15)
        end)

        TabButton.MouseButton1Click:Connect(function()
            for _, btn in pairs(TabBar:GetChildren()) do
                if btn:IsA("TextButton") then
                    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
                    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                end
            end
            TabButton.TextColor3 = Color3.fromRGB(0, 255, 255)
            TabButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            PageLayout:JumpTo(PageFrame)
        end)

        if firstTab then
            TabButton.TextColor3 = Color3.fromRGB(0, 255, 255)
            TabButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            firstTab = false
        end

        TabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            TabBar.CanvasSize = UDim2.new(0, TabListLayout.AbsoluteContentSize.X + 10, 0, 0)
        end)

        -- Component Library (Elements)
        local elements = {}

        -- 1. Separators & Dividers
        local function addSep(parent, text)
            local sep = Instance.new("Frame", parent)
            sep.Size = UDim2.new(0.98, 0, 0, 22)
            sep.BackgroundTransparency = 1
            local label = Instance.new("TextLabel", sep)
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.Text = "── " .. text .. " ──"
            label.Font = Enum.Font.Code
            label.TextColor3 = Color3.fromRGB(0, 255, 255)
            label.TextSize = 13
        end
        function elements:AddSeperatorL(text) addSep(MainFramePage, text) end
        function elements:AddSeperatorR(text) addSep(MainFramePage2, text) end
        function elements:AddLineL() addSep(MainFramePage, "──────") end
        function elements:AddLineR() addSep(MainFramePage2, "──────") end

        -- 2. Labels
        local function addLab(parent, text)
            local lbl = Instance.new("TextLabel", parent)
            lbl.Size = UDim2.new(0.98, 0, 0, 20)
            lbl.BackgroundTransparency = 1
            lbl.Text = text
            lbl.Font = Enum.Font.Code
            lbl.TextColor3 = Color3.fromRGB(225, 225, 225)
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            local obj = {}
            function obj:Set(newT) lbl.Text = newT end
            return obj
        end
        function elements:AddLabelL(text) return addLab(MainFramePage, text) end
        function elements:AddLabelR(text) return addLab(MainFramePage2, text) end

        -- 3. Buttons
        local function addBtn(parent, text, cb)
            local btn = Instance.new("TextButton", parent)
            btn.Size = UDim2.new(0.98, 0, 0, 28)
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            btn.Text = text
            btn.Font = Enum.Font.Code
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextSize = 12
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            local s = Instance.new("UIStroke", btn)
            s.Color = Color3.fromRGB(60, 60, 60)
            btn.MouseButton1Click:Connect(function()
                if cb then pcall(cb) end
            end)
        end
        function elements:AddButtonL(text, cb) addBtn(MainFramePage, text, cb) end
        function elements:AddButtonR(text, cb) addBtn(MainFramePage2, text, cb) end

        -- 4. Toggles
        local function addTog(parent, text, default, cb)
            local toggled = default or false
            local frame = Instance.new("Frame", parent)
            frame.Size = UDim2.new(0.98, 0, 0, 30)
            frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
            local stroke = Instance.new("UIStroke", frame)
            stroke.Color = Color3.fromRGB(60, 60, 60)

            local lbl = Instance.new("TextLabel", frame)
            lbl.Size = UDim2.new(0.75, 0, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = text
            lbl.Font = Enum.Font.Code
            lbl.TextColor3 = Color3.fromRGB(225, 225, 225)
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left

            local btn = Instance.new("TextButton", frame)
            btn.Size = UDim2.new(0, 22, 0, 22)
            btn.Position = UDim2.new(1, -30, 0, 4)
            btn.BackgroundColor3 = toggled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(50, 50, 50)
            btn.Text = toggled and "✔" or ""
            btn.Font = Enum.Font.Code
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextSize = 12
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

            local clickZone = Instance.new("TextButton", frame)
            clickZone.Size = UDim2.new(1, 0, 1, 0)
            clickZone.BackgroundTransparency = 1
            clickZone.Text = ""

            clickZone.MouseButton1Click:Connect(function()
                toggled = not toggled
                btn.Text = toggled and "✔" or ""
                btn.BackgroundColor3 = toggled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(50, 50, 50)
                if cb then pcall(cb, toggled) end
            end)
        end
        function elements:AddToggleL(text, default, cb) addTog(MainFramePage, text, default, cb) end
        function elements:AddToggleR(text, default, cb) addTog(MainFramePage2, text, default, cb) end

        -- 5. Dropdowns
        local function addDrop(parent, title, list, default, cb)
            local dropFrame = Instance.new("Frame", parent)
            dropFrame.Size = UDim2.new(0.98, 0, 0, 52)
            dropFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 6)
            local stroke = Instance.new("UIStroke", dropFrame)
            stroke.Color = Color3.fromRGB(60, 60, 60)

            local tLbl = Instance.new("TextLabel", dropFrame)
            tLbl.Size = UDim2.new(1, -20, 0, 20)
            tLbl.Position = UDim2.new(0, 10, 0, 4)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = title
            tLbl.Font = Enum.Font.Code
            tLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
            tLbl.TextSize = 11
            tLbl.TextXAlignment = Enum.TextXAlignment.Left

            local selBtn = Instance.new("TextButton", dropFrame)
            selBtn.Size = UDim2.new(1, -16, 0, 22)
            selBtn.Position = UDim2.new(0, 8, 0, 25)
            selBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            selBtn.Text = tostring(default or "Select...")
            selBtn.Font = Enum.Font.Code
            selBtn.TextColor3 = Color3.fromRGB(0, 255, 255)
            selBtn.TextSize = 11
            Instance.new("UICorner", selBtn).CornerRadius = UDim.new(0, 4)

            local scroll = Instance.new("ScrollingFrame", dropFrame)
            scroll.Position = UDim2.new(0, 8, 0, 50)
            scroll.Size = UDim2.new(1, -16, 0, 0)
            scroll.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            scroll.ScrollBarThickness = 2
            scroll.Visible = false
            scroll.ZIndex = 50
            Instance.new("UIListLayout", scroll)

            local open = false
            local function toggleDrop()
                open = not open
                scroll.Visible = open
                local extraH = math.min(#list * 24, 120)
                dropFrame.Size = open and UDim2.new(0.98, 0, 0, 55 + extraH) or UDim2.new(0.98, 0, 0, 52)
                scroll.Size = open and UDim2.new(1, -16, 0, extraH) or UDim2.new(1, -16, 0, 0)
                scroll.CanvasSize = UDim2.new(0, 0, 0, #list * 24)
            end

            selBtn.MouseButton1Click:Connect(toggleDrop)

            for _, item in ipairs(list) do
                local itemBtn = Instance.new("TextButton", scroll)
                itemBtn.Size = UDim2.new(1, 0, 0, 24)
                itemBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                itemBtn.Text = tostring(item)
                itemBtn.Font = Enum.Font.Code
                itemBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                itemBtn.TextSize = 11
                itemBtn.ZIndex = 51

                itemBtn.MouseButton1Click:Connect(function()
                    selBtn.Text = tostring(item)
                    toggleDrop()
                    if cb then pcall(cb, item) end
                end)
            end
        end
        function elements:AddDropdownL(title, list, default, cb) addDrop(MainFramePage, title, list, default, cb) end
        function elements:AddDropdownR(title, list, default, cb) addDrop(MainFramePage2, title, list, default, cb) end

        -- 6. Sliders
        local function addSlide(parent, text, min, max, set, cb)
            local val = set or min
            local sFrame = Instance.new("Frame", parent)
            sFrame.Size = UDim2.new(0.98, 0, 0, 48)
            sFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            Instance.new("UICorner", sFrame).CornerRadius = UDim.new(0, 6)
            local stroke = Instance.new("UIStroke", sFrame)
            stroke.Color = Color3.fromRGB(60, 60, 60)

            local label = Instance.new("TextLabel", sFrame)
            label.Size = UDim2.new(0.7, 0, 0, 20)
            label.Position = UDim2.new(0, 10, 0, 4)
            label.BackgroundTransparency = 1
            label.Text = text
            label.Font = Enum.Font.Code
            label.TextColor3 = Color3.fromRGB(225, 225, 225)
            label.TextSize = 11
            label.TextXAlignment = Enum.TextXAlignment.Left

            local valLbl = Instance.new("TextBox", sFrame)
            valLbl.Size = UDim2.new(0.25, 0, 0, 20)
            valLbl.Position = UDim2.new(0.72, 0, 0, 4)
            valLbl.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            valLbl.BackgroundTransparency = 0.4
            valLbl.Text = tostring(val)
            valLbl.Font = Enum.Font.Code
            valLbl.TextColor3 = accentColor
            valLbl.TextSize = 11
            valLbl.TextXAlignment = Enum.TextXAlignment.Center
            valLbl.ClearTextOnFocus = false
            Instance.new("UICorner", valLbl).CornerRadius = UDim.new(0, 4)

            local bar = Instance.new("Frame", sFrame)
            bar.Size = UDim2.new(1, -20, 0, 6)
            bar.Position = UDim2.new(0, 10, 0, 30)
            bar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

            local fill = Instance.new("Frame", bar)
            fill.Size = UDim2.new(math.clamp((val - min) / (max - min), 0, 1), 0, 1, 0)
            fill.BackgroundColor3 = accentColor
            Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

            local btn = Instance.new("TextButton", bar)
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Text = ""

            valLbl.FocusLost:Connect(function()
                local num = tonumber(valLbl.Text)
                if num then
                    val = math.clamp(math.floor(num), min, max)
                    local perc = (val - min) / math.max(max - min, 1)
                    fill.Size = UDim2.new(perc, 0, 1, 0)
                    valLbl.Text = tostring(val)
                    if cb then pcall(cb, val) end
                else
                    valLbl.Text = tostring(val)
                end
            end)

            local dragging = false
            btn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local relX = math.clamp(input.Position.X - bar.AbsolutePosition.X, 0, bar.AbsoluteSize.X)
                    local perc = relX / bar.AbsoluteSize.X
                    val = math.floor(min + (max - min) * perc)
                    fill.Size = UDim2.new(perc, 0, 1, 0)
                    valLbl.Text = tostring(val)
                    if cb then pcall(cb, val) end
                end
            end)
        end
        function elements:AddSliderL(text, min, max, set, cb) addSlide(MainFramePage, text, min, max, set, cb) end
        function elements:AddSliderR(text, min, max, set, cb) addSlide(MainFramePage2, text, min, max, set, cb) end

        -- 7. MultiDropdowns
        function elements:AddMultiDropdownR(title, list, default, cb)
            local selected = {}
            if type(default) == "table" then
                for _, v in ipairs(default) do selected[v] = true end
            end
            local mFrame = Instance.new("Frame", MainFramePage2)
            mFrame.Size = UDim2.new(0.98, 0, 0, 52)
            mFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            Instance.new("UICorner", mFrame).CornerRadius = UDim.new(0, 6)
            local stroke = Instance.new("UIStroke", mFrame)
            stroke.Color = Color3.fromRGB(60, 60, 60)

            local tLbl = Instance.new("TextLabel", mFrame)
            tLbl.Size = UDim2.new(1, -20, 0, 20)
            tLbl.Position = UDim2.new(0, 10, 0, 4)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = title
            tLbl.Font = Enum.Font.Code
            tLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
            tLbl.TextSize = 11
            tLbl.TextXAlignment = Enum.TextXAlignment.Left

            local selBtn = Instance.new("TextButton", mFrame)
            selBtn.Size = UDim2.new(1, -16, 0, 22)
            selBtn.Position = UDim2.new(0, 8, 0, 25)
            selBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            selBtn.Text = "Multi Select..."
            selBtn.Font = Enum.Font.Code
            selBtn.TextColor3 = Color3.fromRGB(0, 255, 255)
            selBtn.TextSize = 11
            Instance.new("UICorner", selBtn).CornerRadius = UDim.new(0, 4)

            local scroll = Instance.new("ScrollingFrame", mFrame)
            scroll.Position = UDim2.new(0, 8, 0, 50)
            scroll.Size = UDim2.new(1, -16, 0, 0)
            scroll.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            scroll.ScrollBarThickness = 2
            scroll.Visible = false
            scroll.ZIndex = 50
            Instance.new("UIListLayout", scroll)

            local open = false
            local function toggleDrop()
                open = not open
                scroll.Visible = open
                local extraH = math.min(#list * 24, 120)
                mFrame.Size = open and UDim2.new(0.98, 0, 0, 55 + extraH) or UDim2.new(0.98, 0, 0, 52)
                scroll.Size = open and UDim2.new(1, -16, 0, extraH) or UDim2.new(1, -16, 0, 0)
                scroll.CanvasSize = UDim2.new(0, 0, 0, #list * 24)
            end

            selBtn.MouseButton1Click:Connect(toggleDrop)

            for _, item in ipairs(list) do
                local itemBtn = Instance.new("TextButton", scroll)
                itemBtn.Size = UDim2.new(1, 0, 0, 24)
                itemBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                itemBtn.Text = (selected[item] and "☑ " or "☐ ") .. tostring(item)
                itemBtn.Font = Enum.Font.Code
                itemBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                itemBtn.TextSize = 11
                itemBtn.ZIndex = 51

                itemBtn.MouseButton1Click:Connect(function()
                    selected[item] = not selected[item]
                    itemBtn.Text = (selected[item] and "☑ " or "☐ ") .. tostring(item)
                    local out = {}
                    for k, v in pairs(selected) do
                        if v then table.insert(out, k) end
                    end
                    if cb then pcall(cb, out) end
                end)
            end
        end

        return elements
    end

    return uitab
end

return Update
