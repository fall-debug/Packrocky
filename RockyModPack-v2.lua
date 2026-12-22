-- ROCKY MOD PACK v2.0 // ALL-IN-ONE HUB (MOBILE EXECUTOR FIX)
-- Author: fall-debug (#ROCKYLAB x #CASPERLAB x PP7)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- Fungsi aman mencari parent UI untuk Executor HP (Delta, Arceus X, Codex, dll.)
local function GetSafeUI()
    if typeof(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    local okCore, _ = pcall(function() return CoreGui.Name end)
    if okCore then return CoreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local uiParent = GetSafeUI()

-- Hapus UI lama jika sudah terbuka
for _, parent in ipairs({uiParent, CoreGui, LocalPlayer:FindFirstChild("PlayerGui")}) do
    if parent and parent:FindFirstChild("RockyModPack_AIO") then
        parent.RockyModPack_AIO:Destroy()
    end
end

-- State Fitur
local State = {
    AntiFling = false,
    AntiVoid = false,
    AntiSit = false,
    PP7Detector = false,
    Fly = false,
    FlySpeed = 60,
    NoClip = false,
    AirPlatform = false,
    WalkSpeed = 16,
    JumpPower = 50,
    SelectedTarget = nil,
    Spectating = false,
    Blacklist = {},
    HidePlayers = false
}

local DetectedCache = {}
local SafePosition = Vector3.new(0, 50, 0)

-- Setup ScreenGui dengan Fallback
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RockyModPack_AIO"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local attached = pcall(function()
    ScreenGui.Parent = uiParent
end)
if not attached or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Tombol Floating Toggle [ ROCKY ]
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 90, 0, 32)
ToggleBtn.Position = UDim2.new(0.04, 0, 0.22, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 65, 65)
ToggleBtn.Font = Enum.Font.Code
ToggleBtn.TextSize = 13
ToggleBtn.Text = "[ ROCKY ]"
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)
local tStroke = Instance.new("UIStroke", ToggleBtn)
tStroke.Color = Color3.fromRGB(255, 65, 65)
tStroke.Thickness = 1.5

-- Main Frame (Ukuran pas untuk layar HP)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 440, 0, 275)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -137)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 15, 19)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local mStroke = Instance.new("UIStroke", MainFrame)
mStroke.Color = Color3.fromRGB(220, 45, 45)
mStroke.Thickness = 1.5

-- Header + Live FPS & Ping
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = Color3.fromRGB(20, 23, 29)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.6, 0, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ROCKY MOD PACK // #CASPERLAB"
Title.TextColor3 = Color3.fromRGB(255, 75, 75)
Title.Font = Enum.Font.Code
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local StatsLabel = Instance.new("TextLabel")
StatsLabel.Size = UDim2.new(0.35, -35, 1, 0)
StatsLabel.Position = UDim2.new(0.65, 0, 0, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.Text = "FPS: 60 | PING: 0ms"
StatsLabel.TextColor3 = Color3.fromRGB(0, 255, 140)
StatsLabel.Font = Enum.Font.Code
StatsLabel.TextSize = 11
StatsLabel.TextXAlignment = Enum.TextXAlignment.Right
StatsLabel.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 24)
CloseBtn.Position = UDim2.new(1, -31, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Font = Enum.Font.Code
CloseBtn.TextSize = 12
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

-- Tab Bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 28)
TabBar.Position = UDim2.new(0, 8, 0, 40)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout", TabBar)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 5)

-- Content Area
local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -16, 1, -76)
ContentHolder.Position = UDim2.new(0, 8, 0, 72)
ContentHolder.BackgroundColor3 = Color3.fromRGB(18, 21, 26)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 6)

