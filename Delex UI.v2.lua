-- Original library: ZeroHub UI, Copyright (c) 2026 Zero Hub.
-- https://github.com/ZeroHubX2/TEST1 | MIT License (see LICENSE).

-- DISPLAY CONFIG

-- Pass a table to the loaded script. Example:
-- loadstring(source)({ SubTitle = "My Game", SubCaption = "READY" })
local DisplayConfig = ...
if type(DisplayConfig) ~= "table" then
    DisplayConfig = {}
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- SERVICES

local cloneref = cloneref or function(instance)
    return instance
end

local Players = cloneref(game:GetService("Players"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local HttpService = cloneref(game:GetService("HttpService"))
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/latavee1399-dev/Zero-UI/refs/heads/main/Zero_X_Delex.lua"))()

-- FUNCTIONS

local function JoinServer(serverId)
    local success, message = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, serverId, LocalPlayer)
    end)

    if not success then
        warn("Delex Hub: " .. tostring(message))
    end
end

local function Rejoin()
    JoinServer(game.JobId)
end

local function ServerHop()
    local url = ("https://games.roblox.com/v1/games/%d/servers/Public?excludeFullGames=true&limit=100"):format(game.PlaceId)
    local cursor

    for _ = 1, 5 do
        local pageUrl = cursor and (url .. "&cursor=" .. HttpService:UrlEncode(cursor)) or url
        local success, page = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(pageUrl))
        end)

        if not success or type(page) ~= "table" or type(page.data) ~= "table" then
            warn("Delex Hub: Could not load public servers.")
            return
        end

        for _, server in ipairs(page.data) do
            if server.id ~= game.JobId and server.playing < server.maxPlayers then
                JoinServer(server.id)
                return
            end
        end

        cursor = page.nextPageCursor
        if not cursor or cursor == "" then
            break
        end
    end

    warn("Delex Hub: No other public server with room was found.")
end

local function LeaveGame()
    LocalPlayer:Kick("You left the game.")
end

local Window = UI:CreateWindow({
    Title = "Delex Hub",
    SubTitle = type(DisplayConfig.SubTitle) == "string" and DisplayConfig.SubTitle or "Voxel Wars",
    SubCaption = type(DisplayConfig.SubCaption) == "string" and DisplayConfig.SubCaption or "NOW FARMING",
    Wordmark = "rbxassetid://108554295025326",
    WordmarkHeight = 40,
    Logo = "rbxassetid://97074562899662",
    Credit = "Copyright (c) 2026 Zero Hub",
    ToggleKey = Enum.KeyCode.RightControl,
    ConfigFolder = "Delex Hub/Voxel Zero",
    CloseNote = "Auto farm stops and the window closes.",
})
-- TAB ORDER

-- Register every new tab in MiddleTabs, in display order.
-- Example: { Title = "Main", Icon = "home" },
-- Add its content through Tabs["Main"]. Only call Window:AddTab in this block.
-- Dashboard and Setting are reserved and always bracket the middle tabs.
local MiddleTabs = {}

local Dashboard = Window:AddTab({ Title = "Dashboard", Icon = "chart" })
local Tabs = { Dashboard = Dashboard }

Window:AddSection()

local MiddleTabCount = 0
local function AddMiddleTab(tabConfig)
    local title = tabConfig.Title
    assert(title ~= "Dashboard" and title ~= "Setting", "Dashboard and Setting are reserved tab names")
    assert(Tabs[title] == nil, "Duplicate tab title: " .. title)
    local tab = Window:AddTab(tabConfig)
    Tabs[title] = tab
    MiddleTabCount = MiddleTabCount + 1
    return tab
end

for _, tabConfig in ipairs(MiddleTabs) do
    AddMiddleTab(tabConfig)
end

-- External loaders add tabs here before Setting is created.
-- Call addTab during AddTabs, before returning from the callback.
if type(DisplayConfig.AddTabs) == "function" then
    local acceptingTabs = true
    local success, message = pcall(DisplayConfig.AddTabs, function(tabConfig)
        assert(acceptingTabs, "AddTabs has already finished")
        return AddMiddleTab(tabConfig)
    end)
    acceptingTabs = false
    if not success then
        warn("Delex Hub: AddTabs failed: " .. tostring(message))
    end
end

if MiddleTabCount > 0 then
    Window:AddSection()
end

local Setting = Window:AddTab({
    Title = "Setting",
    Icon = "settings",
    Description = "Themes, controls, audio and profiles",
})
Tabs.Setting = Setting

-- DASHBOARD

Dashboard:AddStatTiles()
Dashboard:AddGameCard({
    Buttons = {
        { Title = "Rejoin", Callback = Rejoin },
        { Title = "Server Hop", Callback = ServerHop },
        { Title = "Leave Game", Callback = LeaveGame, Danger = true },
    },
})

-- ConfigureDashboard replaces the demo cards. Stat Tiles and Map stay above it.
if type(DisplayConfig.ConfigureDashboard) == "function" then
    local success, message = pcall(DisplayConfig.ConfigureDashboard, Dashboard, UI)
    if not success then
        warn("Delex Hub: ConfigureDashboard failed: " .. tostring(message))
    end
else
    local Hero = Dashboard:AddHero({ Title = "Current run" })
    Hero:Set({ main = "Wave 4", sub = "Shibuya", badge = "ACTIVE", badgeColor = UI.Colors.Good })
    Hero:SetBar(1, "Health", 82, UI.Colors.Good)

    local Stats = Dashboard:AddStats({ { "fps", "Framerate" } })
    Stats:Set("fps", 60, "Smooth", UI.Colors.Good)

    local Graph = Dashboard:AddGraph({ Title = "Frame rate", Points = 40, Max = 60 })
    Graph:Push(UI.FPS, UI.FPS .. " FPS")

    Dashboard:AddSection("Quick actions")
    Dashboard:AddActions({
        { Title = "Auto Farm", Bind = "AutoFarm", OnText = "On - farming", OffText = "Off" },
        { Title = "Retry", Description = "On the end screen", ButtonText = "Go", Callback = retry },
    })

    --
