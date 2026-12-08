--// config settings
--getgenv().config = {
--    old_console  = true,
--    old_plist    = true,
--    old_graphics = true,
--    legacy_chat  = true,
--    dev          = true,
--}

--getgenv().theme = "Classic 2016" -- Options: "Classic 2016", "Midnight", "Synapse X", "Cyberpunk"

--getgenv().mods = { fps_counter = false, built_in_silentre = false, c00l_mode = false }

--// ============================================================
--// THEMES
--// ============================================================
local THEMES = {
    ["Classic 2016"] = {
        topbar_bg = Color3.fromRGB(31, 31, 31), topbar_transparency = 0.5,
        chat_bg = Color3.new(0, 0, 0), chat_transparency = 0.7,
        chat_text = Color3.new(1, 1, 1), chat_bar_box = Color3.new(1, 1, 1),
        chat_bar_text = Color3.new(0, 0, 0), chat_font = Enum.Font.SourceSansBold,
        plist_bg = Color3.fromRGB(31, 31, 31), plist_transparency = 0.5,
        plist_text = Color3.new(1, 1, 1), plist_select = Color3.fromRGB(0, 255, 255),
        plist_font = Enum.Font.SourceSans,
        health_bg = Color3.fromRGB(228, 236, 246), health_fill = Color3.fromRGB(27, 252, 107),
        health_text = Color3.new(1, 1, 1), health_font = Enum.Font.SourceSansBold,
    },
    ["Midnight"] = {
        topbar_bg = Color3.fromRGB(20, 20, 25), topbar_transparency = 0.3,
        chat_bg = Color3.fromRGB(15, 15, 20), chat_transparency = 0.5,
        chat_text = Color3.fromRGB(220, 220, 230), chat_bar_box = Color3.fromRGB(40, 40, 50),
        chat_bar_text = Color3.fromRGB(200, 200, 210), chat_font = Enum.Font.GothamBold,
        plist_bg = Color3.fromRGB(20, 20, 25), plist_transparency = 0.3,
        plist_text = Color3.fromRGB(220, 220, 230), plist_select = Color3.fromRGB(80, 60, 200),
        plist_font = Enum.Font.Gotham,
        health_bg = Color3.fromRGB(40, 40, 50), health_fill = Color3.fromRGB(100, 200, 100),
        health_text = Color3.fromRGB(220, 220, 230), health_font = Enum.Font.GothamBold,
    },
    ["Synapse X"] = {
        topbar_bg = Color3.fromRGB(45, 45, 48), topbar_transparency = 0.2,
        chat_bg = Color3.fromRGB(30, 30, 30), chat_transparency = 0.4,
        chat_text = Color3.fromRGB(255, 255, 255), chat_bar_box = Color3.fromRGB(60, 60, 60),
        chat_bar_text = Color3.fromRGB(255, 255, 255), chat_font = Enum.Font.SourceSansBold,
        plist_bg = Color3.fromRGB(45, 45, 48), plist_transparency = 0.2,
        plist_text = Color3.fromRGB(255, 255, 255), plist_select = Color3.fromRGB(0, 120, 215),
        plist_font = Enum.Font.SourceSans,
        health_bg = Color3.fromRGB(60, 60, 60), health_fill = Color3.fromRGB(0, 180, 0),
        health_text = Color3.fromRGB(255, 255, 255), health_font = Enum.Font.SourceSansBold,
    },
    ["Cyberpunk"] = {
        topbar_bg = Color3.fromRGB(10, 0, 20), topbar_transparency = 0.4,
        chat_bg = Color3.fromRGB(5, 0, 10), chat_transparency = 0.6,
        chat_text = Color3.fromRGB(0, 255, 255), chat_bar_box = Color3.fromRGB(255, 0, 100),
        chat_bar_text = Color3.fromRGB(255, 255, 255), chat_font = Enum.Font.Code,
        plist_bg = Color3.fromRGB(10, 0, 20), plist_transparency = 0.4,
        plist_text = Color3.fromRGB(0, 255, 255), plist_select = Color3.fromRGB(255, 0, 100),
        plist_font = Enum.Font.Code,
        health_bg = Color3.fromRGB(20, 0, 40), health_fill = Color3.fromRGB(255, 0, 100),
        health_text = Color3.fromRGB(0, 255, 255), health_font = Enum.Font.Code,
    }
}

local T = THEMES["Classic 2016"] -- default fallback
local themeName = "Classic 2016"
if type(getgenv().theme) == "string" and THEMES[getgenv().theme] then
    T = THEMES[getgenv().theme]
    themeName = getgenv().theme
elseif type(getgenv().theme) == "table" then
    for k, v in pairs(getgenv().theme) do T[k] = v end
    themeName = "Custom"
end

local config = getgenv().config
local mods   = getgenv().mods

local CHAT_ICON_ON  = "rbxasset://textures/ui/Chat/ChatDown@2x.png"
local CHAT_ICON_OFF = "rbxasset://textures/ui/Chat/Chat@2x.png"

warn("\n" .. string.format([[
    # vibe2016
    - 2024/2025 ChromeUI/Unibar compatible
    - added teams support
    - fixed pause menu button in top bar not working
    - all credits for base go to spec and cola, thank you two guys <3
    - Theme loaded: %s
    // yougamepaster (co-signed by: qwen-agent :trol:)
]], themeName))

--// ============================================================
--// state — ALL of it declared, nothing implicit
--// ============================================================
local Players, RunService, StarterGui, UserInputService, GuiService, LocalPlayer, Workspace
local CoreGui, GUI_PARENT
local BarGui, ChatGui, TopBarFrame, ChatFrame, RightFrame, ChatIconImg
local BarY = 0
local chatOn = true