-- Notifikasi PP7 / System Alert
local function Notify(title, msg, color)
    local Notif = Instance.new("Frame")
    Notif.Size = UDim2.new(0, 230, 0, 46)
    Notif.Position = UDim2.new(1, -240, 1, -60)
    Notif.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
    Notif.Parent = ScreenGui
    Instance.new("UICorner", Notif).CornerRadius = UDim.new(0, 6)
    local s = Instance.new("UIStroke", Notif)
    s.Color = color or Color3.fromRGB(255, 65, 65)

    local t1 = Instance.new("TextLabel", Notif)
    t1.Size = UDim2.new(1, -10, 0, 20)
    t1.Position = UDim2.new(0, 8, 0, 3)
    t1.BackgroundTransparency = 1
    t1.Text = title
    t1.TextColor3 = color or Color3.fromRGB(255, 75, 75)
    t1.Font = Enum.Font.Code
    t1.TextSize = 11
    t1.TextXAlignment = Enum.TextXAlignment.Left

    local t2 = Instance.new("TextLabel", Notif)
    t2.Size = UDim2.new(1, -10, 0, 20)
    t2.Position = UDim2.new(0, 8, 0, 22)
    t2.BackgroundTransparency = 1
    t2.Text = msg
    t2.TextColor3 = Color3.fromRGB(230, 230, 230)
    t2.Font = Enum.Font.Code
    t2.TextSize = 11
    t2.TextXAlignment = Enum.TextXAlignment.Left

    task.delay(3.5, function()
        if Notif then Notif:Destroy() end
    end)
end

-- Sistem Pembuat Tab
local Pages = {}
local TabButtons = {}

local function CreatePage(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.2, -4, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(180, 180, 180)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.Parent = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -10, 1, -10)
    page.Position = UDim2.new(0, 5, 0, 5)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentHolder

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        for _, b in pairs(TabButtons) do
            b.BackgroundColor3 = Color3.fromRGB(26, 30, 38)
            b.TextColor3 = Color3.fromRGB(180, 180, 180)
        end
        page.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(210, 45, 45)
        btn.TextColor3 = Color3.new(1, 1, 1)
    end)

    Pages[name] = page
    TabButtons[name] = btn
    return page
end

-- Helper UI Components
local function AddToggle(parent, text, default, callback)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -4, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(25, 29, 36)
    row.Text = ""
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.7, 0, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "> " .. text
    lbl.TextColor3 = Color3.fromRGB(235, 235, 235)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local status = Instance.new("TextLabel", row)
    status.Size = UDim2.new(0.28, -10, 1, 0)
    status.Position = UDim2.new(0.72, 0, 0, 0)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.Code
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Right

    local enabled = default
    local function refresh()
        status.Text = enabled and "[ ON ]" or "[ OFF ]"
        status.TextColor3 = enabled and Color3.fromRGB(0, 255, 140) or Color3.fromRGB(255, 80, 80)
    end
    refresh()

    row.MouseButton1Click:Connect(function()
        enabled = not enabled
        refresh()
        callback(enabled)
    end)
    return function(val) enabled = val; refresh(); callback(enabled) end
end

local function AddStepper(parent, text, minVal, maxVal, step, defaultVal, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -4, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(25, 29, 36)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local val = defaultVal
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.6, 0, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. val
    lbl.TextColor3 = Color3.fromRGB(235, 235, 235)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local minus = Instance.new("TextButton", row)
    minus.Size = UDim2.new(0, 32, 0, 24)
    minus.Position = UDim2.new(1, -74, 0, 4)
    minus.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
    minus.Text = "-"
    minus.TextColor3 = Color3.new(1, 1, 1)
    minus.Font = Enum.Font.Code
    Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 4)

    local plus = Instance.new("TextButton", row)
    plus.Size = UDim2.new(0, 32, 0, 24)
    plus.Position = UDim2.new(1, -38, 0, 4)
    plus.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
    plus.Text = "+"
    plus.TextColor3 = Color3.new(1, 1, 1)
    plus.Font = Enum.Font.Code
    Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 4)

    minus.MouseButton1Click:Connect(function()
        val = math.max(minVal, val - step)
        lbl.Text = text .. ": " .. val
        callback(val)
    end)

    plus.MouseButton1Click:Connect(function()
        val = math.min(maxVal, val + step)
        lbl.Text = text .. ": " .. val
        callback(val)
    end)
end

local function AddActionBtn(parent, text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 32)
    btn.BackgroundColor3 = color or Color3.fromRGB(35, 40, 50)
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Buat 5 Tab Utama
local TabProtector = CreatePage("PROTECTOR")
local TabMovement  = CreatePage("MOVEMENT")
local TabPlayers   = CreatePage("PLAYERS")
local TabUtility   = CreatePage("UTILITY")
local TabTerminal  = CreatePage("TERMINAL")