end

-- (SETTINGS marker removed: it was a bare identifier on line 183, not a comment)



local SettingTranslations = {
    ["Themes"] = "ธีม",
    ["Appearance"] = "หน้าตาและเสียง",
    ["Show / hide key"] = "ปุ่มลัดซ่อน / แสดง",
    ["Animations & effects"] = "แอนิเมชันและเอฟเฟกต์",
    ["UI sounds"] = "เสียง UI",
    ["Volume"] = "ระดับเสียง",
    ["Profiles"] = "โปรไฟล์",
    ["Profile name"] = "ชื่อโปรไฟล์",
    ["Saved profiles"] = "โปรไฟล์ที่บันทึกไว้",
    ["Save profile"] = "บันทึกโปรไฟล์",
    ["Load profile"] = "โหลดโปรไฟล์",
    ["Delete profile"] = "ลบโปรไฟล์",
    ["Config"] = "จัดการค่าตั้งต้น",
    ["Auto save settings"] = "บันทึกการตั้งค่าอัตโนมัติ",
    ["Save now"] = "บันทึกตอนนี้",
    ["Reload saved settings"] = "โหลดการตั้งค่าที่บันทึกไว้",
    ["Mouse"] = "เมาส์",
    ["Free mouse while this window is open"] = "ปลดล็อกเมาส์ขณะเปิดหน้าต่าง",
    ["Player"] = "ผู้เล่น",
    ["Anti-AFK"] = "กัน AFK",
}
local SettingEnglish = {}
for english, thai in pairs(SettingTranslations) do
    SettingEnglish[thai] = english
end

Setting:AddThemePicker()

Setting:AddSection("Appearance")
Setting:AddDropdown("UILanguage", {
    Title = "Language / ภาษา",
    Values = { "English", "ภาษาไทย" },
    Default = "English",
    Callback = function(language)
        local translations = language == "ภาษาไทย" and SettingTranslations or SettingEnglish
        for _, object in ipairs(UI.GUI:GetDescendants()) do
            if object:IsA("TextLabel") or object:IsA("TextButton") then
                local translated = translations[object.Text]
                if translated then
                    object.Text = translated
                end
            end
        end
    end,
})
Setting:AddKeybind({ Title = "Show / hide key", Default = UI.ToggleKey })
Setting:AddToggle("UIEffects", {
    Title = "Animations & effects",
    Default = UI.FX,
    Callback = function(enabled)
        UI:SetEffects(enabled)
    end,
})
Setting:AddToggle("UISound", {
    Title = "UI sounds",
    Default = UI.SoundOn,
    Callback = function(enabled)
        UI:SetSounds(enabled)
    end,
})
Setting:AddSlider("UIVolume", {
    Title = "Volume",
    Min = 0,
    Max = 2,
    Default = UI.Volume,
    Rounding = 1,
    Callback = function(volume)
        UI:SetVolume(volume)
    end,
})

Setting:AddSection("Mouse")
local MouseModal = Instance.new("TextButton")
MouseModal.Name = "DelexFreeMouse"
MouseModal.Size = UDim2.fromOffset(1, 1)
MouseModal.BackgroundTransparency = 1
MouseModal.Text = ""
MouseModal.Selectable = false
MouseModal.Active = false
MouseModal.AutoButtonColor = false
MouseModal.Parent = UI.GUI:FindFirstChild("Window")

Setting:AddToggle("UIFreeMouse", {
    Title = "Free mouse while this window is open",
    Default = false,
    Callback = function(enabled)
        MouseModal.Modal = enabled
    end,
})

Setting:AddSection("Player")
Setting:AddToggle("UIAntiAFK", {
    Title = "Anti-AFK",
    Default = false,
})

table.insert(UI.Conns, LocalPlayer.Idled:Connect(function()
    if not UI.Options.UIAntiAFK.Value then
        return
    end

    local ok = pcall(function()
        local VirtualUser = game:GetService("VirtualUser")
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.zero)
    end)

    if not ok then
        UI.Options.UIAntiAFK:SetValue(false)
        UI:Notify({
            Title = "Anti-AFK unavailable",
            Content = "This client does not allow VirtualUser input.",
            Group = "Setting",
        })
    end
end))

Setting:AddConfigManager()

Setting:AddSection("Config")
Setting:AddToggle("UIAutoSave", {
    Title = "Auto save settings",
    Default = UI.AutoSave,
    Callback = function(enabled)
        UI.AutoSave = enabled
    end,
})
Setting:AddButton({
    Title = "Save now",
    ButtonText = "Save",
    Callback = function()
        local ok, message = UI:SaveConfig("config")
        UI:Notify({
            Title = ok and "Settings saved" or "Could not save settings",
            Content = ok and "Current settings were saved." or tostring(message),
            Group = "Setting",
        })
    end,
})
Setting:AddButton({
    Title = "Reload saved settings",
    ButtonText = "Load",
    Callback = function()
        local ok, message = UI:LoadConfig("config")
        UI:Notify({
            Title = ok and "Settings loaded" or "Could not load settings",
            Content = ok and "Saved settings were applied." or tostring(message),
            Group = "Setting",
        })
    end,
})

UI:LoadConfig("config")

task.spawn(function()
    while not UI.Unloaded do
        if UI.Options.AutoFarm and UI.Options.AutoFarm.Value then
            print("farming...")
        end
        task.wait(1)
    end
end)