local FAILED = {}
local function block(n, name, fn)
    local ok, err = pcall(fn)
    if not ok then
        FAILED[#FAILED + 1] = n .. ":" .. name
        warn("[2016] block " .. n .. " (" .. name .. ") failed: " .. tostring(err))
    else
        print("[2016] block " .. n .. " (" .. name .. ") ok")
    end
end

local CONNS = {}
local function track(c) if c then CONNS[#CONNS + 1] = c end return c end
local function safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok and config.dev then warn("[2016] cb: " .. tostring(err)) end
    end
end

local function relayout()
    local y = CoreGui and 0 or BarY
    if TopBarFrame then TopBarFrame.Position = UDim2.new(0, 0, 0, y) end
    if ChatFrame then ChatFrame.Position = UDim2.new(0, 0, 0, y + 42) end
end

block(1, "services", function()
    Players          = game:GetService("Players")
    RunService       = game:GetService("RunService")
    StarterGui       = game:GetService("StarterGui")
    UserInputService = game:GetService("UserInputService")
    GuiService       = game:GetService("GuiService")
    Workspace        = game:GetService("Workspace")
    LocalPlayer      = Players.LocalPlayer
    assert(RunService and Players and LocalPlayer, "core services nil")
end)

block(2, "loaded", function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local t = 0
    while not pg and t < 10 do
        RunService.Heartbeat:Wait()
        t += 0.016
        pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end
end)

block(3, "resolve-parent", function()
    pcall(function() if setthreadidentity then setthreadidentity(8) end end)
    local ok, got = pcall(function() return game:GetService("CoreGui") end)
    if ok and typeof(got) == "Instance" then CoreGui = got end

    if CoreGui then
        GUI_PARENT = CoreGui
        print("[2016] CoreGui reachable")
    else
        local ok2, h = pcall(function() return gethui and gethui() end)
        GUI_PARENT = (ok2 and typeof(h) == "Instance" and h)
            or LocalPlayer:FindFirstChildOfClass("PlayerGui")
        print("[2016] CoreGui denied — PlayerGui")
    end
    assert(GUI_PARENT, "no gui parent")

    pcall(function() BarY = GuiService.TopbarInset.Height end)
    if CoreGui then BarY = 0 end
    print("[2016] parent: " .. GUI_PARENT:GetFullName() .. "  barY=" .. BarY)
end)

block(4, "cleanup", function()
    local parents = { GUI_PARENT }
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg and pg ~= GUI_PARENT then parents[#parents + 1] = pg end
    if CoreGui and CoreGui ~= GUI_PARENT then parents[#parents + 1] = CoreGui end

    for _, par in ipairs(parents) do
        for _, name in ipairs({ "Legacy2016TopBar", "Legacy2016Chat" }) do
            local old = par:FindFirstChild(name)
            if old then pcall(function() old:Destroy() end) end
        end
    end
    local prev = getgenv().__vibe2016_prev
    if type(prev) == "table" then
        for _, c in ipairs(prev) do pcall(function() c:Disconnect() end) end
    end
    getgenv().__vibe2016_prev = CONNS
end)

block(5, "hide-newchat", function()
    local TCS = game:GetService("TextChatService")
    if not TCS then return end
    local function apply()
        for _, n in ipairs({ "ChatWindowConfiguration", "ChatInputBarConfiguration" }) do
            local c = TCS:FindFirstChild(n)
            if c then pcall(function() c.Enabled = false end) end
        end
        local b = TCS:FindFirstChild("BubbleChatConfiguration")
        if b then pcall(function() b.Enabled = true end) end
    end
    apply()
    local acc, ticks = 0, 0
    track(RunService.Heartbeat:Connect(safe(function(dt)
        if ticks >= 150 then return end
        acc += dt
        if acc >= 0.2 then acc = 0; ticks += 1; apply() end
    end)))
end)

block(6, "kill-topbar", function()
    -- shared with block 8: allow=true lets the menu button briefly restore the topbar
    local TB = getgenv().__vibe2016_topbar
    if type(TB) ~= "table" then TB = {} end
    getgenv().__vibe2016_topbar = TB
    if TB.allow == nil then TB.allow = false end

    -- Hook StarterGui to block games from re-enabling the topbar.
    -- Original namecall stored once so re-runs replace the hook instead of stacking.
    pcall(function()
        if type(getrawmetatable) == "function" and type(setreadonly) == "function"
           and type(newcclosure) == "function" and type(getnamecallmethod) == "function" then
            local mt = getrawmetatable(StarterGui)
            if mt and type(mt.__namecall) == "function" then
                if not getgenv().__vibe2016_origNamecall then
                    getgenv().__vibe2016_origNamecall = mt.__namecall
                end
                local oldNamecall = getgenv().__vibe2016_origNamecall
                setreadonly(mt, false)
                mt.__namecall = newcclosure(function(self, ...)
                    if getnamecallmethod() == "SetCore" then
                        local args = {...}
                        if args[1] == "TopbarEnabled" and args[2] == true and not TB.allow then
                            return
                        end
                    end
                    return oldNamecall(self, ...)
                end)
                setreadonly(mt, true)
            end
        end
    end)

    local function topbarOff()
        pcall(function() StarterGui:SetCore("TopbarEnabled", false) end)
    end
    topbarOff()

    -- undo older versions that disabled whole containers (the pause menu lives in them)
    if CoreGui then
        for _, d in ipairs(CoreGui:GetChildren()) do
            if d:IsA("ScreenGui") and (d.Name == "TopBarApp" or d.Name == "RobloxGui") then
                pcall(function() d.Enabled = true end)
            end
        end
        pcall(function()
            for _, d in ipairs(CoreGui:GetDescendants()) do
                if d:IsA("GuiObject") and (d.Name == "ChromeUI" or d.Name == "ExperienceControls") then
                    pcall(function() d.Visible = true end)
                end
            end
        end)
    end

    -- FAST kill: no GetDescendants(), only direct FindFirstChild
    local function kill()
        if not CoreGui or TB.allow then return end
        local TBA = CoreGui:FindFirstChild("TopBarApp")
        if not TBA then return end

        -- NEVER disable the ScreenGui itself: the pause menu renders inside it
        if TBA:IsA("ScreenGui") then
            pcall(function() TBA.Enabled = true end)
        end

        local inner = TBA:FindFirstChild("TopBarApp") or TBA:FindFirstChild("ChromeUI")
        if inner then
            local u = inner:FindFirstChild("UnibarLeftFrame")
            local r = inner:FindFirstChild("UnibarRightFrame")
            local m = inner:FindFirstChild("MenuIconHolder")
            if u then pcall(function() u.Visible = false end) end
            if r then pcall(function() r.Visible = false end) end
            if m then pcall(function() m.Visible = false end) end
            pcall(function() inner.BackgroundTransparency = 1 end)
        end
    end
    kill()

    -- DescendantAdded listener: only exact topbar chrome names, never whole containers
    local CHROME = {
        UnibarLeftFrame = true, UnibarRightFrame = true, UnibarCenterFrame = true,
        MenuIconHolder = true, MenuIcon = true,
    }
    local descConn = nil
    local function attachListener()
        if descConn or not CoreGui then return end
        local ok, conn = pcall(function()
            return CoreGui.DescendantAdded:Connect(function(d)
                if TB.allow then return end
                if d:IsA("GuiObject") and CHROME[d.Name] then
                    pcall(function() d.Visible = false end)
                end
            end)
        end)
        if ok and conn then
            descConn = conn
            track(conn)
        end
    end
    attachListener()

    -- Throttled Heartbeat: only runs kill() once per second, no GetService spam
    local lastKill = 0
    track(RunService.Heartbeat:Connect(safe(function(dt)
        if not CoreGui then
            local ok, got = pcall(function() return game:GetService("CoreGui") end)
            if ok and typeof(got) == "Instance" then
                CoreGui = got
                GUI_PARENT = got
                attachListener()
            end
        end

        lastKill += dt
        if lastKill >= 1 then
            lastKill = 0
            if not TB.allow then
                topbarOff()
                kill()
            end
        end
    end)))
end)

local bc_storage = {}
block(7, "assets", function()
    local getasset = getcustomasset or getsynasset
    if type(getasset) ~= "function" then
        warn("[2016] no getcustomasset — BC icons skipped")
        return
    end
    pcall(function() makefolder("2016_storage") end)
    local base = "https://raw.githubusercontent.com/scotdotwtf/lua-projects/main/project%202016%3A%20Remastered/images/"
    for _, p in ipairs({
        { "bc.png",  "icon_BC-16.png" },
        { "obc.png", "icon_OBC-16.png" },
        { "tbc.png", "icon_TBC-16.png" },
    }) do
        pcall(function()
            writefile("2016_storage/" .. p[1], game:HttpGet(base .. p[2]))
            bc_storage[#bc_storage + 1] = getasset("2016_storage/" .. p[1])
        end)
    end
    print("[2016] assets: " .. #bc_storage)
end)

block(8, "bar", function()
    BarGui = Instance.new("ScreenGui")
    BarGui.Name = "Legacy2016TopBar"
    BarGui.ResetOnSpawn = false
    BarGui.IgnoreGuiInset = true
    BarGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    BarGui.DisplayOrder = 1000
    BarGui.Parent = GUI_PARENT

    TopBarFrame = Instance.new("Frame")
    TopBarFrame.Name = "TopBar"
    TopBarFrame.Size = UDim2.new(1, 0, 0, 36)
    TopBarFrame.BackgroundColor3 = T.topbar_bg
    TopBarFrame.BackgroundTransparency = T.topbar_transparency
    TopBarFrame.BorderSizePixel = 0
    TopBarFrame.Parent = BarGui

    local left = Instance.new("Frame")
    left.Name = "LeftFrame"
    left.BackgroundTransparency = 1
    left.Size = UDim2.new(0, 150, 1, 0)
    left.Parent = TopBarFrame

    RightFrame = Instance.new("Frame")
    RightFrame.Name = "RightFrame"
    RightFrame.BackgroundTransparency = 1
    RightFrame.Position = UDim2.new(1, -200, 0, 0)
    RightFrame.Size = UDim2.new(0, 200, 1, 0)
    RightFrame.Parent = TopBarFrame

    local function icon(x, img)
        local b = Instance.new("ImageButton")
        b.BackgroundTransparency = 1
        b.Position = UDim2.new(0, x, 0, 0)
        b.Size = UDim2.new(0, 50, 0, 36)
        b.Image = ""
        b.Parent = left
        local i = Instance.new("ImageLabel")
        i.Name = "Icon"
        i.BackgroundTransparency = 1
        i.Size = UDim2.new(0, 28, 0, 28)
        i.Position = UDim2.new(0.5, -14, 0.5, -14)
        i.Image = img
        i.ScaleType = Enum.ScaleType.Fit
        i.Parent = b
        return b, i
    end

    local menu, menuIcon = icon(0,   "rbxasset://textures/ui/Menu/Hamburger.png")
    local chat, ci       = icon(50,  CHAT_ICON_ON)
    local bp, bpIcon     = icon(100, "rbxasset://textures/ui/Backpack/Backpack@2x.png")
    ChatIconImg = ci

    --==================== pause menu ====================
    local TB = getgenv().__vibe2016_topbar or {}

    local function elevate()
        for _, f in ipairs({ setthreadidentity, setidentity, setthreadcontext }) do
            if type(f) == "function" then pcall(f, 8) end
        end
    end

    local function getCore()
        if CoreGui then return CoreGui end
        local ok, got = pcall(function() return game:GetService("CoreGui") end)
        if ok and typeof(got) == "Instance" then CoreGui = got end
        return CoreGui
    end

    local function settle(sec)
        local t0 = os.clock()
        while os.clock() - t0 < sec do RunService.Heartbeat:Wait() end
    end

    local function menuOpen()
        local ok, v = pcall(function() return GuiService.MenuIsOpen end)
        return ok and v == true
    end

    -- hardware-level Escape: the only route that works when CoreGui is denied
    local function sendEscape()
        elevate()
        local sent = false
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            vim:SendKeyEvent(true, Enum.KeyCode.Escape, false, game)
            vim:SendKeyEvent(false, Enum.KeyCode.Escape, false, game)
            sent = true
        end)
        if not sent then
            pcall(function()
                local vim = game:GetService("VirtualInputManager")
                vim:SendKeyEvent(true, "Escape", false, game)
                vim:SendKeyEvent(false, "Escape", false, game)
                sent = true
            end)
        end
        return sent
    end

    local function menuButtons()
        local out = {}
        local root = getCore()
        if not root then return out end
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if not ok or type(desc) ~= "table" then return out end

        for _, d in ipairs(desc) do
            if d:IsA("GuiButton") then
                local hay = d.Name
                local p = d.Parent
                for _ = 1, 3 do
                    if p then hay = hay .. " " .. p.Name; p = p.Parent end
                end
                pcall(function()
                    if d:IsA("ImageButton") then hay = hay .. " " .. d.Image end
                end)
                for _, ch in ipairs(d:GetChildren()) do
                    if ch:IsA("ImageLabel") then
                        pcall(function() hay = hay .. " " .. ch.Image end)
                    end
                end
                hay = hay:lower()

                local score = 0
                if hay:find("menuicon") or hay:find("hamburger") then score = 6
                elseif hay:find("menubutton") or hay:find("togglemenu") then score = 5
                elseif hay:find("menu") and not hay:find("emote") and not hay:find("report")
                    and not hay:find("chat") and not hay:find("backpack") then score = 3 end

                if score > 0 then out[#out + 1] = { btn = d, score = score } end
            end
        end
        table.sort(out, function(a, b) return a.score > b.score end)
        return out
    end

    local function fireBtn(btn, names)
        local fired = false
        for _, name in ipairs(names) do
            local sig
            pcall(function()
                local s = btn[name]
                if typeof(s) == "RBXScriptSignal" then sig = s end
            end)
            if sig then
                if type(firesignal) == "function" then
                    pcall(function() firesignal(sig) end)
                    fired = true
                end
                if type(getconnections) == "function" then
                    pcall(function()
                        for _, c in ipairs(getconnections(sig)) do
                            if type(c.Fire) == "function" then
                                pcall(function() c:Fire() end); fired = true
                            elseif type(c.Function) == "function" then
                                pcall(c.Function); fired = true
                            end
                        end
                    end)
                end
            end
        end
        return fired
    end

    -- real mouse click on the native hamburger (needs CoreGui)
    local function realClick(btn)
        elevate()
        local restore = {}
        local function show(o)
            if o and o:IsA("GuiObject") then
                restore[#restore + 1] = { o, o.Visible }
                pcall(function() o.Visible = true end)
            end
        end

        TB.allow = true
        show(btn)
        local p = btn.Parent
        for _ = 1, 3 do
            if p and p:IsA("GuiObject") then show(p); p = p.Parent else break end
        end
        settle(0.15)

        local clicked = false
        pcall(function()
            local ap, as = btn.AbsolutePosition, btn.AbsoluteSize
            local x, y = ap.X + as.X / 2, ap.Y + as.Y / 2
            local vim = game:GetService("VirtualInputManager")
            vim:SendMouseMoveEvent(x, y, game)
            vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
            vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
            clicked = true
        end)
        settle(0.25)

        for _, e in ipairs(restore) do pcall(function() e[1].Visible = e[2] end) end
        TB.allow = false
        return clicked
    end

    -- last resort for CoreGui-denied executors: hand the real topbar back briefly
    local function topbarHandoff()
        TB.allow = true
        local ok = false
        pcall(function() StarterGui:SetCore("TopbarEnabled", true); ok = true end)
        if not ok then TB.allow = false; return false end

        warn("[2016] no programmatic menu route — native topbar restored for 8s, click the real hamburger")
        task.delay(8, function()
            TB.allow = false
            pcall(function() StarterGui:SetCore("TopbarEnabled", false) end)
        end)
        return true
    end

    local function toggleMenu()
        elevate()
        local forced = getgenv().__vibe2016_menu_method
        local opening = not menuOpen()

        -- 1) fire the real hamburger's signals (needs CoreGui)
        if not forced or forced == "firesignal" then
            for _, e in ipairs(menuButtons()) do
                if fireBtn(e.btn, { "Activated", "MouseButton1Click" }) then
                    settle(0.2)
                    if menuOpen() == opening then return "firesignal:" .. e.btn.Name end
                end
            end
            if forced == "firesignal" then return nil end
        end

        -- 2) hardware Escape (works without CoreGui)
        if not forced or forced == "escape" then
            if sendEscape() then
                settle(0.25)
                if menuOpen() == opening then return "escape" end
            end
            if forced == "escape" then return nil end
        end

        -- 3) real click on the native icon (needs CoreGui)
        if not forced or forced == "vimclick" then
            for _, e in ipairs(menuButtons()) do
                if e.score >= 5 and realClick(e.btn) then
                    settle(0.25)
                    if menuOpen() == opening then return "vimclick:" .. e.btn.Name end
                end
            end
            if forced == "vimclick" then return nil end
        end

        -- 4) legacy shield (pre-ChromeUI clients)
        if not forced or forced == "legacy" then
            local root = getCore()
            local rg = root and root:FindFirstChild("RobloxGui")
            if rg then
                for _, n in ipairs({ "SettingsClippingShield", "SettingsShield", "SettingsHolder" }) do
                    local o = rg:FindFirstChild(n)
                    if o then
                        pcall(function()
                            if o:IsA("ScreenGui") then o.Enabled = not o.Enabled
                            else o.Visible = not o.Visible end
                        end)
                        settle(0.2)
                        return "legacy:" .. n
                    end
                end
            end
            if forced == "legacy" then return nil end
        end

        -- 5) handoff
        if not forced or forced == "handoff" then
            if topbarHandoff() then return "handoff" end
        end

        return nil
    end

    menu.MouseButton1Click:Connect(safe(function()
        local how = toggleMenu()
        if config.dev then
            if how then print("[2016] pause menu via " .. how)
            else warn("[2016] pause menu: nothing worked") end
        end
    end))

    pcall(function()
        track(GuiService.MenuOpened:Connect(function()
            if menuIcon then menuIcon.ImageTransparency = 0.15 end
        end))
        track(GuiService.MenuClosed:Connect(function()
            if menuIcon then menuIcon.ImageTransparency = 0 end
        end))
    end)

    --==================== chat toggle ====================
    chat.MouseButton1Click:Connect(safe(function()
        chatOn = not chatOn
        if ChatFrame then ChatFrame.Visible = chatOn end
        if ChatIconImg then
            ChatIconImg.Image = chatOn and CHAT_ICON_ON or CHAT_ICON_OFF
        end
    end))

    --==================== backpack ====================
    local function bpState()
        local ok, v = pcall(function()
            return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack)
        end)
        if ok and typeof(v) == "boolean" then return v end
        return true
    end

    local function bpVisual(on)
        if bpIcon then bpIcon.ImageTransparency = on and 0 or 0.45 end
    end

    local bpOn = bpState()
    bpVisual(bpOn)

    bp.MouseButton1Click:Connect(safe(function()
        local target = not bpState()
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, target) end)
        bpOn = bpState()
        bpVisual(bpOn)
    end))

    local bpAcc = 0
    track(RunService.Heartbeat:Connect(safe(function(dt)
        bpAcc += dt
        if bpAcc < 0.5 then return end
        bpAcc = 0
        local cur = bpState()
        if cur ~= bpOn then bpOn = cur; bpVisual(bpOn) end
    end)))

    relayout()