-- ================= 1. TAB PROTECTOR (Aerock + PP7) =================
AddToggle(TabProtector, "Anti-Fling Shield", false, function(v) State.AntiFling = v end)
AddToggle(TabProtector, "Anti-Void Auto Recovery", false, function(v) State.AntiVoid = v end)
AddToggle(TabProtector, "Anti-Sit & Anti-Freeze", false, function(v) State.AntiSit = v end)
AddToggle(TabProtector, "PP7 Scripter Detector", false, function(v)
    State.PP7Detector = v
    if v then DetectedCache = {} end
end)
AddActionBtn(TabProtector, "< Simpan Titik Aman Sekarang >", Color3.fromRGB(160, 40, 40), function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        SafePosition = LocalPlayer.Character.HumanoidRootPart.Position
        Notify("ROCKY PROTECTOR", "Titik aman tersimpan!", Color3.fromRGB(0, 255, 140))
    end
end)

-- ================= 2. TAB MOVEMENT (Aero Fly + Player) =================
local FlyBV, FlyBG
local function ToggleFly(v)
    State.Fly = v
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if v and hrp and hum then
        hum.PlatformStand = true
        FlyBV = Instance.new("BodyVelocity", hrp)
        FlyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        FlyBG = Instance.new("BodyGyro", hrp)
        FlyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        FlyBG.P = 9e4
    else
        if FlyBV then FlyBV:Destroy(); FlyBV = nil end
        if FlyBG then FlyBG:Destroy(); FlyBG = nil end
        if hum then hum.PlatformStand = false end
    end
end

local setFlyUI = AddToggle(TabMovement, "Aero Fly Mode", false, ToggleFly)
AddStepper(TabMovement, "Aero Fly Velocity", 20, 300, 15, 60, function(v) State.FlySpeed = v end)
local setNoclipUI = AddToggle(TabMovement, "NoClip (Tembus Dinding)", false, function(v) State.NoClip = v end)
AddToggle(TabMovement, "Air Platform (Pijakan Udara)", false, function(v) State.AirPlatform = v end)
AddStepper(TabMovement, "WalkSpeed", 16, 250, 10, 16, function(v) State.WalkSpeed = v end)
AddStepper(TabMovement, "JumpPower", 50, 300, 20, 50, function(v) State.JumpPower = v end)

-- ================= 3. TAB PLAYERS (Target + Blacklist) =================
local TargetLabel = Instance.new("TextLabel", TabPlayers)
TargetLabel.Size = UDim2.new(1, -4, 0, 28)
TargetLabel.BackgroundColor3 = Color3.fromRGB(25, 29, 36)
TargetLabel.Text = "Target: Belum Dipilih"
TargetLabel.TextColor3 = Color3.fromRGB(0, 220, 255)
TargetLabel.Font = Enum.Font.Code
TargetLabel.TextSize = 12
Instance.new("UICorner", TargetLabel).CornerRadius = UDim.new(0, 5)

local targetIdx = 0
AddActionBtn(TabPlayers, "< Ganti Target Player >", Color3.fromRGB(40, 48, 60), function()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p) end
    end
    if #list == 0 then
        TargetLabel.Text = "Target: Server Sepi"
        State.SelectedTarget = nil
        return
    end
    targetIdx = (targetIdx % #list) + 1
    State.SelectedTarget = list[targetIdx]
    TargetLabel.Text = "Target: " .. State.SelectedTarget.Name
end)

AddActionBtn(TabPlayers, "< Teleport ke Target >", Color3.fromRGB(170, 45, 45), function()
    local t = State.SelectedTarget
    if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character then
        LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
    end
end)

AddToggle(TabPlayers, "Spectate Target", false, function(v)
    State.Spectating = v
    if not v and LocalPlayer.Character then
        workspace.CurrentCamera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    end
end)

AddActionBtn(TabPlayers, "< Tambah / Hapus Target dari Blacklist >", Color3.fromRGB(130, 35, 35), function()
    local t = State.SelectedTarget
    if not t then return end
    if State.Blacklist[t.Name] then
        State.Blacklist[t.Name] = nil
        Notify("BLACKLIST", t.Name .. " dihapus dari blacklist.", Color3.fromRGB(0, 255, 140))
    else
        State.Blacklist[t.Name] = true
        Notify("BLACKLIST", t.Name .. " masuk blacklist!", Color3.fromRGB(255, 65, 65))
    end
end)

-- ================= 4. TAB UTILITY (Coral FPS Booster) =================
AddActionBtn(TabUtility, "< Boost FPS (Hapus Shadow & Efek) >", Color3.fromRGB(20, 130, 85), function()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
            v.Enabled = false
        elseif v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
        end
    end
    Notify("CORAL FPS", "Boost FPS Aktif!", Color3.fromRGB(0, 255, 140))
end)

AddToggle(TabUtility, "Hide Other Players", false, function(v)
    State.HidePlayers = v
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            for _, part in ipairs(p.Character:GetDescendants()) do
                if part:IsA("BasePart") or part:IsA("Decal") then
                    part.LocalTransparencyModifier = v and 1 or 0
                end
            end
        end
    end
end)

AddActionBtn(TabUtility, "< Unlock FPS Cap (240 FPS) >", Color3.fromRGB(40, 48, 60), function()
    if typeof(setfpscap) == "function" then
        setfpscap(240)
        Notify("CORAL FPS", "FPS Cap di-unlock ke 240!", Color3.fromRGB(0, 255, 140))
    else
        Notify("CORAL FPS", "Executor tidak mendukung setfpscap.", Color3.fromRGB(255, 200, 0))
    end
end)

-- ================= 5. TAB TERMINAL (Commandrocky) =================
local ConsoleOut = Instance.new("TextLabel", TabTerminal)
ConsoleOut.Size = UDim2.new(1, -4, 0, 110)
ConsoleOut.BackgroundColor3 = Color3.fromRGB(10, 12, 15)
ConsoleOut.TextColor3 = Color3.fromRGB(0, 255, 140)
ConsoleOut.Font = Enum.Font.Code
ConsoleOut.TextSize = 11
ConsoleOut.TextXAlignment = Enum.TextXAlignment.Left
ConsoleOut.TextYAlignment = Enum.TextYAlignment.Top
ConsoleOut.TextWrapped = true
ConsoleOut.Text = "ROCKYLAB TERMINAL READY // Ketik ;cmds untuk daftar perintah."
Instance.new("UICorner", ConsoleOut).CornerRadius = UDim.new(0, 5)

local CmdInput = Instance.new("TextBox", TabTerminal)
CmdInput.Size = UDim2.new(1, -4, 0, 32)
CmdInput.BackgroundColor3 = Color3.fromRGB(25, 29, 36)
CmdInput.PlaceholderText = "Ketik command (cth: ;fly / ;speed 80 / ;cmds)"
CmdInput.Text = ""
CmdInput.TextColor3 = Color3.new(1, 1, 1)
CmdInput.Font = Enum.Font.Code
CmdInput.TextSize = 12
Instance.new("UICorner", CmdInput).CornerRadius = UDim.new(0, 5)

AddActionBtn(TabTerminal, "< EXEC COMMAND >", Color3.fromRGB(0, 160, 100), function()
    local raw = CmdInput.Text:lower()
    CmdInput.Text = ""
    local args = string.split(raw, " ")
    local cmd = args[1]

    if cmd == ";cmds" then
        ConsoleOut.Text = "COMMANDS:\n;fly | ;unfly | ;noclip | ;unnoclip\n;speed [angka] | ;jump [angka]\n;tp [nama] | ;safe"
    elseif cmd == ";fly" then
        setFlyUI(true)
        ConsoleOut.Text = "> Aero Fly diaktifkan."
    elseif cmd == ";unfly" then
        setFlyUI(false)
        ConsoleOut.Text = "> Aero Fly dimatikan."
    elseif cmd == ";noclip" then
        setNoclipUI(true)
        ConsoleOut.Text = "> NoClip aktif."
    elseif cmd == ";unnoclip" then
        setNoclipUI(false)
        ConsoleOut.Text = "> NoClip nonaktif."
    elseif cmd == ";speed" and tonumber(args[2]) then
        State.WalkSpeed = tonumber(args[2])
        ConsoleOut.Text = "> WalkSpeed diubah ke " .. args[2]
    elseif cmd == ";jump" and tonumber(args[2]) then
        State.JumpPower = tonumber(args[2])
        ConsoleOut.Text = "> JumpPower diubah ke " .. args[2]
    elseif cmd == ";safe" and LocalPlayer.Character then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(SafePosition)
        ConsoleOut.Text = "> Teleport ke titik aman."
    elseif cmd == ";tp" and args[2] then
        for _, p in ipairs(Players:GetPlayers()) do
            if string.find(p.Name:lower(), args[2]) and p.Character then
                LocalPlayer.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame
                ConsoleOut.Text = "> Teleport ke " .. p.Name
                return
            end
        end
        ConsoleOut.Text = "> Player tidak ditemukan."
    else
        ConsoleOut.Text = "> Perintah tidak dikenal. Ketik ;cmds"
    end
end)