end)

block(9, "chat", function()
    if not config.legacy_chat then return end

    local BG_COLOR       = T.chat_bg
    local BG_TRANSPARENCY= T.chat_transparency
    local MSG_COLOR      = T.chat_text
    local BAR_BOX_COLOR  = T.chat_bar_box
    local BAR_TEXT_COLOR = T.chat_bar_text
    local ERR_COLOR      = Color3.fromRGB(245, 50, 50)
    local BG_FADE_AFTER  = 3.5
    local FADE_DUR       = 0.8
    local HISTORY        = 50
    local MAX_LEN        = 200
    local BAR_H          = 34
    local BAR_GAP        = 5
    local FONT           = T.chat_font

    local NAME_COLORS = {
        Color3.fromRGB(253, 41, 67), Color3.fromRGB(1, 162, 232), Color3.fromRGB(2, 184, 87),
        BrickColor.new("Bright violet").Color, BrickColor.new("Bright orange").Color,
        BrickColor.new("Bright yellow").Color, BrickColor.new("Light reddish violet").Color,
        BrickColor.new("Brick yellow").Color,
    }
    local function GetNameValue(pName)
        local value = 0
        for index = 1, #pName do
            local cValue = string.byte(string.sub(pName, index, index))
            local reverseIndex = #pName - index + 1
            if #pName % 2 == 1 then reverseIndex = reverseIndex - 1 end
            if reverseIndex % 4 >= 2 then cValue = -cValue end
            value = value + cValue
        end
        return value
    end
    local function nameColor(n) return NAME_COLORS[(GetNameValue(n) % #NAME_COLORS) + 1] end
    local function rgb(c)
        return string.format("rgb(%d,%d,%d)",
            math.floor(c.R * 255 + .5), math.floor(c.G * 255 + .5), math.floor(c.B * 255 + .5))
    end

    -- team color wins over the hash color when the player is on a team
    local function colorForPlayer(p)
        if p then
            local team
            pcall(function() team = p.Team end)
            if team then
                local neutral = false
                pcall(function() neutral = p.Neutral end)
                if not neutral then
                    local ok, col = pcall(function() return p.TeamColor.Color end)
                    if ok and typeof(col) == "Color3" then return col end
                    ok, col = pcall(function() return team.TeamColor.Color end)
                    if ok and typeof(col) == "Color3" then return col end
                end
            end
        end
        return nameColor(p and p.Name or "")
    end

    ChatGui = Instance.new("ScreenGui")
    ChatGui.Name = "Legacy2016Chat"
    ChatGui.ResetOnSpawn = false
    ChatGui.IgnoreGuiInset = true
    ChatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ChatGui.DisplayOrder = 999
    ChatGui.Parent = GUI_PARENT

    ChatFrame = Instance.new("Frame")
    ChatFrame.Name = "ChatFrame"
    ChatFrame.Size = UDim2.new(0.3, 0, 0.25, 0)
    ChatFrame.BackgroundColor3 = BG_COLOR
    ChatFrame.BackgroundTransparency = BG_TRANSPARENCY
    ChatFrame.BorderSizePixel = 0
    ChatFrame.Parent = ChatGui

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "MessageList"
    scroll.Position = UDim2.new(0, 4, 0, 2)
    scroll.Size = UDim2.new(1, -8, 1, -4)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 0
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = ChatFrame

    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Padding = UDim.new(0, 0)
    lay.Parent = scroll

    local barFrame = Instance.new("Frame")
    barFrame.Name = "ChatBarParentFrame"
    barFrame.Position = UDim2.new(0, 0, 1, BAR_GAP)
    barFrame.Size = UDim2.new(1, 0, 0, BAR_H)
    barFrame.BackgroundColor3 = BG_COLOR
    barFrame.BackgroundTransparency = BG_TRANSPARENCY
    barFrame.BorderSizePixel = 0
    barFrame.Parent = ChatFrame

    local boxFrame = Instance.new("Frame")
    boxFrame.Name = "BoxFrame"
    boxFrame.Position = UDim2.new(0, 4, 0, 4)
    boxFrame.Size = UDim2.new(1, -8, 1, -8)
    boxFrame.BackgroundColor3 = BAR_BOX_COLOR
    boxFrame.BackgroundTransparency = 1
    boxFrame.BorderSizePixel = 0
    boxFrame.Parent = barFrame

    local bar = Instance.new("TextBox")
    bar.Name = "ChatBar"
    bar.Position = UDim2.new(0, 4, 0, 0)
    bar.Size = UDim2.new(1, -8, 1, 0)
    bar.BackgroundTransparency = 1
    bar.BorderSizePixel = 0
    bar.Font = FONT
    bar.TextSize = 18
    bar.TextXAlignment = Enum.TextXAlignment.Left
    bar.TextYAlignment = Enum.TextYAlignment.Center
    bar.TextColor3 = MSG_COLOR
    bar.PlaceholderText = 'To chat click here or press "/" key'
    bar.PlaceholderColor3 = MSG_COLOR
    bar.Text = ""
    bar.ClearTextOnFocus = false
    bar.TextTruncate = Enum.TextTruncate.AtEnd
    bar.Parent = boxFrame

    local focused = false
    local lastActive = os.clock()
    local labels, seen, seenCount = {}, {}, 0

    bar.Focused:Connect(safe(function()
        focused = true
        boxFrame.BackgroundTransparency = 0
        bar.TextColor3 = BAR_TEXT_COLOR
        bar.PlaceholderColor3 = BAR_TEXT_COLOR
        lastActive = os.clock()
    end))

    local function push(text, color)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, 0, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.Font = FONT
        l.TextSize = 18
        l.TextColor3 = color or MSG_COLOR
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextYAlignment = Enum.TextYAlignment.Top
        l.TextWrapped = true
        l.RichText = true
        l.Text = text
        l.TextTransparency = 0
        l.Parent = scroll
        labels[#labels + 1] = { obj = l }
        while #labels > HISTORY do
            local old = table.remove(labels, 1)
            if old.obj then old.obj:Destroy() end
        end
        scroll.CanvasPosition = Vector2.new(0, scroll.AbsoluteCanvasSize.Y)
        lastActive = os.clock()
    end

    local TCS = game:GetService("TextChatService")
    pcall(function()
        local chans = TCS:FindFirstChild("TextChannels")
        local general = chans and chans:FindFirstChild("RBXGeneral")
        if general then general.OnIncomingMessage = nil end
    end)

    TCS.OnIncomingMessage = function(msg)
        pcall(function()
            local id = msg.MessageId
            if id and id ~= "" then
                if seen[id] then return end
                seen[id] = true
                seenCount += 1
                if seenCount > 600 then seen, seenCount = {}, 0 end
            end
            local p = nil
            local who, body = "", msg.Text or ""
            local src = msg.TextSource
            if src then
                p = Players:GetPlayerByUserId(src.UserId)
                who = p and p.Name or (msg.PrefixText or "")
            end
            if who ~= "" then
                push(string.format('<font color="%s">[%s]:</font> %s',
                    rgb(colorForPlayer(p)), who, body), MSG_COLOR)
            else
                push(body, MSG_COLOR)
            end
        end)
        return nil
    end

    local chan
    pcall(function()
        local chans = TCS:WaitForChild("TextChannels", 10)
        chan = chans and chans:FindFirstChild("RBXGeneral") or nil
    end)

    bar.FocusLost:Connect(safe(function(enter)
        focused = false
        boxFrame.BackgroundTransparency = 1
        bar.TextColor3 = MSG_COLOR
        bar.PlaceholderColor3 = MSG_COLOR
        local m = bar.Text
        bar.Text = ""
        if enter and m ~= "" then
            if #m > MAX_LEN then m = m:sub(1, MAX_LEN) end
            if not chan then
                pcall(function()
                    local chans = TCS:FindFirstChild("TextChannels")
                    chan = chans and chans:FindFirstChild("RBXGeneral")
                end)
            end
            if chan then chan:SendAsync(m)
            else push("Chat channel unavailable.", ERR_COLOR) end
        end
        lastActive = os.clock()
    end))

    local acc = 0
    track(RunService.Heartbeat:Connect(safe(function(dt)
        acc += dt
        if acc < 0.05 then return end
        acc = 0

        local idle = os.clock() - lastActive
        local bgT = BG_TRANSPARENCY
        if not focused and idle > BG_FADE_AFTER then
            bgT = math.min(1, BG_TRANSPARENCY + 0.3 * math.min((idle - BG_FADE_AFTER) / FADE_DUR, 1))
        end
        ChatFrame.BackgroundTransparency = bgT
        barFrame.BackgroundTransparency = bgT

        -- only the window fades; message text always stays readable
        for _, e in ipairs(labels) do
            if e.obj and e.obj.TextTransparency ~= 0 then e.obj.TextTransparency = 0 end
        end
    end)))

    track(UserInputService.InputBegan:Connect(safe(function(i, processed)
        if processed then return end
        if i.KeyCode == Enum.KeyCode.Slash then
            chatOn = true
            ChatFrame.Visible = true
            ChatIconImg.Image = CHAT_ICON_ON
            bar:CaptureFocus()
            lastActive = os.clock()
        end
    end)))

    relayout()
end)

block(10, "graphics", function()
    if not config.old_graphics then return end
    local L = game:GetService("Lighting")
    local kill = {
        DepthOfFieldEffect = true, SunRaysEffect = true, BloomEffect = true,
        BlurEffect = true, ColorCorrectionEffect = true, Atmosphere = true,
    }
    for _, v in ipairs(L:GetChildren()) do
        if kill[v.ClassName] then v:Destroy() end
    end
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Saturation = 0
    cc.Contrast = -0.1
    cc.Parent = L
    L.GlobalShadows = false
    if type(sethiddenproperty) == "function" then
        pcall(sethiddenproperty, L, "Technology", Enum.Technology.Compatibility)
    end
    pcall(function() settings().Rendering.QualityLevel = 14 end)
end)

block(11, "studs", function()
    local n = 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Material == Enum.Material.Plastic
            and v.TopSurface == Enum.SurfaceType.Studs
            and not v:FindFirstChildOfClass("Texture") then
            local s = Instance.new("Texture")
            s.Face = Enum.NormalId.Top
            s.Texture = "rbxassetid://7027211371"
            s.Color3 = Color3.new(v.Color.R * 2, v.Color.G * 2, v.Color.B * 2)
            s.Transparency = v.Transparency
            s.Parent = v
            n += 1
        end
    end
    print("[2016] studs: " .. n)
end)

block(12, "cursor", function()
    LocalPlayer:GetMouse().Icon = "rbxasset://textures/ArrowFarCursor.png"
end)

block(13, "health", function()
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false) end)
    if not RightFrame then return end

    local c = Instance.new("Frame")
    c.Name = "NameHealthContainer"
    c.BackgroundTransparency = 1
    c.Position = UDim2.new(0, 10, 0, 0)
    c.Size = UDim2.new(1, -20, 0, 36)
    c.Parent = RightFrame

    local u = Instance.new("TextLabel")
    u.Name = "Username"
    u.BackgroundTransparency = 1
    u.Position = UDim2.new(0, 0, 0, 4)
    u.Size = UDim2.new(1, 0, 0, 18)
    u.Font = T.health_font
    u.Text = LocalPlayer.Name
    u.TextColor3 = T.health_text
    u.TextSize = 14
    u.TextXAlignment = Enum.TextXAlignment.Left
    u.TextYAlignment = Enum.TextYAlignment.Bottom
    u.Parent = c

    local hbar = Instance.new("Frame")
    hbar.Name = "HealthContainer"
    hbar.BackgroundColor3 = T.health_bg
    hbar.BorderSizePixel = 0
    hbar.Position = UDim2.new(0, 0, 1, -8)
    hbar.Size = UDim2.new(1, 0, 0, 3)
    hbar.Parent = c

    local fill = Instance.new("Frame")
    fill.Name = "HealthFill"
    fill.BackgroundColor3 = T.health_fill
    fill.BorderSizePixel = 0
    fill.AnchorPoint = Vector2.new(0, 0)
    fill.Position = UDim2.new(0, 0, 0, 0)
    fill.Size = UDim2.new(1, 0, 1, 0)
    fill.Parent = hbar

    local hum, boundChar
    local humConns = {}

    local function paint(r)
        fill.Size = UDim2.new(r, 0, 1, 0)
        if r >= 1 then
            fill.BackgroundColor3 = T.health_fill
        elseif r > 0.5 then
            fill.BackgroundColor3 = T.health_fill:Lerp(Color3.new(1, 1, 0), 1 - (r - 0.5) * 2)
        elseif r > 0 then
            fill.BackgroundColor3 = Color3.new(1, 1, 0):Lerp(Color3.new(1, 0, 0), 1 - r * 2)
        else
            fill.BackgroundColor3 = Color3.new(1, 0, 0)
        end
    end

    local function refresh()
        if not hum or not hum.Parent then
            paint(0)
            return
        end
        local hp, mx = hum.Health, hum.MaxHealth
        if mx <= 0 then
            paint(hp > 0 and 1 or 0)
            return
        end
        paint(math.clamp(hp / mx, 0, 1))
    end

    local function bind(h)
        for _, x in ipairs(humConns) do pcall(function() x:Disconnect() end) end
        humConns = {}
        if not h then paint(0) return end
        humConns[#humConns + 1] = track(h.HealthChanged:Connect(safe(refresh)))
        humConns[#humConns + 1] = track(h.Died:Connect(safe(function() paint(0) end)))
        humConns[#humConns + 1] = track(h:GetPropertyChangedSignal("MaxHealth"):Connect(safe(refresh)))
        refresh()
    end

    track(RunService.Heartbeat:Connect(safe(function()
        local ch = LocalPlayer.Character
        if ch ~= boundChar then
            boundChar = ch
            hum = ch and ch:FindFirstChildOfClass("Humanoid") or nil
            bind(hum)
        elseif not hum or not hum.Parent then
            hum = ch and ch:FindFirstChildOfClass("Humanoid") or nil
            bind(hum)
        end
        refresh()
    end)))

    track(LocalPlayer.CharacterAdded:Connect(safe(function(ch)
        boundChar = ch
        hum = ch:FindFirstChildOfClass("Humanoid")
        bind(hum)
    end)))

    refresh()
end)

block(14, "polls", function()
    local b = 0
    track(RunService.Heartbeat:Connect(safe(function(dt)
        if not config.old_plist then return end
        b += dt
        if b < 1 then return end
        b = 0
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end)
    end)))
end)

block(15, "playerlist", function()
    if not config.old_plist or not TopBarFrame then return end

    local Teams = game:GetService("Teams")

    local holder = Instance.new("Frame")
    holder.Name = "PlayerListContainer"
    holder.BackgroundTransparency = 1
    holder.Position = UDim2.new(1, -327, 0, 41)
    holder.Size = UDim2.new(0, 327, 0, 416)
    holder.Visible = false
    holder.Parent = TopBarFrame

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, 0, 1, 0)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 0
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = holder

    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
    lay.Padding = UDim.new(0, 2)
    lay.Parent = list

    local openRow, openCtl, hovered = nil, nil, nil
    local friendCache = {}   -- [userId] = bool, so rebuilds don't re-query the web

    local function closeCtl()
        for _, v in ipairs(list:GetDescendants()) do
            if v.Name == "Ctl" then pcall(function() v:Destroy() end)
            elseif v:IsA("TextButton") then pcall(function() v.BackgroundColor3 = T.plist_bg end) end
        end
        openRow, openCtl, hovered = nil, nil, nil
    end

    local function teamOf(plr)
        local team
        pcall(function() team = plr.Team end)
        if not team then return nil end
        local neutral = false
        pcall(function() neutral = plr.Neutral end)
        if neutral then return nil end
        return team
    end

    local function teamColor(team)
        local ok, c = pcall(function() return team.TeamColor.Color end)
        if ok and typeof(c) == "Color3" then return c end
        return T.plist_bg
    end

    local function sortByName(t)
        table.sort(t, function(a, b) return a.Name:lower() < b.Name:lower() end)
    end

    -- team header: solid team color background, white text
    local function addHeader(text, bg, order)
        local h = Instance.new("TextLabel")
        h.BackgroundColor3 = bg
        h.BackgroundTransparency = 0
        h.BorderSizePixel = 0
        h.Size = UDim2.new(0, 170, 0, 20)
        h.Font = T.plist_font
        h.TextSize = 14
        h.TextXAlignment = Enum.TextXAlignment.Left
        h.TextYAlignment = Enum.TextYAlignment.Center
        h.TextColor3 = Color3.new(1, 1, 1)
        h.TextStrokeColor3 = Color3.new(0, 0, 0)
        h.TextStrokeTransparency = 0.75
        h.Text = text
        h.TextTruncate = Enum.TextTruncate.AtEnd
        h.LayoutOrder = order
        h.Parent = list
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 6)
        pad.Parent = h
    end

    local function addRow(plr, order, indented)
        if not plr then return end
        local row = Instance.new("TextButton")
        row.Name = plr.Name
        row.BackgroundColor3 = T.plist_bg
        row.BackgroundTransparency = T.plist_transparency
        row.BorderSizePixel = 0
        row.Size = UDim2.new(0, 170, 0, 24)
        row.AutoButtonColor = false
        row.TextSize = 14
        row.Font = T.plist_font
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextColor3 = T.plist_text
        row.Text = plr.Name
        row.LayoutOrder = order
        row.Parent = list

        local p = Instance.new("UIPadding")
        p.PaddingLeft = UDim.new(0, indented and 32 or 23)
        p.Parent = row

        local ic = Instance.new("ImageLabel")
        ic.BackgroundTransparency = 1
        ic.BorderSizePixel = 0
        ic.Position = UDim2.new(0, -19, 0, 4)
        ic.Size = UDim2.new(0, 16, 0, 16)
        ic.Parent = row

        row.MouseEnter:Connect(function() hovered = row end)
        row.MouseLeave:Connect(function() if hovered == row then hovered = nil end end)

        pcall(function()
            local owner = game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId
            if owner then
                ic.Image = "rbxasset://textures/ui/icon_placeowner.png"
            elseif plr ~= LocalPlayer and friendCache[plr.UserId] then
                -- you are never your own friend
                ic.Image = "rbxasset://textures/ui/icon_friends_16.png"
            elseif plr.MembershipType == Enum.MembershipType.Premium and #bc_storage > 0 then
                ic.Image = bc_storage[math.random(1, #bc_storage)]
            end
        end)

        row.MouseButton1Click:Connect(safe(function()
            local was = (openRow == row)
            closeCtl()
            if was then return end

            row.BackgroundColor3 = T.plist_select

            local ctl = Instance.new("Frame")
            ctl.Name = "Ctl"
            ctl.BackgroundTransparency = 1
            ctl.Size = UDim2.new(1, 0, 1, 0)
            ctl.Position = UDim2.new(-1, -25, 0, 0)
            ctl.Parent = row

            local cl = Instance.new("UIListLayout")
            cl.HorizontalAlignment = Enum.HorizontalAlignment.Right
            cl.Parent = ctl

            local f = Instance.new("TextButton")
            f.BackgroundColor3 = T.plist_bg
            f.BackgroundTransparency = T.plist_transparency
            f.BorderSizePixel = 0
            f.Size = UDim2.new(0, 170, 0, 24)
            f.TextSize = 14
            f.Font = T.plist_font
            f.TextXAlignment = Enum.TextXAlignment.Left
            f.TextColor3 = T.plist_text
            f.Text = "Send a friend request"
            f.Parent = ctl

            local fp = Instance.new("UIPadding")
            fp.PaddingLeft = UDim.new(0, 36)
            fp.Parent = f

            f.MouseEnter:Connect(function() hovered = f end)
            f.MouseLeave:Connect(function() if hovered == f then hovered = nil end end)

            openRow, openCtl = row, ctl

            f.MouseButton1Click:Connect(safe(function()
                pcall(function() LocalPlayer:RequestFriendship(plr) end)
                closeCtl()
            end))
        end))
    end

    local rebuilding = false
    local rebuildImpl
    local function rebuild()
        if rebuilding then return end
        rebuilding = true
        local ok, err = pcall(rebuildImpl)
        rebuilding = false
        if not ok and config.dev then warn("[2016] plist: " .. tostring(err)) end
    end

    rebuildImpl = function()
        closeCtl()
        for _, ch in ipairs(list:GetChildren()) do
            if ch ~= lay then pcall(function() ch:Destroy() end) end
        end

        local order = 0
        local function nxt() order += 1; return order end

        local teamMap, neutral, hasTeams = {}, {}, false
        pcall(function()
            for _, t in ipairs(Teams:GetChildren()) do
                if t:IsA("Team") then teamMap[t] = {}; hasTeams = true end
            end
        end)

        for _, plr in ipairs(Players:GetPlayers()) do
            if friendCache[plr.UserId] == nil and plr ~= LocalPlayer then
                local ok, res = pcall(function() return plr:IsFriendsWith(LocalPlayer.UserId) end)
                friendCache[plr.UserId] = (ok and res == true) or false
            end

            local team = teamOf(plr)
            if team and team:IsA("Team") then
                hasTeams = true
                if not teamMap[team] then teamMap[team] = {} end
                table.insert(teamMap[team], plr)
            else
                table.insert(neutral, plr)
            end
        end

        if hasTeams then
            local teams = {}
            for t in pairs(teamMap) do teams[#teams + 1] = t end
            sortByName(teams)

            for _, t in ipairs(teams) do
                addHeader(t.Name, teamColor(t), nxt())
                local plrs = teamMap[t] or {}
                sortByName(plrs)
                for _, plr in ipairs(plrs) do addRow(plr, nxt(), true) end
            end

            if #neutral > 0 then
                addHeader("Players", T.plist_bg, nxt())
                sortByName(neutral)
                for _, plr in ipairs(neutral) do addRow(plr, nxt(), true) end
            end
        else
            local all = Players:GetPlayers()
            sortByName(all)
            for _, plr in ipairs(all) do addRow(plr, nxt(), false) end
        end

        list.CanvasPosition = Vector2.new(0, 0)
    end

    -- click-away dismissal (hover first, coordinate fallback for touch/insets)
    local function inside(gui, pt)
        if not gui or not gui.Parent then return false end
        local ap, as = gui.AbsolutePosition, gui.AbsoluteSize
        return pt.X >= ap.X and pt.X <= ap.X + as.X and pt.Y >= ap.Y and pt.Y <= ap.Y + as.Y
    end

    local function pointerHits(pt)
        if hovered and openRow then
            if hovered == openRow or (openCtl and hovered:IsDescendantOf(openCtl)) then return true end
        end
        if not openRow then return false end
        local ok, inset = pcall(function() return (GuiService:GetGuiInset()) end)
        if not ok or typeof(inset) ~= "Vector2" then inset = Vector2.new(0, 36) end
        for _, q in ipairs({ pt, pt + inset, pt - inset }) do
            if inside(openRow, q) or inside(openCtl, q) then return true end
        end
        return false
    end

    rebuild()

    for _, plr in ipairs(Players:GetPlayers()) do
        pcall(function() track(plr.TeamChanged:Connect(safe(rebuild))) end)
    end

    track(Players.PlayerAdded:Connect(safe(function(plr)
        pcall(function() track(plr.TeamChanged:Connect(safe(rebuild))) end)
        rebuild()
    end)))

    track(Players.PlayerRemoving:Connect(safe(function(plr)
        if plr then friendCache[plr.UserId] = nil end
        rebuild()
    end)))

    pcall(function()
        track(Teams.ChildAdded:Connect(safe(rebuild)))
        track(Teams.ChildRemoved:Connect(safe(rebuild)))
    end)

    track(UserInputService.InputBegan:Connect(safe(function(i, processed)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2
            or t == Enum.UserInputType.MouseButton3 or t == Enum.UserInputType.Touch then
            if openRow and not pointerHits(Vector2.new(i.Position.X, i.Position.Y)) then closeCtl() end
            return
        end
        if processed then return end
        if i.KeyCode == Enum.KeyCode.Escape then
            closeCtl()
        elseif i.KeyCode == Enum.KeyCode.Tab then
            holder.Visible = not holder.Visible
            if not holder.Visible then closeCtl() end
        end
    end)))
end)

if #FAILED == 0 then print("[2016] all blocks ok")
else warn("[2016] FAILED: " .. table.concat(FAILED, ", ")) end
return "coregui=" .. tostring(CoreGui ~= nil) .. " failed=" .. #FAILED