-- ================= RUNTIME LOOPS =================
local AirPart = Instance.new("Part")
AirPart.Size = Vector3.new(6, 1, 6)
AirPart.Anchored = true
AirPart.Transparency = 0.6
AirPart.Color = Color3.fromRGB(255, 65, 65)
AirPart.Material = Enum.Material.Neon

-- Update FPS & Ping (Dilindungi pcall agar anti-crash)
local frames = 0
local lastTick = tick()
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick() - lastTick >= 1 then
        local okPing, pingVal = pcall(function()
            return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        local ping = okPing and pingVal or 0
        StatsLabel.Text = string.format("FPS: %d | PING: %dms", frames, ping)
        frames = 0
        lastTick = tick()
    end

    -- Fly Movement
    if State.Fly and FlyBV and FlyBG and LocalPlayer.Character then
        local cam = workspace.CurrentCamera
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        FlyBG.CFrame = cam.CFrame
        if hum and hum.MoveDirection.Magnitude > 0 then
            FlyBV.Velocity = cam.CFrame.LookVector * State.FlySpeed
        else
            FlyBV.Velocity = Vector3.new(0, 0, 0)
        end
    end

    -- Spectate
    if State.Spectating and State.SelectedTarget and State.SelectedTarget.Character then
        local hum = State.SelectedTarget.Character:FindFirstChildOfClass("Humanoid")
        if hum then workspace.CurrentCamera.CameraSubject = hum end
    end
end)

RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if hum then
        if State.WalkSpeed ~= 16 then hum.WalkSpeed = State.WalkSpeed end
        if State.JumpPower ~= 50 then hum.JumpPower = State.JumpPower end
        if State.AntiSit then hum.Sit = false end
    end

    -- NoClip
    if State.NoClip and char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    -- Air Platform
    if State.AirPlatform and hrp then
        AirPart.Parent = workspace
        AirPart.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3.5, hrp.Position.Z)
    else
        AirPart.Parent = nil
    end

    -- Anti-Void
    if State.AntiVoid and hrp and hrp.Position.Y < -50 then
        hrp.CFrame = CFrame.new(SafePosition)
        hrp.Velocity = Vector3.zero
    end

    -- Anti-Fling & PP7 Detector
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local pHum = p.Character:FindFirstChildOfClass("Humanoid")
            if State.AntiFling then
                for _, part in ipairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
            if State.PP7Detector and pHum and pHum.WalkSpeed > 28 and not DetectedCache[p.Name] then
                DetectedCache[p.Name] = true
                Notify("PP7 // SCRIPTER DETECTED", p.Name .. " - SpeedHack (" .. math.floor(pHum.WalkSpeed) .. ")", Color3.fromRGB(255, 65, 65))
            end
        end
    end
end)

-- Alert otomatis saat pemain blacklist masuk server
Players.PlayerAdded:Connect(function(p)
    if State.Blacklist[p.Name] then
        Notify("BLACKLIST ALERT!", "Target " .. p.Name .. " baru masuk server!", Color3.fromRGB(255, 50, 50))
    end
end)

-- Buka Tab pertama secara default & Kontrol Tombol
TabButtons["PROTECTOR"].BackgroundColor3 = Color3.fromRGB(210, 45, 45)
TabButtons["PROTECTOR"].TextColor3 = Color3.new(1, 1, 1)
Pages["PROTECTOR"].Visible = true

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

Notify("ROCKY MOD PACK", "Berhasil dimuat! Klik [ ROCKY ] untuk buka/tutup.", Color3.fromRGB(0, 255, 140))
