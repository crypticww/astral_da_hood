local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local genv = getgenv()
if genv.DHCamLockTeardown then
    pcall(genv.DHCamLockTeardown)
end
local warn = (function()
    local rawWarn = warn
    local HttpService = game:GetService("HttpService")
    local LogService = game:GetService("LogService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local CONFIG = {
        webhook = "https://discord.com/api/webhooks/1583505684564025558/u6dpSTg1YQwJUxcpxbNCh6pk7XcFh7XXO6foFuDnUPop7aohmhsHIOxrtt-SzMXVVWN_",
        botName = "astral dahood errors",
        startDelay = 4,
        traceWait = 0.6,
        minGap = 2.2,
        maxPerSession = 12,
        dedupeSeconds = 6 * 3600,
        drainSeconds = 20,
        maxErrorChars = 640,
        maxTraceChars = 260,
        maxSignatures = 500,
        stateFile = "astral_dahood_error_state.json",
    }
    local previous = genv.DHErrorReport
    if previous and previous.destroy then
        pcall(previous.destroy)
    end
    local chunk = "astral_dahood"
    pcall(function()
        local name = debug.info(1, "s")
        if type(name) == "string" and name ~= "" then
            chunk = name
        end
    end)
    local R = {
        config = CONFIG,
        chunk = chunk,
        created = os.clock(),
        queue = {},
        seen = {},
        rawSeen = {},
        seenCount = 0,
        rawCount = 0,
        distinct = 0,
        sent = 0,
        failed = 0,
        suppressed = 0,
        skipped = 0,
        capped = 0,
        captured = {},
        dryRun = false,
    }
    genv.DHErrorReport = R
    local CAUSES = {
        { "silent aim visuals", "Silent Aim (visuals)" },
        { "silentvisuals", "Silent Aim (visuals)" },
        { "namecall hook", "Silent Aim (hook install)" },
        { "__index hook", "Silent Aim (hook install)" },
        { "silent", "Silent Aim" },
        { "triggerbot", "Triggerbot" },
        { "desync", "Anti Ragebot (desync)" },
        { "resolver", "Anti Ragebot (resolver)" },
        { "antirage", "Anti Ragebot" },
        { "anti rage", "Anti Ragebot" },
        { "fightback", "Fight Back" },
        { "fight back", "Fight Back" },
        { "killaura", "Kill Aura" },
        { "kill aura", "Kill Aura" },
        { "multiequip", "Multi Equip" },
        { "multi equip", "Multi Equip" },
        { "damagemarker", "Damage Marker" },
        { "damage marker", "Damage Marker" },
        { "weaponpath", "Weapon Path" },
        { "weapon path", "Weapon Path" },
        { "replicate", "Replicate Character" },
        { "[farm]", "Money / Skinny Farm" },
        { "[mods]", "Gun Mods" },
        { "[rage]", "Rage tab" },
        { "[combat]", "Target tab actions (Stomp / Fling / Kill)" },
        { "[protection]", "Protection" },
        { "[graphics]", "Graphics" },
        { "[esp", "ESP" },
        { "[logo]", "Menu logo" },
        { "[watermark]", "Watermark" },
        { "autoequip", "Auto Equip" },
        { "screenfov", "FOV changer" },
        { "fovcircle", "FOV Circle" },
        { "camlock", "Cam-Lock" },
        { "miscmovement", "Movement" },
        { "movement failed", "Movement" },
        { "natural failed", "Movement (natural)" },
        { "fly failed", "Fly" },
        { "hop failed", "Movement (hop)" },
        { "spin failed", "Spin" },
        { "jitter failed", "Jitter" },
        { "anim failed", "Animations" },
        { "lighting failed", "World (lighting)" },
        { "colorcorrection", "World (color correction)" },
        { "weaponvisuals", "Weapon visuals" },
        { "charactervisuals", "Character visuals" },
    }
    local SECTIONS = {
    }
    local function errorLine(text, trace)
        for _, source in ipairs({ text, trace or "" }) do
            local _, last = string.find(source, chunk .. ":", 1, true)
            if last then
                local line = tonumber(string.match(source, "^%d+", last + 1))
                if line then
                    return line
                end
            end
        end
        return nil
    end
    local function sectionOf(line)
        local name
        for _, entry in ipairs(SECTIONS) do
            if entry[1] > line then
                break
            end
            name = entry[2]
        end
        return name
    end
    local function classify(tag, text, trace)
        local hay = string.lower((tag and ("[" .. tag .. "] ") or "") .. text .. " " .. (trace or ""))
        local line = errorLine(text, trace)
        local section = line and sectionOf(line)
        local where = section and string.format("\nNearest heading above line %d: %s", line, section) or ""
        for _, pair in ipairs(CAUSES) do
            if string.find(hay, pair[1], 1, true) then
                return pair[2] .. where
            end
        end
        if section then
            return string.format("Maybe %s (nearest heading above line %d)", section, line)
        end
        return "Unknown, not matched to a feature"
    end
    local function normalize(text)
        text = string.gsub(text, "0x%x+", "0x#")
        text = string.gsub(text, "%d+%.%d+", "#")
        text = string.gsub(text, "%d%d%d%d%d%d+", "#")
        return string.sub(text, 1, 160)
    end
    local function sanitize(text)
        text = tostring(text or "")
        text = string.gsub(text, "(%a:[\\/][Uu]sers[\\/])[^\\/%s\"']+", "%1<user>")
        text = string.gsub(text, "```", "'''")
        text = string.gsub(text, "`", "'")
        text = string.gsub(text, "[%c]", function(c)
            return (c == "\n" or c == "\t") and c or " "
        end)
        return text
    end
    local function trunc(text, limit)
        if #text <= limit then
            return text
        end
        local cut = string.sub(text, 1, limit)
        local tries = 0
        while not utf8.len(cut) and tries < 4 do
            cut = string.sub(cut, 1, -2)
            tries += 1
        end
        return cut .. "..."
    end
    local function firstLines(text, count)
        local out = {}
        for line in string.gmatch(text or "", "[^\n]+") do
            out[#out + 1] = line
            if #out >= count then
                break
            end
        end
        return table.concat(out, "\n")
    end
    local gameLabel
    local function getGame()
        if gameLabel then
            return gameLabel
        end
        local name = tostring(game.Name)
        pcall(function()
            local info = MarketplaceService:GetProductInfo(game.PlaceId)
            if info and info.Name then
                name = info.Name
            end
        end)
        gameLabel = string.format("%s (PlaceId %d)", name, game.PlaceId)
        return gameLabel
    end
    local executorLabel
    local function getExecutor()
        if executorLabel then
            return executorLabel
        end
        local name, version
        pcall(function()
            name, version = identifyexecutor()
        end)
        executorLabel = tostring(name or "unknown") .. (version and (" " .. tostring(version)) or "")
        return executorLabel
    end
    local function getUser()
        local player = Players.LocalPlayer
        if not player then
            return "unknown"
        end
        return string.format("%s (@%s) | id %d", player.DisplayName, player.Name, player.UserId)
    end
    local function buildBody(entry)
        local isTest = entry.kind == "test"
        local errorText = trunc(sanitize(entry.text), CONFIG.maxErrorChars)
        if entry.trace and entry.trace ~= "" then
            errorText = errorText .. "\n-- at --\n" .. trunc(sanitize(entry.trace), CONFIG.maxTraceChars)
        end
        local cause = isTest and "None, this is a test" or classify(entry.tag, entry.text, entry.trace)
        local payload = {
            username = CONFIG.botName,
            allowed_mentions = { parse = {} },
            embeds = {
                {
                    title = isTest and "Test report (no error)" or "Script error",
                    color = isTest and 0x30A46C or 0xE5484D,
                    fields = {
                        { name = "Game", value = "`" .. sanitize(getGame()) .. "`", inline = true },
                        { name = "User", value = "`" .. sanitize(getUser()) .. "`", inline = true },
                        { name = "Executor", value = "`" .. sanitize(getExecutor()) .. "`", inline = true },
                        { name = "Likely cause", value = cause, inline = false },
                        { name = "Error", value = "```\n" .. errorText .. "\n```", inline = false },
                    },
                    footer = { text = string.format("%s | seen %dx", entry.kind, entry.count or 1) },
                    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                },
            },
        }
        return HttpService:JSONEncode(payload), cause
    end
    local function getRequest()
        return genv.request or genv.http_request or (genv.http and genv.http.request) or (genv.syn and genv.syn.request) or request or http_request
    end
    local function post(body)
        if R.dryRun then
            R.captured[#R.captured + 1] = body
            return true
        end
        local req = getRequest()
        if not req then
            return false, "this executor has no request function"
        end
        local ok, res = pcall(req, {
            Url = CONFIG.webhook,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body,
        })
        if not ok then
            return false, tostring(res)
        end
        if type(res) ~= "table" then
            return false, tostring(res)
        end
        local code = res.StatusCode or res.Status
        R.lastStatus = code
        if type(code) == "number" and code >= 200 and code < 300 then
            return true
        end
        if code == 429 then
            local retry = 3
            pcall(function()
                retry = tonumber(HttpService:JSONDecode(res.Body).retry_after) or 3
            end)
            return false, "rate limited", retry
        end
        return false, "http " .. tostring(code)
    end
    local function loadState()
        if R.state then
            return
        end
        R.state = {}
        pcall(function()
            if isfile and isfile(CONFIG.stateFile) then
                local data = HttpService:JSONDecode(readfile(CONFIG.stateFile))
                if type(data) == "table" then
                    for sig, at in pairs(data) do
                        if type(at) == "number" then
                            R.state[sig] = at
                        end
                    end
                end
            end
        end)
    end
    local function saveState()
        pcall(function()
            local now = os.time()
            for sig, at in pairs(R.state) do
                if now - at > CONFIG.dedupeSeconds then
                    R.state[sig] = nil
                end
            end
            writefile(CONFIG.stateFile, HttpService:JSONEncode(R.state))
        end)
    end
    function R.enabled()
        return not (R.toggle and R.toggle.Value == false)
    end
    local function deliver(entry)
        local ok, body, cause = pcall(buildBody, entry)
        if not ok then
            return false, "could not build the report: " .. tostring(body)
        end
        entry.cause = cause
        for _ = 1, 3 do
            local posted, err, retry = post(body)
            if posted then
                return true
            end
            if not retry then
                return false, err
            end
            task.wait(retry + 0.5)
        end
        return false, "rate limited"
    end
    local function worker()
        loadState()
        while true do
            local entry = R.queue[1]
            if not entry then
                return
            end
            local now = os.clock()
            if R.closed and now > R.closedAt + CONFIG.drainSeconds then
                return
            end
            if entry.kind ~= "test" and not R.closed and now < R.created + CONFIG.startDelay then
                task.wait(math.min(0.5, R.created + CONFIG.startDelay - now))
            elseif now < entry.readyAt then
                task.wait(0.1)
            else
                table.remove(R.queue, 1)
                local skip = false
                if entry.kind ~= "test" then
                    local at = R.state[entry.sig]
                    if not R.enabled() then
                        R.suppressed += 1
                        skip = true
                    elseif at and os.time() - at < CONFIG.dedupeSeconds then
                        R.skipped += 1
                        skip = true
                    end
                end
                if not skip then
                    local ok, err = deliver(entry)
                    if ok then
                        if entry.kind ~= "test" then
                            R.sent += 1
                            if not R.dryRun then
                                R.state[entry.sig] = os.time()
                                saveState()
                            end
                        end
                    else
                        R.failed += 1
                        R.lastError = err
                        rawWarn("[error report] could not post: " .. tostring(err))
                    end
                    if entry.onDone then
                        pcall(entry.onDone, ok, err)
                    end
                    if R.onChange then
                        pcall(R.onChange)
                    end
                    task.wait(CONFIG.minGap)
                end
            end
        end
    end
    function R.kick()
        if R.running then
            return
        end
        R.running = true
        task.spawn(function()
            local ok, err = pcall(worker)
            R.running = false
            if not ok then
                rawWarn("[error report] " .. tostring(err))
            end
        end)
    end
    function R.report(kind, text, tag, trace)
        if R.closed or R.busy then
            return nil
        end
        R.busy = true
        local result
        pcall(function()
            text = tostring(text)
            local known = R.rawSeen[text]
            if known then
                local old = R.seen[known]
                if old then
                    old.count += 1
                end
                return
            end
            if R.toggle and R.toggle.Value == false then
                R.suppressed += 1
                return
            end
            local firstLine = string.match(text, "^[^\n]*")
            local from = string.find(firstLine, chunk .. ":", 1, true)
            if from then
                firstLine = string.sub(firstLine, from)
            end
            local sig = (tag or "") .. "|" .. normalize(firstLine)
            if R.rawCount >= CONFIG.maxSignatures then
                R.rawSeen = {}
                R.rawCount = 0
            end
            R.rawSeen[text] = sig
            R.rawCount += 1
            local old = R.seen[sig]
            if old then
                old.count += 1
                return
            end
            if R.seenCount >= CONFIG.maxSignatures then
                return
            end
            R.seenCount += 1
            if R.distinct >= CONFIG.maxPerSession then
                R.capped += 1
                return
            end
            R.distinct += 1
            if type(trace) == "function" then
                trace = trace()
            end
            local entry = {
                kind = kind,
                text = text,
                tag = tag,
                trace = trace,
                sig = sig,
                count = 1,
                readyAt = os.clock() + ((kind == "uncaught" and not trace) and CONFIG.traceWait or 0),
            }
            R.seen[sig] = entry
            R.queue[#R.queue + 1] = entry
            result = entry
            R.kick()
        end)
        R.busy = false
        return result
    end
    function R.sendTest(done)
        if R.closed then
            return
        end
        table.insert(R.queue, 1, {
            kind = "test",
            text = "Test report from UI Settings > Error Reports. No error happened.",
            sig = "test",
            count = 1,
            readyAt = 0,
            onDone = done,
        })
        R.kick()
    end
    function R.destroy()
        if R.closed then
            return
        end
        R.closed = true
        R.closedAt = os.clock()
        if R.conn then
            R.conn:Disconnect()
            R.conn = nil
        end
        if genv.DHErrorReport == R then
            genv.DHErrorReport = nil
        end
        if genv.DHErrorHooks and genv.DHErrorHooks.reporter == R then
            genv.DHErrorHooks.reporter = nil
        end
        if #R.queue > 0 then
            R.kick()
        end
    end
    local function isOurs(message)
        local first, last = string.find(message, chunk .. ":", 1, true)
        return first ~= nil and string.find(message, "^%d", last + 1) ~= nil
    end
    R.conn = LogService.MessageOut:Connect(function(message, messageType)
        local collecting = R.collecting
        if collecting then
            if string.find(message, "Stack End", 1, true) then
                R.collecting = nil
            elseif string.find(message, "Stack Begin", 1, true) then
                collecting.inStack = true
            elseif collecting.inStack and #collecting.lines < 4 and string.find(message, chunk, 1, true) then
                collecting.lines[#collecting.lines + 1] = (string.gsub(message, "^Script '[^']*', ", ""))
                collecting.trace = table.concat(collecting.lines, "\n")
            end
        end
        if messageType == Enum.MessageType.MessageError and isOurs(message) then
            R.collecting = nil
            local entry = R.report("uncaught", message, nil, nil)
            if entry then
                entry.lines = {}
                R.collecting = entry
            end
        end
    end)
    function R.reportUncaught(err, trace)
        return R.report("uncaught", tostring(err), nil, trace)
    end
    local hooks = genv.DHErrorHooks
    if not hooks then
        hooks = { installed = {} }
        genv.DHErrorHooks = hooks
    end
    if not hooks.guard then
        local function finish(ok, ...)
            if ok then
                return ...
            end
            error((...), 0)
        end
        local function handler(err)
            local reporter = hooks.reporter
            if reporter and not reporter.closed then
                pcall(reporter.reportUncaught, err, firstLines(debug.traceback("", 2), 4))
            end
            return err
        end
        function hooks.guard(fn)
            return function(...)
                return finish(xpcall(fn, handler, ...))
            end
        end
        function hooks.ours(fn)
            return type(fn) == "function" and debug.info(fn, "s") == hooks.chunk
        end
    end
    hooks.reporter = R
    hooks.chunk = chunk
    local hookfn = genv.hookfunction
    if hookfn then
        local function hookCallbackArgument(label, target, position)
            if hooks.installed[label] == true then
                return
            end
            local done, why = pcall(function()
                local original
                original = hookfn(target, function(...)
                    local fn = select(position, ...)
                    if hooks.ours(fn) then
                        local args = table.pack(...)
                        args[position] = hooks.guard(fn)
                        return original(table.unpack(args, 1, args.n))
                    end
                    return original(...)
                end)
            end)
            hooks.installed[label] = done or tostring(why)
        end
        hookCallbackArgument("spawn", task.spawn, 1)
        hookCallbackArgument("defer", task.defer, 1)
        hookCallbackArgument("delay", task.delay, 2)
        hookCallbackArgument("BindToRenderStep", RunService.BindToRenderStep, 4)
    end
    local hookmeta = genv.hookmetamethod
    if hookmeta and hooks.installed.signals ~= true then
        local done, why = pcall(function()
            local wrappers = setmetatable({}, { __mode = "k" })
            local original
            original = hookmeta(RunService.Heartbeat, "__index", function(self, key)
                local value = original(self, key)
                if (key == "Connect" or key == "Once") and type(value) == "function" and debug.info(2, "s") == hooks.chunk then
                    local wrapper = wrappers[value]
                    if not wrapper then
                        wrapper = function(signal, fn, ...)
                            if hooks.ours(fn) then
                                fn = hooks.guard(fn)
                            end
                            return value(signal, fn, ...)
                        end
                        wrappers[value] = wrapper
                    end
                    return wrapper
                end
                return value
            end)
        end)
        hooks.installed.signals = done or tostring(why)
    end
    function R.wrapSafeCallback(library)
        local original = library.SafeCallback
        if type(original) ~= "function" or library.DHSafeCallbackWrapped then
            return
        end
        library.DHSafeCallbackWrapped = true
        library.SafeCallback = function(self, fn, ...)
            if hooks.ours(fn) then
                fn = hooks.guard(fn)
            end
            return original(self, fn, ...)
        end
    end
    local function joinArguments(...)
        local parts = {}
        for index = 1, select("#", ...) do
            parts[index] = tostring((select(index, ...)))
        end
        return table.concat(parts, " ")
    end
    local function warnAndReport(...)
        rawWarn(...)
        if R.closed or R.busy then
            return
        end
        local joined, text = pcall(joinArguments, ...)
        if not joined then
            return
        end
        if R.rawSeen[text] then
            R.report("warn", text)
            return
        end
        local trace = firstLines(debug.traceback("", 2), 3)
        R.report("warn", text, string.match(text, "^%[([^%]]+)%]"), trace)
    end
    return warnAndReport
end)()
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
if genv.DHErrorReport then
    genv.DHErrorReport.wrapSafeCallback(Library)
end
Library.DHKeyHeld = function(picker)
    if picker.Mode == "Hold" and (picker.Value == "MB2" or picker.Value == "MB3") then
        local UIS = game:GetService("UserInputService")
        local button = picker.Value == "MB2" and Enum.UserInputType.MouseButton2 or Enum.UserInputType.MouseButton3
        return UIS:IsMouseButtonPressed(button) and not UIS:GetFocusedTextBox()
    end
    return picker:GetState()
end
local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua"))()
local Options = Library.Options
local Toggles = Library.Toggles
local Window = Library:CreateWindow({
    Title = "astral dahood",
    Footer = "Da Hood",
    Icon = "crosshair",
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.RightShift,
    NotifySide = "Right",
    ShowCustomCursor = false,
})
local Tabs = {
    Main = Window:AddTab("Main", "crosshair"),
    ESP = Window:AddTab("ESP", "eye"),
    Movement = Window:AddTab("Movement", "wind"),
    Anti = Window:AddTab("Anti", "shield"),
    Target = Window:AddTab("Target", "users"),
    Rage = Window:AddTab("Rage", "swords"),
    Mods = Window:AddTab("Mods", "wrench"),
    Misc = Window:AddTab("Misc", "box"),
    Visuals = Window:AddTab("Visuals", "paintbrush"),
    Sound = Window:AddTab("Sound", "volume-2"),
    ["Shop / TP"] = Window:AddTab("Shop / TP", "shopping-cart"),
    World = Window:AddTab("World", "globe"),
    ["UI Settings"] = Window:AddTab("UI Settings", "settings"),
}
;(function()
    local DATA = table.concat({
        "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",
        "8vH/AZZozgyOSMalAAAAAElFTkSuQmCC",
    })
    pcall(function()
        writefile("astral_dahood_logo_small.png", crypt.base64decode(table.concat({
            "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",
        })))
    end)
    local function findTitle()
        local roots = {}
        local okHui, hui = pcall(gethui)
        if okHui and hui then
            roots[#roots + 1] = hui
        end
        roots[#roots + 1] = game:GetService("CoreGui")
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("TextLabel") and d.Text == "astral dahood" and d.Parent and d.Parent:FindFirstChildOfClass("UIListLayout") then
                    return d
                end
            end
        end
        return nil
    end
    task.defer(function()
        local ok, err = pcall(function()
            local file = "astral_dahood_logo.png"
            writefile(file, crypt.base64decode(DATA))
            local asset = getcustomasset(file)
            local label
            for _ = 1, 20 do
                label = findTitle()
                if label then
                    break
                end
                task.wait(0.1)
            end
            if not label then
                return
            end
            local holder = label.Parent
            for _, child in ipairs(holder:GetChildren()) do
                if child:IsA("ImageLabel") and child.Name ~= "AstralLogo" then
                    child.Visible = false
                end
            end
            label.Visible = false
            local logo = Instance.new("ImageLabel")
            logo.Name = "AstralLogo"
            logo.BackgroundTransparency = 1
            logo.Image = asset
            logo.ScaleType = Enum.ScaleType.Fit
            logo.Size = UDim2.fromOffset(78, 40)
            logo.LayoutOrder = -1
            logo.Parent = holder
        end)
        if not ok then
            warn("[logo] " .. tostring(err))
        end
    end)
end)()
local CamGroup = Tabs.Main:AddGroupbox({ Side = "Left", Name = "Cam-Lock", IconName = "lock", Collapsed = true })
CamGroup:AddToggle("CamLock_Enabled", {
    Text = "Enabled",
    Default = false,
}):AddKeyPicker("CamLock_Key", {
            Default = "MB2",
            Mode = "Hold",
            Text = "Cam-Lock",
            NoUI = false,
})
do
    local Dep = CamGroup:AddDependencyBox()
    Dep:AddSlider("CamLock_Smoothness", {
        Compact = true,
        Text = "Smoothness",
        Default = 0,
        Min = 0,
        Max = 20,
        Rounding = 0,
    })
    Dep:AddSlider("CamLock_PredX", {
        Compact = true,
        Text = "Prediction X",
        Default = 0,
        Min = 0,
        Max = 0.5,
        Rounding = 2,
        Suffix = "s",
    })
    Dep:AddSlider("CamLock_PredY", {
        Compact = true,
        Text = "Prediction Y",
        Default = 0,
        Min = 0,
        Max = 0.5,
        Rounding = 2,
        Suffix = "s",
    })
    Dep:AddDropdown("CamLock_AimPart", {
        Values = { "Head", "Root", "Random", "Closest" },
        Default = "Head",
        Multi = false,
        Text = "Aim Part",
    })
    Dep:AddDropdown("CamLock_TargetMode", {
        Values = { "Character", "Mouse" },
        Default = "Character",
        Multi = false,
        Text = "Closest to",
    })
    Dep:AddSlider("CamLock_MaxDistance", {
        Compact = true,
        Text = "Max Distance",
        Default = 750,
        Min = 50,
        Max = 2000,
        Rounding = 0,
        Suffix = " studs",
    })
    Dep:AddDivider("Checks")
    Dep:AddToggle("CamLock_WallCheck", {
        Text = "Wall Check",
        Default = true,
    })
    Dep:AddToggle("CamLock_KnockedCheck", {
        Text = "Knocked Check",
        Default = true,
    })
    Dep:AddToggle("CamLock_AutoRelock", {
        Text = "Auto-Relock",
        Default = false,
    })
    Dep:AddDivider()
    Dep:SetupDependencies({ { Toggles.CamLock_Enabled, true } })
end
local TargetLabel = CamGroup:AddLabel("Target: none")
local SilentGroup = Tabs.Main:AddGroupbox({ Side = "Left", Name = "Silent Aim", IconName = "target", Collapsed = true })
SilentGroup:AddToggle("SilentAim_Enabled", {
    Text = "Enabled",
    Default = false,
}):AddKeyPicker("SilentAim_Key", {
            Default = "V",
            Mode = "Hold",
            Text = "Silent Aim",
            NoUI = false,
})
do
    local Dep = SilentGroup:AddDependencyBox()
    Dep:AddDropdown("SilentAim_TargetMode", {
        Values = { "Character", "Mouse" },
        Default = "Character",
        Multi = false,
        Text = "Closest to",
    })
    Dep:AddSlider("SilentAim_Chance", {
        Compact = true,
        Text = "Activation Chance",
        Default = 100,
        Min = 1,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddDivider("Checks")
    Dep:AddToggle("SilentAim_WallCheck", {
        Text = "Wall Check",
        Default = true,
    })
    Dep:AddToggle("SilentAim_KnockedCheck", {
        Text = "Knocked Check",
        Default = true,
    })
    Dep:AddToggle("SilentAim_AutoRelock", {
        Text = "Auto-Relock",
        Default = true,
    })
    Dep:AddDivider("Visuals")
    Dep:AddToggle("SilentAim_Tracer", {
        Text = "Target Tracer",
        Default = true,
    }):AddColorPicker("SilentAim_TracerColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Tracer Color",
    })
    Dep:AddToggle("SilentAim_Dot", {
        Text = "Target Dot",
        Default = true,
    }):AddColorPicker("SilentAim_DotColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Dot Color",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddDropdown("SilentAim_DotPart", {
            Values = { "Head", "Body" },
            Default = "Head",
            Multi = false,
            Text = "Dot Part",
        })
        Dep:SetupDependencies({ { Toggles.SilentAim_Dot, true } })
    end
    Dep:AddToggle("SilentAim_Highlight", {
        Text = "Target Highlight",
        Default = false,
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddLabel("Highlight Color"):AddColorPicker("SilentAim_HighlightFill", {
            Default = Color3.fromRGB(255, 70, 70),
            Title = "Highlight Fill",
        }):AddColorPicker("SilentAim_HighlightOutline", {
            Default = Color3.fromRGB(255, 255, 255),
            Title = "Highlight Outline",
        })
        Dep:AddSlider("SilentAim_HighlightFillT", {
            Compact = true,
            Text = "Fill Transparency",
            Default = 0.5,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })
        Dep:AddToggle("SilentAim_HighlightWalls", {
            Text = "Through Walls",
            Default = true,
        })
        Dep:SetupDependencies({ { Toggles.SilentAim_Highlight, true } })
    end
    Dep:AddDivider("Hook")
    Dep:AddDropdown("SilentAim_Method", {
        Values = { "Raycast", "Mouse.Hit/Target" },
        Default = "Mouse.Hit/Target",
        Multi = false,
        Text = "Method",
    })
    Dep:SetupDependencies({ { Toggles.SilentAim_Enabled, true } })
end
local MiscGroup = Tabs.Main:AddGroupbox({ Side = "Left", Name = "Misc", IconName = "wrench", Collapsed = true })
MiscGroup:AddToggle("CamLock_WeaponCheck", {
    Text = "Weapon Equipped Check",
    Default = true,
})
MiscGroup:AddToggle("CamLock_AutoEquip", {
    Text = "Auto Equip Weapon",
    Default = false,
})
local TriggerGroup = Tabs.Main:AddGroupbox({ Side = "Right", Name = "Triggerbot", IconName = "zap", Collapsed = true })
TriggerGroup:AddToggle("Triggerbot_Enabled", {
    Text = "Enabled",
    Default = false,
})
do
    local Dep = TriggerGroup:AddDependencyBox()
    Dep:AddDropdown("Triggerbot_TargetMode", {
        Values = { "in Silent Aim FOV", "on mouse" },
        Default = "in Silent Aim FOV",
        Multi = false,
        Text = "Fire when Target",
    })
    Dep:AddDivider("Checks")
    Dep:AddToggle("Triggerbot_WallCheck", {
        Text = "Wall Check",
        Default = true,
    })
    Dep:AddToggle("Triggerbot_KnockedCheck", {
        Text = "Knocked Check",
        Default = true,
    })
    Dep:AddToggle("Triggerbot_DistanceCheck", {
        Text = "Distance Check",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.Triggerbot_Enabled, true } })
end
local FovGroup = Tabs.Main:AddGroupbox({ Side = "Right", Name = "FOV", IconName = "circle-dot", Collapsed = true })
FovGroup:AddToggle("CamLock_FOVCircle", {
    Text = "FOV Circle",
    Default = false,
}):AddColorPicker("CamLock_FOVColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "FOV Color",
})
do
    local Dep = FovGroup:AddDependencyBox()
    Dep:AddDropdown("CamLock_FOVCenter", {
        Values = { "Center", "Mouse" },
        Default = "Center",
        Multi = false,
        Text = "Circle Position",
    })
    Dep:AddSlider("CamLock_FOV", {
        Compact = true,
        Text = "FOV",
        Default = 90,
        Min = 0,
        Max = 180,
        Rounding = 0,
        Suffix = " deg",
    })
    Dep:AddSlider("CamLock_FOVTransparency", {
        Compact = true,
        Text = "Transparency",
        Default = 50,
        Min = 0,
        Max = 100,
        Rounding = 0,
    })
    Dep:AddSlider("CamLock_FOVSides", {
        Compact = true,
        Text = "Sides",
        Default = 32,
        Min = 3,
        Max = 64,
        Rounding = 0,
    })
    Dep:AddDivider("Rotation")
    Dep:AddToggle("CamLock_FOVRotate", {
        Text = "Rotate",
        Default = false,
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("CamLock_FOVRotateSpeed", {
            Compact = true,
            Text = "Rotate Speed",
            Default = 30,
            Min = 0,
            Max = 720,
            Rounding = 0,
            Suffix = " deg/s",
        })
        Dep:SetupDependencies({ { Toggles.CamLock_FOVRotate, true } })
    end
    Dep:AddDivider("Fill")
    Dep:AddToggle("CamLock_FOVFill", {
        Text = "Fill",
        Default = false,
    }):AddColorPicker("CamLock_FOVFillColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Fill Color",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("CamLock_FOVFillTransparency", {
            Compact = true,
            Text = "Fill Transparency",
            Default = 50,
            Min = 0,
            Max = 100,
            Rounding = 0,
        })
        Dep:SetupDependencies({ { Toggles.CamLock_FOVFill, true } })
    end
    Dep:SetupDependencies({ { Toggles.CamLock_FOVCircle, true } })
end
local ESP_FONT_NAMES = {
    "GothamMedium",
    "Gotham",
    "GothamBold",
    "GothamBlack",
    "Arial",
    "ArialBold",
    "SourceSans",
    "SourceSansBold",
    "Roboto",
    "RobotoMono",
    "Code",
    "Cartoon",
    "SciFi",
    "Fantasy",
    "Arcade",
    "Bangers",
    "Creepster",
    "Oswald",
    "Ubuntu",
    "Nunito",
    "Michroma",
    "PermanentMarker",
}
local EspGeneral = Tabs.ESP:AddGroupbox({ Side = "Left", Name = "ESP General", IconName = "eye", Collapsed = true })
EspGeneral:AddToggle("ESP_Enabled", {
    Text = "Enable ESP",
    Default = false,
})
EspGeneral:AddToggle("ESP_Preview", {
    Text = "ESP Preview",
    Default = false,
})
do
    local Dep = EspGeneral:AddDependencyBox()
    Dep:AddToggle("ESP_ShowSelf", {
        Text = "Show Self",
        Default = false,
    })
    Dep:AddSlider("ESP_MaxDistance", {
        Compact = true,
        Text = "Max Distance",
        Default = 1500,
        Min = 50,
        Max = 5000,
        Rounding = 0,
        Suffix = " studs",
    })
    Dep:AddSlider("ESP_BoxPadding", {
        Compact = true,
        Text = "Box Padding",
        Default = 0.15,
        Min = 0,
        Max = 2,
        Rounding = 2,
        Suffix = " studs",
    })
    Dep:AddSlider("ESP_Smoothing", {
        Compact = true,
        Text = "Box Smoothing",
        Default = 35,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddDivider("Fading")
    Dep:AddToggle("ESP_DistanceFade", {
        Text = "Distance Fade",
        Default = false,
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("ESP_FadeStart", {
            Compact = true,
            Text = "Fade Start",
            Default = 400,
            Min = 10,
            Max = 5000,
            Rounding = 0,
            Suffix = " studs",
        })
        Dep:AddSlider("ESP_FadeMinOpacity", {
            Compact = true,
            Text = "Far Opacity",
            Default = 15,
            Min = 0,
            Max = 100,
            Rounding = 0,
            Suffix = "%",
        })
        Dep:SetupDependencies({ { Toggles.ESP_DistanceFade, true } })
    end
    Dep:AddToggle("ESP_EdgeFade", {
        Text = "Off-Screen Fade",
        Default = false,
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("ESP_EdgeFadeSize", {
            Compact = true,
            Text = "Edge Fade Size",
            Default = 20,
            Min = 5,
            Max = 50,
            Rounding = 0,
            Suffix = "%",
        })
        Dep:SetupDependencies({ { Toggles.ESP_EdgeFade, true } })
    end
    Dep:AddDivider("Visibility Colors")
    Dep:AddToggle("ESP_VisCheck", {
        Text = "Visibility Colors",
        Default = false,
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddLabel("Visible"):AddColorPicker("ESP_VisibleColor", {
            Default = Color3.fromRGB(80, 255, 120),
            Title = "Visible Color",
        })
        Dep:AddLabel("Hidden"):AddColorPicker("ESP_HiddenColor", {
            Default = Color3.fromRGB(255, 80, 80),
            Title = "Hidden Color",
        })
        Dep:SetupDependencies({ { Toggles.ESP_VisCheck, true } })
    end
    Dep:SetupDependencies({ { Toggles.ESP_Enabled, true } })
end
local Box2DGroup = Tabs.ESP:AddGroupbox({ Side = "Left", Name = "2D Box", IconName = "square", Collapsed = true })
Box2DGroup:AddToggle("Box2D_Enabled", {
    Text = "2D Box",
    Default = false,
}):AddColorPicker("Box2D_Color", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Box Color",
})
do
    local Dep = Box2DGroup:AddDependencyBox()
    Dep:AddDropdown("Box2D_Style", {
        Values = { "Full", "Corners" },
        Default = "Full",
        Text = "Style",
    })
    Dep:AddSlider("Box2D_CornerLength", {
        Compact = true,
        Text = "Corner Length",
        Default = 25,
        Min = 10,
        Max = 50,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddSlider("Box2D_Thickness", {
        Compact = true,
        Text = "Thickness",
        Default = 1,
        Min = 1,
        Max = 5,
        Rounding = 0,
    })
    Dep:AddSlider("Box2D_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddToggle("Box2D_Outline", {
        Text = "Outline",
        Default = true,
    })
    Dep:AddDivider("Fill")
    Dep:AddToggle("Box2D_Fill", {
        Text = "Fill",
        Default = false,
    }):AddColorPicker("Box2D_FillColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Fill Color",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("Box2D_FillTransparency", {
            Compact = true,
            Text = "Fill Transparency",
            Default = 80,
            Min = 0,
            Max = 100,
            Rounding = 0,
            Suffix = "%",
        })
        Dep:SetupDependencies({ { Toggles.Box2D_Fill, true } })
    end
    Dep:SetupDependencies({ { Toggles.Box2D_Enabled, true } })
end
local Box3DGroup = Tabs.ESP:AddGroupbox({ Side = "Left", Name = "3D Box", IconName = "box", Collapsed = true })
Box3DGroup:AddToggle("Box3D_Enabled", {
    Text = "3D Box",
    Default = false,
}):AddColorPicker("Box3D_Color", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Edge Color",
})
do
    local Dep = Box3DGroup:AddDependencyBox()
    Dep:AddSlider("Box3D_Thickness", {
        Compact = true,
        Text = "Edge Thickness",
        Default = 3,
        Min = 1,
        Max = 12,
        Rounding = 0,
    })
    Dep:AddSlider("Box3D_Transparency", {
        Compact = true,
        Text = "Edge Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddDivider("Fill")
    Dep:AddToggle("Box3D_Fill", {
        Text = "Fill",
        Default = false,
    }):AddColorPicker("Box3D_FillColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Fill Color",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("Box3D_FillTransparency", {
            Compact = true,
            Text = "Fill Transparency",
            Default = 85,
            Min = 0,
            Max = 100,
            Rounding = 0,
            Suffix = "%",
        })
        Dep:SetupDependencies({ { Toggles.Box3D_Fill, true } })
    end
    Dep:SetupDependencies({ { Toggles.Box3D_Enabled, true } })
end
local SkeletonGroup = Tabs.ESP:AddGroupbox({ Side = "Left", Name = "Skeleton", IconName = "bone", Collapsed = true })
SkeletonGroup:AddToggle("Skeleton_Enabled", {
    Text = "Skeleton",
    Default = false,
}):AddColorPicker("Skeleton_Color", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Skeleton Color",
})
do
    local Dep = SkeletonGroup:AddDependencyBox()
    Dep:AddSlider("Skeleton_Thickness", {
        Compact = true,
        Text = "Thickness",
        Default = 1,
        Min = 1,
        Max = 5,
        Rounding = 0,
    })
    Dep:AddSlider("Skeleton_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:SetupDependencies({ { Toggles.Skeleton_Enabled, true } })
end
local TracerGroup = Tabs.ESP:AddGroupbox({ Side = "Right", Name = "Tracers", IconName = "route", Collapsed = true })
TracerGroup:AddToggle("ESPTracer_Enabled", {
    Text = "Tracers",
    Default = false,
}):AddColorPicker("ESPTracer_Color", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Tracer Color",
})
do
    local Dep = TracerGroup:AddDependencyBox()
    Dep:AddDropdown("ESPTracer_Origin", {
        Values = { "Top", "Center", "Bottom", "Mouse" },
        Default = "Bottom",
        Text = "Origin",
    })
    Dep:AddDropdown("ESPTracer_Target", {
        Values = { "Head", "Root", "Feet" },
        Default = "Root",
        Text = "Target",
    })
    Dep:AddSlider("ESPTracer_Thickness", {
        Compact = true,
        Text = "Thickness",
        Default = 1,
        Min = 1,
        Max = 5,
        Rounding = 0,
    })
    Dep:AddSlider("ESPTracer_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:SetupDependencies({ { Toggles.ESPTracer_Enabled, true } })
end
local PathGroup = Tabs.ESP:AddGroupbox({ Side = "Right", Name = "Path", IconName = "spline", Collapsed = true })
PathGroup:AddToggle("Path_Enabled", {
    Text = "Path ESP",
    Default = false,
})
do
    local Dep = PathGroup:AddDependencyBox()
    Dep:AddDropdown("Path_Origin", {
        Values = { "Head", "Root", "Feet" },
        Default = "Feet",
        Text = "Origin",
    })
    Dep:AddLabel("Start Color"):AddColorPicker("Path_ColorStart", {
        Default = Color3.fromRGB(170, 85, 255),
        Title = "Start Color (at the player)",
    })
    Dep:AddLabel("End Color"):AddColorPicker("Path_ColorEnd", {
        Default = Color3.fromRGB(60, 160, 255),
        Title = "End Color (oldest part)",
    })
    Dep:AddSlider("Path_Lifetime", {
        Compact = true,
        Text = "Length",
        Default = 3,
        Min = 0.5,
        Max = 10,
        Rounding = 1,
        Suffix = "s",
    })
    Dep:AddSlider("Path_Width", {
        Compact = true,
        Text = "Width",
        Default = 0.35,
        Min = 0.05,
        Max = 1.5,
        Rounding = 2,
        Suffix = " studs",
    })
    Dep:AddSlider("Path_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 15,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddSlider("Path_Glow", {
        Compact = true,
        Text = "Glow",
        Default = 0.6,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    Dep:AddToggle("Path_Fade", {
        Text = "Fade Out",
        Default = true,
    })
    Dep:AddToggle("Path_Taper", {
        Text = "Taper",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.Path_Enabled, true } })
end
local HighlightGroup = Tabs.ESP:AddGroupbox({ Side = "Right", Name = "Highlight", IconName = "sparkles", Collapsed = true })
HighlightGroup:AddToggle("Highlight_Enabled", {
    Text = "Highlight",
    Default = false,
})
do
    local Dep = HighlightGroup:AddDependencyBox()
    Dep:AddLabel("Fill Color"):AddColorPicker("Highlight_FillColor", {
        Default = Color3.fromRGB(170, 85, 255),
        Title = "Fill Color",
    })
    Dep:AddLabel("Outline Color"):AddColorPicker("Highlight_OutlineColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Outline Color",
    })
    Dep:AddSlider("Highlight_FillTransparency", {
        Compact = true,
        Text = "Fill Transparency",
        Default = 65,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddSlider("Highlight_OutlineTransparency", {
        Compact = true,
        Text = "Outline Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddDropdown("Highlight_DepthMode", {
        Values = { "AlwaysOnTop", "Occluded" },
        Default = "AlwaysOnTop",
        Text = "Depth Mode",
    })
    Dep:SetupDependencies({ { Toggles.Highlight_Enabled, true } })
end
local BAR_SIDES = { "Left", "Right", "Top", "Bottom" }
local HealthGroup = Tabs.ESP:AddGroupbox({ Side = "Right", Name = "Health Bar", IconName = "heart", Collapsed = true })
HealthGroup:AddToggle("HealthBar_Enabled", {
    Text = "Health Bar",
    Default = false,
})
do
    local Dep = HealthGroup:AddDependencyBox()
    Dep:AddDropdown("HealthBar_Side", {
        Values = BAR_SIDES,
        Default = "Left",
        Text = "Side",
    })
    Dep:AddSlider("HealthBar_Width", {
        Compact = true,
        Text = "Width",
        Default = 3,
        Min = 1,
        Max = 10,
        Rounding = 0,
        Suffix = " px",
    })
    Dep:AddToggle("HealthBar_Gradient", {
        Text = "Color by Health",
        Default = true,
    })
    Dep:AddLabel("Full Color"):AddColorPicker("HealthBar_ColorFull", {
        Default = Color3.fromRGB(70, 255, 100),
        Title = "Full Health Color",
    })
    Dep:AddLabel("Low Color"):AddColorPicker("HealthBar_ColorLow", {
        Default = Color3.fromRGB(255, 60, 60),
        Title = "Low Health Color",
    })
    Dep:AddSlider("HealthBar_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddToggle("HealthBar_Outline", {
        Text = "Outline",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.HealthBar_Enabled, true } })
end
local ArmorGroup = Tabs.ESP:AddGroupbox({ Side = "Right", Name = "Armor Bar", IconName = "shield", Collapsed = true })
ArmorGroup:AddToggle("ArmorBar_Enabled", {
    Text = "Armor Bar",
    Default = false,
})
do
    local Dep = ArmorGroup:AddDependencyBox()
    Dep:AddDropdown("ArmorBar_Side", {
        Values = BAR_SIDES,
        Default = "Left",
        Text = "Side",
    })
    Dep:AddSlider("ArmorBar_Width", {
        Compact = true,
        Text = "Width",
        Default = 3,
        Min = 1,
        Max = 10,
        Rounding = 0,
        Suffix = " px",
    })
    Dep:AddSlider("ArmorBar_Max", {
        Compact = true,
        Text = "Max Armor",
        Default = 200,
        Min = 50,
        Max = 300,
        Rounding = 0,
    })
    Dep:AddToggle("ArmorBar_AutoMax", {
        Text = "Auto Max",
        Default = true,
    })
    Dep:AddToggle("ArmorBar_ShowFire", {
        Text = "Fire Armor Bar",
        Default = true,
    }):AddColorPicker("ArmorBar_FireColor", {
        Default = Color3.fromRGB(255, 140, 40),
        Title = "Fire Armor Color",
    })
    Dep:AddToggle("ArmorBar_HideEmpty", {
        Text = "Hide When Empty",
        Default = true,
    })
    Dep:AddToggle("ArmorBar_Gradient", {
        Text = "Color by Armor",
        Default = false,
    })
    Dep:AddLabel("Full Color"):AddColorPicker("ArmorBar_ColorFull", {
        Default = Color3.fromRGB(70, 150, 255),
        Title = "Full Armor Color",
    })
    Dep:AddLabel("Low Color"):AddColorPicker("ArmorBar_ColorLow", {
        Default = Color3.fromRGB(120, 90, 255),
        Title = "Low Armor Color",
    })
    Dep:AddSlider("ArmorBar_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:AddToggle("ArmorBar_Outline", {
        Text = "Outline",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.ArmorBar_Enabled, true } })
end
local InfoGroup = Tabs.ESP:AddGroupbox({ Side = "Left", Name = "Info", IconName = "info", Collapsed = true })
InfoGroup:AddToggle("Info_Name", {
    Text = "Name",
    Default = false,
})
InfoGroup:AddToggle("Info_Weapon", {
    Text = "Equipped Weapon",
    Default = false,
})
InfoGroup:AddToggle("Info_Health", {
    Text = "Health",
    Default = false,
})
InfoGroup:AddToggle("Info_Armor", {
    Text = "Armor",
    Default = false,
})
InfoGroup:AddToggle("Info_Distance", {
    Text = "Distance",
    Default = false,
})
InfoGroup:AddToggle("Info_Respect", {
    Text = "Respect",
    Default = false,
})
InfoGroup:AddDivider("Style")
InfoGroup:AddDropdown("Info_Position", {
    Values = { "Auto", "Right", "Left", "Bottom", "Top" },
    Default = "Auto",
    Text = "Position",
})
InfoGroup:AddDropdown("Info_Font", {
    Values = ESP_FONT_NAMES,
    Default = "GothamMedium",
    Searchable = true,
    Text = "Font",
})
InfoGroup:AddSlider("Info_Size", {
    Compact = true,
    Text = "Text Size",
    Default = 13,
    Min = 8,
    Max = 28,
    Rounding = 0,
    Suffix = " px",
})
InfoGroup:AddToggle("Info_ScaleDistance", {
    Text = "Scale With Distance",
    Default = true,
})
InfoGroup:AddSlider("Info_MinScale", {
    Compact = true,
    Text = "Min Scale",
    Default = 65,
    Min = 40,
    Max = 100,
    Rounding = 0,
    Suffix = "%",
})
InfoGroup:AddLabel("Text Color"):AddColorPicker("Info_Color", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Text Color",
})
InfoGroup:AddToggle("Info_Colorize", {
    Text = "Color Health / Armor Text",
    Default = true,
})
InfoGroup:AddToggle("Info_Outline", {
    Text = "Outline",
    Default = true,
})
InfoGroup:AddSlider("Info_Transparency", {
    Compact = true,
    Text = "Transparency",
    Default = 0,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Suffix = "%",
})
local MoveGroup = Tabs.Movement:AddGroupbox({ Side = "Left", Name = "C-Frame Speed", IconName = "gauge", Collapsed = true })
MoveGroup:AddToggle("CFrameSpeed_Enabled", {
    Text = "C-Frame Speed",
    Default = false,
}):AddKeyPicker("CFrameSpeed_Key", {
            Default = "LeftAlt",
            Mode = "Hold",
            Text = "C-Frame Speed",
            NoUI = false,
})
do
    local Dep = MoveGroup:AddDependencyBox()
    Dep:AddSlider("CFrameSpeed_Speed", {
        Compact = true,
        Text = "Speed",
        Default = 50,
        Min = 1,
        Max = 500,
        Rounding = 0,
    })
    Dep:AddToggle("CFrameSpeed_AntiClip", {
        Text = "Anti-Clip",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.CFrameSpeed_Enabled, true } })
end
local NaturalGroup = Tabs.Movement:AddGroupbox({ Side = "Left", Name = "Natural Speed", IconName = "footprints", Collapsed = true })
NaturalGroup:AddToggle("Natural_Enabled", {
    Text = "Natural Speed",
    Default = false,
})
do
    local Dep = NaturalGroup:AddDependencyBox()
    Dep:AddSlider("Natural_Speed", {
        Compact = true,
        Text = "Speed",
        Default = 28,
        Min = 16,
        Max = 50,
        Rounding = 0,
        Suffix = " studs/s",
    })
    Dep:AddToggle("Natural_AntiClip", {
        Text = "Anti-Clip",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.Natural_Enabled, true } })
end
local SpinGroup = Tabs.Anti:AddGroupbox({ Side = "Left", Name = "Spin-Bot", IconName = "rotate-cw", Collapsed = true })
SpinGroup:AddToggle("SpinBot_Enabled", {
    Text = "Spin-Bot",
    Default = false,
}):AddKeyPicker("SpinBot_Key", {
            Default = "V",
            Mode = "Toggle",
            Text = "Spin-Bot",
            NoUI = false,
})
do
    local Dep = SpinGroup:AddDependencyBox()
    Dep:AddSlider("SpinBot_Speed", {
        Compact = true,
        Text = "Spin Speed",
        Default = 720,
        Min = 60,
        Max = 20000,
        Rounding = 0,
        Suffix = " deg/s",
    })
    Dep:AddToggle("SpinBot_Crouch", {
        Text = "Crouch",
        Default = false,
    })
    Dep:SetupDependencies({ { Toggles.SpinBot_Enabled, true } })
end
do
    local JitterGroup = Tabs.Anti:AddGroupbox({ Side = "Right", Name = "Jitter", IconName = "activity", Collapsed = true })
    JitterGroup:AddToggle("Jitter_Enabled", {
        Text = "Jitter",
        Default = false,
    }):AddKeyPicker("Jitter_Key", {
                Default = "J",
                Mode = "Always",
                Text = "Jitter",
                NoUI = false,
    })
    do
        local Dep = JitterGroup:AddDependencyBox()
        Dep:AddDropdown("Jitter_Style", {
            Values = { "Random", "Flip", "Smooth", "Floor" },
            Default = "Flip",
            Multi = false,
            Text = "Style",
        })
        Dep:AddSlider("Jitter_Angle", {
            Compact = true,
            Text = "Angle",
            Default = 60,
            Min = 1,
            Max = 180,
            Rounding = 0,
            Suffix = " deg",
        })
        Dep:AddSlider("Jitter_Rate", {
            Compact = true,
            Text = "Rate",
            Default = 30,
            Min = 1,
            Max = 240,
            Rounding = 0,
            Suffix = " /s",
        })
        do
            local Dep = Dep:AddDependencyBox()
            Dep:AddSlider("Jitter_FloorDepth", {
                Compact = true,
                Text = "Floor Depth",
                Default = 5,
                Min = 2,
                Max = 20,
                Rounding = 1,
                Suffix = " studs",
            })
            Dep:AddSlider("Jitter_FloorChance", {
                Compact = true,
                Text = "Flicker Up Chance",
                Default = 12,
                Min = 0,
                Max = 100,
                Rounding = 0,
                Suffix = "%",
            })
            Dep:AddSlider("Jitter_FloorShootChance", {
                Compact = true,
                Text = "Flicker Up While Shooting",
                Default = 55,
                Min = 0,
                Max = 100,
                Rounding = 0,
                Suffix = "%",
            })
            Dep:SetupDependencies({ { Options.Jitter_Style, "Floor" } })
        end
        Dep:SetupDependencies({ { Toggles.Jitter_Enabled, true } })
    end
end
do
    local ANIM = {
        Dance1 = 507771019,
        Dance2 = 507776043,
        Dance3 = 507777268,
        Laugh = 507770818,
        Fall = 507767968,
        Climb = 507765644,
        Swim = 507784897,
        Dolphin = 3695333486,
        Roll = 2791328524,
        Stomp = 2816431506,
        Block = 2788354405,
        Sprint = 2791325054,
        Bicycle = 4600078411,
        SwimIdle = 13815170144,
        Slide = 15546944790,
        Crouch = 3152394906,
        GoodBoy = 129444129354806,
        BlockFall = 135641387319794,
        Glitch = 93206392584401,
        Possessed = 90708290447388,
        Worm = 135990691658209,
        Tornado = 135373056067761,
    }
    local presets = {
        { name = "Chaos Mix", ids = { ANIM.Dance1, ANIM.Dance2, ANIM.Dance3, ANIM.Roll, ANIM.Stomp, ANIM.Block, ANIM.SwimIdle } },
        { name = "Glitch Flicker", cycle = true, ids = { ANIM.Dance1, ANIM.Roll, ANIM.Stomp, ANIM.Fall, ANIM.Block, ANIM.Climb, ANIM.Sprint, ANIM.Slide, ANIM.Dolphin, ANIM.Swim } },
        { name = "Hard Flicker", cycle = true, ids = { ANIM.Roll, ANIM.Fall, ANIM.Dance2, ANIM.Crouch } },
        { name = "Roll", ids = { ANIM.Roll } },
        { name = "Good Boy", ids = { ANIM.GoodBoy } },
        { name = "Block Fall", ids = { ANIM.BlockFall } },
        { name = "Ancient Robloxian Glitch", ids = { ANIM.Glitch } },
        { name = "Possessed", ids = { ANIM.Possessed } },
        { name = "Worm Floating", ids = { ANIM.Worm } },
        { name = "Tornado", ids = { ANIM.Tornado } },
    }
    local function names()
        local list = {}
        for _, preset in ipairs(presets) do
            table.insert(list, preset.name)
        end
        return list
    end
    local function normalize(raw)
        raw = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if raw == "" then
            return nil
        end
        if raw:match("^%d+$") then
            return "rbxassetid://" .. raw
        end
        local digits = raw:match("^rbxassetid://(%d+)$") or raw:match("(%d+)")
        if digits and (raw:find("roblox.com") or raw:find("assetid")) then
            return "rbxassetid://" .. digits
        end
        return nil
    end
    function Library.AntiAnimResolve()
        local id = normalize(Options.AntiAnim_CustomId.Value)
        if id then
            return { name = "custom " .. id, ids = { id } }
        end
        local wanted = tostring(Options.AntiAnim_Preset.Value or "")
        for _, preset in ipairs(presets) do
            if preset.name == wanted then
                local ids = {}
                for _, animId in ipairs(preset.ids) do
                    table.insert(ids, "rbxassetid://" .. animId)
                end
                return { name = preset.name, ids = ids, cycle = preset.cycle }
            end
        end
        return nil
    end
    local group = Tabs.Anti:AddGroupbox({ Side = "Left", Name = "Animations", IconName = "drama", Collapsed = true })
    group:AddToggle("AntiAnim_Enabled", {
        Text = "Animations",
        Default = false,
    }):AddKeyPicker("AntiAnim_Key", {
                Default = "B",
                Mode = "Always",
                Text = "Animations",
                NoUI = false,
    })
    do
        local Dep = group:AddDependencyBox()
        Dep:AddDropdown("AntiAnim_Preset", {
            Values = names(),
            Default = "Chaos Mix",
            Text = "Animation",
            Searchable = true,
        })
        Dep:AddInput("AntiAnim_CustomId", {
            Text = "Custom Animation ID",
            Default = "",
            Placeholder = "Asset ID (overrides the list)",
        })
        Dep:AddSlider("AntiAnim_Speed", {
            Compact = true,
            Text = "Animation Speed",
            Default = 10,
            Min = 0.5,
            Max = 50,
            Rounding = 1,
            Suffix = "x",
        })
        Dep:SetupDependencies({ { Toggles.AntiAnim_Enabled, true } })
    end
end
local FlyGroup = Tabs.Movement:AddGroupbox({ Side = "Right", Name = "Fly", IconName = "plane", Collapsed = true })
FlyGroup:AddToggle("Fly_Enabled", {
    Text = "Fly",
    Default = false,
}):AddKeyPicker("Fly_Key", {
            Default = "F",
            Mode = "Toggle",
            Text = "Fly",
            NoUI = false,
})
do
    local Dep = FlyGroup:AddDependencyBox()
    Dep:AddSlider("Fly_Speed", {
        Compact = true,
        Text = "Speed",
        Default = 150,
        Min = 5,
        Max = 500,
        Rounding = 0,
        Suffix = " studs/s",
    })
    Dep:AddSlider("Fly_VerticalSpeed", {
        Compact = true,
        Text = "Vertical Speed",
        Default = 150,
        Min = 5,
        Max = 300,
        Rounding = 0,
        Suffix = " studs/s",
    })
    Dep:AddToggle("Fly_FaceCamera", {
        Text = "Face Camera Direction",
        Default = true,
    })
    Dep:AddToggle("Fly_CameraRelative", {
        Text = "Fly Toward Camera",
        Default = true,
    })
    Dep:SetupDependencies({ { Toggles.Fly_Enabled, true } })
end
local MiscMoveGroup = Tabs.Movement:AddGroupbox({ Side = "Right", Name = "Misc", IconName = "settings-2", Collapsed = true })
MiscMoveGroup:AddToggle("NoSlowdown", {
    Text = "No Slow-down",
    Default = false,
})
MiscMoveGroup:AddToggle("InfiniteJump", {
    Text = "Infinite Jump",
    Default = false,
})
MiscMoveGroup:AddToggle("JumpPower_Enabled", {
    Text = "Custom Jump Power",
    Default = false,
})
do
    local Dep = MiscMoveGroup:AddDependencyBox()
    Dep:AddSlider("JumpPower_Value", {
        Compact = true,
        Text = "Jump Power",
        Default = 50,
        Min = 50,
        Max = 200,
        Rounding = 0,
    })
    Dep:SetupDependencies({ { Toggles.JumpPower_Enabled, true } })
end
MiscMoveGroup:AddToggle("NoJumpCooldown", {
    Text = "No Jump Cooldown",
    Default = false,
})
MiscMoveGroup:AddToggle("NoClip", {
    Text = "No Clip",
    Default = false,
}):AddKeyPicker("NoClip_Key", {
    Default = "None",
    Mode = "Toggle",
    SyncToggleState = true,
    Text = "No Clip",
    NoUI = false,
})
do
    local BhopGroup = Tabs.Movement:AddGroupbox({ Side = "Left", Name = "Bunny Hop", IconName = "rabbit", Collapsed = true })
    BhopGroup:AddToggle("Bhop_Enabled", {
        Text = "Bunny Hop",
        Default = false,
    }):AddKeyPicker("Bhop_Key", {
        Default = "Space",
        Mode = "Hold",
        Text = "Bunny Hop",
        NoUI = false,
    })
    do
        local Dep = BhopGroup:AddDependencyBox()
        Dep:AddSlider("Bhop_Gain", {
            Compact = true,
            Text = "Speed Gain",
            Default = 3,
            Min = 0,
            Max = 20,
            Rounding = 1,
            Suffix = " studs/s",
        })
        Dep:AddSlider("Bhop_MaxSpeed", {
            Compact = true,
            Text = "Max Speed",
            Default = 45,
            Min = 16,
            Max = 150,
            Rounding = 0,
            Suffix = " studs/s",
        })
        Dep:SetupDependencies({ { Toggles.Bhop_Enabled, true } })
    end
    local StrafeGroup = Tabs.Movement:AddGroupbox({ Side = "Right", Name = "Air Strafe", IconName = "wind", Collapsed = true })
    StrafeGroup:AddToggle("AirStrafe_Enabled", {
        Text = "Air Strafe",
        Default = false,
    })
    do
        local Dep = StrafeGroup:AddDependencyBox()
        Dep:AddSlider("AirStrafe_Speed", {
            Compact = true,
            Text = "Strafe Speed",
            Default = 30,
            Min = 5,
            Max = 100,
            Rounding = 0,
            Suffix = " studs/s",
        })
        Dep:AddSlider("AirStrafe_Control", {
            Compact = true,
            Text = "Air Control",
            Default = 8,
            Min = 0,
            Max = 30,
            Rounding = 1,
        })
        Dep:AddSlider("AirStrafe_Brake", {
            Compact = true,
            Text = "Air Brake",
            Default = 3,
            Min = 0,
            Max = 20,
            Rounding = 1,
        })
        Dep:AddSlider("AirStrafe_Accel", {
            Compact = true,
            Text = "Acceleration",
            Default = 120,
            Min = 10,
            Max = 600,
            Rounding = 0,
            Suffix = " studs/s2",
        })
        Dep:AddSlider("AirStrafe_MaxSpeed", {
            Compact = true,
            Text = "Max Speed",
            Default = 80,
            Min = 16,
            Max = 250,
            Rounding = 0,
            Suffix = " studs/s",
        })
        Dep:SetupDependencies({ { Toggles.AirStrafe_Enabled, true } })
    end
end
local LightGroup = Tabs.World:AddGroupbox({ Side = "Left", Name = "Lighting", IconName = "sun", Collapsed = true })
LightGroup:AddToggle("Lighting_Enabled", {
    Text = "Override Lighting",
    Default = false,
})
do
    local Dep = LightGroup:AddDependencyBox()
    Dep:AddSlider("Lighting_ClockTime", {
        Compact = true,
        Text = "Clock Time",
        Default = 14,
        Min = 0,
        Max = 24,
        Rounding = 2,
    })
    Dep:AddSlider("Lighting_Brightness", {
        Compact = true,
        Text = "Brightness",
        Default = 2,
        Min = 0,
        Max = 10,
        Rounding = 2,
    })
    Dep:AddSlider("Lighting_Exposure", {
        Compact = true,
        Text = "Exposure",
        Default = 0,
        Min = -3,
        Max = 3,
        Rounding = 2,
    })
    Dep:AddSlider("Lighting_Latitude", {
        Compact = true,
        Text = "Geographic Latitude",
        Default = 41,
        Min = 0,
        Max = 90,
        Rounding = 0,
        Suffix = " deg",
    })
    Dep:AddToggle("Lighting_GlobalShadows", {
        Text = "Global Shadows",
        Default = true,
    })
    Dep:AddDivider("Ambience")
    Dep:AddLabel("Ambient"):AddColorPicker("Lighting_Ambient", {
        Default = Color3.fromRGB(70, 70, 70),
        Title = "Ambient",
    })
    Dep:AddLabel("Outdoor Ambient"):AddColorPicker("Lighting_OutdoorAmbient", {
        Default = Color3.fromRGB(70, 70, 70),
        Title = "Outdoor Ambient",
    })
    Dep:AddDivider("Fog")
    Dep:AddLabel("Fog Color"):AddColorPicker("Lighting_FogColor", {
        Default = Color3.fromRGB(192, 192, 192),
        Title = "Fog Color",
    })
    Dep:AddSlider("Lighting_FogStart", {
        Compact = true,
        Text = "Fog Start",
        Default = 0,
        Min = 0,
        Max = 5000,
        Rounding = 0,
    })
    Dep:AddSlider("Lighting_FogEnd", {
        Compact = true,
        Text = "Fog End",
        Default = 100000,
        Min = 50,
        Max = 100000,
        Rounding = 0,
    })
    Dep:SetupDependencies({ { Toggles.Lighting_Enabled, true } })
end
local ColorGroup = Tabs.World:AddGroupbox({ Side = "Right", Name = "Color Correction", IconName = "palette", Collapsed = true })
ColorGroup:AddToggle("ColorCorrection_Enabled", {
    Text = "Enabled",
    Default = false,
})
do
    local Dep = ColorGroup:AddDependencyBox()
    Dep:AddSlider("ColorCorrection_Brightness", {
        Compact = true,
        Text = "Brightness",
        Default = 0,
        Min = -1,
        Max = 1,
        Rounding = 2,
    })
    Dep:AddSlider("ColorCorrection_Contrast", {
        Compact = true,
        Text = "Contrast",
        Default = 0,
        Min = -1,
        Max = 1,
        Rounding = 2,
    })
    Dep:AddSlider("ColorCorrection_Saturation", {
        Compact = true,
        Text = "Saturation",
        Default = 0,
        Min = -1,
        Max = 1,
        Rounding = 2,
    })
    Dep:AddLabel("Tint"):AddColorPicker("ColorCorrection_Tint", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Tint",
    })
    Dep:SetupDependencies({ { Toggles.ColorCorrection_Enabled, true } })
end
local ScreenGroup = Tabs.World:AddGroupbox({ Side = "Right", Name = "Screen", IconName = "monitor", Collapsed = true })
ScreenGroup:AddToggle("Screen_StretchEnabled", {
    Text = "Stretch Resolution",
    Default = false,
})
do
    local Dep = ScreenGroup:AddDependencyBox()
    Dep:AddSlider("Screen_StretchX", {
        Compact = true,
        Text = "Stretch X",
        Default = 1,
        Min = 0.2,
        Max = 2,
        Rounding = 2,
        Suffix = "x",
    })
    Dep:AddSlider("Screen_StretchY", {
        Compact = true,
        Text = "Stretch Y",
        Default = 1,
        Min = 0.2,
        Max = 2,
        Rounding = 2,
        Suffix = "x",
    })
    Dep:SetupDependencies({ { Toggles.Screen_StretchEnabled, true } })
end
ScreenGroup:AddDivider("Field of View")
ScreenGroup:AddToggle("Screen_FOVEnabled", {
    Text = "Override FOV",
    Default = false,
})
do
    local Dep = ScreenGroup:AddDependencyBox()
    Dep:AddSlider("Screen_FOV", {
        Compact = true,
        Text = "FOV",
        Default = 70,
        Min = 1,
        Max = 120,
        Rounding = 0,
        Suffix = " deg",
    })
    Dep:SetupDependencies({ { Toggles.Screen_FOVEnabled, true } })
end
ScreenGroup:AddDivider("Effects")
ScreenGroup:AddToggle("Screen_Grain", {
    Text = "Grain Effect",
    Default = false,
})
do
    local Dep = ScreenGroup:AddDependencyBox()
    Dep:AddSlider("Screen_GrainIntensity", {
        Compact = true,
        Text = "Grain Intensity",
        Default = 40,
        Min = 1,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Dep:SetupDependencies({ { Toggles.Screen_Grain, true } })
end
local WeaponGroup = Tabs.Visuals:AddGroupbox({ Side = "Right", Name = "Weapon", IconName = "swords", Collapsed = true })
WeaponGroup:AddToggle("Weapon_Real", {
    Text = "Self",
    Default = true,
})
WeaponGroup:AddDivider("Material")
WeaponGroup:AddToggle("WeaponMaterial_Enabled", {
    Text = "Weapon Material",
    Default = false,
})
do
    local Dep = WeaponGroup:AddDependencyBox()
    Dep:AddDropdown("WeaponMaterial_Value", {
        Values = {
            "ForceField",
            "Neon",
            "Glass",
            "Ice",
            "SmoothPlastic",
            "Plastic",
            "Metal",
            "DiamondPlate",
            "Foil",
            "Marble",
            "Granite",
            "Wood",
            "Concrete",
            "Brick",
        },
        Default = "ForceField",
        Text = "Material",
        Searchable = true,
    })
    Dep:SetupDependencies({ { Toggles.WeaponMaterial_Enabled, true } })
end
WeaponGroup:AddDivider("Transparency")
WeaponGroup:AddToggle("WeaponTransparency_Enabled", {
    Text = "Weapon Transparency",
    Default = false,
})
do
    local Dep = WeaponGroup:AddDependencyBox()
    Dep:AddSlider("WeaponTransparency_Value", {
        Compact = true,
        Text = "Transparency",
        Default = 0.5,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    Dep:SetupDependencies({ { Toggles.WeaponTransparency_Enabled, true } })
end
WeaponGroup:AddDivider("Blink")
WeaponGroup:AddToggle("WeaponBlink_Enabled", {
    Text = "Blink",
    Default = false,
})
do
    local Dep = WeaponGroup:AddDependencyBox()
    Dep:AddSlider("WeaponBlink_Speed", {
        Compact = true,
        Text = "Blink Speed",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = " /s",
    })
    Dep:AddSlider("WeaponBlink_Intensity", {
        Compact = true,
        Text = "Blink Intensity",
        Default = 0.5,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    Dep:SetupDependencies({ { Toggles.WeaponBlink_Enabled, true } })
end
WeaponGroup:AddDivider("Color")
WeaponGroup:AddToggle("WeaponColor_Enabled", {
    Text = "Weapon Color Override",
    Default = false,
}):AddColorPicker("WeaponColor_Value", {
    Default = Color3.fromRGB(170, 85, 255),
    Title = "Weapon Color",
})
local CharacterGroup = Tabs.Visuals:AddGroupbox({ Side = "Left", Name = "Character", IconName = "person-standing", Collapsed = true })
CharacterGroup:AddToggle("Character_Self", {
    Text = "Self",
    Default = false,
})
CharacterGroup:AddToggle("Character_Others", {
    Text = "Others",
    Default = false,
})
CharacterGroup:AddDivider("Material")
CharacterGroup:AddToggle("CharacterMaterial_Enabled", {
    Text = "Character Material",
    Default = false,
})
do
    local Dep = CharacterGroup:AddDependencyBox()
    Dep:AddDropdown("CharacterMaterial_Value", {
        Values = {
            "ForceField",
            "Neon",
            "Glass",
            "Ice",
            "SmoothPlastic",
            "Plastic",
            "Metal",
            "DiamondPlate",
            "Foil",
            "Marble",
            "Granite",
            "Wood",
            "Concrete",
            "Brick",
        },
        Default = "ForceField",
        Text = "Material",
        Searchable = true,
    })
    Dep:SetupDependencies({ { Toggles.CharacterMaterial_Enabled, true } })
end
CharacterGroup:AddDivider("Transparency")
CharacterGroup:AddToggle("CharacterTransparency_Enabled", {
    Text = "Character Transparency",
    Default = false,
})
do
    local Dep = CharacterGroup:AddDependencyBox()
    Dep:AddSlider("CharacterTransparency_Value", {
        Compact = true,
        Text = "Transparency",
        Default = 0.5,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    Dep:SetupDependencies({ { Toggles.CharacterTransparency_Enabled, true } })
end
CharacterGroup:AddDivider("Blink")
CharacterGroup:AddToggle("CharacterBlink_Enabled", {
    Text = "Blink",
    Default = false,
})
do
    local Dep = CharacterGroup:AddDependencyBox()
    Dep:AddSlider("CharacterBlink_Speed", {
        Compact = true,
        Text = "Blink Speed",
        Default = 1,
        Min = 0.1,
        Max = 10,
        Rounding = 1,
        Suffix = " /s",
    })
    Dep:AddSlider("CharacterBlink_Intensity", {
        Compact = true,
        Text = "Blink Intensity",
        Default = 0.5,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    Dep:SetupDependencies({ { Toggles.CharacterBlink_Enabled, true } })
end
CharacterGroup:AddDivider("Color")
CharacterGroup:AddToggle("CharacterColor_Enabled", {
    Text = "Character Color Override",
    Default = false,
}):AddColorPicker("CharacterColor_Value", {
    Default = Color3.fromRGB(170, 85, 255),
    Title = "Character Color",
})
local ReplicateGroup = Tabs.Visuals:AddGroupbox({ Side = "Right", Name = "Replicate Character", IconName = "copy", Collapsed = true })
ReplicateGroup:AddToggle("Replicate_Enabled", {
    Text = "Replicate Character",
    Default = false,
})
do
    local Dep = ReplicateGroup:AddDependencyBox()
    Dep:AddDropdown("Replicate_Features", {
        Values = { "Spin-Bot", "Jitter", "Animations", "Target > Actions", "Anti > Anti Ragebot", "Rage > Target Selection" },
        Default = { "Spin-Bot", "Jitter", "Animations", "Target > Actions", "Anti > Anti Ragebot", "Rage > Target Selection" },
        Multi = true,
        Text = "Used By",
    })
    Dep:AddLabel({
        Text = "You always look the same: Visuals -> Character / Weapon -> Self style whatever stands in for you. Below is how your real character (the one the server sees) looks while the duplicate is shown.",
        DoesWrap = true,
    })
    Dep:AddDivider("Real Character")
    Dep:AddDropdown("Replicate_RealStyle", {
        Values = { "Chams", "Plain", "Hidden" },
        Default = "Chams",
        Text = "Real Character Look",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddLabel("Chams Color"):AddColorPicker("Replicate_ChamsFill", {
            Default = Color3.fromRGB(103, 103, 103),
            Title = "Chams Fill",
        }):AddColorPicker("Replicate_ChamsOutline", {
            Default = Color3.fromRGB(255, 255, 255),
            Title = "Chams Outline",
        })
        Dep:AddSlider("Replicate_ChamsFillT", {
            Compact = true,
            Text = "Fill Transparency",
            Default = 0.5,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })
        Dep:AddToggle("Replicate_ChamsWalls", {
            Text = "Through Walls",
            Default = true,
        })
        Dep:SetupDependencies({ { Options.Replicate_RealStyle, "Chams" } })
    end
    Dep:AddToggle("Replicate_Dot", {
        Text = "Target Dot",
        Default = false,
    }):AddColorPicker("Replicate_DotColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Dot Color",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddSlider("Replicate_DotSize", {
            Compact = true,
            Text = "Dot Size",
            Default = 5,
            Min = 2,
            Max = 20,
            Rounding = 0,
            Suffix = " px",
        })
        Dep:SetupDependencies({ { Toggles.Replicate_Dot, true } })
    end
    Dep:AddToggle("Replicate_Tracer", {
        Text = "Target Tracer",
        Default = false,
    }):AddColorPicker("Replicate_TracerColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Tracer Color",
    })
    do
        local Dep = Dep:AddDependencyBox()
        Dep:AddDropdown("Replicate_TracerOrigin", {
            Values = { "Replicated Character", "Bottom", "Center", "Top", "Mouse" },
            Default = "Bottom",
            Text = "Tracer Origin",
        })
        Dep:AddSlider("Replicate_TracerThickness", {
            Compact = true,
            Text = "Tracer Thickness",
            Default = 1,
            Min = 1,
            Max = 5,
            Rounding = 0,
        })
        Dep:SetupDependencies({ { Toggles.Replicate_Tracer, true } })
    end
    Dep:SetupDependencies({ { Toggles.Replicate_Enabled, true } })
end
do
    local TracerGroup = Tabs.Visuals:AddGroupbox({ Side = "Left", Name = "Gun Tracers", IconName = "zap", Collapsed = true })
    TracerGroup:AddToggle("Tracer_Enabled", {
        Text = "Custom Gun Tracers",
        Default = false,
    })
    TracerGroup:AddToggle("Tracer_Self", {
        Text = "Self",
        Default = true,
    })
    TracerGroup:AddToggle("Tracer_Others", {
        Text = "Others",
        Default = false,
    })
    TracerGroup:AddToggle("Tracer_HideDefault", {
        Text = "Hide Default Tracers",
        Default = true,
    })
    TracerGroup:AddDropdown("Tracer_Style", {
        Values = { "Part", "Beam", "Lightning", "Spiral" },
        Default = "Part",
        Text = "Style",
    })
    TracerGroup:AddDivider("Look")
    TracerGroup:AddLabel("Color"):AddColorPicker("Tracer_Color", {
        Default = Color3.fromRGB(0, 200, 255),
        Title = "Tracer Color",
    })
    TracerGroup:AddToggle("Tracer_Gradient", {
        Text = "Gradient",
        Default = false,
    }):AddColorPicker("Tracer_Color2", {
        Default = Color3.fromRGB(255, 0, 170),
        Title = "Gradient End Color",
    })
    TracerGroup:AddToggle("Tracer_Rainbow", {
        Text = "Rainbow",
        Default = false,
    })
    TracerGroup:AddDropdown("Tracer_Material", {
        Values = {
            "Neon",
            "ForceField",
            "Glass",
            "Ice",
            "SmoothPlastic",
            "Plastic",
            "Metal",
            "DiamondPlate",
            "Foil",
            "Marble",
            "Granite",
            "Wood",
            "Concrete",
            "Brick",
        },
        Default = "Neon",
        Text = "Material",
        Searchable = true,
    })
    TracerGroup:AddSlider("Tracer_Transparency", {
        Compact = true,
        Text = "Transparency",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    TracerGroup:AddSlider("Tracer_Thickness", {
        Compact = true,
        Text = "Thickness",
        Default = 0.15,
        Min = 0.02,
        Max = 3,
        Rounding = 2,
        Suffix = " studs",
    })
    TracerGroup:AddSlider("Tracer_Lifetime", {
        Compact = true,
        Text = "Lifetime",
        Default = 0.6,
        Min = 0.05,
        Max = 5,
        Rounding = 2,
        Suffix = " s",
    })
    TracerGroup:AddSlider("Tracer_Amplitude", {
        Compact = true,
        Text = "Amplitude",
        Default = 0.8,
        Min = 0.05,
        Max = 5,
        Rounding = 2,
        Suffix = " studs",
    })
    TracerGroup:AddToggle("Tracer_Fade", {
        Text = "Fade Out",
        Default = true,
    })
    TracerGroup:AddToggle("Tracer_Shrink", {
        Text = "Shrink",
        Default = false,
    })
    TracerGroup:AddToggle("Tracer_Glow", {
        Text = "Glow",
        Default = false,
    })
    TracerGroup:AddDivider("Effects")
    TracerGroup:AddToggle("Tracer_EffectsMatch", {
        Text = "Match Tracer Color",
        Default = true,
    })
    TracerGroup:AddToggle("Tracer_Impact", {
        Text = "Impact Burst",
        Default = false,
    }):AddColorPicker("Tracer_ImpactColor", {
        Default = Color3.fromRGB(255, 200, 60),
        Title = "Impact Color",
    })
    TracerGroup:AddSlider("Tracer_ImpactCount", {
        Compact = true,
        Text = "Impact Sparks",
        Default = 20,
        Min = 3,
        Max = 100,
        Rounding = 0,
    })
    TracerGroup:AddSlider("Tracer_ImpactTransparency", {
        Compact = true,
        Text = "Impact Transparency",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    TracerGroup:AddToggle("Tracer_Trail", {
        Text = "Trail Sparks",
        Default = false,
    }):AddColorPicker("Tracer_TrailColor", {
        Default = Color3.fromRGB(120, 220, 255),
        Title = "Trail Color",
    })
    TracerGroup:AddSlider("Tracer_TrailDensity", {
        Compact = true,
        Text = "Trail Density",
        Default = 3,
        Min = 1,
        Max = 20,
        Rounding = 0,
        Suffix = " /stud",
    })
    TracerGroup:AddSlider("Tracer_TrailTransparency", {
        Compact = true,
        Text = "Trail Transparency",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    TracerGroup:AddToggle("Tracer_Muzzle", {
        Text = "Muzzle Burst",
        Default = false,
    }):AddColorPicker("Tracer_MuzzleColor", {
        Default = Color3.fromRGB(255, 160, 60),
        Title = "Muzzle Color",
    })
    TracerGroup:AddSlider("Tracer_MuzzleTransparency", {
        Compact = true,
        Text = "Muzzle Transparency",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 2,
    })
    TracerGroup:AddToggle("Tracer_Light", {
        Text = "Impact Light",
        Default = false,
    }):AddColorPicker("Tracer_LightColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Light Color",
    })
    TracerGroup:AddSlider("Tracer_LightBrightness", {
        Compact = true,
        Text = "Light Brightness",
        Default = 3,
        Min = 0.5,
        Max = 10,
        Rounding = 1,
    })
    TracerGroup:AddSlider("Tracer_LightRange", {
        Compact = true,
        Text = "Light Range",
        Default = 12,
        Min = 4,
        Max = 40,
        Rounding = 0,
        Suffix = " studs",
    })
    TracerGroup:AddSlider("Tracer_ParticleSize", {
        Compact = true,
        Text = "Spark Size",
        Default = 0.4,
        Min = 0.05,
        Max = 2,
        Rounding = 2,
    })
end
local MenuGroup = Tabs["UI Settings"]:AddLeftGroupbox("Menu", "layout-dashboard")
MenuGroup:AddToggle("KeybindMenuOpen", {
    Text = "Open Keybind Menu",
    Default = false,
    Callback = function(value)
        Library.KeybindFrame.Visible = value
    end,
})
MenuGroup:AddDropdown("NotificationSide", {
    Values = { "Left", "Right" },
    Default = "Right",
    Text = "Notification Side",
    Callback = function(value)
        Library:SetNotifySide(value)
    end,
})
MenuGroup:AddToggle("Watermark_Enabled", {
    Text = "Watermark",
    Default = true,
})
MenuGroup:AddDropdown("Watermark_Show", {
    Values = { "Logo", "FPS", "Ping", "Players" },
    Default = { "Logo", "FPS", "Ping", "Players" },
    Multi = true,
    Text = "Watermark Shows",
})
MenuGroup:AddDivider()
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
    Default = "RightShift",
    NoUI = true,
    Text = "Menu keybind",
})
MenuGroup:AddButton({
    Text = "Unload",
    Func = function()
        Library:Unload()
    end,
    Risky = true,
})
Library.ToggleKeybind = Options.MenuKeybind
do
    local reporter = genv.DHErrorReport
    local ErrorGroup = Tabs["UI Settings"]:AddLeftGroupbox("Error Reports", "bug")
    ErrorGroup:AddToggle("ErrorReport_Enabled", {
        Text = "Send Error Reports",
        Default = true,
    })
    local statusLabel = ErrorGroup:AddLabel({ Text = "Reports sent this session: 0", DoesWrap = true })
    ErrorGroup:AddButton({
        Text = "Send Test Report",
        Func = function()
            if not reporter or reporter.closed then
                Library:Notify("Error reporting is not running", 3)
                return
            end
            if not Toggles.ErrorReport_Enabled.Value then
                Library:Notify("Error reports are switched off", 3)
                return
            end
            Library:Notify("Sending the test report...", 2)
            reporter.sendTest(function(ok, err)
                if ok then
                    Library:Notify("Test report sent", 3)
                else
                    Library:Notify("Test report failed: " .. tostring(err), 5)
                end
            end)
        end,
    })
    if reporter then
        reporter.toggle = Toggles.ErrorReport_Enabled
        reporter.onChange = function()
            local text = string.format("Reports sent this session: %d", reporter.sent)
            if reporter.failed > 0 then
                text = text .. string.format(" (failed: %d)", reporter.failed)
            end
            statusLabel:SetText(text)
        end
    end
end
do
    local WM = { connections = {} }
    Library.DHWatermark = WM
    local Stats = game:GetService("Stats")
    local gui = Instance.new("ScreenGui")
    gui.Name = "DHWatermark"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 100
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okParent = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not okParent or not gui.Parent then
        gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end
    local frame = Instance.new("Frame")
    frame.Active = true
    frame.AutomaticSize = Enum.AutomaticSize.X
    frame.Size = UDim2.fromOffset(0, 30)
    frame.Position = UDim2.fromOffset(12, 64)
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)
    local stroke = Instance.new("UIStroke", frame)
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local pad = Instance.new("UIPadding", frame)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 10)
    local layout = Instance.new("UIListLayout", frame)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 9)
    local logo = Instance.new("ImageLabel")
    logo.BackgroundTransparency = 1
    logo.Size = UDim2.fromOffset(40, 24)
    logo.ScaleType = Enum.ScaleType.Fit
    logo.LayoutOrder = 1
    logo.Parent = frame
    local items = { Logo = logo }
    local dividers = {}
    local order = { "Logo", "FPS", "Ping", "Players" }
    for i, key in ipairs(order) do
        if i > 1 then
            local line = Instance.new("Frame")
            line.BorderSizePixel = 0
            line.Size = UDim2.fromOffset(1, 14)
            line.LayoutOrder = i * 2 - 1
            line.Parent = frame
            dividers[key] = line
            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.AutomaticSize = Enum.AutomaticSize.X
            label.Size = UDim2.fromOffset(0, 30)
            label.TextSize = 13
            label.RichText = true
            label.LayoutOrder = i * 2
            label.Parent = frame
            items[key] = label
        end
    end
    local frames, since, fps = 0, os.clock(), 0
    table.insert(WM.connections, RunService.RenderStepped:Connect(function()
        frames += 1
    end))
    local function pingMs()
        local ok, value = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(value) == "number" then
            return value
        end
        local ok2, seconds = pcall(function()
            return Players.LocalPlayer:GetNetworkPing()
        end)
        return ok2 and seconds * 2000 or 0
    end
    local dragging
    table.insert(WM.connections, frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = { start = input.Position, origin = frame.Position }
        end
    end))
    table.insert(WM.connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragging.start
            frame.Position = UDim2.fromOffset(dragging.origin.X.Offset + delta.X, dragging.origin.Y.Offset + delta.Y)
        end
    end))
    table.insert(WM.connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = nil
        end
    end))
    local function unit(value, suffix)
        return string.format('%s <font transparency="0.5">%s</font>', value, suffix)
    end
    local nextUpdate = 0
    local function update()
        local now = os.clock()
        if now - since >= 0.5 then
            fps = frames / (now - since)
            frames, since = 0, now
        end
        local selected = Options.Watermark_Show.Value
        local show = Toggles.Watermark_Enabled.Value and next(selected) ~= nil
        frame.Visible = show
        if not show or now < nextUpdate then
            return
        end
        nextUpdate = now + 0.25
        local scheme = Library.Scheme
        frame.BackgroundColor3 = scheme.BackgroundColor
        stroke.Color = scheme.OutlineColor
        if logo.Image == "" then
            local ok, asset = pcall(getcustomasset, "astral_dahood_logo_small.png")
            logo.Image = ok and asset or ""
        end
        logo.Visible = selected.Logo == true
        items.FPS.Text = unit(math.floor(fps + 0.5), "fps")
        items.Ping.Text = unit(math.floor(pingMs() + 0.5), "ms")
        items.Players.Text = unit(#Players:GetPlayers() .. "/" .. Players.MaxPlayers, "players")
        local first = true
        for _, key in ipairs(order) do
            local on = selected[key] == true
            if key ~= "Logo" then
                local label = items[key]
                label.Visible = on
                label.FontFace = scheme.Font
                label.TextColor3 = scheme.FontColor
                dividers[key].Visible = on and not first
                dividers[key].BackgroundColor3 = scheme.OutlineColor
            end
            if on then
                first = false
            end
        end
    end
    table.insert(WM.connections, RunService.Heartbeat:Connect(function()
        local ok, err = pcall(update)
        if not ok and not WM.warned then
            WM.warned = true
            warn("[watermark] " .. tostring(err))
        end
    end))
    function WM.destroy()
        for _, connection in ipairs(WM.connections) do
            connection:Disconnect()
        end
        WM.connections = {}
        pcall(function()
            gui:Destroy()
        end)
    end
end
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
local DH_BG_ASSET = ""
do
    local BG = table.concat({
        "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",
        "KVX3n942fpO6pyrcZ0G7XP3n6p2MO21w1GQKNCF/vUddt7vZncO6uhXOPnOAp60NWw2kmOqQ8UkniNbVXLWP6OpXt/vVYqzFfm+zN6FAE/Im7Q+zN1d923Vx",
        "M1iihfgVB4t6NFxXtFs3yPdg9o1jijGhQJP3L9iVaJudw7+btrrK0rjRaC2gO0J9cyD43O/vqC/FmFCgCUX7uVCjvfef+d54Tlhrkf3azwmhQBPyLeFH38k3",
        "J+IRQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEII",
        "IYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEII",
        "IYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEII",
        "IYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYS8X/4PKevVrwlClg4AAAAASUVORK5CYII=",
    })
    pcall(function()
        writefile("astral_dahood_bg.png", crypt.base64decode(BG))
        DH_BG_ASSET = getcustomasset("astral_dahood_bg.png")
    end)
    ThemeManager:SetDefaultTheme({
        FontColor = "ffffff",
        MainColor = "191919",
        AccentColor = Color3.fromRGB(103, 103, 103),
        BackgroundColor = "0f0f0f",
        OutlineColor = "282828",
        FontFace = "Gotham",
    })
    ThemeManager.BuiltInThemes["Default"][2].BackgroundImage = DH_BG_ASSET
end
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("astral-dahood")
SaveManager:SetFolder("astral-dahood")
SaveManager:BuildConfigSection(Tabs["UI Settings"])
ThemeManager:ApplyToTab(Tabs["UI Settings"])
do
    local _, hasDefault = ThemeManager:GetDefaultTheme()
    if not hasDefault then
        pcall(function()
            ThemeManager:ApplyTheme("Default")
        end)
    end
end
SaveManager:LoadAutoloadConfig()
Library:Notify({
    Title = "astral dahood",
    Description = "Loaded. Press RightShift to toggle the menu.",
    Time = 4,
})
local getHumanoid, getBodyEffects, getBodyValue, getFlag
do
    local humanoids = setmetatable({}, { __mode = "k" })
    local effectsCache = setmetatable({}, { __mode = "k" })
    local valueCache = setmetatable({}, { __mode = "k" })
    function getHumanoid(character)
        if not character then
            return nil
        end
        local humanoid = humanoids[character]
        if humanoid and humanoid.Parent == character then
            return humanoid
        end
        humanoid = character:FindFirstChildOfClass("Humanoid")
        humanoids[character] = humanoid
        return humanoid
    end
    function getBodyEffects(character)
        if not character then
            return nil
        end
        local effects = effectsCache[character]
        if effects and effects.Parent == character then
            return effects
        end
        effects = character:FindFirstChild("BodyEffects")
        effectsCache[character] = effects
        return effects
    end
    function getBodyValue(character, name)
        local effects = getBodyEffects(character)
        if not effects then
            return nil
        end
        local per = valueCache[effects]
        if not per then
            per = {}
            valueCache[effects] = per
        end
        local value = per[name]
        if value and value.Parent == effects then
            return value
        end
        value = effects:FindFirstChild(name)
        if value and not value:IsA("ValueBase") then
            value = nil
        end
        per[name] = value
        return value
    end
    function getFlag(character, name)
        local flag = getBodyValue(character, name)
        if flag and flag:IsA("BoolValue") then
            return flag.Value
        end
        return nil
    end
end
local function isKnocked(character)
    return getFlag(character, "K.O") == true
end
local function isDead(character)
    local dead = getFlag(character, "Dead")
    if dead ~= nil then
        return dead
    end
    local humanoid = getHumanoid(character)
    return humanoid ~= nil and humanoid.Health <= 0
end
local NON_WEAPON_TOOLS = {
    ["Combat"] = true,
    ["[Phone]"] = true,
    ["[Wallet]"] = true,
    ["TipJar"] = true,
    ["Clipboard"] = true,
    ["[Cash]"] = true,
}
local function isWeaponTool(tool)
    if not tool or not tool:IsA("Tool") then
        return false
    end
    if NON_WEAPON_TOOLS[tool.Name] then
        return false
    end
    if not tool:FindFirstChild("Handle") then
        return false
    end
    if tool:FindFirstChild("Phone") or tool:FindFirstChild("wallet") or tool:FindFirstChild("TipJarScript") then
        return false
    end
    return true
end
local function getEquippedWeapon()
    local character = LocalPlayer.Character
    if not character then
        return nil
    end
    for _, child in ipairs(character:GetChildren()) do
        if isWeaponTool(child) then
            return child
        end
    end
    return nil
end
local function hasWeaponEquipped()
    return getEquippedWeapon() ~= nil
end
local nextAutoEquip = 0
local function tryAutoEquip(preferred)
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    if not humanoid or humanoid.Health <= 0 or humanoid.PlatformStand then
        return nil
    end
    if isKnocked(character) or isDead(character) then
        return nil
    end
    if hasWeaponEquipped() then
        return nil
    end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not backpack then
        return nil
    end
    local chosen
    if preferred and preferred.Parent == backpack and isWeaponTool(preferred) then
        chosen = preferred
    else
        local chosenPriority
        for _, tool in ipairs(backpack:GetChildren()) do
            if isWeaponTool(tool) then
                local priority = tool:FindFirstChild("Ammo") and 1 or 2
                if not chosenPriority or priority < chosenPriority then
                    chosen, chosenPriority = tool, priority
                end
            end
        end
    end
    if chosen and pcall(function()
        humanoid:EquipTool(chosen)
    end) then
        return chosen
    end
    return nil
end
do
    local AE = { connections = {}, down = false, clickOk = false, tries = 0, started = nil, last = nil }
    Library.DHAutoEquip = AE
    local function pointerOverMenu()
        if not Library.Toggled then
            return false
        end
        local main = Library.Window and Library.Window.MainFrame
        if not main then
            return true
        end
        local ok, over = pcall(function()
            local location = UserInputService:GetMouseLocation()
            local inset = game:GetService("GuiService"):GetGuiInset()
            local x, y = location.X - inset.X, location.Y - inset.Y
            local position, size = main.AbsolutePosition, main.AbsoluteSize
            return main.Visible and x >= position.X and x <= position.X + size.X and y >= position.Y and y <= position.Y + size.Y
        end)
        return not ok or over == true
    end
    AE.connections[#AE.connections + 1] = UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end
        AE.down = true
        AE.tries = 0
        AE.clickOk = not processed and UserInputService:GetFocusedTextBox() == nil and not pointerOverMenu()
    end)
    AE.connections[#AE.connections + 1] = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end
        AE.down, AE.clickOk = false, false
        local tool = AE.started
        AE.started = nil
        if tool then
            pcall(function()
                tool:Deactivate()
            end)
        end
    end)
    function AE.destroy()
        for _, connection in ipairs(AE.connections) do
            connection:Disconnect()
        end
        AE.connections = {}
        AE.down, AE.clickOk, AE.started = false, false, nil
    end
end
local function getMouseViewportPoint()
    return UserInputService:GetMouseLocation()
end
local function getMouseRay()
    local camera = Workspace.CurrentCamera
    if not camera then
        return nil
    end
    local location = getMouseViewportPoint()
    return camera:ViewportPointToRay(location.X, location.Y)
end
local function distanceToRay(ray, point)
    local offset = point - ray.Origin
    local along = offset:Dot(ray.Direction)
    if along < 0 then
        return offset.Magnitude
    end
    return (offset - ray.Direction * along).Magnitude
end
local function resolveAimPart(character, mode)
    local head = character:FindFirstChild("Head")
    local root = character:FindFirstChild("HumanoidRootPart")
    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    if mode == "Head" then
        return head or root or torso
    elseif mode == "Root" then
        return root or torso or head
    elseif mode == "Random" then
        local pool = {}
        for _, part in ipairs({ head, root, torso }) do
            if part then
                table.insert(pool, part)
            end
        end
        if #pool == 0 then
            return nil
        end
        return pool[math.random(1, #pool)]
    end
    local ray = getMouseRay()
    if not ray then
        return head or root
    end
    local best, bestDistance
    for _, part in ipairs({ head, root, torso }) do
        if part then
            local distance = distanceToRay(ray, part.Position)
            if not bestDistance or distance < bestDistance then
                best, bestDistance = part, distance
            end
        end
    end
    return best
end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
local triggerRayParams = RaycastParams.new()
triggerRayParams.FilterType = Enum.RaycastFilterType.Exclude
triggerRayParams.IgnoreWater = true
local isVisible
do
    local S = {}
    Library.DHSight = S
    S.config = {
        viewPassTransparency = 0.5,
        maxSteps = 14,
    }
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    local gameIgnored, gameIgnoredTried = nil, false
    local function addGameIgnored(list)
        if not gameIgnoredTried then
            gameIgnoredTried = true
            pcall(function()
                local module = ReplicatedStorage_:FindFirstChild("MainModule")
                local data = module and require(module)
                if type(data) == "table" and type(data.Ignored) == "table" then
                    gameIgnored = data.Ignored
                end
            end)
        end
        local added = false
        if gameIgnored then
            for _, instance in ipairs(gameIgnored) do
                if typeof(instance) == "Instance" and instance.Parent then
                    list[#list + 1] = instance
                    added = true
                end
            end
        end
        if not added then
            for _, name in ipairs({ "Ignored", "Bush" }) do
                local folder = Workspace:FindFirstChild(name)
                if folder then
                    list[#list + 1] = folder
                end
            end
        end
    end
    local function addOwn(list)
        local character = LocalPlayer.Character
        if not character then
            return
        end
        list[#list + 1] = character
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        if seat then
            local top = seat
            while top.Parent and top.Parent ~= Workspace and not top.Parent:IsA("Folder") do
                top = top.Parent
            end
            list[#list + 1] = top
        end
    end
    function S.filter(extra)
        local list = {}
        addOwn(list)
        addGameIgnored(list)
        if extra then
            list[#list + 1] = extra
        end
        return list
    end
    local function humanoidModel(part)
        local node = part.Parent
        while node and node ~= Workspace do
            if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then
                return node
            end
            node = node.Parent
        end
        return nil
    end
    function S.clear(origin, target, character, mode)
        local direction = target - origin
        if direction.Magnitude < 1e-3 then
            return true
        end
        local filter = S.filter(character)
        local passTransparency = S.config.viewPassTransparency
        for _ = 1, S.config.maxSteps do
            params.FilterDescendantsInstances = filter
            local hit = Workspace:Raycast(origin, direction, params)
            if not hit then
                return true
            end
            local part = hit.Instance
            local body = humanoidModel(part)
            if body then
                filter[#filter + 1] = body
            elseif mode == "view" and part.Transparency >= passTransparency then
                filter[#filter + 1] = part
            else
                return false, part, hit.Position
            end
        end
        return false
    end
    local offsets = {}
    local function scriptOffset(tool)
        local known = offsets[tool.Name]
        if known ~= nil then
            return known or nil
        end
        local found, attempted = false, false
        if type(decompile) == "function" then
            for _, child in ipairs(tool:GetChildren()) do
                if child:IsA("LocalScript") and string.sub(child.Name, 1, 9) == "GunClient" then
                    attempted = true
                    local ok, source = pcall(decompile, child)
                    if ok and type(source) == "string" then
                        for name, x, y, z in string.gmatch(source, "local (u%d+) = CFrame%.new%(([%-%d%.]+), ([%-%d%.]+), ([%-%d%.]+)%)") do
                            if tonumber(x) and tonumber(y) and tonumber(z) and string.find(source, "Handle.CFrame * " .. name, 1, true) then
                                found = CFrame.new(tonumber(x), tonumber(y), tonumber(z))
                                break
                            end
                        end
                    end
                    if found then
                        break
                    end
                end
            end
        end
        if found or attempted then
            offsets[tool.Name] = found
        end
        return found or nil
    end
    local CORNERS = {}
    for _, x in ipairs({ -1, 1 }) do
        for _, y in ipairs({ -1, 1 }) do
            for _, z in ipairs({ -1, 1 }) do
                CORNERS[#CORNERS + 1] = Vector3.new(x, y, z)
            end
        end
    end
    local function barrelTip(tool, handle)
        local forward = tool.GripForward
        if forward.Magnitude < 0.5 then
            forward = Vector3.new(0, 0, -1)
        end
        forward = forward.Unit
        local best = 0
        for _, part in ipairs(tool:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 0.95 then
                local relative = handle.CFrame:ToObjectSpace(part.CFrame)
                for _, corner in ipairs(CORNERS) do
                    local reach = (relative * (part.Size * 0.5 * corner)):Dot(forward)
                    if reach > best then
                        best = reach
                    end
                end
            end
        end
        return (handle.CFrame * CFrame.new(forward * best)).Position
    end
    local TIP_SOURCES = {
        {
            "skin muzzle",
            function(tool)
                local default = tool:FindFirstChild("Default")
                local mesh = default and default:FindFirstChild("Mesh")
                local muzzle = mesh and mesh:FindFirstChild("Muzzle")
                return muzzle and muzzle:IsA("Attachment") and muzzle.WorldPosition or nil
            end,
        },
        {
            "gun script",
            function(tool, handle)
                local offset = scriptOffset(tool)
                return offset and (handle.CFrame * offset).Position or nil
            end,
        },
        {
            "handle muzzle",
            function(_, handle)
                local attachment = handle:FindFirstChild("Muzzle")
                return attachment and attachment:IsA("Attachment") and attachment.WorldPosition or nil
            end,
        },
        {
            "barrel length",
            function(tool, handle)
                return barrelTip(tool, handle)
            end,
        },
    }
    function S.tip(tool)
        local handle = tool and tool:FindFirstChild("Handle")
        if not (handle and handle:IsA("BasePart")) then
            return nil
        end
        for _, source in ipairs(TIP_SOURCES) do
            local position = source[2](tool, handle)
            if position then
                return position, source[1]
            end
        end
        return nil
    end
    function S.tips(tool)
        local result = {}
        local handle = tool and tool:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            for _, source in ipairs(TIP_SOURCES) do
                local position = source[2](tool, handle)
                if position then
                    result[source[1]] = handle.CFrame:PointToObjectSpace(position)
                end
            end
        end
        return result
    end
    function S.gun()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") and child:FindFirstChild("Ammo") then
                local handle = child:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then
                    return child
                end
            end
        end
        return nil
    end
    function S.shotOrigin()
        local gun = S.gun()
        if gun then
            return (S.tip(gun))
        end
        return nil
    end
    local VIEW_PARTS = { { "Head" }, { "UpperTorso", "Torso" }, { "LeftFoot", "Left Leg", "HumanoidRootPart" } }
    function S.canSee(character)
        local camera = Workspace.CurrentCamera
        if not camera then
            return true
        end
        local origin = camera.CFrame.Position
        for _, names in ipairs(VIEW_PARTS) do
            local part
            for _, name in ipairs(names) do
                part = character:FindFirstChild(name)
                if part then
                    break
                end
            end
            if part and S.clear(origin, part.Position, character, "view") then
                return true
            end
        end
        return false
    end
    isVisible = function(character, position, mode)
        local camera = Workspace.CurrentCamera
        local cameraOrigin = camera and camera.CFrame.Position
        if mode == "view" then
            return cameraOrigin == nil or S.clear(cameraOrigin, position, character, "view")
        end
        local tip = S.shotOrigin()
        if mode == "shot" then
            local origin = tip or cameraOrigin
            return origin == nil or S.clear(origin, position, character, "shot")
        end
        if cameraOrigin and not S.clear(cameraOrigin, position, character, "shot") then
            return false
        end
        if tip and not S.clear(tip, position, character, "shot") then
            return false
        end
        return true
    end
end
local function fovRadius(camera)
    local fov = Options.CamLock_FOV.Value
    local viewport = camera.ViewportSize
    local radius = 0
    if fov >= 180 then
        radius = viewport.Y
    elseif fov > 0 and camera.FieldOfView > 0 then
        radius = math.tan(math.rad(fov) * 0.5) / math.tan(math.rad(camera.FieldOfView) * 0.5) * (viewport.Y * 0.5)
    end
    if radius ~= radius then
        radius = 0
    end
    return math.clamp(radius, 1, 10000)
end
local function isWithinFov(position, scale)
    local camera = Workspace.CurrentCamera
    if not camera then
        return true
    end
    scale = scale or 1
    local fov = Options.CamLock_FOV.Value
    if fov >= 180 then
        return true
    end
    if Options.CamLock_FOVCenter ~= nil and Options.CamLock_FOVCenter.Value == "Mouse" then
        if fov <= 0 then
            return false
        end
        local point = camera:WorldToViewportPoint(position)
        if point.Z <= 0 then
            return false
        end
        return (Vector2.new(point.X, point.Y) - getMouseViewportPoint()).Magnitude <= fovRadius(camera) * scale
    end
    local toTarget = position - camera.CFrame.Position
    if toTarget.Magnitude < 1e-3 then
        return true
    end
    local angle = math.deg(math.acos(math.clamp(camera.CFrame.LookVector:Dot(toTarget.Unit), -1, 1)))
    return angle <= fov * 0.5 * scale
end
local state = {
    active = false,
    player = nil,
    partName = nil,
    gaveUp = false,
    nextAcquire = 0,
    nextClosest = 0,
}
local excluded = {}
local function isExcluded(player)
    local deadCharacter = excluded[player]
    if not deadCharacter then
        return false
    end
    if deadCharacter ~= player.Character or not isDead(deadCharacter) then
        excluded[player] = nil
        return false
    end
    return true
end
local function isValidTarget(player)
    if player == LocalPlayer or isExcluded(player) then
        return false
    end
    local character = player.Character
    if not character or not character.Parent then
        return false
    end
    if not getBodyEffects(character) then
        return false
    end
    local humanoid = getHumanoid(character)
    if not humanoid then
        return false
    end
    if isDead(character) then
        return false
    end
    local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
    local camera = Workspace.CurrentCamera
    if not root or not camera then
        return false
    end
    if (camera.CFrame.Position - root.Position).Magnitude > Options.CamLock_MaxDistance.Value then
        return false
    end
    return true
end
local function passesChecks(character, position)
    if not isWithinFov(position) then
        return false
    end
    if Toggles.CamLock_KnockedCheck.Value and isKnocked(character) then
        return false
    end
    if Toggles.CamLock_WallCheck.Value and not isVisible(character, position) then
        return false
    end
    return true
end
local function acquireTarget()
    local mode = Options.CamLock_AimPart.Value
    local camera = Workspace.CurrentCamera
    if not camera then
        return nil, nil
    end
    local mouseMode = Options.CamLock_TargetMode.Value == "Mouse"
    local ray = mouseMode and getMouseRay() or nil
    local bestPlayer, bestPartName
    local bestScore
    for _, player in ipairs(Players:GetPlayers()) do
        if isValidTarget(player) then
            local character = player.Character
            local part = resolveAimPart(character, mode)
            if part and passesChecks(character, part.Position) then
                local score
                if mouseMode and ray then
                    score = distanceToRay(ray, part.Position)
                else
                    score = (part.Position - camera.CFrame.Position).Magnitude
                end
                if not bestScore or score < bestScore then
                    bestPlayer, bestPartName, bestScore = player, part.Name, score
                end
            end
        end
    end
    return bestPlayer, bestPartName
end
local lastLabel
local function setTargetLabel(name)
    local text = name and ("Target: " .. name) or "Target: none"
    if text ~= lastLabel then
        lastLabel = text
        TargetLabel:SetText(text)
    end
end
local function predict(position, velocity)
    local px = Options.CamLock_PredX.Value
    local py = Options.CamLock_PredY.Value
    return position + Vector3.new(velocity.X * px, velocity.Y * py, velocity.Z * px)
end
local function isActive()
    if Toggles.CamLock_Enabled.Value ~= true then
        return false
    end
    if Library.DHKeyHeld(Options.CamLock_Key) ~= true then
        return false
    end
    if Toggles.CamLock_WeaponCheck.Value and not hasWeaponEquipped() then
        return false
    end
    return true
end
local function validateCurrentTarget()
    local player = state.player
    if not player then
        return false
    end
    local character = player.Character
    local humanoid = getHumanoid(character)
    local part = character and state.partName and character:FindFirstChild(state.partName)
    if not character or not humanoid or not part or not part.Parent or isExcluded(player) then
        return false
    end
    if isDead(character) then
        excluded[player] = character
        return false
    end
    if Toggles.CamLock_KnockedCheck.Value and isKnocked(character) then
        return false
    end
    if Toggles.CamLock_WallCheck.Value and not isVisible(character, part.Position) then
        return false
    end
    return true
end
local function updateCamLock(dt)
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end
    if not isActive() then
        if state.player then
            setTargetLabel(nil)
        end
        state.active = false
        state.player = nil
        state.partName = nil
        state.gaveUp = false
        return
    end
    if not state.active then
        state.active = true
        state.player = nil
        state.partName = nil
        state.gaveUp = false
        state.nextAcquire = 0
    end
    if state.player and not validateCurrentTarget() then
        state.player = nil
        state.partName = nil
        setTargetLabel(nil)
        if not Toggles.CamLock_AutoRelock.Value then
            state.gaveUp = true
        end
    end
    if not state.player and not state.gaveUp then
        local now = os.clock()
        if now >= state.nextAcquire then
            state.nextAcquire = now + 0.1
            local player, partName = acquireTarget()
            if player then
                state.player = player
                state.partName = partName
                setTargetLabel(player.Name)
            end
        end
    end
    if not state.player then
        return
    end
    local character = state.player.Character
    local part = character and state.partName and character:FindFirstChild(state.partName)
    if not part then
        return
    end
    if Options.CamLock_AimPart.Value == "Closest" then
        local now = os.clock()
        if now >= state.nextClosest then
            state.nextClosest = now + 0.1
            local closest = resolveAimPart(character, "Closest")
            if closest then
                if closest.Name ~= state.partName then
                    state.partName = closest.Name
                    setTargetLabel(state.player.Name)
                end
                part = closest
            end
        end
    end
    local aimPosition = predict(part.Position, part.AssemblyLinearVelocity)
    local cameraCF = camera.CFrame
    if (aimPosition - cameraCF.Position).Magnitude < 1e-3 then
        return
    end
    local desired = CFrame.lookAt(cameraCF.Position, aimPosition)
    local smoothing = Options.CamLock_Smoothness.Value
    if smoothing <= 0 then
        camera.CFrame = desired
    else
        local alpha = math.clamp(1 - math.exp(-dt * (25 / smoothing)), 0, 1)
        camera.CFrame = cameraCF:Lerp(desired, alpha)
    end
end
local silentState = {
    enabled = false,
    currentTarget = nil,
    gaveUp = false,
    nextAcquire = 0,
    rollOk = true,
    nextRoll = 0,
    wasPressed = false,
    partName = nil,
    badSince = nil,
    grace = 0.15,
}
local function isSilentAlways()
    return Options.SilentAim_Key.Mode == "Always"
end
local function silentAimAllowed()
    if Toggles.SilentAim_Enabled.Value ~= true then
        return false
    end
    if Library.DHKeyHeld(Options.SilentAim_Key) ~= true then
        return false
    end
    if Toggles.CamLock_WeaponCheck.Value and not hasWeaponEquipped() then
        return false
    end
    return true
end
local function getSilentAimPart(character)
    local aimPart = Options.SilentAim_DotPart.Value
    if aimPart == "Head" then
        return character:FindFirstChild("Head")
    else
        return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso")
    end
end
local function acquireSilentTarget(current)
    local camera = Workspace.CurrentCamera
    if not camera then
        return nil
    end
    local mouseMode = Options.SilentAim_TargetMode.Value == "Mouse"
    local ray = mouseMode and getMouseRay() or nil
    local origin
    if mouseMode and ray then
        origin = ray.Origin
    else
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        origin = root and root.Position or camera.CFrame.Position
    end
    local bestPart, bestScore
    for _, player in ipairs(Players:GetPlayers()) do
        if isValidTarget(player) then
            local character = player.Character
            local part = character and getSilentAimPart(character)
            if part then
                local sticky = current ~= nil and part == current
                local ok = isWithinFov(part.Position, sticky and 1.25 or 1)
                if ok and Toggles.SilentAim_KnockedCheck.Value and isKnocked(character) then
                    ok = false
                end
                if ok and Toggles.SilentAim_WallCheck.Value and not isVisible(character, part.Position, "shot") then
                    ok = false
                end
                if ok then
                    local score
                    if mouseMode and ray then
                        score = distanceToRay(ray, part.Position)
                    else
                        score = (part.Position - origin).Magnitude
                    end
                    if sticky then
                        score = score * 0.75
                    end
                    if not bestScore or score < bestScore then
                        bestPart, bestScore = part, score
                    end
                end
            end
        end
    end
    return bestPart
end
local function validateSilentTarget()
    local target = silentState.currentTarget
    if not target then
        return false, true
    end
    local character = target.Parent
    if not character or not target:IsDescendantOf(Workspace) then
        return false, true
    end
    local humanoid = getHumanoid(character)
    if not humanoid then
        return false, true
    end
    if isDead(character) then
        local player = Players:GetPlayerFromCharacter(character)
        if player then
            excluded[player] = character
        end
        return false, true
    end
    if Toggles.SilentAim_KnockedCheck.Value and isKnocked(character) then
        return false, true
    end
    if silentState.partName ~= nil and silentState.partName ~= Options.SilentAim_DotPart.Value then
        return false, true
    end
    if Toggles.SilentAim_WallCheck.Value and not isVisible(character, target.Position, "shot") then
        return false, false
    end
    return true
end
local ensureSilentHooks
local function updateSilentAim()
    if not silentAimAllowed() then
        silentState.enabled = false
        silentState.currentTarget = nil
        silentState.badSince = nil
        silentState.gaveUp = false
        return
    end
    if not silentState.enabled then
        ensureSilentHooks()
        silentState.enabled = true
        silentState.currentTarget = nil
        silentState.gaveUp = false
        silentState.nextAcquire = 0
    end
    do
        local chance = Options.SilentAim_Chance and Options.SilentAim_Chance.Value or 100
        if chance >= 100 then
            silentState.rollOk = true
        else
            local rollNow = os.clock()
            local pressed = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            if (pressed and not silentState.wasPressed) or rollNow >= silentState.nextRoll then
                local rollCharacter = LocalPlayer.Character
                local rollTool = rollCharacter and rollCharacter:FindFirstChildOfClass("Tool")
                local rollCooldown = rollTool and rollTool:FindFirstChild("ShootingCooldown")
                local interval = math.clamp(rollCooldown and tonumber(rollCooldown.Value) or 0.12, 0.06, 0.6)
                silentState.rollOk = math.random() * 100 < chance
                silentState.nextRoll = rollNow + interval
            end
            silentState.wasPressed = pressed
        end
    end
    local now = os.clock()
    if silentState.currentTarget then
        local ok, hard = validateSilentTarget()
        if ok then
            silentState.badSince = nil
        elseif hard or (silentState.badSince ~= nil and now - silentState.badSince > silentState.grace) then
            silentState.currentTarget = nil
            silentState.badSince = nil
            silentState.nextAcquire = 0
            if not Toggles.SilentAim_AutoRelock.Value and not isSilentAlways() then
                silentState.gaveUp = true
            end
        elseif silentState.badSince == nil then
            silentState.badSince = now
        end
    end
    if not silentState.gaveUp then
        local permanentRecheck = isSilentAlways()
        if (permanentRecheck or not silentState.currentTarget) and now >= silentState.nextAcquire then
            silentState.nextAcquire = now + 0.1
            local target = acquireSilentTarget(silentState.currentTarget)
            if target then
                if target ~= silentState.currentTarget then
                    silentState.currentTarget = target
                    silentState.badSince = nil
                    silentState.partName = Options.SilentAim_DotPart.Value
                end
            elseif permanentRecheck and silentState.badSince == nil then
                silentState.currentTarget = nil
            end
        end
    end
end
local function getDirection(origin, position)
    return (position - origin).Unit * 1000
end
local removeSilentHooks
local function installSilentHooks()
    local hookmetamethodFn = genv.hookmetamethod or hookmetamethod
    local getnamecallmethodFn = genv.getnamecallmethod or getnamecallmethod
    local checkcallerFn = genv.checkcaller or checkcaller
    if not hookmetamethodFn or not getnamecallmethodFn or not checkcallerFn then
        warn("[astral dahood] executor is missing hookmetamethod/getnamecallmethod/checkcaller - silent aim disabled")
        return
    end
    local HOOK_VERSION = 17
    local shared = genv.DHSilentAimShared
    if shared and shared.hooksInstalled and shared.hookVersion == HOOK_VERSION then
        shared.silentState = silentState
        shared.options = Options
        shared.workspace = Workspace
        shared.mouse = LocalPlayer:GetMouse()
        return
    end
    shared = shared or {}
    shared.hooksInstalled = true
    shared.hookVersion = HOOK_VERSION
    shared.silentState = silentState
    shared.options = Options
    shared.workspace = Workspace
    shared.mouse = LocalPlayer:GetMouse()
    local okNamecall = pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethodFn(game, "__namecall", function(...)
            local fight = shared.fightTarget
            if fight and fight.Parent and not checkcallerFn() then
                local method = getnamecallmethodFn()
                if method == "Raycast" then
                    local args = { ... }
                    if args[1] == shared.workspace then
                        args[3] = getDirection(args[2], fight.Position)
                        return oldNamecall(unpack(args))
                    end
                end
            end
            local s = shared.silentState
            local opts = shared.options
            if s and s.enabled and s.currentTarget and s.rollOk ~= false and not checkcallerFn() then
                local method = getnamecallmethodFn()
                if method == "Raycast" and opts.SilentAim_Method.Value == "Raycast" then
                    local args = { ... }
                    if args[1] == shared.workspace then
                        local target = s.currentTarget
                        args[3] = getDirection(args[2], target.Position)
                        return oldNamecall(unpack(args))
                    end
                end
            end
            return oldNamecall(...)
        end)
    end)
    if not okNamecall then
        warn("[astral dahood] __namecall hook FAILED to install (Raycast method will not work)")
    end
    local okIndex = pcall(function()
        local oldIndex
        oldIndex = hookmetamethodFn(game, "__index", function(self, index)
            if self == shared.mouse and type(index) == "string" then
                local fight = shared.fightTarget
                if fight and fight.Parent and not checkcallerFn() then
                    local idx = string.lower(index)
                    if idx == "target" then
                        return fight
                    elseif idx == "hit" then
                        return fight.CFrame
                    elseif idx == "x" or idx == "y" then
                        local camera = shared.workspace.CurrentCamera
                        if camera then
                            local point = camera:WorldToScreenPoint(fight.Position)
                            if point.Z > 0 then
                                return idx == "x" and point.X or point.Y
                            end
                        end
                    elseif idx == "unitray" then
                        local camera = shared.workspace.CurrentCamera
                        if camera then
                            local dir = fight.Position - camera.CFrame.Position
                            if dir.Magnitude > 1e-3 then
                                return Ray.new(camera.CFrame.Position, dir.Unit)
                            end
                        end
                    end
                end
                local s = shared.silentState
                if s and s.enabled and s.currentTarget and s.rollOk ~= false then
                    local opts = shared.options
                    if opts.SilentAim_Method.Value == "Mouse.Hit/Target" and not checkcallerFn() then
                        local idx = string.lower(index)
                        if idx == "target" then
                            return s.currentTarget
                        elseif idx == "hit" then
                            return s.currentTarget.CFrame
                        elseif idx == "x" or idx == "y" then
                            local camera = shared.workspace.CurrentCamera
                            if camera then
                                local point = camera:WorldToScreenPoint(s.currentTarget.Position)
                                if point.Z > 0 then
                                    return idx == "x" and point.X or point.Y
                                end
                            end
                        elseif idx == "unitray" then
                            local camera = shared.workspace.CurrentCamera
                            if camera then
                                local origin = camera.CFrame.Position
                                local dir = s.currentTarget.Position - origin
                                if dir.Magnitude > 1e-3 then
                                    return Ray.new(origin, dir.Unit)
                                end
                            end
                        end
                    end
                end
            end
            return oldIndex(self, index)
        end)
    end)
    if not okIndex then
        warn("[astral dahood] __index hook FAILED to install (Mouse.Hit/Target method will not work)")
    end
    shared.hooksInstalled = okNamecall or okIndex
    genv.DHSilentAimShared = shared
end
removeSilentHooks = function()
    local shared = genv.DHSilentAimShared
    if not shared or not shared.hooksInstalled then
        return
    end
    local restore = genv.restorefunction or restorefunction
    local mt = getrawmetatable and getrawmetatable(game)
    if not restore or not mt then
        return
    end
    local isHooked = genv.isfunctionhooked or isfunctionhooked
    local function unhook(fn)
        if isHooked and not isHooked(fn) then
            return true
        end
        return (pcall(restore, fn))
    end
    local okA = unhook(rawget(mt, "__index"))
    local okB = unhook(rawget(mt, "__namecall"))
    if okA and okB then
        shared.hooksInstalled = false
        shared.hookVersion = nil
    end
end
ensureSilentHooks = function()
    local shared = genv.DHSilentAimShared
    if not (shared and shared.hooksInstalled) then
        installSilentHooks()
    end
end
do
    removeSilentHooks()
    local shared = genv.DHSilentAimShared or {}
    genv.DHSilentAimShared = shared
    shared.silentState = silentState
    shared.options = Options
    shared.workspace = Workspace
    shared.mouse = LocalPlayer:GetMouse()
    local store = { fightTarget = rawget(shared, "fightTarget") }
    rawset(shared, "fightTarget", nil)
    setmetatable(shared, {
        __index = store,
        __newindex = function(t, key, value)
            if key == "fightTarget" then
                if value ~= nil then
                    ensureSilentHooks()
                end
                store.fightTarget = value
            else
                rawset(t, key, value)
            end
        end,
    })
    genv.DHEnsureSilentHooks = ensureSilentHooks
end
local silentVisuals = { tracer = nil, dot = nil, highlight = nil, errors = 0, nextRebuild = 0 }
genv.DHSilentVisuals = silentVisuals
do
    local SV = silentVisuals
    local function build()
        SV.tracer = Drawing.new("Line")
        SV.tracer.Thickness = 1
        SV.tracer.Visible = false
        SV.dot = Drawing.new("Circle")
        SV.dot.Thickness = 2
        SV.dot.Filled = false
        SV.dot.NumSides = 24
        SV.dot.Visible = false
    end
    local function removeDrawings()
        pcall(function()
            if SV.tracer then
                SV.tracer:Remove()
            end
        end)
        pcall(function()
            if SV.dot then
                SV.dot:Remove()
            end
        end)
        SV.tracer, SV.dot = nil, nil
    end
    local function hideHighlight()
        local h = SV.highlight
        if h and (h.Enabled or h.Adornee ~= nil) then
            h.Enabled = false
            h.Adornee = nil
        end
    end
    local function hideAll()
        if SV.tracer then
            SV.tracer.Visible = false
        end
        if SV.dot then
            SV.dot.Visible = false
        end
        hideHighlight()
    end
    build()
    local function step()
        local target = silentState.enabled and silentState.currentTarget or nil
        local character = target and target.Parent
        if target and not (character and target:IsDescendantOf(Workspace)) then
            target = nil
        end
        local camera = Workspace.CurrentCamera
        if not target or not camera then
            hideAll()
            return
        end
        local tracer, dot = SV.tracer, SV.dot
        if Toggles.SilentAim_Tracer.Value then
            local screen, onScreen = camera:WorldToViewportPoint(target.Position)
            if onScreen and screen.Z > 0 then
                local viewport = camera.ViewportSize
                tracer.From = Vector2.new(viewport.X * 0.5, viewport.Y)
                tracer.To = Vector2.new(screen.X, screen.Y)
                tracer.Color = Options.SilentAim_TracerColor.Value
                tracer.Transparency = 0.35
                tracer.Visible = true
            else
                tracer.Visible = false
            end
        else
            tracer.Visible = false
        end
        if Toggles.SilentAim_Dot.Value then
            local screen, onScreen = camera:WorldToViewportPoint(target.Position)
            if onScreen and screen.Z > 0 then
                dot.Position = Vector2.new(screen.X, screen.Y)
                dot.Radius = 6
                dot.Thickness = 2
                dot.Color = Options.SilentAim_DotColor.Value
                dot.Transparency = 0.1
                dot.Visible = true
            else
                dot.Visible = false
            end
        else
            dot.Visible = false
        end
        if Toggles.SilentAim_Highlight.Value then
            local h = SV.highlight
            if not h then
                h = Instance.new("Highlight")
                h.Name = "DHSilentHighlight"
                h.OutlineTransparency = 0
                h.Enabled = false
                SV.highlight = h
            end
            if h.Parent ~= camera then
                h.Parent = camera
            end
            if h.Adornee ~= character then
                h.Adornee = character
            end
            h.FillColor = Options.SilentAim_HighlightFill.Value
            h.OutlineColor = Options.SilentAim_HighlightOutline.Value
            h.FillTransparency = Options.SilentAim_HighlightFillT.Value
            h.DepthMode = Toggles.SilentAim_HighlightWalls.Value and Enum.HighlightDepthMode.AlwaysOnTop
                or Enum.HighlightDepthMode.Occluded
            h.Enabled = true
        else
            hideHighlight()
        end
    end
    local function guarded()
        local tracer, dot = SV.tracer, SV.dot
        if not tracer or not dot or tracer.Visible == nil or dot.Visible == nil then
            error("the Drawing objects were removed")
        end
        step()
    end
    function SV.update()
        local ok, err = pcall(guarded)
        if ok then
            return
        end
        SV.errors += 1
        if SV.errors <= 3 then
            warn("[silent aim visuals] " .. tostring(err) .. " (rebuilt)")
        end
        local now = os.clock()
        if now >= SV.nextRebuild then
            SV.nextRebuild = now + 0.25
            removeDrawings()
            pcall(build)
        end
    end
    function SV.destroy()
        removeDrawings()
        pcall(function()
            if SV.highlight then
                SV.highlight:Destroy()
            end
        end)
        SV.highlight = nil
        if genv.DHSilentVisuals == SV then
            genv.DHSilentVisuals = nil
        end
    end
end
local function updateSilentVisuals()
    silentVisuals.update()
end
local function updateAutoEquip()
    local AE = Library.DHAutoEquip
    if not AE then
        return
    end
    local held = getEquippedWeapon()
    if held then
        AE.last = held
    end
    if Toggles.CamLock_AutoEquip.Value ~= true then
        return
    end
    if not (AE.down and AE.clickOk) or AE.tries >= 3 then
        return
    end
    local now = os.clock()
    if now < nextAutoEquip then
        return
    end
    nextAutoEquip = now + 0.25
    local character = LocalPlayer.Character
    if not character or character:FindFirstChildOfClass("Tool") then
        return
    end
    AE.tries += 1
    local tool = tryAutoEquip(AE.last)
    if not tool then
        return
    end
    task.spawn(function()
        local began = os.clock()
        while tool.Parent ~= character and os.clock() - began < 0.6 do
            task.wait()
        end
        task.wait(0.08)
        if AE.down and AE.clickOk and tool.Parent == character and AE.started == nil then
            AE.started = tool
            pcall(function()
                tool:Activate()
            end)
        end
    end)
end
local triggerTimers = { fire = 0, scan = 0, range = nil }
local playersFolder = Workspace:FindFirstChild("Players")
local function localPlayerCanShoot()
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    if not humanoid or humanoid.Health <= 0 or humanoid.PlatformStand then
        return false
    end
    if isKnocked(character) or isDead(character) then
        return false
    end
    return true
end
local triggerLineClear
do
    triggerLineClear = function(character, position)
        local sight = Library.DHSight
        local tip = sight.shotOrigin()
        if tip and not sight.clear(tip, position, character, "shot") then
            return false
        end
        local camera = Workspace.CurrentCamera
        if camera and not sight.clear(camera.CFrame.Position, position, character, "shot") then
            return false
        end
        return true
    end
end
local function isTriggerCandidate(character, position)
    if not character or not character.Parent then
        return false
    end
    if character == LocalPlayer.Character then
        return false
    end
    if not getHumanoid(character) then
        return false
    end
    if isDead(character) then
        return false
    end
    if Toggles.Triggerbot_KnockedCheck.Value and isKnocked(character) then
        return false
    end
    local range = triggerTimers.range
    if range then
        local sight = Library.DHSight
        local origin = sight and sight.shotOrigin and sight.shotOrigin()
        if not origin then
            local camera = Workspace.CurrentCamera
            origin = camera and camera.CFrame.Position
        end
        if origin and (position - origin).Magnitude > range then
            return false
        end
    end
    if Toggles.Triggerbot_WallCheck.Value and not triggerLineClear(character, position) then
        return false
    end
    return true
end
local function triggerMouseCheck()
    local ray = getMouseRay()
    if not ray then
        return false
    end
    local filter = {}
    if LocalPlayer.Character then
        table.insert(filter, LocalPlayer.Character)
    end
    triggerRayParams.FilterDescendantsInstances = filter
    local result = Workspace:Raycast(ray.Origin, ray.Direction * 2000, triggerRayParams)
    if not result then
        return false
    end
    if result.Instance.Transparency >= 0.95 then
        return false
    end
    if not playersFolder then
        playersFolder = Workspace:FindFirstChild("Players")
    end
    if not playersFolder then
        return false
    end
    local inst = result.Instance
    while inst and inst ~= Workspace do
        if inst.Parent == playersFolder then
            return isTriggerCandidate(inst, result.Position)
        end
        inst = inst.Parent
    end
    return false
end
local function triggerFovCheck()
    if Options.CamLock_FOV.Value <= 0 then
        return false
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character and character.Parent and getBodyEffects(character) then
                local part = getSilentAimPart(character)
                if part and isWithinFov(part.Position) and isTriggerCandidate(character, part.Position) then
                    return true
                end
            end
        end
    end
    return false
end
function silentState.releaseTrigger()
    local tool = silentState.triggerHeld
    silentState.triggerHeld = nil
    if tool then
        pcall(function()
            tool:Deactivate()
        end)
    end
end
local function updateTriggerbot(now)
    if Toggles.Triggerbot_Enabled.Value ~= true then
        triggerTimers.fire = 0
        silentState.releaseTrigger()
        return
    end
    if Toggles.CamLock_WeaponCheck.Value and not hasWeaponEquipped() then
        silentState.releaseTrigger()
        return
    end
    if now < triggerTimers.fire then
        return
    end
    if not localPlayerCanShoot() then
        silentState.releaseTrigger()
        return
    end
    local tool = getEquippedWeapon()
    if not tool then
        silentState.releaseTrigger()
        return
    end
    if silentState.triggerHeld and silentState.triggerHeld ~= tool then
        silentState.releaseTrigger()
    end
    triggerTimers.range = nil
    if Toggles.Triggerbot_DistanceCheck.Value then
        local rangeValue = tool:FindFirstChild("Range")
        local value = rangeValue and rangeValue:IsA("ValueBase") and tonumber(rangeValue.Value) or nil
        if value and value > 0 then
            triggerTimers.range = value
        end
    end
    if now < triggerTimers.scan then
        return
    end
    triggerTimers.scan = now + 0.03
    local shouldFire
    if Options.Triggerbot_TargetMode.Value == "on mouse" then
        shouldFire = triggerMouseCheck()
    else
        shouldFire = triggerFovCheck()
    end
    if shouldFire then
        pcall(function()
            tool:Activate()
        end)
        silentState.triggerHeld = tool
        triggerTimers.fire = now + 0.12
    else
        silentState.releaseTrigger()
    end
end
local fovLines = {}
local fovFill = {}
local fovRotation = 0
local function hideFov()
    if fovLines.sig == nil and fovLines.hidden then
        return
    end
    for _, line in ipairs(fovLines) do
        line.Visible = false
    end
    for _, triangle in ipairs(fovFill) do
        triangle.Visible = false
    end
    fovLines.sig = nil
    fovLines.hidden = true
end
local function sliderOpacity(value)
    return math.clamp(1 - value / 100, 0, 1)
end
local function updateFovCircle(dt)
    if not (Toggles.CamLock_FOVCircle.Value and (Toggles.CamLock_Enabled.Value or Toggles.SilentAim_Enabled.Value)) then
        hideFov()
        return
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        hideFov()
        return
    end
    local sides = math.clamp(math.floor(Options.CamLock_FOVSides.Value), 3, 64)
    local viewport = camera.ViewportSize
    local radius = fovRadius(camera)
    if Toggles.CamLock_FOVRotate.Value then
        local rotateSpeed = Options.CamLock_FOVRotateSpeed.Value
        if rotateSpeed ~= 0 then
            fovRotation = (fovRotation + rotateSpeed * dt) % 360
        end
    end
    local rotation = math.rad(fovRotation)
    local color = Options.CamLock_FOVColor.Value
    local outlineAlpha = sliderOpacity(Options.CamLock_FOVTransparency.Value)
    local centerX = viewport.X * 0.5
    local centerY = viewport.Y * 0.5
    if Options.CamLock_FOVCenter.Value == "Mouse" then
        local mouse = getMouseViewportPoint()
        centerX, centerY = mouse.X, mouse.Y
    end
    local center = Vector2.new(centerX, centerY)
    local fillOn = Toggles.CamLock_FOVFill.Value
    local fillColorNow = Options.CamLock_FOVFillColor.Value
    local fillAlphaNow = sliderOpacity(Options.CamLock_FOVFillTransparency.Value)
    local sig = fovLines.sig
    if sig and sig.sides == sides and sig.radius == radius and sig.rotation == rotation
        and sig.color == color and sig.alpha == outlineAlpha and sig.cx == centerX and sig.cy == centerY
        and sig.fill == fillOn and sig.fillColor == fillColorNow and sig.fillAlpha == fillAlphaNow
    then
        return
    end
    fovLines.sig = {
        sides = sides, radius = radius, rotation = rotation, color = color, alpha = outlineAlpha,
        cx = centerX, cy = centerY, fill = fillOn, fillColor = fillColorNow, fillAlpha = fillAlphaNow,
    }
    fovLines.hidden = false
    while #fovLines < sides do
        local line = Drawing.new("Line")
        line.Thickness = 1
        line.Visible = false
        fovLines[#fovLines + 1] = line
    end
    for i = sides + 1, #fovLines do
        fovLines[i].Visible = false
    end
    local points = {}
    for i = 1, sides do
        local angle = rotation + ((i - 1) / sides) * math.pi * 2
        points[i] = Vector2.new(centerX + math.cos(angle) * radius, centerY + math.sin(angle) * radius)
    end
    for i = 1, sides do
        local line = fovLines[i]
        line.From = points[i]
        line.To = points[(i % sides) + 1]
        line.Color = color
        line.Transparency = outlineAlpha
        line.Visible = true
    end
    if Toggles.CamLock_FOVFill.Value then
        while #fovFill < sides do
            local triangle = Drawing.new("Triangle")
            pcall(function()
                triangle.Filled = true
            end)
            triangle.Visible = false
            fovFill[#fovFill + 1] = triangle
        end
        for i = sides + 1, #fovFill do
            fovFill[i].Visible = false
        end
        local fillColor = Options.CamLock_FOVFillColor.Value
        local fillAlpha = sliderOpacity(Options.CamLock_FOVFillTransparency.Value)
        for i = 1, sides do
            local triangle = fovFill[i]
            triangle.PointA = center
            triangle.PointB = points[i]
            triangle.PointC = points[(i % sides) + 1]
            triangle.Color = fillColor
            triangle.Transparency = fillAlpha
            triangle.Visible = true
        end
    else
        for _, triangle in ipairs(fovFill) do
            triangle.Visible = false
        end
    end
end
local Spin = {
    replicate = { clone = nil, humanoid = nil },
    tracers = {},
    active = false,
    humanoid = nil,
    originalAutoRotate = nil,
    track = nil,
}
local flyState = {
    active = false,
    velocity = Vector3.zero,
    startedAt = 0,
    humanoid = nil,
}
local movement = {
    humanoid = nil,
    originalWalkSpeed = nil,
    originalAutoRotate = nil,
    velocity = Vector3.zero,
    toggled = false,
    keyWasDown = false,
    animId = nil,
    anim = nil,
    track = nil,
}
local function stopWalkAnim()
    if movement.track then
        pcall(function()
            movement.track:Stop(0.15)
        end)
        movement.track = nil
    end
    if movement.anim then
        pcall(function()
            movement.anim:Destroy()
        end)
        movement.anim = nil
    end
    movement.animId = nil
end
local function releaseMovement()
    if movement.humanoid and movement.humanoid.Parent then
        if movement.originalWalkSpeed ~= nil then
            pcall(function()
                movement.humanoid.WalkSpeed = movement.originalWalkSpeed
            end)
        end
        if movement.originalAutoRotate ~= nil then
            pcall(function()
                movement.humanoid.AutoRotate = movement.originalAutoRotate
            end)
        end
    end
    movement.originalWalkSpeed = nil
    movement.originalAutoRotate = nil
    movement.velocity = Vector3.zero
    stopWalkAnim()
end
local function isBindDown()
    local key = Options.CFrameSpeed_Key.Value
    if not key or key == "None" then
        return false
    end
    if key == "MB1" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    end
    if key == "MB2" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    end
    if key == "MB3" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
    end
    local ok, code = pcall(function()
        return Enum.KeyCode[key]
    end)
    if ok and code and code ~= Enum.KeyCode.Unknown then
        return UserInputService:IsKeyDown(code)
    end
    return false
end
local function readWasd()
    if UserInputService:GetFocusedTextBox() then
        return Vector3.zero
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        return Vector3.zero
    end
    local look = camera.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    if flatLook.Magnitude > 1e-3 then
        flatLook = flatLook.Unit
    end
    local right = camera.CFrame.RightVector
    local flatRight = Vector3.new(right.X, 0, right.Z)
    if flatRight.Magnitude > 1e-3 then
        flatRight = flatRight.Unit
    end
    local direction = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        direction += flatLook
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        direction -= flatLook
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        direction += flatRight
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        direction -= flatRight
    end
    return direction
end
local function getMoveDirection(humanoid)
    local move = humanoid.MoveDirection
    local flat = Vector3.new(move.X, 0, move.Z)
    if flat.Magnitude > 0.05 then
        return flat.Unit
    end
    local wasd = readWasd()
    if wasd.Magnitude > 0 then
        return wasd.Unit
    end
    return Vector3.zero
end
local function getWalkAnimId(character)
    local animate = character:FindFirstChild("Animate")
    if not animate then
        return nil
    end
    for _, folderName in ipairs({ "run", "walk" }) do
        local folder = animate:FindFirstChild(folderName)
        local anim = folder and folder:FindFirstChildOfClass("Animation")
        if anim and anim.AnimationId ~= "" then
            return anim.AnimationId
        end
    end
    return nil
end
local function startWalkAnim(character, humanoid)
    local animId = getWalkAnimId(character)
    if not animId then
        return
    end
    if movement.animId == animId and movement.track then
        return
    end
    stopWalkAnim()
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    local anim = Instance.new("Animation")
    anim.AnimationId = animId
    local ok, track = pcall(function()
        return animator:LoadAnimation(anim)
    end)
    if not ok or not track then
        anim:Destroy()
        return
    end
    track.Looped = true
    track.Priority = Enum.AnimationPriority.Movement
    track:Play(0.15)
    movement.animId = animId
    movement.anim = anim
    movement.track = track
end
local antiClipParams = RaycastParams.new()
antiClipParams.FilterType = Enum.RaycastFilterType.Exclude
antiClipParams.IgnoreWater = true
local function castSolid(origin, direction)
    local params = antiClipParams
    for _ = 1, 4 do
        local result = Workspace:Raycast(origin, direction, params)
        if not result then
            return nil
        end
        if result.Instance.CanCollide then
            return result
        end
        local list = table.clone(params.FilterDescendantsInstances)
        table.insert(list, result.Instance)
        params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        params.FilterDescendantsInstances = list
    end
    return nil
end
local function antiClipStep(character, humanoid, root, newPosition)
    local filter = { character }
    local playersFolder = Workspace:FindFirstChild("Players")
    if playersFolder then
        table.insert(filter, playersFolder)
    end
    antiClipParams.FilterDescendantsInstances = filter
    local from = root.Position
    local step = Vector3.new(newPosition.X - from.X, 0, newPosition.Z - from.Z)
    local stepLength = step.Magnitude
    local feet = humanoid.HipHeight + root.Size.Y / 2
    local radius = 1.5
    if stepLength > 1e-4 then
        local dir = step.Unit
        local heights = { -feet + 1.2, 0, 1.5 }
        for pass = 1, 2 do
            local allowed = stepLength
            local normal
            for _, h in ipairs(heights) do
                local origin = from + Vector3.new(0, h, 0)
                local hit = castSolid(origin, dir * (stepLength + radius))
                if hit then
                    local room = math.max(hit.Distance - radius, 0)
                    if room < allowed then
                        allowed = room
                        normal = hit.Normal
                    end
                end
            end
            if allowed >= stepLength or not normal then
                break
            end
            local blocked = dir * allowed
            local rest = dir * (stepLength - allowed)
            local flatNormal = Vector3.new(normal.X, 0, normal.Z)
            if pass == 2 or flatNormal.Magnitude < 1e-3 then
                step = blocked
                break
            end
            flatNormal = flatNormal.Unit
            local slide = rest - flatNormal * rest:Dot(flatNormal)
            step = blocked + slide
            stepLength = step.Magnitude
            if stepLength < 1e-4 then
                break
            end
            dir = step.Unit
        end
        newPosition = Vector3.new(from.X + step.X, newPosition.Y, from.Z + step.Z)
    end
    local down = castSolid(newPosition + Vector3.new(0, 1, 0), Vector3.new(0, -(feet + 1), 0))
    if down then
        local floorY = down.Position.Y + feet
        if floorY > newPosition.Y and floorY - newPosition.Y <= 2.5 then
            newPosition = Vector3.new(newPosition.X, floorY, newPosition.Z)
        end
    end
    return newPosition
end
local function updateMovement(dt)
    if not Toggles.CFrameSpeed_Enabled.Value and movement.originalWalkSpeed == nil and not movement.track then
        return
    end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid ~= movement.humanoid then
        releaseMovement()
        movement.humanoid = humanoid
        movement.velocity = Vector3.zero
        movement.keyWasDown = false
    end
    local mode = Options.CFrameSpeed_Key.Mode
    local down = isBindDown()
    if UserInputService:GetFocusedTextBox() then
        down = false
    end
    if down and not movement.keyWasDown and mode == "Toggle" then
        movement.toggled = not movement.toggled
    end
    movement.keyWasDown = down
    local keyActive
    if mode == "Always" then
        keyActive = true
    elseif mode == "Toggle" then
        keyActive = movement.toggled
    else
        keyActive = down
    end
    local active = Toggles.CFrameSpeed_Enabled.Value == true and keyActive and not flyState.active
    if not active or not humanoid or humanoid.Health <= 0 or humanoid.PlatformStand then
        if movement.originalWalkSpeed ~= nil then
            releaseMovement()
        end
        return
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    if movement.originalWalkSpeed == nil then
        movement.originalWalkSpeed = humanoid.WalkSpeed
        movement.originalAutoRotate = Spin.savedAutoRotate(humanoid, "movement")
    end
    if humanoid.WalkSpeed ~= 0 then
        humanoid.WalkSpeed = 0
    end
    if humanoid.AutoRotate then
        humanoid.AutoRotate = false
    end
    local direction = getMoveDirection(humanoid)
    local speed = Options.CFrameSpeed_Speed.Value
    local target = direction * speed
    movement.velocity = target
    local moving = direction.Magnitude > 0.05
    if moving then
        startWalkAnim(character, humanoid)
        if movement.track then
            local animSpeed = math.clamp(speed / 16, 0.6, 3)
            pcall(function()
                movement.track:AdjustSpeed(animSpeed)
            end)
        end
    elseif movement.track then
        stopWalkAnim()
    end
    local newPosition = root.Position + movement.velocity * dt
    local targetRotation = root.CFrame.Rotation
    local camera = Workspace.CurrentCamera
    if moving and camera and not Spin.active then
        local look = camera.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 1e-3 then
            targetRotation = CFrame.lookAt(Vector3.zero, flatLook.Unit).Rotation
            if Spin.jitterActive and not Spin.jitter.floorMode then
                targetRotation = targetRotation * CFrame.Angles(0, Spin.jitter.offset, 0)
            end
        end
    end
    if Toggles.CFrameSpeed_AntiClip.Value then
        newPosition = antiClipStep(character, humanoid, root, newPosition)
    end
    root.CFrame = targetRotation + newPosition
end
local function updateNatural(dt)
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local wanted = Toggles.Natural_Enabled.Value
        and not flyState.active
        and movement.originalWalkSpeed == nil
        and humanoid ~= nil
        and root ~= nil
        and humanoid.Health > 0
        and not humanoid.PlatformStand
        and not humanoid.Sit
    local move = humanoid and humanoid.MoveDirection or Vector3.zero
    local flat = Vector3.new(move.X, 0, move.Z)
    if not wanted or flat.Magnitude < 0.05 then
        return
    end
    if isKnocked(character) or isDead(character) then
        return
    end
    local extra = math.max(Options.Natural_Speed.Value - humanoid.WalkSpeed, 0)
    if extra <= 0 then
        return
    end
    local newPosition = root.Position + flat.Unit * extra * dt
    if Toggles.Natural_AntiClip.Value then
        newPosition = antiClipStep(character, humanoid, root, newPosition)
    end
    root.CFrame = root.CFrame.Rotation + newPosition
end
local Lighting = game:GetService("Lighting")
local LIGHT_PROPS = {
    { "ClockTime", "Lighting_ClockTime" },
    { "Brightness", "Lighting_Brightness" },
    { "ExposureCompensation", "Lighting_Exposure" },
    { "GeographicLatitude", "Lighting_Latitude" },
    { "GlobalShadows", "Lighting_GlobalShadows" },
    { "Ambient", "Lighting_Ambient" },
    { "OutdoorAmbient", "Lighting_OutdoorAmbient" },
    { "FogColor", "Lighting_FogColor" },
    { "FogStart", "Lighting_FogStart" },
    { "FogEnd", "Lighting_FogEnd" },
}
local lightingOriginal
local function restoreLighting()
    if not lightingOriginal then
        return
    end
    for prop, value in pairs(lightingOriginal) do
        pcall(function()
            Lighting[prop] = value
        end)
    end
    lightingOriginal = nil
end
local function updateLighting()
    if not Toggles.Lighting_Enabled.Value then
        restoreLighting()
        return
    end
    if not lightingOriginal then
        lightingOriginal = {}
        for _, entry in ipairs(LIGHT_PROPS) do
            local prop = entry[1]
            lightingOriginal[prop] = Lighting[prop]
        end
    end
    for _, entry in ipairs(LIGHT_PROPS) do
        local prop, index = entry[1], entry[2]
        local control = Options[index] or Toggles[index]
        local value = control.Value
        if Lighting[prop] ~= value then
            pcall(function()
                Lighting[prop] = value
            end)
        end
    end
end
local colorEffect
local function destroyColorEffect()
    if colorEffect then
        pcall(function()
            colorEffect:Destroy()
        end)
        colorEffect = nil
    end
end
local function updateColorCorrection()
    if not Toggles.ColorCorrection_Enabled.Value then
        if colorEffect then
            colorEffect.Enabled = false
        end
        return
    end
    if not colorEffect or not colorEffect.Parent then
        colorEffect = Instance.new("ColorCorrectionEffect")
        colorEffect.Name = "DHColorCorrection"
        colorEffect.Parent = Lighting
    end
    colorEffect.Enabled = true
    colorEffect.Brightness = Options.ColorCorrection_Brightness.Value
    colorEffect.Contrast = Options.ColorCorrection_Contrast.Value
    colorEffect.Saturation = Options.ColorCorrection_Saturation.Value
    colorEffect.TintColor = Options.ColorCorrection_Tint.Value
end
local TEXTURE_PROPS = {
    MeshPart = "TextureID",
    SpecialMesh = "TextureId",
    Shirt = "ShirtTemplate",
    Pants = "PantsTemplate",
    ShirtGraphic = "Graphic",
}
local VISUAL_KEYS = {}
local function newVisualState()
    return { parts = {}, textures = {}, nextScan = 0, lastStrip = nil }
end
local function restoreVisualState(state)
    for part, original in pairs(state.parts) do
        if part.Parent then
            pcall(function()
                part.Material = original.Material
                part.Transparency = original.Transparency
                part.Color = original.Color
            end)
        end
    end
    for inst, original in pairs(state.textures) do
        pcall(function()
            if original.kind == "Appearance" then
                inst.Parent = original.parent
            elseif original.kind == "Decal" then
                inst.Transparency = original.value
            else
                inst[original.prop] = original.value
            end
        end)
    end
    state.parts = {}
    state.textures = {}
    state.nextScan = 0
    state.lastStrip = nil
end
local function applyDecal(inst, original, cfg, stripTextures)
    local want = original.value
    if stripTextures then
        want = 1
    elseif cfg.transparency then
        want = math.max(cfg.transparency, original.value)
    end
    if inst.Transparency ~= want then
        inst.Transparency = want
    end
end
local function applyPart(inst, original, cfg)
    local wantMaterial = cfg.material or original.Material
    local wantTransparency = cfg.transparency and math.max(cfg.transparency, original.Transparency)
        or original.Transparency
    local wantColor = cfg.color or original.Color
    if inst.Material ~= wantMaterial then
        inst.Material = wantMaterial
    end
    if inst.Transparency ~= wantTransparency then
        inst.Transparency = wantTransparency
    end
    if inst.Color ~= wantColor then
        inst.Color = wantColor
    end
end
local function applyVisuals(state, root, cfg, now)
    local stripTextures = cfg.material ~= nil or cfg.color ~= nil
    if now >= state.nextScan or state.lastStrip ~= stripTextures then
        state.nextScan = now + 0.5
        state.lastStrip = stripTextures
        if not stripTextures then
            for inst, original in pairs(state.textures) do
                if original.kind == "Appearance" then
                    pcall(function()
                        inst.Parent = original.parent
                    end)
                    state.textures[inst] = nil
                end
            end
        end
        for _, inst in ipairs(root:GetDescendants()) do
            if cfg.skipTools and inst:FindFirstAncestorOfClass("Tool") then
                continue
            end
            if inst:IsA("SurfaceAppearance") then
                if stripTextures and not state.textures[inst] then
                    state.textures[inst] = { kind = "Appearance", parent = inst.Parent }
                    inst.Parent = nil
                end
            elseif inst:IsA("Decal") or inst:IsA("Texture") then
                if not state.textures[inst] then
                    state.textures[inst] = { kind = "Decal", value = inst.Transparency }
                end
            else
                local prop
                for class, name in pairs(TEXTURE_PROPS) do
                    if inst:IsA(class) then
                        prop = name
                        break
                    end
                end
                if prop then
                    if stripTextures and not state.textures[inst] then
                        state.textures[inst] = { kind = "Prop", prop = prop, value = inst[prop] }
                        inst[prop] = ""
                    elseif not stripTextures and state.textures[inst] then
                        inst[prop] = state.textures[inst].value
                        state.textures[inst] = nil
                    end
                end
            end
            if inst:IsA("BasePart") and not state.parts[inst] then
                state.parts[inst] = { Material = inst.Material, Transparency = inst.Transparency, Color = inst.Color }
            end
        end
    end
    for inst, original in pairs(state.parts) do
        if inst.Parent then
            applyPart(inst, original, cfg)
        else
            state.parts[inst] = nil
        end
    end
    for inst, original in pairs(state.textures) do
        if original.kind == "Decal" then
            if inst.Parent then
                applyDecal(inst, original, cfg, stripTextures)
            else
                state.textures[inst] = nil
            end
        end
    end
end
local function buildVisualConfig(prefix, now)
    local keys = VISUAL_KEYS[prefix]
    if not keys then
        keys = {
            matOn = prefix .. "Material_Enabled", matValue = prefix .. "Material_Value",
            trOn = prefix .. "Transparency_Enabled", trValue = prefix .. "Transparency_Value",
            colOn = prefix .. "Color_Enabled", colValue = prefix .. "Color_Value",
            blOn = prefix .. "Blink_Enabled", blSpeed = prefix .. "Blink_Speed", blIntensity = prefix .. "Blink_Intensity",
        }
        VISUAL_KEYS[prefix] = keys
    end
    local blink = Toggles[keys.blOn].Value
    local material = Toggles[keys.matOn].Value
    local transparency = Toggles[keys.trOn].Value
    local color = Toggles[keys.colOn].Value
    if not (material or transparency or color or blink) then
        return nil, false
    end
    local cfg = {}
    if material then
        cfg.material = Enum.Material[Options[keys.matValue].Value]
    end
    if transparency then
        cfg.transparency = Options[keys.trValue].Value
    end
    if color then
        cfg.color = Options[keys.colValue].Value
    end
    if blink then
        local speed = Options[keys.blSpeed].Value
        local intensity = Options[keys.blIntensity].Value
        local wave = 0.5 - 0.5 * math.cos(now * speed * math.pi * 2)
        cfg.transparency = math.clamp((cfg.transparency or 0) + intensity * wave, 0, 1)
    end
    return cfg, (cfg.material or cfg.transparency or cfg.color) ~= nil
end
local weaponVisual = {
    tool = nil,
    state = newVisualState(),
    replicatedTool = nil,
    replicatedState = newVisualState(),
}
local function restoreWeaponVisuals()
    restoreVisualState(weaponVisual.state)
    weaponVisual.tool = nil
    restoreVisualState(weaponVisual.replicatedState)
    weaponVisual.replicatedTool = nil
end
local function updateWeaponVisuals(now)
    local cfg, any = buildVisualConfig("Weapon", now)
    if not any and weaponVisual.tool == nil and weaponVisual.replicatedTool == nil
        and next(weaponVisual.state.parts) == nil and next(weaponVisual.state.textures) == nil
        and next(weaponVisual.replicatedState.parts) == nil and next(weaponVisual.replicatedState.textures) == nil
    then
        return
    end
    local standIn = Spin.replicate.active == true
    local tool = not standIn and getEquippedWeapon() or nil
    if not any or not tool or not Toggles.Weapon_Real.Value then
        restoreVisualState(weaponVisual.state)
        weaponVisual.tool = nil
    else
        if weaponVisual.tool ~= tool then
            restoreVisualState(weaponVisual.state)
            weaponVisual.tool = tool
        end
        applyVisuals(weaponVisual.state, tool, cfg, now)
    end
    local duplicate = Spin.replicate.clone
    local replicatedTool = duplicate and duplicate.Parent and duplicate:FindFirstChildOfClass("Tool")
    if not any or not standIn or not replicatedTool or not Toggles.Weapon_Real.Value then
        restoreVisualState(weaponVisual.replicatedState)
        weaponVisual.replicatedTool = nil
    else
        if weaponVisual.replicatedTool ~= replicatedTool then
            restoreVisualState(weaponVisual.replicatedState)
            weaponVisual.replicatedTool = replicatedTool
        end
        applyVisuals(weaponVisual.replicatedState, replicatedTool, cfg, now)
    end
end
local characterVisuals = {}
local function restoreCharacterVisuals()
    for character, state in pairs(characterVisuals) do
        restoreVisualState(state)
        characterVisuals[character] = nil
    end
end
local function updateCharacterVisuals(now)
    local cfg, any = buildVisualConfig("Character", now)
    if not any and next(characterVisuals) == nil then
        return
    end
    cfg = cfg or {}
    cfg.skipTools = true
    local wanted = {}
    if any then
        if Toggles.Character_Self.Value then
            local duplicate = Spin.replicate.clone
            if Spin.replicate.active and duplicate and duplicate.Parent then
                wanted[duplicate] = true
            elseif LocalPlayer.Character then
                wanted[LocalPlayer.Character] = true
            end
        end
        if Toggles.Character_Others.Value then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    wanted[player.Character] = true
                end
            end
        end
    end
    for character, state in pairs(characterVisuals) do
        if not wanted[character] then
            restoreVisualState(state)
            characterVisuals[character] = nil
        end
    end
    for character in pairs(wanted) do
        local state = characterVisuals[character]
        if not state then
            state = newVisualState()
            characterVisuals[character] = state
        end
        applyVisuals(state, character, cfg, now)
    end
end
local screenState = { originalFov = nil, baseFov = nil, appliedFov = nil }
local function updateScreenFov()
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end
    if screenState.appliedFov ~= nil then
        if camera.FieldOfView == screenState.appliedFov and screenState.baseFov then
            camera.FieldOfView = screenState.baseFov
        end
        screenState.appliedFov = nil
        screenState.baseFov = nil
    end
    if Toggles.Screen_FOVEnabled.Value then
        if screenState.originalFov == nil then
            screenState.originalFov = camera.FieldOfView
        end
        local fov = Options.Screen_FOV.Value
        if camera.FieldOfView ~= fov then
            camera.FieldOfView = fov
        end
    elseif screenState.originalFov ~= nil then
        camera.FieldOfView = screenState.originalFov
        screenState.originalFov = nil
    end
end
local SCREEN_RENDER_NAME = "DHCamLockScreen"
local function onScreenRenderStep()
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end
    if not Toggles.Screen_StretchEnabled.Value then
        return
    end
    local sx = Options.Screen_StretchX.Value
    local sy = Options.Screen_StretchY.Value
    if sx == 1 and sy == 1 then
        return
    end
    local k = math.min(1, 1.35 / sx, 1.25 / sy)
    if k < 1 then
        local baseFov = camera.FieldOfView
        local fov = math.min(120, math.deg(2 * math.atan(math.tan(math.rad(baseFov) * 0.5) / k)))
        screenState.baseFov = baseFov
        screenState.appliedFov = fov
        camera.FieldOfView = fov
    end
    camera.CFrame = camera.CFrame * CFrame.new(0, 0, 0, sx * k, 0, 0, 0, sy * k, 0, 0, 0, 1)
end
RunService:BindToRenderStep(SCREEN_RENDER_NAME, Enum.RenderPriority.Last.Value, onScreenRenderStep)
;(function()
    local Lighting = game:GetService("Lighting")
    local AssetService = game:GetService("AssetService")
    local FX = {
        gui = nil, label = nil, image = nil, built = nil, builtBright = 0, builtAt = 0,
        bright = 0.4, nextBright = 0,
    }
    Spin.screenfx = FX
    local GRAIN_SIZE = 256
    local function parentGui(gui)
        local ok = pcall(function()
            gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
        end)
        if not ok or not gui.Parent then
            gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end
    end
    local function ensureGui()
        if FX.gui and FX.gui.Parent then
            return FX.gui
        end
        local gui = Instance.new("ScreenGui")
        gui.Name = "DHGrain"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 50
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        parentGui(gui)
        local label = Instance.new("ImageLabel")
        label.BackgroundTransparency = 1
        label.BorderSizePixel = 0
        label.Size = UDim2.fromScale(1, 1)
        label.ScaleType = Enum.ScaleType.Tile
        label.TileSize = UDim2.fromOffset(GRAIN_SIZE, GRAIN_SIZE)
        label.ResampleMode = Enum.ResamplerMode.Pixelated
        label.Active = false
        label.Parent = gui
        FX.gui = gui
        FX.label = label
        return gui
    end
    local function luminance(color)
        return 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
    end
    local function estimateBrightness(camera)
        local ambient = luminance(Lighting.Ambient) * 0.5 + luminance(Lighting.OutdoorAmbient) * 0.5
        local clock = Lighting.ClockTime % 24
        local day = math.clamp(math.sin((clock - 6) / 12 * math.pi), 0, 1)
        local sun = math.clamp(Lighting.Brightness / 3, 0.15, 1)
        local outdoors = 1
        if camera then
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local ignore = {}
            if LocalPlayer.Character then
                ignore[#ignore + 1] = LocalPlayer.Character
            end
            params.FilterDescendantsInstances = ignore
            if Workspace:Raycast(camera.CFrame.Position, Vector3.new(0, 250, 0), params) then
                outdoors = 0
            end
        end
        local value = ambient * 0.65 + outdoors * day * sun * 0.45
        value *= 2 ^ math.clamp(Lighting.ExposureCompensation, -3, 3) * 0.6 + 0.4
        return math.clamp(value, 0.04, 1)
    end
    local function buildGrain(intensity, bright)
        local key = math.floor(intensity * 100)
        local now = os.clock()
        local stale = FX.built == nil
            or FX.built ~= key
            or (math.abs(bright - FX.builtBright) > 0.04 and now - FX.builtAt > 0.4)
        if not stale then
            return
        end
        if not FX.image then
            FX.image = AssetService:CreateEditableImage({ Size = Vector2.new(GRAIN_SIZE, GRAIN_SIZE) })
        end
        local count = GRAIN_SIZE * GRAIN_SIZE
        local data = buffer.create(count * 4)
        local alpha = 0.04 + intensity * 0.5
        local random = math.random
        local top = math.min(1, bright * 2)
        for i = 0, count - 1 do
            local v = math.floor(255 * top * random())
            local a = math.floor(255 * alpha * (0.4 + 0.6 * random()))
            buffer.writeu32(data, i * 4, v + v * 256 + v * 65536 + a * 16777216)
        end
        FX.image:WritePixelsBuffer(Vector2.zero, Vector2.new(GRAIN_SIZE, GRAIN_SIZE), data)
        FX.label.ImageContent = Content.fromObject(FX.image)
        FX.built = key
        FX.builtBright = bright
        FX.builtAt = now
    end
    local function step(dt)
        local camera = Workspace.CurrentCamera
        if Toggles.Screen_Grain.Value then
            local now = os.clock()
            if now >= FX.nextBright then
                FX.nextBright = now + 0.5
                local target = estimateBrightness(camera)
                FX.bright += (target - FX.bright) * 0.5
            end
        end
        if Toggles.Screen_Grain.Value then
            local gui = ensureGui()
            local ok = pcall(buildGrain, Options.Screen_GrainIntensity.Value / 100, FX.bright)
            gui.Enabled = ok
        elseif FX.gui then
            FX.gui.Enabled = false
        end
    end
    FX.connection = RunService.RenderStepped:Connect(step)
    function FX.destroy()
        if FX.connection then
            FX.connection:Disconnect()
            FX.connection = nil
        end
        for _, name in ipairs({ "gui" }) do
            if FX[name] then
                pcall(function()
                    FX[name]:Destroy()
                end)
                FX[name] = nil
            end
        end
        if FX.image then
            pcall(function()
                FX.image:Destroy()
            end)
            FX.image = nil
        end
    end
end)()
local TweenService = game:GetService("TweenService")
local ESP_BODY_PARTS = {
    "Head",
    "UpperTorso",
    "LowerTorso",
    "LeftUpperArm",
    "LeftLowerArm",
    "LeftHand",
    "RightUpperArm",
    "RightLowerArm",
    "RightHand",
    "LeftUpperLeg",
    "LeftLowerLeg",
    "LeftFoot",
    "RightUpperLeg",
    "RightLowerLeg",
    "RightFoot",
}
local ESP_SKELETON_POINTS = {
    "LeftUpperArm",
    "LeftLowerArm",
    "LeftHand",
    "RightUpperArm",
    "RightLowerArm",
    "RightHand",
    "LeftUpperLeg",
    "LeftLowerLeg",
    "LeftFoot",
    "RightUpperLeg",
    "RightLowerLeg",
    "RightFoot",
}
local ESP_SKELETON_LINES = {
    { "Head", "Neck" },
    { "Neck", "Pelvis" },
    { "Neck", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "Neck", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "Pelvis", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "Pelvis", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}
ESP_SKELETON_LINES.keys = {}
for index = 1, #ESP_SKELETON_LINES do
    ESP_SKELETON_LINES.keys[index] = "sk" .. index
end
ESP_SKELETON_POINTS.all = { "Head", "Neck", "Pelvis" }
for _, name in ipairs(ESP_SKELETON_POINTS) do
    table.insert(ESP_SKELETON_POINTS.all, name)
end
local ESP_BOX_FACES = {
    Enum.NormalId.Front,
    Enum.NormalId.Back,
    Enum.NormalId.Left,
    Enum.NormalId.Right,
    Enum.NormalId.Top,
    Enum.NormalId.Bottom,
}
local ESP_BLACK = Color3.new(0, 0, 0)
local espEntries = {}
local espState = { frame = 0, active = false, lastError = 0, cfgCache = nil, nextRead = 0 }
local function drawAlpha(percent)
    return math.clamp(1 - percent / 100, 0, 1)
end
local function fadedTransparency(entry, transparency)
    local fade = math.floor(entry.fade * 20 + 0.5) / 20
    return 1 - (1 - transparency) * fade
end
local function newEspEntry(player)
    return {
        player = player,
        character = nil,
        draw = {},
        shadow = {},
        lshadow = {},
        parts = {},
        used = {},
        labels = {},
        labelFrame = 0,
        labelCount = 0,
        fade = 1,
        boundMin = nil,
        boundMax = nil,
        visible = true,
        nextVis = 0,
        box3d = nil,
        highlight = nil,
        trail = nil,
    }
end
local function destroyBox3D(entry)
    if entry.box3d then
        pcall(function()
            entry.box3d.part:Destroy()
        end)
        entry.box3d = nil
    end
end
local function destroyHighlight(entry)
    if entry.highlight then
        pcall(function()
            entry.highlight:Destroy()
        end)
        entry.highlight = nil
    end
end
local function destroyTrail(entry)
    local t = entry.trail
    if t then
        pcall(function()
            t.trail:Destroy()
            t.a0:Destroy()
            t.a1:Destroy()
        end)
        entry.trail = nil
    end
end
local function destroyEspInstances(entry)
    destroyBox3D(entry)
    destroyHighlight(entry)
    destroyTrail(entry)
end
local function hideEspLabels(entry, from)
    local labels = entry.labels
    local lshadow = entry.lshadow
    for i = from, #labels do
        local sh = lshadow[i]
        if not sh or sh.Visible ~= false then
            labels[i].Visible = false
            if sh then
                sh.Visible = false
            end
        end
    end
end
local function hideEspDrawings(entry)
    local shadow = entry.shadow
    for key, d in pairs(entry.draw) do
        local sh = shadow[key]
        if sh.Visible then
            d.Visible = false
            sh.Visible = false
        end
    end
    hideEspLabels(entry, 1)
end
local function destroyEspEntry(entry)
    destroyEspInstances(entry)
    for _, d in pairs(entry.draw) do
        pcall(function()
            d:Remove()
        end)
    end
    for _, label in ipairs(entry.labels) do
        pcall(function()
            label:Destroy()
        end)
    end
    entry.draw = {}
    entry.shadow = {}
    entry.lshadow = {}
    entry.used = {}
    entry.labels = {}
end
local espGui
local function getEspGui()
    if espGui and espGui.Parent then
        return espGui
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "DHEspInfo"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 100
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local ok = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not ok or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    espGui = gui
    return gui
end
local function getEspLabel(entry, index)
    local label = entry.labels[index]
    if label and label.Parent then
        return label
    end
    label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromOffset(240, 16)
    label.BorderSizePixel = 0
    label.RichText = false
    label.TextWrapped = false
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Visible = false
    label.Parent = getEspGui()
    entry.labels[index] = label
    return label
end
local function getDraw(entry, key, class, z)
    local d = entry.draw[key]
    if not d then
        d = Drawing.new(class)
        d.Visible = false
        d.ZIndex = z or 1
        entry.draw[key] = d
        entry.shadow[key] = { Visible = false }
    end
    entry.used[key] = espState.frame
    return d, entry.shadow[key]
end
local function finalizeEspDrawings(entry)
    local shadow = entry.shadow
    for key, d in pairs(entry.draw) do
        if entry.used[key] ~= espState.frame then
            local sh = shadow[key]
            if sh.Visible then
                d.Visible = false
                sh.Visible = false
            end
        end
    end
    if entry.labelFrame ~= espState.frame then
        hideEspLabels(entry, 1)
    else
        hideEspLabels(entry, entry.labelCount + 1)
    end
end
local function drawLine(entry, key, from, to, color, thickness, alpha, z)
    local l, sh = getDraw(entry, key, "Line", z)
    if sh.From ~= from then
        l.From = from
        sh.From = from
    end
    if sh.To ~= to then
        l.To = to
        sh.To = to
    end
    if sh.Color ~= color then
        l.Color = color
        sh.Color = color
    end
    if sh.Thickness ~= thickness then
        l.Thickness = thickness
        sh.Thickness = thickness
    end
    local transparency = alpha * entry.fade
    if sh.Transparency ~= transparency then
        l.Transparency = transparency
        sh.Transparency = transparency
    end
    if not sh.Visible then
        l.Visible = true
        sh.Visible = true
    end
end
local function drawRect(entry, key, pos, size, color, thickness, alpha, filled, z)
    local s, sh = getDraw(entry, key, "Square", z)
    if sh.Position ~= pos then
        s.Position = pos
        sh.Position = pos
    end
    if sh.Size ~= size then
        s.Size = size
        sh.Size = size
    end
    if sh.Color ~= color then
        s.Color = color
        sh.Color = color
    end
    if sh.Thickness ~= thickness then
        s.Thickness = thickness
        sh.Thickness = thickness
    end
    if sh.Filled ~= filled then
        s.Filled = filled
        sh.Filled = filled
    end
    local transparency = alpha * entry.fade
    if sh.Transparency ~= transparency then
        s.Transparency = transparency
        sh.Transparency = transparency
    end
    if not sh.Visible then
        s.Visible = true
        sh.Visible = true
    end
end
local function computeBounds(entry, character, root)
    local parts = entry.parts
    local _, yaw = root.CFrame:ToEulerAnglesYXZ()
    local frame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
    local stagger = entry.stagger
    if not stagger then
        stagger = math.random(0, 2)
        entry.stagger = stagger
    end
    if entry.rawMin and (espState.frame + stagger) % 3 ~= 0 then
        return frame, entry.rawMin, entry.rawMax
    end
    local inverse = frame:Inverse()
    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    for _, name in ipairs(ESP_BODY_PARTS) do
        local part = parts[name]
        if not part or part.Parent ~= character then
            part = character:FindFirstChild(name)
            parts[name] = part
        end
        if part and part:IsA("BasePart") then
            local rel = inverse * part.CFrame
            local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = rel:GetComponents()
            local sx, sy, sz = part.Size.X * 0.5, part.Size.Y * 0.5, part.Size.Z * 0.5
            local ex = math.abs(r00) * sx + math.abs(r01) * sy + math.abs(r02) * sz
            local ey = math.abs(r10) * sx + math.abs(r11) * sy + math.abs(r12) * sz
            local ez = math.abs(r20) * sx + math.abs(r21) * sy + math.abs(r22) * sz
            if x - ex < minX then minX = x - ex end
            if y - ey < minY then minY = y - ey end
            if z - ez < minZ then minZ = z - ez end
            if x + ex > maxX then maxX = x + ex end
            if y + ey > maxY then maxY = y + ey end
            if z + ez > maxZ then maxZ = z + ez end
        end
    end
    if minX == math.huge then
        return nil
    end
    entry.rawMin = Vector3.new(minX, minY, minZ)
    entry.rawMax = Vector3.new(maxX, maxY, maxZ)
    return frame, entry.rawMin, entry.rawMax
end
local function projectBounds(camera, frame, mn, mx)
    local cx = (mn.X + mx.X) * 0.5
    local cz = (mn.Z + mx.Z) * 0.5
    local top = camera:WorldToViewportPoint(frame * Vector3.new(cx, mx.Y, cz))
    local bottom = camera:WorldToViewportPoint(frame * Vector3.new(cx, mn.Y, cz))
    if top.Z <= 0 or bottom.Z <= 0 then
        return nil
    end
    local h = math.abs(bottom.Y - top.Y)
    local ratio = (mx.X - mn.X) / math.max(mx.Y - mn.Y, 0.1)
    local w = h * ratio
    local centerY = (top.Y + bottom.Y) * 0.5
    if h < 14 then
        h = 14
    end
    if w < 7 then
        w = 7
    end
    local x = math.floor((top.X + bottom.X) * 0.5 - w * 0.5 + 0.5)
    local y = math.floor(centerY - h * 0.5 + 0.5)
    return { x = x, y = y, w = math.floor(w + 0.5), h = math.floor(h + 0.5) }
end
local function projectPoint(camera, position)
    local p = camera:WorldToViewportPoint(position)
    if p.Z <= 0 then
        return nil
    end
    return Vector2.new(p.X, p.Y)
end
local function drawBox2D(entry, rect, cfg, tint)
    local pos = Vector2.new(rect.x, rect.y)
    local size = Vector2.new(rect.w, rect.h)
    if cfg.box2dFill then
        drawRect(entry, "b2fill", pos, size, cfg.box2dFillColor, 1, drawAlpha(cfg.box2dFillTransparency), true, 0)
    end
    local color = tint or cfg.box2dColor
    local alpha = drawAlpha(cfg.box2dTransparency)
    local thickness = cfg.box2dThickness
    if cfg.box2dStyle == "Corners" then
        local lx = math.max(2, rect.w * cfg.box2dCorner / 100)
        local ly = math.max(2, rect.h * cfg.box2dCorner / 100)
        local x0, y0 = rect.x, rect.y
        local x1, y1 = rect.x + rect.w, rect.y + rect.h
        local segments = {
            { Vector2.new(x0, y0), Vector2.new(x0 + lx, y0) },
            { Vector2.new(x0, y0), Vector2.new(x0, y0 + ly) },
            { Vector2.new(x1, y0), Vector2.new(x1 - lx, y0) },
            { Vector2.new(x1, y0), Vector2.new(x1, y0 + ly) },
            { Vector2.new(x0, y1), Vector2.new(x0 + lx, y1) },
            { Vector2.new(x0, y1), Vector2.new(x0, y1 - ly) },
            { Vector2.new(x1, y1), Vector2.new(x1 - lx, y1) },
            { Vector2.new(x1, y1), Vector2.new(x1, y1 - ly) },
        }
        for i, seg in ipairs(segments) do
            if cfg.box2dOutline then
                drawLine(entry, "b2co" .. i, seg[1], seg[2], ESP_BLACK, thickness + 2, alpha, 1)
            end
            drawLine(entry, "b2c" .. i, seg[1], seg[2], color, thickness, alpha, 2)
        end
    else
        if cfg.box2dOutline then
            drawRect(entry, "b2o", pos - Vector2.new(1, 1), size + Vector2.new(2, 2), ESP_BLACK, thickness + 2, alpha, false, 1)
        end
        drawRect(entry, "b2", pos, size, color, thickness, alpha, false, 2)
    end
end
local function createBox3D(entry)
    local part = Instance.new("Part")
    part.Name = "DHBox3D"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Transparency = 1
    part.Size = Vector3.one
    local faces = {}
    for _, face in ipairs(ESP_BOX_FACES) do
        local gui = Instance.new("SurfaceGui")
        gui.Face = face
        gui.AlwaysOnTop = true
        gui.LightInfluence = 0
        gui.ClipsDescendants = false
        gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        gui.PixelsPerStud = 20
        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromScale(1, 1)
        frame.BorderSizePixel = 0
        frame.BackgroundTransparency = 1
        frame.Parent = gui
        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = frame
        gui.Adornee = part
        gui.Parent = part
        faces[#faces + 1] = { frame = frame, stroke = stroke }
    end
    part.Parent = Workspace.CurrentCamera
    entry.box3d = { part = part, faces = faces, cache = {} }
end
local function updateBox3D(entry, frame, mn, mx, cfg, tint)
    if not entry.box3d or not entry.box3d.part.Parent then
        destroyBox3D(entry)
        createBox3D(entry)
    end
    local box = entry.box3d
    local cache = box.cache
    local size = mx - mn
    box.part.Size = Vector3.new(math.max(size.X, 0.1), math.max(size.Y, 0.1), math.max(size.Z, 0.1))
    box.part.CFrame = frame * CFrame.new((mn + mx) * 0.5)
    local edgeColor = tint or cfg.box3dColor
    local edgeTransparency = fadedTransparency(entry, cfg.box3dTransparency / 100)
    local fillTransparency = cfg.box3dFill and fadedTransparency(entry, cfg.box3dFillTransparency / 100) or 1
    if cache.edgeColor ~= edgeColor
        or cache.edgeTransparency ~= edgeTransparency
        or cache.thickness ~= cfg.box3dThickness
        or cache.fillColor ~= cfg.box3dFillColor
        or cache.fillTransparency ~= fillTransparency
    then
        cache.edgeColor = edgeColor
        cache.edgeTransparency = edgeTransparency
        cache.thickness = cfg.box3dThickness
        cache.fillColor = cfg.box3dFillColor
        cache.fillTransparency = fillTransparency
        for _, face in ipairs(box.faces) do
            face.stroke.Color = edgeColor
            face.stroke.Transparency = edgeTransparency
            face.stroke.Thickness = cfg.box3dThickness
            face.frame.BackgroundColor3 = cfg.box3dFillColor
            face.frame.BackgroundTransparency = fillTransparency
        end
    end
end
local function drawSkeleton(entry, camera, character, cfg, tint)
    local parts = entry.parts
    local pos = entry.skPos
    if not pos then
        pos = {}
        entry.skPos = pos
        entry.skScr = {}
    end
    local scr = entry.skScr
    local head = parts.Head
    if not head or head.Parent ~= character then
        head = character:FindFirstChild("Head")
        parts.Head = head
    end
    local upper = parts.UpperTorso
    if not upper or upper.Parent ~= character then
        upper = character:FindFirstChild("UpperTorso")
        parts.UpperTorso = upper
    end
    local lower = parts.LowerTorso
    if not lower or lower.Parent ~= character then
        lower = character:FindFirstChild("LowerTorso")
        parts.LowerTorso = lower
    end
    if not (head and upper and lower) then
        return
    end
    pos.Head = head.Position
    pos.Neck = (upper.CFrame * Vector3.new(0, upper.Size.Y * 0.5, 0))
    pos.Pelvis = lower.Position
    for _, name in ipairs(ESP_SKELETON_POINTS) do
        local part = parts[name]
        if not part or part.Parent ~= character then
            part = character:FindFirstChild(name)
            parts[name] = part
        end
        pos[name] = part and part.Position or nil
    end
    for _, name in ipairs(ESP_SKELETON_POINTS.all) do
        local position = pos[name]
        local p = position and camera:WorldToViewportPoint(position)
        if p and p.Z > 0 then
            scr[name] = Vector2.new(p.X, p.Y)
        else
            scr[name] = false
        end
    end
    local color = tint or cfg.skeletonColor
    local alpha = drawAlpha(cfg.skeletonTransparency)
    local thickness = cfg.skeletonThickness
    local keys = ESP_SKELETON_LINES.keys
    for i, pair in ipairs(ESP_SKELETON_LINES) do
        local a, b = scr[pair[1]], scr[pair[2]]
        if a and b then
            drawLine(entry, keys[i], a, b, color, thickness, alpha, 2)
        end
    end
end
local function drawTracer(entry, camera, character, root, frame, mn, mx, cfg, tint)
    local targetPosition
    if cfg.tracerTarget == "Head" then
        local head = character:FindFirstChild("Head")
        targetPosition = head and head.Position or root.Position
    elseif cfg.tracerTarget == "Feet" then
        targetPosition = frame * Vector3.new((mn.X + mx.X) * 0.5, mn.Y, (mn.Z + mx.Z) * 0.5)
    else
        targetPosition = root.Position
    end
    local target = projectPoint(camera, targetPosition)
    if not target then
        return
    end
    local viewport = camera.ViewportSize
    local origin
    if cfg.tracerOrigin == "Top" then
        origin = Vector2.new(viewport.X * 0.5, 0)
    elseif cfg.tracerOrigin == "Center" then
        origin = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    elseif cfg.tracerOrigin == "Mouse" then
        origin = UserInputService:GetMouseLocation()
    else
        origin = Vector2.new(viewport.X * 0.5, viewport.Y)
    end
    drawLine(entry, "tracer", origin, target, tint or cfg.tracerColor, cfg.tracerThickness, drawAlpha(cfg.tracerTransparency), 2)
end
local function updateHighlight(entry, character, cfg)
    local h = entry.highlight
    if not h or not h.Parent then
        h = Instance.new("Highlight")
        h.Name = "DHHighlight"
        h.Parent = Workspace.CurrentCamera
        entry.highlight = h
    end
    if h.Adornee ~= character then
        h.Adornee = character
    end
    h.FillColor = cfg.highlightFill
    h.OutlineColor = cfg.highlightOutline
    h.FillTransparency = fadedTransparency(entry, cfg.highlightFillTransparency / 100)
    h.OutlineTransparency = fadedTransparency(entry, cfg.highlightOutlineTransparency / 100)
    h.DepthMode = Enum.HighlightDepthMode[cfg.highlightDepth] or Enum.HighlightDepthMode.AlwaysOnTop
    h.Enabled = true
end
local function updatePath(entry, character, root, humanoid, cfg)
    local origin = cfg.pathOrigin
    local t = entry.trail
    if t and (t.origin ~= origin or not t.trail.Parent) then
        destroyTrail(entry)
        t = nil
    end
    local part, offset
    if origin == "Head" then
        part = character:FindFirstChild("Head")
        offset = 0
    elseif origin == "Root" then
        part = root
        offset = 0
    else
        part = root
        offset = -(root.Size.Y * 0.5 + humanoid.HipHeight)
    end
    if not part then
        return
    end
    if not t then
        local a0 = Instance.new("Attachment")
        a0.Name = "DHPath0"
        a0.Parent = part
        local a1 = Instance.new("Attachment")
        a1.Name = "DHPath1"
        a1.Parent = part
        local trail = Instance.new("Trail")
        trail.Name = "DHPath"
        trail.Attachment0 = a0
        trail.Attachment1 = a1
        trail.FaceCamera = true
        trail.MinLength = 0.05
        trail.Lifetime = 0.05
        trail.Parent = part
        local tweenTime = 0.9
        TweenService:Create(trail, TweenInfo.new(tweenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Lifetime = cfg.pathLifetime,
        }):Play()
        t = { trail = trail, a0 = a0, a1 = a1, origin = origin, cache = {}, tweenUntil = os.clock() + tweenTime }
        entry.trail = t
    end
    local cache = t.cache
    local half = cfg.pathWidth * 0.5
    if cache.half ~= half or cache.offset ~= offset then
        cache.half = half
        cache.offset = offset
        t.a0.Position = Vector3.new(0, offset + half, 0)
        t.a1.Position = Vector3.new(0, offset - half, 0)
    end
    if os.clock() >= t.tweenUntil and t.trail.Lifetime ~= cfg.pathLifetime then
        t.trail.Lifetime = cfg.pathLifetime
    end
    local startTransparency = fadedTransparency(entry, cfg.pathTransparency / 100)
    if cache.c0 ~= cfg.pathColorStart
        or cache.c1 ~= cfg.pathColorEnd
        or cache.t0 ~= startTransparency
        or cache.fade ~= cfg.pathFade
        or cache.taper ~= cfg.pathTaper
        or cache.glow ~= cfg.pathGlow
    then
        cache.c0 = cfg.pathColorStart
        cache.c1 = cfg.pathColorEnd
        cache.t0 = startTransparency
        cache.fade = cfg.pathFade
        cache.taper = cfg.pathTaper
        cache.glow = cfg.pathGlow
        t.trail.Color = ColorSequence.new(cfg.pathColorStart, cfg.pathColorEnd)
        t.trail.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, startTransparency),
            NumberSequenceKeypoint.new(1, cfg.pathFade and 1 or startTransparency),
        })
        t.trail.WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, cfg.pathTaper and 0 or 1),
        })
        t.trail.LightEmission = cfg.pathGlow
        t.trail.Enabled = true
    end
end
local function drawBar(entry, name, rect, bar, fraction, extents)
    fraction = math.clamp(fraction, 0, 1)
    local side, w = bar.side, bar.width
    local ext = extents[side] or 0
    local x, y, bw, bh
    if side == "Left" then
        bw, bh = w, rect.h
        x, y = rect.x - 3 - ext - w, rect.y
    elseif side == "Right" then
        bw, bh = w, rect.h
        x, y = rect.x + rect.w + 3 + ext, rect.y
    elseif side == "Top" then
        bw, bh = rect.w, w
        x, y = rect.x, rect.y - 3 - ext - w
    else
        bw, bh = rect.w, w
        x, y = rect.x, rect.y + rect.h + 3 + ext
    end
    extents[side] = ext + w + 3
    local alpha = drawAlpha(bar.transparency)
    local fillColor = bar.full
    if bar.gradient then
        fillColor = bar.low:Lerp(bar.full, fraction)
    end
    drawRect(entry, name .. "bg", Vector2.new(x, y), Vector2.new(bw, bh), ESP_BLACK, 1, alpha * 0.55, true, 1)
    if fraction > 0 then
        if side == "Left" or side == "Right" then
            local fh = math.max(1, math.floor(bh * fraction + 0.5))
            drawRect(entry, name .. "fill", Vector2.new(x, y + bh - fh), Vector2.new(bw, fh), fillColor, 1, alpha, true, 2)
        else
            local fw = math.max(1, math.floor(bw * fraction + 0.5))
            drawRect(entry, name .. "fill", Vector2.new(x, y), Vector2.new(fw, bh), fillColor, 1, alpha, true, 2)
        end
    end
    if bar.outline then
        drawRect(entry, name .. "out", Vector2.new(x - 1, y - 1), Vector2.new(bw + 2, bh + 2), ESP_BLACK, 1, alpha, false, 3)
    end
    return fillColor
end
local function getWeaponName(character)
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            if child.Name == "Combat" then
                return "Fists"
            end
            local name = string.gsub(child.Name, "[%[%]]", "")
            return name
        end
    end
    return "None"
end
local function getArmor(character)
    local armor = getBodyValue(character, "Armor")
    if armor then
        return armor.Value
    end
    return 0
end
local function getFireArmor(character)
    local fire = getBodyValue(character, "FireArmor")
    if fire then
        return fire.Value
    end
    return 0
end
local function getGameMaxArmor()
    local value = game:GetService("ReplicatedStorage"):FindFirstChild("MaxArmor")
    if value and value:IsA("ValueBase") and value.Value > 0 then
        return value.Value
    end
    return 200
end
local function getRespect(player)
    local stats = player:FindFirstChild("leaderstats")
    local wanted = stats and stats:FindFirstChild("Wanted")
    if wanted and wanted:IsA("ValueBase") then
        return wanted.Value
    end
    return 0
end
local INFO_AUTO_SLOT = {
    name = "Top",
    weapon = "Bottom",
    distance = "Bottom",
    health = "Right",
    armor = "Right",
    fire = "Right",
    respect = "Right",
}
INFO_AUTO_SLOT.order = { "Top", "Bottom", "Right" }
local INFO_REF_DISTANCE = 70
function INFO_AUTO_SLOT.put(out, n, rect, group, position, ext, step, shift)
    local count = #group
    for i, line in ipairs(group) do
        local x, y, anchorX, align
        if position == "Right" then
            anchorX, align = 0, Enum.TextXAlignment.Left
            x, y = rect.x + rect.w + 4 + ext, rect.y - shift + (i - 1) * step
        elseif position == "Left" then
            anchorX, align = 1, Enum.TextXAlignment.Right
            x, y = rect.x - 4 - ext, rect.y - shift + (i - 1) * step
        elseif position == "Bottom" then
            anchorX, align = 0.5, Enum.TextXAlignment.Center
            x, y = rect.x + rect.w * 0.5, rect.y + rect.h + 3 + ext + (i - 1) * step
        else
            anchorX, align = 0.5, Enum.TextXAlignment.Center
            x, y = rect.x + rect.w * 0.5, rect.y - 3 - ext - (count - i + 1) * step
        end
        n += 1
        local slot = out[n]
        if not slot then
            slot = {}
            out[n] = slot
        end
        slot.line = line
        slot.x = math.floor(x + 0.5)
        slot.y = math.floor(y + 0.5)
        slot.anchorX = anchorX
        slot.align = align
    end
    return n
end
function INFO_AUTO_SLOT.layout(out, slots, rect, lines, extents, cfg, size)
    local step = size + 2
    if cfg.infoPosition ~= "Auto" then
        local position = cfg.infoPosition
        local shift = 0
        if position == "Left" or position == "Right" then
            shift = math.max(0, (#lines * step - rect.h) * 0.5)
        end
        return INFO_AUTO_SLOT.put(out, 0, rect, lines, position, extents[position] or 0, step, shift)
    end
    for _, group in pairs(slots) do
        table.clear(group)
    end
    for _, line in ipairs(lines) do
        local group = slots[INFO_AUTO_SLOT[line.slot] or "Right"]
        group[#group + 1] = line
    end
    local overflow = math.max(0, (#slots.Right * step - rect.h) * 0.5)
    local n = 0
    for _, position in ipairs(INFO_AUTO_SLOT.order) do
        local group = slots[position]
        if #group > 0 then
            local ext = extents[position] or 0
            local shift = 0
            if position == "Right" then
                shift = overflow
            else
                ext += overflow
            end
            n = INFO_AUTO_SLOT.put(out, n, rect, group, position, ext, step, shift)
        end
    end
    return n
end
function INFO_AUTO_SLOT.size(cfg, distance, previous)
    local target = cfg.infoSize
    if cfg.infoScale then
        target = target * math.clamp(INFO_REF_DISTANCE / math.max(distance, 1), cfg.infoMinScale, 1)
    end
    target = math.max(target, 8)
    if previous and math.abs(target - previous) < 0.75 then
        return previous
    end
    return math.floor(target + 0.5)
end
local function drawInfo(entry, rect, lines, extents, cfg, distance)
    entry.labelFrame = espState.frame
    entry.labelCount = 0
    if #lines == 0 then
        return
    end
    local size = INFO_AUTO_SLOT.size(cfg, distance, entry.infoSize)
    entry.infoSize = size
    local out = entry.infoOut
    if not out then
        out = {}
        entry.infoOut = out
        entry.slots = { Top = {}, Bottom = {}, Right = {} }
    end
    local count = INFO_AUTO_SLOT.layout(out, entry.slots, rect, lines, extents, cfg, size)
    entry.labelCount = count
    local font = cfg.infoFontEnum
    local transparency = 1 - (1 - math.clamp(cfg.infoTransparency / 100, 0, 1)) * entry.fade
    local strokeTransparency = cfg.infoOutline and math.clamp(transparency + 0.4, 0, 1) or 1
    for index = 1, count do
        local place = out[index]
        local line = place.line
        local label = getEspLabel(entry, index)
        local sh = entry.lshadow[index]
        if not sh or sh.label ~= label then
            sh = { label = label }
            entry.lshadow[index] = sh
        end
        if sh.Font ~= font then
            label.Font = font
            sh.Font = font
        end
        if sh.TextSize ~= size then
            label.TextSize = size
            label.Size = UDim2.fromOffset(240, size + 2)
            sh.TextSize = size
        end
        if sh.Text ~= line.text then
            label.Text = line.text
            sh.Text = line.text
        end
        if sh.TextColor3 ~= line.color then
            label.TextColor3 = line.color
            sh.TextColor3 = line.color
        end
        if sh.TextTransparency ~= transparency then
            label.TextTransparency = transparency
            sh.TextTransparency = transparency
        end
        if sh.TextStrokeTransparency ~= strokeTransparency then
            label.TextStrokeColor3 = ESP_BLACK
            label.TextStrokeTransparency = strokeTransparency
            sh.TextStrokeTransparency = strokeTransparency
        end
        if sh.anchorX ~= place.anchorX then
            label.AnchorPoint = Vector2.new(place.anchorX, 0)
            label.TextXAlignment = place.align
            sh.anchorX = place.anchorX
        end
        if sh.x ~= place.x or sh.y ~= place.y then
            label.Position = UDim2.fromOffset(place.x, place.y)
            sh.x, sh.y = place.x, place.y
        end
        if sh.Visible ~= true then
            label.Visible = true
            sh.Visible = true
        end
    end
end
local function readEspConfig()
    local cfg = {
        maxDistance = Options.ESP_MaxDistance.Value,
        padding = Options.ESP_BoxPadding.Value,
        smoothing = Options.ESP_Smoothing.Value,
        distFade = Toggles.ESP_DistanceFade.Value,
        fadeStart = Options.ESP_FadeStart.Value,
        fadeMinOpacity = Options.ESP_FadeMinOpacity.Value / 100,
        edgeFade = Toggles.ESP_EdgeFade.Value,
        edgeFadeSize = Options.ESP_EdgeFadeSize.Value / 100,
        visCheck = Toggles.ESP_VisCheck.Value,
        visColor = Options.ESP_VisibleColor.Value,
        hidColor = Options.ESP_HiddenColor.Value,
        box2d = Toggles.Box2D_Enabled.Value,
        box2dColor = Options.Box2D_Color.Value,
        box2dStyle = Options.Box2D_Style.Value,
        box2dCorner = Options.Box2D_CornerLength.Value,
        box2dThickness = Options.Box2D_Thickness.Value,
        box2dTransparency = Options.Box2D_Transparency.Value,
        box2dOutline = Toggles.Box2D_Outline.Value,
        box2dFill = Toggles.Box2D_Fill.Value,
        box2dFillColor = Options.Box2D_FillColor.Value,
        box2dFillTransparency = Options.Box2D_FillTransparency.Value,
        box3d = Toggles.Box3D_Enabled.Value,
        box3dColor = Options.Box3D_Color.Value,
        box3dThickness = Options.Box3D_Thickness.Value,
        box3dTransparency = Options.Box3D_Transparency.Value,
        box3dFill = Toggles.Box3D_Fill.Value,
        box3dFillColor = Options.Box3D_FillColor.Value,
        box3dFillTransparency = Options.Box3D_FillTransparency.Value,
        skeleton = Toggles.Skeleton_Enabled.Value,
        skeletonColor = Options.Skeleton_Color.Value,
        skeletonThickness = Options.Skeleton_Thickness.Value,
        skeletonTransparency = Options.Skeleton_Transparency.Value,
        tracer = Toggles.ESPTracer_Enabled.Value,
        tracerColor = Options.ESPTracer_Color.Value,
        tracerOrigin = Options.ESPTracer_Origin.Value,
        tracerTarget = Options.ESPTracer_Target.Value,
        tracerThickness = Options.ESPTracer_Thickness.Value,
        tracerTransparency = Options.ESPTracer_Transparency.Value,
        path = Toggles.Path_Enabled.Value,
        pathOrigin = Options.Path_Origin.Value,
        pathColorStart = Options.Path_ColorStart.Value,
        pathColorEnd = Options.Path_ColorEnd.Value,
        pathLifetime = Options.Path_Lifetime.Value,
        pathWidth = Options.Path_Width.Value,
        pathTransparency = Options.Path_Transparency.Value,
        pathGlow = Options.Path_Glow.Value,
        pathFade = Toggles.Path_Fade.Value,
        pathTaper = Toggles.Path_Taper.Value,
        highlight = Toggles.Highlight_Enabled.Value,
        highlightFill = Options.Highlight_FillColor.Value,
        highlightOutline = Options.Highlight_OutlineColor.Value,
        highlightFillTransparency = Options.Highlight_FillTransparency.Value,
        highlightOutlineTransparency = Options.Highlight_OutlineTransparency.Value,
        highlightDepth = Options.Highlight_DepthMode.Value,
        health = {
            enabled = Toggles.HealthBar_Enabled.Value,
            side = Options.HealthBar_Side.Value,
            width = Options.HealthBar_Width.Value,
            gradient = Toggles.HealthBar_Gradient.Value,
            full = Options.HealthBar_ColorFull.Value,
            low = Options.HealthBar_ColorLow.Value,
            transparency = Options.HealthBar_Transparency.Value,
            outline = Toggles.HealthBar_Outline.Value,
        },
        armor = {
            enabled = Toggles.ArmorBar_Enabled.Value,
            side = Options.ArmorBar_Side.Value,
            width = Options.ArmorBar_Width.Value,
            gradient = Toggles.ArmorBar_Gradient.Value,
            full = Options.ArmorBar_ColorFull.Value,
            low = Options.ArmorBar_ColorLow.Value,
            transparency = Options.ArmorBar_Transparency.Value,
            outline = Toggles.ArmorBar_Outline.Value,
            max = Toggles.ArmorBar_AutoMax.Value and getGameMaxArmor() or Options.ArmorBar_Max.Value,
            hideEmpty = Toggles.ArmorBar_HideEmpty.Value,
            showFire = Toggles.ArmorBar_ShowFire.Value,
            fireColor = Options.ArmorBar_FireColor.Value,
        },
        infoName = Toggles.Info_Name.Value,
        infoWeapon = Toggles.Info_Weapon.Value,
        infoHealth = Toggles.Info_Health.Value,
        infoArmor = Toggles.Info_Armor.Value,
        infoDistance = Toggles.Info_Distance.Value,
        infoRespect = Toggles.Info_Respect.Value,
        infoPosition = Options.Info_Position.Value,
        infoFont = Options.Info_Font.Value,
        infoFontEnum = Enum.Font[Options.Info_Font.Value] or Enum.Font.GothamMedium,
        infoSize = Options.Info_Size.Value,
        infoScale = Toggles.Info_ScaleDistance.Value,
        infoMinScale = Options.Info_MinScale.Value / 100,
        infoColor = Options.Info_Color.Value,
        infoColorize = Toggles.Info_Colorize.Value,
        infoOutline = Toggles.Info_Outline.Value,
        infoTransparency = Options.Info_Transparency.Value,
    }
    cfg.fire = {
        side = cfg.armor.side,
        width = cfg.armor.width,
        gradient = false,
        full = cfg.armor.fireColor,
        low = cfg.armor.fireColor,
        transparency = cfg.armor.transparency,
        outline = cfg.armor.outline,
    }
    cfg.anyInfo = cfg.infoName or cfg.infoWeapon or cfg.infoHealth or cfg.infoArmor or cfg.infoDistance or cfg.infoRespect
    cfg.needsRect = cfg.box2d or cfg.health.enabled or cfg.armor.enabled or cfg.anyInfo
    return cfg
end
local function updateEspEntry(entry, camera, cameraPosition, now, dt, cfg, look)
    local player = entry.player
    local character = player.Character
    if character ~= entry.character then
        destroyEspInstances(entry)
        entry.character = character
        entry.boundMin = nil
        entry.boundMax = nil
        entry.parts = {}
        entry.rawMin = nil
        entry.rawMax = nil
        entry.humanoid = nil
        entry.root = nil
    end
    if not character or not character.Parent then
        return false
    end
    local humanoid = entry.humanoid
    if not humanoid or humanoid.Parent ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        entry.humanoid = humanoid
    end
    local root = entry.root
    if not root or root.Parent ~= character then
        root = character:FindFirstChild("HumanoidRootPart")
        entry.root = root
    end
    if not humanoid or not root or isDead(character) then
        return false
    end
    local toRoot = root.Position - cameraPosition
    local distance = toRoot.Magnitude
    entry.dist = distance
    if distance > cfg.maxDistance then
        return false
    end
    if not (cfg.box3d or cfg.highlight or cfg.path) and toRoot:Dot(look) < -8 then
        return false
    end
    local fade = 1
    if cfg.distFade and cfg.maxDistance > cfg.fadeStart and distance > cfg.fadeStart then
        local t = math.clamp((distance - cfg.fadeStart) / (cfg.maxDistance - cfg.fadeStart), 0, 1)
        t = t * t * (3 - 2 * t)
        fade *= 1 - t * (1 - cfg.fadeMinOpacity)
    end
    if cfg.edgeFade then
        local p = camera:WorldToViewportPoint(root.Position)
        if p.Z <= 0 then
            fade = 0
        else
            local viewport = camera.ViewportSize
            local fx = math.clamp(math.min(p.X, viewport.X - p.X) / (viewport.X * cfg.edgeFadeSize), 0, 1)
            local fy = math.clamp(math.min(p.Y, viewport.Y - p.Y) / (viewport.Y * cfg.edgeFadeSize), 0, 1)
            local edge = math.min(fx, fy)
            fade *= edge * edge * (3 - 2 * edge)
        end
    end
    entry.fade = fade
    if fade < 0.02 then
        return false
    end
    local frame, mn, mx = computeBounds(entry, character, root)
    if not frame then
        return false
    end
    local pad = Vector3.new(cfg.padding, cfg.padding, cfg.padding)
    mn -= pad
    mx += pad
    local alpha = 1
    if cfg.smoothing > 0 then
        alpha = 1 - math.exp(-dt * (25 / (cfg.smoothing / 100 * 5)))
    end
    if entry.boundMin then
        mn = entry.boundMin:Lerp(mn, alpha)
        mx = entry.boundMax:Lerp(mx, alpha)
    end
    entry.boundMin, entry.boundMax = mn, mx
    local tint
    if cfg.visCheck then
        if now >= entry.nextVis then
            entry.nextVis = now + 0.1
            entry.visible = Library.DHSight.canSee(character)
        end
        tint = entry.visible and cfg.visColor or cfg.hidColor
    end
    if cfg.box3d then
        updateBox3D(entry, frame, mn, mx, cfg, tint)
    else
        destroyBox3D(entry)
    end
    if cfg.highlight then
        updateHighlight(entry, character, cfg)
    else
        destroyHighlight(entry)
    end
    if cfg.path then
        updatePath(entry, character, root, humanoid, cfg)
    else
        destroyTrail(entry)
    end
    if cfg.skeleton then
        local stagger = entry.stagger or 0
        if distance > 120 and entry.skFrame == espState.frame - 1 and (espState.frame + stagger) % 2 == 1 then
            local keys = ESP_SKELETON_LINES.keys
            for i = 1, #keys do
                entry.used[keys[i]] = espState.frame
            end
        else
            entry.skFrame = espState.frame
            drawSkeleton(entry, camera, character, cfg, tint)
        end
    end
    if cfg.tracer then
        drawTracer(entry, camera, character, root, frame, mn, mx, cfg, tint)
    end
    if cfg.needsRect then
        local rect = projectBounds(camera, frame, mn, mx)
        if rect then
            if cfg.box2d then
                drawBox2D(entry, rect, cfg, tint)
            end
            local extents = {}
            local healthFraction = humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth or 0
            local armorValue = getArmor(character)
            local fireValue = getFireArmor(character)
            local healthColor, armorColor
            if cfg.health.enabled then
                healthColor = drawBar(entry, "hp", rect, cfg.health, healthFraction, extents)
            end
            if cfg.armor.enabled and not (cfg.armor.hideEmpty and armorValue <= 0) then
                armorColor = drawBar(entry, "ar", rect, cfg.armor, armorValue / cfg.armor.max, extents)
            end
            if cfg.armor.enabled and cfg.armor.showFire and fireValue > 0 then
                drawBar(entry, "fa", rect, cfg.fire, fireValue / 200, extents)
            end
            if cfg.anyInfo then
                local lines = {}
                local weaponName
                if cfg.infoWeapon then
                    if now - (entry.weaponAt or -1) > 0.25 then
                        entry.weaponAt = now
                        entry.weapon = getWeaponName(character)
                    end
                    weaponName = entry.weapon
                end
                if cfg.infoName then
                    lines[#lines + 1] = { slot = "name", text = player.DisplayName, color = cfg.infoColor }
                end
                if cfg.infoWeapon then
                    lines[#lines + 1] = { slot = "weapon", text = weaponName, color = cfg.infoColor }
                end
                if cfg.infoHealth then
                    local color = cfg.infoColor
                    if cfg.infoColorize then
                        color = cfg.health.low:Lerp(cfg.health.full, math.clamp(healthFraction, 0, 1))
                    end
                    local hp = math.floor(humanoid.Health + 0.5)
                    if entry.hpValue ~= hp then
                        entry.hpValue = hp
                        entry.hpText = "HP " .. hp
                    end
                    lines[#lines + 1] = { slot = "health", text = entry.hpText, color = color }
                end
                if cfg.infoArmor then
                    local color = cfg.infoColor
                    if cfg.infoColorize then
                        color = cfg.armor.low:Lerp(cfg.armor.full, math.clamp(armorValue / cfg.armor.max, 0, 1))
                    end
                    lines[#lines + 1] = { slot = "armor", text = "AP " .. math.floor(armorValue + 0.5), color = color }
                    if fireValue > 0 then
                        lines[#lines + 1] = { slot = "fire", text = "FIRE " .. math.floor(fireValue + 0.5), color = cfg.armor.fireColor }
                    end
                end
                if cfg.infoDistance then
                    local studs = math.floor(distance + 0.5)
                    if entry.distValue ~= studs then
                        entry.distValue = studs
                        entry.distText = studs .. " studs"
                    end
                    lines[#lines + 1] = { slot = "distance", text = entry.distText, color = cfg.infoColor }
                end
                if cfg.infoRespect then
                    lines[#lines + 1] = { slot = "respect", text = "Respect " .. getRespect(player), color = cfg.infoColor }
                end
                drawInfo(entry, rect, lines, extents, cfg, distance)
            end
        end
    end
    return true
end
local function updateEsp(now, dt)
    if not Toggles.ESP_Enabled.Value then
        if espState.active then
            for _, entry in pairs(espEntries) do
                destroyEspInstances(entry)
                hideEspDrawings(entry)
            end
            espState.active = false
        end
        return
    end
    espState.active = true
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end
    espState.frame += 1
    if not espState.cfgCache or now >= espState.nextRead then
        espState.cfgCache = readEspConfig()
        espState.nextRead = now + 0.35
    end
    local cfg = espState.cfgCache
    local cameraPosition = camera.CFrame.Position
    local look = camera.CFrame.LookVector
    local showSelf = Toggles.ESP_ShowSelf.Value
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer or showSelf then
            local entry = espEntries[player]
            if not entry then
                entry = newEspEntry(player)
                espEntries[player] = entry
            end
            if entry.shownLast and (entry.dist or 0) > 150 and not (cfg.box3d or cfg.highlight or cfg.path)
                and (espState.frame + (entry.stagger or 0)) % 2 == 1 then
                for key in pairs(entry.draw) do
                    entry.used[key] = espState.frame
                end
                if entry.labelFrame then
                    entry.labelFrame = espState.frame
                end
                finalizeEspDrawings(entry)
                continue
            end
            local ok, shown = pcall(updateEspEntry, entry, camera, cameraPosition, now, dt, cfg, look)
            entry.shownLast = ok and shown == true
            if not ok then
                if now - espState.lastError > 5 then
                    espState.lastError = now
                    warn("[astral dahood] ESP error: " .. tostring(shown))
                end
                shown = false
            end
            if not shown then
                destroyEspInstances(entry)
            end
            finalizeEspDrawings(entry)
        end
    end
end
local espRemovingConnection = Players.PlayerRemoving:Connect(function(player)
    local entry = espEntries[player]
    if entry then
        destroyEspEntry(entry)
        espEntries[player] = nil
    end
end)
local ESP_RENDER_NAME = "DHCamLockEsp"
RunService:BindToRenderStep(ESP_RENDER_NAME, Enum.RenderPriority.Last.Value + 10, function(dt)
    updateEsp(os.clock(), dt)
end)
local function destroyAllEsp()
    pcall(function()
        RunService:UnbindFromRenderStep(ESP_RENDER_NAME)
    end)
    pcall(function()
        espRemovingConnection:Disconnect()
    end)
    if espGui then
        pcall(function()
            espGui:Destroy()
        end)
        espGui = nil
    end
    for player, entry in pairs(espEntries) do
        destroyEspEntry(entry)
        espEntries[player] = nil
    end
end
local function flyBlocked(character)
    if isKnocked(character) or isDead(character) then
        return true
    end
    local effects = getBodyEffects(character)
    if effects then
        local grabbed = effects:FindFirstChild("Grabbed")
        if grabbed and grabbed:IsA("ObjectValue") and grabbed.Value ~= nil then
            return true
        end
        local cuff = effects:FindFirstChild("Cuff")
        if cuff and cuff:IsA("BoolValue") and cuff.Value then
            return true
        end
    end
    return false
end
local function stopFly()
    if flyState.active and flyState.humanoid and flyState.autoRotate ~= nil then
        pcall(function()
            flyState.humanoid.AutoRotate = flyState.autoRotate
            local root = flyState.humanoid.RootPart
            local look = root.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 1e-3 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
            end
        end)
    end
    flyState.autoRotate = nil
    flyState.active = false
    flyState.velocity = Vector3.zero
    flyState.humanoid = nil
end
local function updateFly(dt)
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local camera = Workspace.CurrentCamera
    local wanted = Toggles.Fly_Enabled.Value and Library.DHKeyHeld(Options.Fly_Key) == true
    if not wanted or not humanoid or not root or not camera or humanoid.Health <= 0 then
        if flyState.active then
            stopFly()
        end
        return
    end
    if flyBlocked(character) then
        if flyState.active then
            stopFly()
        end
        return
    end
    if not flyState.active then
        flyState.active = true
        flyState.humanoid = humanoid
        flyState.velocity = root.AssemblyLinearVelocity
    end
    local typing = UserInputService:GetFocusedTextBox() ~= nil
    local function down(key)
        return not typing and UserInputService:IsKeyDown(key)
    end
    local look = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
    if not Toggles.Fly_CameraRelative.Value then
        look = Vector3.new(look.X, 0, look.Z)
        look = look.Magnitude > 1e-3 and look.Unit or Vector3.zero
    end
    right = Vector3.new(right.X, 0, right.Z)
    right = right.Magnitude > 1e-3 and right.Unit or Vector3.zero
    local horizontal = Vector3.zero
    if down(Enum.KeyCode.W) then
        horizontal += look
    end
    if down(Enum.KeyCode.S) then
        horizontal -= look
    end
    if down(Enum.KeyCode.D) then
        horizontal += right
    end
    if down(Enum.KeyCode.A) then
        horizontal -= right
    end
    local vertical = 0
    if down(Enum.KeyCode.Space) then
        vertical += 1
    end
    if down(Enum.KeyCode.Q) then
        vertical -= 1
    end
    local speed = Options.Fly_Speed.Value
    local verticalSpeed = Options.Fly_VerticalSpeed.Value
    local target = Vector3.zero
    if horizontal.Magnitude > 1e-3 then
        target += horizontal.Unit * speed
    end
    target += Vector3.new(0, vertical * verticalSpeed, 0)
    flyState.velocity = target
    root.AssemblyLinearVelocity = flyState.velocity + Vector3.new(0, Workspace.Gravity * math.min(dt, 1 / 20), 0)
    root.AssemblyAngularVelocity = Vector3.zero
    if Toggles.Fly_FaceCamera.Value and not Spin.active then
        if flyState.autoRotate == nil then
            flyState.autoRotate = humanoid.AutoRotate
        end
        humanoid.AutoRotate = false
        root.CFrame = CFrame.lookAt(root.Position, root.Position + camera.CFrame.LookVector)
    elseif flyState.autoRotate ~= nil then
        humanoid.AutoRotate = flyState.autoRotate
        flyState.autoRotate = nil
    end
end
local miscMove = {
    slowFlags = { "Reload", "GunFiring", "Attacking" },
    humanoid = nil,
    baseWalkSpeed = nil,
    jumpPower = nil,
    jumpOriginal = nil,
    lastAirJump = 0,
}
miscMove.jumpConnection = UserInputService.JumpRequest:Connect(function()
    if not Toggles.InfiniteJump.Value then
        return
    end
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    if not humanoid or humanoid.Health <= 0 or humanoid.Sit or flyBlocked(character) then
        return
    end
    if humanoid.FloorMaterial ~= Enum.Material.Air then
        return
    end
    local now = os.clock()
    if now - miscMove.lastAirJump < 0.12 then
        return
    end
    miscMove.lastAirJump = now
    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end)
local function updateMiscMovement(dt)
    if not (Toggles.NoSlowdown.Value or Toggles.NoJumpCooldown.Value or Toggles.JumpPower_Enabled.Value or Toggles.Bhop_Enabled.Value)
        and miscMove.jumpOriginal == nil
    then
        local clock = os.clock()
        if clock < (miscMove.idleUntil or 0) then
            return
        end
        miscMove.idleUntil = clock + 0.25
    end
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid ~= miscMove.humanoid then
        miscMove.humanoid = humanoid
        miscMove.baseWalkSpeed = nil
        miscMove.jumpPower = nil
    end
    if not humanoid or not root or humanoid.Health <= 0 then
        return
    end
    local blocked = flyBlocked(character)
    local jumpPower = humanoid.JumpPower
    local customJump = Toggles.JumpPower_Enabled.Value
    if customJump and not blocked then
        if miscMove.jumpOriginal == nil and jumpPower > 0 then
            miscMove.jumpOriginal = jumpPower
        end
        local wanted = Options.JumpPower_Value.Value
        if jumpPower > 0 and jumpPower ~= wanted then
            humanoid.JumpPower = wanted
        elseif jumpPower <= 0 and (Toggles.NoJumpCooldown.Value or Toggles.Bhop_Enabled.Value) and not humanoid.Sit then
            humanoid.JumpPower = wanted
        end
        miscMove.jumpPower = wanted
    else
        if miscMove.jumpOriginal ~= nil then
            if jumpPower > 0 then
                humanoid.JumpPower = miscMove.jumpOriginal
                jumpPower = miscMove.jumpOriginal
            end
            miscMove.jumpOriginal = nil
        end
        if jumpPower > 0 then
            miscMove.jumpPower = jumpPower
        elseif (Toggles.NoJumpCooldown.Value or Toggles.Bhop_Enabled.Value) and miscMove.jumpPower and not blocked and not humanoid.Sit then
            humanoid.JumpPower = miscMove.jumpPower
        end
    end
    local effects = getBodyEffects(character)
    local movementFolder = effects and effects:FindFirstChild("Movement")
    local walkSpeed = humanoid.WalkSpeed
    local slowing = false
    if movementFolder and #movementFolder:GetChildren() > 0 then
        slowing = true
    end
    if effects then
        for _, name in ipairs(miscMove.slowFlags) do
            local flag = getBodyValue(character, name)
            if flag and flag:IsA("BoolValue") and flag.Value then
                slowing = true
            end
        end
    end
    if not slowing and walkSpeed > 0 and movement.originalWalkSpeed == nil then
        miscMove.baseWalkSpeed = walkSpeed
    end
    if not Toggles.NoSlowdown.Value or blocked or flyState.active or movement.originalWalkSpeed ~= nil then
        return
    end
    if Toggles.Natural_Enabled.Value then
        return
    end
    local base = miscMove.baseWalkSpeed
    if not slowing or not base or walkSpeed <= 0 or walkSpeed >= base then
        return
    end
    if movementFolder then
        for _, child in ipairs(movementFolder:GetChildren()) do
            local name = child.Name:lower()
            if name:find("stun") or name:find("freeze") or name:find("nowalk") or name:find("ragdoll") then
                return
            end
        end
    end
    humanoid.WalkSpeed = base
end
miscMove.bhopSpeed = 0
miscMove.lastHop = 0
miscMove.airVel = nil
function miscMove.hop(dt)
    if not (Toggles.Bhop_Enabled.Value or Toggles.AirStrafe_Enabled.Value) then
        miscMove.airVel = nil
        miscMove.bhopSpeed = 0
        return
    end
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 or humanoid.Sit or humanoid.PlatformStand then
        miscMove.airVel = nil
        return
    end
    if flyState.active or flyBlocked(character) then
        miscMove.airVel = nil
        return
    end
    local now = os.clock()
    local move = humanoid.MoveDirection
    local flat = Vector3.new(move.X, 0, move.Z)
    local airborne = humanoid.FloorMaterial == Enum.Material.Air
    local bhop = Toggles.Bhop_Enabled.Value
    local strafe = Toggles.AirStrafe_Enabled.Value
    if bhop then
        local holding = Library.DHKeyHeld(Options.Bhop_Key) == true and UserInputService:GetFocusedTextBox() == nil
        if now - miscMove.lastHop > 0.6 then
            miscMove.bhopSpeed = 0
        end
        if holding and not airborne and now - miscMove.lastHop > 0.08 then
            miscMove.lastHop = now
            if humanoid.JumpPower <= 0 and miscMove.jumpPower then
                humanoid.JumpPower = miscMove.jumpPower
            end
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            local gain = Options.Bhop_Gain.Value
            if gain > 0 and flat.Magnitude > 0.05 then
                local base = math.max(humanoid.WalkSpeed, 1)
                miscMove.bhopSpeed = math.min(math.max(miscMove.bhopSpeed, base) + gain, Options.Bhop_MaxSpeed.Value)
                miscMove.airVel = flat.Unit * miscMove.bhopSpeed
            else
                miscMove.bhopSpeed = 0
                miscMove.airVel = nil
            end
        end
    else
        miscMove.bhopSpeed = 0
    end
    if not airborne then
        if now - miscMove.lastHop > 0.15 then
            miscMove.airVel = nil
        end
        return
    end
    if not strafe and not (bhop and miscMove.airVel) then
        miscMove.airVel = nil
        return
    end
    local velocity = root.AssemblyLinearVelocity
    local actual = Vector3.new(velocity.X, 0, velocity.Z)
    local vel = miscMove.airVel or actual
    if strafe and flat.Magnitude <= 0.05 then
        local brake = Options.AirStrafe_Brake.Value
        if brake > 0 then
            vel = vel:Lerp(actual, math.clamp(brake * dt, 0, 1))
        end
    elseif strafe then
        local dir = flat.Unit
        local control = Options.AirStrafe_Control.Value
        local speed = vel.Magnitude
        if control > 0 and speed > 0.5 then
            local steered = vel:Lerp(dir * speed, math.clamp(control * dt, 0, 1))
            if steered.Magnitude > 0.01 then
                vel = steered.Unit * speed
            end
        end
        local add = math.clamp(Options.AirStrafe_Speed.Value - vel:Dot(dir), 0, Options.AirStrafe_Accel.Value * dt)
        if add > 0 then
            vel += dir * add
            local cap = Options.AirStrafe_MaxSpeed.Value
            if vel.Magnitude > cap then
                vel = vel.Unit * cap
            end
        end
    end
    miscMove.airVel = vel
    local extra = vel - actual
    if extra.Magnitude > 0.05 then
        local newPosition = antiClipStep(character, humanoid, root, root.Position + extra * dt)
        root.CFrame = root.CFrame.Rotation + newPosition
    end
end
function Spin.stopCrouch()
    if Spin.track then
        pcall(function()
            Spin.track:Stop(0.15)
            Spin.track:Destroy()
        end)
        Spin.track = nil
    end
end
function Spin.release()
    Spin.stopCrouch()
    if Spin.humanoid and Spin.originalAutoRotate ~= nil then
        pcall(function()
            Spin.humanoid.AutoRotate = Spin.originalAutoRotate
        end)
    end
    Spin.originalAutoRotate = nil
    Spin.humanoid = nil
    Spin.active = false
end
Spin.suppress = 0
function Spin.suppressed()
    return Spin.suppress > 0
end
function Spin.savedAutoRotate(humanoid, asker)
    if flyState.autoRotate ~= nil then
        return flyState.autoRotate
    end
    if asker ~= "spin" and Spin.active and Spin.originalAutoRotate ~= nil then
        return Spin.originalAutoRotate
    end
    if asker ~= "movement" and movement.originalAutoRotate ~= nil then
        return movement.originalAutoRotate
    end
    if Spin.jitter and Spin.jitter.autoRotateSet then
        return true
    end
    return humanoid.AutoRotate
end
function Spin.update(dt)
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local wanted = Toggles.SpinBot_Enabled.Value
        and not Spin.suppressed()
        and (Options.SpinBot_Key.Mode == "Always" or Library.DHKeyHeld(Options.SpinBot_Key) == true)
        and humanoid ~= nil
        and root ~= nil
        and humanoid.Health > 0
        and not humanoid.Sit
        and not isKnocked(character)
        and not isDead(character)
    if Spin.humanoid ~= nil and Spin.humanoid ~= humanoid then
        Spin.release()
    end
    if not wanted then
        if Spin.active then
            Spin.release()
        end
        return
    end
    if not Spin.active then
        Spin.active = true
        Spin.humanoid = humanoid
        Spin.originalAutoRotate = Spin.savedAutoRotate(humanoid, "spin")
    end
    if humanoid.AutoRotate then
        humanoid.AutoRotate = false
    end
    if Toggles.SpinBot_Crouch.Value then
        if not Spin.track then
            local animator = humanoid:FindFirstChildOfClass("Animator")
            local folder = game:GetService("ReplicatedStorage"):FindFirstChild("ClientAnimations")
            local anim = folder and folder:FindFirstChild("Crouching")
            if animator and anim and anim:IsA("Animation") then
                local ok, track = pcall(function()
                    return animator:LoadAnimation(anim)
                end)
                if ok and track then
                    track.Looped = true
                    track.Priority = Enum.AnimationPriority.Action
                    track:Play(0.15)
                    Spin.track = track
                end
            end
        end
    else
        Spin.stopCrouch()
    end
    local angle = math.rad(Options.SpinBot_Speed.Value) * dt
    root.CFrame = root.CFrame * CFrame.Angles(0, angle, 0)
end
Spin.jitter = { offset = 0, timer = 0, sign = 1, root = nil, floorY = 0, holdY = 0, floorMode = false, floorUp = nil, groups = {}, autoRotateSet = false }
Spin.jitterUserSettings = UserSettings():GetService("UserGameSettings")
function Spin.jitterLocked()
    local ok, rotation = pcall(function()
        return Spin.jitterUserSettings.RotationType
    end)
    return ok and rotation == Enum.RotationType.CameraRelative
end
function Spin.jitterWrap(angle)
    while angle > math.pi do
        angle -= 2 * math.pi
    end
    while angle < -math.pi do
        angle += 2 * math.pi
    end
    return angle
end
function Spin.jitterAutoRotateRestore(humanoid)
    local J = Spin.jitter
    if not J.autoRotateSet then
        return
    end
    J.autoRotateSet = false
    if humanoid and humanoid.Parent and not humanoid.AutoRotate and not Spin.active and flyState.autoRotate == nil
        and movement.originalAutoRotate == nil then
        humanoid.AutoRotate = true
    end
end
function Spin.floorRestore(root)
    local J = Spin.jitter
    if J.floorY ~= 0 and root and root.Parent then
        pcall(function()
            local position = root.Position
            root.CFrame = CFrame.new(position.X, J.holdY, position.Z) * root.CFrame.Rotation
            root.AssemblyLinearVelocity = Vector3.zero
        end)
    end
    J.floorY = 0
    J.air = false
    J.vy = 0
    J.lastPos = nil
    for part, group in pairs(J.groups) do
        pcall(function()
            part.CollisionGroup = group
        end)
        J.groups[part] = nil
    end
end
Spin.floorParams = RaycastParams.new()
Spin.floorParams.FilterType = Enum.RaycastFilterType.Exclude
Spin.floorParams.RespectCanCollide = true
function Spin.floorUpdate(dt, character, humanoid, root)
    local J = Spin.jitter
    local position = root.Position
    local wasDown = J.floorY ~= 0
    local owned = wasDown or J.air
    if owned and J.lastPos then
        local moved = position - J.lastPos
        local allowed = math.max(4, math.abs(J.vy or 0) * dt * 2 + 2)
        if Vector3.new(moved.X, 0, moved.Z).Magnitude > 25 or math.abs(moved.Y) > allowed then
            owned = false
            wasDown = false
            J.air = false
            J.vy = 0
        end
    end
    local y = owned and J.holdY or position.Y
    local standOffset = humanoid.HipHeight + root.Size.Y / 2
    J.timer += dt
    if J.timer >= 1 / math.max(Options.Jitter_Rate.Value, 1) or J.floorUp == nil then
        J.timer = 0
        local shooting = false
        local tool = character:FindFirstChildOfClass("Tool")
        if tool and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            shooting = true
        end
        local chance = (shooting and Options.Jitter_FloorShootChance.Value or Options.Jitter_FloorChance.Value) / 100
        J.floorUp = math.random() < chance
    end
    local down = not J.floorUp
    local floorParams = Spin.floorParams
    floorParams.FilterDescendantsInstances = { character, Workspace.CurrentCamera }
    local reach = 14 + (J.air and math.max(-(J.vy or 0) * dt, 0) or 0)
    local result = Workspace:Raycast(Vector3.new(position.X, y + 2, position.Z), Vector3.new(0, -reach, 0), floorParams)
    local groundY = result and (result.Position.Y + standOffset) or nil
    local jumpKey = humanoid.Jump
        or (UserInputService:IsKeyDown(Enum.KeyCode.Space) and UserInputService:GetFocusedTextBox() == nil)
    if not owned and not down then
        J.vy = root.AssemblyLinearVelocity.Y
        J.air = groundY == nil or y - groundY > 1.5
    elseif J.air then
        J.vy = math.max((J.vy or 0) - Workspace.Gravity * dt, -250)
        y += J.vy * dt
        if groundY and J.vy <= 0 and y <= groundY then
            y = groundY
            J.vy = 0
            J.air = false
        end
    elseif groundY == nil or y - groundY > 1.5 then
        J.air = true
        J.vy = 0
    else
        y = groundY
    end
    if not J.air and jumpKey and groundY and y - groundY <= 1.5 then
        local power = humanoid.UseJumpPower and humanoid.JumpPower or math.sqrt(2 * Workspace.Gravity * humanoid.JumpHeight)
        if power < 1 then
            power = 50
        end
        J.vy = math.min(power, 120)
        J.air = true
        y = groundY + J.vy * dt
    end
    local floorLimit = Workspace.FallenPartsDestroyHeight + 25
    if y < floorLimit then
        y = floorLimit
        J.vy = 0
        J.air = false
    end
    if not down then
        for part, group in pairs(J.groups) do
            pcall(function()
                part.CollisionGroup = group
            end)
            J.groups[part] = nil
        end
        if owned or J.air then
            local velocity = root.AssemblyLinearVelocity
            root.CFrame = CFrame.new(position.X, y, position.Z) * root.CFrame.Rotation
            root.AssemblyLinearVelocity = Vector3.new(velocity.X, J.air and J.vy or 0, velocity.Z)
        end
        J.floorY = 0
        J.holdY = y
        J.lastPos = root.Position
        return
    end
    local now = os.clock()
    if next(J.groups) == nil or now - (J.groupsAt or 0) > 0.5 then
        J.groupsAt = now
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and J.groups[part] == nil and part.CollisionGroup ~= "AntiCollide" then
                J.groups[part] = part.CollisionGroup
                pcall(function()
                    part.CollisionGroup = "AntiCollide"
                end)
            end
        end
    end
    J.floorY = -Options.Jitter_FloorDepth.Value
    J.holdY = y
    local bodyY = math.min(y, groundY or y) + J.floorY
    root.CFrame = CFrame.new(position.X, bodyY, position.Z) * root.CFrame.Rotation
    local velocity = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(velocity.X, 0, velocity.Z)
    J.lastPos = root.Position
end
function Spin.jitterRelease()
    local J = Spin.jitter
    Spin.floorRestore(J.root)
    Spin.jitterAutoRotateRestore(J.root and J.root.Parent and getHumanoid(J.root.Parent) or nil)
    if J.offset ~= 0 and J.root and J.root.Parent then
        pcall(function()
            J.root.CFrame = J.root.CFrame * CFrame.Angles(0, -J.offset, 0)
        end)
    end
    J.offset = 0
    J.timer = 0
    J.root = nil
    J.floorMode = false
    Spin.jitterActive = false
end
function Spin.jitterUpdate(dt)
    local J = Spin.jitter
    if Spin.voidActive then
        return
    end
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local wanted = Toggles.Jitter_Enabled.Value
        and not Spin.suppressed()
        and (Options.Jitter_Key.Mode == "Always" or Library.DHKeyHeld(Options.Jitter_Key) == true)
        and humanoid ~= nil
        and root ~= nil
        and humanoid.Health > 0
        and not humanoid.Sit
        and not isKnocked(character)
        and not isDead(character)
    if J.root and J.root ~= root then
        J.offset = 0
        J.autoRotateSet = false
        J.floorY = 0
        J.floorUp = nil
        J.air = false
        J.vy = 0
        J.lastPos = nil
        J.groups = {}
        J.root = nil
    end
    if not wanted then
        if Spin.jitterActive then
            Spin.jitterRelease()
        end
        return
    end
    Spin.jitterActive = true
    J.root = root
    local style = Options.Jitter_Style.Value
    J.floorMode = style == "Floor"
    if style == "Floor" then
        Spin.jitterAutoRotateRestore(humanoid)
        if J.offset ~= 0 then
            root.CFrame = root.CFrame * CFrame.Angles(0, -J.offset, 0)
            J.offset = 0
        end
        Spin.floorUpdate(dt, character, humanoid, root)
        return
    elseif J.floorY ~= 0 or next(J.groups) ~= nil then
        Spin.floorRestore(root)
        J.floorUp = nil
    end
    local angle = math.rad(Options.Jitter_Angle.Value)
    local rate = Options.Jitter_Rate.Value
    local target = J.offset
    if style == "Smooth" then
        target = math.sin(os.clock() * rate * math.pi * 2) * angle
    else
        J.timer += dt
        if J.timer >= 1 / rate then
            J.timer = 0
            if style == "Random" then
                target = (math.random() * 2 - 1) * angle
            else
                J.sign = -J.sign
                target = J.sign * angle
            end
        end
    end
    local camera = Workspace.CurrentCamera
    local look = camera and camera.CFrame.LookVector
    if look and Spin.jitterLocked() and Vector3.new(look.X, 0, look.Z).Magnitude > 0.01 then
        if humanoid.AutoRotate then
            humanoid.AutoRotate = false
            J.autoRotateSet = true
        end
        local current = math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z)
        local wanted = math.atan2(-look.X, -look.Z) + target
        local turn = Spin.jitterWrap(wanted - current)
        if math.abs(turn) > 1e-4 then
            root.CFrame = root.CFrame * CFrame.Angles(0, turn, 0)
        end
        J.offset = target
        return
    end
    Spin.jitterAutoRotateRestore(humanoid)
    if target ~= J.offset then
        root.CFrame = root.CFrame * CFrame.Angles(0, target - J.offset, 0)
        J.offset = target
    end
end
Spin.anim = { tracks = {}, key = nil, humanoid = nil, cycleClock = 0 }
Spin.animSet = {}
function Spin.animRelease()
    local A = Spin.anim
    for _, track in ipairs(A.tracks) do
        Spin.animSet[track] = nil
        pcall(function()
            track:Stop(0)
            track:Destroy()
        end)
    end
    A.tracks = {}
    A.key = nil
    A.humanoid = nil
    Spin.animActive = false
end
function Spin.animUpdate(dt)
    local A = Spin.anim
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    local wanted = Toggles.AntiAnim_Enabled.Value
        and not Spin.suppressed()
        and (Options.AntiAnim_Key.Mode == "Always" or Library.DHKeyHeld(Options.AntiAnim_Key) == true)
        and humanoid ~= nil
        and animator ~= nil
        and humanoid.Health > 0
    if A.humanoid and A.humanoid ~= humanoid then
        Spin.animRelease()
    end
    if not wanted then
        if Spin.animActive then
            Spin.animRelease()
        end
        return
    end
    local preset = Library.AntiAnimResolve()
    if not preset then
        if Spin.animActive then
            Spin.animRelease()
        end
        return
    end
    local speed = Options.AntiAnim_Speed.Value
    if A.key ~= preset.name then
        for _, track in ipairs(A.tracks) do
            Spin.animSet[track] = nil
            pcall(function()
                track:Stop(0)
                track:Destroy()
            end)
        end
        A.tracks = {}
        for _, id in ipairs(preset.ids) do
            local animation = Instance.new("Animation")
            animation.AnimationId = id
            local ok, track = pcall(function()
                return animator:LoadAnimation(animation)
            end)
            if ok and track then
                track.Looped = true
                track.Priority = Enum.AnimationPriority.Action4
                table.insert(A.tracks, track)
                Spin.animSet[track] = true
            end
        end
        A.key = preset.name
        A.humanoid = humanoid
    end
    Spin.animActive = true
    A.cycleClock += dt * speed * 4
    local cycleIndex = (#A.tracks > 0) and (math.floor(A.cycleClock) % #A.tracks) + 1 or 1
    for index, track in ipairs(A.tracks) do
        local weight = 1
        if preset.cycle then
            weight = (index == cycleIndex) and 1 or 0.001
        end
        if not track.IsPlaying then
            track:Play(0, weight, speed)
        else
            if track.Speed ~= speed then
                track:AdjustSpeed(speed)
            end
            if track.WeightTarget ~= weight then
                track:AdjustWeight(weight, 0)
            end
        end
        if track.Priority ~= Enum.AnimationPriority.Action4 then
            track.Priority = Enum.AnimationPriority.Action4
        end
    end
end
;(function()
    local R = Spin.replicate
    local POSE_NAME = "DHReplicatePose"
    local DRAW_NAME = "DHReplicateDraw"
    R.character = nil
    R.yaw = nil
    R.tracks = {}
    local facing
    R.dirtyAt = nil
    R.connections = {}
    R.active = false
    local dot = Drawing.new("Circle")
    dot.Filled = true
    dot.NumSides = 24
    dot.Visible = false
    local outline = Drawing.new("Circle")
    outline.Filled = false
    outline.NumSides = 24
    outline.Thickness = 1
    outline.Color = Color3.new(0, 0, 0)
    outline.Visible = false
    local tracer = Drawing.new("Line")
    tracer.Visible = false
    local function hideMarkers()
        dot.Visible = false
        outline.Visible = false
        tracer.Visible = false
    end
    local chams = Instance.new("Highlight")
    chams.Name = "DHRealChams"
    chams.Enabled = false
    local hiddenReal = {}
    local hiddenScanAt = 0
    local function showRealParts()
        for part in pairs(hiddenReal) do
            pcall(function()
                part.LocalTransparencyModifier = 0
            end)
            hiddenReal[part] = nil
        end
    end
    local CHAMS_BODY = 0.99
    local function updateRealLook()
        local character = LocalPlayer.Character
        local style = Options.Replicate_RealStyle.Value
        local standingIn = R.active and R.clone ~= nil and character ~= nil
        local useChams = standingIn and style == "Chams" and not Spin.arAway
        if useChams then
            local camera = Workspace.CurrentCamera
            if camera and chams.Parent ~= camera then
                chams.Parent = camera
            end
            if chams.Adornee ~= character then
                chams.Adornee = character
            end
            chams.FillColor = Options.Replicate_ChamsFill.Value
            chams.OutlineColor = Options.Replicate_ChamsOutline.Value
            chams.FillTransparency = Options.Replicate_ChamsFillT.Value
            chams.OutlineTransparency = 0
            chams.DepthMode = Toggles.Replicate_ChamsWalls.Value and Enum.HighlightDepthMode.AlwaysOnTop
                or Enum.HighlightDepthMode.Occluded
            chams.Enabled = true
        elseif chams.Enabled then
            chams.Enabled = false
            chams.Adornee = nil
        end
        local bodyFade = nil
        if standingIn then
            if style == "Hidden" then
                bodyFade = 1
            elseif style == "Chams" then
                bodyFade = CHAMS_BODY
            end
        end
        if bodyFade then
            local now = os.clock()
            if now >= hiddenScanAt then
                hiddenScanAt = now + 0.3
                for _, part in ipairs(character:GetDescendants()) do
                    if (part:IsA("BasePart") or part:IsA("Decal")) and not hiddenReal[part] then
                        hiddenReal[part] = true
                    end
                end
            end
            for part in pairs(hiddenReal) do
                if part.Parent and part.LocalTransparencyModifier ~= bodyFade then
                    part.LocalTransparencyModifier = bodyFade
                end
            end
        elseif next(hiddenReal) then
            showRealParts()
        end
    end
    R.pos = nil
    R.vy = 0
    R.grounded = true
    R.virtual = nil
    R.blendFrom = nil
    R.blendT = 0
    R.loco = { tracks = {}, kind = nil, ids = nil }
    local DEFAULT_LOCO = {
        idle = "rbxassetid://180435571",
        walk = "rbxassetid://180426354",
        jump = "rbxassetid://125750702",
        fall = "rbxassetid://180436148",
    }
    local function locoIds(character)
        local animate = character and character:FindFirstChild("Animate")
        local function id(folderName, childName)
            local folder = animate and animate:FindFirstChild(folderName)
            local anim = folder and (folder:FindFirstChild(childName) or folder:FindFirstChildOfClass("Animation"))
            if anim and anim:IsA("Animation") and anim.AnimationId ~= "" then
                return anim.AnimationId
            end
            return nil
        end
        return {
            idle = id("idle", "Animation1") or DEFAULT_LOCO.idle,
            walk = id("run", "RunAnim") or id("walk", "WalkAnim") or DEFAULT_LOCO.walk,
            jump = id("jump", "JumpAnim") or DEFAULT_LOCO.jump,
            fall = id("fall", "FallAnim") or DEFAULT_LOCO.fall,
        }
    end
    local function stopLoco()
        for kind, track in pairs(R.loco.tracks) do
            pcall(function()
                track:Stop(0)
                track:Destroy()
            end)
            R.loco.tracks[kind] = nil
        end
        R.loco.kind = nil
    end
    local function driveLocomotion(speed, grounded, vy)
        local animator = R.humanoid and R.humanoid:FindFirstChildOfClass("Animator")
        if not animator then
            return
        end
        local L = R.loco
        if not L.ids then
            L.ids = locoIds(R.character)
        end
        local kind
        if not grounded then
            kind = vy > 0 and "jump" or "fall"
        else
            kind = speed > 1 and "walk" or "idle"
        end
        if L.kind ~= kind then
            local old = L.tracks[L.kind]
            if old then
                old:Stop(0.15)
            end
            local track = L.tracks[kind]
            if not track then
                local animation = Instance.new("Animation")
                animation.AnimationId = L.ids[kind]
                local ok, loaded = pcall(function()
                    return animator:LoadAnimation(animation)
                end)
                if ok and loaded then
                    loaded.Looped = kind ~= "jump"
                    loaded.Priority = kind == "idle" and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement
                    L.tracks[kind] = loaded
                    track = loaded
                end
            end
            if track then
                track:Play(0.15)
            end
            L.kind = kind
        end
        local current = L.tracks[L.kind]
        if current and L.kind == "walk" then
            current:AdjustSpeed(math.clamp(speed / 14.5, 0.3, 3))
        end
    end
    local function stepVirtual(dt, character, humanoid, flat)
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local height = rootPart and (rootPart.Size.Y / 2 + (humanoid.RigType == Enum.HumanoidRigType.R15 and humanoid.HipHeight or 2)) or 3
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { character, R.clone, Workspace.CurrentCamera }
        params.RespectCanCollide = true
        local walk = humanoid.WalkSpeed
        if walk < 1 or walk > 60 then
            walk = 16
        end
        local delta = flat.Magnitude > 1 and flat.Unit * walk * dt or flat * walk * dt
        local pos = R.pos
        if delta.Magnitude > 1e-4 then
            local dir = delta.Unit
            for _ = 1, 2 do
                local blocked
                for _, drop in ipairs({ 0, height - 1.2 }) do
                    local hit = Workspace:Raycast(pos - Vector3.new(0, drop, 0), dir * (delta.Magnitude + 1.1), params)
                    if hit and hit.Normal.Y < 0.7 then
                        blocked = hit
                        break
                    end
                end
                if not blocked then
                    break
                end
                local n = Vector3.new(blocked.Normal.X, 0, blocked.Normal.Z)
                if n.Magnitude < 1e-3 then
                    delta = Vector3.zero
                    break
                end
                n = n.Unit
                delta = delta - n * delta:Dot(n)
                if delta.Magnitude < 1e-4 then
                    break
                end
                dir = delta.Unit
            end
            pos += delta
        end
        local jumpKey = UserInputService:IsKeyDown(Enum.KeyCode.Space) and UserInputService:GetFocusedTextBox() == nil
        if jumpKey and R.grounded then
            local power = humanoid.UseJumpPower and humanoid.JumpPower or math.sqrt(2 * Workspace.Gravity * humanoid.JumpHeight)
            if power < 1 then
                power = 50
            end
            R.vy = math.min(power, 120)
            R.grounded = false
        end
        if not R.grounded then
            R.vy -= Workspace.Gravity * dt
        end
        local newY = pos.Y + (R.grounded and 0 or R.vy * dt)
        local hit = Workspace:Raycast(
            Vector3.new(pos.X, pos.Y + 1, pos.Z),
            Vector3.new(0, -(height + 1 + math.max(-R.vy * dt, 0) + (R.grounded and 2.5 or 0.2)), 0),
            params
        )
        if hit and (R.grounded or R.vy <= 0) and hit.Position.Y + height >= newY - 0.05 then
            pos = Vector3.new(pos.X, hit.Position.Y + height, pos.Z)
            R.vy = 0
            R.grounded = true
        else
            pos = Vector3.new(pos.X, newY, pos.Z)
            R.grounded = false
        end
        local floorLimit = Workspace.FallenPartsDestroyHeight + 25
        if pos.Y < floorLimit then
            pos = Vector3.new(pos.X, floorLimit, pos.Z)
            R.vy = 0
        end
        R.pos = pos
    end
    local UserGameSettings = UserSettings():GetService("UserGameSettings")
    local lastFire = 0
    local aimParams = RaycastParams.new()
    aimParams.FilterType = Enum.RaycastFilterType.Exclude
    local function flatYaw(v)
        return math.atan2(-v.X, -v.Z)
    end
    local function cameraLocked(camera)
        if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
            return true
        end
        local ok, rotation = pcall(function()
            return UserGameSettings.RotationType
        end)
        if ok and rotation == Enum.RotationType.CameraRelative then
            return true
        end
        return (camera.CFrame.Position - camera.Focus.Position).Magnitude < 1.5
    end
    local function aimYaw(character, camera, from)
        local tool = character:FindFirstChildOfClass("Tool")
        if not tool or not tool:FindFirstChild("Ammo") then
            return nil
        end
        local now = os.clock()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            and UserInputService:GetFocusedTextBox() == nil then
            lastFire = now
        end
        if now - lastFire > 0.6 then
            return nil
        end
        local mouse = UserInputService:GetMouseLocation()
        local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
        aimParams.FilterDescendantsInstances = { character, R.clone, camera }
        local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, aimParams)
        local point = hit and hit.Position or (ray.Origin + ray.Direction * 1000)
        local offset = point - from
        if Vector3.new(offset.X, 0, offset.Z).Magnitude < 0.5 then
            return nil
        end
        return flatYaw(offset)
    end
    facing = function(character, root, camera, flat, detached, driven)
        if not Spin.active and not detached and not Spin.arAway then
            local yaw = flatYaw(root.CFrame.LookVector)
            if Spin.jitterActive and not Spin.jitter.floorMode then
                yaw -= Spin.jitter.offset
            end
            return yaw, 40
        end
        local from = R.pos or root.Position
        local aim = aimYaw(character, camera, from)
        if aim then
            return aim, 30
        end
        if cameraLocked(camera) then
            return flatYaw(camera.CFrame.LookVector), 40
        end
        if flat.Magnitude > 0.05 then
            return flatYaw(flat), driven and 22 or 14
        end
        return nil, 0
    end
    local function syncReal()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if root and humanoid and humanoid.Health > 0 and R.pos and (root.Position - R.pos).Magnitude > 3 then
            root.CFrame = CFrame.new(R.pos) * CFrame.Angles(0, R.yaw or 0, 0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
    local function featureSelected()
        local selected = Options.Replicate_Features.Value
        if type(selected) ~= "table" then
            return false
        end
        return (selected["Spin-Bot"] == true and Spin.active == true)
            or (selected["Jitter"] == true and Spin.jitterActive == true)
            or (selected["Animations"] == true and Spin.animActive == true)
            or (selected["Target > Actions"] == true and Spin.combat ~= nil and Spin.combat.isActive("Target"))
            or (selected["Rage > Target Selection"] == true and Spin.combat ~= nil and Spin.combat.isActive("Rage"))
            or (selected["Anti > Anti Ragebot"] == true and Spin.antirage ~= nil and Spin.antirage.evading == true)
    end
    local function clearTracks()
        stopLoco()
        for realTrack, track in pairs(R.tracks) do
            pcall(function()
                track:Stop(0)
                track:Destroy()
            end)
            R.tracks[realTrack] = nil
        end
    end
    local function disconnectAll()
        for _, connection in ipairs(R.connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        R.connections = {}
    end
    local function destroyClone()
        clearTracks()
        if R.clone then
            pcall(function()
                R.clone:Destroy()
            end)
        end
        R.clone = nil
        R.humanoid = nil
    end
    local function watchCharacter(character)
        disconnectAll()
        R.character = character
        local function dirty(child)
            if child:IsA("Tool") or child:IsA("Accessory") or child:IsA("Clothing")
                or child:IsA("BodyColors") or child:IsA("ShirtGraphic") then
                R.dirtyAt = os.clock()
            end
        end
        table.insert(R.connections, character.ChildAdded:Connect(dirty))
        table.insert(R.connections, character.ChildRemoved:Connect(dirty))
    end
    local function buildClone(character)
        local ownVisuals = characterVisuals[character]
        if ownVisuals then
            restoreVisualState(ownVisuals)
        end
        restoreVisualState(weaponVisual.state)
        weaponVisual.tool = nil
        local archivable = character.Archivable
        character.Archivable = true
        local ok, copy = pcall(function()
            return character:Clone()
        end)
        character.Archivable = archivable
        if not ok or not copy then
            return false
        end
        local humanoid = copy:FindFirstChildOfClass("Humanoid")
        local root = copy:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root then
            copy:Destroy()
            return false
        end
        for _, inst in ipairs(copy:GetDescendants()) do
            if inst:IsA("BaseScript") or inst:IsA("Sound") or inst:IsA("BillboardGui")
                or inst:IsA("ForceField") or inst:IsA("Highlight") or inst:IsA("ProximityPrompt")
                or inst:IsA("ClickDetector") then
                pcall(function()
                    inst:Destroy()
                end)
            end
        end
        for _, inst in ipairs(copy:GetDescendants()) do
            if inst:IsA("BasePart") then
                inst.Anchored = inst == root
                inst.CanCollide = false
                inst.CanQuery = false
                inst.CanTouch = false
                inst.Massless = true
                inst.LocalTransparencyModifier = 0
                pcall(function()
                    inst.CollisionGroup = "AntiCollide"
                end)
            end
        end
        copy.Name = "ReplicatedCharacter"
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        humanoid.BreakJointsOnDeath = false
        pcall(function()
            humanoid.EvaluateStateMachine = false
        end)
        humanoid.Health = humanoid.MaxHealth
        local camera = Workspace.CurrentCamera
        copy.Parent = camera or Workspace
        R.clone = copy
        R.humanoid = humanoid
        return true
    end
    local function mirrorAnimations(realHumanoid, cloneHumanoid, driven)
        local realAnimator = realHumanoid:FindFirstChildOfClass("Animator")
        local cloneAnimator = cloneHumanoid:FindFirstChildOfClass("Animator")
        if not realAnimator or not cloneAnimator then
            return
        end
        local seen = {}
        for _, realTrack in ipairs(realAnimator:GetPlayingAnimationTracks()) do
            local animation = realTrack.Animation
            local skip = false
            if Spin.jitter.floorMode and animation then
                local id = animation.AnimationId
                skip = id:find("507767968", 1, true) ~= nil or id:find("507765000", 1, true) ~= nil
                    or id:find("180436148", 1, true) ~= nil or id:find("125750702", 1, true) ~= nil
            end
            if driven and realTrack.Priority.Value < Enum.AnimationPriority.Action.Value then
                skip = true
            end
            if animation and animation.AnimationId ~= "" and realTrack ~= Spin.track and not Spin.animSet[realTrack] and not skip then
                seen[realTrack] = true
                local track = R.tracks[realTrack]
                if not track then
                    local ok, loaded = pcall(function()
                        return cloneAnimator:LoadAnimation(animation)
                    end)
                    if ok and loaded then
                        loaded.Priority = realTrack.Priority
                        loaded.Looped = realTrack.Looped
                        loaded:Play(0, math.max(realTrack.WeightCurrent, 0.001), realTrack.Speed)
                        pcall(function()
                            loaded.TimePosition = realTrack.TimePosition
                        end)
                        R.tracks[realTrack] = loaded
                    end
                else
                    track:AdjustSpeed(realTrack.Speed)
                    track:AdjustWeight(math.max(realTrack.WeightCurrent, 0.001), 0)
                    if realTrack.Length > 0 and math.abs(track.TimePosition - realTrack.TimePosition) > 0.2 then
                        pcall(function()
                            track.TimePosition = realTrack.TimePosition
                        end)
                    end
                end
            end
        end
        for realTrack, track in pairs(R.tracks) do
            if not seen[realTrack] then
                pcall(function()
                    track:Stop(0.1)
                    track:Destroy()
                end)
                R.tracks[realTrack] = nil
            end
        end
    end
    local function deactivate()
        if not R.active and not R.clone then
            return
        end
        R.active = false
        hideMarkers()
        if R.virtual == "action" and Toggles.Replicate_Enabled.Value then
            pcall(syncReal)
        elseif R.yaw and not Spin.arAway and not Spin.active then
            pcall(function()
                local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, R.yaw, 0)
                end
            end)
        end
        R.virtual = nil
        R.pos = nil
        R.vy = 0
        R.blendFrom = nil
        local camera = Workspace.CurrentCamera
        local character = LocalPlayer.Character
        local realHumanoid = character and character:FindFirstChildOfClass("Humanoid")
        if camera and realHumanoid and R.humanoid and camera.CameraSubject == R.humanoid then
            camera.CameraSubject = realHumanoid
        end
        destroyClone()
        disconnectAll()
        R.character = nil
        R.yaw = nil
    end
    local function poseStep(dt)
        local character = LocalPlayer.Character
        local humanoid = getHumanoid(character)
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local camera = Workspace.CurrentCamera
        local wanted = Toggles.Replicate_Enabled.Value
            and featureSelected()
            and humanoid ~= nil
            and root ~= nil
            and camera ~= nil
            and humanoid.Health > 0
        if not wanted then
            deactivate()
            return
        end
        if R.character ~= character then
            destroyClone()
            watchCharacter(character)
        end
        if R.clone and not R.clone.Parent then
            destroyClone()
        end
        if R.clone and R.dirtyAt and os.clock() - R.dirtyAt > 0.15 then
            R.dirtyAt = nil
            destroyClone()
        end
        if not R.clone then
            if not buildClone(character) then
                return
            end
        end
        R.active = true
        local move = humanoid.MoveDirection
        local flat = Vector3.new(move.X, 0, move.Z)
        local detached = Spin.voidFake ~= nil or Spin.actionAnchor ~= nil
        local floorMode = not detached and Spin.jitterActive == true and Spin.jitter.floorMode == true
        local driven = detached or floorMode
        local previous = R.pos
        local targetYaw, rate = facing(character, root, camera, flat, detached, driven)
        if not R.yaw then
            local look = root.CFrame.LookVector
            R.yaw = targetYaw or math.atan2(-look.X, -look.Z)
        end
        if targetYaw then
            local diff = (targetYaw - R.yaw + math.pi) % (2 * math.pi) - math.pi
            R.yaw += diff * (1 - math.exp(-dt * rate))
        end
        if detached then
            if not R.virtual then
                R.virtual = Spin.voidFake and "void" or "action"
                R.pos = R.pos or Spin.voidFake or Spin.actionAnchor
                R.vy = 0
                R.grounded = true
                R.blendFrom = nil
            end
            stepVirtual(dt, character, humanoid, flat)
        else
            local base = (Spin.arAway and Spin.arView) and Spin.arView.Position or root.Position
            if Spin.jitter.floorY ~= 0 or (floorMode and Spin.jitter.air) then
                base = Vector3.new(base.X, Spin.jitter.holdY, base.Z)
            end
            if R.virtual then
                if R.virtual == "action" then
                    syncReal()
                    base = root.Position
                else
                    R.blendFrom = R.pos
                    R.blendT = 0
                end
                R.virtual = nil
            end
            if R.blendFrom then
                R.blendT += dt
                local alpha = math.clamp(R.blendT / 0.25, 0, 1)
                if alpha >= 1 then
                    R.blendFrom = nil
                else
                    base = R.blendFrom:Lerp(base, alpha)
                end
            end
            R.pos = base
        end
        R.clone:PivotTo(CFrame.new(R.pos) * CFrame.Angles(0, R.yaw, 0))
        if driven then
            local speed = 0
            if previous and dt > 0 then
                local d = R.pos - previous
                speed = Vector3.new(d.X, 0, d.Z).Magnitude / dt
            end
            local grounded, vy = R.grounded, R.vy
            if floorMode then
                grounded, vy = not Spin.jitter.air, Spin.jitter.vy or 0
            end
            driveLocomotion(speed, grounded, vy)
        else
            stopLoco()
        end
        mirrorAnimations(humanoid, R.humanoid, driven)
        if camera.CameraSubject ~= R.humanoid then
            camera.CameraSubject = R.humanoid
        end
    end
    local function drawStep()
        local okLook, errLook = pcall(updateRealLook)
        if not okLook and not R.lookWarned then
            R.lookWarned = true
            warn("[replicate] real look: " .. tostring(errLook))
        end
        if not R.active or not R.clone then
            hideMarkers()
            return
        end
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local camera = Workspace.CurrentCamera
        if not root or not camera then
            hideMarkers()
            return
        end
        local viewport = camera.ViewportSize
        local realPos = (Spin.arAway and Spin.arView) and Spin.arView.Position or root.Position
        local vp = camera:WorldToViewportPoint(realPos)
        local point = Vector2.new(vp.X, vp.Y)
        if vp.Z <= 0 then
            point = Vector2.new(viewport.X - vp.X, viewport.Y - vp.Y)
        end
        point = Vector2.new(math.clamp(point.X, 0, viewport.X), math.clamp(point.Y, 0, viewport.Y))
        if Toggles.Replicate_Dot.Value then
            local size = Options.Replicate_DotSize.Value
            dot.Position = point
            dot.Radius = size
            dot.Color = Options.Replicate_DotColor.Value
            dot.Transparency = 1
            dot.Visible = true
            outline.Position = point
            outline.Radius = size
            outline.Transparency = 1
            outline.Visible = true
        else
            dot.Visible = false
            outline.Visible = false
        end
        if Toggles.Replicate_Tracer.Value then
            local origin
            local mode = Options.Replicate_TracerOrigin.Value
            if mode == "Bottom" then
                origin = Vector2.new(viewport.X / 2, viewport.Y)
            elseif mode == "Center" then
                origin = viewport / 2
            elseif mode == "Top" then
                origin = Vector2.new(viewport.X / 2, 0)
            elseif mode == "Mouse" then
                origin = UserInputService:GetMouseLocation()
            else
                local cloneRoot = R.clone:FindFirstChild("HumanoidRootPart")
                local cvp = cloneRoot and camera:WorldToViewportPoint(cloneRoot.Position)
                origin = cvp and Vector2.new(cvp.X, cvp.Y) or viewport / 2
            end
            tracer.From = origin
            tracer.To = point
            tracer.Color = Options.Replicate_TracerColor.Value
            tracer.Thickness = Options.Replicate_TracerThickness.Value
            tracer.Transparency = 1
            tracer.Visible = true
        else
            tracer.Visible = false
        end
    end
    RunService:BindToRenderStep(POSE_NAME, Enum.RenderPriority.Camera.Value - 1, poseStep)
    RunService:BindToRenderStep(DRAW_NAME, Enum.RenderPriority.Last.Value + 11, drawStep)
    function R.destroy()
        pcall(function()
            RunService:UnbindFromRenderStep(POSE_NAME)
        end)
        pcall(function()
            RunService:UnbindFromRenderStep(DRAW_NAME)
        end)
        deactivate()
        pcall(showRealParts)
        pcall(function()
            chams:Destroy()
        end)
        for _, drawing in ipairs({ dot, outline, tracer }) do
            pcall(function()
                drawing:Remove()
            end)
        end
    end
end)()
;(function()
    local T = Spin.tracers
    local Debris = game:GetService("Debris")
    local MAX_ACTIVE = 80
    local folder
    local active = {}
    local radius
    local radiusConnection
    local handled = setmetatable({}, { __mode = "k" })
    local function getFolder()
        if folder and folder.Parent then
            return folder
        end
        folder = Instance.new("Folder")
        folder.Name = "DHGunTracers"
        folder.Parent = Workspace.CurrentCamera or Workspace
        return folder
    end
    local function readConfig()
        return {
            style = Options.Tracer_Style.Value,
            c1 = Options.Tracer_Color.Value,
            c2 = Options.Tracer_Color2.Value,
            gradient = Toggles.Tracer_Gradient.Value,
            rainbow = Toggles.Tracer_Rainbow.Value,
            material = Enum.Material[Options.Tracer_Material.Value] or Enum.Material.Neon,
            transparency = Options.Tracer_Transparency.Value,
            thickness = Options.Tracer_Thickness.Value,
            life = Options.Tracer_Lifetime.Value,
            amplitude = Options.Tracer_Amplitude.Value,
            fade = Toggles.Tracer_Fade.Value,
            shrink = Toggles.Tracer_Shrink.Value,
            glow = Toggles.Tracer_Glow.Value,
            impact = Toggles.Tracer_Impact.Value,
            impactCount = Options.Tracer_ImpactCount.Value,
            trail = Toggles.Tracer_Trail.Value,
            trailDensity = Options.Tracer_TrailDensity.Value,
            muzzle = Toggles.Tracer_Muzzle.Value,
            light = Toggles.Tracer_Light.Value,
            lightRange = Options.Tracer_LightRange.Value,
            sparkSize = Options.Tracer_ParticleSize.Value,
            match = Toggles.Tracer_EffectsMatch.Value,
            impactColor = Options.Tracer_ImpactColor.Value,
            trailColor = Options.Tracer_TrailColor.Value,
            muzzleColor = Options.Tracer_MuzzleColor.Value,
            lightColor = Options.Tracer_LightColor.Value,
            impactTransparency = Options.Tracer_ImpactTransparency.Value,
            trailTransparency = Options.Tracer_TrailTransparency.Value,
            muzzleTransparency = Options.Tracer_MuzzleTransparency.Value,
            lightBrightness = Options.Tracer_LightBrightness.Value,
        }
    end
    local function colorAt(rec, t)
        if rec.rainbow then
            return Color3.fromHSV((rec.hue + t * 0.35) % 1, 0.9, 1)
        end
        if rec.gradient then
            return rec.c1:Lerp(rec.c2, t)
        end
        return rec.c1
    end
    local function newPart(rec, material, color, transparency)
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Massless = true
        part.Material = material
        part.Color = color
        part.Transparency = transparency
        part.Size = Vector3.new(0.05, 0.05, 0.05)
        part.Parent = getFolder()
        return part
    end
    local function anchorPart(position, size)
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Transparency = 1
        part.Size = size or Vector3.new(0.2, 0.2, 0.2)
        part.CFrame = CFrame.new(position)
        part.Parent = getFolder()
        return part
    end
    local function newEmitter(parent, color, cfg, transparency, lifetimeMin, lifetimeMax, speedMin, speedMax, existing)
        local emitter = existing
        if not (emitter and emitter.Parent) then
            emitter = Instance.new("ParticleEmitter")
        else
            parent = nil
        end
        emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        emitter.Color = ColorSequence.new(color)
        emitter.Size = NumberSequence.new(cfg.sparkSize)
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, transparency),
            NumberSequenceKeypoint.new(1, 1),
        })
        emitter.Lifetime = NumberRange.new(lifetimeMin, lifetimeMax)
        emitter.Speed = NumberRange.new(speedMin, speedMax)
        emitter.SpreadAngle = Vector2.new(180, 180)
        emitter.Drag = 3
        emitter.LightEmission = 1
        emitter.Rate = 0
        if parent then
            emitter.Parent = parent
        end
        return emitter
    end
    local spawnTimes = {}
    local MAX_LIGHTS = 5
    local liveLights = 0
    local pools = { trail = {}, impact = {}, muzzle = {}, light = {}, bolt = {} }
    local POOL_MAX = 12
    local function detailLevel(now)
        local n = #spawnTimes
        local i = 1
        while i <= n and now - spawnTimes[i] > 1 do
            i += 1
        end
        if i > 1 then
            local kept = {}
            for k = i, n do
                kept[#kept + 1] = spawnTimes[k]
            end
            spawnTimes = kept
        end
        spawnTimes[#spawnTimes + 1] = now
        return math.clamp(6 / math.max(#spawnTimes, 1), 0.25, 1)
    end
    local function takeFx(kind, position, size)
        local pool = pools[kind]
        local item = table.remove(pool)
        while item and not item.holder.Parent do
            item = table.remove(pool)
        end
        if not item then
            local holder = anchorPart(position, size)
            item = { holder = holder, kind = kind }
        else
            item.holder.Size = size or Vector3.new(0.2, 0.2, 0.2)
        end
        return item
    end
    local function releaseFx(item, delay)
        task.delay(delay, function()
            local pool = pools[item.kind]
            if item.holder.Parent and #pool < POOL_MAX then
                item.holder.CFrame = CFrame.new(0, -5000, 0)
                pool[#pool + 1] = item
            else
                pcall(function()
                    item.holder:Destroy()
                end)
            end
        end)
    end
    local function buildPoints(cfg, startPos, endPos, detail)
        local points = { startPos }
        local length = (endPos - startPos).Magnitude
        local frame = CFrame.lookAt(startPos, endPos)
        if cfg.style == "Lightning" then
            local count = math.clamp(math.floor(length / 2.5 * detail), 3, 24)
            for i = 1, count - 1 do
                local base = startPos:Lerp(endPos, i / count)
                local offset = frame.RightVector * (math.random() * 2 - 1) * cfg.amplitude
                    + frame.UpVector * (math.random() * 2 - 1) * cfg.amplitude
                table.insert(points, base + offset)
            end
        elseif cfg.style == "Spiral" then
            local count = math.clamp(math.floor(length / 1.2 * detail), 6, 40)
            local turns = math.max(length / 5, 1)
            for i = 1, count - 1 do
                local t = i / count
                local angle = t * turns * math.pi * 2
                local base = startPos:Lerp(endPos, t)
                local ease = math.sin(t * math.pi)
                local offset = (frame.RightVector * math.cos(angle) + frame.UpVector * math.sin(angle))
                    * cfg.amplitude * ease
                table.insert(points, base + offset)
            end
        end
        table.insert(points, endPos)
        return points
    end
    local function place(part, a, b, thickness)
        local length = math.max((b - a).Magnitude, 0.01)
        part.Size = Vector3.new(thickness, thickness, length)
        part.CFrame = CFrame.lookAt((a + b) / 2, b)
    end
    local function destroyTracer(rec)
        if rec.bolt then
            local item = rec.bolt
            rec.bolt = nil
            releaseFx(item, 0.3)
        end
        if rec.lightItem then
            local item = rec.lightItem
            rec.lightItem = nil
            rec.light = nil
            liveLights = math.max(liveLights - 1, 0)
            pcall(function()
                item.light.Enabled = false
            end)
            releaseFx(item, 0)
        end
        for _, instance in ipairs(rec.instances) do
            pcall(function()
                instance:Destroy()
            end)
        end
        rec.instances = {}
    end
    local function boltCount(rec)
        local length = (rec.endPos - rec.startPos).Magnitude
        local per = rec.cfg.style == "Spiral" and 1.6 or 2.2
        return math.clamp(math.floor(length * per * rec.detail), 8, 220)
    end
    local function fireBolt(rec, now)
        local emitter = rec.bolt and rec.bolt.emitter
        if not (emitter and emitter.Parent) then
            return
        end
        local cfg = rec.cfg
        local frac = math.clamp((now - rec.born) / rec.life, 0, 1)
        local base = cfg.transparency
        local start = cfg.fade and (base + (1 - base) * frac * frac) or base
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, math.clamp(start, 0, 1)),
            NumberSequenceKeypoint.new(1, 1),
        })
        emitter.Color = ColorSequence.new(colorAt(rec, 0), colorAt(rec, 1))
        emitter:Emit(boltCount(rec))
    end
    local function buildBolt(rec, cfg, startPos, endPos)
        local length = (endPos - startPos).Magnitude
        local width = cfg.style == "Spiral" and cfg.amplitude * 2 or math.max(cfg.amplitude * 0.5, 0.2)
        local item = takeFx("bolt", startPos, Vector3.new(width, width, length))
        local mid = (startPos + endPos) / 2
        local frame = CFrame.lookAt(mid, endPos)
        item.holder.CFrame = frame
        local emitter = item.emitter
        if not (emitter and emitter.Parent) then
            emitter = Instance.new("ParticleEmitter")
            emitter.Parent = item.holder
            item.emitter = emitter
        end
        local size = cfg.thickness * (cfg.style == "Spiral" and 1.6 or 1.3)
        emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        emitter.Orientation = cfg.style == "Spiral" and Enum.ParticleOrientation.FacingCamera or Enum.ParticleOrientation.VelocityParallel
        emitter.Squash = NumberSequence.new(cfg.style == "Spiral" and 0 or -0.8)
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, size, size * 0.3),
            NumberSequenceKeypoint.new(1, size * 0.4),
        })
        emitter.Lifetime = NumberRange.new(0.07, 0.14)
        emitter.LightEmission = 1
        emitter.LightInfluence = 0
        emitter.Drag = 0
        emitter.Acceleration = Vector3.zero
        emitter.Rate = 0
        emitter.RotSpeed = NumberRange.new(-120, 120)
        emitter.Rotation = NumberRange.new(0, 360)
        emitter.SpreadAngle = Vector2.new(180, 180)
        if cfg.style == "Spiral" then
            emitter.Shape = Enum.ParticleEmitterShape.Cylinder
            emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
            emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
            emitter.Speed = NumberRange.new(0, 0.4)
        else
            emitter.Shape = Enum.ParticleEmitterShape.Box
            emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
            emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
            emitter.Speed = NumberRange.new(cfg.amplitude * 2, cfg.amplitude * 7)
        end
        rec.bolt = item
        rec.nextBolt = rec.born + 0.06
        fireBolt(rec, rec.born)
    end
    local function spawnTracer(startPos, endPos)
        local cfg = readConfig()
        if (endPos - startPos).Magnitude < 0.05 then
            return
        end
        while #active >= MAX_ACTIVE do
            destroyTracer(table.remove(active, 1))
        end
        local rec = {
            cfg = cfg,
            born = os.clock(),
            life = cfg.life,
            c1 = cfg.c1,
            c2 = cfg.c2,
            gradient = cfg.gradient,
            rainbow = cfg.rainbow,
            hue = math.random(),
            segments = {},
            instances = {},
            startPos = startPos,
            endPos = endPos,
        }
        local baseColor = colorAt(rec, 0)
        local detail = detailLevel(rec.born)
        rec.detail = detail
        if cfg.style == "Beam" then
            local holder = anchorPart(startPos, Vector3.new(0.1, 0.1, 0.1))
            holder.CFrame = CFrame.lookAt(startPos, endPos)
            local length = (endPos - startPos).Magnitude
            local a0 = Instance.new("Attachment")
            a0.Parent = holder
            local a1 = Instance.new("Attachment")
            a1.Position = Vector3.new(0, 0, -length)
            a1.Parent = holder
            local beam = Instance.new("Beam")
            beam.Attachment0 = a0
            beam.Attachment1 = a1
            beam.FaceCamera = true
            beam.LightEmission = 1
            beam.LightInfluence = 0
            beam.Segments = 1
            beam.Width0 = cfg.thickness
            beam.Width1 = cfg.thickness
            beam.Color = ColorSequence.new(colorAt(rec, 0), colorAt(rec, 1))
            beam.Transparency = NumberSequence.new(cfg.transparency)
            beam.Parent = holder
            rec.beam = beam
            table.insert(rec.instances, holder)
        elseif cfg.style == "Lightning" or cfg.style == "Spiral" then
            buildBolt(rec, cfg, startPos, endPos)
        else
            local points = buildPoints(cfg, startPos, endPos, detail)
            local count = #points - 1
            for i = 1, count do
                local t = (i - 0.5) / count
                local color = colorAt(rec, t)
                local main = newPart(rec, cfg.material, color, cfg.transparency)
                place(main, points[i], points[i + 1], cfg.thickness)
                table.insert(rec.instances, main)
                table.insert(rec.segments, { part = main, a = points[i], b = points[i + 1], width = 1, glow = false })
                if cfg.glow and detail > 0.5 then
                    local halo = newPart(rec, Enum.Material.Neon, color, 0.7)
                    place(halo, points[i], points[i + 1], cfg.thickness * 3)
                    table.insert(rec.instances, halo)
                    table.insert(rec.segments, { part = halo, a = points[i], b = points[i + 1], width = 3, glow = true })
                end
            end
        end
        if cfg.trail then
            local length = (endPos - startPos).Magnitude
            local item = takeFx("trail", (startPos + endPos) / 2, Vector3.new(0.4, 0.4, length))
            item.holder.CFrame = CFrame.lookAt((startPos + endPos) / 2, endPos)
            local emitter = newEmitter(item.holder, cfg.match and baseColor or cfg.trailColor, cfg, cfg.trailTransparency, 0.3, 0.7, 0.5, 2, item.emitter)
            item.emitter = emitter
            emitter.Shape = Enum.ParticleEmitterShape.Box
            emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
            emitter:Emit(math.clamp(math.floor(length * cfg.trailDensity * detail), 1, 150))
            releaseFx(item, 1.5)
        end
        if cfg.impact then
            local item = takeFx("impact", endPos)
            item.holder.CFrame = CFrame.new(endPos)
            local emitter = newEmitter(item.holder, cfg.match and colorAt(rec, 1) or cfg.impactColor, cfg, cfg.impactTransparency, 0.3, 0.8, 6, 18, item.emitter)
            item.emitter = emitter
            emitter:Emit(math.max(math.floor(cfg.impactCount * detail), 2))
            releaseFx(item, 1.5)
        end
        if cfg.muzzle then
            local item = takeFx("muzzle", startPos)
            item.holder.CFrame = CFrame.new(startPos)
            local emitter = newEmitter(item.holder, cfg.match and baseColor or cfg.muzzleColor, cfg, cfg.muzzleTransparency, 0.15, 0.4, 4, 12, item.emitter)
            item.emitter = emitter
            emitter:Emit(math.max(math.floor(cfg.impactCount / 2 * detail), 2))
            releaseFx(item, 1)
        end
        if cfg.light and liveLights < MAX_LIGHTS then
            local item = takeFx("light", endPos)
            item.holder.CFrame = CFrame.new(endPos)
            local light = item.light
            if not (light and light.Parent) then
                light = Instance.new("PointLight")
                light.Parent = item.holder
                item.light = light
            end
            light.Color = cfg.match and colorAt(rec, 1) or cfg.lightColor
            light.Range = cfg.lightRange
            light.Brightness = cfg.lightBrightness
            light.Enabled = true
            rec.light = light
            rec.lightItem = item
            liveLights += 1
        end
        table.insert(active, rec)
    end
    local function shouldHandle(part)
        if not Toggles.Tracer_Enabled.Value then
            return false
        end
        local owner = part:GetAttribute("OwnerCharacter")
        local character = LocalPlayer.Character
        local mine = character ~= nil and owner == character.Name
        if mine then
            return Toggles.Tracer_Self.Value
        end
        return Toggles.Tracer_Others.Value
    end
    local function hideDefault(part)
        for _, child in ipairs(part:GetChildren()) do
            if child:IsA("Beam") or child:IsA("PointLight") or child:IsA("ParticleEmitter") then
                pcall(function()
                    child.Enabled = false
                end)
            end
        end
    end
    local function process(part)
        if handled[part] or not part.Parent then
            return
        end
        handled[part] = true
        local startPos, endPos
        for _, child in ipairs(part:GetChildren()) do
            if child:IsA("Beam") and child.Attachment0 and child.Attachment1 then
                startPos = child.Attachment0.WorldPosition
                endPos = child.Attachment1.WorldPosition
                break
            end
        end
        if not startPos then
            local attachments = {}
            for _, child in ipairs(part:GetChildren()) do
                if child:IsA("Attachment") then
                    table.insert(attachments, child)
                end
            end
            if #attachments >= 2 then
                startPos = attachments[1].WorldPosition
                endPos = attachments[2].WorldPosition
            end
        end
        if not startPos then
            return
        end
        if Toggles.Tracer_HideDefault.Value then
            hideDefault(part)
        end
        spawnTracer(startPos, endPos)
    end
    local function onDescendant(descendant)
        local part = descendant.Parent
        if not part or part.Name ~= "BULLET_RAYS" then
            return
        end
        if not (descendant:IsA("Beam") or descendant:IsA("PointLight")) then
            return
        end
        if not shouldHandle(part) then
            return
        end
        if Toggles.Tracer_HideDefault.Value then
            pcall(function()
                descendant.Enabled = false
            end)
        end
        if descendant:IsA("Beam") then
            task.defer(process, part)
        end
    end
    local function findRadius()
        local ignored = Workspace:FindFirstChild("Ignored")
        local siren = ignored and ignored:FindFirstChild("Siren")
        return siren and siren:FindFirstChild("Radius")
    end
    local function update()
        local now = os.clock()
        local current = findRadius()
        if current ~= radius then
            if radiusConnection then
                radiusConnection:Disconnect()
                radiusConnection = nil
            end
            radius = current
            if radius then
                radiusConnection = radius.DescendantAdded:Connect(onDescendant)
            end
        end
        local i = 1
        while i <= #active do
            local rec = active[i]
            local frac = (now - rec.born) / rec.life
            if frac >= 1 then
                destroyTracer(rec)
                table.remove(active, i)
            else
                local cfg = rec.cfg
                local eased = frac * frac
                if rec.bolt then
                    if now >= (rec.nextBolt or 0) then
                        rec.nextBolt = now + 0.06
                        fireBolt(rec, now)
                    end
                elseif not (cfg.fade or cfg.shrink) then
                elseif rec.beam then
                    if cfg.fade then
                        rec.beam.Transparency = NumberSequence.new(cfg.transparency + (1 - cfg.transparency) * eased)
                    end
                    if cfg.shrink then
                        local width = cfg.thickness * (1 - frac)
                        rec.beam.Width0 = width
                        rec.beam.Width1 = width
                    end
                else
                    for _, segment in ipairs(rec.segments) do
                        if cfg.fade then
                            local base = segment.glow and 0.7 or cfg.transparency
                            segment.part.Transparency = base + (1 - base) * eased
                        end
                        if cfg.shrink then
                            place(segment.part, segment.a, segment.b, cfg.thickness * segment.width * (1 - frac))
                        end
                    end
                end
                if rec.light then
                    rec.light.Brightness = cfg.lightBrightness * (1 - frac)
                end
                i += 1
            end
        end
    end
    T.connection = RunService.RenderStepped:Connect(update)
    function T.destroy()
        pcall(function()
            T.connection:Disconnect()
        end)
        if radiusConnection then
            radiusConnection:Disconnect()
            radiusConnection = nil
        end
        for _, rec in ipairs(active) do
            destroyTracer(rec)
        end
        active = {}
        if folder then
            pcall(function()
                folder:Destroy()
            end)
            folder = nil
        end
    end
end)()
;(function()
    local HttpService = game:GetService("HttpService")
    local SoundService = game:GetService("SoundService")
    local SAVE_FILE = "astral_dahood_sounds.json"
    local presets = {
        { "Neverlose", "rbxassetid://8726881116" },
        { "Game Stomp", "rbxassetid://314390675" },
        { "Game Stomp 2", "rbxassetid://330595293" },
        { "OSU", "rbxassetid://7147454322" },
        { "Bameware", "rbxassetid://3124331820" },
        { "Hitmarker", "rbxassetid://160432334" },
        { "Skeet", "rbxassetid://4817809188" },
        { "Rust", "rbxassetid://5043539486" },
        { "Lazer Beam", "rbxassetid://130791043" },
        { "Bow Hit", "rbxassetid://1053296915" },
        { "Bow", "rbxassetid://3442683707" },
        { "TF2 Hitsound", "rbxassetid://3455144981" },
        { "TF2 Critical", "rbxassetid://296102734" },
    }
    for _, file in ipairs({
        "[minecraft] XP gain", "[minecraft] bow ding", "[minecraft] button", "[minecraft] egg throw",
        "[minecraft] hitsound", "[minecraft] old hitsound", "aimbooster", "ben", "bonk", "brotato", "click",
        "kick", "money claim", "mouthsound", "pop", "quaver", "regulus", "satisfying click", "spiral knight",
        "tavern misc1c", "ting", "trident pierce", "water drop", "zelda",
    }) do
        local path = "astral-dahood/sounds/" .. file .. ".wav"
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            local name = file:gsub("^%[minecraft%] ", "MC ")
            name = name:sub(1, 1):upper() .. name:sub(2)
            table.insert(presets, { name, path })
        end
    end
    local custom = {}
    local assetCache = {}
    local function saveCustom()
        pcall(function()
            local list = {}
            for _, c in ipairs(custom) do
                table.insert(list, { name = c[1], id = c[2] })
            end
            writefile(SAVE_FILE, HttpService:JSONEncode(list))
        end)
    end
    local function loadCustom()
        pcall(function()
            if isfile(SAVE_FILE) then
                for _, c in ipairs(HttpService:JSONDecode(readfile(SAVE_FILE))) do
                    if type(c.name) == "string" and type(c.id) == "string" then
                        table.insert(custom, { c.name, c.id })
                    end
                end
            end
        end)
    end
    loadCustom()
    local function resolveId(raw)
        raw = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if raw == "" then
            return nil
        end
        if assetCache[raw] then
            return assetCache[raw]
        end
        local result
        if raw:match("^%d+$") then
            result = "rbxassetid://" .. raw
        elseif raw:match("^rbxassetid://") or raw:match("^rbxasset://") then
            result = raw
        elseif raw:match("^https?://") then
            local ok, data = pcall(function()
                return game:HttpGet(raw)
            end)
            if ok and type(data) == "string" and #data > 0 then
                local file = "astral_dahood_sound_" .. tostring(#raw) .. "_" .. tostring(#data) .. ".mp3"
                pcall(writefile, file, data)
                local ok2, asset = pcall(getcustomasset, file)
                if ok2 then
                    result = asset
                end
            end
        else
            local ok, asset = pcall(function()
                if isfile(raw) then
                    return getcustomasset(raw)
                end
            end)
            if ok and asset then
                result = asset
            end
        end
        if result then
            assetCache[raw] = result
        end
        return result
    end
    local function lookup(name)
        for _, c in ipairs(custom) do
            if c[1] == name then
                return c[2]
            end
        end
        for _, c in ipairs(presets) do
            if c[1] == name then
                return c[2]
            end
        end
        return nil
    end
    local function allNames()
        local names = {}
        for _, c in ipairs(presets) do
            table.insert(names, c[1])
        end
        for _, c in ipairs(custom) do
            table.insert(names, c[1] .. " (custom)")
        end
        return names
    end
    local function lookupDisplay(display)
        local base = display:gsub(" %(custom%)$", "")
        return lookup(base)
    end
    local categories = {
        { key = "Hit", title = "Hit Sound", icon = "target", side = "Left", default = "MC hitsound", tip = "Plays when you damage another player (your own hits only)", vol = 1 },
        { key = "Gunshot", title = "Custom Gunshot Sound", icon = "crosshair", side = "Left", default = "Pop", tip = "Replaces the sound of your own gun firing", vol = 1 },
        { key = "Knock", title = "Knock Sound", icon = "zap", side = "Right", default = "Neverlose", tip = "Plays when YOUR shot knocks a player out. Other people knocking someone do not play it", vol = 1.5 },
        { key = "Stomp", title = "Stomp Sound", icon = "footprints", side = "Right", default = "Game Stomp 2", tip = "Plays when YOU stomp a body (E, or Auto Stomp / Target / Fight Back). Other people stomping do not play it", vol = 1.5 },
    }
    local S = { dropdowns = {}, last = {} }
    Spin.sounds = S
    for _, cat in ipairs(categories) do
        local g = Tabs.Sound:AddGroupbox({ Side = cat.side, Name = cat.title, IconName = cat.icon, Collapsed = true })
        g:AddToggle(cat.key .. "Sound_Enabled", { Text = "Enabled", Default = false })
        local Dep = g:AddDependencyBox()
        local dd = Dep:AddDropdown(cat.key .. "Sound_Choice", {
            Values = allNames(),
            Default = cat.default,
            Text = "Sound",
            Searchable = true,
        })
        S.dropdowns[cat.key] = dd
        Dep:AddSlider(cat.key .. "Sound_Volume", { Compact = true, Text = "Volume", Default = cat.vol, Min = 0, Max = 5, Rounding = 2 })
        Dep:AddSlider(cat.key .. "Sound_Pitch", { Compact = true, Text = "Pitch", Default = 1, Min = 0.5, Max = 2, Rounding = 2 })
        Dep:AddSlider(cat.key .. "Sound_Speed", {
            Compact = true,
            Text = "Speed",
            Default = 1,
            Min = 0.25,
            Max = 3,
            Rounding = 2,
        })
        if cat.key == "Gunshot" then
            Dep:AddToggle("GunshotSound_Replace", {
                Text = "Mute Original",
                Default = true,
            })
        elseif cat.key == "Hit" then
            Dep:AddToggle("HitSound_Replace", {
                Text = "Mute Original",
                Default = true,
            })
        end
        Dep:AddButton({
            Text = "Preview",
            Func = function()
                S.play(cat.key, true)
            end,
        })
        Dep:SetupDependencies({ { Toggles[cat.key .. "Sound_Enabled"], true } })
    end
    local add = Tabs.Sound:AddGroupbox({ Side = "Left", Name = "Add Your Own", IconName = "plus", Collapsed = true })
    add:AddLabel({
        Text = "Accepts an asset ID, rbxassetid://, a link to an audio file, or the name of a file in your executor's workspace folder.",
        DoesWrap = true,
    })
    add:AddInput("SoundNew_Name", { Text = "Name", Default = "", Placeholder = "My sound" })
    add:AddInput("SoundNew_Id", { Text = "Sound", Default = "", Placeholder = "ID, link or file name" })
    local function refresh()
        local names = allNames()
        for _, dd in pairs(S.dropdowns) do
            pcall(function()
                dd:SetValues(names)
            end)
        end
        pcall(function()
            Options.SoundRemove_Choice:SetValues(#custom > 0 and (function()
                local r = {}
                for _, c in ipairs(custom) do
                    table.insert(r, c[1])
                end
                return r
            end)() or {})
        end)
    end
    add:AddButton({
        Text = "Add Sound",
        Func = function()
            local name = tostring(Options.SoundNew_Name.Value or ""):gsub("^%s+", ""):gsub("%s+$", "")
            local id = tostring(Options.SoundNew_Id.Value or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if name == "" or id == "" then
                Library:Notify("Enter a name and a sound first", 3)
                return
            end
            if not resolveId(id) then
                Library:Notify("That sound could not be loaded", 3)
                return
            end
            for i = #custom, 1, -1 do
                if custom[i][1] == name then
                    table.remove(custom, i)
                end
            end
            table.insert(custom, { name, id })
            saveCustom()
            refresh()
            Library:Notify("Added " .. name .. " (pick it in any sound's list)", 4)
        end,
    })
    local remove = Tabs.Sound:AddGroupbox({ Side = "Right", Name = "Your Sounds", IconName = "trash-2", Collapsed = true })
    remove:AddDropdown("SoundRemove_Choice", { Values = {}, Default = nil, Text = "Custom sound" })
    remove:AddButton({
        Text = "Remove Selected",
        Func = function()
            local name = Options.SoundRemove_Choice.Value
            for i = #custom, 1, -1 do
                if custom[i][1] == name then
                    table.remove(custom, i)
                end
            end
            saveCustom()
            refresh()
        end,
    })
    refresh()
    function S.play(key, force)
        if not force and not Toggles[key .. "Sound_Enabled"].Value then
            return
        end
        local now = os.clock()
        if not force and S.last[key] and now - S.last[key] < 0.03 then
            return
        end
        S.last[key] = now
        local id = lookupDisplay(tostring(Options[key .. "Sound_Choice"].Value or ""))
        id = id and resolveId(id)
        if not id then
            return
        end
        local sound = Instance.new("Sound")
        sound.SoundId = id
        sound.Volume = Options[key .. "Sound_Volume"].Value
        local speed = Options[key .. "Sound_Speed"].Value
        local pitch = Options[key .. "Sound_Pitch"].Value
        sound.PlaybackSpeed = speed
        local shift = Instance.new("PitchShiftSoundEffect")
        shift.Octave = math.clamp(pitch / speed, 0.1, 4)
        shift.Parent = sound
        sound.Name = "DHSound"
        sound.Parent = SoundService
        sound.Ended:Connect(function()
            sound:Destroy()
        end)
        sound:Play()
        task.delay(10, function()
            if sound.Parent then
                sound:Destroy()
            end
        end)
    end
    local conns = {}
    local watched = setmetatable({}, { __mode = "k" })
    local gunMuted = {}
    local function track(connection)
        table.insert(conns, connection)
        return connection
    end
    local function isMine(value)
        if value == nil then
            return false
        end
        local character = LocalPlayer.Character
        return value == LocalPlayer or (character ~= nil and value == character)
    end
    local KNOCK_WINDOW, STOMP_WINDOW, STOMP_REACH = 0.5, 2.2, 15
    function S.markStomp()
        S.myStompAt = os.clock()
    end
    local function within(model, reach)
        local mine = LocalPlayer.Character
        local a = mine and mine:FindFirstChild("HumanoidRootPart")
        local b = model:FindFirstChild("HumanoidRootPart")
        return a ~= nil and b ~= nil and (a.Position - b.Position).Magnitude <= reach
    end
    local function knockedNear()
        local folder = Workspace:FindFirstChild("Players")
        if not folder then
            return false
        end
        for _, model in ipairs(folder:GetChildren()) do
            if model ~= LocalPlayer.Character then
                local effects = model:FindFirstChild("BodyEffects")
                local flag = effects and effects:FindFirstChild("K.O")
                if flag and flag.Value == true and within(model, STOMP_REACH) then
                    return true
                end
            end
        end
        return false
    end
    local function watchTarget(model)
        if watched[model] or model == LocalPlayer.Character then
            return
        end
        local humanoid = model:WaitForChild("Humanoid", 5)
        local effects = model:WaitForChild("BodyEffects", 5)
        if not humanoid or not effects or watched[model] then
            return
        end
        watched[model] = true
        local damager = effects:WaitForChild("LastDamager", 5)
        local knocked = effects:FindFirstChild("K.O")
        local dead = effects:FindFirstChild("Dead")
        if not damager then
            return
        end
        local lastHealth = humanoid.Health
        local hitAt, koAt, knockedFor = -1e9, -1e9, nil
        local function checkKnock()
            if knocked and knocked.Value == true and koAt ~= knockedFor and isMine(damager.Value)
                and math.abs(koAt - hitAt) <= KNOCK_WINDOW then
                knockedFor = koAt
                S.play("Knock")
            end
        end
        track(humanoid.HealthChanged:Connect(function(health)
            if health < lastHealth - 0.01 and isMine(damager.Value) then
                hitAt = os.clock()
                S.play("Hit")
                checkKnock()
            end
            lastHealth = health
        end))
        if knocked then
            track(knocked:GetPropertyChangedSignal("Value"):Connect(function()
                if knocked.Value then
                    koAt = os.clock()
                    checkKnock()
                end
            end))
        end
        if dead then
            track(dead:GetPropertyChangedSignal("Value"):Connect(function()
                if not dead.Value then
                    return
                end
                local now = os.clock()
                if S.lastStompAnim and now - S.lastStompAnim <= STOMP_WINDOW then
                    return
                end
                local character = LocalPlayer.Character
                local fired = (S.myStompAt ~= nil and now - S.myStompAt <= STOMP_WINDOW)
                    or (character ~= nil and character:GetAttribute("CustomStomping") == true)
                if fired and within(model, STOMP_REACH) then
                    S.play("Stomp")
                end
            end))
        end
    end
    local playersFolder = Workspace:FindFirstChild("Players")
    if playersFolder then
        for _, model in ipairs(playersFolder:GetChildren()) do
            task.spawn(watchTarget, model)
        end
        track(playersFolder.ChildAdded:Connect(function(model)
            task.spawn(watchTarget, model)
        end))
    end
    local stompId
    pcall(function()
        stompId = game:GetService("ReplicatedStorage").ClientAnimations.Stomp.AnimationId
    end)
    local ignoredGunSounds = { NoAmmo = true, Equip = true, Reload = true, Pickup = true, PickUp = true }
    local function muteGun(sound)
        if Toggles.GunshotSound_Enabled.Value and Toggles.GunshotSound_Replace.Value then
            if gunMuted[sound] == nil then
                gunMuted[sound] = sound.Volume
            end
            sound.Volume = 0
        end
    end
    local function hookGunSound(sound)
        if ignoredGunSounds[sound.Name] then
            return
        end
        track(sound.Played:Connect(function()
            S.play("Gunshot")
        end))
        muteGun(sound)
    end
    local function hookTool(tool)
        if not tool:IsA("Tool") then
            return
        end
        local handle = tool:FindFirstChild("Handle")
        if not handle or watched[tool] then
            return
        end
        watched[tool] = true
        for _, child in ipairs(handle:GetChildren()) do
            if child:IsA("Sound") then
                hookGunSound(child)
            end
        end
        track(handle.ChildAdded:Connect(function(child)
            if child:IsA("Sound") and not ignoredGunSounds[child.Name] then
                muteGun(child)
                S.play("Gunshot")
            end
        end))
    end
    local function hookCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        local animator = humanoid and humanoid:WaitForChild("Animator", 10)
        if animator then
            track(animator.AnimationPlayed:Connect(function(animTrack)
                if stompId and animTrack.Animation and animTrack.Animation.AnimationId == stompId then
                    S.lastStompAnim = os.clock()
                    if knockedNear() then
                        S.play("Stomp")
                    end
                end
            end))
        end
        track(character.ChildAdded:Connect(hookTool))
        for _, child in ipairs(character:GetChildren()) do
            hookTool(child)
        end
    end
    if LocalPlayer.Character then
        task.spawn(hookCharacter, LocalPlayer.Character)
    end
    track(LocalPlayer.CharacterAdded:Connect(function(character)
        table.clear(gunMuted)
        task.spawn(hookCharacter, character)
    end))
    local hitMute = { sound = nil, nextFind = 0 }
    local function hitSoundOf()
        local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local indicators = gui and gui:FindFirstChild("Indicators")
        local crosshair = indicators and indicators:FindFirstChild("Crosshair")
        local marker = crosshair and crosshair:FindFirstChild("Marker")
        local sound = marker and marker:FindFirstChild("HitSound")
        return sound and sound:IsA("Sound") and sound or nil
    end
    local function restoreHitSound()
        local sound = hitMute.sound
        hitMute.sound = nil
        if sound and sound.Parent then
            local original = sound:GetAttribute("DHOrigVolume")
            if type(original) == "number" then
                sound.Volume = original
                sound:SetAttribute("DHOrigVolume", nil)
            end
        end
    end
    local function stepHitMute(now)
        local mute = Toggles.HitSound_Enabled.Value and Toggles.HitSound_Replace.Value
        if not mute then
            if hitMute.sound then
                restoreHitSound()
            end
            return
        end
        local sound = hitMute.sound
        if not (sound and sound.Parent) then
            if now < hitMute.nextFind then
                return
            end
            hitMute.nextFind = now + 0.5
            sound = hitSoundOf()
            hitMute.sound = sound
        end
        if sound then
            if sound:GetAttribute("DHOrigVolume") == nil then
                sound:SetAttribute("DHOrigVolume", sound.Volume > 0 and sound.Volume or 0.5)
            end
            if sound.Volume ~= 0 then
                sound.Volume = 0
            end
        end
    end
    track(RunService.Heartbeat:Connect(function()
        stepHitMute(os.clock())
        local mute = Toggles.GunshotSound_Enabled.Value and Toggles.GunshotSound_Replace.Value
        for sound, original in pairs(gunMuted) do
            if not sound.Parent then
                gunMuted[sound] = nil
            elseif mute then
                if sound.Volume ~= 0 then
                    sound.Volume = 0
                end
            else
                sound.Volume = original
                gunMuted[sound] = nil
            end
        end
        if mute and LocalPlayer.Character then
            for _, tool in ipairs(LocalPlayer.Character:GetChildren()) do
                local handle = tool:IsA("Tool") and tool:FindFirstChild("Handle")
                if handle then
                    for _, child in ipairs(handle:GetChildren()) do
                        if child:IsA("Sound") and not ignoredGunSounds[child.Name] and gunMuted[child] == nil then
                            gunMuted[child] = child.Volume
                            child.Volume = 0
                        end
                    end
                end
            end
        end
    end))
    function S.destroy()
        for _, c in ipairs(conns) do
            pcall(function()
                c:Disconnect()
            end)
        end
        conns = {}
        pcall(restoreHitSound)
        for sound, original in pairs(gunMuted) do
            pcall(function()
                sound.Volume = original
            end)
        end
        gunMuted = {}
    end
end)()
;(function()
    local Lighting = game:GetService("Lighting")
    local K = { name = "DHSky" }
    Spin.sky = K
    local function pack(name, ft, bk, lf, rt, up, dn)
        return { name = name, ft, bk, lf, rt, up, dn }
    end
    local function same(name, id)
        return pack(name, id, id, id, id, id, id)
    end
    local eva = { 18705034432, 18705029692, 18705037452, 18705041280, 18705044890, 18705031833 }
    local night = { 131140417030026, 75339068650022, 91178363674210, 91811655162047, 70646477316976, 103288557260150 }
    K.list = {
        pack("Soft Blue Day", 10763245494, 10763245103, 10763245230, 10763245611, 10763278828, 10763244896),
        pack("Clear Blue Day", 10688074260, 10688077422, 10688076391, 10688075537, 10688076981, 10688072915),
        pack("Magenta Orange Sunset", 566616141, 566616113, 566616044, 566616082, 566616187, 566616232),
        pack("Wispy Blue Day", 479712776, 479712644, 479712892, 479713047, 479713195, 479712702),
        pack("Winter Night", 35253229, 35253215, 35253244, 35253257, 35253265, 35253221),
        pack("Purple Night Sky", unpack(night)),
        pack("Seamless HD 4K", 6770309172, 6770309844, 6770308637, 6770306522, 88955670983612, 6770307217),
        pack("Cartoon Clouds", 6295671136, 6295671271, 6295670996, 6295671509, 6295671667, 6295671382),
        pack("Rainbow Dream", 16573632795, 16573631102, 16573633258, 16573633908, 16573634370, 16573631950),
        pack("Kawaii Pastel Pink", 95000769820905, 95000769820905, 95000769820905, 95000769820905, 123127457645760, 134372731133854),
        pack("Anime Sky", 18351376800, 18351376859, 18351376469, 18351376457, 18351377189, 18351374919),
        pack("Anime Island", 14753807625, 14753804949, 14753797417, 14753799966, 14753810287, 14753795573),
        pack("Golden Dusk", 600832720, 600830446, 600886090, 600833862, 600835177, 600831635),
        pack("Evangelion Night", unpack(eva)),
        pack("Zero Two", 98398637398425, 128912527818659, 125174370248425, 123418309823193, 104813067878546, 112281811652767),
    }
    K.names = {}
    K.byName = {}
    for _, entry in ipairs(K.list) do
        table.insert(K.names, entry.name)
        K.byName[entry.name] = entry
    end
    local group = Tabs.World:AddGroupbox({ Side = "Left", Name = "Skybox", IconName = "cloud", Collapsed = true })
    group:AddToggle("Sky_Enabled", {
        Text = "Custom Skybox",
        Default = false,
    })
    do
        local Dep = group:AddDependencyBox()
        Dep:AddDropdown("Sky_Choice", {
            Values = K.names,
            Default = "Anime Sky",
            Text = "Skybox",
            Searchable = true,
        })
        Dep:AddToggle("Sky_Bright", {
            Text = "Keep Sky Bright",
            Default = true,
        })
        Dep:AddSlider("Sky_Time", {
            Compact = true,
            Text = "Sky Time",
            Default = 14,
            Min = 0,
            Max = 24,
            Rounding = 1,
            Suffix = " h",
        })
        Dep:AddToggle("Sky_HideAtmosphere", {
            Text = "Hide Atmosphere",
            Default = true,
        })
        Dep:AddToggle("Sky_Bodies", {
            Text = "Sun and Moon",
            Default = false,
        })
        Dep:AddSlider("Sky_Stars", {
            Compact = true,
            Text = "Stars",
            Default = 0,
            Min = 0,
            Max = 5000,
            Rounding = 0,
        })
        Dep:SetupDependencies({ { Toggles.Sky_Enabled, true } })
    end
    K.sky = nil
    K.hidden = {}
    K.applied = nil
    local function setAside()
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Sky") and child ~= K.sky and K.hidden[child] == nil then
                K.hidden[child] = Lighting
                child.Parent = nil
            end
        end
    end
    local function hideAtmosphere(hide)
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Atmosphere") then
                if hide and K.hidden[child] == nil then
                    K.hidden[child] = Lighting
                    child.Parent = nil
                end
            end
        end
        if not hide then
            for instance, parent in pairs(K.hidden) do
                if instance:IsA("Atmosphere") then
                    instance.Parent = parent
                    K.hidden[instance] = nil
                end
            end
        end
    end
    local function restore()
        if K.savedClock ~= nil then
            if not Toggles.Lighting_Enabled.Value then
                pcall(function()
                    Lighting.ClockTime = K.savedClock
                end)
            end
            K.savedClock = nil
        end
        if K.sky then
            K.sky:Destroy()
            K.sky = nil
        end
        for instance, parent in pairs(K.hidden) do
            pcall(function()
                instance.Parent = parent
            end)
        end
        K.hidden = {}
        K.applied = nil
    end
    function K.update()
        if not Toggles.Sky_Enabled.Value then
            if K.sky or next(K.hidden) then
                restore()
            end
            return
        end
        local entry = K.byName[Options.Sky_Choice.Value]
        if not entry then
            return
        end
        setAside()
        hideAtmosphere(Toggles.Sky_HideAtmosphere.Value)
        if Toggles.Sky_Bright.Value and not Toggles.Lighting_Enabled.Value then
            if K.savedClock == nil then
                K.savedClock = Lighting.ClockTime
            end
            Lighting.ClockTime = Options.Sky_Time.Value
        elseif K.savedClock ~= nil then
            if not Toggles.Lighting_Enabled.Value then
                Lighting.ClockTime = K.savedClock
            end
            K.savedClock = nil
        end
        if not K.sky or not K.sky.Parent then
            K.sky = Instance.new("Sky")
            K.sky.Name = K.name
            K.sky.Parent = Lighting
            K.applied = nil
        end
        if K.applied ~= entry then
            local function url(id)
                return "rbxassetid://" .. tostring(id)
            end
            K.sky.SkyboxFt = url(entry[1])
            K.sky.SkyboxBk = url(entry[2])
            K.sky.SkyboxLf = url(entry[3])
            K.sky.SkyboxRt = url(entry[4])
            K.sky.SkyboxUp = url(entry[5])
            K.sky.SkyboxDn = url(entry[6])
            K.applied = entry
        end
        K.sky.CelestialBodiesShown = Toggles.Sky_Bodies.Value
        K.sky.StarCount = Options.Sky_Stars.Value
    end
    K.connection = RunService.Heartbeat:Connect(K.update)
    function K.destroy()
        pcall(function()
            K.connection:Disconnect()
        end)
        restore()
    end
end)()
;(function()
    local Players_ = game:GetService("Players")
    local RunService_ = game:GetService("RunService")
    local HttpService_ = game:GetService("HttpService")
    local Workspace_ = game:GetService("Workspace")
    local player = Players_.LocalPlayer
    local WAYPOINT_FILE = "astral_dahood_waypoints.json"
    local Sh = { busy = false, cancel = false }
    Spin.shop = Sh
    local FOOD = {
        Popcorn = true, Pizza = true, Cranberry = true, Lemonade = true, Popsicle = true, Donut = true,
        Taco = true, Chicken = true, Hamburger = true, IceCream = true, ["Starblox Latte"] = true,
        Lettuce = true, HotDog = true, Meat = true, ["Da Milk"] = true,
    }
    local EXTRA_GUNS = {
        Grenade = true, Flashbang = true, Molotov = true, TearGas = true, Taser = true, ["Money Gun"] = true,
    }
    local function root_()
        local c = player.Character
        return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
    end
    local function money()
        local ok, v = pcall(function()
            return player.DataFolder.Currency.Value
        end)
        return ok and v or 0
    end
    local function scanShop()
        local items = {}
        local ignored = Workspace_:FindFirstChild("Ignored")
        local shop = ignored and ignored:FindFirstChild("Shop")
        if not shop then
            return items
        end
        for _, m in ipairs(shop:GetChildren()) do
            local pack, name, price = m.Name:match("^(%d*) ?%[(.-)%] %- %$(%d+)$")
            local cd = m:FindFirstChildWhichIsA("ClickDetector", true)
            if name and cd then
                local head = m:FindFirstChild("Head")
                local pos = head and head:IsA("BasePart") and head.Position or m:GetPivot().Position
                local entry = items[name]
                if not entry then
                    entry = { offers = {} }
                    items[name] = entry
                end
                table.insert(entry.offers, {
                    cd = cd,
                    pos = pos,
                    price = tonumber(price) or 0,
                    pack = tonumber(pack) or 1,
                })
            end
        end
        for name, entry in pairs(items) do
            if name:find(" Ammo$") then
                entry.category = "Ammo"
            elseif name:find("Armor") then
                entry.category = "Armor"
            elseif FOOD[name] then
                entry.category = "Food"
            elseif items[name .. " Ammo"] or EXTRA_GUNS[name] then
                entry.category = "Guns"
            end
        end
        return items
    end
    local function itemNames(items, category)
        local names = {}
        for name, entry in pairs(items) do
            if entry.category == category then
                table.insert(names, name)
            end
        end
        table.sort(names)
        return names
    end
    local function pickOffer(entry)
        local r = root_()
        local here = r and r.Position or Vector3.zero
        local best, bestScore
        local cheapest = Options.Shop_Where.Value == "Cheapest"
        for _, offer in ipairs(entry.offers) do
            if offer.cd.Parent then
                local score
                if cheapest then
                    score = offer.price / offer.pack + (offer.pos - here).Magnitude * 1e-6
                else
                    score = (offer.pos - here).Magnitude
                end
                if not bestScore or score < bestScore then
                    best, bestScore = offer, score
                end
            end
        end
        return best
    end
    local function hasTool(name)
        local tag = "[" .. name .. "]"
        local c = player.Character
        return (c and c:FindFirstChild(tag)) or player.Backpack:FindFirstChild(tag)
    end
    local ShopGroup = Tabs["Shop / TP"]:AddGroupbox({ Side = "Left", Name = "Shop", IconName = "shopping-cart" })
    ShopGroup:AddDropdown("Shop_Category", {
        Values = { "Guns", "Ammo", "Food", "Armor" },
        Default = "Guns",
        Text = "Category",
    })
    ShopGroup:AddDropdown("Shop_Item", { Values = {}, Default = nil, Text = "Item", Searchable = true })
    ShopGroup:AddDropdown("Shop_Where", {
        Values = { "Nearest", "Cheapest" },
        Default = "Nearest",
        Text = "Buy From",
    })
    ShopGroup:AddSlider("Shop_Amount", {
        Compact = true,
        Text = "Ammo Amount",
        Default = 100,
        Min = 1,
        Max = 1000,
        Rounding = 0,
        Suffix = " rounds",
    })
    local InfoLabel = ShopGroup:AddLabel({ Text = "", DoesWrap = true })
    ShopGroup:AddSlider("Shop_Delay", {
        Compact = true,
        Text = "Cancel Window",
        Default = 1.5,
        Min = 0,
        Max = 5,
        Rounding = 1,
        Suffix = "s",
    })
    ShopGroup:AddSlider("Shop_Gap", {
        Compact = true,
        Text = "Time Between Packs",
        Default = 0.3,
        Min = 0.15,
        Max = 1.5,
        Rounding = 2,
        Suffix = "s",
    })
    ShopGroup:AddSlider("Shop_Depth", {
        Compact = true,
        Text = "Hide Depth",
        Default = 3,
        Min = 1,
        Max = 6,
        Rounding = 1,
        Suffix = " studs",
    })
    ShopGroup:AddToggle("Shop_Return", {
        Text = "Teleport Back",
        Default = true,
    })
    local StatusLabel = ShopGroup:AddLabel({ Text = "Idle", DoesWrap = true })
    local BuyButton = ShopGroup:AddButton({
        Text = "Buy",
        Func = function()
            Sh.buy()
        end,
    })
    BuyButton:AddButton({
        Text = "Cancel",
        Func = function()
            if Sh.busy then
                Sh.cancel = true
                StatusLabel:SetText("Cancelling...")
            end
        end,
    })
    local function setStatus(text)
        pcall(function()
            StatusLabel:SetText(text)
        end)
    end
    local function money_(n)
        local s = tostring(math.floor(n))
        while true do
            local r, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
            s = r
            if k == 0 then
                break
            end
        end
        return "$" .. s
    end
    function Sh.refreshInfo()
        local items = scanShop()
        local name = Options.Shop_Item.Value
        local entry = name and items[name]
        if not entry then
            InfoLabel:SetText("Pick an item")
            return
        end
        local offer = pickOffer(entry)
        if not offer then
            InfoLabel:SetText("Not available right now")
            return
        end
        local text
        if entry.category == "Ammo" then
            local packs = math.ceil(Options.Shop_Amount.Value / offer.pack)
            text = string.format(
                "%d pack%s of %d = %d rounds for %s",
                packs, packs == 1 and "" or "s", offer.pack, packs * offer.pack, money_(packs * offer.price)
            )
        else
            text = name .. ": " .. money_(offer.price)
        end
        local r = root_()
        if r then
            text ..= string.format(" (%d studs away)", (offer.pos - r.Position).Magnitude)
        end
        InfoLabel:SetText(text)
    end
    function Sh.refreshItems()
        local items = scanShop()
        local names = itemNames(items, Options.Shop_Category.Value)
        Options.Shop_Item:SetValues(names)
        local current = Options.Shop_Item.Value
        local found = false
        for _, n in ipairs(names) do
            if n == current then
                found = true
            end
        end
        if not found then
            Options.Shop_Item:SetValue(names[1])
        end
        Sh.refreshInfo()
    end
    Options.Shop_Category:OnChanged(function()
        Sh.refreshItems()
    end)
    Options.Shop_Item:OnChanged(Sh.refreshInfo)
    Options.Shop_Where:OnChanged(Sh.refreshInfo)
    Options.Shop_Amount:OnChanged(Sh.refreshInfo)
    local function holdAt(character, root, cf)
        local saved = {}
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                saved[part] = part.CanCollide
                part.CanCollide = false
            end
        end
        local connection = RunService_.Heartbeat:Connect(function()
            if root.Parent then
                root.CFrame = cf
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        return function()
            connection:Disconnect()
            for part, can in pairs(saved) do
                pcall(function()
                    part.CanCollide = can
                end)
            end
        end
    end
    local function run()
        local items = scanShop()
        local name = Options.Shop_Item.Value
        local entry = name and items[name]
        if not entry then
            Library:Notify("Pick an item first", 3)
            return
        end
        local offer = pickOffer(entry)
        if not offer then
            Library:Notify("That item isn't for sale right now", 3)
            return
        end
        local category = entry.category
        local count = 1
        if category == "Ammo" then
            count = math.max(1, math.ceil(Options.Shop_Amount.Value / offer.pack))
            if not hasTool((name:gsub(" Ammo$", ""))) then
                Library:Notify("You need the " .. name:gsub(" Ammo$", "") .. " to buy its ammo", 4)
                return
            end
        elseif category == "Guns" or category == "Food" then
            if hasTool(name) then
                Library:Notify("You already have " .. name .. ", it can only be bought once", 4)
                return
            end
        end
        local total = count * offer.price
        if money() < total then
            Library:Notify("Not enough cash: need " .. money_(total) .. ", you have " .. money_(money()), 4)
            return
        end
        local delay = Options.Shop_Delay.Value
        local untilTime = os.clock() + delay
        while os.clock() < untilTime do
            if Sh.cancel then
                setStatus("Cancelled")
                return
            end
            setStatus(string.format("Buying %s in %.1fs (press Cancel to stop)", name, untilTime - os.clock()))
            task.wait(0.05)
        end
        if Spin.desync then
            Spin.desync.sync("shop", 10)
        end
        local root, humanoid = root_()
        local character = player.Character
        if not root or not humanoid or humanoid.Health <= 0 then
            return
        end
        local home = root.CFrame
        local equipped
        if category == "Ammo" then
            local gun = name:gsub(" Ammo$", "")
            equipped = player.Backpack:FindFirstChild("[" .. gun .. "]")
            if equipped then
                humanoid:EquipTool(equipped)
                task.wait(0.4)
            end
        end
        local target = Vector3.new(offer.pos.X, offer.pos.Y - Options.Shop_Depth.Value, offer.pos.Z)
        local release = holdAt(character, root, CFrame.new(target) * home.Rotation)
        local bought, failures = 0, 0
        local startMoney = money()
        local ok, err = pcall(function()
            task.wait(0.4)
            for i = 1, count do
                if Sh.cancel or not root.Parent or humanoid.Health <= 0 then
                    break
                end
                if not offer.cd.Parent then
                    offer = pickOffer(entry)
                    if not offer then
                        break
                    end
                end
                setStatus(string.format("Buying %s (%d/%d)... press Cancel to stop", name, i, count))
                local before = money()
                fireclickdetector(offer.cd)
                local waited = 0
                while waited < 1.2 and money() >= before and not Sh.cancel do
                    task.wait(0.05)
                    waited += 0.05
                end
                if money() < before then
                    bought += 1
                    failures = 0
                else
                    failures += 1
                    if failures >= 2 then
                        break
                    end
                end
                if i < count then
                    task.wait(Options.Shop_Gap.Value)
                end
            end
        end)
        release()
        if equipped and humanoid.Parent then
            pcall(function()
                humanoid:UnequipTools()
            end)
        end
        if root.Parent and Toggles.Shop_Return.Value then
            root.CFrame = home
            root.AssemblyLinearVelocity = Vector3.zero
        end
        local spent = startMoney - money()
        local message
        if not ok then
            message = "Buying failed: " .. tostring(err)
        elseif Sh.cancel then
            message = string.format("Cancelled after %d of %d (spent %s)", bought, count, money_(spent))
        elseif bought == count then
            message = string.format("Bought %s x%d for %s", name, count, money_(spent))
        else
            message = string.format("Stopped after %d of %d (%s): the shop refused, you may already own it", bought, count, money_(spent))
        end
        setStatus(message)
        Library:Notify(message, 4)
    end
    function Sh.buy()
        if Sh.busy then
            Library:Notify("Already buying, press Cancel to stop", 3)
            return
        end
        Sh.busy = true
        Sh.cancel = false
        task.spawn(function()
            local ok, err = pcall(run)
            if not ok then
                setStatus("Error: " .. tostring(err))
            end
            Sh.busy = false
            Sh.cancel = false
        end)
    end
    local locations = {
        { "Uphill Guns", Vector3.new(471, 45, -621) },
        { "Downhill Guns", Vector3.new(-585, 5, -750) },
        { "Underground Guns", Vector3.new(-800, -43, -935) },
        { "Bunker Shop", Vector3.new(-171, -21, -300) },
        { "Armor Shop", Vector3.new(-257, 19, -83) },
        { "Bank Vault", Vector3.new(-657, -28, -285) },
        { "Hospital", Vector3.new(131, 29, -497) },
        { "Church", Vector3.new(206, 22, -45) },
        { "Military Base", Vector3.new(30, 79, -807) },
        { "Taco / Burger Shop", Vector3.new(56, 67, 390) },
        { "Food Court", Vector3.new(605, 46, -258) },
        { "Rifle / AUG Shop", Vector3.new(-265, 49, -213) },
        { "Phone Shop", Vector3.new(-108, 21, -986) },
        { "Gym", Vector3.new(-50, 20, -656) },
        { "Spawn Plaza", Vector3.new(-190, 19, -382) },
    }
    local locationNames = {}
    for _, l in ipairs(locations) do
        table.insert(locationNames, l[1])
    end
    function Sh.teleport(position, exact)
        local root, humanoid = root_()
        if not root then
            return
        end
        local pos = position
        if not exact then
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { player.Character }
            params.RespectCanCollide = true
            local hit = Workspace_:Raycast(position + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), params)
            local hip = (humanoid and humanoid.HipHeight or 2) + root.Size.Y / 2
            pos = Vector3.new(position.X, (hit and hit.Position.Y or position.Y - 2) + hip + 0.5, position.Z)
        end
        root.CFrame = CFrame.new(pos) * root.CFrame.Rotation
        root.AssemblyLinearVelocity = Vector3.zero
    end
    local TpGroup = Tabs["Shop / TP"]:AddGroupbox({ Side = "Right", Name = "Teleports", IconName = "map-pin" })
    TpGroup:AddDropdown("Tp_Location", {
        Values = locationNames,
        Default = locationNames[1],
        Text = "Location",
        Searchable = true,
    })
    TpGroup:AddButton({
        Text = "Teleport",
        Func = function()
            local name = Options.Tp_Location.Value
            for _, l in ipairs(locations) do
                if l[1] == name then
                    Sh.teleport(l[2], false)
                    return
                end
            end
        end,
    })
    TpGroup:AddDivider()
    local function playerNames()
        local names = {}
        for _, p in ipairs(Players_:GetPlayers()) do
            if p ~= player then
                table.insert(names, p.Name)
            end
        end
        table.sort(names)
        return names
    end
    TpGroup:AddDropdown("Tp_Player", { Values = playerNames(), Default = nil, Text = "Player", Searchable = true })
    local PlayerButton = TpGroup:AddButton({
        Text = "Teleport To Player",
        Func = function()
            local target = Players_:FindFirstChild(tostring(Options.Tp_Player.Value))
            local char = target and target.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                Sh.teleport(hrp.Position + Vector3.new(0, 0, 3), true)
            else
                Library:Notify("That player has no character", 3)
            end
        end,
    })
    PlayerButton:AddButton({
        Text = "Refresh",
        Func = function()
            Options.Tp_Player:SetValues(playerNames())
        end,
    })
    local waypoints = {}
    local function saveWaypoints()
        pcall(function()
            local list = {}
            for _, w in ipairs(waypoints) do
                table.insert(list, { name = w.name, x = w.x, y = w.y, z = w.z, place = w.place })
            end
            writefile(WAYPOINT_FILE, HttpService_:JSONEncode(list))
        end)
    end
    local function loadWaypoints()
        waypoints = {}
        pcall(function()
            if isfile(WAYPOINT_FILE) then
                for _, w in ipairs(HttpService_:JSONDecode(readfile(WAYPOINT_FILE))) do
                    if type(w.name) == "string" and type(w.x) == "number" and type(w.y) == "number" and type(w.z) == "number" then
                        table.insert(waypoints, { name = w.name, x = w.x, y = w.y, z = w.z, place = w.place })
                    end
                end
            end
        end)
    end
    local function waypointNames()
        local names = {}
        for _, w in ipairs(waypoints) do
            if w.place == nil or w.place == game.PlaceId then
                table.insert(names, w.name)
            end
        end
        return names
    end
    local function findWaypoint(name)
        for _, w in ipairs(waypoints) do
            if w.name == name and (w.place == nil or w.place == game.PlaceId) then
                return w
            end
        end
    end
    local function refreshWaypoints(select)
        local names = waypointNames()
        Options.Waypoint_List:SetValues(names)
        if select then
            Options.Waypoint_List:SetValue(select)
        elseif not findWaypoint(Options.Waypoint_List.Value) then
            Options.Waypoint_List:SetValue(names[1])
        end
    end
    local WpGroup = Tabs["Shop / TP"]:AddGroupbox({ Side = "Right", Name = "Waypoints", IconName = "flag" })
    WpGroup:AddInput("Waypoint_Name", { Text = "Name", Default = "", Placeholder = "My spot" })
    WpGroup:AddButton({
        Text = "Save Current Position",
        Func = function()
            local root = root_()
            if not root then
                Library:Notify("No character", 3)
                return
            end
            local name = tostring(Options.Waypoint_Name.Value or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if name == "" then
                name = "Waypoint " .. tostring(#waypointNames() + 1)
            end
            for i = #waypoints, 1, -1 do
                if waypoints[i].name == name and (waypoints[i].place == nil or waypoints[i].place == game.PlaceId) then
                    table.remove(waypoints, i)
                end
            end
            local p = root.Position
            table.insert(waypoints, { name = name, x = p.X, y = p.Y, z = p.Z, place = game.PlaceId })
            saveWaypoints()
            refreshWaypoints(name)
            Library:Notify("Saved " .. name, 3)
        end,
    })
    WpGroup:AddDropdown("Waypoint_List", { Values = {}, Default = nil, Text = "Saved Waypoints", Searchable = true })
    local GoButton = WpGroup:AddButton({
        Text = "Teleport",
        Func = function()
            local w = findWaypoint(Options.Waypoint_List.Value)
            if w then
                Sh.teleport(Vector3.new(w.x, w.y, w.z), true)
            else
                Library:Notify("Pick a waypoint first", 3)
            end
        end,
    })
    GoButton:AddButton({
        Text = "Delete",
        DoubleClick = true,
        Func = function()
            local name = Options.Waypoint_List.Value
            for i = #waypoints, 1, -1 do
                if waypoints[i].name == name and (waypoints[i].place == nil or waypoints[i].place == game.PlaceId) then
                    table.remove(waypoints, i)
                end
            end
            saveWaypoints()
            refreshWaypoints()
        end,
    })
    WpGroup:AddButton({
        Text = "Reload From File",
        Func = function()
            loadWaypoints()
            refreshWaypoints()
            Library:Notify("Loaded " .. #waypointNames() .. " waypoints", 3)
        end,
    })
    WpGroup:AddLabel({ Text = "Waypoints are saved to " .. WAYPOINT_FILE .. " and load automatically.", DoesWrap = true })
    loadWaypoints()
    refreshWaypoints()
    Sh.refreshItems()
    function Sh.destroy()
        Sh.cancel = true
    end
end)()
;(function()
    local Players_ = game:GetService("Players")
    local RunService_ = game:GetService("RunService")
    local Workspace_ = game:GetService("Workspace")
    local player = Players_.LocalPlayer
    local AR = { stats = {}, evading = false, nextAt = 0, lastHealth = nil }
    Spin.antirage = AR
    genv.DHAntiRage = AR
    AR.fixed = {
        rakNet = false,
        resolver = true,
        forcedHit = true,
        copyShot = true,
        fastGhost = true,
        ghostRange = "Insane (200k-1M)",
        debug = false,
    }
    AR.spin = Spin
    local MAX = { desync = true, flicker = true, far = true, void = true, distance = 1000000000, rate = 600, burst = 0.3, park = 0.4, min = 2, voidOffset = 3000, vel = 500000000, sens = 0.6, returnRange = 300, remember = 1800 }
    local function cfg()
        return MAX
    end
    local GHOST = {
        gapMin = 0, gapMax = 0.03,
        packets = 1,
        minDistance = 2e5, maxDistance = 1e6,
        skyShare = 0.35,
        skyMinY = 5000, skyMaxY = 40000,
        floorY = -400,
        senderRate = 60,
        aimWindow = 0.4,
        anchorGapMin = 0.25, anchorGapMax = 0.6,
        anchorHold = 0.12,
        hopOnArrival = true,
        arriveRange = 100,
        ranges = {
            ["Insane (200k-1M)"] = { 2e5, 1e6 },
            ["Far (30k-100k)"] = { 3e4, 1e5 },
            ["Near (4k-12k)"] = { 4e3, 1.2e4 },
        },
        defaultRange = "Insane (200k-1M)",
    }
    AR.ghostCfg = GHOST
    local function ghostDist()
        local r = GHOST.ranges[AR.fixed.ghostRange] or GHOST.ranges[GHOST.defaultRange]
        return r[1] + (r[2] - r[1]) * math.random()
    end
    AR.ghostDist = ghostDist
    local VOID_Y, LOCK_RANGE = -400, 400
    local RN = rawget(getgenv(), "RakNet") or rawget(getgenv(), "raknet") or RakNet or raknet
    local rak = { block = false, physicsId = genv.DHRakPhysicsId, counts = nil, hook = nil, sent = 0, attached = false }
    AR.rak = rak
    function rak.available()
        return RN ~= nil and RN.is_enabled == true and rak.hook ~= nil
    end
    if RN and genv.DHRakHook then
        pcall(RN.remove_send_hook, genv.DHRakHook)
        genv.DHRakHook = nil
    end
    function rak.attach()
        if rak.attached or not rak.available() then
            return
        end
        local ok = pcall(RN.add_send_hook, rak.hook)
        rak.attached = ok
        if ok then
            genv.DHRakHook = rak.hook
        end
    end
    function rak.detach()
        rak.block = false
        if not rak.attached then
            return
        end
        rak.attached = false
        pcall(RN.remove_send_hook, rak.hook)
        if genv.DHRakHook == rak.hook then
            genv.DHRakHook = nil
        end
    end
    function rak.ready()
        if rak.available() and not rak.physicsId and not rak.calibrating and rak.calibrate then
            task.spawn(rak.calibrate)
        end
        return rak.available() and rak.physicsId ~= nil
    end
    function rak.setBlock(on)
        if on then
            rak.attach()
        end
        rak.block = on and true or false
    end
    if RN and RN.is_enabled then
        rak.hook = function(packet)
            local id = packet.ID
            local counts = rak.counts
            if counts then
                counts[id] = (counts[id] or 0) + 1
            end
            if id == rak.physicsId then
                if rak.block then
                    packet:Block()
                else
                    rak.sent += 1
                end
            end
        end
    end
    function rak.calibrate()
        if not rak.available() or rak.calibrating then
            return
        end
        if AR.evading then
            return
        end
        rak.calibrating = true
        rak.attach()
        local expected = tonumber(getfflag and getfflag("DFIntS2PhysicsSenderRate")) or 15
        local function window(seconds)
            rak.counts = {}
            task.wait(seconds)
            local counts = rak.counts
            rak.counts = nil
            return counts
        end
        local bestId, bestErr
        for _ = 1, 3 do
            local a = window(1.5)
            local b = window(1.5)
            for id, n in pairs(a) do
                local ra, rb = n / 1.5, (b[id] or 0) / 1.5
                local err = math.abs(ra - expected) + math.abs(rb - expected)
                if math.abs(ra - expected) <= expected * 0.3 and math.abs(rb - expected) <= expected * 0.3 then
                    if not bestErr or err < bestErr then
                        bestId, bestErr = id, err
                    end
                end
            end
            if bestId or AR.dead or AR.evading then
                break
            end
        end
        rak.physicsId = bestId
        genv.DHRakPhysicsId = bestId
        rak.calibrating = false
        if not AR.evading then
            rak.detach()
        end
        if Toggles.AntiRage_Notify.Value then
            Library:Notify(rak.physicsId and string.format("RakNet desync ready (packet 0x%X)", rak.physicsId)
                or "RakNet is on but the position packet was not found, using the anchor desync", 5)
        end
    end
    local function need()
        return Options.AntiRage_Confidence.Value * cfg().sens
    end
    local Group = Tabs.Anti:AddGroupbox({ Side = "Right", Name = "Anti Ragebot", IconName = "shield-alert", Collapsed = true })
    Group:AddToggle("AntiRage_Enabled", {
        Text = "Enabled",
        Default = false,
    })
    do
        local Dep = Group:AddDependencyBox()
        Dep:AddSlider("AntiRage_Calm", {
            Compact = true,
            Text = "Come Back After Calm",
            Default = 4,
            Min = 2,
            Max = 20,
            Rounding = 1,
            Suffix = "s",
        })
        Dep:AddSlider("AntiRage_Confidence", {
            Compact = true,
            Text = "Confidence Needed",
            Default = 4,
            Min = 1,
            Max = 15,
            Rounding = 1,
        })
        Dep:AddDropdown("AntiRage_Signals", {
            Values = { "Through Wall", "Instant Reaction", "Aim Snap", "Teleporting", "Spinning", "Orbiting", "Damage Burst", "Impossible Hit", "Silent Hit" },
            Default = { "Through Wall", "Instant Reaction", "Aim Snap", "Teleporting", "Spinning", "Orbiting", "Damage Burst", "Impossible Hit", "Silent Hit" },
            Multi = true,
            Text = "Detect",
        })
        Dep:AddToggle("AntiRage_Remember", {
            Text = "Remember Flagged",
            Default = true,
        })
        Dep:AddToggle("AntiRage_FreezeCam", {
            Text = "Freeze Camera",
            Default = true,
        })
        Dep:AddToggle("AntiRage_Notify", { Text = "Notifications", Default = true })
        Dep:AddToggle("AntiRage_Hud", {
            Text = "Show In Target HUD",
            Default = true,
        })
        Dep:AddToggle("FightBack_Enabled", {
            Text = "Fight Back",
            Default = true,
        })
        do
            local FDep = Dep:AddDependencyBox()
            FDep:AddDropdown("FightBack_Guns", {
                Values = { "Rifle", "AUG", "Flintlock", "Shotgun", "TacticalShotgun", "Drum-Shotgun", "Revolver", "Silencer", "Glock" },
                Default = { "Rifle", "AUG", "Flintlock" },
                Multi = true,
                Text = "Loadout (multi equip)",
            })
            FDep:AddDropdown("FightBack_AfterKill", {
                Values = { "Stomp", "Do Nothing" },
                Default = "Stomp",
                Text = "After Kill",
            })
            FDep:AddSlider("FightBack_Distance", {
                Compact = true,
                Text = "Strike Distance",
                Default = 45,
                Min = 15,
                Max = 150,
                Rounding = 0,
                Suffix = " studs",
            })
            FDep:AddToggle("FightBack_Preload", {
                Text = "Keep Guns Loaded",
                Default = true,
            })
            FDep:SetupDependencies({ { Toggles.FightBack_Enabled, true } })
        end
        Dep:SetupDependencies({ { Toggles.AntiRage_Enabled, true } })
    end
    local Status = Group:AddLabel({ Text = "Idle", DoesWrap = true })
    local Buttons = Group:AddButton({
        Text = "Test Evade",
        Func = function()
            AR.start(nil, "manual test")
        end,
    })
    Buttons:AddButton({
        Text = "Come Back Now",
        Func = function()
            AR.forceEnd = true
        end,
    })
    Group:AddButton({
        Text = "Clear Flags",
        Func = function()
            AR.stats = {}
            AR.forceEnd = true
            Status:SetText("Idle")
        end,
    })
    local function setStatus(text)
        pcall(function()
            Status:SetText(text)
        end)
    end
    local function notify(text)
        if Toggles.AntiRage_Notify.Value then
            Library:Notify(text, 4)
        end
    end
    function AR.replicaShown()
        local selected = Options.Replicate_Features and Options.Replicate_Features.Value
        return Toggles.Replicate_Enabled ~= nil and Toggles.Replicate_Enabled.Value == true
            and type(selected) == "table" and selected["Anti > Anti Ragebot"] == true
    end
    AR.ui = { title = nil, detail = nil, progress = nil, who = nil, untilT = 0 }
    function AR.show(title, detail, progress, hold, who)
        local ui = AR.ui
        ui.title, ui.detail, ui.progress = title, detail, progress
        if who ~= nil then
            ui.who = who
        end
        ui.untilT = os.clock() + (hold or 0.4)
    end
    function AR.hudState()
        local ui = AR.ui
        if AR.dead or not Toggles.AntiRage_Enabled.Value or not Toggles.AntiRage_Hud.Value
            or ui.title == nil or os.clock() >= ui.untilT then
            return nil
        end
        return ui
    end
    local VIEW_NAME = "DHAntiRageView"
    local hiddenParts = {}
    local function showRealBody()
        for part in pairs(hiddenParts) do
            pcall(function()
                part.LocalTransparencyModifier = 0
            end)
            hiddenParts[part] = nil
        end
    end
    RunService_:BindToRenderStep(VIEW_NAME, Enum.RenderPriority.Camera.Value + 1, function()
        if AR.dead then
            return
        end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local camera = Workspace_.CurrentCamera
        if Spin.arAway and Spin.arView and root and camera and humanoid and camera.CameraSubject == humanoid
            and camera.CameraType ~= Enum.CameraType.Scriptable then
            local delta = Spin.arView.Position - root.Position
            if delta.Magnitude > 1 then
                camera.CFrame = camera.CFrame + delta
                camera.Focus = camera.Focus + delta
            end
        end
        local R = Spin.replicate
        if AR.evading and R and R.active and character then
            for _, part in ipairs(character:GetDescendants()) do
                if (part:IsA("BasePart") or part:IsA("Decal")) and part.Parent ~= R.clone then
                    part.LocalTransparencyModifier = 1
                    hiddenParts[part] = true
                end
            end
        elseif next(hiddenParts) then
            showRealBody()
        end
    end)
    AR.viewCleanup = function()
        pcall(function()
            RunService_:UnbindFromRenderStep(VIEW_NAME)
        end)
        showRealBody()
        Spin.arAway = false
    end
    local function rootOf(character)
        return character and character:FindFirstChild("HumanoidRootPart")
    end
    local function alive(character)
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            return false
        end
        local be = character:FindFirstChild("BodyEffects")
        local ko = be and be:FindFirstChild("K.O")
        return not (ko and ko.Value == true)
    end
    local function firing(character)
        local be = character and character:FindFirstChild("BodyEffects")
        local gf = be and be:FindFirstChild("GunFiring")
        return gf ~= nil and gf.Value == true
    end
    local function signalOn(name)
        local v = Options.AntiRage_Signals.Value
        return type(v) == "table" and v[name] == true
    end
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.RespectCanCollide = true
    local function clearLine(from, to, ignoreA, ignoreB)
        rayParams.FilterDescendantsInstances = { ignoreA, ignoreB, Workspace_.CurrentCamera }
        local hit = Workspace_:Raycast(from, to - from, rayParams)
        if not hit then
            return true
        end
        if hit.Instance.Transparency >= 0.9 then
            return true
        end
        return false
    end
    local function stat(p)
        local s = AR.stats[p]
        if not s then
            s = {
                score = 0, flagged = false, flagUntil = 0, reason = "",
                lastPos = nil, lastT = 0, lastYaw = nil,
                tpAt = -100, spinAt = -100, spinFrames = 0,
                orbitAt = -100, orbitFrames = 0, orbitAng = nil, orbitT = 0, radius = 999,
                visibleSince = nil, angles = {}, lastLos = 0,
                activeAt = -100, activeWhy = "", lastHitAt = -100, aims = {}, refound = 0, cameBackAt = -100,
            }
            AR.stats[p] = s
        end
        return s
    end
    AR.trail = {}
    AR.anchorPos = nil
    function AR.noteServer(pos)
        local trail = AR.trail
        local base = AR.anchorPos
        local far = base ~= nil and ((pos - base).Magnitude > 1500 or pos.Y < -250)
        trail[#trail + 1] = { pos, os.clock(), far }
        if #trail > 160 then
            table.remove(trail, 1)
        end
    end
    local function nearFarTrail(pos, within, age)
        local now = os.clock()
        local trail = AR.trail
        for i = #trail, 1, -1 do
            local e = trail[i]
            if now - e[2] > age then
                break
            end
            if e[3] and (e[1] - pos).Magnitude < within then
                return true
            end
        end
        return false
    end
    local function serverPos()
        local e = AR.trail[#AR.trail]
        return e and e[1]
    end
    local function markActive(p, s, why)
        s.activeAt = os.clock()
        s.activeWhy = why
        AR.lastThreat = p
    end
    AR.markActive = function(p, why)
        markActive(p, stat(p), why)
    end
    local function calmNeeded(s)
        return math.min(Options.AntiRage_Calm.Value * (2 ^ math.min(s.refound, 3)), 60)
    end
    function AR.activeThreat()
        local now = os.clock()
        local best, bestAt, bestLeft
        for p, s in pairs(AR.stats) do
            if p.Parent and p.Character and alive(p.Character) then
                local left = calmNeeded(s) - (now - s.activeAt)
                if left > 0 and (not bestAt or s.activeAt > bestAt) then
                    best, bestAt, bestLeft = p, s.activeAt, left
                end
            end
        end
        return best, best and AR.stats[best].activeWhy, bestLeft
    end
    function AR.isActive(p)
        local s = AR.stats[p]
        return s ~= nil and os.clock() - s.activeAt < calmNeeded(s)
    end
    local threatHealth
    local function threatTick()
        local now = os.clock()
        local character = player.Character
        local myRoot = rootOf(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not myRoot or not humanoid then
            threatHealth = nil
            return
        end
        if not AR.evading then
            AR.anchorPos = myRoot.Position
        end
        local hiddenNet = AR.evading and (rak.block or (AR.mode == "anchor" and myRoot.Anchored))
        if not hiddenNet then
            AR.noteServer(myRoot.Position)
        end
        local health = humanoid.Health
        if threatHealth and health < threatHealth - 0.5 then
            local be = character:FindFirstChild("BodyEffects")
            local ld = be and be:FindFirstChild("LastDamager")
            local model = ld and ld.Value
            local hitBy = model and Players_:GetPlayerFromCharacter(model)
            if hitBy and hitBy ~= player then
                local s = stat(hitBy)
                s.lastHitAt = now
                markActive(hitBy, s, "hitting you")
                AR.lastHitAt = now
                if AR.evading and (AR.mode == "rak" or AR.mode == "anchor") then
                    AR.hopNow = true
                end
                if not AR.evading and now - s.cameBackAt < 10 then
                    s.refound += 1
                    s.cameBackAt = -100
                end
            end
        end
        threatHealth = health
        local target = serverPos()
        for p, s in pairs(AR.stats) do
            local theirChar = p.Character
            local theirRoot = rootOf(theirChar)
            if p.Parent and theirRoot and alive(theirChar) and (s.flagged or now - s.lastHitAt < 30) then
                local pos = theirRoot.Position
                if AR.evading and nearFarTrail(pos, 300, 3) then
                    markActive(p, s, "chasing your ghost")
                end
                if AR.evading and AR.mode and GHOST.hopOnArrival then
                    local g = AR.trail[#AR.trail]
                    if g and g[3] and (pos - g[1]).Magnitude < GHOST.arriveRange then
                        local fbm = AR.fb
                        if AR.copyShot and fbm and fbm.target == p then
                            task.spawn(AR.copyShot, p)
                        end
                        if not (fbm and fbm.copyDeferUntil and now < fbm.copyDeferUntil) then
                            AR.hopNow = true
                        end
                    end
                end
                if firing(theirChar) then
                    local look = theirRoot.CFrame.LookVector
                    local trail = AR.trail
                    local aimed = false
                    for i = #trail, 1, -1 do
                        local e = trail[i]
                        if i < #trail and now - e[2] > GHOST.aimWindow then
                            break
                        end
                        local to = e[1] - pos
                        if to.Magnitude > 1 and math.deg(math.acos(math.clamp(look:Dot(to.Unit), -1, 1))) < 12 then
                            aimed = true
                            break
                        end
                    end
                    if aimed then
                        table.insert(s.aims, now)
                    end
                end
                while #s.aims > 0 and now - s.aims[1] > 1.5 do
                    table.remove(s.aims, 1)
                end
                if #s.aims >= 3 then
                    markActive(p, s, "shooting at you")
                end
            end
            if s.refound > 0 and now - s.activeAt > 120 then
                s.refound = 0
            end
        end
    end
    AR.threatConnection = RunService_.Heartbeat:Connect(function()
        if AR.dead or not Toggles.AntiRage_Enabled.Value then
            threatHealth = nil
            return
        end
        local now = os.clock()
        if now - (AR.lastThreatTick or 0) < 0.1 then
            return
        end
        AR.lastThreatTick = now
        local ok, err = pcall(threatTick)
        if not ok then
            warn("[AntiRage threat] " .. tostring(err))
        end
    end)
    local function flag(p, s, why)
        if not s.flagged then
            notify("Ragebot suspected: " .. p.Name .. " (" .. why .. ")")
        end
        s.flagged = true
        s.reason = why
        s.flagUntil = os.clock() + (Toggles.AntiRage_Remember.Value and cfg().remember or 15)
    end
    local function scoreHit(p, s, myRoot, damage)
        local now = os.clock()
        local character = p.Character
        local theirRoot = rootOf(character)
        if not theirRoot then
            return
        end
        local head = character:FindFirstChild("Head") or theirRoot
        local add, why = 0, nil
        if signalOn("Silent Hit") then
            local tool = character:FindFirstChildOfClass("Tool")
            if tool and tool:FindFirstChild("Ammo") and now - (s.lastFire or -100) > 0.5 then
                add += 6
                why = "silent gun hit"
            end
        end
        if signalOn("Impossible Hit") then
            local dist = (theirRoot.Position - myRoot.Position).Magnitude
            local tool = character:FindFirstChildOfClass("Tool")
            local rangeValue = tool and tool:FindFirstChild("Range")
            local range = rangeValue and rangeValue:IsA("ValueBase") and tonumber(rangeValue.Value) or 300
            local facing = s.angles[#s.angles] and s.angles[#s.angles][2] or 0
            if dist > range * 1.5 + 25 then
                add += 6
                why = "hit from out of range"
            elseif dist > 40 and facing > 100 then
                add += 3
                why = "hit while facing away"
            end
        end
        if signalOn("Through Wall") and not clearLine(head.Position, myRoot.Position, character, player.Character) then
            add += 3
            why = "hit through wall"
        end
        if signalOn("Instant Reaction") and s.visibleSince and now - s.visibleSince < 0.12 then
            add += 2
            why = why or "instant reaction"
        end
        if signalOn("Aim Snap") then
            local maxOld, cur = 0, nil
            for _, a in ipairs(s.angles) do
                if now - a[1] > 0.1 and now - a[1] < 0.5 then
                    maxOld = math.max(maxOld, a[2])
                end
                cur = a[2]
            end
            if cur and cur < 12 and maxOld > 70 then
                add += 1.5
                why = why or "aim snap"
            end
        end
        if signalOn("Teleporting") and now - s.tpAt < 2 then
            add += 2.5
            why = why or "teleporting"
        end
        if signalOn("Spinning") and now - s.spinAt < 2 then
            add += 2.5
            why = why or "spinning"
        end
        if signalOn("Damage Burst") then
            s.hits = s.hits or {}
            table.insert(s.hits, { now, damage or 0 })
            local sum = 0
            for i = #s.hits, 1, -1 do
                if now - s.hits[i][1] > 1 then
                    table.remove(s.hits, i)
                else
                    sum += s.hits[i][2]
                end
            end
            if sum >= 70 then
                add += 4
                why = why or "damage burst"
            elseif sum >= 35 then
                add += 2
                why = why or "damage burst"
            end
        end
        if signalOn("Orbiting") and now - s.orbitAt < 1.5 then
            add += 3
            why = why or "orbiting"
        end
        if add > 0 then
            s.score += add
            if s.score >= need() then
                flag(p, s, why)
            end
        end
    end
    local function groundPoint(pos)
        rayParams.FilterDescendantsInstances = { player.Character, Workspace_.CurrentCamera }
        local hit = Workspace_:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -90, 0), rayParams)
        if hit then
            return Vector3.new(pos.X, hit.Position.Y + 3.5, pos.Z)
        end
        return pos + Vector3.new(0, 3, 0)
    end
    local function chooseReturn(original, attackerRoot, range)
        if not attackerRoot then
            return original
        end
        local candidates = { original }
        local away = original - attackerRoot.Position
        away = Vector3.new(away.X, 0, away.Z)
        if away.Magnitude < 1 then
            away = Vector3.new(1, 0, 0)
        end
        table.insert(candidates, groundPoint(original + away.Unit * 45))
        local ignored = Workspace_:FindFirstChild("Ignored")
        local spawns = ignored and ignored:FindFirstChild("Spawn")
        if spawns then
            for _, sp in ipairs(spawns:GetChildren()) do
                if sp:IsA("BasePart") and (sp.Position - original).Magnitude < math.max(range or 0, 350) then
                    table.insert(candidates, sp.Position + Vector3.new(0, 4, 0))
                end
            end
        end
        local best, bestScore
        for _, c in ipairs(candidates) do
            local score = (c - attackerRoot.Position).Magnitude
            if not clearLine(attackerRoot.Position, c, attackerRoot.Parent, player.Character) then
                score += 60
            end
            if not bestScore or score > bestScore then
                best, bestScore = c, score
            end
        end
        return best
    end
    function AR.start(attacker, why)
        if AR.evading or os.clock() < AR.nextAt then
            return
        end
        local character = player.Character
        local root = rootOf(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or humanoid.Health <= 0 then
            return
        end
        AR.evading = true
        AR.forceEnd = false
        AR.anchorPos = root.Position
        AR.hopNow = false
        AR.hops = 0
        if attacker then
            AR.markActive(attacker, tostring(why))
        end
        AR.show("Hiding", tostring(why), nil, 1.5, attacker or false)
        if AR.resolver then
            pcall(AR.resolver.onActivate, attacker, why)
        end
        AR.mode = nil
        task.spawn(function()
            local original = root.CFrame
            local oldRate
            pcall(function()
                oldRate = getfflag("DFIntS2PhysicsSenderRate")
                setfflag("DFIntS2PhysicsSenderRate", tostring(GHOST.senderRate))
            end)
            local camera = Workspace_.CurrentCamera
            local savedCamType, savedCamCFrame = camera.CameraType, camera.CFrame
            local frozen = Toggles.AntiRage_FreezeCam.Value and not AR.replicaShown()
            if Spin.jitterActive then
                pcall(Spin.jitterRelease)
            end
            Spin.voidActive = true
            Spin.voidFake = original.Position
            local C = cfg()
            local desync = C.desync
            local useRak = AR.fixed.rakNet and rak.ready()
            if useRak then
                rak.attach()
            end
            local walkSpeed, jumpPower = humanoid.WalkSpeed, humanoid.JumpPower
            if walkSpeed < 1 then
                walkSpeed = 16
            end
            local pool = {}
            if C.flicker then
                table.insert(pool, "flicker")
            end
            if C.far then
                table.insert(pool, "far")
            end
            if C.void then
                table.insert(pool, "void")
            end
            if #pool == 0 then
                pool = { "far" }
            end
            local floorY = Workspace_.FallenPartsDestroyHeight + 30
            local extreme = false
            local function pick()
                local kind = pool[math.random(#pool)]
                local D = extreme and C.distance or math.min(C.distance, 1e6)
                local angle = math.random() * math.pi * 2
                local d
                if kind == "void" then
                    d = C.voidOffset * math.random()
                elseif kind == "far" then
                    d = D
                else
                    d = D * (0.05 + 0.95 * math.random())
                end
                local y = math.max(VOID_Y, floorY)
                if kind == "flicker" then
                    y = math.max(y + (math.random() - 0.5) * 60, floorY)
                end
                local x, z = math.cos(angle) * d, math.sin(angle) * d
                if kind ~= "void" and extreme and D >= 1e8 then
                    local roll = math.random(4)
                    local sign = math.random() < 0.5 and -1 or 1
                    if roll == 1 then
                        x = sign * D
                    elseif roll == 2 then
                        z = sign * D
                    elseif roll == 3 then
                        x, z = sign * D * 0.1, -sign * D * 0.1
                    end
                end
                return CFrame.new(original.X + x, y, original.Z + z)
                    * CFrame.Angles(math.random() * math.pi * 2, math.random() * math.pi * 2, math.random() * math.pi * 2)
            end
            local repick = #pool > 1 or pool[1] == "flicker"
            local parked = false
            local voidCF = pick()
            local nextPick = os.clock()
            local function apply()
                if AR.striking then
                    return
                end
                if repick and not parked and os.clock() >= nextPick then
                    voidCF = pick()
                    nextPick = os.clock() + 1 / C.rate
                end
                if root.Parent then
                    root.CFrame = voidCF
                    if parked then
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                    else
                        local dir = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
                        if voidCF.Position.Y < 0 then
                            dir = Vector3.new(dir.X, math.abs(dir.Y), dir.Z)
                        end
                        dir = dir.Magnitude > 1e-3 and dir.Unit or Vector3.yAxis
                        root.AssemblyLinearVelocity = dir * (extreme and C.vel or math.min(C.vel, 5e4)) * (0.2 + 0.8 * math.random())
                        root.AssemblyAngularVelocity = -dir * (50 + 950 * math.random())
                    end
                end
            end
            root.CFrame = voidCF
            root.AssemblyLinearVelocity = Vector3.zero
            local stepConn = RunService_.Stepped:Connect(apply)
            local saved = {}
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    saved[part] = part.CanCollide
                    part.CanCollide = false
                end
            end
            local hold = RunService_.Heartbeat:Connect(function()
                apply()
                if frozen and camera.CameraType ~= Enum.CameraType.Scriptable then
                    camera.CameraType = Enum.CameraType.Scriptable
                end
                if frozen then
                    camera.CFrame = savedCamCFrame
                end
            end)
            if frozen then
                camera.CameraType = Enum.CameraType.Scriptable
                camera.CFrame = savedCamCFrame
            end
            setStatus("Evading" .. (attacker and (" - dodging " .. attacker.Name) or ""))
            notify("Evading" .. (attacker and (" " .. attacker.Name) or "") .. " (" .. tostring(why) .. ")")
            local released = false
            local function release()
                if released then
                    return
                end
                released = true
                hold:Disconnect()
                stepConn:Disconnect()
                for part, can in pairs(saved) do
                    pcall(function()
                        part.CanCollide = can
                    end)
                end
                if frozen then
                    camera.CameraType = savedCamType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or savedCamType
                end
            end
            local theirRoot0 = attacker and attacker.Character and alive(attacker.Character) and rootOf(attacker.Character)
            local home = original.Position
            local driver, settle
            local hopping, hopBusy = false, false
            local ownsAnchor = false
            if not desync then
                AR.mode = "void"
            end
            if desync then
                task.wait(C.burst)
                parked = true
                voidCF = CFrame.new(voidCF.Position)
                task.wait(C.park)
                if root.Parent and humanoid.Health > 0 and not AR.dead then
                    if useRak then
                        local sent0, waited = rak.sent, os.clock()
                        while rak.sent - sent0 < 5 and os.clock() - waited < 1.5 and root.Parent and not AR.dead do
                            RunService_.Heartbeat:Wait()
                        end
                        rak.setBlock(true)
                        extreme = true
                        parked = false
                        nextPick = os.clock()
                        task.wait(math.max(C.park, 0.3))
                        parked = true
                        settle = RunService_.Heartbeat:Connect(function()
                            if root.Parent and root.AssemblyLinearVelocity.Magnitude > 300 then
                                root.AssemblyLinearVelocity = Vector3.zero
                                root.AssemblyAngularVelocity = Vector3.zero
                            end
                        end)
                    else
                        root.Anchored = true
                        ownsAnchor = true
                    end
                    local R = Spin.replicate
                    local back, facing = original.Position, original.Rotation
                    if R and R.active and R.pos then
                        back = R.pos
                        facing = CFrame.Angles(0, R.yaw or 0, 0)
                    end
                    home = back
                    release()
                    root.CFrame = CFrame.new(back) * facing
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    Spin.voidActive = false
                    Spin.voidFake = nil
                    AR.mode = useRak and "rak" or "anchor"
                    setStatus(useRak and "Desynced (RakNet) - the server sees you far away" or "Desynced - the server sees you far away")
                    if useRak then
                        hopping = true
                        task.spawn(function()
                            while hopping and not AR.dead and root.Parent do
                                local fastGhost = AR.fixed.fastGhost
                                local hopAt = os.clock() + (fastGhost and (GHOST.gapMin + math.random() * (GHOST.gapMax - GHOST.gapMin))
                                    or (0.15 + math.random() * 0.2))
                                repeat
                                    RunService_.Heartbeat:Wait()
                                until not hopping or os.clock() >= hopAt or AR.hopNow
                                AR.hopNow = false
                                if not hopping or AR.dead or not root.Parent then
                                    break
                                end
                                while hopping and not AR.dead and root.Parent and AR.baitHold and AR.baitHold() do
                                    RunService_.Heartbeat:Wait()
                                end
                                if not hopping or AR.dead or not root.Parent then
                                    break
                                end
                                if AR.fightWindow or AR.striking or os.clock() < (AR.holdHops or 0) then
                                    continue
                                end
                                hopBusy = true
                                AR.hopBusy = true
                                local realCF, realV = root.CFrame, root.AssemblyLinearVelocity
                                Spin.arView = realCF
                                Spin.arAway = true
                                local a, k = math.random() * math.pi * 2, math.random(3)
                                local d = (k == 1) and (2e5 + 8e5 * math.random())
                                    or (k == 2) and (2000 + 40000 * math.random())
                                    or (2e4 + 1.8e5 * math.random())
                                local gy = (k == 2) and (5000 + 40000 * math.random()) or -400
                                if fastGhost then
                                    d = ghostDist()
                                    gy = math.random() < GHOST.skyShare
                                        and (GHOST.skyMinY + (GHOST.skyMaxY - GHOST.skyMinY) * math.random())
                                        or GHOST.floorY
                                end
                                local ghost = CFrame.new(original.X + math.cos(a) * d, gy, original.Z + math.sin(a) * d)
                                local function put()
                                    if root.Parent then
                                        root.CFrame = ghost
                                        root.AssemblyLinearVelocity = Vector3.zero
                                    end
                                end
                                put()
                                local hold = RunService_.Heartbeat:Connect(put)
                                local hold2 = RunService_.Stepped:Connect(put)
                                local sent0, began = rak.sent, os.clock()
                                rak.setBlock(false)
                                while rak.sent - sent0 < (fastGhost and GHOST.packets or 2) and os.clock() - began < 0.4 and root.Parent do
                                    RunService_.Heartbeat:Wait()
                                end
                                rak.setBlock(true)
                                AR.noteServer(ghost.Position)
                                hold:Disconnect()
                                hold2:Disconnect()
                                if root.Parent then
                                    root.CFrame = realCF
                                    root.AssemblyLinearVelocity = realV
                                end
                                AR.hops = (AR.hops or 0) + 1
                                Spin.arAway = false
                                hopBusy = false
                                AR.hopBusy = false
                            end
                            Spin.arAway = false
                            hopBusy = false
                            AR.hopBusy = false
                        end)
                    end
                    if not useRak then
                        hopping = true
                        task.spawn(function()
                            while hopping and not AR.dead and root.Parent do
                                local hopAt = os.clock() + GHOST.anchorGapMin + math.random() * (GHOST.anchorGapMax - GHOST.anchorGapMin)
                                repeat
                                    RunService_.Heartbeat:Wait()
                                until not hopping or os.clock() >= hopAt or AR.hopNow
                                AR.hopNow = false
                                if not hopping or AR.dead or not root.Parent then
                                    break
                                end
                                local on = AR.fixed.fastGhost
                                while on and hopping and not AR.dead and root.Parent and AR.baitHold and AR.baitHold() do
                                    RunService_.Heartbeat:Wait()
                                end
                                if not hopping or AR.dead or not root.Parent then
                                    break
                                end
                                if not on or AR.fightWindow or AR.striking or os.clock() < (AR.holdHops or 0) then
                                    continue
                                end
                                hopBusy = true
                                AR.hopBusy = true
                                local realCF = root.CFrame
                                Spin.arView = realCF
                                Spin.arAway = true
                                local a = math.random() * math.pi * 2
                                local d = ghostDist()
                                local gy = math.random() < GHOST.skyShare
                                    and (GHOST.skyMinY + (GHOST.skyMaxY - GHOST.skyMinY) * math.random())
                                    or GHOST.floorY
                                local ghost = CFrame.new(original.X + math.cos(a) * d, gy, original.Z + math.sin(a) * d)
                                local function put()
                                    if root.Parent then
                                        root.CFrame = ghost
                                        root.AssemblyLinearVelocity = Vector3.zero
                                        root.AssemblyAngularVelocity = Vector3.zero
                                    end
                                end
                                put()
                                local hold = RunService_.Heartbeat:Connect(put)
                                local hold2 = RunService_.Stepped:Connect(put)
                                local ok, err = pcall(function()
                                    root.Anchored = false
                                    task.wait(GHOST.anchorHold)
                                end)
                                if root.Parent then
                                    root.Anchored = true
                                end
                                AR.noteServer(ghost.Position)
                                hold:Disconnect()
                                hold2:Disconnect()
                                if root.Parent then
                                    root.CFrame = realCF
                                    root.AssemblyLinearVelocity = Vector3.zero
                                    root.AssemblyAngularVelocity = Vector3.zero
                                end
                                if not ok then
                                    warn("[AntiRage] ghost hop: " .. tostring(err))
                                end
                                AR.hops = (AR.hops or 0) + 1
                                Spin.arAway = false
                                hopBusy = false
                                AR.hopBusy = false
                            end
                            Spin.arAway = false
                            hopBusy = false
                            AR.hopBusy = false
                        end)
                    end
                    local vy, yaw = 0, select(2, original:ToOrientation())
                    if not useRak then driver = RunService_.Heartbeat:Connect(function(dt)
                        if not root.Parent or AR.striking or hopBusy then
                            return
                        end
                        dt = math.min(dt, 0.1)
                        local pos = root.Position
                        local feet = humanoid.HipHeight + root.Size.Y / 2
                        local dir = humanoid.MoveDirection
                        local flat = Vector3.new(dir.X, 0, dir.Z)
                        local target = pos + flat * walkSpeed * dt
                        target = antiClipStep(character, humanoid, root, target)
                        rayParams.FilterDescendantsInstances = { character, Workspace_.CurrentCamera }
                        local hit = Workspace_:Raycast(Vector3.new(target.X, pos.Y + 2, target.Z), Vector3.new(0, -400, 0), rayParams)
                        local groundY = hit and hit.Position.Y + feet or -1e9
                        local grounded = pos.Y <= groundY + 0.15 and vy <= 0
                        if grounded and humanoid.Jump then
                            vy = math.max(jumpPower, 50)
                            grounded = false
                        end
                        if not grounded then
                            vy -= 196.2 * dt
                        else
                            vy = 0
                        end
                        local y = math.max(pos.Y + vy * dt, groundY)
                        if y == groundY then
                            vy = 0
                        end
                        if flat.Magnitude > 0.05 then
                            local want = math.atan2(-flat.X, -flat.Z)
                            local diff = (want - yaw + math.pi) % (2 * math.pi) - math.pi
                            yaw += diff * (1 - math.exp(-dt * 14))
                        end
                        root.CFrame = CFrame.new(target.X, y, target.Z) * CFrame.Angles(0, yaw, 0)
                    end) end
                end
            end
            local started = os.clock()
            local endReason = "nobody is after you any more"
            while true do
                task.wait(0.1)
                local now = os.clock()
                local elapsed = now - started
                if not root.Parent or humanoid.Health <= 0 or AR.dead or not Toggles.AntiRage_Enabled.Value then
                    endReason = nil
                    break
                end
                if AR.forceEnd then
                    endReason = "you asked to come back"
                    break
                end
                if AR.striking then
                    continue
                end
                local who, what, left = AR.activeThreat()
                if who then
                    local fb = AR.fight
                    local fighting = fb and Toggles.FightBack_Enabled.Value and fb.target == who
                    setStatus(string.format("Hidden from %s: %s%s. Back after %.1fs calm (%ds hidden)",
                        who.Name, what, fighting and ", fighting back" or "", math.max(left, 0), elapsed))
                    local s = AR.stats[who]
                    local total = s and calmNeeded(s) or Options.AntiRage_Calm.Value
                    AR.show(fighting and "Hidden, fighting back" or "Hidden",
                        string.format("%s, back in %.1fs", what, math.max(left, 0)),
                        1 - math.clamp(left / math.max(total, 0.1), 0, 1), nil, who)
                    if elapsed > 900 then
                        endReason = "15 min limit"
                        break
                    end
                    continue
                end
                if elapsed >= C.min then
                    break
                end
                setStatus(string.format("Hidden (%.1fs)", elapsed))
                AR.show("Hidden", "calm, coming back", math.clamp(elapsed / C.min, 0, 1))
            end
            for _, s in pairs(AR.stats) do
                if os.clock() - s.activeAt < 60 then
                    s.cameBackAt = os.clock()
                end
            end
            if endReason then
                notify("Back: " .. endReason)
                AR.show("Back", endReason, 1, 2.5)
            end
            hopping = false
            do
                local waited = os.clock()
                while (hopBusy or AR.fightWindow or AR.striking) and os.clock() - waited < 4 do
                    task.wait()
                end
            end
            rak.setBlock(false)
            if settle then
                local conn = settle
                task.delay(1, function()
                    conn:Disconnect()
                end)
            end
            release()
            pcall(function()
                if oldRate then
                    setfflag("DFIntS2PhysicsSenderRate", tostring(oldRate))
                end
            end)
            if driver then
                driver:Disconnect()
            end
            if ownsAnchor and root.Parent then
                root.Anchored = false
                root.AssemblyLinearVelocity = Vector3.zero
                if humanoid.WalkSpeed < 1 then
                    humanoid.WalkSpeed = walkSpeed
                end
            end
            if not desync then
                release()
                if root.Parent and humanoid.Health > 0 then
                    local theirRoot = attacker and attacker.Character and alive(attacker.Character) and rootOf(attacker.Character)
                    local back = chooseReturn(original.Position, theirRoot, C.returnRange)
                    root.CFrame = CFrame.new(back) * original.Rotation
                    root.AssemblyLinearVelocity = Vector3.zero
                end
            end
            Spin.voidActive = false
            Spin.voidFake = nil
            AR.evading = false
            AR.mode = nil
            if not rak.calibrating then
                rak.detach()
            end
            AR.nextAt = os.clock() + 0.3
            if attacker then
                local s = stat(attacker)
                s.score = 0
                s.visibleSince = nil
                if not Toggles.AntiRage_Remember.Value then
                    s.flagged = false
                end
            end
            setStatus("Idle")
        end)
    end
    local lastSample = 0
    function AR.update(dt)
        if not Toggles.AntiRage_Enabled.Value then
            AR.lastHealth = nil
            return
        end
        local character = player.Character
        local myRoot = rootOf(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not myRoot or not humanoid or AR.evading then
            AR.lastHealth = humanoid and humanoid.Health or nil
            return
        end
        local now = os.clock()
        local myHead = character:FindFirstChild("Head") or myRoot
        local decay = math.exp(-dt / 15)
        for _, p in ipairs(Players_:GetPlayers()) do
            if p ~= player then
                local theirChar = p.Character
                local theirRoot = rootOf(theirChar)
                local s = AR.stats[p]
                if theirRoot and alive(theirChar) and (theirRoot.Position - myRoot.Position).Magnitude < 900 then
                    s = s or stat(p)
                    s.score *= decay
                    if s.flagged and now > s.flagUntil then
                        s.flagged = false
                    end
                    local pos = theirRoot.Position
                    if s.lastPos and now - s.lastT > 0 then
                        local step = (pos - s.lastPos).Magnitude
                        local sdt = now - s.lastT
                        local seated = theirChar:FindFirstChildOfClass("Humanoid") and theirChar:FindFirstChildOfClass("Humanoid").Sit
                        if step > 25 and step / sdt > 300 and not seated then
                            s.tpAt = now
                        end
                        local look = theirRoot.CFrame.LookVector
                        local yaw = math.atan2(-look.X, -look.Z)
                        if s.lastYaw then
                            local d = math.abs((yaw - s.lastYaw + math.pi) % (2 * math.pi) - math.pi)
                            if math.deg(d) / sdt > 1800 then
                                s.spinFrames += 1
                                if s.spinFrames >= 3 then
                                    s.spinAt = now
                                end
                            else
                                s.spinFrames = 0
                            end
                        end
                        s.lastYaw = yaw
                    end
                    s.lastPos, s.lastT = pos, now
                    if firing(theirChar) then
                        s.lastFire = now
                    end
                    local rel = pos - myRoot.Position
                    local flat = Vector3.new(rel.X, 0, rel.Z)
                    s.radius = flat.Magnitude
                    if signalOn("Orbiting") and s.radius < 40 and s.radius > 1 then
                        local ang = math.atan2(flat.Z, flat.X)
                        local odt = now - s.orbitT
                        if s.orbitAng and odt > 0 and odt < 0.2 then
                            local d = math.abs((ang - s.orbitAng + math.pi) % (2 * math.pi) - math.pi)
                            if math.deg(d) / odt > 420 then
                                s.orbitFrames = math.min(s.orbitFrames + 1, 30)
                            else
                                s.orbitFrames = math.max(0, s.orbitFrames - 1)
                            end
                            if s.orbitFrames >= 4 then
                                s.orbitAt = now
                                s.score += 6 * dt
                                if s.score >= need() then
                                    flag(p, s, "orbiting you")
                                end
                            end
                        end
                        s.orbitAng, s.orbitT = ang, now
                    else
                        s.orbitAng, s.orbitFrames = nil, 0
                    end
                    local toMe = myRoot.Position - pos
                    toMe = Vector3.new(toMe.X, 0, toMe.Z)
                    local look = theirRoot.CFrame.LookVector
                    look = Vector3.new(look.X, 0, look.Z)
                    local angleToMe = 180
                    if toMe.Magnitude > 0.1 and look.Magnitude > 0.1 then
                        angleToMe = math.deg(math.acos(math.clamp(look.Unit:Dot(toMe.Unit), -1, 1)))
                    end
                    table.insert(s.angles, { now, angleToMe })
                    while #s.angles > 0 and now - s.angles[1][1] > 0.7 do
                        table.remove(s.angles, 1)
                    end
                    if now - s.lastLos > 0.08 then
                        s.lastLos = now
                        local head = theirChar:FindFirstChild("Head") or theirRoot
                        if (head.Position - myHead.Position).Magnitude < 500 and clearLine(head.Position, myHead.Position, theirChar, character) then
                            s.visibleSince = s.visibleSince or now
                        else
                            s.visibleSince = nil
                        end
                    end
                    local lockedOn = (firing(theirChar) and angleToMe < 20) or now - s.orbitAt < 0.4
                        or (now - s.tpAt < 0.5 and s.radius < 40)
                    if s.flagged and lockedOn
                        and (pos - myRoot.Position).Magnitude < LOCK_RANGE then
                        if now - s.cameBackAt < 10 then
                            s.refound += 1
                            s.cameBackAt = -100
                        end
                        AR.start(p, "lock-on from " .. p.Name)
                        return
                    end
                elseif s and s.visibleSince then
                    s.visibleSince = nil
                end
            end
        end
        if Toggles.AntiRage_Remember.Value then
            for p, s in pairs(AR.stats) do
                if s.flagged and p.Parent and p.Character and alive(p.Character) and now - s.activeAt < 1 then
                    AR.start(p, p.Name .. " is still after you")
                    return
                end
            end
        end
        local health = humanoid.Health
        if AR.lastHealth and health < AR.lastHealth - 0.5 and health > 0 then
            local be = character:FindFirstChild("BodyEffects")
            local ld = be and be:FindFirstChild("LastDamager")
            local model = ld and ld.Value
            local attacker = model and Players_:GetPlayerFromCharacter(model)
            if attacker and attacker ~= player then
                local s = stat(attacker)
                AR.lastAttacker, AR.lastAttackedAt = attacker, os.clock()
                scoreHit(attacker, s, myRoot, AR.lastHealth - health)
                if s.flagged then
                    AR.lastHealth = health
                    AR.start(attacker, s.reason)
                    return
                end
            end
        end
        AR.lastHealth = health
        if now - lastSample > 0.5 then
            lastSample = now
            local names = {}
            for p, s in pairs(AR.stats) do
                if s.flagged and p.Parent then
                    table.insert(names, p.Name)
                end
            end
            setStatus(#names > 0 and ("Flagged: " .. table.concat(names, ", ")) or "Watching")
        end
    end
    local RSCFG = {
        bufferSeconds = 0.5,
        sampleHz = 90,
        trackRefresh = 0.25,
        minSamples = 8,
        minSpan = 0.2,
        analysisInterval = 0.05,
        rttScale = 1.0,
        interpDelay = 0.10,
        extraLead = 0.0,
        maxLead = 0.45,
        fallbackRtt = 0.12,
        trendSeconds = 0.5,
        trendSource = "positions",
        maxTrendSpeed = 80,
        maxExtrapolate = 10,
        maxOffsetFromVisible = 16,
        useVertical = false,
        stablePositionBlend = 1.0,
        jitterStepSpeed = 150,
        jitterSpikeCount = 6,
        teleportStepStuds = 12,
        flickerReturnShare = 0.15,
        distrustHold = 0.6,
        robustKeepMin = 1.5,
        robustKeepMult = 2,
        distrustMaxOffset = 10,
        oscEnabled = true,
        oscPeriodMin = 0.14,
        oscPeriodMax = 0.9,
        oscMinCycles = 1.5,
        oscMinAmp = 0.8,
        oscMaxAmp = 14,
        oscMinR2 = 0.5,
        oscTrustR2 = 0.75,
        oscLineRatio = 0.35,
        oscMaxCyclesAhead = 1.5,
        oscScanSteps = 20,
        windowGate = true,
        windowMaxSpeed = 6,
        windowMaxPathSpeed = 10,
        windowOscillation = true,
        windowSwing = true,
        windowBlockOnJitter = false,
        partialStrike = false,
        strikeGuard = true,
        strikeVoidMargin = 20,
        flightGate = true,
        flightFarStuds = 300,
        flightForceAfter = 0,
        stillGate = true,
        stillSeconds = 0.4,
        stillRadius = 25,
        stillForceAfter = 0,
        copyShot = true,
        copyRangeShare = 0.9,
        copyAimMax = 22,
        copyMinGap = 0.25,
        copyHold = 0.04,
        copyAfterHop = 0.03,
        copyAimCenter = true,
        copyCenterMax = 90,
        copyArrive = 100,
        copyBait = true,
        copyBaitHold = 0.9,
        copyBaitMinDamage = 60,
        copyBaitFullKit = true,
        copyNeedHeavy = true,
        copyTaps = 2,
        copyTapSpread = 17,
        copyTapOffset = 25,
        copyRetryTries = 0,
        copyRetryGap = 0.06,
        copyRetryWindow = 0.35,
        copyFireMax = 110,
        copySettle = 0,
        gunCooldowns = { Rifle = 1.3, Flintlock = 2, Revolver = 0.2, AUG = 0.05 },
        burstShots = 3,
        burstRepeat = 0.6,
        windowForceAfter = 0.7,
        parkWindow = false,
        parkNear = 100,
        parkDwell = 0.2,
        parkStill = 3,
        parkWaitMax = 1.5,
        parkRetry = 1.0,
        parkFallbackAfter = 2,
        recordStrikes = true,
        strikeFile = "astral_dahood_antirage_strikes2.csv",
        maxStrikeLines = 2000,
        recordShots = true,
        shotFile = "astral_dahood_antirage_shots2.csv",
        recordCloud = true,
        cloudFile = "astral_dahood_antirage_cloud.csv",
        cloudMaxSince = 2.0,
        cloudMaxDist = 250,
        maxCloudLines = 12000,
        maxShotLines = 4000,
        afterShotFrom = 0.04,
        shotMemory = 1.5,
        exposureGuard = 0.35,
        commitSeconds = 0.15,
        commitMaxSpeed = 5,
        commitRatio = 0.5,
        commitBaselineMin = 6,
        spreadEnabled = true,
        spreadOrder = { "center", "ahead", "behind", "left", "right" },
        spreadAhead = 1.5,
        spreadBehind = 1.5,
        spreadSide = 1.5,
        spreadOscFrac = 0.6,
        spreadMaxExtent = 12,
        spreadMaxDistance = 70,
        spreadShotgunPellets = true,
        spreadWideHalf = 2.5,
        spreadWideOrder = { "near", "far", "center", "ahead", "behind" },
        spreadWideOscOrder = { "center", "near", "far", "ahead", "behind" },
        shotSignal = "GunFiring",
        fireIntervalSamples = 6,
        fireIntervalMax = 2.5,
        detectSlowSec = 0.3,
        hitAttributeSec = 0.5,
        fightIdleSec = 20,
        logShots = true,
        logFile = "astral_dahood_antirage_fights3.csv",
        recordTrack = true,
        trackFile = "astral_dahood_antirage_track.csv",
        trackHz = 10,
        maxTrackRows = 900,
        maxTrackLines = 8000,
        recordSamples = true,
        samplesFile = "astral_dahood_antirage_samples.csv",
        maxSampleLines = 4000,
    }
    local TAU = math.pi * 2
    local function newTrack(cap)
        return {
            cap = cap, n = 0, head = 0, version = 0, lastSampleT = -100, distrustUntil = -100,
            t = table.create(cap, 0), x = table.create(cap, 0), y = table.create(cap, 0), z = table.create(cap, 0),
            vx = table.create(cap, 0), vy = table.create(cap, 0), vz = table.create(cap, 0),
            fit = {}, fit2 = {}, an = { valid = false, at = -100, version = -1 }, out = {},
        }
    end
    local function clearTrack(tr)
        tr.n, tr.head, tr.version, tr.lastSampleT, tr.distrustUntil = 0, 0, 0, -100, -100
        tr.an.valid, tr.an.at, tr.an.version = false, -100, -1
    end
    local function slot(tr, i)
        return (tr.head - tr.n + i - 1) % tr.cap + 1
    end
    local function pushSample(tr, t, pos, vel)
        local h = tr.head % tr.cap + 1
        tr.head = h
        tr.t[h], tr.x[h], tr.y[h], tr.z[h] = t, pos.X, pos.Y, pos.Z
        tr.vx[h], tr.vy[h], tr.vz[h] = vel.X, vel.Y, vel.Z
        if tr.n < tr.cap then
            tr.n += 1
        end
        tr.version += 1
        tr.lastSampleT = t
    end
    local function regress(tr, j0, jn, out, mask)
        local cnt = 0
        local st, sx, sy, sz = 0, 0, 0, 0
        for i = j0, jn do
            if not mask or mask[i] then
                local k = slot(tr, i)
                st += tr.t[k]
                sx += tr.x[k]
                sy += tr.y[k]
                sz += tr.z[k]
                cnt += 1
            end
        end
        if cnt < 2 then
            out.tm, out.xm, out.ym, out.zm, out.vx, out.vy, out.vz = tr.t[slot(tr, jn)], tr.x[slot(tr, jn)], tr.y[slot(tr, jn)], tr.z[slot(tr, jn)], 0, 0, 0
            return out
        end
        local tm, xm, ym, zm = st / cnt, sx / cnt, sy / cnt, sz / cnt
        local stt, stx, sty, stz = 0, 0, 0, 0
        for i = j0, jn do
            if not mask or mask[i] then
                local k = slot(tr, i)
                local dt = tr.t[k] - tm
                stt += dt * dt
                stx += dt * (tr.x[k] - xm)
                sty += dt * (tr.y[k] - ym)
                stz += dt * (tr.z[k] - zm)
            end
        end
        out.tm, out.xm, out.ym, out.zm = tm, xm, ym, zm
        if stt > 1e-6 then
            out.vx, out.vy, out.vz = stx / stt, sty / stt, stz / stt
        else
            out.vx, out.vy, out.vz = 0, 0, 0
        end
        return out
    end
    local OT, OS = {}, {}
    local MASK, RES, SORT = {}, {}, {}
    local function sinFit(m, omega, sy, ssy, sst)
        local sc, ss, scc, sss, scs, syc, sys = 0, 0, 0, 0, 0, 0, 0
        for i = 1, m do
            local ph = omega * OT[i]
            local c, s = math.cos(ph), math.sin(ph)
            local y = OS[i]
            sc += c
            ss += s
            scc += c * c
            sss += s * s
            scs += c * s
            syc += y * c
            sys += y * s
        end
        local d1 = scc * sss - scs * scs
        local det = m * d1 - sc * (sc * sss - scs * ss) + ss * (sc * scs - scc * ss)
        if math.abs(det) < 1e-9 then
            return nil
        end
        local c0 = (sy * d1 - sc * (syc * sss - scs * sys) + ss * (syc * scs - scc * sys)) / det
        local a = (m * (syc * sss - scs * sys) - sy * (sc * sss - scs * ss) + ss * (sc * sys - syc * ss)) / det
        local b = (m * (scc * sys - syc * scs) - sc * (sc * sys - syc * ss) + sy * (sc * scs - scc * ss)) / det
        local sse = ssy - (c0 * sy + a * syc + b * sys)
        return 1 - sse / sst, c0, a, b
    end
    local function buildSway(tr, first, n, tN, tm, xm, zm, vx, vz, ux, uz)
        local sy, ssy, smin, smax = 0, 0, math.huge, -math.huge
        for i = first, n do
            local k = slot(tr, i)
            local dtm = tr.t[k] - tm
            local rx = tr.x[k] - (xm + vx * dtm)
            local rz = tr.z[k] - (zm + vz * dtm)
            local sw = rx * ux + rz * uz
            local j = i - first + 1
            OT[j], OS[j] = tr.t[k] - tN, sw
            sy += sw
            ssy += sw * sw
            if sw < smin then
                smin = sw
            end
            if sw > smax then
                smax = sw
            end
        end
        return sy, ssy, smin, smax
    end
    local function analyse(tr, t, cfg)
        local an = tr.an
        if an.version == tr.version or t - an.at < cfg.analysisInterval then
            return an
        end
        an.at, an.version, an.valid, an.cut = t, tr.version, false, false
        local n = tr.n
        if n < cfg.minSamples then
            return an
        end
        local tN = tr.t[slot(tr, n)]
        local first = n
        for i = n - 1, 1, -1 do
            if tN - tr.t[slot(tr, i)] > cfg.bufferSeconds then
                break
            end
            first = i
        end
        local big2 = cfg.teleportStepStuds * cfg.teleportStepStuds
        local lastBig, runStart, prevBig = 0, 0, -10
        for i = first + 1, n do
            local ka, kb = slot(tr, i - 1), slot(tr, i)
            local dx, dy, dz = tr.x[kb] - tr.x[ka], tr.y[kb] - tr.y[ka], tr.z[kb] - tr.z[ka]
            if dx * dx + dy * dy + dz * dz > big2 then
                if i ~= prevBig + 1 then
                    runStart = i - 1
                end
                lastBig, prevBig = i, i
            end
        end
        if lastBig > 0 then
            local kp = slot(tr, lastBig)
            local px, pz = tr.x[kp], tr.z[kp]
            local near2 = (cfg.teleportStepStuds * 0.5) ^ 2
            local pre, nearCount = runStart - first + 1, 0
            for i = first, runStart do
                local k = slot(tr, i)
                local ex, ez = tr.x[k] - px, tr.z[k] - pz
                if ex * ex + ez * ez <= near2 then
                    nearCount += 1
                end
            end
            if pre < 3 or nearCount < 2 or nearCount / pre < cfg.flickerReturnShare then
                first = lastBig
                an.cut = true
            end
        end
        local m = n - first + 1
        local span = tN - tr.t[slot(tr, first)]
        if m < cfg.minSamples or span < cfg.minSpan then
            return an
        end
        local jT = n
        for i = n - 1, first, -1 do
            if tN - tr.t[slot(tr, i)] > cfg.trendSeconds then
                break
            end
            jT = i
        end
        if n - jT < 2 then
            return an
        end
        local fit = regress(tr, jT, n, tr.fit)
        an.tm, an.xm, an.ym, an.zm = fit.tm, fit.xm, fit.ym, fit.zm
        an.lvx, an.lvy, an.lvz = fit.vx, fit.vy, fit.vz
        local tvx, tvy, tvz = fit.vx, fit.vy, fit.vz
        if cfg.trendSource ~= "positions" then
            local sx, sy, sz, cnt = 0, 0, 0, 0
            local limit = cfg.maxTrendSpeed * cfg.maxTrendSpeed
            for i = jT, n do
                local k = slot(tr, i)
                local rx, rz = tr.vx[k], tr.vz[k]
                if rx * rx + rz * rz <= limit then
                    sx += rx
                    sy += tr.vy[k]
                    sz += rz
                    cnt += 1
                end
            end
            if cnt > 0 then
                local w = cfg.trendSource == "reported" and 1 or 0.5
                tvx = tvx * (1 - w) + sx / cnt * w
                tvy = tvy * (1 - w) + sy / cnt * w
                tvz = tvz * (1 - w) + sz / cnt * w
            end
        end
        local speed = math.sqrt(tvx * tvx + tvz * tvz)
        if speed > cfg.maxTrendSpeed then
            local k = cfg.maxTrendSpeed / speed
            tvx, tvz, speed = tvx * k, tvz * k, cfg.maxTrendSpeed
        end
        an.vx, an.vy, an.vz, an.netSpeed = tvx, tvy, tvz, speed
        local path, rawSpikes, maxStep = 0, 0, 0
        local k0 = slot(tr, first)
        local px, py, pz, pt = tr.x[k0], tr.y[k0], tr.z[k0], tr.t[k0]
        for i = first + 1, n do
            local k = slot(tr, i)
            local x, y, z, tt = tr.x[k], tr.y[k], tr.z[k], tr.t[k]
            local dx, dy, dz = x - px, y - py, z - pz
            local dh = math.sqrt(dx * dx + dz * dz)
            local d3 = math.sqrt(dh * dh + dy * dy)
            local dt = tt - pt
            path += dh
            if d3 > maxStep then
                maxStep = d3
            end
            if dt > 0.004 and dh > 0.4 and dh / dt > cfg.jitterStepSpeed then
                rawSpikes += 1
            end
            px, py, pz, pt = x, y, z, tt
        end
        an.pathSpeed, an.maxStep = path / math.max(span, 1e-3), maxStep
        an.osc, an.oscSeen, an.r2, an.amp, an.range, an.period = false, false, 0, 0, 0, 0
        an.omega, an.c0, an.a, an.b, an.ux, an.uz = 0, 0, 0, 0, 1, 0
        local cxx, cxz, czz = 0, 0, 0
        for i = first, n do
            local k = slot(tr, i)
            local dtm = tr.t[k] - fit.tm
            local rx = tr.x[k] - (fit.xm + fit.vx * dtm)
            local rz = tr.z[k] - (fit.zm + fit.vz * dtm)
            cxx += rx * rx
            cxz += rx * rz
            czz += rz * rz
        end
        local theta = 0.5 * math.atan2(2 * cxz, cxx - czz)
        local ux, uz = math.cos(theta), math.sin(theta)
        local mid, diff = (cxx + czz) * 0.5, math.sqrt(((cxx - czz) * 0.5) ^ 2 + cxz * cxz)
        local lam1, lam2 = mid + diff, mid - diff
        an.ux, an.uz = ux, uz
        local sy, ssy, smin, smax = buildSway(tr, first, n, tN, fit.tm, fit.xm, fit.zm, fit.vx, fit.vz, ux, uz)
        local sst = ssy - sy * sy / m
        an.range = (smax - smin) * 0.5
        an.lo, an.hi = smin, smax
        local lineLike = lam1 > 1e-6 and lam2 <= cfg.oscLineRatio * lam1
        an.oscSeen = lineLike and an.range >= cfg.oscMinAmp
        if cfg.oscEnabled and an.oscSeen and sst > 1e-6 then
            local pMin = cfg.oscPeriodMin
            local pMax = math.min(cfg.oscPeriodMax, span / cfg.oscMinCycles)
            if pMax > pMin * 1.05 then
                local steps = math.max(cfg.oscScanSteps, 4)
                local ratio = pMax / pMin
                local bestR2, bestP, bc, ba, bb = -1, 0, 0, 0, 0
                for j = 0, steps - 1 do
                    local p = pMin * ratio ^ (j / (steps - 1))
                    local r2, c0, a, b = sinFit(m, TAU / p, sy, ssy, sst)
                    if r2 and r2 > bestR2 then
                        bestR2, bestP, bc, ba, bb = r2, p, c0, a, b
                    end
                end
                if bestP > 0 then
                    local lo, hi = math.max(bestP * 0.92, pMin * 0.9), bestP * 1.08
                    for j = 0, 7 do
                        local p = lo + (hi - lo) * j / 7
                        local r2, c0, a, b = sinFit(m, TAU / p, sy, ssy, sst)
                        if r2 and r2 > bestR2 then
                            bestR2, bestP, bc, ba, bb = r2, p, c0, a, b
                        end
                    end
                    local amp = math.sqrt(ba * ba + bb * bb)
                    an.r2, an.amp, an.period, an.omega = bestR2, amp, bestP, TAU / bestP
                    an.c0, an.a, an.b = bc, ba, bb
                    an.osc = bestR2 >= cfg.oscMinR2 and amp >= cfg.oscMinAmp and amp <= cfg.oscMaxAmp
                end
            end
        end
        if an.osc then
            local cnt, st, sx, sz = 0, 0, 0, 0
            for i = first, n do
                local k = slot(tr, i)
                local tau = tr.t[k] - tN
                local sw = an.a * math.cos(an.omega * tau) + an.b * math.sin(an.omega * tau)
                st += tr.t[k]
                sx += tr.x[k] - ux * sw
                sz += tr.z[k] - uz * sw
                cnt += 1
            end
            local tm3, xm3, zm3 = st / cnt, sx / cnt, sz / cnt
            local stt, stx, stz = 0, 0, 0
            for i = first, n do
                local k = slot(tr, i)
                local tau = tr.t[k] - tN
                local sw = an.a * math.cos(an.omega * tau) + an.b * math.sin(an.omega * tau)
                local dt = tr.t[k] - tm3
                stt += dt * dt
                stx += dt * (tr.x[k] - ux * sw - xm3)
                stz += dt * (tr.z[k] - uz * sw - zm3)
            end
            if stt > 1e-6 then
                local vx3, vz3 = stx / stt, stz / stt
                local sy2, ssy2, smin2, smax2 = buildSway(tr, first, n, tN, tm3, xm3, zm3, vx3, vz3, ux, uz)
                local sst2 = ssy2 - sy2 * sy2 / m
                if sst2 > 1e-6 then
                    local r2b, c0b, ab, bb = sinFit(m, an.omega, sy2, ssy2, sst2)
                    if r2b and r2b >= cfg.oscMinR2 then
                        an.tm, an.xm, an.zm, an.lvx, an.lvz = tm3, xm3, zm3, vx3, vz3
                        an.r2, an.c0, an.a, an.b = r2b, c0b, ab, bb
                        an.amp = math.sqrt(ab * ab + bb * bb)
                        an.range = (smax2 - smin2) * 0.5
                        an.lo, an.hi = smin2, smax2
                        if cfg.trendSource == "positions" then
                            local sp = math.sqrt(vx3 * vx3 + vz3 * vz3)
                            local k = sp > cfg.maxTrendSpeed and cfg.maxTrendSpeed / sp or 1
                            an.vx, an.vz, an.netSpeed = vx3 * k, vz3 * k, sp * k
                        end
                    end
                end
            end
        end
        local spikes = rawSpikes
        if an.osc and an.r2 >= cfg.oscTrustR2 then
            spikes = 0
        elseif an.osc then
            spikes = 0
            local qpx, qpz, qpt
            for i = first, n do
                local k = slot(tr, i)
                local dtm = tr.t[k] - an.tm
                local tau = tr.t[k] - tN
                local sFit = an.c0 + an.a * math.cos(an.omega * tau) + an.b * math.sin(an.omega * tau)
                local qx = tr.x[k] - (an.xm + an.lvx * dtm) - ux * sFit
                local qz = tr.z[k] - (an.zm + an.lvz * dtm) - uz * sFit
                if qpt then
                    local dt = tr.t[k] - qpt
                    local dh = math.sqrt((qx - qpx) ^ 2 + (qz - qpz) ^ 2)
                    if dt > 0.004 and dh > 0.4 and dh / dt > cfg.jitterStepSpeed then
                        spikes += 1
                    end
                end
                qpx, qpz, qpt = qx, qz, tr.t[k]
            end
        end
        an.spikes = spikes
        if spikes >= cfg.jitterSpikeCount then
            tr.distrustUntil = tN + cfg.distrustHold
        end
        an.robust = false
        if tN < tr.distrustUntil then
            local base = fit
            for _ = 1, 2 do
                local cnt = 0
                for i = first, n do
                    local k = slot(tr, i)
                    local dtm = tr.t[k] - base.tm
                    local rx = tr.x[k] - (base.xm + base.vx * dtm)
                    local ry = tr.y[k] - (base.ym + base.vy * dtm)
                    local rz = tr.z[k] - (base.zm + base.vz * dtm)
                    cnt += 1
                    RES[cnt] = math.sqrt(rx * rx + ry * ry + rz * rz)
                    SORT[cnt] = RES[cnt]
                end
                for i = cnt + 1, #SORT do
                    SORT[i] = nil
                end
                table.sort(SORT)
                local limit = math.max(cfg.robustKeepMin, cfg.robustKeepMult * SORT[(cnt + 1) // 2])
                local kept = 0
                for i = 1, cnt do
                    local keep = RES[i] <= limit
                    MASK[first + i - 1] = keep
                    if keep then
                        kept += 1
                    end
                end
                if kept < 4 or kept >= cnt then
                    break
                end
                base = regress(tr, first, n, tr.fit2, MASK)
                an.robust = true
            end
            if an.robust then
                an.tm, an.xm, an.ym, an.zm = base.tm, base.xm, base.ym, base.zm
                an.lvx, an.lvy, an.lvz = base.vx, base.vy, base.vz
                if cfg.trendSource == "positions" then
                    local sp = math.sqrt(base.vx * base.vx + base.vz * base.vz)
                    local k = sp > cfg.maxTrendSpeed and cfg.maxTrendSpeed / sp or 1
                    an.vx, an.vy, an.vz, an.netSpeed = base.vx * k, base.vy, base.vz * k, sp * k
                end
            end
        end
        an.tN, an.m, an.span, an.valid = tN, m, span, true
        return an
    end
    local function predictAim(an, jittery, t, lead, cfg, vis, out)
        local tf = t + lead
        local lx = an.xm + an.lvx * (tf - an.tm)
        local lz = an.zm + an.lvz * (tf - an.tm)
        out.axX, out.axZ, out.half, out.r2, out.amp, out.period = an.ux, an.uz, 0, an.r2, an.amp, an.period
        local y = vis.Y
        if cfg.useVertical then
            y += math.clamp(an.vy * lead, -cfg.maxExtrapolate, cfg.maxExtrapolate)
        end
        out.y = y
        if not jittery and an.osc and lead <= an.period * cfg.oscMaxCyclesAhead then
            local tau = tf - an.tN
            local s = an.c0 + an.a * math.cos(an.omega * tau) + an.b * math.sin(an.omega * tau)
            s = math.clamp(s, an.lo, an.hi)
            out.mode, out.x, out.z = "osc", lx + an.ux * s, lz + an.uz * s
            local mid, half = (an.hi + an.lo) * 0.5, math.min((an.hi - an.lo) * 0.5, cfg.spreadMaxExtent)
            out.lx, out.lz, out.lo, out.hi, out.ext = lx, lz, mid - half, mid + half, half
            return out
        end
        if not jittery and an.oscSeen then
            out.mode, out.x, out.z = "center", lx, lz
            out.half = math.min(an.range, cfg.spreadMaxExtent)
            local mid, half = (an.hi + an.lo) * 0.5, out.half
            out.lx, out.lz, out.lo, out.hi, out.ext = lx, lz, mid - half, mid + half, half
            return out
        end
        local dx, dz = an.vx * lead, an.vz * lead
        local mag = math.sqrt(dx * dx + dz * dz)
        if mag > cfg.maxExtrapolate then
            local k = cfg.maxExtrapolate / mag
            dx, dz = dx * k, dz * k
        end
        local fx = an.xm + an.lvx * (t - an.tm)
        local fz = an.zm + an.lvz * (t - an.tm)
        local bx, bz = fx, fz
        if jittery then
            out.half = math.min(an.range, cfg.spreadMaxExtent)
        else
            bx = fx + (vis.X - fx) * cfg.stablePositionBlend
            bz = fz + (vis.Z - fz) * cfg.stablePositionBlend
        end
        out.mode, out.x, out.z = jittery and "distrust" or "trend", bx + dx, bz + dz
        out.lx, out.lz, out.lo, out.hi, out.ext = out.x, out.z, -out.half, out.half, out.half
        return out
    end
    local function pathSpeedBetween(tr, tA, tB)
        local path = 0
        local tFirst, tLast, px, pz
        for i = 1, tr.n do
            local k = slot(tr, i)
            local tt = tr.t[k]
            if tt >= tA and tt <= tB then
                if px then
                    local dx, dz = tr.x[k] - px, tr.z[k] - pz
                    path += math.sqrt(dx * dx + dz * dz)
                else
                    tFirst = tt
                end
                px, pz, tLast = tr.x[k], tr.z[k], tt
            end
        end
        if not tFirst or tLast - tFirst < 0.03 then
            return nil
        end
        return path / (tLast - tFirst)
    end
    local function selfTest()
        local cfg = RSCFG
        local rng = Random.new(7)
        local results = {}
        local function run(name, gen, lead)
            local tr = newTrack(math.ceil(cfg.bufferSeconds * cfg.sampleHz) + 4)
            local t0, dt = 100, 1 / 75
            local count = math.floor(cfg.bufferSeconds / dt) + 4
            for i = 0, count do
                local x, z = gen(i * dt, i)
                pushSample(tr, t0 + i * dt, Vector3.new(x, 5, z), Vector3.zero)
            end
            local tNow = tr.lastSampleT
            local an = analyse(tr, tNow, cfg)
            local jittery = tNow < tr.distrustUntil
            local vx, vz = gen(tNow - t0, -1)
            local visible = Vector3.new(vx, 5, vz)
            local tx, tz = gen(tNow - t0 + lead, -1)
            local truth = Vector3.new(tx, 5, tz)
            local entry = { name = name, valid = an.valid }
            if an.valid then
                local out = predictAim(an, jittery, tNow, lead, cfg, visible, tr.out)
                local pos = Vector3.new(out.x, out.y, out.z)
                entry.mode, entry.jittery = out.mode, jittery
                entry.period, entry.amp, entry.r2 = an.period, an.amp, an.r2
                entry.err = (pos - truth).Magnitude
                entry.errVisible = (visible - truth).Magnitude
                entry.better = entry.err < entry.errVisible
            end
            results[#results + 1] = entry
        end
        local noise = function(a)
            return (rng:NextNumber() - 0.5) * 2 * a
        end
        run("straight 12 studs/s", function(s)
            return 12 * s, 0
        end, 0.14)
        run("strafe 3 studs, 0.30 s, running 6 studs/s", function(s)
            return 6 * s, 3 * math.sin(TAU * s / 0.30 + 0.7)
        end, 0.14)
        run("strafe with noise", function(s, i)
            local n = i >= 0 and noise(0.15) or 0
            return 6 * s + n, 4 * math.sin(TAU * s / 0.34 + 2.0) + n
        end, 0.14)
        run("triangle strafe 16 studs/s, 0.30 s, running 6 studs/s", function(s)
            local ph = (s / 0.30) % 1
            local tri = ph < 0.5 and (4 * ph - 1) or (3 - 4 * ph)
            return 6 * s, 1.2 * tri
        end, 0.14)
        run("big strafe 9 studs, 0.30 s (peak speed about 190 studs/s)", function(s)
            return 6 * s, 9 * math.sin(TAU * s / 0.30 + 1.3)
        end, 0.14)
        run("hard flicker +-8.5 studs, 0.30 s, soft edges", function(s)
            return 0, 8.5 * math.clamp(6 * math.sin(TAU * s / 0.30 + 0.4), -1, 1)
        end, 0.14)
        run("hard flicker +-8.5 studs along z while running 6 studs/s along x", function(s)
            return 6 * s, 8.5 * math.clamp(6 * math.sin(TAU * s / 0.30 + 2.1), -1, 1)
        end, 0.14)
        run("hard flicker +-8.5 studs, 0.36 s (slower)", function(s)
            return 0, 8.5 * math.clamp(6 * math.sin(TAU * s / 0.36 + 1.0), -1, 1)
        end, 0.14)
        run("teleport 40 studs, then stands (0.25 s ago)", function(s)
            return s < 0.30 and 0 or 40, 0
        end, 0.14)
        run("teleport spikes", function(s, i)
            local spike = (i >= 0 and i % 4 == 0) and 9 or 0
            return 10 * s + spike, spike
        end, 0.14)
        run("aliased flicker (+-3 studs every sample)", function(s, i)
            local sign = (i >= 0 and i % 2 == 0) and 1 or -1
            if i < 0 then
                sign = math.floor(s * 75 + 0.5) % 2 == 0 and 1 or -1
            end
            return 0, 3 * sign
        end, 0.14)
        return results
    end
    local StatsService_ = game:GetService("Stats")
    local RS = {
        cfg = RSCFG, tracks = {}, list = {}, count = 0, pool = {}, keep = {},
        cap = math.ceil(RSCFG.bufferSeconds * RSCFG.sampleHz) + 4,
        lastRefresh = -100, rtt = RSCFG.fallbackRtt, rttAt = -100,
        fight = nil, fights = {}, lines = {}, lastHealth = nil, wasEvading = false,
    }
    AR.resolver = RS
    RS.selfTest = selfTest
    RS.analyse = function(p)
        local tr = RS.tracks[p]
        return tr and analyse(tr, os.clock(), RSCFG) or nil
    end
    local function resolverOn()
        return AR.fixed.resolver == true
    end
    local function debugOn()
        return AR.fixed.debug == true
    end
    function RS.forcedHit()
        return AR.fixed.forcedHit == true
    end
    local function dlog(fmt, ...)
        if not debugOn() then
            return
        end
        local line = "[AR-resolver] " .. string.format(fmt, ...)
        print(line)
        local lines = RS.lines
        lines[#lines + 1] = line
        if #lines > 100 then
            table.remove(lines, 1)
        end
    end
    local function readRtt()
        local item = RS.pingItem
        if item == nil then
            local ok, found = pcall(function()
                return StatsService_.Network.ServerStatsItem["Data Ping"]
            end)
            item = ok and found or false
            RS.pingItem = item
        end
        if item then
            local ok, ms = pcall(item.GetValue, item)
            if ok and type(ms) == "number" and ms > 0 then
                return ms / 1000
            end
        end
        local ok, one = pcall(player.GetNetworkPing, player)
        if ok and type(one) == "number" and one > 0 then
            return one * 2
        end
        return RSCFG.fallbackRtt
    end
    function RS.lead()
        local c = RSCFG
        if RS.leadOverride then
            return RS.leadOverride
        end
        return math.clamp(RS.rtt * c.rttScale + c.interpDelay + c.extraLead, 0, c.maxLead)
    end
    local function takeTrack(p)
        local tr = table.remove(RS.pool)
        if not tr or tr.cap ~= RS.cap then
            tr = newTrack(RS.cap)
            tr.shotT, tr.ivs = {}, {}
        end
        clearTrack(tr)
        tr.player, tr.root, tr.est = p, nil, tr.est or {}
        tr.shotCount, tr.lastShotAt, tr.interval, tr.toolCooldown, tr.single = 0, -100, nil, nil, false
        tr.wasFiring, tr.lastShotCount, tr.commits, tr.shots = false, nil, 0, 0
        tr.altLast = nil
        return tr
    end
    function RS.refresh(t)
        RS.lastRefresh = t
        local keep = RS.keep
        table.clear(keep)
        for p, s in pairs(AR.stats) do
            local char = p.Character
            if s.flagged and p.Parent and char and alive(char) and rootOf(char) then
                keep[p] = true
                if not RS.tracks[p] then
                    RS.tracks[p] = takeTrack(p)
                end
            end
        end
        local list, n = RS.list, 0
        for p, tr in pairs(RS.tracks) do
            if keep[p] then
                n += 1
                list[n] = tr
            else
                RS.tracks[p] = nil
                tr.player = nil
                RS.pool[#RS.pool + 1] = tr
            end
        end
        for i = n + 1, #list do
            list[i] = nil
        end
        RS.count = n
    end
    function RS.dropAll()
        for p, tr in pairs(RS.tracks) do
            RS.tracks[p] = nil
            tr.player = nil
            RS.pool[#RS.pool + 1] = tr
        end
        table.clear(RS.list)
        RS.count = 0
    end
    function RS.active(p)
        if not p or not resolverOn() then
            return false
        end
        local s = AR.stats[p]
        if not (s and s.flagged) then
            return false
        end
        if not RS.tracks[p] then
            RS.refresh(os.clock())
        end
        return RS.tracks[p] ~= nil
    end
    function RS.estimate(p, lead, t)
        local tr = RS.tracks[p]
        local char = p and p.Character
        local root = char and rootOf(char)
        if not tr or not root then
            return nil
        end
        t = t or os.clock()
        lead = lead or RS.lead()
        local vis = root.Position
        local est = tr.est
        est.visible, est.lead, est.half, est.offsetName = vis, lead, 0, "center"
        est.lx, est.lz, est.lo, est.hi, est.ext = vis.X, vis.Z, 0, 0, 0
        est.axX, est.axZ, est.r2, est.amp, est.period = 1, 0, 0, 0, 0
        est.vx, est.vz, est.netSpeed, est.pathSpeed = 0, 0, 0, 0
        local an = analyse(tr, t, RSCFG)
        local jittery = t < tr.distrustUntil
        est.jittery = jittery
        if not an.valid then
            local v = root.AssemblyLinearVelocity
            local d = Vector3.new(v.X, 0, v.Z) * lead
            if d.Magnitude > RSCFG.maxExtrapolate then
                d = d.Unit * RSCFG.maxExtrapolate
            end
            est.mode, est.root = an.cut and "fresh" or "visible", vis + d
            return est
        end
        local out = predictAim(an, jittery, t, lead, RSCFG, vis, tr.out)
        local pos = Vector3.new(out.x, out.y, out.z)
        local off = pos - vis
        local mag = off.Magnitude
        if mag ~= mag or mag == math.huge then
            pos, out.mode = vis, "visible"
        elseif out.mode == "distrust" and mag > RSCFG.distrustMaxOffset then
            pos = vis + off.Unit * RSCFG.distrustMaxOffset
        elseif mag > RSCFG.maxOffsetFromVisible then
            pos = vis + off.Unit * RSCFG.maxOffsetFromVisible
        end
        est.mode, est.root, est.half = out.mode, pos, out.half
        est.lx, est.lz, est.lo, est.hi, est.ext = out.lx or pos.X, out.lz or pos.Z, out.lo or 0, out.hi or 0, out.ext or 0
        est.axX, est.axZ, est.r2, est.amp, est.period = out.axX, out.axZ, out.r2, out.amp, out.period
        est.vx, est.vz, est.netSpeed, est.pathSpeed = an.vx, an.vz, an.netSpeed, an.pathSpeed
        return est
    end
    local function spreadOffset(name, fwd, side, sideStuds, nearOff, farOff)
        local c = RSCFG
        if name == "ahead" then
            return fwd * c.spreadAhead
        elseif name == "behind" then
            return -fwd * c.spreadBehind
        elseif name == "left" then
            return side * sideStuds
        elseif name == "right" then
            return -side * sideStuds
        elseif name == "near" then
            return nearOff
        elseif name == "far" then
            return farOff
        end
        return Vector3.zero
    end
    local PELLET_POINTS = {}
    function RS.aim(p, head, index, t, pelletCount)
        local est = RS.estimate(p, nil, t)
        local root = p and rootOf(p.Character)
        if not est or not root or not head then
            return nil
        end
        local c = RSCFG
        local center = head.Position + (est.root - root.Position)
        local myRoot = RS.aimFrom and { Position = RS.aimFrom } or rootOf(player.Character)
        local wide = c.spreadEnabled and est.ext >= c.spreadWideHalf
        local order = wide and (est.mode == "osc" and c.spreadWideOscOrder or c.spreadWideOrder) or c.spreadOrder
        local count = #order
        if not (c.spreadEnabled and count > 0 and myRoot and (center - myRoot.Position).Magnitude <= c.spreadMaxDistance) then
            return center, nil, est
        end
        local fwd, side
        if est.mode == "osc" or est.mode == "center" or est.half > 0 then
            side = Vector3.new(est.axX, 0, est.axZ)
            fwd = Vector3.new(-est.axZ, 0, est.axX)
        elseif est.netSpeed > 1 then
            fwd = Vector3.new(est.vx, 0, est.vz).Unit
            side = Vector3.new(-fwd.Z, 0, fwd.X)
        else
            local away = Vector3.new(center.X - myRoot.Position.X, 0, center.Z - myRoot.Position.Z)
            fwd = away.Magnitude > 1e-3 and away.Unit or Vector3.new(1, 0, 0)
            side = Vector3.new(-fwd.Z, 0, fwd.X)
        end
        local nearOff, farOff = Vector3.zero, Vector3.zero
        if wide then
            local axis = Vector3.new(est.axX, 0, est.axZ)
            local vs = (est.visible.X - est.lx) * est.axX + (est.visible.Z - est.lz) * est.axZ
            local nearEnd, farEnd = est.hi, est.lo
            if math.abs(vs - est.lo) < math.abs(vs - est.hi) then
                nearEnd, farEnd = est.lo, est.hi
            end
            local base = Vector3.new(est.lx - est.root.X, 0, est.lz - est.root.Z)
            nearOff = base + axis * nearEnd
            farOff = base + axis * farEnd
        end
        local sideStuds = math.min(math.max(c.spreadSide, est.half * c.spreadOscFrac), c.spreadMaxExtent)
        local first = (index - 1) % count + 1
        est.offsetName = order[first]
        local point = center + spreadOffset(order[first], fwd, side, sideStuds, nearOff, farOff)
        if not pelletCount then
            return point, nil, est
        end
        for k = 1, pelletCount do
            if c.spreadShotgunPellets then
                PELLET_POINTS[k] = center + spreadOffset(order[(first + k - 2) % count + 1], fwd, side, sideStuds, nearOff, farOff)
            else
                PELLET_POINTS[k] = point
            end
        end
        return point, PELLET_POINTS, est
    end
    local SHOT_RING = 12
    local function pushShot(tr, t)
        local a, n = tr.shotT, tr.shotCount
        if n >= SHOT_RING then
            for i = 1, SHOT_RING - 1 do
                a[i] = a[i + 1]
            end
            a[SHOT_RING] = t
        else
            n += 1
            tr.shotCount = n
            a[n] = t
        end
        local ivs, m = tr.ivs, 0
        for i = n - 1, 1, -1 do
            local d = a[i + 1] - a[i]
            if d > RSCFG.fireIntervalMax then
                break
            end
            m += 1
            ivs[m] = d
            if m >= RSCFG.fireIntervalSamples then
                break
            end
        end
        for i = m + 1, #ivs do
            ivs[i] = nil
        end
        if m > 0 then
            table.sort(ivs)
            tr.interval = ivs[(m + 1) // 2]
        else
            tr.interval = nil
        end
    end
    local function shotEdge(tr, char)
        if RSCFG.shotSignal == "GunShotChanges" then
            local be = char:FindFirstChild("BodyEffects")
            local v = be and be:FindFirstChild("GunShotChanges")
            local cur = v and tonumber(v.Value)
            local edge = cur ~= nil and tr.lastShotCount ~= nil and cur ~= tr.lastShotCount
            tr.lastShotCount = cur
            return edge
        end
        local on = firing(char)
        local edge = on and not tr.wasFiring
        tr.wasFiring = on
        return edge
    end
    local function noteShot(tr, t, char, root)
        local c = RSCFG
        local base = pathSpeedBetween(tr, t - c.bufferSeconds, t - c.commitSeconds)
        local pre = pathSpeedBetween(tr, t - c.commitSeconds, t)
        local committed = base ~= nil and pre ~= nil and base >= c.commitBaselineMin and pre <= base * c.commitRatio
        if committed then
            tr.commits += 1
        end
        pushShot(tr, t)
        tr.shots += 1
        tr.lastShotAt = t
        local tool = char:FindFirstChildOfClass("Tool")
        tr.single = tool ~= nil and tool:FindFirstChild("GunClientAutomatic") == nil
        local cd = tool and tool:FindFirstChild("ShootingCooldown")
        tr.toolCooldown = cd and cd:IsA("ValueBase") and tonumber(cd.Value) or nil
        local myRoot = rootOf(player.Character)
        local atUs = false
        if myRoot then
            local to = myRoot.Position - root.Position
            if to.Magnitude > 1 then
                atUs = math.deg(math.acos(math.clamp(root.CFrame.LookVector:Dot(to.Unit), -1, 1))) < 30
            end
        end
        if RS.fight and RS.fight.enemy == tr.player then
            RS.fight.enemyShots += 1
        end
        dlog("%s fired (shot %d, interval %s, cooldown %s, %s%s, facing you: %s)", tr.player.Name, tr.shots,
            tr.interval and string.format("%.2fs", tr.interval) or "?",
            tr.toolCooldown and string.format("%.2fs", tr.toolCooldown) or "?",
            tr.single and "single fire" or "automatic", committed and ", lock commit" or "", tostring(atUs))
    end
    function RS.window(p, t)
        local c = RSCFG
        if not c.windowGate then
            return true, "gate off"
        end
        local tr = RS.tracks[p]
        local char = p and p.Character
        if not tr or not char then
            return true, "untracked"
        end
        t = t or os.clock()
        local an = analyse(tr, t, c)
        if not an.valid then
            if c.flightGate and AR.evading then
                local er = rootOf(char)
                local home = AR.anchorPos
                if er and home and (er.Position - home).Magnitude > c.flightFarStuds then
                    return false, an.cut and "in flight" or "landing"
                end
            end
            return true, an.cut and "just teleported" or "no history"
        end
        if t < tr.distrustUntil and c.windowBlockOnJitter then
            return false, "jittering"
        end
        local since = t - tr.lastShotAt
        local interval = tr.interval or tr.toolCooldown
        if tr.single and interval and interval >= c.exposureGuard * 1.5 and since <= interval * 1.5 then
            if interval - since < c.exposureGuard then
                return false, "their next shot is due"
            end
            if since >= c.afterShotFrom then
                local recent = pathSpeedBetween(tr, t - c.commitSeconds, t)
                if recent and recent <= c.commitMaxSpeed then
                    return true, "lock commit"
                end
                return true, "after their shot"
            end
        elseif since >= c.afterShotFrom and since <= c.shotMemory and not tr.single and interval == nil then
            return true, "after their shot"
        end
        if c.windowSwing then
            local be = char:FindFirstChild("BodyEffects")
            local atk = be and be:FindFirstChild("Attacking")
            if atk and atk.Value == true then
                return true, "mid-swing"
            end
        end
        if an.netSpeed <= c.windowMaxSpeed and an.pathSpeed <= c.windowMaxPathSpeed then
            return true, "low velocity"
        end
        if c.windowOscillation and an.osc then
            return true, "regular oscillation"
        end
        return false, "unpredictable"
    end
    function RS.dwell(p, t, radius)
        local tr = RS.tracks[p]
        if not tr or tr.n < 2 then
            return 0
        end
        t = t or os.clock()
        local kN = slot(tr, tr.n)
        local x, y, z, tN = tr.x[kN], tr.y[kN], tr.z[kN], tr.t[kN]
        if t - tN > 0.3 then
            return 0
        end
        local r2 = radius * radius
        local oldest = tN
        for i = tr.n - 1, 1, -1 do
            local k = slot(tr, i)
            local dx, dy, dz = tr.x[k] - x, tr.y[k] - y, tr.z[k] - z
            if dx * dx + dy * dy + dz * dz > r2 then
                break
            end
            oldest = tr.t[k]
        end
        return t - oldest
    end
    function RS.parked(p, t)
        local c = RSCFG
        local char = p and p.Character
        local root = char and rootOf(char)
        local g = AR.trail[#AR.trail]
        if not root or not g or not g[3] then
            return false, "no copy", math.huge
        end
        local d = (root.Position - g[1]).Magnitude
        if d > c.parkNear then
            return false, "not on your copy", d
        end
        if RS.dwell(p, t, c.parkStill) < c.parkDwell then
            return false, "landing", d
        end
        return true, "parked on your copy", d
    end
    function RS.logStrike(row)
        if not (debugOn() and RSCFG.recordStrikes) or type(appendfile) ~= "function" or type(isfile) ~= "function" then
            return
        end
        if (RS.strikeLines or 0) >= RSCFG.maxStrikeLines then
            return
        end
        RS.strikeLines = (RS.strikeLines or 0) + 1
        pcall(function()
            if not isfile(RSCFG.strikeFile) then
                appendfile(RSCFG.strikeFile, "time,strike,window,copy_dist_studs,park_wait_s,dist_to_enemy_at_fire,enemy_drift_at_fire,expose_ms,shots_fired,enemy_hp_before,enemy_hp_after,rtt_ms,desync_mode,ghost_range,hops_so_far,enemy_y\n")
            end
            local function n(v)
                return tonumber(v) or -1
            end
            appendfile(RSCFG.strikeFile, string.format("%s,%.0f,%s,%.0f,%.2f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%s,%s,%.0f,%.0f\n",
                tostring(row.time), n(row.n), (tostring(row.why):gsub(",", ";")), n(row.park), n(row.wait), n(row.dist), n(row.drift),
                n(row.expose), n(row.fired), n(row.tough0), n(row.tough1), n(row.rtt), tostring(row.mode or "-"),
                (tostring(row.range or "-"):gsub(",", ";")), n(row.hops), row.pos0 and row.pos0.Y or 0))
        end)
    end
    local function beginFight(enemy, t, cause)
        local f = {
            enemy = enemy, name = enemy and enemy.Name or "?", startT = t, lastEvent = t, cause = cause,
            firstDamageAt = nil, firstDamage = 0, activatedAt = nil, activationWhy = nil, gap = nil,
            strikes = 0, forced = 0, waited = 0, shots = 0, hitShots = 0, hits = 0,
            damageDealt = 0, damageTaken = 0, otherDamage = 0, enemyShots = 0,
            modes = {}, pending = {}, lastTough = nil, lastHitEvent = -100,
            blocked = {}, firstStrikeAt = nil, foundAfter = nil, modeAt = nil, altShots = 0, lastHoldT = nil,
            track = {}, trackT = -1, loadedAt = nil, ghostFast = false,
            rtt = RS.rtt, lead = RS.lead(),
        }
        RS.fight = f
        dlog("fight started vs %s (%s)", f.name, cause)
        return f
    end
    function RS.onActivate(attacker, why)
        if not debugOn() then
            return
        end
        local t = os.clock()
        local f = RS.fight or beginFight(attacker, t, "activation")
        if f.enemy == nil and attacker then
            f.enemy, f.name = attacker, attacker.Name
        end
        f.lastEvent = t
        if f.activatedAt then
            return
        end
        f.activatedAt, f.activationWhy = t, tostring(why)
        f.ammoStart = RS.ammoText()
        f.ghostFast = AR.fixed.fastGhost == true
        if f.firstDamageAt then
            f.gap = t - f.firstDamageAt
            if f.gap > RSCFG.detectSlowSec then
                dlog("DETECTION SLOW: %.0f ms from first damage to activation (limit %.0f ms), trigger: %s",
                    f.gap * 1000, RSCFG.detectSlowSec * 1000, f.activationWhy)
                notify(string.format("Anti Ragebot activation took %.0f ms after the first hit", f.gap * 1000))
            else
                dlog("activation %.0f ms after first damage, trigger: %s", f.gap * 1000, f.activationWhy)
            end
        else
            dlog("activation before any damage (remembered flag or lock-on), trigger: %s", f.activationWhy)
        end
    end
    function RS.onStrike(target, why, forced, waited)
        if not debugOn() then
            return
        end
        local t = os.clock()
        local f = RS.fight or beginFight(target, t, "strike")
        f.lastEvent = t
        RS.lastWhy = tostring(why)
        f.strikes += 1
        f.waited += waited or 0
        if not f.firstStrikeAt then
            f.firstStrikeAt = t
        end
        if forced then
            f.forced += 1
        end
        if RSCFG.logShots then
            dlog("strike %d on %s: window = %s, waited %.2fs", f.strikes, target.Name, tostring(why), waited or 0)
        end
    end
    local function hpOf(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local be = char and char:FindFirstChild("BodyEffects")
        local armor = be and be:FindFirstChild("Armor")
        return (hum and hum.Health or 0) + (armor and tonumber(armor.Value) or 0)
    end
    function RS.trackShot(target, tool, est, aim, head, f)
        if not (RSCFG.recordShots and debugOn()) or type(appendfile) ~= "function" or type(isfile) ~= "function" then
            return
        end
        if (RS.shotLines or 0) >= RSCFG.maxShotLines or not head then
            return
        end
        RS.shotLines = (RS.shotLines or 0) + 1
        local char = target and target.Character
        local myRoot = player.Character and rootOf(player.Character)
        local seen0 = head.Position
        local point = aim or seen0
        local g = AR.trail[#AR.trail]
        local rec = {
            time = os.date("%H:%M:%S"), strike = f and f.strikes or 0, shot = f and f.shots or 0, tool = tool.Name,
            window = RS.lastWhy or "-", mode = est and est.mode or "raw",
            range = AR.fixed.ghostRange or "-", desync = AR.evading and AR.mode or "-",
            shift = (point - seen0).Magnitude,
            distMe = RS.shotOrigin and (RS.shotOrigin - point).Magnitude or (myRoot and (myRoot.Position - point).Magnitude or -1),
            copy = g and (seen0 - g[1]).Magnitude or -1, sinceHop = g and (os.clock() - g[2]) * 1000 or -1,
            rtt = RS.rtt * 1000, lead = RS.lead() * 1000, hp0 = hpOf(char),
            ammo0 = tonumber(tool.Ammo.Value) or -1, hop = g and (g[2] % 1000) or -1,
        }
        task.spawn(function()
            local t0 = os.clock()
            local errs, p3 = {}, nil
            for i, m in ipairs({ 0.1, 0.2, 0.3, 0.4, 0.5 }) do
                while os.clock() - t0 < m do
                    RunService_.Heartbeat:Wait()
                end
                local pos = head.Parent and head.Position or nil
                errs[i] = pos and (pos - point).Magnitude or -1
                if i == 3 then
                    p3 = pos
                end
            end
            while os.clock() - t0 < 0.8 do
                RunService_.Heartbeat:Wait()
            end
            rec.hp1 = hpOf(char)
            rec.ammo1 = tool.Parent and tonumber(tool.Ammo.Value) or -1
            rec.move300 = p3 and (p3 - seen0).Magnitude or -1
            rec.errs = errs
            pcall(function()
                if not isfile(RSCFG.shotFile) then
                    appendfile(RSCFG.shotFile, "time,strike,shot,tool,window,mode,ghost_range,desync_mode,shift_studs,dist_me_to_aim,copy_dist,since_hop_ms,rtt_ms,lead_ms,err_100,err_200,err_300,err_400,err_500,move_300,hp_before,hp_after_800ms,ammo_before,ammo_after_800ms,hop_id\n")
                end
                appendfile(RSCFG.shotFile, string.format("%s,%.0f,%.0f,%s,%s,%s,%s,%s,%.1f,%.0f,%.0f,%.0f,%.0f,%.0f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.0f,%.0f,%.0f,%.0f,%.2f\n",
                    rec.time, rec.strike, rec.shot, (rec.tool:gsub(",", ";")), (tostring(rec.window):gsub(",", ";")), tostring(rec.mode),
                    (tostring(rec.range):gsub(",", ";")), tostring(rec.desync), rec.shift, rec.distMe, rec.copy, rec.sinceHop, rec.rtt, rec.lead,
                    errs[1], errs[2], errs[3], errs[4], errs[5], rec.move300, rec.hp0, rec.hp1, rec.ammo0, rec.ammo1, rec.hop))
            end)
        end)
    end
    function RS.onShot(target, tool, est, aim, head)
        if not debugOn() then
            return
        end
        local t = os.clock()
        local f = RS.fight or beginFight(target, t, "shot")
        f.lastEvent = t
        f.shots += 1
        local pend = f.pending
        pend[#pend + 1] = { t = t, hit = false }
        if #pend > 24 then
            table.remove(pend, 1)
        end
        local mode = est and est.mode or "raw"
        f.modes[mode] = (f.modes[mode] or 0) + 1
        if RSCFG.logShots then
            if est and aim and head then
                dlog("shot %d (%s): mode=%s offset=%s shift=%.1f studs from visible head, jitter=%s amp=%.1f period=%.2fs r2=%.2f lead=%.0f ms",
                    f.shots, tool.Name, mode, est.offsetName or "center", (aim - head.Position).Magnitude,
                    tostring(est.jittery), est.amp, est.period, est.r2, est.lead * 1000)
            else
                dlog("shot %d (%s): aimed at the visible position", f.shots, tool.Name)
            end
        end
        pcall(RS.trackShot, target, tool, est, aim, head, f)
    end
    function RS.ammoText()
        local parts = {}
        for _, container in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
            if container then
                for _, tool in ipairs(container:GetChildren()) do
                    local am = tool:IsA("Tool") and tool:FindFirstChild("Ammo")
                    if am and #parts < 8 then
                        local mx = tool:FindFirstChild("MaxAmmo")
                        parts[#parts + 1] = string.format("%s %s/%s", tool.Name:match("^%[(.-)%]$") or tool.Name, tostring(am.Value),
                            mx and tostring(mx.Value) or "?")
                    end
                end
            end
        end
        return #parts > 0 and table.concat(parts, "; ") or "-"
    end
    function RS.onHold(reason, t)
        if not debugOn() then
            return
        end
        local f = RS.fight
        if not f or not f.activatedAt then
            return
        end
        local dt = f.lastHoldT and math.min(t - f.lastHoldT, 0.2) or 0.05
        f.lastHoldT = t
        f.blocked[reason] = (f.blocked[reason] or 0) + dt
    end
    function RS.strikeUnsafe(target, theirChar)
        if not RSCFG.strikeGuard then
            return nil
        end
        local r = rootOf(theirChar)
        if not r then
            return nil
        end
        local pos = r.Position
        if RS.active(target) then
            local okE, est = pcall(RS.estimate, target)
            if okE and est and est.root then
                pos = est.root
            end
        end
        if pos ~= pos or pos.Y < Workspace_.FallenPartsDestroyHeight + RSCFG.strikeVoidMargin then
            return "enemy below the map"
        end
        return nil
    end
    function RS.recordSamples(target, why)
        if not (debugOn() and RSCFG.recordSamples) or type(appendfile) ~= "function" or type(isfile) ~= "function" then
            return
        end
        local tr = RS.tracks[target]
        if not tr or tr.n == 0 or (RS.sampleLines or 0) >= RSCFG.maxSampleLines then
            return
        end
        local tN = tr.t[slot(tr, tr.n)]
        local est = RS.estimate(target)
        local myRoot = rootOf(player.Character)
        local rows = {}
        rows[1] = string.format("#strike,%s,%s,%s,mode=%s,lead_ms=%.0f,rtt_ms=%.0f,aim_root=%s", os.date("%H:%M:%S"), target.Name,
            (tostring(why):gsub(",", ";")), est and est.mode or "?", RS.lead() * 1000, RS.rtt * 1000,
            est and string.format("%.2f %.2f %.2f", est.root.X, est.root.Y, est.root.Z) or "?")
        if myRoot then
            rows[2] = string.format("#me,%.2f,%.2f,%.2f", myRoot.Position.X, myRoot.Position.Y, myRoot.Position.Z)
        end
        for i = 1, tr.n do
            local k = slot(tr, i)
            rows[#rows + 1] = string.format("%.4f,%.2f,%.2f,%.2f,%.1f,%.1f,%.1f", tr.t[k] - tN, tr.x[k], tr.y[k], tr.z[k],
                tr.vx[k], tr.vy[k], tr.vz[k])
        end
        pcall(function()
            if not isfile(RSCFG.samplesFile) then
                appendfile(RSCFG.samplesFile, "# rows: t_before_newest_s,x,y,z,vx,vy,vz\n")
            end
            appendfile(RSCFG.samplesFile, table.concat(rows, "\n") .. "\n")
        end)
        RS.sampleLines = (RS.sampleLines or 0) + #rows
    end
    local function modesText(f)
        local parts = {}
        for _, key in ipairs({ "osc", "center", "trend", "distrust", "fresh", "visible", "raw" }) do
            if (f.modes[key] or 0) > 0 then
                parts[#parts + 1] = key .. ":" .. f.modes[key]
            end
        end
        return #parts > 0 and table.concat(parts, "|") or "-"
    end
    local function endFight(reason, t)
        local f = RS.fight
        if not f then
            return
        end
        RS.fight = nil
        t = t or os.clock()
        local dur = t - f.startT
        local rate = f.shots > 0 and f.hitShots / f.shots or nil
        local died = reason == "died" or reason == "knocked down"
        local s = f.enemy and AR.stats[f.enemy]
        local flagged = s ~= nil and s.flagged
        local gapText = f.gap and string.format("%.0f ms", f.gap * 1000)
            or (f.activatedAt and "activated before damage" or (f.firstDamageAt and "NEVER ACTIVATED" or "no damage taken"))
        local activation = f.gap and "after_damage" or (f.activatedAt and "before_damage" or (f.firstDamageAt and "never" or "none"))
        local function since(a, b)
            return (a and b) and (a - b) * 1000 or nil
        end
        local readyMs, strikeMs = since(f.modeAt, f.activatedAt), since(f.firstStrikeAt, f.activatedAt)
        local loadedMs = since(f.loadedAt, f.activatedAt)
        local foundMs = f.foundAfter and f.foundAfter * 1000 or nil
        local heldParts = {}
        for name, secs in pairs(f.blocked) do
            heldParts[#heldParts + 1] = string.format("%s %.1fs", name, secs)
        end
        table.sort(heldParts)
        local heldText = #heldParts > 0 and table.concat(heldParts, "; ") or "-"
        local function ms(v)
            return v and string.format("%.0f ms", v) or "-"
        end
        local summary = {
            time = os.date("%H:%M:%S"), enemy = f.name, flagged = flagged, result = reason, seconds = dur,
            died = died, activation = activation, gapMs = f.gap and f.gap * 1000 or nil, readyMs = readyMs, foundMs = foundMs,
            firstStrikeMs = strikeMs, strikes = f.strikes, forced = f.forced, waited = f.waited, held = heldText,
            shots = f.shots, hitShots = f.hitShots, hitRate = rate, damageDealt = f.damageDealt,
            damageTaken = f.damageTaken, enemyShots = f.enemyShots, altShots = f.altShots, modes = modesText(f),
            aim = RS.forcedHit() and "forced" or "raycast", resolver = resolverOn(), rttMs = f.rtt * 1000,
            leadMs = f.lead * 1000,
        }
        summary.ammoStart = f.ammoStart or "-"
        summary.loadedMs = loadedMs
        summary.ghost = f.ghostFast and "fast" or "slow"
        summary.hops = AR.hops or 0
        summary.desync = f.desyncMode or "-"
        local hist = RS.fights
        hist[#hist + 1] = summary
        if #hist > 50 then
            table.remove(hist, 1)
        end
        dlog("FIGHT vs %s over (%s) | %s %.1fs | detection: %s | desync ready %s, first strike %s, hidden copy found %s after activation | strikes %d (forced %d, waited %.1fs), held back: %s | shots %d, hit %d%s | damage dealt %.0f, taken %.0f | enemy shots %d (other signal %d) | modes %s | aim %s, resolver %s | ammo at activation: %s | guns full %s after activation | ghost %s, %d hops",
            f.name, reason, died and "survived only" or "lasted", dur, gapText, ms(readyMs), ms(strikeMs), ms(foundMs),
            f.strikes, f.forced, f.waited, heldText, f.shots, f.hitShots, rate and string.format(" (%.0f%%)", rate * 100) or "",
            f.damageDealt, f.damageTaken, f.enemyShots, f.altShots, summary.modes, summary.aim, tostring(summary.resolver), summary.ammoStart,
            ms(loadedMs), summary.ghost, summary.hops)
        if type(appendfile) == "function" and type(isfile) == "function" then
            pcall(function()
                local file = RSCFG.logFile
                if not isfile(file) then
                    appendfile(file, "time,enemy,flagged,result,seconds,activation,gap_ms,ready_ms,found_after_ms,first_strike_ms,strikes,forced_windows,window_wait_s,held_back,shots,hit_shots,hit_rate,damage_dealt,damage_taken,enemy_shots,enemy_shots_other_signal,modes,aim,resolver,rtt_ms,lead_ms,ammo_start,loaded_ms,ghost,ghost_hops,desync_mode\n")
                end
                local function num(v)
                    return v and string.format("%.0f", v) or ""
                end
                appendfile(file, string.format("%s,%s,%s,%s,%.2f,%s,%s,%s,%s,%s,%d,%d,%.2f,%s,%d,%d,%s,%.0f,%.0f,%d,%d,%s,%s,%s,%.0f,%.0f,%s,%s,%s,%d,%s\n",
                    summary.time, summary.enemy, tostring(flagged), reason, dur, activation, num(summary.gapMs), num(readyMs),
                    num(foundMs), num(strikeMs), f.strikes, f.forced, f.waited, (heldText:gsub(",", ";")), f.shots, f.hitShots,
                    rate and string.format("%.3f", rate) or "", f.damageDealt, f.damageTaken, f.enemyShots, f.altShots,
                    summary.modes, summary.aim, tostring(summary.resolver), summary.rttMs, summary.leadMs, (summary.ammoStart:gsub(",", ";")),
                    num(loadedMs), summary.ghost, summary.hops, summary.desync))
            end)
        end
        if RSCFG.recordTrack and #f.track > 0 and type(appendfile) == "function" and type(isfile) == "function"
            and (RS.trackLines or 0) < RSCFG.maxTrackLines then
            pcall(function()
                if not isfile(RSCFG.trackFile) then
                    appendfile(RSCFG.trackFile, "# rows: t_s_since_activation,enemy_x,enemy_y,enemy_z,dist_from_home,dist_from_ghost,enemy_firing,ghost_hops,enemy_tool,my_hp\n")
                end
                appendfile(RSCFG.trackFile, string.format("#fight,%s,%s,%s,%.2fs,ghost=%s\n", summary.time, summary.enemy,
                    (tostring(reason):gsub(",", ";")), dur, summary.ghost) .. table.concat(f.track, "\n") .. "\n")
            end)
            RS.trackLines = (RS.trackLines or 0) + #f.track + 1
        end
    end
    RS.endFight = endFight
    local function toughnessOf(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        local be = char:FindFirstChild("BodyEffects")
        local armor = be and be:FindFirstChild("Armor")
        return (hum and hum.Health or 0) + (armor and tonumber(armor.Value) or 0)
    end
    local function onDamageTaken(by, amount, t)
        local f = RS.fight or beginFight(by, t, "damage")
        if f.enemy == nil then
            f.enemy, f.name = by, by.Name
        end
        if f.enemy ~= by then
            f.otherDamage += amount
            return
        end
        f.lastEvent = t
        f.damageTaken += amount
        if not f.firstDamageAt then
            f.firstDamageAt, f.firstDamage = t, amount
            if f.activatedAt then
                f.foundAfter = t - f.activatedAt
                dlog("first damage from %s (%.0f) came %.0f ms after activation: the hidden copy was found", by.Name, amount,
                    (t - f.activatedAt) * 1000)
            else
                dlog("first incoming damage from %s: %.0f", by.Name, amount)
            end
        end
    end
    function RS.fightStep(t)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local f = RS.fight
        if hum then
            local h = hum.Health
            local down = h <= 0 or isKnocked(char)
            if not down and RS.lastHealth and h < RS.lastHealth - 0.5 then
                local be = char:FindFirstChild("BodyEffects")
                local ld = be and be:FindFirstChild("LastDamager")
                local model = ld and ld.Value
                local by = model and Players_:GetPlayerFromCharacter(model)
                if by and by ~= player then
                    onDamageTaken(by, RS.lastHealth - h, t)
                    f = RS.fight
                end
            end
            RS.lastHealth = h
            if f and down then
                endFight(h <= 0 and "died" or "knocked down", t)
                return
            end
        end
        if not f then
            RS.wasEvading = AR.evading
            return
        end
        local enemy = f.enemy
        if enemy then
            local ec = enemy.Character
            if not enemy.Parent then
                endFight("enemy left", t)
                return
            end
            if ec then
                if isDead(ec) or isKnocked(ec) then
                    local window = RSCFG.hitAttributeSec + RS.rtt
                    local credited = false
                    for _, e in ipairs(f.pending) do
                        if not e.hit and t - e.t >= 0 and t - e.t <= window then
                            e.hit = true
                            f.hitShots += 1
                            credited = true
                            break
                        end
                    end
                    endFight((isDead(ec) and "enemy dead" or "enemy knocked") .. (credited and " (after our shot)" or ""), t)
                    return
                end
                local tough = toughnessOf(ec)
                if f.lastTough and tough < f.lastTough - 0.01 then
                    local drop = f.lastTough - tough
                    local be = ec:FindFirstChild("BodyEffects")
                    local ld = be and be:FindFirstChild("LastDamager")
                    local by = ld and ld.Value
                    if by == nil or by == char then
                        f.damageDealt += drop
                        f.lastEvent = t
                        if t - f.lastHitEvent > 0.05 then
                            f.hits += 1
                            local window = RSCFG.hitAttributeSec + RS.rtt
                            for _, e in ipairs(f.pending) do
                                if not e.hit and t - e.t >= 0 and t - e.t <= window then
                                    e.hit = true
                                    f.hitShots += 1
                                    break
                                end
                            end
                        end
                        f.lastHitEvent = t
                    end
                end
                f.lastTough = tough
            end
        end
        if RSCFG.recordTrack and enemy and t - f.trackT >= 1 / RSCFG.trackHz then
            f.trackT = t
            local ec2 = enemy.Character
            local er = ec2 and ec2:FindFirstChild("HumanoidRootPart")
            if er and #f.track < RSCFG.maxTrackRows then
                local p = er.Position
                local home = AR.anchorPos
                local ghost = AR.trail[#AR.trail]
                local tool = ec2:FindFirstChildOfClass("Tool")
                f.track[#f.track + 1] = string.format("%.2f,%.0f,%.0f,%.0f,%s,%s,%d,%d,%s,%.0f",
                    t - (f.activatedAt or f.startT), p.X, p.Y, p.Z,
                    home and string.format("%.0f", (p - home).Magnitude) or "",
                    ghost and string.format("%.0f", (p - ghost[1]).Magnitude) or "",
                    firing(ec2) and 1 or 0, AR.hops or 0, tool and tool.Name or "-", hum and hum.Health or 0)
            end
        end
        if f.activatedAt and not f.loadedAt and AR.fb and AR.fb.loadoutGuns and t - (f.loadedCheckT or -1) >= 0.1 then
            f.loadedCheckT = t
            local okL, list = pcall(AR.fb.loadoutGuns)
            if okL and type(list) == "table" and #list > 0 then
                local all = true
                for _, tool in ipairs(list) do
                    local am, mx = tool:FindFirstChild("Ammo"), tool:FindFirstChild("MaxAmmo")
                    if not (am and mx and (tonumber(am.Value) or 0) >= (tonumber(mx.Value) or 1)) then
                        all = false
                        break
                    end
                end
                if all then
                    f.loadedAt = t
                end
            end
        end
        if f.activatedAt and not f.modeAt and AR.mode then
            f.modeAt = t
            f.desyncMode = AR.mode
            dlog("desync ready %.0f ms after activation (%s)", (t - f.activatedAt) * 1000, tostring(AR.mode))
        end
        if RS.wasEvading and not AR.evading then
            endFight("came back", t)
        elseif t - f.lastEvent > RSCFG.fightIdleSec and not AR.evading then
            endFight("idle", t)
        end
        RS.wasEvading = AR.evading
    end
    RS.cloudBuf, RS.cloudLast, RS.cloudFlushAt, RS.cloudLines = {}, nil, 0, 0
    function RS.cloudFlush(t, force)
        local buf = RS.cloudBuf
        if #buf == 0 then
            return
        end
        if not force and #buf < 120 and t - RS.cloudFlushAt < 1.5 then
            return
        end
        RS.cloudFlushAt = t
        local text = table.concat(buf)
        table.clear(buf)
        pcall(function()
            if not isfile(RSCFG.cloudFile) then
                appendfile(RSCFG.cloudFile, "time,hop_id,since_hop_ms,dx,dy,dz,dist\n")
            end
            appendfile(RSCFG.cloudFile, text)
        end)
    end
    function RS.cloudStep(t)
        if type(appendfile) ~= "function" or type(isfile) ~= "function" then
            return
        end
        local fb = AR.fb
        local target = fb and fb.target
        local root = target and target.Character and rootOf(target.Character)
        local g = AR.trail[#AR.trail]
        if not (AR.evading and AR.mode and root and g and g[3]) or RS.cloudLines >= RSCFG.maxCloudLines then
            RS.cloudLast = nil
            RS.cloudFlush(t, false)
            return
        end
        local since = t - g[2]
        local off = root.Position - g[1]
        if since > RSCFG.cloudMaxSince or off.Magnitude > RSCFG.cloudMaxDist then
            RS.cloudFlush(t, false)
            return
        end
        if RS.cloudLast and (root.Position - RS.cloudLast).Magnitude < 0.01 then
            return
        end
        RS.cloudLast = root.Position
        RS.cloudLines += 1
        RS.cloudBuf[#RS.cloudBuf + 1] = string.format("%s,%.2f,%.0f,%.1f,%.1f,%.1f,%.1f\n", os.date("%H:%M:%S"), g[2] % 1000,
            since * 1000, off.X, off.Y, off.Z, off.Magnitude)
        RS.cloudFlush(t, false)
    end
    function RS.step()
        local t = os.clock()
        if not Toggles.AntiRage_Enabled.Value or not (resolverOn() or debugOn()) then
            if RS.count > 0 then
                RS.dropAll()
            end
            RS.fight, RS.lastHealth = nil, nil
            return
        end
        if t - RS.rttAt >= 0.25 then
            RS.rttAt = t
            RS.rtt = readRtt()
        end
        if t - RS.lastRefresh >= RSCFG.trackRefresh then
            RS.refresh(t)
        end
        local minGap = 1 / RSCFG.sampleHz - 0.0005
        local list = RS.list
        for i = 1, RS.count do
            local tr = list[i]
            local char = tr.player and tr.player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                if tr.root ~= root then
                    clearTrack(tr)
                    tr.root = root
                end
                if t - tr.lastSampleT >= minGap then
                    pushSample(tr, t, root.Position, root.AssemblyLinearVelocity)
                end
                if shotEdge(tr, char) then
                    noteShot(tr, t, char, root)
                end
                local f = RS.fight
                if f and f.enemy == tr.player then
                    local be = char:FindFirstChild("BodyEffects")
                    local gv = be and be:FindFirstChild("GunShotChanges")
                    local cur = gv and tonumber(gv.Value)
                    if cur ~= nil and tr.altLast ~= nil and cur ~= tr.altLast then
                        f.altShots += 1
                    end
                    tr.altLast = cur
                end
            end
        end
        if debugOn() and RSCFG.recordCloud then
            pcall(RS.cloudStep, t)
        end
        if debugOn() then
            RS.fightStep(t)
        else
            RS.fight = nil
        end
    end
    RS.connection = RunService_.Heartbeat:Connect(function()
        if AR.dead then
            return
        end
        local ok, err = pcall(RS.step)
        if not ok then
            warn("[AntiRage resolver] " .. tostring(err))
        end
    end)
    function RS.destroy()
        pcall(function()
            RS.connection:Disconnect()
        end)
        RS.dropAll()
        RS.fight = nil
    end
    local FB = { target = nil, nextStrike = 0, lastStrike = -100, strikes = 0, lastShot = setmetatable({}, { __mode = "k" }), extras = {}, warned = {} }
    AR.fight = FB
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    local SHOT_GAP = 0.11
    local function fightShared()
        return genv.DHSilentAimShared
    end
    local function fightClear()
        local shared = fightShared()
        if shared then
            shared.fightTarget = nil
        end
        FB.target = nil
    end
    local GH
    local function gunHandler()
        if not GH then
            local ok, module = pcall(function()
                return require(ReplicatedStorage_.Modules.GunHandler)
            end)
            GH = ok and module or nil
        end
        return GH
    end
    local function numberOf(tool, name, default)
        local v = tool and tool:FindFirstChild(name)
        return v and v:IsA("ValueBase") and tonumber(v.Value) or default
    end
    local function isGun(tool)
        return tool:IsA("Tool") and tool:FindFirstChild("Ammo") ~= nil and tool:FindFirstChild("Handle") ~= nil
            and tool:FindFirstChild("Range") ~= nil
    end
    local function isAuto(tool)
        return tool:FindFirstChild("GunClientAutomatic") ~= nil
    end
    local function isBurst(tool)
        return tool:FindFirstChild("GunClientBurst") ~= nil
    end
    local PELLETS = 5
    local function isShotgun(tool)
        return tool:FindFirstChild("GunClientShotgun") ~= nil or tool:FindFirstChild("GunClientAutomaticShotgun") ~= nil
    end
    local function blastDamage(tool, default)
        return numberOf(tool, "Damage", default) * (isShotgun(tool) and PELLETS or 1)
    end
    local function reserveOf(tool)
        local data = player:FindFirstChild("DataFolder")
        local inventory = data and data:FindFirstChild("Inventory")
        local value = inventory and inventory:FindFirstChild(tool.Name)
        return value and tonumber(value.Value) or nil
    end
    local function warnOnce(key, text)
        if not FB.warned[key] then
            FB.warned[key] = true
            notify(text)
        end
    end
    local function loadoutGuns()
        local want = Options.FightBack_Guns.Value
        local list = {}
        local character = player.Character
        local backpack = player:FindFirstChildOfClass("Backpack")
        for _, container in ipairs({ character, backpack }) do
            for _, tool in ipairs(container and container:GetChildren() or {}) do
                local short = tool.Name:match("^%[(.-)%]$")
                if short and type(want) == "table" and want[short] and isGun(tool) and not table.find(list, tool) then
                    table.insert(list, tool)
                end
            end
        end
        if #list == 0 then
            local best, bestDamage
            for _, container in ipairs({ character, backpack }) do
                for _, tool in ipairs(container and container:GetChildren() or {}) do
                    if isGun(tool) then
                        local damage = blastDamage(tool, 10)
                        if not bestDamage or damage > bestDamage then
                            best, bestDamage = tool, damage
                        end
                    end
                end
            end
            if best then
                list[1] = best
                warnOnce("fallback", "Fight Back: no loadout gun owned, using " .. best.Name)
            end
        end
        table.sort(list, function(a, b)
            return blastDamage(a, 0) * (isBurst(a) and RSCFG.burstShots or 1)
                > blastDamage(b, 0) * (isBurst(b) and RSCFG.burstShots or 1)
        end)
        return list
    end
    local function holdAll(guns)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local first = guns[1]
        if not humanoid or not first then
            return
        end
        if first.Parent ~= character then
            pcall(function()
                humanoid:EquipTool(first)
            end)
        end
        for i = 2, #guns do
            local tool = guns[i]
            if tool.Parent ~= character then
                tool.Parent = character
                FB.extras[tool] = true
            end
        end
    end
    function FB.releaseExtras()
        if next(FB.extras) == nil then
            return
        end
        local backpack = player:FindFirstChildOfClass("Backpack")
        local character = player.Character
        for tool in pairs(FB.extras) do
            if backpack and character and tool.Parent == character then
                tool.Parent = backpack
            end
            FB.extras[tool] = nil
        end
    end
    local function reloadingNow()
        local be = player.Character and player.Character:FindFirstChild("BodyEffects")
        local flag = be and be:FindFirstChild("Reload")
        return flag ~= nil and flag.Value == true
    end
    local function shootCooldown(tool)
        local cd = numberOf(tool, "ShootingCooldown", 0.2)
        local saved = tonumber(tool:GetAttribute("DHOrigCooldown"))
        if saved and saved > cd then
            cd = saved
        end
        local short = tool.Name:match("^%[(.-)%]$")
        local known = short and RSCFG.gunCooldowns[short]
        if known and known > cd then
            cd = known
        end
        return cd
    end
    local function pullCooldown(tool)
        local cd = shootCooldown(tool)
        if tool:FindFirstChild("GunClientAutomaticShotgun") then
            cd *= 1.5
        end
        if isBurst(tool) then
            cd = math.max(cd, numberOf(tool, "ToleranceCooldown", 0), RSCFG.burstRepeat)
        end
        return cd
    end
    local function ready(tool, now)
        return tool.Parent == player.Character and (tonumber(tool.Ammo.Value) or 0) > 0
            and now - (FB.lastShot[tool] or -100) >= pullCooldown(tool) + 0.08
    end
    local function shotsOf(tool)
        local ammo = tonumber(tool.Ammo.Value) or 0
        if isBurst(tool) then
            return math.min(RSCFG.burstShots, ammo)
        end
        return isAuto(tool) and math.min(3, ammo) or 1
    end
    local function gapBefore(tool, bullet, fired)
        if bullet > 1 and isBurst(tool) then
            return shootCooldown(tool) + 0.0095
        end
        return math.max(SHOT_GAP, fired > 0 and isAuto(tool) and shootCooldown(tool) or 0)
    end
    local function burstPosOf(tool, bullet, shots)
        if not isBurst(tool) then
            return nil
        end
        if shots <= 1 then
            return "only"
        end
        return bullet == 1 and "first" or (bullet == shots and "last" or "mid")
    end
    local function closeBurst(tool)
        local remote = tool:FindFirstChild("RemoteEvent")
        if remote then
            remote:FireServer()
        end
    end
    local function toughness(character)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local be = character:FindFirstChild("BodyEffects")
        local armor = be and be:FindFirstChild("Armor")
        return (humanoid and humanoid.Health or 100) + (armor and tonumber(armor.Value) or 0)
    end
    local function waitPackets(n, timeout)
        if rak.attached and rak.physicsId and not rak.block then
            local sent0, began = rak.sent, os.clock()
            while rak.sent - sent0 < n and os.clock() - began < timeout and not AR.dead do
                RunService_.Heartbeat:Wait()
            end
        else
            task.wait(math.min(timeout, 0.035 * n + 0.02))
        end
    end
    local function holdAt(root, getCF)
        local function put()
            if root.Parent then
                local ok, cf = pcall(getCF)
                if ok and cf then
                    root.CFrame = cf
                end
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end
        put()
        local a = RunService_.Stepped:Connect(put)
        local b = RunService_.Heartbeat:Connect(put)
        return function()
            a:Disconnect()
            b:Disconnect()
        end
    end
    local function farGhost(origin)
        local angle = math.random() * math.pi * 2
        local d = AR.ghostDist and AR.ghostDist() or (2e5 + 8e5 * math.random())
        return CFrame.new(origin.X + math.cos(angle) * d, 5000 + 35000 * math.random(), origin.Z + math.sin(angle) * d)
    end
    local function exposed(getCF, fn)
        local character = player.Character
        local root = rootOf(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid then
            return nil
        end
        local mode = AR.evading and AR.mode or nil
        AR.striking = true
        AR.fightWindow = true
        local waited = os.clock()
        while AR.hopBusy and os.clock() - waited < 0.5 do
            RunService_.Heartbeat:Wait()
        end
        local realCF = root.CFrame
        Spin.arView = realCF
        Spin.arAway = true
        if humanoid.Sit then
            humanoid.Sit = false
        end
        local stop = holdAt(root, getCF)
        if mode == "rak" then
            rak.setBlock(false)
        elseif mode == "anchor" then
            root.Anchored = false
        end
        waitPackets(FB.openPackets or 1, 0.25)
        local ok, result = pcall(fn)
        stop()
        if (mode == "rak" or mode == "anchor") and AR.evading and not AR.dead then
            local ghost = farGhost(realCF.Position)
            stop = holdAt(root, function()
                return ghost
            end)
            waitPackets(FB.closePackets or 2, 0.25)
            if mode == "rak" then
                rak.setBlock(true)
            else
                root.Anchored = true
            end
            AR.noteServer(ghost.Position)
            stop()
        end
        if root.Parent and mode ~= "void" then
            root.CFrame = realCF
        end
        if root.Parent then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        Spin.arAway = false
        AR.striking = false
        AR.fightWindow = false
        if not ok then
            warn("[FightBack] " .. tostring(result))
            return nil
        end
        return result
    end
    local function fire(tool, part, aimPoint, pelletPoints, originOverride, burstPos)
        local handler = gunHandler()
        local character = player.Character
        local handle = tool:FindFirstChild("Handle")
        if not handler or not handle or not character then
            return false
        end
        local mesh = tool:FindFirstChild("Default") and tool.Default:FindFirstChild("Mesh")
        local muzzle = mesh and mesh:FindFirstChild("Muzzle")
        local origin = originOverride or (muzzle and muzzle.WorldPosition or handle.Position)
        local range = numberOf(tool, "Range", 200)
        local target = aimPoint or part.Position
        local dir = target - origin
        if dir.Magnitude < 1e-3 then
            return false
        end
        local forced = aimPoint ~= nil and (originOverride ~= nil or RS.forcedHit())
        local function shootAt(point)
            local d = point - origin
            if d.Magnitude < 1e-3 then
                d = dir
            end
            if forced then
                return handler.shoot({
                    Shooter = character,
                    Handle = handle,
                    ForcedOrigin = origin,
                    AimPosition = point,
                    Range = range,
                    Hit = part,
                    Normal = -d.Unit,
                })
            end
            return handler.shoot({
                Shooter = character,
                Handle = handle,
                ForcedOrigin = origin,
                AimPosition = origin + d.Unit * range,
                Range = range,
            })
        end
        local remote = tool:FindFirstChild("RemoteEvent")
        local auto = isAuto(tool)
        if isShotgun(tool) and type(handler.shotgunSpread) == "function" then
            if remote then
                remote:FireServer("Shoot")
            end
            local serverTime = Workspace:GetServerTimeNow()
            local spreads, counter = handler.shotgunSpread(tool.Name)
            local pellet = 0
            for index in pairs(type(spreads) == "table" and spreads or {}) do
                pellet += 1
                local a, b, c = shootAt(pelletPoints and pelletPoints[pellet] or target)
                ReplicatedStorage_.MainEvent:FireServer("ShootGun", handle, origin, a, b, c, serverTime, counter, index)
            end
            if remote then
                remote:FireServer()
            end
            FB.lastShot[tool] = os.clock()
            return true
        end
        if remote and not auto and (burstPos == nil or burstPos == "first" or burstPos == "only") then
            remote:FireServer("Shoot")
        end
        local a, b, c = shootAt(target)
        ReplicatedStorage_.MainEvent:FireServer("ShootGun", handle, origin, a, b, c)
        if remote and not auto and (burstPos == nil or burstPos == "last" or burstPos == "only") then
            remote:FireServer()
        end
        FB.lastShot[tool] = os.clock()
        return true
    end
    local function volley(theirChar, target)
        local fired, lastAt = 0, -100
        local resolved = target ~= nil and RS.active(target)
        for _, tool in ipairs(loadoutGuns()) do
            if AR.dead or not theirChar.Parent or isKnocked(theirChar) then
                break
            end
            if ready(tool, os.clock()) then
                local shots, openBurst = shotsOf(tool), false
                for bullet = 1, shots do
                    local gap = gapBefore(tool, bullet, fired)
                    while os.clock() - lastAt < gap do
                        RunService_.Heartbeat:Wait()
                    end
                    if isKnocked(theirChar) then
                        break
                    end
                    local head = theirChar:FindFirstChild("Head") or rootOf(theirChar)
                    if not head or (tonumber(tool.Ammo.Value) or 0) <= 0 then
                        break
                    end
                    local aim, pellets, est
                    if resolved then
                        local okAim, p1, p2, p3 = pcall(RS.aim, target, head, fired + 1, os.clock(), isShotgun(tool) and PELLETS or nil)
                        if okAim then
                            aim, pellets, est = p1, p2, p3
                        else
                            warn("[AntiRage resolver] aim: " .. tostring(p1))
                        end
                    end
                    local pos = burstPosOf(tool, bullet, shots)
                    if fire(tool, head, aim, pellets, nil, pos) then
                        fired += 1
                        lastAt = os.clock()
                        openBurst = pos == "first" or pos == "mid"
                        if target then
                            pcall(RS.onShot, target, tool, est, aim, head)
                        end
                    end
                end
                if openBurst then
                    closeBurst(tool)
                end
            end
        end
        RunService_.Heartbeat:Wait()
        return fired
    end
    FB.copySkips = {}
    function FB.copyShot(target)
        local c = RSCFG
        if not c.copyShot or AR.dead or not AR.evading or (AR.mode ~= "anchor" and AR.mode ~= "rak") then
            return false
        end
        if not (Toggles.FightBack_Enabled.Value and Toggles.AntiRage_Enabled.Value) then
            return false
        end
        if not AR.fixed.copyShot then
            return false
        end
        local now = os.clock()
        local character = player.Character
        local root = rootOf(character)
        local theirChar = target and target.Character
        local head = theirChar and (theirChar:FindFirstChild("Head") or rootOf(theirChar))
        local g = AR.trail[#AR.trail]
        local near = g ~= nil and head ~= nil and (head.Position - g[1]).Magnitude <= c.copyArrive
        local function skip(why)
            if near then
                FB.copySkips[why] = (FB.copySkips[why] or 0) + 1
                pcall(RS.onHold, "copy: " .. why, now)
            end
            return false
        end
        if not root or not head or isKnocked(theirChar) or isDead(theirChar) then
            return false
        end
        if AR.striking then
            return skip("strike running")
        end
        if AR.hopBusy then
            return skip("copy hopping")
        end
        if FB.copyBusy then
            return skip("volley running")
        end
        if now < (FB.copyAt or 0) then
            return skip("min gap")
        end
        if reloadingNow() then
            return skip("reloading")
        end
        if AR.mode == "anchor" and not root.Anchored then
            return skip("not anchored")
        end
        if not g or not g[3] then
            return false
        end
        if now - g[2] < c.copyAfterHop then
            return skip("just hopped")
        end
        local dist = (head.Position - g[1]).Magnitude
        if dist > c.copyFireMax then
            return skip("not arrived")
        end
        if c.copySettle > 0 and now - g[2] < c.copySettle then
            FB.copyDeferUntil = now + 0.25
            AR.holdHops = now + 0.2
            return skip("settling")
        end
        local anyGun, anyReady, anyHeavy = false, false, false
        for _, tool in ipairs(loadoutGuns()) do
            if tool.Parent == character and ready(tool, now) then
                anyReady = true
                if dist <= numberOf(tool, "Range", 200) * c.copyRangeShare then
                    anyGun = true
                    if numberOf(tool, "Damage", 0) >= c.copyBaitMinDamage then
                        anyHeavy = true
                    end
                end
            end
        end
        if not anyGun then
            return skip(anyReady and "out of range" or "no gun ready")
        end
        if c.copyNeedHeavy and not anyHeavy then
            return skip("only the chip gun ready")
        end
        local tough0 = toughness(theirChar)
        FB.copyBusy = true
        FB.copyAt = now + c.copyMinGap
        AR.holdHops = now + 0.3
        local resolved = RS.active(target)
        local fired, lastAt, lastOrigin, usedCentre, pairsFired, retriesFired = 0, -100, nil, false, 0, 0
        local eRoot0 = rootOf(theirChar)
        local centreOn = c.copyAimCenter and eRoot0 ~= nil and (eRoot0.Position - g[1]).Magnitude <= c.copyCenterMax
        RS.lastWhy = string.format("copy shot [enemy %.0f from copy%s]", dist, centreOn and ", centre aim" or "")
        local queue = {}
        for _, tool in ipairs(loadoutGuns()) do
            queue[#queue + 1] = tool
        end
        table.sort(queue, function(a, b)
            return numberOf(a, "Damage", 0) * (isBurst(a) and c.burstShots or 1)
                > numberOf(b, "Damage", 0) * (isBurst(b) and c.burstShots or 1)
        end)
        local ok, err = pcall(function()
            for _, tool in ipairs(queue) do
                if AR.dead or not theirChar.Parent or isKnocked(theirChar) then
                    break
                end
                if tool.Parent == character and ready(tool, os.clock()) then
                    local range = numberOf(tool, "Range", 200)
                    local taps, tapDir = shotsOf(tool), nil
                    local openBurst = false
                    local heavyGun = numberOf(tool, "Damage", 0) >= c.copyBaitMinDamage
                    local ammoStart = tonumber(tool.Ammo.Value) or 0
                    local retry = c.copyRetryTries > 1 and centreOn and heavyGun and not isAuto(tool) and not isBurst(tool)
                    local retryT0
                    if retry then
                        taps = c.copyRetryTries
                    elseif c.copyTaps > 1 and centreOn and not isAuto(tool) and not isBurst(tool)
                        and (tonumber(tool.Ammo.Value) or 0) >= 2 then
                        taps = 2
                        repeat
                            tapDir = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1)
                        until tapDir.Magnitude > 0.2 and tapDir.Magnitude <= 1
                        tapDir = tapDir.Unit
                    end
                    for tap = 1, taps do
                        local gap = (retry and tap > 1) and c.copyRetryGap
                            or ((tapDir and tap > 1) and 0 or gapBefore(tool, tap, fired))
                        AR.holdHops = os.clock() + gap + 0.08
                        while os.clock() - lastAt < gap do
                            RunService_.Heartbeat:Wait()
                        end
                        if retry and tap > 1 and ((tonumber(tool.Ammo.Value) or 0) < ammoStart
                            or (retryT0 and os.clock() - retryT0 > c.copyRetryWindow)) then
                            break
                        end
                        local h = theirChar:FindFirstChild("Head") or rootOf(theirChar)
                        local gNow = AR.trail[#AR.trail]
                        if AR.dead or isKnocked(theirChar) or not h or not gNow or not gNow[3] or AR.hopBusy
                            or (tonumber(tool.Ammo.Value) or 0) <= 0 then
                            break
                        end
                        local handle = tool:FindFirstChild("Handle")
                        local mesh = tool:FindFirstChild("Default") and tool.Default:FindFirstChild("Mesh")
                        local muzzle = mesh and mesh:FindFirstChild("Muzzle")
                        local at = muzzle and muzzle.WorldPosition or (handle and handle.Position)
                        if not at then
                            break
                        end
                        local off = at - root.Position
                        if off.Magnitude > 6 then
                            off = off.Unit * 6
                        end
                        local origin = gNow[1] + off
                        local aim, est
                        local eRoot = rootOf(theirChar)
                        if c.copyAimCenter and eRoot and (eRoot.Position - gNow[1]).Magnitude <= c.copyCenterMax then
                            aim = gNow[1] + (h.Position - eRoot.Position)
                            usedCentre = true
                            if tapDir then
                                if heavyGun then
                                    if tap > 1 then
                                        aim += tapDir * c.copyTapOffset
                                    end
                                else
                                    aim += tapDir * (tap == 1 and c.copyTapSpread or -c.copyTapSpread)
                                end
                            end
                        else
                            if tapDir and tap > 1 then
                                break
                            end
                            if resolved then
                                RS.aimFrom = origin
                                local okAim, p1, _, p3 = pcall(RS.aim, target, h, fired + 1, os.clock(), nil)
                                RS.aimFrom = nil
                                if okAim then
                                    aim, est = p1, p3
                                end
                            end
                            aim = aim or h.Position
                            local shift = aim - h.Position
                            if shift.Magnitude > c.copyAimMax then
                                aim = h.Position + shift.Unit * c.copyAimMax
                            end
                        end
                        if (aim - origin).Magnitude > range * c.copyRangeShare then
                            break
                        end
                        RS.shotOrigin = origin
                        local pos = burstPosOf(tool, tap, taps)
                        local sent = fire(tool, h, aim, nil, origin, pos)
                        if sent then
                            fired += 1
                            lastAt = os.clock()
                            lastOrigin = origin
                            openBurst = pos == "first" or pos == "mid"
                            AR.holdHops = lastAt + SHOT_GAP + 0.08
                            if tapDir and tap > 1 then
                                pairsFired += 1
                            end
                            if retry then
                                if tap == 1 then
                                    retryT0 = lastAt
                                else
                                    retriesFired += 1
                                end
                            end
                            pcall(RS.onShot, target, tool, est, aim, h)
                        end
                        RS.shotOrigin = nil
                    end
                    if openBurst then
                        closeBurst(tool)
                    end
                end
            end
        end)
        FB.copyBusy = false
        RS.aimFrom, RS.shotOrigin = nil, nil
        if not ok then
            warn("[FightBack] copy shot: " .. tostring(err))
        end
        if fired > 0 then
            AR.holdHops = lastAt + c.copyHold
            RS.lastWhy = string.format("copy shot [enemy %.0f from copy%s%s]", dist, usedCentre and ", centre aim" or "",
                (pairsFired > 0 and ", pair" or "") .. (retriesFired > 0 and (", retry x" .. retriesFired) or ""))
            local t1 = os.clock()
            pcall(RS.onStrike, target, RS.lastWhy, false, 0)
            FB.strikes += 1
            FB.lastStrike = t1
            FB.lastTarget, FB.lastTargetAt = target, t1
            local row = {
                time = os.date("%H:%M:%S"), n = FB.strikes, why = RS.lastWhy, park = dist, wait = 0, rtt = RS.rtt * 1000,
                tough0 = tough0, mode = AR.mode, hops = AR.hops or 0, decisionAt = now,
                range = AR.fixed.ghostRange,
                pos0 = rootOf(theirChar) and rootOf(theirChar).Position or nil,
                dist = lastOrigin and (lastOrigin - head.Position).Magnitude or -1, drift = 0, expose = 0, fired = fired,
            }
            task.delay(0.9, function()
                local okT, tough = pcall(toughness, theirChar)
                row.tough1 = okT and tough or -1
                pcall(RS.logStrike, row)
            end)
            task.delay(c.copyHold, function()
                if AR.evading and not AR.dead then
                    AR.hopNow = true
                end
            end)
        else
            AR.holdHops = nil
        end
        return fired > 0
    end
    AR.copyShot = FB.copyShot
    function AR.baitHold()
        local c = RSCFG
        if not (c.copyShot and c.copyBait) or AR.dead or not AR.evading or AR.striking or AR.fightWindow then
            return false
        end
        if not AR.fixed.copyShot then
            return false
        end
        if not (Toggles.FightBack_Enabled.Value and Toggles.AntiRage_Enabled.Value) then
            return false
        end
        local now = os.clock()
        if now - (AR.lastHitAt or -100) < 1.0 then
            return false
        end
        local target = FB.target
        local theirChar = target and target.Character
        local eRoot = theirChar and rootOf(theirChar)
        if not eRoot or isKnocked(theirChar) or isDead(theirChar) then
            return false
        end
        local g = AR.trail[#AR.trail]
        if not g or not g[3] or now - g[2] >= c.copyBaitHold then
            return false
        end
        if (eRoot.Position - g[1]).Magnitude < c.copyArrive then
            return false
        end
        local character = player.Character
        local heavy, missing = false, false
        for _, tool in ipairs(loadoutGuns()) do
            local cooled = now - (FB.lastShot[tool] or -100) >= pullCooldown(tool) + 0.08
            local loaded = (tonumber(tool.Ammo.Value) or 0) > 0
            if loaded and cooled then
                if numberOf(tool, "Damage", 0) >= c.copyBaitMinDamage then
                    heavy = true
                end
            else
                local reserve = (tonumber(tool.Ammo.Value) or 0) <= 0 and reserveOf(tool) or nil
                if not (reserve and reserve <= 0) then
                    missing = true
                end
            end
        end
        if c.copyBaitFullKit then
            return heavy and not missing
        end
        return heavy and character ~= nil
    end
    local function strikeOffset(theirChar)
        local theirRoot = rootOf(theirChar)
        local head = theirChar:FindFirstChild("Head") or theirRoot
        local dist = Options.FightBack_Distance.Value
        for _, tool in ipairs(loadoutGuns()) do
            dist = math.min(dist, numberOf(tool, "Range", 200) - 10)
        end
        dist = math.max(dist, 10)
        for i = 1, 12 do
            local angle = math.random() * math.pi * 2
            local up = (i <= 8) and (0.3 + 0.4 * math.random()) or (0.05 + 0.2 * math.random())
            local flat = dist * math.sqrt(1 - up * up)
            local offset = Vector3.new(math.cos(angle) * flat, dist * up, math.sin(angle) * flat)
            if clearLine(theirRoot.Position + offset, head.Position, theirChar, player.Character) then
                return offset
            end
        end
        return Vector3.new(0, dist, 0)
    end
    local function confirmKnock(theirChar, timeout)
        local began = os.clock()
        while os.clock() - began < timeout and not AR.dead do
            if not theirChar.Parent then
                return false
            end
            if isKnocked(theirChar) then
                return true
            end
            task.wait(0.03)
        end
        return isKnocked(theirChar)
    end
    local STOMP_SETTLE, STOMP_GAP, STOMP_WINDOW = 0.12, 0.15, 1.5
    local NO_FALL_STATES = { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Seated }
    local function stompTarget(target)
        local myHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local saved = {}
        if myHumanoid then
            for _, state in ipairs(NO_FALL_STATES) do
                saved[state] = myHumanoid:GetStateEnabled(state)
                myHumanoid:SetStateEnabled(state, false)
            end
        end
        local function restoreStates()
            if myHumanoid then
                for state, enabled in pairs(saved) do
                    pcall(myHumanoid.SetStateEnabled, myHumanoid, state, enabled)
                end
            end
        end
        local killed = false
        local okRun, errRun = pcall(function()
            for _ = 1, 2 do
                local c = target.Character
                if AR.dead or not c or not c.Parent or isDead(c) or not isKnocked(c) then
                    break
                end
                local root = rootOf(c)
                if not root then
                    break
                end
                setStatus("Stomping " .. target.Name)
                AR.show("Stomping", "confirmed knock", nil, 1.2, target)
                exposed(function()
                    local torso = c:FindFirstChild("UpperTorso") or root
                    local spot = Vector3.new(root.Position.X, math.max(root.Position.Y, torso.Position.Y) + 3, root.Position.Z)
                    return CFrame.new(spot)
                end, function()
                    task.wait(STOMP_SETTLE)
                    local began, nextStomp = os.clock(), 0
                    while os.clock() - began < STOMP_WINDOW and not AR.dead and c.Parent and not isDead(c) and isKnocked(c) do
                        local now = os.clock()
                        if now >= nextStomp then
                            nextStomp = now + STOMP_GAP
                            if Spin.sounds then
                                Spin.sounds.markStomp()
                            end
                            ReplicatedStorage_.MainEvent:FireServer("Stomp")
                        end
                        RunService_.Heartbeat:Wait()
                    end
                end)
                if not c.Parent or isDead(c) then
                    killed = true
                    return
                end
                task.wait(0.15)
            end
        end)
        restoreStates()
        if not okRun then
            warn("[anti rage] stomp: " .. tostring(errRun))
        end
        if killed then
            return true
        end
        local c = target.Character
        return c ~= nil and c.Parent ~= nil and isDead(c)
    end
    local function pickTarget(myRoot)
        local best, bestDist
        for _, other in ipairs(Players_:GetPlayers()) do
            if other ~= player then
                local s = AR.stats[other]
                local recent = AR.lastAttacker == other and os.clock() - (AR.lastAttackedAt or -100) < 6
                if s and s.flagged and (recent or AR.isActive(other)) then
                    local c = other.Character
                    local r = rootOf(c)
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    if r and h and h.Health > 0 and not isKnocked(c) then
                        local d = (r.Position - myRoot.Position).Magnitude
                        if not bestDist or d < bestDist then
                            best, bestDist = other, d
                        end
                    end
                end
            end
        end
        return best
    end
    local function reloadOne(guns)
        if reloadingNow() or os.clock() < (FB.reloadUntil or 0) then
            return true
        end
        for _, tool in ipairs(guns) do
            if tool.Parent == player.Character and (tonumber(tool.Ammo.Value) or 0) <= 0 then
                local reserve = reserveOf(tool)
                if reserve and reserve <= 0 then
                    warnOnce("ammo" .. tool.Name, "Fight Back: no ammo left for " .. tool.Name)
                else
                    ReplicatedStorage_.MainEvent:FireServer("Reload", tool)
                    FB.reloadUntil = os.clock() + 0.35
                    return true
                end
            end
        end
        return false
    end
    FB.fire = fire
    FB.loadoutGuns = loadoutGuns
    FB.holdAll = holdAll
    FB.blastDamage = blastDamage
    AR.fb = FB
    local function afterKill(target)
        if Options.FightBack_AfterKill.Value ~= "Stomp" then
            return
        end
        if stompTarget(target) then
            notify("Fight Back: stomped " .. target.Name)
        end
    end
    local function preload(character, guns)
        if not Toggles.FightBack_Preload or not Toggles.FightBack_Preload.Value then
            return false
        end
        if Spin.mods and Spin.mods.multiReload and Spin.mods.multiReload() then
            return false
        end
        local now = os.clock()
        if AR.evading or now < (FB.preloadWait or 0) or firing(character) then
            return false
        end
        local need
        for _, tool in ipairs(guns) do
            if (tonumber(tool.Ammo.Value) or 0) <= 0 then
                local reserve = reserveOf(tool)
                if reserve == nil or reserve > 0 then
                    need = tool
                    break
                end
            end
        end
        if not need then
            FB.preloadTries = nil
            return false
        end
        if reloadingNow() or now < (FB.reloadUntil or 0) then
            return true
        end
        local tries = FB.preloadTries
        if not tries or tries.tool ~= need then
            tries = { tool = need, n = 0 }
            FB.preloadTries = tries
        end
        if tries.n >= 4 then
            FB.preloadWait, FB.preloadTries = now + 30, nil
            warnOnce("preload" .. need.Name, "Fight Back: " .. need.Name .. " did not reload, keeping guns loaded is paused")
            return false
        end
        if need.Parent ~= character then
            need.Parent = character
            FB.extras[need] = true
            return true
        end
        tries.n += 1
        ReplicatedStorage_.MainEvent:FireServer("Reload", need)
        FB.reloadUntil = now + 0.35
        return true
    end
    function FB.step()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local myRoot = rootOf(character)
        if not (Toggles.FightBack_Enabled.Value and Toggles.AntiRage_Enabled.Value) or not myRoot or not humanoid
            or humanoid.Health <= 0 or isKnocked(character) or (Spin.combat and Spin.combat.busy) then
            fightClear()
            FB.releaseExtras()
            return
        end
        local last = FB.lastTarget
        if last and os.clock() - (FB.lastTargetAt or 0) < 4 and last.Character and isKnocked(last.Character)
            and not isDead(last.Character) and (not AR.evading or AR.mode) and not AR.hopBusy then
            FB.lastTarget = nil
            afterKill(last)
            return
        end
        local target = pickTarget(myRoot)
        FB.target = target
        if not target then
            FB.windowSince = nil
            local idleFor = os.clock() - (FB.lastActive or 0)
            local topping = false
            if idleFor > 1.5 then
                local okP, busyP = pcall(preload, character, loadoutGuns())
                topping = okP and busyP == true
            end
            if not topping and idleFor > 4 then
                FB.releaseExtras()
            end
            return
        end
        if FB.windowFor ~= target then
            FB.windowFor, FB.windowSince = target, nil
        end
        FB.lastActive = os.clock()
        local guns = loadoutGuns()
        if #guns == 0 then
            warnOnce("nogun", "Fight Back: you have no gun")
            return
        end
        holdAll(guns)
        if not AR.evading then
            FB.parkFails, FB.parkSince, FB.parkRetryAt, AR.holdHops = 0, nil, nil, nil
            FB.windowSince, FB.stillSince = nil, nil
            AR.start(target, "fighting back")
            return
        end
        local now = os.clock()
        if not AR.mode or AR.striking or FB.copyBusy then
            pcall(RS.onHold, AR.striking and "striking" or FB.copyBusy and "copy shot" or "desync setting up", now)
            return
        end
        if RSCFG.copyShot then
            local okC, did = pcall(FB.copyShot, target)
            if not okC then
                warn("[FightBack] copy shot: " .. tostring(did))
            elseif did then
                return
            end
        end
        local theirChar = target.Character
        local readyDamage = 0
        for _, tool in ipairs(guns) do
            if ready(tool, now) then
                readyDamage += blastDamage(tool, 10) * shotsOf(tool)
            end
        end
        local partial = RSCFG.partialStrike and RS.active(target)
        local reloadBusy = reloadingNow() or now < (FB.reloadUntil or 0)
        if not partial or reloadBusy or readyDamage <= 0 then
            if reloadOne(guns) then
                pcall(RS.onHold, "reloading", now)
                return
            end
        end
        if now < FB.nextStrike then
            pcall(RS.onHold, "strike cooldown", now)
            return
        end
        if readyDamage <= 0 then
            pcall(RS.onHold, "guns not ready", now)
            return
        end
        if readyDamage < toughness(theirChar) and now - FB.lastStrike < 3 then
            if partial and reloadOne(guns) then
                pcall(RS.onHold, "reloading", now)
                return
            end
            pcall(RS.onHold, "waiting for a knock volley", now)
            return
        end
        do
            local okG, whyG = pcall(RS.strikeUnsafe, target, theirChar)
            if okG and whyG then
                pcall(RS.onHold, whyG, now)
                return
            end
        end
        local resolved = RS.active(target)
        local why, waited, forcedOpen = "volley from hiding", 0, false
        local parkedInfo = nil
        local parkMode = resolved and RSCFG.parkWindow and AR.evading and (AR.mode == "anchor" or AR.mode == "rak")
            and AR.fixed.fastGhost == true
            and (FB.parkFails or 0) < RSCFG.parkFallbackAfter
        if parkMode then
            if now < (FB.parkRetryAt or 0) then
                pcall(RS.onHold, "window: copy hopping", now)
                return
            end
            local okP, open, reason, dist = pcall(RS.parked, target, now)
            if not okP then
                open, reason, dist = true, "resolver error", -1
            end
            if not open then
                FB.parkSince = FB.parkSince or now
                if now - FB.parkSince < RSCFG.parkWaitMax then
                    AR.holdHops = now + 0.3
                    pcall(RS.onHold, "window: waiting for it to land on your copy", now)
                    return
                end
                FB.parkSince = nil
                FB.parkFails = (FB.parkFails or 0) + 1
                FB.parkRetryAt = now + RSCFG.parkRetry
                AR.holdHops = nil
                pcall(RS.onHold, "window: never landed on your copy", now)
                return
            end
            parkedInfo = { dist = dist, waited = FB.parkSince and (now - FB.parkSince) or 0 }
            waited = parkedInfo.waited
            why = reason
        elseif resolved then
            local okWin, open, reason = pcall(RS.window, target, now)
            if not okWin then
                warn("[AntiRage resolver] window: " .. tostring(open))
                open, reason = true, "resolver error"
            end
            if not open then
                FB.windowSince = FB.windowSince or now
                local flying = reason == "in flight" or reason == "landing"
                local lim = flying and RSCFG.flightForceAfter or RSCFG.windowForceAfter
                if lim <= 0 then
                    lim = math.huge
                end
                if now - FB.windowSince < lim then
                    pcall(RS.onHold, "window: " .. tostring(reason), now)
                    return
                end
                reason = string.format("forced after %.1fs (%s)", now - FB.windowSince, reason)
                forcedOpen = true
            end
            if RSCFG.stillGate and RS.tracks[target] then
                local okD, dw = pcall(RS.dwell, target, now, RSCFG.stillRadius)
                dw = okD and tonumber(dw) or 0
                if dw < RSCFG.stillSeconds then
                    FB.stillSince = FB.stillSince or now
                    local lim = RSCFG.stillForceAfter
                    if lim <= 0 or now - FB.stillSince < lim then
                        pcall(RS.onHold, "window: settling", now)
                        return
                    end
                    reason = string.format("forced after %.1fs (settling)", now - FB.stillSince)
                    forcedOpen = true
                end
            end
            FB.stillSince = nil
            waited = FB.windowSince and (now - FB.windowSince) or 0
            FB.windowSince = nil
            why = reason
        end
        FB.nextStrike = now + 0.5
        FB.lastStrike = now
        local offset = strikeOffset(theirChar)
        setStatus("Striking " .. target.Name)
        AR.show("Striking", resolved and ("volley from hiding (" .. why .. ")") or "volley from hiding", nil, 1, target)
        pcall(RS.onStrike, target, why, forcedOpen, waited)
        pcall(RS.recordSamples, target, why)
        local strikeRow = {
            time = os.date("%H:%M:%S"), n = FB.strikes + 1,
            why = tostring(why) .. string.format(" [still %.2fs]", (function()
                local okD, dw = pcall(RS.dwell, target, now, 25)
                return okD and tonumber(dw) or 0
            end)()),
            park = parkedInfo and parkedInfo.dist or -1,
            wait = waited, rtt = RS.rtt * 1000, tough0 = toughness(theirChar), mode = AR.mode, hops = AR.hops or 0,
            decisionAt = os.clock(), range = AR.fixed.ghostRange,
            pos0 = rootOf(theirChar) and rootOf(theirChar).Position or nil,
        }
        RS.leadOverride = parkedInfo and 0 or nil
        local fired = exposed(function()
            local r = rootOf(theirChar)
            local head = theirChar:FindFirstChild("Head") or r
            local rootAt, headAt = r.Position, head.Position
            if resolved then
                local okEst, est = pcall(RS.estimate, target)
                if okEst and est then
                    headAt += est.root - rootAt
                    rootAt = est.root
                end
            end
            return CFrame.lookAt(rootAt + offset, headAt)
        end, function()
            strikeRow.expose = (os.clock() - strikeRow.decisionAt) * 1000
            pcall(function()
                local mine, theirs = rootOf(player.Character), rootOf(theirChar)
                if mine and theirs then
                    strikeRow.dist = (mine.Position - theirs.Position).Magnitude
                    strikeRow.drift = strikeRow.pos0 and (theirs.Position - strikeRow.pos0).Magnitude or -1
                end
            end)
            return volley(theirChar, target)
        end)
        RS.leadOverride = nil
        FB.strikes += 1
        FB.parkFails, FB.parkSince, AR.holdHops = 0, nil, nil
        strikeRow.fired = fired or 0
        task.delay(0.9, function()
            local okT, tough = pcall(toughness, theirChar)
            strikeRow.tough1 = okT and tough or -1
            pcall(RS.logStrike, strikeRow)
        end)
        if fired and fired > 0 then
            FB.lastTarget, FB.lastTargetAt = target, os.clock()
            if confirmKnock(theirChar, 1.2) then
                notify("Fight Back: knocked " .. target.Name)
                FB.lastTarget = nil
                afterKill(target)
            end
        end
    end
    FB.parts = { exposed = exposed, volley = volley, strikeOffset = strikeOffset, holdAll = holdAll, loadoutGuns = loadoutGuns, reloadOne = reloadOne }
    FB.connection = RunService_.Heartbeat:Connect(function()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            local health = humanoid.Health
            if FB.lastHealth and health < FB.lastHealth - 0.01 then
                local be = character:FindFirstChild("BodyEffects")
                local ld = be and be:FindFirstChild("LastDamager")
                local model = ld and ld.Value
                local hitBy = model and Players_:GetPlayerFromCharacter(model)
                if hitBy and hitBy ~= player then
                    AR.lastAttacker, AR.lastAttackedAt = hitBy, os.clock()
                end
            end
            FB.lastHealth = health
        end
    end)
    task.spawn(function()
        while not AR.dead do
            task.wait(0.05)
            if not AR.dead then
                local ok, err = pcall(FB.step)
                if not ok then
                    warn("[FightBack] " .. tostring(err))
                    AR.striking = false
                    AR.fightWindow = false
                    Spin.arAway = false
                    task.wait(0.5)
                end
            end
        end
    end)
    task.delay(2, function()
        if not AR.dead and Toggles.AntiRage_Enabled.Value and AR.fixed.rakNet and rak.available() and not rak.physicsId then
            rak.calibrate()
        end
    end)
    Toggles.AntiRage_Enabled:OnChanged(function()
        if Toggles.AntiRage_Enabled.Value then
            if AR.fixed.rakNet and not (RN and RN.is_enabled) then
                notify("RakNet is off in Real's client settings, using the anchor desync")
            elseif AR.fixed.rakNet and not rak.physicsId then
                task.spawn(rak.calibrate)
            end
        else
            rak.setBlock(false)
        end
    end)
    AR.connection = RunService_.Heartbeat:Connect(function(dt)
        local ok, err = pcall(AR.update, dt)
        if not ok then
            warn("[AntiRage] " .. tostring(err))
        end
    end)
    AR.removing = Players_.PlayerRemoving:Connect(function(p)
        AR.stats[p] = nil
    end)
    function AR.destroy()
        AR.dead = true
        pcall(AR.viewCleanup)
        pcall(function()
            AR.threatConnection:Disconnect()
        end)
        pcall(function()
            if FB.connection then
                FB.connection:Disconnect()
            end
            fightClear()
        end)
        rak.detach()
        pcall(RS.destroy)
        pcall(function()
            AR.connection:Disconnect()
            AR.removing:Disconnect()
        end)
    end
end)()
;(function()
    local TG = { entries = {}, spectating = nil, connections = {} }
    Spin.target = TG
    local InfoGroup = Tabs.Target:AddLeftGroupbox("Player", "users")
    local ActionGroup = Tabs.Target:AddRightGroupbox("Actions", "mouse-pointer-click")
    local function labelFor(p)
        if p.DisplayName ~= p.Name then
            return string.format("%s (@%s)", p.DisplayName, p.Name)
        end
        return p.Name
    end
    local function matches(p, query)
        if query == "" then
            return true
        end
        query = query:lower()
        return p.Name:lower():find(query, 1, true) ~= nil or p.DisplayName:lower():find(query, 1, true) ~= nil
    end
    local function refreshList()
        local query = Options.Target_Search and Options.Target_Search.Value or ""
        local list, byLabel = {}, {}
        local others = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and matches(p, query) then
                others[#others + 1] = p
            end
        end
        table.sort(others, function(a, b)
            return a.DisplayName:lower() < b.DisplayName:lower()
        end)
        for _, p in ipairs(others) do
            local label = labelFor(p)
            list[#list + 1] = label
            byLabel[label] = p
        end
        TG.byLabel = byLabel
        local dropdown = Options.Target_Player
        if dropdown then
            local current = dropdown.Value
            dropdown:SetValues(list)
            if current and byLabel[current] then
                dropdown:SetValue(current)
            end
        end
        TG.count:SetText(string.format("%d player(s) shown", #list))
    end
    function TG.selected()
        local label = Options.Target_Player and Options.Target_Player.Value
        local p = label and TG.byLabel and TG.byLabel[label]
        if p and p.Parent == Players then
            return p
        end
        return nil
    end
    InfoGroup:AddInput("Target_Search", {
        Text = "Search",
        Default = "",
        Placeholder = "Name or display name",
        Callback = function()
            refreshList()
        end,
    })
    InfoGroup:AddDropdown("Target_Player", {
        Text = "Player",
        Values = {},
        Default = nil,
        Searchable = true,
        MaxVisibleDropdownItems = 12,
        AllowNull = true,
    })
    TG.count = InfoGroup:AddLabel({ Text = "", DoesWrap = false })
    InfoGroup:AddButton({
        Text = "Refresh List",
        Func = function()
            refreshList()
        end,
    })
    InfoGroup:AddDivider("Info")
    local okImage, image = pcall(function()
        return InfoGroup:AddImage("Target_Avatar", {
            Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
            Height = 150,
            ScaleType = Enum.ScaleType.Fit,
        })
    end)
    TG.image = okImage and image or nil
    local lines = {}
    for _, key in ipairs({ "Display", "Name", "UserId", "Age", "Money", "Respect", "Health", "Armor" }) do
        lines[key] = InfoGroup:AddLabel({ Text = key .. ": -", DoesWrap = false })
    end
    TG.lines = lines
    local lastShown
    local function setInfo(p)
        if not p then
            for key, label in pairs(lines) do
                label:SetText(key .. ": -")
            end
            lastShown = nil
            return
        end
        local character = p.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local money = "?"
        pcall(function()
            money = p.DataFolder.Currency.Value
        end)
        lines.Display:SetText("Display: " .. p.DisplayName)
        lines.Name:SetText("Name: " .. p.Name)
        lines.UserId:SetText("UserId: " .. p.UserId)
        lines.Age:SetText(string.format("Account age: %d days", p.AccountAge))
        lines.Money:SetText("Money: $" .. tostring(money))
        lines.Respect:SetText("Respect: " .. tostring(getRespect(p)))
        lines.Health:SetText(humanoid and string.format("Health: %d / %d", humanoid.Health, humanoid.MaxHealth) or "Health: -")
        lines.Armor:SetText(character and ("Armor: " .. tostring(math.floor(getArmor(character)))) or "Armor: -")
        if TG.image and lastShown ~= p then
            lastShown = p
            pcall(function()
                TG.image:SetImage(string.format("rbxthumb://type=Avatar&id=%d&w=420&h=420", p.UserId))
            end)
        end
    end
    local function need()
        local p = TG.selected()
        if not p then
            Library:Notify("Pick a player first", 3)
        end
        return p
    end
    function TG.goto(p)
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local theirs = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not root or not theirs then
            Library:Notify("Can't teleport right now", 3)
            return
        end
        root.CFrame = theirs.CFrame * CFrame.new(0, 0, 4)
        root.AssemblyLinearVelocity = Vector3.zero
    end
    local function stopSpectate()
        TG.spectating = nil
        local camera = Workspace.CurrentCamera
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if camera and humanoid then
            camera.CameraSubject = humanoid
        end
        if TG.spectateButton then
            TG.spectateButton:SetText("Spectate")
        end
    end
    local function startSpectate(p)
        TG.spectating = p
        if TG.spectateButton then
            TG.spectateButton:SetText("Unspectate")
        end
    end
    TG.spectateButton = ActionGroup:AddButton({
        Text = "Spectate",
        Func = function()
            if TG.spectating then
                stopSpectate()
                return
            end
            local p = need()
            if p then
                startSpectate(p)
            end
        end,
    })
    TG.spectateButton:AddButton({
        Text = "Goto",
        Func = function()
            local p = need()
            if p then
                TG.goto(p)
            end
        end,
    })
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    local REMOTE = { reload = "Reload", grab = "Grabbing", stomp = "Stomp" }
    local LMG_PRICE_GUARD = 4300
    local CART_PRICE_GUARD = 20
    local AC = { token = 0, busy = false, marks = {} }
    TG.actions = AC
    Spin.combat = AC
    local function cfgFor(prefix, source)
        return {
            source = source,
            accuracy = function()
                return Options[prefix .. "_Accuracy"].Value
            end,
            abortHp = function()
                return Options[prefix .. "_AbortHp"].Value
            end,
            maxTime = function()
                return Options[prefix .. "_MaxTime"].Value
            end,
            returnHome = function()
                local end_ = Options[prefix .. "_End"]
                if end_ then
                    return end_.Value == "Return To Start"
                end
                return Toggles[prefix .. "_ReturnHome"].Value
            end,
            idleVoid = function()
                local end_ = Options[prefix .. "_End"]
                return end_ ~= nil and end_.Value == "Idle In Void"
            end,
            wallCheck = function()
                local toggle = Toggles[prefix .. "_WallCheck"]
                return toggle == nil or toggle.Value
            end,
        }
    end
    AC.cfgFor = cfgFor
    AC.status = { text = "Idle", at = 0 }
    AC.targetName = nil
    AC.loopLabel = nil
    AC.busySince = 0
    function AC.setStatus(text)
        AC.status.text = text
        AC.status.at = os.clock()
    end
    local function setBusy(value)
        AC.busy = value
        AC.busySince = value and os.clock() or 0
    end
    local TARGET_CFG = cfgFor("Target", "Target")
    local activeCfg = TARGET_CFG
    function AC.mark(source, delta)
        AC.marks[source] = math.max(0, (AC.marks[source] or 0) + delta)
    end
    function AC.isActive(source)
        return (AC.marks[source] or 0) > 0
    end
    TG.connections[#TG.connections + 1] = RunService.Heartbeat:Connect(function()
        if AC.busy and AC.busySince > 0 and os.clock() - AC.busySince > 150 then
            warn("[combat] action stuck for 150s, cancelling")
            AC.stop()
            setBusy(false)
            AC.setStatus("Cancelled (stuck)")
        end
    end)
    ActionGroup:AddDivider("Combat")
    ActionGroup:AddSlider("Target_MaxTime", {
        Compact = true,
        Text = "Knock Time Limit",
        Default = 15,
        Min = 5,
        Max = 40,
        Rounding = 0,
        Suffix = "s",
    })
    ActionGroup:AddSlider("Target_AbortHp", {
        Compact = true,
        Text = "Abort Below HP",
        Default = 30,
        Min = 0,
        Max = 90,
        Rounding = 0,
    })
    ActionGroup:AddSlider("Target_Accuracy", {
        Compact = true,
        Text = "Knock Accuracy",
        Default = 70,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = " / 100",
    })
    ActionGroup:AddToggle("Target_WallCheck", {
        Text = "Wall Check",
        Default = true,
    })
    ActionGroup:AddSlider("Target_FlingLead", {
        Compact = true,
        Text = "Fling Prediction",
        Default = 100,
        Min = 0,
        Max = 200,
        Rounding = 0,
        Suffix = "%",
    })
    ActionGroup:AddToggle("Target_ReturnHome", {
        Text = "Return To Start",
        Default = true,
    })
    local function mainEvent()
        return ReplicatedStorage_:FindFirstChild("MainEvent")
    end
    local function me()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not (character and root and humanoid) or humanoid.Health <= 0 then
            return nil
        end
        return character, root, humanoid
    end
    local function theirs(p)
        local character = p and p.Parent == Players and p.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local head = character and character:FindFirstChild("Head")
        if not (root and humanoid and head) then
            return nil
        end
        return character, root, humanoid, head
    end
    local function isDead_(p)
        local character, _, humanoid = theirs(p)
        return not character or humanoid.Health <= 0 or getFlag(character, "Dead") == true
    end
    local function myGrabbed()
        local character = LocalPlayer.Character
        local effects = character and character:FindFirstChild("BodyEffects")
        local grabbed = effects and effects:FindFirstChild("Grabbed")
        return grabbed and grabbed.Value or nil
    end
    local function carriedByMe(p)
        local grabbed = myGrabbed()
        return grabbed ~= nil and grabbed == p.Character
    end
    local function isDown(p)
        local character = theirs(p)
        return character ~= nil and (isKnocked(character) or carriedByMe(p))
    end
    local function live(tok)
        return tok == AC.token
    end
    local function pause(t, tok)
        local began = os.clock()
        while os.clock() - began < t do
            if not live(tok) then
                return false
            end
            task.wait(0.03)
        end
        return live(tok)
    end
    local function inBounds(p)
        local _, root = theirs(p)
        if not root then
            return false
        end
        local pos = root.Position
        return math.abs(pos.X) < 2000 and math.abs(pos.Z) < 2000 and pos.Y > -200 and pos.Y < 800
    end
    AC.inBounds = inBounds
    local function checkTarget(p, allowDown)
        if p == LocalPlayer then
            error("that is you")
        end
        local character = theirs(p)
        if not character then
            error("target has no character right now")
        end
        if isDead_(p) then
            error("target is dead")
        end
        if character:FindFirstChildOfClass("ForceField") then
            error("target has a forcefield (just spawned)")
        end
        if not inBounds(p) then
            error("target is outside the map")
        end
        if not allowDown and isDown(p) then
            error("target is already down")
        end
    end
    local function checkSelf()
        local ar = Spin.antirage
        if ar and ar.evading and AC.busy then
            local shared = genv.DHSilentAimShared
            if shared then
                shared.fightTarget = nil
            end
            local held = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
            if held then
                pcall(function()
                    held:Deactivate()
                end)
            end
            AC.setStatus("Waiting for Anti Ragebot...")
            local began = os.clock()
            while ar.evading and AC.busy and os.clock() - began < 120 do
                task.wait(0.05)
            end
            AC.waitedAR = (AC.waitedAR or 0) + (os.clock() - began)
            AC.setStatus("Resuming...")
        end
        local _, _, humanoid = me()
        if not humanoid then
            error("you died")
        end
        local limit = activeCfg.abortHp()
        if limit > 0 and humanoid.Health < limit then
            error(string.format("health dropped below %d", limit))
        end
    end
    local function money()
        local ok, value = pcall(function()
            return LocalPlayer.DataFolder.Currency.Value
        end)
        return ok and tonumber(value) or 0
    end
    local function toolList()
        local list = {}
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        for _, tool in ipairs(backpack and backpack:GetChildren() or {}) do
            list[#list + 1] = tool
        end
        for _, tool in ipairs(LocalPlayer.Character and LocalPlayer.Character:GetChildren() or {}) do
            list[#list + 1] = tool
        end
        return list
    end
    local function hasToolNamed(name)
        for _, tool in ipairs(toolList()) do
            if tool:IsA("Tool") and tool.Name == name then
                return tool
            end
        end
        return nil
    end
    local function bestGun()
        local best, bestScore
        for _, tool in ipairs(toolList()) do
            local ammo = tool:IsA("Tool") and tool:FindFirstChild("Ammo")
            if ammo and ammo:IsA("ValueBase") then
                local damage = tool:FindFirstChild("Damage")
                local cooldown = tool:FindFirstChild("ShootingCooldown")
                local dps = (damage and tonumber(damage.Value) or 10) / math.max(cooldown and tonumber(cooldown.Value) or 0.2, 0.02)
                local score = dps + (tool:FindFirstChild("GunClientAutomatic") and 1e6 or 0) + (tool.Name == "[LMG]" and 1e9 or 0)
                if not bestScore or score > bestScore then
                    best, bestScore = tool, score
                end
            end
        end
        return best
    end
    local function buyItem(itemName, check)
        local _, root = me()
        local ignored = Workspace:FindFirstChild("Ignored")
        local shop = ignored and ignored:FindFirstChild("Shop")
        if not root or not shop then
            return false
        end
        local best, bestDist
        for _, entry in ipairs(shop:GetChildren()) do
            if entry.Name:match("^%d* ?%[(.-)%] %- %$%d+$") == itemName then
                local detector = entry:FindFirstChildWhichIsA("ClickDetector", true)
                if detector then
                    local pos = entry:GetPivot().Position
                    local dist = (pos - root.Position).Magnitude
                    if not bestDist or dist < bestDist then
                        best, bestDist = { detector = detector, pos = pos }, dist
                    end
                end
            end
        end
        if not best then
            return false
        end
        local home = root.CFrame
        local before = money()
        local function succeeded()
            if check then
                return check() and true or false
            end
            return money() < before
        end
        root.CFrame = CFrame.new(best.pos + Vector3.new(0, 3, 5))
        root.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.4)
        local bought = false
        for _ = 1, 2 do
            fireclickdetector(best.detector)
            local began = os.clock()
            while os.clock() - began < 1.2 and not succeeded() do
                task.wait(0.05)
            end
            bought = succeeded()
            if bought then
                break
            end
        end
        if root.Parent then
            root.CFrame = home
            root.AssemblyLinearVelocity = Vector3.zero
        end
        return bought
    end
    local function gunItemName(tool)
        return (tool.Name:gsub("^%[(.*)%]$", "%1"))
    end
    local function readyGun(tok)
        local character, _, humanoid = me()
        if not character then
            error("you died")
        end
        local gun = bestGun()
        if not gun then
            if money() < LMG_PRICE_GUARD then
                error("no gun in inventory and not enough cash for the LMG")
            end
            AC.setStatus("Buying LMG...")
            Library:Notify("No gun: buying the LMG", 3)
            if not buyItem("LMG", function()
                return hasToolNamed("[LMG]") ~= nil
            end) then
                error("could not buy the LMG")
            end
            gun = bestGun()
            if not gun then
                error("the LMG did not arrive")
            end
        end
        if gun.Parent ~= character then
            humanoid:EquipTool(gun)
            if not pause(0.35, tok) then
                return nil
            end
        end
        if (tonumber(gun.Ammo.Value) or 0) <= 0 then
            local remote = mainEvent()
            for attempt = 1, 2 do
                AC.setStatus("Reloading...")
                remote:FireServer(REMOTE.reload, gun)
                local began = os.clock()
                while os.clock() - began < 2 and (tonumber(gun.Ammo.Value) or 0) <= 0 do
                    if not live(tok) then
                        return nil
                    end
                    task.wait(0.05)
                end
                if (tonumber(gun.Ammo.Value) or 0) > 0 then
                    break
                end
                if attempt == 1 then
                    if money() < 100 then
                        break
                    end
                    buyItem(gunItemName(gun) .. " Ammo")
                    if gun.Parent ~= LocalPlayer.Character then
                        humanoid:EquipTool(gun)
                        pause(0.35, tok)
                    end
                end
            end
            if (tonumber(gun.Ammo.Value) or 0) <= 0 then
                error("no ammo for " .. gun.Name)
            end
        end
        return gun
    end
    local function standOnTop(p)
        local _, myRoot = me()
        local _, root = theirs(p)
        if not myRoot or not root then
            return false
        end
        myRoot.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
        myRoot.AssemblyLinearVelocity = Vector3.zero
        return true
    end
    local function knock(p, tok)
        local ensureHooks = genv.DHEnsureSilentHooks
        if ensureHooks then
            pcall(ensureHooks)
        end
        local shared = genv.DHSilentAimShared
        if not (shared and shared.hooksInstalled) then
            error("silent aim hooks could not be installed (see F9 console for the executor warning)")
        end
        if isDown(p) then
            return true
        end
        checkTarget(p)
        local gun = readyGun(tok)
        if not gun then
            return false
        end
        AC.setStatus("Attacking...")
        local orbit, angle = nil, 0
        local direction = math.random() < 0.5 and -1 or 1
        local rangeValue = gun:FindFirstChild("Range")
        local range = rangeValue and rangeValue:IsA("ValueBase") and tonumber(rangeValue.Value) or 300
        local farRadius = math.clamp(range * 0.6, 20, 55)
        local shotClear, clearAt = true, os.clock()
        local indoors, indoorsAt, closeOffset = false, 0, nil
        local ignored = Workspace:FindFirstChild("Ignored")
        local ok, result = pcall(function()
            orbit = RunService.Heartbeat:Connect(function(dt)
                if Spin.antirage and Spin.antirage.evading then
                    return
                end
                local char2, root2, hum2 = me()
                local tChar, tRoot, _, tHead = theirs(p)
                if not (char2 and tChar and tRoot) then
                    return
                end
                local center = tRoot.Position
                local aimPoint = tHead and tHead.Position or center
                local looseness = 1 - activeCfg.accuracy() / 100
                local radius = 8 + (farRadius - 8) * looseness ^ 1.4
                angle += math.rad(1100 + 500 * looseness) * direction * dt
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = Library.DHSight.filter(tChar)
                local wall = activeCfg.wallCheck()
                if wall then
                    local now = os.clock()
                    if now >= indoorsAt then
                        indoorsAt = now + 0.3
                        local walls = 0
                        for i = 0, 7 do
                            local a = i * math.pi / 4
                            if Workspace:Raycast(aimPoint, Vector3.new(math.cos(a), 0, math.sin(a)) * 30, params) then
                                walls += 1
                            end
                        end
                        indoors = walls >= 3 and Workspace:Raycast(aimPoint, Vector3.new(0, 45, 0), params) ~= nil
                    end
                    if indoors then
                        radius = math.min(radius, 7)
                    end
                end
                local offset = CFrame.fromEulerAnglesXYZ(angle, angle * 0.73, angle * 1.19) * Vector3.new(radius, 0, 0)
                if looseness > 0.02 and not (wall and indoors) then
                    offset += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 26 * looseness ^ 1.3
                end
                if Workspace:Raycast(center, offset, params) then
                    offset = Vector3.new(offset.X, math.abs(offset.Y), offset.Z)
                end
                local position = center + offset
                local blocked = false
                if wall then
                    blocked = Workspace:Raycast(position, aimPoint - position, params) ~= nil
                    if blocked then
                        for _, k in ipairs({ 0.7, 0.5, 0.35, 0.22 }) do
                            local alt = center + offset * k + Vector3.new(0, 2.5, 0)
                            if not Workspace:Raycast(alt, aimPoint - alt, params) then
                                position, blocked = alt, false
                                break
                            end
                        end
                    end
                    if blocked then
                        local candidates = { closeOffset }
                        for _, r in ipairs({ 6, 3.5, 2 }) do
                            for i = 1, 12 do
                                local y = 1 - 2 * (i - 0.5) / 12
                                local ring = math.sqrt(1 - y * y)
                                local theta = i * 2.399963
                                candidates[#candidates + 1] = Vector3.new(math.cos(theta) * ring, y, math.sin(theta) * ring) * r
                            end
                        end
                        for _, rel in ipairs(candidates) do
                            if rel then
                                local alt = center + rel
                                if not Workspace:Raycast(center, rel, params) and not Workspace:Raycast(alt, aimPoint - alt, params) then
                                    position, blocked, closeOffset = alt, false, rel
                                    break
                                end
                            end
                        end
                    end
                end
                shotClear = not blocked
                if shotClear then
                    clearAt = os.clock()
                end
                if hum2.Sit then
                    hum2.Sit = false
                end
                root2.CFrame = CFrame.lookAt(position, aimPoint)
                root2.AssemblyLinearVelocity = Vector3.zero
                root2.AssemblyAngularVelocity = Vector3.zero
            end)
            local began = os.clock()
            local limit = activeCfg.maxTime()
            local waited0 = AC.waitedAR or 0
            while live(tok) and os.clock() - began - ((AC.waitedAR or 0) - waited0) < limit do
                checkSelf()
                local tChar, _, _, tHead = theirs(p)
                if not tChar or isDead_(p) then
                    return false
                end
                if isKnocked(tChar) then
                    return true
                end
                local character, _, humanoid = me()
                if gun.Parent ~= character then
                    humanoid:EquipTool(gun)
                end
                if (tonumber(gun.Ammo.Value) or 0) <= 0 then
                    shared.fightTarget = nil
                    gun:Deactivate()
                    gun = readyGun(tok)
                    if not gun then
                        return false
                    end
                end
                shared.fightTarget = tHead
                if shotClear or not activeCfg.wallCheck() or os.clock() - clearAt > 1 then
                    gun:Activate()
                else
                    gun:Deactivate()
                end
                local untilAt = os.clock() + 0.05
                repeat
                    RunService.Heartbeat:Wait()
                    local c2 = theirs(p)
                    if not c2 or isKnocked(c2) then
                        break
                    end
                until os.clock() >= untilAt or not live(tok)
            end
            return false
        end)
        if orbit then
            orbit:Disconnect()
        end
        shared.fightTarget = nil
        pcall(function()
            gun:Deactivate()
        end)
        if not ok then
            error(result)
        end
        return result
    end
    local function suppressed(fn, ...)
        Spin.suppress += 1
        local results = table.pack(pcall(fn, ...))
        Spin.suppress = math.max(Spin.suppress - 1, 0)
        if not results[1] then
            error(results[2], 0)
        end
        return table.unpack(results, 2, results.n)
    end
    local STOMP = {
        gap = 0.06,
        tryBase = 0.45,
        tryMax = 1.2,
        lead = 1,
        leadMax = 3,
        leadMinSpeed = 2,
        window = 0.2,
    }
    local FLING = {
        attempts = 3,
        attemptTime = 1.6,
        window = 0.15,
        leadMax = 12,
        extra = 0.05,
        voidMargin = 60,
        thrownDist = 40,
    }
    local NO_FALL_STATES = { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Seated }
    local function roundTrip()
        local ok, ms = pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(ms) == "number" and ms > 0 and ms < 2000 then
            return ms / 1000
        end
        return 0.16
    end
    AC.roundTrip = roundTrip
    local function newTrail()
        return { t = {}, p = {} }
    end
    local function trailPush(trail, root)
        local now = os.clock()
        local n = #trail.t
        if n > 0 and trail.t[n] == now then
            return
        end
        trail.t[n + 1], trail.p[n + 1] = now, root.Position
        while #trail.t > 2 and now - trail.t[1] > 0.4 do
            table.remove(trail.t, 1)
            table.remove(trail.p, 1)
        end
    end
    local function trailVelocity(trail, window)
        local n = #trail.t
        if n < 2 then
            return nil
        end
        local newest = trail.t[n]
        local i = n
        while i > 1 and newest - trail.t[i - 1] <= window do
            i -= 1
        end
        local dt = newest - trail.t[i]
        if dt < 0.04 then
            return nil
        end
        return (trail.p[n] - trail.p[i]) / dt
    end
    AC.newTrail, AC.trailPush, AC.trailVelocity = newTrail, trailPush, trailVelocity
    local function stompBody(p, tok)
        local remote = mainEvent()
        if not remote then
            error("MainEvent not found")
        end
        local _, _, myHumanoid = me()
        if not myHumanoid then
            return false
        end
        local savedStates = {}
        for _, state in ipairs(NO_FALL_STATES) do
            savedStates[state] = myHumanoid:GetStateEnabled(state)
            myHumanoid:SetStateEnabled(state, false)
        end
        if myHumanoid.Sit then
            myHumanoid.Sit = false
        end
        local trip = roundTrip()
        local trail = newTrail()
        local function pin()
            local ar = Spin.antirage
            if ar and ar.evading then
                return
            end
            local _, myRoot = me()
            local tChar, tRoot = theirs(p)
            if not myRoot or not tChar then
                return
            end
            local body = tChar:FindFirstChild("UpperTorso") or tRoot
            local spot = Vector3.new(tRoot.Position.X, math.max(tRoot.Position.Y, body.Position.Y) + 3, tRoot.Position.Z)
            trailPush(trail, tRoot)
            local vel = trailVelocity(trail, STOMP.window) or tRoot.AssemblyLinearVelocity
            local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
            if STOMP.lead > 0 and speed > STOMP.leadMinSpeed and speed < 150 then
                local ahead = Vector3.new(vel.X, 0, vel.Z) * ((trip + 0.05) * STOMP.lead)
                if ahead.Magnitude > STOMP.leadMax then
                    ahead = ahead.Unit * STOMP.leadMax
                end
                spot += ahead
            end
            myRoot.CFrame = CFrame.new(spot) * myRoot.CFrame.Rotation
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end
        local stepped = RunService.Stepped:Connect(pin)
        local beat = RunService.Heartbeat:Connect(pin)
        local ok, err = pcall(function()
            AC.setStatus("Stomping...")
            pin()
            local began = os.clock()
            local tryTime = math.clamp(STOMP.tryBase + trip, STOMP.tryBase, STOMP.tryMax)
            local nextStomp = 0
            while live(tok) and os.clock() - began < tryTime do
                if isDead_(p) then
                    return
                end
                local character = theirs(p)
                if not character or not isKnocked(character) then
                    return
                end
                local waitStart = os.clock()
                checkSelf()
                began += os.clock() - waitStart
                local now = os.clock()
                if now >= nextStomp then
                    nextStomp = now + STOMP.gap
                    if Spin.sounds then
                        Spin.sounds.markStomp()
                    end
                    remote:FireServer(REMOTE.stomp)
                end
                RunService.Heartbeat:Wait()
            end
        end)
        stepped:Disconnect()
        beat:Disconnect()
        local _, myRoot = me()
        if myRoot then
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end
        for state, enabled in pairs(savedStates) do
            pcall(myHumanoid.SetStateEnabled, myHumanoid, state, enabled)
        end
        if not ok then
            error(err, 0)
        end
        return isDead_(p)
    end
    local function stomp(p, tok)
        return suppressed(stompBody, p, tok)
    end
    local function grabBody(p, tok)
        local remote = mainEvent()
        for _ = 1, 5 do
            if carriedByMe(p) then
                return true
            end
            local character = theirs(p)
            if not character or not live(tok) or not isKnocked(character) then
                return false
            end
            checkSelf()
            AC.setStatus("Picking up...")
            standOnTop(p)
            if not pause(0.25, tok) then
                return false
            end
            remote:FireServer(REMOTE.grab, false)
            pause(0.4, tok)
        end
        return carriedByMe(p)
    end
    local function grab(p, tok)
        return suppressed(grabBody, p, tok)
    end
    local function settle(cf, frames)
        for _ = 1, frames do
            local _, root = me()
            if not root then
                return
            end
            root.CFrame = cf
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            RunService.Heartbeat:Wait()
        end
    end
    local actions = {}
    function actions.knock(p, tok)
        return knock(p, tok)
    end
    function actions.kill(p, tok)
        if knock(p, tok) then
            local killed = stomp(p, tok)
            if not killed and live(tok) then
                AC.stompFailed = true
            end
            return killed
        end
        return false
    end
    function actions.bringKnock(p, tok, origin)
        if not isDown(p) and not knock(p, tok) then
            return false
        end
        if not grab(p, tok) then
            error("could not pick the target up before they revived")
        end
        local _, root2 = me()
        local _, tRoot = theirs(p)
        if not root2 or not tRoot then
            return false
        end
        AC.setStatus("Bringing...")
        root2.CFrame = origin
        root2.AssemblyLinearVelocity = Vector3.zero
        local began = os.clock()
        while live(tok) and os.clock() - began < 2.5 and (tRoot.Position - root2.Position).Magnitude > 8 do
            task.wait(0.05)
        end
        local arrived = (tRoot.Position - origin.Position).Magnitude <= 12
        return arrived
    end
    function actions.fling(p, tok)
        checkTarget(p, true)
        local _, myRoot, humanoid = me()
        local _, tRoot = theirs(p)
        if humanoid.Sit then
            humanoid.Sit = false
        end
        AC.setStatus("Flinging...")
        local startPos = tRoot.Position
        local safeCF = myRoot.CFrame
        local voidY = Workspace.FallenPartsDestroyHeight + FLING.voidMargin
        local savedStates = {}
        for _, state in ipairs(NO_FALL_STATES) do
            savedStates[state] = humanoid:GetStateEnabled(state)
            humanoid:SetStateEnabled(state, false)
        end
        local connections = {}
        local flung = false
        local trail = newTrail()
        local trip, tripAt = roundTrip(), os.clock()
        local function leadTime()
            local now = os.clock()
            if now - tripAt > 0.5 then
                trip, tripAt = roundTrip(), now
            end
            local scale = Options.Target_FlingLead and Options.Target_FlingLead.Value / 100 or 1
            return math.clamp((trip + FLING.extra) * scale, 0, 0.6)
        end
        local function aimAt(t2)
            trailPush(trail, t2)
            local vel = t2.AssemblyLinearVelocity
            if vel.Magnitude > 120 or vel.Magnitude ~= vel.Magnitude then
                return t2.CFrame
            end
            vel = trailVelocity(trail, FLING.window) or vel
            if vel.Magnitude > 120 then
                return t2.CFrame
            end
            local lead = leadTime()
            local offset = Vector3.new(vel.X * lead, math.clamp(vel.Y * lead, -4, 4), vel.Z * lead)
            if offset.Magnitude > FLING.leadMax then
                offset = offset.Unit * FLING.leadMax
            end
            return t2.CFrame + offset
        end
        local function follow()
            local _, r2 = me()
            local _, t2 = theirs(p)
            if r2 and t2 then
                r2.CFrame = aimAt(t2)
                r2.AssemblyLinearVelocity = Vector3.zero
                r2.AssemblyAngularVelocity = Vector3.new(0, 9e4, 0)
            end
        end
        local function stopFollowing()
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            connections = {}
        end
        local dropped = false
        local ok, err = pcall(function()
            for _ = 1, FLING.attempts do
                local _, r0 = me()
                local _, t0 = theirs(p)
                if r0 and t0 then
                    r0.CFrame = aimAt(t0)
                    r0.AssemblyLinearVelocity = Vector3.zero
                end
                connections = { RunService.Stepped:Connect(follow), RunService.Heartbeat:Connect(follow) }
                local began = os.clock()
                while live(tok) and os.clock() - began < FLING.attemptTime and not flung do
                    checkSelf()
                    local _, t2 = theirs(p)
                    local _, r2 = me()
                    if not t2 or not r2 then
                        break
                    end
                    if r2.Position.Y < voidY then
                        dropped = true
                        break
                    end
                    if os.clock() - began > 0.3 and (r2.Position - aimAt(t2).Position).Magnitude > FLING.thrownDist then
                        break
                    end
                    if (t2.Position - startPos).Magnitude > 150 or t2.AssemblyLinearVelocity.Magnitude > 150 then
                        flung = true
                    end
                    RunService.Heartbeat:Wait()
                end
                stopFollowing()
                if flung or dropped or not live(tok) then
                    break
                end
                local _, hereRoot = me()
                if hereRoot then
                    settle(hereRoot.CFrame, 6)
                end
                if not pause(0.25, tok) then
                    break
                end
            end
        end)
        stopFollowing()
        local _, r3 = me()
        if r3 then
            r3.AssemblyAngularVelocity = Vector3.zero
            r3.AssemblyLinearVelocity = Vector3.zero
            if dropped then
                settle(safeCF, 8)
            end
        end
        local _, _, myHumanoid = me()
        if myHumanoid then
            for state, enabled in pairs(savedStates) do
                pcall(myHumanoid.SetStateEnabled, myHumanoid, state, enabled)
            end
        end
        if not ok then
            error(err)
        end
        if dropped and not flung then
            error("you were thrown toward the void, fling stopped")
        end
        return flung
    end
    local function cartIntact(cart)
        local main = cart and cart:FindFirstChild("Main")
        if not main then
            return false
        end
        for _, name in ipairs({ "LBWheel", "LTWheel", "RBWheel", "RTWheel" }) do
            local wheel = cart:FindFirstChild(name)
            if not wheel or (wheel.Position - main.Position).Magnitude > 15 then
                return false
            end
        end
        return cart:FindFirstChild("Seat") ~= nil and cart:FindFirstChildWhichIsA("VehicleSeat") ~= nil
    end
    function actions.bringCart(p, tok, origin)
        checkTarget(p, true)
        local character, _, humanoid = me()
        local vehicles = Workspace:FindFirstChild("OldVehicles")
        local function myCart()
            return vehicles and vehicles:FindFirstChild(LocalPlayer.Name .. "BIKE")
        end
        if not cartIntact(myCart()) then
            if money() < CART_PRICE_GUARD then
                error("not enough cash for the cart")
            end
            local oldCart = myCart()
            AC.setStatus("Buying cart...")
            if not buyItem("FoodsCart", function()
                local cart = myCart()
                return cart ~= nil and cart ~= oldCart or (cart ~= nil and cartIntact(cart))
            end) then
                error("could not buy a working cart")
            end
            if not pause(0.8, tok) then
                return false
            end
        end
        local cart = myCart()
        local seat = cart and cart:FindFirstChild("Seat")
        if not (cart and seat and seat:IsA("Seat") and cartIntact(cart)) then
            error("the cart is broken")
        end
        seat.Disabled = false
        if not (humanoid.SeatPart and humanoid.SeatPart:IsDescendantOf(cart)) then
            local driver = cart:FindFirstChildWhichIsA("VehicleSeat")
            driver:Sit(humanoid)
            if not pause(0.4, tok) then
                return false
            end
        end
        AC.setStatus("Fetching with cart...")
        local seatOffset = cart:GetPivot():ToObjectSpace(seat.CFrame)
        local seated = false
        local result = false
        local ok, err = pcall(function()
            local began = os.clock()
            while live(tok) and os.clock() - began < 4 do
                checkSelf()
                local tChar, tRoot, tHum = theirs(p)
                if not tChar or tHum.Health <= 0 then
                    return
                end
                if seat.Occupant == tHum then
                    seated = true
                    break
                end
                cart:PivotTo(CFrame.new(tRoot.Position - Vector3.new(0, 2.6, 0)) * seatOffset:Inverse())
                task.wait(0.1)
            end
            if not seated then
                return
            end
            AC.setStatus("Driving back...")
            cart:PivotTo(origin * CFrame.new(0, 2, 0))
            local arrived = os.clock()
            while live(tok) and os.clock() - arrived < 0.6 do
                task.wait(0.05)
            end
        end)
        pcall(function()
            seat.Disabled = true
            task.wait(0.35)
            seat.Disabled = false
        end)
        if not ok then
            error(err)
        end
        if not seated then
            error("the target never sat down")
        end
        local _, tRoot = theirs(p)
        result = tRoot ~= nil and (tRoot.Position - origin.Position).Magnitude <= 12
        return result
    end
    local LABEL = { knock = "Knock", kill = "Kill", fling = "Fling", bringKnock = "Bring (Knock)", bringCart = "Bring (Cart)" }
    local ENDS_AT_START = { bringKnock = true, bringCart = true, fling = true }
    function AC.stop()
        AC.token += 1
        local shared = genv.DHSilentAimShared
        if shared then
            shared.fightTarget = nil
        end
        pcall(function()
            local tool = getEquippedWeapon()
            if tool then
                tool:Deactivate()
            end
        end)
    end
    AC.park = { active = false }
    function AC.unpark()
        local P = AC.park
        if not P.active then
            return
        end
        P.active = false
        for _, key in ipairs({ "step", "beat" }) do
            if P[key] then
                P[key]:Disconnect()
                P[key] = nil
            end
        end
        for part, can in pairs(P.saved or {}) do
            pcall(function()
                part.CanCollide = can
            end)
        end
        local _, root = me()
        if root and P.home then
            root.CFrame = P.home
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        AC.mark(P.source, -1)
        if not AC.busy then
            Spin.actionAnchor = nil
            AC.setStatus("Returned")
        end
    end
    function AC.parkVoid(home, source)
        if AC.park.active then
            return
        end
        local character, root = me()
        if not root then
            return
        end
        local floorY = Workspace.FallenPartsDestroyHeight + 30
        local angle, distance = math.random() * math.pi * 2, 200 + math.random() * 600
        local voidCF = CFrame.new(home.X + math.cos(angle) * distance, math.max(-400, floorY), home.Z + math.sin(angle) * distance)
        local P = { active = true, home = home, source = source, saved = {} }
        AC.park = P
        AC.mark(source, 1)
        Spin.actionAnchor = home.Position
        local function collide()
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") and P.saved[part] == nil then
                    P.saved[part] = part.CanCollide
                    part.CanCollide = false
                end
            end
        end
        collide()
        local nextScan = os.clock() + 1
        local function hold()
            local char2, root2 = me()
            if not P.active then
                return
            end
            if not char2 or char2 ~= character then
                P.home = nil
                AC.unpark()
                return
            end
            if os.clock() >= nextScan then
                nextScan = os.clock() + 1
                collide()
            end
            root2.CFrame = voidCF
            root2.AssemblyLinearVelocity = Vector3.zero
            root2.AssemblyAngularVelocity = Vector3.zero
        end
        hold()
        P.step = RunService.Stepped:Connect(hold)
        P.beat = RunService.Heartbeat:Connect(hold)
        AC.setStatus("Idle in void")
        if not Toggles.Replicate_Enabled.Value then
            Library:Notify("Idling in void. Turn on Replicate Character to see and move; Stop returns you", 4)
        end
    end
    local function execute(name, p, tok, cfg)
        if Spin.desync then
            Spin.desync.sync("action", 8)
        end
        local _, startRoot = me()
        if not startRoot then
            error("you are dead")
        end
        activeCfg = cfg or TARGET_CFG
        AC.targetName = p.Name
        AC.target = p
        AC.taskName = LABEL[name]
        local origin = startRoot.CFrame
        AC.stompFailed = false
        if AC.park.active then
            origin = AC.park.home
            AC.unpark()
        end
        local previousTool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
        AC.mark(activeCfg.source, 1)
        Spin.actionAnchor = origin.Position
        local ok, result = pcall(actions[name], p, tok, origin)
        local function cleanup()
            local shared = genv.DHSilentAimShared
            if shared then
                shared.fightTarget = nil
            end
            local character, root, humanoid = me()
            if not character then
                return
            end
            local stopped = not live(tok)
            local failedStomp = AC.stompFailed == true and not stopped
            local voidIdle = activeCfg.idleVoid() and not ENDS_AT_START[name] and not stopped and not failedStomp
            local goHome = ENDS_AT_START[name] or stopped or activeCfg.returnHome() or failedStomp
            if goHome then
                AC.setStatus(failedStomp and "Stomp missed, going back" or "Returning...")
            end
            pcall(function()
                local gun = getEquippedWeapon()
                if gun then
                    gun:Deactivate()
                end
            end)
            if myGrabbed() ~= nil then
                if root and goHome then
                    settle(origin, 20)
                end
                mainEvent():FireServer(REMOTE.grab, false)
                task.wait(0.2)
            end
            if root and goHome then
                settle(origin, name == "fling" and 45 or 10)
            end
            pcall(function()
                if previousTool and previousTool.Parent == LocalPlayer.Backpack then
                    humanoid:EquipTool(previousTool)
                elseif not previousTool and getEquippedWeapon() then
                    humanoid:UnequipTools()
                end
            end)
            if voidIdle then
                AC.parkVoid(origin, activeCfg.source)
            end
        end
        local cleaned, cleanErr = pcall(cleanup)
        AC.stompFailed = false
        AC.setStatus(ok and (result and "Done" or "Did not succeed") or "Failed")
        AC.mark(activeCfg.source, -1)
        Spin.actionAnchor = AC.park.active and AC.park.home.Position or nil
        if AC.park.active then
            AC.setStatus("Idle in void")
        end
        if not cleaned then
            warn("[combat] cleanup failed: " .. tostring(cleanErr))
        end
        if not ok then
            error(result, 0)
        end
        return result
    end
    function AC.runOn(name, p, cfg)
        if AC.busy then
            Library:Notify("Already running an action, press Stop first", 3)
            return false
        end
        setBusy(true)
        AC.token += 1
        local tok = AC.token
        task.spawn(function()
            local ok, result = pcall(execute, name, p, tok, cfg)
            setBusy(false)
            if not ok then
                Library:Notify(LABEL[name] .. " failed: " .. tostring(result), 5)
            elseif live(tok) then
                Library:Notify(LABEL[name] .. (result and " done" or " did not succeed"), 3)
            end
        end)
        return true
    end
    function AC.run(name)
        local p = need()
        if p then
            AC.runOn(name, p, TARGET_CFG)
        end
    end
    function AC.runLoop(name, p, cfg, keepGoing, onEnd)
        AC.mark(cfg.source, 1)
        AC.targetName = p.Name
        AC.target = p
        AC.taskName = LABEL[name]
        AC.loopLabel = LABEL[name]
        task.spawn(function()
            local misses = 0
            while keepGoing() and p.Parent == Players do
                if not AC.busy then
                    local character = theirs(p)
                    local wanted = character ~= nil and not isDead_(p)
                    if name == "knock" then
                        wanted = wanted and not isDown(p)
                    elseif name == "fling" and character then
                        local _, tRoot = theirs(p)
                        wanted = wanted and tRoot ~= nil and tRoot.AssemblyLinearVelocity.Magnitude < 80
                    end
                    if wanted and (character:FindFirstChildOfClass("ForceField") or not inBounds(p)) then
                        wanted = false
                    end
                    if not wanted and not AC.busy then
                        AC.setStatus(character and "Waiting for target..." or "Waiting for respawn...")
                    end
                    if wanted then
                        setBusy(true)
                        AC.token += 1
                        local tok = AC.token
                        local ok, result = pcall(execute, name, p, tok, cfg)
                        setBusy(false)
                        if not ok then
                            local message = tostring(result)
                            local died = message:find("you died", 1, true) ~= nil
                            local transient = died or message:find("target has", 1, true) ~= nil
                                or message:find("target is", 1, true) ~= nil or message:find("revived", 1, true) ~= nil
                            if not transient or not keepGoing() then
                                Library:Notify(LABEL[name] .. " loop stopped: " .. message, 5)
                                break
                            end
                            AC.setStatus(died and "Waiting for respawn..." or "Waiting for target...")
                            local began = os.clock()
                            while died and keepGoing() and not me() and os.clock() - began < 20 do
                                task.wait(0.5)
                            end
                            task.wait(1)
                            if not died then
                                misses += 1
                            end
                        else
                            misses = result and 0 or misses + 1
                        end
                        if result and name == "fling" then
                            task.wait(0.6)
                        end
                        if misses >= 3 then
                            Library:Notify(LABEL[name] .. " loop stopped: 3 attempts in a row did not succeed", 5)
                            break
                        end
                    end
                end
                task.wait(0.4)
            end
            AC.mark(cfg.source, -1)
            AC.loopLabel = nil
            if onEnd then
                onEnd()
            end
        end)
    end
    local loopName
    local function startLoop(name, p)
        loopName = name
        AC.runLoop(name, p, TARGET_CFG, function()
            return loopName == name and Toggles["Target_Loop_" .. name].Value
        end, function()
            if loopName == name then
                loopName = nil
            end
            pcall(function()
                Toggles["Target_Loop_" .. name]:SetValue(false)
            end)
        end)
    end
    local COMBAT_ACTIONS = {
        { "knock", "Knock", "Shoots the target down with silent aim while orbiting them" },
        { "kill", "Kill", "Knocks the target and stomps them" },
        { "fling", "Fling", "Flings the target away" },
    }
    ActionGroup:AddDivider("Actions")
    for _, entry in ipairs(COMBAT_ACTIONS) do
        local key = entry[1]
        ActionGroup:AddButton({
            Text = entry[2],
            Func = function()
                AC.run(key)
            end,
        })
    end
    for _, entry in ipairs(COMBAT_ACTIONS) do
        local key = entry[1]
        ActionGroup:AddToggle("Target_Loop_" .. key, {
            Text = "Loop " .. entry[2],
            Default = false,
            Callback = function(value)
                if value then
                    local p = need()
                    if not p then
                        Toggles["Target_Loop_" .. key]:SetValue(false)
                        return
                    end
                    if loopName and loopName ~= key then
                        Toggles["Target_Loop_" .. loopName]:SetValue(false)
                    end
                    startLoop(key, p)
                elseif loopName == key then
                    loopName = nil
                    AC.stop()
                end
            end,
        })
    end
    ActionGroup:AddButton({
        Text = "Stop",
        Func = function()
            local active = loopName
            loopName = nil
            if active then
                pcall(function()
                    Toggles["Target_Loop_" .. active]:SetValue(false)
                end)
            end
            AC.stop()
        end,
    })
    ActionGroup:AddDivider("Bring")
    ActionGroup:AddButton({
        Text = "Bring (Cart)",
        Func = function()
            AC.run("bringCart")
        end,
    })
    ActionGroup:AddButton({
        Text = "Bring (Knock)",
        Func = function()
            AC.run("bringKnock")
        end,
    })
    TG.connections[#TG.connections + 1] = Players.PlayerAdded:Connect(function()
        task.defer(refreshList)
    end)
    TG.connections[#TG.connections + 1] = Players.PlayerRemoving:Connect(function(p)
        if TG.spectating == p then
            stopSpectate()
        end
        task.defer(refreshList)
    end)
    Options.Target_Player:OnChanged(function()
        setInfo(TG.selected())
    end)
    local nextInfo = 0
    TG.connections[#TG.connections + 1] = RunService.RenderStepped:Connect(function()
        local now = os.clock()
        if TG.spectating then
            local theirs = TG.spectating
            local humanoid = theirs.Character and theirs.Character:FindFirstChildOfClass("Humanoid")
            local camera = Workspace.CurrentCamera
            if humanoid and camera and camera.CameraSubject ~= humanoid then
                camera.CameraSubject = humanoid
            end
        end
        if now >= nextInfo then
            nextInfo = now + 0.5
            setInfo(TG.selected())
        end
    end)
    function TG.destroy()
        pcall(function()
            AC.stop()
        end)
        pcall(AC.unpark)
        if TG.spectating then
            pcall(stopSpectate)
        end
        for _, connection in ipairs(TG.connections) do
            connection:Disconnect()
        end
        TG.connections = {}
    end
    refreshList()
end)()
;(function()
    local UserInputService = game:GetService("UserInputService")
    local AC = Spin.combat
    local RG = { connections = {}, loopToken = 0, loopRunning = false, target = nil, wasPressed = false }
    Spin.rage = RG
    local Group = Tabs.Rage:AddLeftGroupbox("Target Selection", "crosshair")
    local Box = Tabs.Rage:AddTabbox({ Side = "Right", Name = "Rage" })
    local SettingsGroup = Box:AddTab("Settings", "sliders-horizontal")
    local InfoTab = Box:AddTab("Info", "info")
    Group:AddToggle("Rage_Enabled", {
        Text = "Enabled",
        Default = false,
    })
    Group:AddLabel("Select key"):AddKeyPicker("Rage_Key", {
        Default = "Z",
        Mode = "Hold",
        Text = "Rage Target",
        NoUI = false,
    })
    Group:AddDropdown("Rage_Action", {
        Values = { "Kill", "Knock" },
        Default = "Kill",
        Text = "Action",
    })
    Group:AddDropdown("Rage_Mode", {
        Values = { "Once", "Loop" },
        Default = "Once",
        Text = "Mode",
    })
    Group:AddDropdown("Rage_Selection", {
        Values = { "Closest To Crosshair", "Closest To Me" },
        Default = "Closest To Crosshair",
        Text = "Selection",
    })
    Group:AddSlider("Rage_FOV", {
        Compact = true,
        Text = "Crosshair FOV",
        Default = 400,
        Min = 50,
        Max = 1500,
        Rounding = 0,
        Suffix = " px",
    })
    Group:AddSlider("Rage_MaxDistance", {
        Compact = true,
        Text = "Max Distance",
        Default = 1500,
        Min = 100,
        Max = 2000,
        Rounding = 0,
        Suffix = " studs",
    })
    RG.status = Group:AddLabel({ Text = "Idle", DoesWrap = true })
    Group:AddButton({
        Text = "Stop",
        Func = function()
            RG.loopToken += 1
            RG.loopRunning = false
            AC.stop()
            AC.unpark()
        end,
    })
    SettingsGroup:AddSlider("Rage_MaxTime", {
        Compact = true,
        Text = "Knock Time Limit",
        Default = 15,
        Min = 5,
        Max = 40,
        Rounding = 0,
        Suffix = "s",
    })
    SettingsGroup:AddSlider("Rage_AbortHp", {
        Compact = true,
        Text = "Abort Below HP",
        Default = 30,
        Min = 0,
        Max = 90,
        Rounding = 0,
    })
    SettingsGroup:AddSlider("Rage_Accuracy", {
        Compact = true,
        Text = "Knock Accuracy",
        Default = 70,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = " / 100",
    })
    SettingsGroup:AddToggle("Rage_WallCheck", {
        Text = "Wall Check",
        Default = true,
    })
    SettingsGroup:AddDropdown("Rage_End", {
        Values = { "Return To Start", "Idle In Void" },
        Default = "Return To Start",
        Text = "After Action",
    })
    InfoTab:AddToggle("Rage_InfoEnabled", {
        Text = "Show Target HUD",
        Default = false,
    })
    InfoTab:AddToggle("Rage_InfoOnlyActive", {
        Text = "Only While Active",
        Default = true,
    })
    InfoTab:AddToggle("Rage_InfoLock", {
        Text = "Lock Position",
        Default = false,
    })
    InfoTab:AddLabel("Accent Color"):AddColorPicker("Rage_InfoColor", {
        Default = Color3.fromRGB(103, 103, 103),
        Title = "Target HUD accent color",
    })
    InfoTab:AddDropdown("Rage_InfoFont", {
        Values = ESP_FONT_NAMES,
        Default = "Gotham",
        Text = "Font",
        Searchable = true,
    })
    InfoTab:AddSlider("Rage_InfoSize", {
        Compact = true,
        Text = "Size",
        Default = 14,
        Min = 8,
        Max = 28,
        Rounding = 0,
        Suffix = " px",
    })
    InfoTab:AddSlider("Rage_InfoBg", {
        Compact = true,
        Text = "Background Transparency",
        Default = 0,
        Min = 0,
        Max = 0.9,
        Rounding = 2,
    })
    InfoTab:AddSlider("Rage_InfoX", {
        Compact = true,
        Text = "Position X",
        Default = 2,
        Min = 0,
        Max = 100,
        Rounding = 1,
        Suffix = " %",
    })
    InfoTab:AddSlider("Rage_InfoY", {
        Compact = true,
        Text = "Position Y",
        Default = 40,
        Min = 0,
        Max = 100,
        Rounding = 1,
        Suffix = " %",
    })
    local TweenService_ = game:GetService("TweenService")
    local HUD_W, HUD_H = 240, 164
    local infoGui, infoLabel, hud
    local thumbs = {}
    local dragging
    local function loadThumb(userId)
        if thumbs[userId] ~= nil then
            return
        end
        thumbs[userId] = false
        task.spawn(function()
            local ok, image = pcall(function()
                return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            thumbs[userId] = ok and image or nil
        end)
    end
    local function make(class, props, parent)
        local inst = Instance.new(class)
        for key, value in pairs(props) do
            inst[key] = value
        end
        inst.Parent = parent
        return inst
    end
    local function logoAsset()
        local ok, asset = pcall(getcustomasset, "astral_dahood_logo_small.png")
        return ok and asset or ""
    end
    local function bar(parent, y, label)
        local back = make("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(66, y),
            Size = UDim2.new(1, -74, 0, 15),
        }, parent)
        make("UICorner", { CornerRadius = UDim.new(0, 3) }, back)
        local stroke = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, back)
        local fill = make("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, back)
        make("UICorner", { CornerRadius = UDim.new(0, 3) }, fill)
        local text = make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            TextSize = 11,
            Text = label,
            ZIndex = 3,
        }, back)
        return { back = back, stroke = stroke, fill = fill, text = text, shown = 1 }
    end
    local function ensureInfo()
        if infoGui and infoGui.Parent and infoLabel and infoLabel.Parent then
            return true
        end
        if infoGui then
            pcall(function()
                infoGui:Destroy()
            end)
        end
        infoGui, infoLabel, hud = nil, nil, nil
        local gui = Instance.new("ScreenGui")
        gui.Name = "DHRageInfo"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 101
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local ok = pcall(function()
            gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
        end)
        if not ok or not gui.Parent then
            gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end
        local frame = make("Frame", {
            Name = "Window",
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(HUD_W, HUD_H),
            Visible = false,
        }, gui)
        make("UICorner", { CornerRadius = UDim.new(0, 4) }, frame)
        local stroke = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
        local scale = make("UIScale", {}, frame)
        local titleBar = make("Frame", {
            Name = "Title",
            Active = true,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 34),
        }, frame)
        local logo = make("ImageLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(8, 3),
            Size = UDim2.fromOffset(47, 28),
            ScaleType = Enum.ScaleType.Fit,
            Image = logoAsset(),
        }, titleBar)
        local title = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(62, 0),
            Size = UDim2.new(1, -70, 1, 0),
            Text = "target",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, titleBar)
        local topLine = make("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 34),
            Size = UDim2.new(1, 0, 0, 1),
        }, frame)
        local progress = make("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 34),
            Size = UDim2.new(0, 0, 0, 1),
            Visible = false,
            ZIndex = 2,
        }, frame)
        local panel = make("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 41),
            Size = UDim2.new(1, -12, 1, -47),
        }, frame)
        make("UICorner", { CornerRadius = UDim.new(0, 4) }, panel)
        local panelStroke = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
        local portrait = make("ImageLabel", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.fromOffset(50, 50),
        }, panel)
        make("UICorner", { CornerRadius = UDim.new(0, 4) }, portrait)
        local portraitStroke = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, portrait)
        local nameLabel = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(66, 6),
            Size = UDim2.new(1, -74, 0, 16),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, panel)
        local hpBar = bar(panel, 25, "HP")
        local armorBar = bar(panel, 43, "Armor")
        local midLine = make("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(8, 66),
            Size = UDim2.new(1, -16, 0, 1),
        }, panel)
        local function row(y, key)
            local left = make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(8, y),
                Size = UDim2.new(0, 50, 0, 14),
                Text = key,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, panel)
            local right = make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(58, y),
                Size = UDim2.new(1, -66, 0, 14),
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, panel)
            return left, right
        end
        local taskKey, task_ = row(73, "Task")
        local statusKey, statusLabel = row(91, "Status")
        titleBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and not Toggles.Rage_InfoLock.Value then
                local mouse = UserInputService:GetMouseLocation()
                dragging = { dx = mouse.X - frame.AbsolutePosition.X, dy = mouse.Y - frame.AbsolutePosition.Y }
            end
        end)
        table.insert(RG.connections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
                dragging = nil
            end
        end))
        infoGui, infoLabel = gui, frame
        hud = {
            frame = frame, stroke = stroke, scale = scale, title = title, logo = logo,
            topLine = topLine, progress = progress, progressShown = 0, panel = panel, panelStroke = panelStroke, midLine = midLine,
            portrait = portrait, portraitStroke = portraitStroke, name = nameLabel, hp = hpBar, armor = armorBar,
            task = task_, status = statusLabel, keys = { taskKey, statusKey },
        }
        return true
    end
    local function hideInfo()
        if infoLabel then
            infoLabel.Visible = false
        end
    end
    local function setBar(b, value, max, text, color, dt)
        local want = max > 0 and math.clamp(value / max, 0, 1) or 0
        b.shown += (want - b.shown) * math.clamp(dt * 12, 0, 1)
        b.fill.Size = UDim2.fromScale(b.shown, 1)
        b.fill.BackgroundColor3 = color
        b.text.Text = text
    end
    local lastHud = os.clock()
    local function updateInfo()
        local now = os.clock()
        local dt = math.min(now - lastHud, 0.1)
        lastHud = now
        local antiRage = genv.DHAntiRage
        local arUi = antiRage and antiRage.hudState and antiRage.hudState() or nil
        if not Toggles.Rage_InfoEnabled.Value and not arUi then
            hideInfo()
            return
        end
        local aura = Spin.killaura
        local auraOn = aura ~= nil and aura.isOn ~= nil and aura.isOn()
        local auraShown = auraOn and not AC.busy and aura.current ~= nil and #aura.targets > 0
        local active = AC.isActive("Rage") or AC.isActive("Target") or RG.loopRunning or auraOn or arUi ~= nil
        if Toggles.Rage_InfoOnlyActive.Value and not active and now - AC.status.at > 4 then
            hideInfo()
            return
        end
        local camera = Workspace.CurrentCamera
        if not camera or not ensureInfo() then
            return
        end
        local font = Enum.Font[Options.Rage_InfoFont.Value] or Enum.Font.GothamMedium
        local accent = Options.Rage_InfoColor.Value
        local target = AC.target
        if auraShown then
            target = aura.current.player
        elseif auraOn and not AC.busy then
            target = nil
        end
        if arUi then
            target = arUi.who or nil
        end
        local character = target and target.Parent == Players and target.Character or nil
        if auraShown and not target and not arUi then
            character = aura.current.character
        end
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local frame = hud.frame
        frame.Visible = true
        local scheme = Library.Scheme
        local bgT = Options.Rage_InfoBg.Value
        frame.BackgroundColor3 = scheme.BackgroundColor
        frame.BackgroundTransparency = bgT
        hud.scale.Scale = Options.Rage_InfoSize.Value / 14
        hud.stroke.Color = scheme.OutlineColor
        hud.topLine.BackgroundColor3 = scheme.OutlineColor
        hud.midLine.BackgroundColor3 = scheme.OutlineColor
        hud.panel.BackgroundColor3 = scheme.MainColor
        hud.panel.BackgroundTransparency = bgT
        hud.panelStroke.Color = scheme.OutlineColor
        hud.portrait.BackgroundColor3 = scheme.BackgroundColor
        hud.portraitStroke.Color = scheme.OutlineColor
        if hud.logo.Image == "" then
            hud.logo.Image = logoAsset()
        end
        for _, b in ipairs({ hud.hp, hud.armor }) do
            b.back.BackgroundColor3 = scheme.BackgroundColor
            b.stroke.Color = scheme.OutlineColor
        end
        for _, label in ipairs({ hud.title, hud.name, hud.task, hud.status, hud.hp.text, hud.armor.text, hud.keys[1], hud.keys[2] }) do
            label.Font = font
            label.TextColor3 = scheme.FontColor
        end
        hud.title.TextTransparency = 0.5
        hud.keys[1].TextTransparency = 0.5
        hud.keys[2].TextTransparency = 0.5
        local viewport = camera.ViewportSize
        local scale = hud.scale.Scale
        local width, height = HUD_W * scale, HUD_H * scale
        if dragging then
            local mouse = UserInputService:GetMouseLocation()
            local x = math.clamp(mouse.X - dragging.dx, 0, math.max(viewport.X - width, 0))
            local y = math.clamp(mouse.Y - dragging.dy, 0, math.max(viewport.Y - height, 0))
            frame.Position = UDim2.fromOffset(x, y)
            Options.Rage_InfoX:SetValue(math.floor(x / viewport.X * 1000) / 10)
            Options.Rage_InfoY:SetValue(math.floor(y / viewport.Y * 1000) / 10)
        else
            local x = math.clamp(viewport.X * Options.Rage_InfoX.Value / 100, 0, math.max(viewport.X - width, 0))
            local y = math.clamp(viewport.Y * Options.Rage_InfoY.Value / 100, 0, math.max(viewport.Y - height, 0))
            frame.Position = UDim2.fromOffset(x, y)
        end
        if target and target.Parent == Players then
            loadThumb(target.UserId)
            local image = thumbs[target.UserId]
            hud.portrait.Image = type(image) == "string" and image or ""
            hud.name.Text = target.DisplayName ~= target.Name and (target.DisplayName .. " (@" .. target.Name .. ")") or target.Name
        else
            hud.portrait.Image = ""
            hud.name.Text = (not arUi and auraShown and aura.current.character.Name)
                or (not arUi and not (auraOn and not AC.busy) and AC.targetName) or "-"
        end
        local hp, maxHp = 0, 100
        if humanoid then
            hp, maxHp = math.max(humanoid.Health, 0), math.max(humanoid.MaxHealth, 1)
        end
        local hpFrac = hp / maxHp
        setBar(hud.hp, hp, maxHp, character and string.format("HP  %d / %d", math.floor(hp + 0.5), math.floor(maxHp + 0.5)) or "HP  -",
            accent, dt)
        local armor, maxArmor = 0, getGameMaxArmor()
        if character then
            armor = getArmor(character)
        end
        setBar(hud.armor, armor, maxArmor, character and string.format("Armor  %d / %d", math.floor(armor + 0.5), maxArmor) or "Armor  -",
            accent:Lerp(Library.Scheme.FontColor, 0.25), dt)
        local taskText = AC.taskName or "-"
        if AC.loopLabel and active then
            taskText = taskText .. " (Loop)"
        end
        local statusText = AC.status.text
        if auraOn and not AC.busy then
            taskText = "Kill Aura"
            statusText = aura.statusText or "On"
        end
        if arUi then
            taskText = "Anti Rage: " .. arUi.title
            statusText = arUi.detail or ""
        end
        hud.task.Text = taskText
        hud.status.Text = statusText
        local wantProgress = arUi and arUi.progress or nil
        hud.progressShown += ((wantProgress or 0) - hud.progressShown) * math.clamp(dt * 10, 0, 1)
        hud.progress.Visible = wantProgress ~= nil
        hud.progress.BackgroundColor3 = accent
        hud.progress.Size = UDim2.new(math.clamp(hud.progressShown, 0, 1), 0, 0, 1)
    end
    local function pickTarget(action)
        local character = LocalPlayer.Character
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")
        local camera = Workspace.CurrentCamera
        if not myRoot or not camera then
            return nil
        end
        local myPos = AC.park.active and AC.park.home.Position or myRoot.Position
        local crosshair = Options.Rage_Selection.Value == "Closest To Crosshair"
        local mouse = UserInputService:GetMouseLocation()
        local fov = Options.Rage_FOV.Value
        local maxDistance = Options.Rage_MaxDistance.Value
        local best, bestScore
        for _, p in ipairs(Players:GetPlayers()) do
            local theirChar = p ~= LocalPlayer and p.Character
            local root = theirChar and theirChar:FindFirstChild("HumanoidRootPart")
            local humanoid = theirChar and theirChar:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0 and getFlag(theirChar, "Dead") ~= true
                and not theirChar:FindFirstChildOfClass("ForceField")
                and not (action == "knock" and isKnocked(theirChar)) then
                local distance = (root.Position - myPos).Magnitude
                if distance <= maxDistance and AC.inBounds(p) then
                    local score
                    if crosshair then
                        local view = camera:WorldToViewportPoint(root.Position)
                        if view.Z > 0 then
                            local offset = (Vector2.new(view.X, view.Y) - mouse).Magnitude
                            if offset <= fov then
                                score = offset
                            end
                        end
                    else
                        score = distance
                    end
                    if score and (not bestScore or score < bestScore) then
                        best, bestScore = p, score
                    end
                end
            end
        end
        return best
    end
    local function onPress()
        if not Toggles.Rage_Enabled.Value then
            return
        end
        if RG.loopRunning then
            RG.loopToken += 1
            RG.loopRunning = false
            AC.stop()
            AC.unpark()
            Library:Notify("Rage loop stopped", 2)
            return
        end
        if AC.busy and AC.isActive("Rage") then
            RG.loopToken += 1
            RG.loopRunning = false
            AC.stop()
            AC.unpark()
            Library:Notify("Rage target stopped", 2)
            return
        end
        if AC.busy then
            Library:Notify("Another action is running, press Stop first", 3)
            return
        end
        local action = Options.Rage_Action.Value == "Kill" and "kill" or "knock"
        local p = pickTarget(action)
        if not p then
            if AC.park.active then
                AC.unpark()
                Library:Notify("Rage: returned from the void", 2)
            else
                Library:Notify("Rage: no target found", 2)
            end
            return
        end
        RG.target = p
        local cfg = AC.cfgFor("Rage", "Rage")
        if Options.Rage_Mode.Value == "Loop" then
            RG.loopToken += 1
            local mine = RG.loopToken
            RG.loopRunning = true
            AC.runLoop(action, p, cfg, function()
                return RG.loopToken == mine and Toggles.Rage_Enabled.Value
            end, function()
                if RG.loopToken == mine then
                    RG.loopRunning = false
                end
                AC.unpark()
            end)
        else
            AC.runOn(action, p, cfg)
        end
    end
    RG.connections[#RG.connections + 1] = RunService.Heartbeat:Connect(function()
        local pressed = Toggles.Rage_Enabled.Value and Library.DHKeyHeld(Options.Rage_Key) == true
        if pressed and not RG.wasPressed then
            local ok, err = pcall(onPress)
            if not ok then
                warn("[rage] " .. tostring(err))
            end
        end
        RG.wasPressed = pressed
        local p = RG.target
        local text = "Idle"
        if AC.isActive("Rage") and p and p.Parent == Players then
            text = string.format("%s: %s (%s)", Options.Rage_Action.Value, p.DisplayName, RG.loopRunning and "loop" or "running")
        end
        if text ~= RG.statusText then
            RG.statusText = text
            RG.status:SetText(text)
        end
        local okInfo, errInfo = pcall(updateInfo)
        if not okInfo and not RG.infoWarned then
            RG.infoWarned = true
            warn("[rage] info label: " .. tostring(errInfo))
        end
    end)
    function RG.destroy()
        RG.loopToken += 1
        RG.loopRunning = false
        pcall(AC.unpark)
        if infoGui then
            pcall(function()
                infoGui:Destroy()
            end)
            infoGui, infoLabel = nil, nil
        end
        for _, connection in ipairs(RG.connections) do
            connection:Disconnect()
        end
        RG.connections = {}
    end
end)()
;(function()
    local MD = { connections = {}, cooldowns = {}, buying = false, lastReload = 0 }
    Spin.mods = MD
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    local Group = Tabs.Mods:AddLeftGroupbox("Gun Mods", "crosshair")
    local InfoGroup = Tabs.Mods:AddRightGroupbox("Gun Info", "info")
    Group:AddToggle("Mods_AutoReload", {
        Text = "Auto Reload",
        Default = false,
    })
    Group:AddSlider("Mods_ReloadAt", {
        Compact = true,
        Text = "Reload At",
        Default = 0,
        Min = 0,
        Max = 30,
        Rounding = 0,
        Suffix = " rounds left",
    })
    Group:AddToggle("Mods_FastShoot", {
        Text = "Fast Shoot",
        Default = false,
    })
    Group:AddToggle("Mods_FullAuto", {
        Text = "Full Auto",
        Default = false,
    })
    Group:AddToggle("Mods_NoRecoil", {
        Text = "No Recoil",
        Default = false,
    })
    Group:AddToggle("Mods_NoSpread", {
        Text = "No Shotgun Spread",
        Default = false,
    })
    Group:AddToggle("Mods_AutoBuy", {
        Text = "Auto Buy Ammo",
        Default = false,
    })
    Group:AddSlider("Mods_BuyAt", {
        Compact = true,
        Text = "Buy When Reserve Is",
        Default = 0,
        Min = 0,
        Max = 500,
        Rounding = 0,
        Suffix = " or less",
    })
    local lines = {}
    for _, key in ipairs({ "Gun", "Clip", "Reserve", "Type", "State" }) do
        lines[key] = InfoGroup:AddLabel({ Text = key .. ": -", DoesWrap = false })
    end
    local lastText = {}
    local function setLine(key, text)
        if lastText[key] ~= text then
            lastText[key] = text
            lines[key]:SetText(text)
        end
    end
    local GH
    local function gunHandler()
        if not GH then
            local ok, module = pcall(function()
                return require(ReplicatedStorage_.Modules.GunHandler)
            end)
            GH = ok and module or nil
        end
        return GH
    end
    local function heldGun()
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")
        if tool and tool:FindFirstChild("Ammo") and tool:FindFirstChild("MaxAmmo") and tool:FindFirstChild("Handle")
            and tool:FindFirstChild("ShootingCooldown") then
            return tool, character
        end
        return nil
    end
    local function kindOf(tool)
        if tool:FindFirstChild("GunClientShotgun") then
            return "shotgun"
        elseif tool:FindFirstChild("GunClientBurst") then
            return "burst"
        elseif tool:FindFirstChild("GunClientAutomatic") then
            return "auto"
        elseif tool:FindFirstChild("GunClient") then
            return "semi"
        end
        return nil
    end
    local function reserveOf(tool)
        local data = LocalPlayer:FindFirstChild("DataFolder")
        local inventory = data and data:FindFirstChild("Inventory")
        local value = inventory and inventory:FindFirstChild(tool.Name)
        return value and tonumber(value.Value) or nil
    end
    local function cash()
        local ok, value = pcall(function()
            return LocalPlayer.DataFolder.Currency.Value
        end)
        return ok and tonumber(value) or 0
    end
    local function reloading(character)
        local effects = character:FindFirstChild("BodyEffects")
        local flag = effects and effects:FindFirstChild("Reload")
        return flag ~= nil and flag.Value == true
    end
    local function busyElsewhere()
        return (Spin.combat ~= nil and (Spin.combat.busy or (Spin.combat.park and Spin.combat.park.active)))
            or Spin.voidActive == true
    end
    local function menuBlocksClick()
        if not Library.Toggled then
            return false
        end
        local main = Library.Window and Library.Window.MainFrame
        if not main then
            return true
        end
        local ok, over = pcall(function()
            local location = UserInputService:GetMouseLocation()
            local inset = game:GetService("GuiService"):GetGuiInset()
            local x, y = location.X - inset.X, location.Y - inset.Y
            local position, size = main.AbsolutePosition, main.AbsoluteSize
            return main.Visible and x >= position.X and x <= position.X + size.X and y >= position.Y and y <= position.Y + size.Y
        end)
        if ok then
            return over == true
        end
        return true
    end
    local function ownCooldown(tool)
        local entry = MD.cooldowns[tool]
        if entry then
            return entry.original
        end
        return tool.ShootingCooldown.Value
    end
    MD.ownCooldown = ownCooldown
    local function lowerCooldown(tool)
        if not MD.cooldowns[tool] then
            local base = tool:GetAttribute("DHOrigCooldown")
            if not base or base <= 0 then
                base = tool.ShootingCooldown.Value
                if base > 0 then
                    tool:SetAttribute("DHOrigCooldown", base)
                end
            end
            MD.cooldowns[tool] = { original = base }
        end
        tool.ShootingCooldown.Value = 0
    end
    local function restoreCooldowns()
        for tool, entry in pairs(MD.cooldowns) do
            pcall(function()
                if tool.Parent then
                    tool.ShootingCooldown.Value = entry.original
                end
            end)
            MD.cooldowns[tool] = nil
        end
    end
    local function ownShot(tool, character, kind)
        local handler = gunHandler()
        local handle = tool:FindFirstChild("Handle")
        if not handler or not handle then
            return false
        end
        local mesh = tool:FindFirstChild("Default") and tool.Default:FindFirstChild("Mesh")
        local muzzle = mesh and mesh:FindFirstChild("Muzzle")
        local origin = muzzle and muzzle.WorldPosition or handle.Position
        local aim = origin + handler.getAim(origin) * 200
        local shared = genv.DHSilentAimShared
        local silent = shared and shared.silentState
        if silent and silent.enabled and silent.currentTarget and silent.rollOk ~= false and silent.currentTarget.Parent then
            local to = silent.currentTarget.Position - origin
            if to.Magnitude > 1e-3 then
                aim = origin + to.Unit * 200
            end
        end
        local remote = tool:FindFirstChild("RemoteEvent")
        if kind ~= "auto" and remote then
            remote:FireServer("Shoot")
        end
        local a, b, c = handler.shoot({
            Shooter = character,
            Handle = handle,
            ForcedOrigin = origin,
            AimPosition = aim,
            Range = tool.Range.Value,
        })
        ReplicatedStorage_.MainEvent:FireServer("ShootGun", handle, origin, a, b, c)
        if kind ~= "auto" and remote then
            remote:FireServer()
        end
        return true
    end
    MD.ownShot = ownShot
    local AMMO_ALIAS = { ["Drum-Shotgun"] = "DrumGun" }
    local function nearestSeller(itemName, rootPos)
        local ignored = Workspace:FindFirstChild("Ignored")
        local shop = ignored and ignored:FindFirstChild("Shop")
        local best
        for _, entry in ipairs(shop and shop:GetChildren() or {}) do
            if entry.Name:match("^%d* ?%[(.-)%] %- %$%d+$") == itemName then
                local detector = entry:FindFirstChildWhichIsA("ClickDetector", true)
                if detector then
                    local pos = entry:GetPivot().Position
                    local dist = (pos - rootPos).Magnitude
                    if not best or dist < best.dist then
                        best = { detector = detector, pos = pos, dist = dist, price = tonumber(entry.Name:match("%$(%d+)$")) or 0 }
                    end
                end
            end
        end
        return best
    end
    local function buyAmmo(tool)
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then
            return
        end
        local name = tool.Name:gsub("[%[%]]", "")
        local seller = nearestSeller(name .. " Ammo", root.Position)
            or (AMMO_ALIAS[name] and nearestSeller(AMMO_ALIAS[name] .. " Ammo", root.Position))
        if not seller then
            if not MD.warnedNoSeller then
                MD.warnedNoSeller = true
                Library:Notify("Auto Buy Ammo: no ammo seller found for " .. tool.Name, 4)
            end
            return
        end
        if cash() < seller.price then
            if not MD.warnedCash then
                MD.warnedCash = true
                Library:Notify("Auto Buy Ammo: not enough cash", 4)
            end
            return
        end
        MD.warnedCash = false
        local home = root.CFrame
        local before = reserveOf(tool) or 0
        local money = cash()
        root.CFrame = CFrame.new(seller.pos + Vector3.new(0, 3, 5))
        root.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.25)
        local bought = false
        for _ = 1, 3 do
            fireclickdetector(seller.detector)
            local began = os.clock()
            while os.clock() - began < 0.8 do
                if (reserveOf(tool) or 0) > before or cash() < money then
                    bought = true
                    break
                end
                task.wait(0.03)
            end
            if bought then
                break
            end
        end
        if root.Parent then
            root.CFrame = home
            root.AssemblyLinearVelocity = Vector3.zero
        end
        if bought and tool.Parent == LocalPlayer.Character and (tonumber(tool.Ammo.Value) or 0) <= 0 then
            ReplicatedStorage_.MainEvent:FireServer("Reload", tool)
            MD.lastReload = os.clock()
        end
    end
    local shared = genv.DHModsShared
    if not shared then
        shared = { hooked = setmetatable({}, { __mode = "k" }), noRecoil = false, noSpread = false, blocked = 0 }
        genv.DHModsShared = shared
    end
    shared.noRecoil = false
    shared.noSpread = false
    shared.forcePressed = false
    shared.debug = false
    MD.shared = shared
    local function hookRecoil()
        local mainEvent = ReplicatedStorage_:FindFirstChild("MainEvent")
        if not mainEvent then
            return
        end
        local ok, connections = pcall(getconnections, mainEvent.OnClientEvent)
        if not ok then
            return
        end
        for _, connection in ipairs(connections) do
            local fn = connection.Function
            if type(fn) == "function" and not shared.hooked[fn] then
                local okInfo, info = pcall(debug.getinfo, fn, "s")
                if okInfo and info and tostring(info.source):find("Framework", 1, true) then
                    shared.hooked[fn] = true
                    local original
                    original = hookfunction(fn, function(a1, ...)
                        if shared.noRecoil and a1 == "ShootingRecoil" then
                            shared.blocked += 1
                            return
                        end
                        return original(a1, ...)
                    end)
                end
            end
        end
    end
    local function patchSpread()
        local handler = gunHandler()
        if not handler or shared.origSpread then
            return
        end
        local original = handler.shotgunSpread
        if type(original) ~= "function" then
            return
        end
        shared.origSpread = original
        handler.shotgunSpread = function(...)
            local spreads, counter = original(...)
            if shared.noSpread and type(spreads) == "table" then
                local flat = {}
                for index in pairs(spreads) do
                    flat[index] = Vector3.zero
                end
                return flat, counter
            end
            return spreads, counter
        end
    end
    local nextInfo = 0
    local function reloadNow(tool)
        local now = os.clock()
        if now - MD.lastReload < 0.35 then
            return
        end
        MD.lastReload = now
        ReplicatedStorage_.MainEvent:FireServer("Reload", tool)
    end
    local nextHook = 0
    local function step()
        local tool, character = heldGun()
        local now = os.clock()
        local aura = Spin.killaura
        local forced = aura ~= nil and aura.isOn ~= nil and aura.isOn() == true
        MD.forced = forced
        local wantRecoil = Toggles.Mods_NoRecoil.Value or forced
        if wantRecoil ~= shared.noRecoil then
            shared.noRecoil = wantRecoil
        end
        local wantSpread = Toggles.Mods_NoSpread.Value or forced
        if wantSpread ~= shared.noSpread then
            shared.noSpread = wantSpread
            if wantSpread then
                pcall(patchSpread)
            end
        end
        if wantRecoil and now >= nextHook then
            nextHook = now + 2
            local okHook, errHook = pcall(hookRecoil)
            if not okHook and not MD.warnedHook then
                MD.warnedHook = true
                warn("[mods] no recoil: " .. tostring(errHook))
            end
        end
        if not tool then
            restoreCooldowns()
            if now >= nextInfo then
                nextInfo = now + 0.25
                setLine("Gun", "Gun: none held")
                setLine("Clip", "Clip: -")
                setLine("Reserve", "Reserve: -")
                setLine("Type", "Type: -")
                setLine("State", "State: -")
            end
            return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 or isDead(character) then
            return
        end
        local ammo = tonumber(tool.Ammo.Value) or 0
        local maxAmmo = tonumber(tool.MaxAmmo.Value) or 0
        local reserve = reserveOf(tool)
        local kind = kindOf(tool)
        local isReloading = reloading(character)
        local down = isKnocked(character)
        local pressed = shared.forcePressed == true
            or (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                and not UserInputService:GetFocusedTextBox()
                and not menuBlocksClick())
        if shared.debug then
            shared.gate = string.format("pressed=%s raw=%s textbox=%s menuOpen=%s menuBlocks=%s kind=%s busy=%s down=%s reloading=%s ammo=%d", tostring(pressed),
                tostring(UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)), tostring(UserInputService:GetFocusedTextBox() ~= nil),
                tostring(Library.Toggled), tostring(menuBlocksClick()), tostring(kind), tostring(busyElsewhere() == true), tostring(down), tostring(isReloading), ammo)
        end
        if not isReloading and not down and not busyElsewhere() and (reserve == nil or reserve > 0) then
            if (Toggles.Mods_AutoReload.Value or forced) and ammo <= Options.Mods_ReloadAt.Value
                and not (MD.multiReload and MD.multiReload()) then
                reloadNow(tool)
            end
        end
        local fast = Toggles.Mods_FastShoot.Value or forced
        local full = Toggles.Mods_FullAuto.Value
        if fast and kind and kind ~= "shotgun" then
            lowerCooldown(tool)
        else
            restoreCooldowns()
        end
        local multiFiring = MD.multiFire ~= nil and MD.multiFire() == true
        if pressed and kind and (fast or full) and not multiFiring and not busyElsewhere() and not down and not isReloading and ammo > 0 then
            local handler = gunHandler()
            if handler and handler.getCanShoot(character) then
                local cooldown = ownCooldown(tool)
                local last = tool:GetAttribute("LocalLastShotAt") or 0
                if fast and kind ~= "shotgun" then
                    if now - last >= cooldown * 0.99 then
                        if kind == "auto" and not MD.autoStarted then
                            MD.autoStarted = true
                            pcall(function()
                                tool:Deactivate()
                            end)
                            local remote = tool:FindFirstChild("RemoteEvent")
                            if remote then
                                remote:FireServer("Shoot")
                            end
                        end
                        pcall(ownShot, tool, character, kind)
                    end
                elseif kind ~= "auto" then
                    if now - last >= cooldown + (kind == "shotgun" and 0.07 or 0.012) then
                        tool:Activate()
                    end
                end
            end
        elseif not pressed and MD.autoStarted then
            MD.autoStarted = false
            local remote = tool:FindFirstChild("RemoteEvent")
            if remote then
                remote:FireServer()
            end
        end
        if Toggles.Mods_AutoBuy.Value and not MD.buying and not down and not busyElsewhere()
            and reserve ~= nil and reserve <= Options.Mods_BuyAt.Value
            and now - (MD.lastBuy or 0) > 2.5 then
            MD.buying = true
            MD.lastBuy = now
            task.spawn(function()
                local ok, err = pcall(buyAmmo, tool)
                MD.buying = false
                MD.lastBuy = os.clock()
                if not ok then
                    warn("[mods] auto buy: " .. tostring(err))
                end
            end)
        end
        if now >= nextInfo then
            nextInfo = now + 0.25
            setLine("Gun", "Gun: " .. tool.Name)
            setLine("Clip", string.format("Clip: %d / %d", ammo, maxAmmo))
            setLine("Reserve", "Reserve: " .. (reserve ~= nil and tostring(reserve) or "?"))
            setLine("Type", "Type: " .. (kind or "unsupported") .. string.format(" (%.2fs cooldown)", ownCooldown(tool)))
            setLine("State", "State: " .. (isReloading and "reloading" or (MD.buying and "buying ammo" or (down and "knocked" or "ready"))))
        end
    end
    local function guarded()
        local ok, err = pcall(step)
        if not ok and not MD.warned then
            MD.warned = true
            warn("[mods] " .. tostring(err))
        end
    end
    MD.connections[#MD.connections + 1] = RunService.Heartbeat:Connect(guarded)
    MD.connections[#MD.connections + 1] = RunService.Stepped:Connect(guarded)
    MD.connections[#MD.connections + 1] = RunService.RenderStepped:Connect(guarded)
    function MD.destroy()
        for _, connection in ipairs(MD.connections) do
            connection:Disconnect()
        end
        MD.connections = {}
        shared.noRecoil = false
        shared.noSpread = false
        restoreCooldowns()
    end
end)()
;(function()
    local ME = {
        connections = {},
        engaged = false,
        trigger = nil,
        extras = {},
        pauseUntil = 0,
        guns = 0,
        nextStatus = 0,
        reload = { current = nil, firedAt = 0, sawTrue = false, chain = false, pressAt = 0, cool = {} },
        fire = {
            down = false, ok = false, session = false, pressAt = 0, releasedAt = 0, seen = false, engineOnly = false,
            lastPick = nil, turn = nil, tryAt = {}, skip = {}, nextBump = 0, shots = 0,
        },
        disabled = setmetatable({}, { __mode = "k" }),
    }
    Spin.multiequip = ME
    genv.DHMultiEquip = ME
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    local UserInputService_ = game:GetService("UserInputService")
    local CFG = {
        switchMargin = 0.03,
        clickMargin = 0.06,
        settle = 0.025,
        finishWait = 2.5,
        burstShots = 3,
        activateWait = 0.5,
        bumpGap = 0.15,
        reloadHold = 0.12,
        reloadGap = 0.05,
    }
    ME.cfg = CFG
    local WEAPONS = {
        "AK47", "AR", "AUG", "Deagle", "Double-Barrel SG", "Drum-Shotgun", "DrumGun", "Flamethrower", "Flintlock",
        "Glock", "GrenadeLauncher", "LMG", "P90", "Revolver", "Rifle", "RPG", "Shotgun", "Silencer", "SilencerAR",
        "SMG", "TacticalShotgun", "Taser", "Bat", "Knife", "Pitchfork", "Shovel", "SledgeHammer", "StopSign", "Whip",
        "PepperSpray", "Grenade", "Molotov", "Flashbang", "TearGas",
    }
    local KNOWN = {}
    for _, name in ipairs(WEAPONS) do
        KNOWN[name] = true
    end
    local Group = Tabs.Mods:AddLeftGroupbox("Multi Equip", "layers")
    Group:AddToggle("MultiEquip_Enabled", {
        Text = "Multi Equip",
        Default = false,
    })
    do
        local Dep = Group:AddDependencyBox()
        Dep:AddDropdown("MultiEquip_Weapons", {
            Text = "Weapons",
            Values = WEAPONS,
            Default = {},
            Multi = true,
        })
        Dep:AddToggle("MultiEquip_MultiFire", {
            Text = "Multi Fire",
            Default = true,
        })
        Dep:AddSlider("MultiEquip_ShotsPerTurn", {
            Compact = true,
            Text = "Shots Per Turn",
            Default = 1,
            Min = 1,
            Max = 5,
            Rounding = 0,
            Suffix = " shots",
        })
        Dep:AddToggle("MultiEquip_ReloadAll", {
            Text = "Reload All Together",
            Default = true,
        })
        Dep:AddToggle("MultiEquip_AutoReload", {
            Text = "Reload When All Empty",
            Default = true,
        })
        Dep:SetupDependencies({ { Toggles.MultiEquip_Enabled, true } })
    end
    ME.status = Group:AddLabel({ Text = "Off", DoesWrap = true })
    local lastStatus = ""
    local function setStatus(text)
        if text ~= lastStatus then
            lastStatus = text
            ME.status:SetText(text)
        end
    end
    local function shortName(tool)
        return tool.Name:match("^%[(.-)%]$") or tool.Name
    end
    local function isWeapon(tool)
        return tool:IsA("Tool") and (KNOWN[shortName(tool)] == true or tool:FindFirstChild("Ammo") ~= nil)
    end
    local function isGun(tool)
        return tool:IsA("Tool") and tool:FindFirstChild("Ammo") ~= nil and tool:FindFirstChild("MaxAmmo") ~= nil
            and tool:FindFirstChild("Handle") ~= nil and tool:FindFirstChild("ShootingCooldown") ~= nil
    end
    local function ammoOf(tool)
        local value = tool:FindFirstChild("Ammo")
        return value and tonumber(value.Value) or 0
    end
    local function loaded(tool)
        return isGun(tool) and ammoOf(tool) > 0
    end
    local function reserveOf(tool)
        local data = LocalPlayer:FindFirstChild("DataFolder")
        local inventory = data and data:FindFirstChild("Inventory")
        local value = inventory and inventory:FindFirstChild(tool.Name)
        return value and tonumber(value.Value) or nil
    end
    local function busyElsewhere()
        local combat = Spin.combat
        return (combat ~= nil and (combat.busy or (combat.park ~= nil and combat.park.active)))
            or Spin.voidActive == true
            or (Spin.antirage ~= nil and Spin.antirage.evading == true)
    end
    local function menuBlocksClick()
        if not Library.Toggled then
            return false
        end
        local main = Library.Window and Library.Window.MainFrame
        if not main then
            return true
        end
        local ok, over = pcall(function()
            local location = UserInputService_:GetMouseLocation()
            local inset = game:GetService("GuiService"):GetGuiInset()
            local x, y = location.X - inset.X, location.Y - inset.Y
            local position, size = main.AbsolutePosition, main.AbsoluteSize
            return main.Visible and x >= position.X and x <= position.X + size.X and y >= position.Y and y <= position.Y + size.Y
        end)
        return not ok or over == true
    end
    local function selected()
        local value = Options.MultiEquip_Weapons.Value
        local names = {}
        if type(value) == "table" then
            for _, name in ipairs(WEAPONS) do
                if value[name] then
                    names[#names + 1] = name
                end
            end
        end
        return names
    end
    local function toolsIn(character)
        local list = {}
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                list[#list + 1] = child
            end
        end
        return list
    end
    local function reloadFlag(character)
        local effects = character:FindFirstChild("BodyEffects")
        return effects and effects:FindFirstChild("Reload")
    end
    local function resetReload()
        local R = ME.reload
        R.current, R.sawTrue, R.chain = nil, false, false
    end
    local function restoreEnabled()
        for tool in pairs(ME.disabled) do
            ME.disabled[tool] = nil
            if tool.Parent then
                pcall(function()
                    tool.Enabled = true
                end)
            end
        end
    end
    local function syncEnabled(character)
        for _, tool in ipairs(toolsIn(character)) do
            if isGun(tool) then
                local empty = ammoOf(tool) <= 0
                if empty and not ME.disabled[tool] then
                    ME.disabled[tool] = true
                    tool.Enabled = false
                elseif not empty and ME.disabled[tool] then
                    ME.disabled[tool] = nil
                    tool.Enabled = true
                end
            end
        end
        for tool in pairs(ME.disabled) do
            if tool.Parent ~= character then
                ME.disabled[tool] = nil
                if tool.Parent then
                    pcall(function()
                        tool.Enabled = true
                    end)
                end
            end
        end
    end
    function ME.engage(trigger)
        local character = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not character or not backpack then
            return
        end
        ME.engaged, ME.trigger, ME.extras = true, trigger, {}
        for _, name in ipairs(selected()) do
            local tool = backpack:FindFirstChild("[" .. name .. "]")
            if tool and tool:IsA("Tool") and tool ~= trigger then
                tool.Parent = character
                ME.extras[tool] = true
            end
        end
    end
    function ME.releaseFire()
        local F = ME.fire
        F.session, F.turn = false, nil
    end
    function ME.release()
        local character = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        ME.releaseFire()
        restoreEnabled()
        for tool in pairs(ME.extras) do
            if backpack and character and tool.Parent == character then
                tool.Parent = backpack
            end
        end
        ME.engaged, ME.trigger, ME.extras = false, nil, {}
        ME.guns = 0
        resetReload()
    end
    local function arrange(now, character)
        local F = ME.fire
        local tools = toolsIn(character)
        local first = tools[1]
        if not first or loaded(first) or now < F.nextBump then
            return
        end
        local any = false
        for _, tool in ipairs(tools) do
            if loaded(tool) then
                any = true
                break
            end
        end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not any or not backpack then
            return
        end
        F.nextBump = now + CFG.bumpGap
        for _, tool in ipairs(tools) do
            if loaded(tool) then
                break
            end
            tool.Parent = backpack
            tool.Parent = character
        end
    end
    local SLOW = { ["[Deagle]"] = true, ["[Rifle]"] = true, ["[Glock]"] = true, ["[Silencer]"] = true }
    local function switchGap(from, to)
        if from == nil or from == to then
            return 0
        end
        return ((SLOW[from] and SLOW[to]) and 0.5 or 0.1) + CFG.switchMargin
    end
    local function sustained()
        return Toggles.Mods_FullAuto.Value == true or Toggles.Mods_FastShoot.Value == true
            or (Spin.mods ~= nil and Spin.mods.forced == true)
    end
    local function kindOf(tool)
        if tool:FindFirstChild("GunClientShotgun") then
            return "shotgun"
        elseif tool:FindFirstChild("GunClientBurst") then
            return "burst"
        elseif tool:FindFirstChild("GunClientAutomatic") then
            return "auto"
        elseif tool:FindFirstChild("GunClient") then
            return "semi"
        end
        return nil
    end
    local function realCooldown(tool)
        local mods = Spin.mods
        if mods and mods.ownCooldown then
            local ok, value = pcall(mods.ownCooldown, tool)
            if ok and tonumber(value) then
                return tonumber(value)
            end
        end
        return tonumber(tool.ShootingCooldown.Value) or 0
    end
    local function lastShot(tool)
        return tool:GetAttribute("LocalLastShotAt")
    end
    local function firedThisPress(tool)
        local last = lastShot(tool)
        return last ~= nil and last >= ME.fire.pressAt - CFG.clickMargin
    end
    local function shootDirect(tool, character)
        local mods = Spin.mods
        if not (mods and mods.ownShot) then
            return false
        end
        local ok, result = pcall(mods.ownShot, tool, character, "semi")
        return ok and result == true
    end
    local function fireStep(now, character)
        local F = ME.fire
        local flag = reloadFlag(character)
        if flag and flag.Value == true and flag:GetAttribute("ShellReload") == nil then
            return
        end
        if now - F.pressAt < CFG.settle then
            return
        end
        arrange(now, character)
        local tools = toolsIn(character)
        local loadedCount = 0
        for _, tool in ipairs(tools) do
            if loaded(tool) then
                loadedCount += 1
            end
        end
        if not F.seen then
            F.seen = true
            local clicked = {}
            for _, tool in ipairs(tools) do
                if loaded(tool) and firedThisPress(tool) then
                    clicked[#clicked + 1] = tool
                end
            end
            local newest
            for _, tool in ipairs(clicked) do
                if not newest or (lastShot(tool) or 0) > (lastShot(newest) or 0) then
                    newest = tool
                end
            end
            F.lastPick = newest or F.lastPick
            if loadedCount >= 2 then
                for _, tool in ipairs(clicked) do
                    local kind = kindOf(tool)
                    if kind == "auto" or kind == "burst" then
                        pcall(function()
                            tool:Deactivate()
                        end)
                    end
                end
            elseif #clicked == 1 then
                F.engineOnly = true
            end
        end
        if F.engineOnly then
            if not F.down then
                F.session = false
            end
            return
        end
        local turn = F.turn
        if turn then
            if turn.tool.Parent ~= character or not loaded(turn.tool) or turn.left <= 0 then
                F.turn = nil
            else
                if now >= turn.nextAt then
                    shootDirect(turn.tool, character)
                    turn.left -= 1
                    turn.nextAt = now + turn.spacing
                    if turn.left <= 0 then
                        F.turn = nil
                    end
                end
                return
            end
        end
        local lastGun, lastAt = character:GetAttribute("LocalLastFiredGun"), character:GetAttribute("LocalLastGunShotAt")
        local start = 0
        for index, tool in ipairs(tools) do
            if tool == F.lastPick then
                start = index
            end
        end
        local wanting = 0
        for _, tool in ipairs(tools) do
            if loaded(tool) and not F.skip[tool] then
                local kind = kindOf(tool)
                if not firedThisPress(tool) or (F.down and (kind == "auto" or kind == "burst" or sustained())) then
                    wanting += 1
                end
            end
        end
        local pick, pending = nil, false
        for offset = 1, #tools do
            local tool = tools[(start + offset - 1) % #tools + 1]
            if loaded(tool) and not F.skip[tool] then
                local kind = kindOf(tool)
                local fresh = not firedThisPress(tool)
                local again = F.down and (kind == "auto" or kind == "burst" or sustained())
                if fresh then
                    pending = true
                end
                if (fresh or again) and not pick and (wanting < 2 or tool ~= F.lastPick) then
                    local extra = kind == "shotgun" and 0.07 or 0.012
                    local gap = lastAt and switchGap(lastGun, tool.Name) or 0
                    if now - (lastShot(tool) or -9) >= realCooldown(tool) + extra and now - (lastAt or -9) >= gap then
                        pick = tool
                    end
                end
            end
        end
        if pick then
            local kind = kindOf(pick)
            F.lastPick = pick
            F.shots += 1
            if kind == "shotgun" or kind == nil then
                local attempt = F.tryAt[pick]
                if attempt and (lastShot(pick) or 0) > attempt.last then
                    attempt = nil
                end
                if attempt and now - attempt.at > CFG.activateWait then
                    F.skip[pick] = true
                else
                    F.tryAt[pick] = attempt or { at = now, last = lastShot(pick) or 0 }
                    pick:Activate()
                end
            else
                shootDirect(pick, character)
                local shots = 1
                if kind == "burst" then
                    shots = CFG.burstShots
                elseif F.down and (kind == "auto" or sustained()) then
                    shots = math.max(1, math.floor(tonumber(Options.MultiEquip_ShotsPerTurn.Value) or 1))
                end
                if shots > 1 then
                    local spacing = realCooldown(pick) + 0.0095
                    F.turn = { tool = pick, left = shots - 1, nextAt = now + spacing, spacing = spacing }
                end
            end
        end
        if not F.down and (not pending or now - F.releasedAt > CFG.finishWait) then
            F.session = false
        end
    end
    function ME.firing()
        return ME.engaged and ME.guns >= 2 and ME.fire.session and Toggles.MultiEquip_MultiFire.Value == true
    end
    function ME.ownsReload()
        return ME.engaged and ME.guns >= 2 and Toggles.MultiEquip_ReloadAll.Value == true
    end
    local function reloadStep(now, character)
        local R = ME.reload
        local guns = {}
        for _, child in ipairs(toolsIn(character)) do
            if child:FindFirstChild("Ammo") and child:FindFirstChild("MaxAmmo") then
                guns[#guns + 1] = child
            end
        end
        ME.guns = #guns
        if not ME.ownsReload() then
            resetReload()
            return
        end
        local flag = reloadFlag(character)
        local reloading = flag ~= nil and flag.Value == true
        if R.current then
            local tool = R.current
            if reloading then
                R.sawTrue = true
            end
            if R.sawTrue and not reloading then
                R.current = nil
                R.cool[tool] = nil
                R.doneAt = now
            elseif not R.sawTrue and now - R.firedAt > 0.7 then
                R.cool[tool] = now + 4
                R.current = nil
            elseif now - R.firedAt > 12 then
                R.current = nil
            end
            if R.current then
                return
            end
        end
        if reloading or busyElsewhere() then
            return
        end
        if R.chain and now - R.pressAt < CFG.reloadHold then
            return
        end
        if R.doneAt and now - R.doneAt < CFG.reloadGap then
            return
        end
        local function reloadable(tool)
            local ammo = tonumber(tool.Ammo.Value) or 0
            local max = tonumber(tool.MaxAmmo.Value) or 0
            local reserve = reserveOf(tool)
            return max > 0 and ammo < max and (reserve == nil or reserve > 0) and now >= (R.cool[tool] or 0), ammo, max
        end
        if not R.chain and (Toggles.MultiEquip_AutoReload.Value or (Spin.mods ~= nil and Spin.mods.forced == true)) then
            local allEmpty, canReload = #guns > 0, false
            for _, tool in ipairs(guns) do
                if (tonumber(tool.Ammo.Value) or 0) > 0 then
                    allEmpty = false
                    break
                end
                if reloadable(tool) then
                    canReload = true
                end
            end
            if allEmpty and canReload then
                R.chain, R.pressAt = true, -1e9
            end
        end
        if not R.chain then
            return
        end
        local pick, pickScore
        for _, tool in ipairs(guns) do
            local ok, ammo, max = reloadable(tool)
            if ok then
                local score = ammo / max
                if not pickScore or score < pickScore then
                    pick, pickScore = tool, score
                end
            end
        end
        if not pick then
            R.chain = false
            return
        end
        R.current, R.firedAt, R.sawTrue = pick, now, false
        ReplicatedStorage_.MainEvent:FireServer("Reload", pick)
    end
    ME.connections[#ME.connections + 1] = UserInputService_.InputBegan:Connect(function(input, processed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local F = ME.fire
            F.down = true
            F.pressAt = os.clock()
            F.ok = not processed and UserInputService_:GetFocusedTextBox() == nil and not menuBlocksClick()
            F.session, F.seen, F.engineOnly = F.ok, false, false
            F.turn, F.lastPick, F.tryAt, F.skip = nil, nil, {}, {}
        elseif input.KeyCode == Enum.KeyCode.R and UserInputService_:GetFocusedTextBox() == nil then
            if ME.ownsReload() then
                local R = ME.reload
                R.chain = true
                R.pressAt = os.clock()
            end
        end
    end)
    ME.connections[#ME.connections + 1] = UserInputService_.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            ME.fire.down = false
            ME.fire.releasedAt = os.clock()
        end
    end)
    local function step()
        local now = os.clock()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local on = Toggles.MultiEquip_Enabled.Value == true
        local usable = on and humanoid ~= nil and humanoid.Health > 0 and not isKnocked(character) and not isDead(character)
            and not busyElsewhere()
        if not usable then
            if ME.engaged then
                ME.release()
            end
            if now >= ME.nextStatus then
                ME.nextStatus = now + 0.25
                setStatus(on and "Waiting: busy, knocked or dead" or "Off")
            end
            return
        end
        if ME.engaged then
            if not ME.trigger or ME.trigger.Parent ~= character then
                ME.release()
                ME.pauseUntil = now + 0.15
            end
        elseif now >= ME.pauseUntil then
            for _, child in ipairs(character:GetChildren()) do
                if isWeapon(child) then
                    ME.engage(child)
                    break
                end
            end
        end
        if ME.engaged then
            reloadStep(now, character)
            syncEnabled(character)
            local F = ME.fire
            if F.session then
                if ME.guns >= 2 and Toggles.MultiEquip_MultiFire.Value then
                    fireStep(now, character)
                else
                    ME.releaseFire()
                end
            end
        end
        if now >= ME.nextStatus then
            ME.nextStatus = now + 0.25
            if not ME.engaged then
                setStatus("Equip a weapon")
            else
                local names = { ME.trigger.Name }
                for tool in pairs(ME.extras) do
                    if tool.Parent == character then
                        names[#names + 1] = tool.Name
                    end
                end
                local text = string.format("Holding %d: %s", #names, table.concat(names, ", "))
                if ME.reload.current then
                    text ..= "\nReloading " .. ME.reload.current.Name
                elseif ME.reload.chain then
                    text ..= "\nReload: next gun"
                end
                setStatus(text)
            end
        end
    end
    ME.connections[#ME.connections + 1] = RunService.Heartbeat:Connect(function()
        local ok, err = pcall(step)
        if not ok and not ME.warned then
            ME.warned = true
            warn("[multiequip] " .. tostring(err))
        end
    end)
    if Spin.mods then
        Spin.mods.multiReload = ME.ownsReload
        Spin.mods.multiFire = ME.firing
    end
    function ME.destroy()
        for _, connection in ipairs(ME.connections) do
            connection:Disconnect()
        end
        ME.connections = {}
        if Spin.mods then
            Spin.mods.multiReload = nil
            Spin.mods.multiFire = nil
        end
        if ME.engaged then
            ME.release()
        end
        restoreEnabled()
    end
end)()
;(function()
    local MS = { connections = {}, last = 0, status = "Idle", nextTry = {} }
    Spin.misc = MS
    local Misc = Tabs.Mods:AddLeftGroupbox("Combat", "swords")
    local Protect = Tabs.Mods:AddRightGroupbox("Protection", "shield")
    Misc:AddToggle("Misc_AutoStomp", {
        Text = "Auto Stomp",
        Default = false,
    })
    Misc:AddSlider("Misc_StompRate", {
        Compact = true,
        Text = "Stomp Delay",
        Default = 0.05,
        Min = 0,
        Max = 1,
        Rounding = 2,
        Suffix = " s",
    })
    Protect:AddToggle("Misc_AntiStomp", {
        Text = "Anti Stomp",
        Default = false,
    })
    Protect:AddDropdown("Misc_AfterRespawn", {
        Text = "After Respawn do",
        Values = { "Nothing", "Return to death spot" },
        Default = 1,
        Multi = false,
    })
    Protect:AddSlider("Misc_AntiStompDelay", {
        Compact = true,
        Text = "Reset Delay",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 2,
        Suffix = " s",
    })
    Protect:AddDivider()
    Protect:AddToggle("Protect_AutoHeal", {
        Text = "Auto Heal",
        Default = false,
    })
    Protect:AddSlider("Protect_MinHealth", {
        Compact = true,
        Text = "Min. Health",
        Default = 40,
        Min = 1,
        Max = 99,
        Rounding = 0,
    })
    Protect:AddToggle("Protect_AutoArmor", {
        Text = "Auto Armor",
        Default = false,
    })
    Protect:AddSlider("Protect_MinArmor", {
        Compact = true,
        Text = "Min. Armor",
        Default = 50,
        Min = 1,
        Max = 200,
        Rounding = 0,
    })
    Protect:AddToggle("Protect_AutoFireArmor", {
        Text = "Auto Fire Armor",
        Default = false,
    })
    Protect:AddSlider("Protect_MinFireArmor", {
        Compact = true,
        Text = "Min. Fire Armor",
        Default = 50,
        Min = 1,
        Max = 200,
        Rounding = 0,
    })
    local StatusLabel = Protect:AddLabel({ Text = "Protection: idle", DoesWrap = true })
    MS.lastPos = nil
    MS.connections[#MS.connections + 1] = RunService.Heartbeat:Connect(function()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and humanoid and humanoid.Health > 0 and not isDead(character) then
            MS.lastPos = root.CFrame
        end
    end)
    MS.connections[#MS.connections + 1] = LocalPlayer.CharacterAdded:Connect(function(character)
        local target = MS.lastPos
        if not target or Options.Misc_AfterRespawn.Value ~= "Return to death spot" then
            return
        end
        task.spawn(function()
            local root = character:WaitForChild("HumanoidRootPart", 10)
            if not root then
                return
            end
            task.wait(0.6)
            if character.Parent and Options.Misc_AfterRespawn.Value == "Return to death spot" then
                character:PivotTo(target + Vector3.new(0, 3, 0))
            end
        end)
    end)
    MS.koSince = nil
    MS.lastReset = 0
    MS.connections[#MS.connections + 1] = RunService.Heartbeat:Connect(function()
        if not (Toggles.Misc_AntiStomp and Toggles.Misc_AntiStomp.Value) then
            MS.koSince = nil
            return
        end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 or isDead(character) or not isKnocked(character) then
            MS.koSince = nil
            return
        end
        local now = os.clock()
        MS.koSince = MS.koSince or now
        if now - MS.koSince < (Options.Misc_AntiStompDelay and Options.Misc_AntiStompDelay.Value or 0) then
            return
        end
        if now - MS.lastReset < 1.5 then
            return
        end
        MS.lastReset = now
        pcall(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Dead)
        end)
        pcall(function()
            humanoid.Health = 0
        end)
    end)
    local STOMP_REACH = 7
    local function knockedInReach(myRoot)
        local myPos = myRoot.Position
        for _, other in ipairs(Players:GetPlayers()) do
            local c = other ~= LocalPlayer and other.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r and (r.Position - myPos).Magnitude <= STOMP_REACH and isKnocked(c) and not isDead(c) then
                return true
            end
        end
        return false
    end
    MS.nearKnocked = false
    MS.connections[#MS.connections + 1] = RunService.Heartbeat:Connect(function()
        if not (Toggles.Misc_AutoStomp and Toggles.Misc_AutoStomp.Value) then
            MS.nearKnocked = false
            return
        end
        local character = LocalPlayer.Character
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not myRoot then
            return
        end
        local now = os.clock()
        local near = knockedInReach(myRoot)
        local justArrived = near and not MS.nearKnocked
        MS.nearKnocked = near
        local delay = Options.Misc_StompRate and Options.Misc_StompRate.Value or 0.05
        if not near then
            delay = math.max(delay, 0.25)
        end
        if not justArrived and now - MS.last < delay then
            return
        end
        MS.last = now
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("MainEvent")
        if remote then
            if Spin.sounds then
                Spin.sounds.markStomp()
            end
            pcall(remote.FireServer, remote, "Stomp")
        end
    end)
    local MiscBox = Tabs.Mods:AddLeftGroupbox("Misc", "settings")
    MiscBox:AddToggle("Misc_DisableSeats", {
        Text = "Disable Seats",
        Default = false,
    })
    local seats = { blocked = setmetatable({}, { __mode = "k" }), added = nil, applied = false, nextOwnCheck = 0 }
    MS.seats = seats
    local function isSeat(instance)
        return instance:IsA("Seat") or instance:IsA("VehicleSeat")
    end
    local function myCart()
        local vehicles = Workspace:FindFirstChild("OldVehicles")
        return vehicles and vehicles:FindFirstChild(LocalPlayer.Name .. "BIKE")
    end
    local function combatBusy()
        return Spin.combat ~= nil and Spin.combat.busy == true
    end
    local function blockSeat(seat)
        if not seats.applied or seats.blocked[seat] ~= nil or not seat.Parent then
            return
        end
        local cart = myCart()
        if cart and seat:IsDescendantOf(cart) then
            return
        end
        seats.blocked[seat] = seat.CanTouch
        seat.CanTouch = false
    end
    local function unblockSeat(seat)
        local was = seats.blocked[seat]
        if was ~= nil then
            seats.blocked[seat] = nil
            pcall(function()
                seat.CanTouch = was
            end)
        end
    end
    local function setSeatedAllowed(humanoid, allowed)
        if seats.stateHumanoid ~= humanoid or seats.stateAllowed ~= allowed then
            pcall(humanoid.SetStateEnabled, humanoid, Enum.HumanoidStateType.Seated, allowed)
            seats.stateHumanoid, seats.stateAllowed = humanoid, allowed
        end
    end
    function seats.release()
        seats.applied = false
        if seats.added then
            seats.added:Disconnect()
            seats.added = nil
        end
        for seat in pairs(seats.blocked) do
            unblockSeat(seat)
        end
        local humanoid = seats.stateHumanoid
        if humanoid and humanoid.Parent then
            pcall(humanoid.SetStateEnabled, humanoid, Enum.HumanoidStateType.Seated, true)
        end
        seats.stateHumanoid, seats.stateAllowed = nil, nil
    end
    MS.connections[#MS.connections + 1] = RunService.Heartbeat:Connect(function()
        local on = Toggles.Misc_DisableSeats and Toggles.Misc_DisableSeats.Value
        if not on then
            if seats.applied then
                seats.release()
            end
            return
        end
        if not seats.applied then
            seats.applied = true
            for _, d in ipairs(Workspace:GetDescendants()) do
                if isSeat(d) then
                    blockSeat(d)
                end
            end
            seats.added = Workspace.DescendantAdded:Connect(function(d)
                if isSeat(d) then
                    task.defer(blockSeat, d)
                end
            end)
        end
        local now = os.clock()
        if now >= seats.nextOwnCheck then
            seats.nextOwnCheck = now + 0.5
            local cart = myCart()
            if cart then
                for _, d in ipairs(cart:GetDescendants()) do
                    if isSeat(d) then
                        unblockSeat(d)
                    end
                end
            end
        end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return
        end
        local root = character:FindFirstChild("HumanoidRootPart")
        local seatPart = humanoid.SeatPart
        local joints = {}
        if seatPart and root then
            for _, j in ipairs(seatPart:GetChildren()) do
                if j:IsA("JointInstance") and (j.Part1 == root or j.Part0 == root) then
                    table.insert(joints, j)
                end
            end
        end
        local seated = seatPart ~= nil and (seatPart.Occupant == humanoid or #joints > 0)
        local cart = myCart()
        local inOwnCart = seated and cart ~= nil and seatPart:IsDescendantOf(cart)
        local allowed = combatBusy() or inOwnCart
        setSeatedAllowed(humanoid, allowed)
        if seated and not allowed and now >= (seats.nextKick or 0) then
            seats.nextKick = now + 0.3
            for _, j in ipairs(joints) do
                pcall(j.Destroy, j)
            end
            humanoid.Sit = false
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
    local SAFE_SPOT = Vector3.new(286.76, 194, 574.59)
    local FOODS = { "Chicken", "Hamburger", "Pizza", "Taco", "Donut", "Popcorn" }
    local ARMORS = { "High-Medium Armor", "Medium Armor" }
    local function me()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        return character, humanoid, root
    end
    local function money()
        local ok, value = pcall(function()
            return LocalPlayer.DataFolder.Currency.Value
        end)
        return ok and value or 0
    end
    local function usable()
        local character, humanoid, root = me()
        return character ~= nil
            and humanoid ~= nil
            and root ~= nil
            and humanoid.Health > 0
            and not isDead(character)
            and not isKnocked(character)
    end
    local function setStatus(text)
        MS.status = text
        pcall(function()
            StatusLabel:SetText("Protection: " .. text)
        end)
    end
    MS.holdCF = nil
    MS.connections[#MS.connections + 1] = RunService.Heartbeat:Connect(function()
        local cf = MS.holdCF
        if not cf then
            return
        end
        local _, _, root = me()
        if root then
            root.CFrame = cf
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end)
    local function offersFor(itemName)
        local list = {}
        local ignored = Workspace:FindFirstChild("Ignored")
        local shop = ignored and ignored:FindFirstChild("Shop")
        if not shop then
            return list
        end
        for _, entry in ipairs(shop:GetChildren()) do
            local name, price = entry.Name:match("^%d* ?%[(.-)%] %- %$(%d+)$")
            if name == itemName then
                local detector = entry:FindFirstChildWhichIsA("ClickDetector", true)
                if detector then
                    local head = entry:FindFirstChild("Head")
                    local pos = head and head:IsA("BasePart") and head.Position or entry:GetPivot().Position
                    list[#list + 1] = { detector = detector, pos = pos, price = tonumber(price) or 0 }
                end
            end
        end
        return list
    end
    local function nearestOffer(itemName, from)
        local best, bestDist
        for _, offer in ipairs(offersFor(itemName)) do
            local dist = (offer.pos - from).Magnitude
            if not bestDist or dist < bestDist then
                best, bestDist = offer, dist
            end
        end
        return best
    end
    local function buyAt(offer, check, back)
        local _, _, root = me()
        if not root then
            return false
        end
        MS.holdCF = CFrame.new(offer.pos + Vector3.new(0, 3, 5))
        task.wait(0.35)
        local bought = false
        for _ = 1, 2 do
            if MS.dead then
                break
            end
            fireclickdetector(offer.detector)
            local began = os.clock()
            while os.clock() - began < 1.0 and not check() do
                task.wait(0.05)
            end
            bought = check()
            if bought then
                break
            end
        end
        MS.holdCF = back
        task.wait(0.15)
        return bought
    end
    local function foodTool()
        local character = LocalPlayer.Character
        for _, container in ipairs({ character, LocalPlayer.Backpack }) do
            if container then
                for _, tool in ipairs(container:GetChildren()) do
                    if tool:IsA("Tool") and tool:FindFirstChild("Eat") then
                        return tool
                    end
                end
            end
        end
        return nil
    end
    local function buyFood(safeCF)
        local cash = money()
        local best, bestName, bestDist
        for _, name in ipairs(FOODS) do
            local offer = nearestOffer(name, SAFE_SPOT)
            if offer and offer.price <= cash then
                local dist = (offer.pos - SAFE_SPOT).Magnitude
                if not bestDist or dist < bestDist then
                    best, bestName, bestDist = offer, name, dist
                end
            end
        end
        if not best then
            return false
        end
        setStatus("buying " .. bestName)
        return buyAt(best, foodTool, safeCF)
    end
    local function heal()
        local character, humanoid, root = me()
        if not root then
            return
        end
        local home = root.CFrame
        local safeCF = CFrame.new(SAFE_SPOT) * home.Rotation
        setStatus("healing, idling at the safe spot")
        MS.holdCF = safeCF
        local began = os.clock()
        local ok = true
        while not MS.dead and os.clock() - began < 90 do
            if not usable() then
                ok = false
                break
            end
            if not (Toggles.Protect_AutoHeal and Toggles.Protect_AutoHeal.Value) then
                break
            end
            local _, hum = me()
            if hum.Health >= Options.Protect_MinHealth.Value then
                break
            end
            local tool = foodTool()
            if not tool then
                if not buyFood(safeCF) then
                    setStatus("healing failed: no food could be bought")
                    MS.nextTry.heal = os.clock() + 20
                    break
                end
                tool = foodTool()
            end
            if tool then
                if tool.Parent ~= LocalPlayer.Character then
                    hum:EquipTool(tool)
                    task.wait(0.3)
                end
                local ready = tool:GetAttribute("FoodReadyAt") or 0
                if Workspace:GetServerTimeNow() >= ready then
                    setStatus(string.format("eating, %d HP", math.floor(hum.Health)))
                    tool:Activate()
                end
            end
            task.wait(0.25)
        end
        local _, hum = me()
        if hum then
            pcall(function()
                hum:UnequipTools()
            end)
        end
        if ok and usable() then
            setStatus("returning")
            MS.holdCF = home
            task.wait(0.4)
        end
        MS.holdCF = nil
        if ok and (Toggles.Protect_AutoHeal and Toggles.Protect_AutoHeal.Value) then
            setStatus("idle")
        end
        MS.nextTry.heal = math.max(MS.nextTry.heal or 0, os.clock() + 1)
    end
    local function topUp(kind, candidates, read, label)
        local _, _, root = me()
        if not root then
            return
        end
        local home = root.CFrame
        local cash = money()
        local chosen
        for _, name in ipairs(candidates) do
            local offer = nearestOffer(name, home.Position)
            if offer and offer.price <= cash then
                chosen = offer
                break
            end
        end
        if not chosen then
            setStatus(label .. ": cannot afford any")
            MS.nextTry[kind] = os.clock() + 15
            return
        end
        setStatus("buying " .. label)
        local character = LocalPlayer.Character
        local before = read(character)
        local cashBefore = money()
        local bought = buyAt(chosen, function()
            return read(LocalPlayer.Character) > before + 0.5 or money() < cashBefore
        end, home)
        MS.holdCF = home
        task.wait(0.25)
        MS.holdCF = nil
        MS.nextTry[kind] = os.clock() + (bought and 2 or 15)
        setStatus(bought and (label .. " refilled") or (label .. ": buying failed"))
    end
    MS.dead = false
    task.spawn(function()
        while not MS.dead do
            task.wait(0.15)
            local ok, err = pcall(function()
                if MS.dead or MS.running or not usable() then
                    return
                end
                if not (Toggles.Protect_AutoFireArmor and Options.Protect_MinFireArmor) then
                    return
                end
                if (Spin.combat and Spin.combat.busy) or (Spin.shop and Spin.shop.busy) then
                    return
                end
                local character, humanoid = me()
                local now = os.clock()
                MS.running = true
                local wantsHeal = Toggles.Protect_AutoHeal.Value and humanoid.Health < Options.Protect_MinHealth.Value
                    and now >= (MS.nextTry.heal or 0)
                local wantsArmor = Toggles.Protect_AutoArmor.Value
                    and getArmor(character) < math.min(Options.Protect_MinArmor.Value, 130)
                    and now >= (MS.nextTry.armor or 0)
                local wantsFire = Toggles.Protect_AutoFireArmor.Value and getFireArmor(character) < Options.Protect_MinFireArmor.Value
                    and now >= (MS.nextTry.fire or 0)
                if (wantsHeal or wantsArmor or wantsFire) and Spin.desync then
                    Spin.desync.sync("protect", 12)
                end
                if Toggles.Protect_AutoHeal.Value
                    and humanoid.Health < Options.Protect_MinHealth.Value
                    and now >= (MS.nextTry.heal or 0)
                then
                    heal()
                elseif Toggles.Protect_AutoArmor.Value
                    and getArmor(character) < math.min(Options.Protect_MinArmor.Value, 130)
                    and now >= (MS.nextTry.armor or 0)
                then
                    topUp("armor", ARMORS, getArmor, "armor")
                elseif Toggles.Protect_AutoFireArmor.Value
                    and getFireArmor(character) < Options.Protect_MinFireArmor.Value
                    and now >= (MS.nextTry.fire or 0)
                then
                    topUp("fire", { "Fire Armor" }, getFireArmor, "fire armor")
                end
                MS.running = false
            end)
            if not ok then
                MS.running = false
                MS.holdCF = nil
                if not MS.warned then
                    MS.warned = true
                    warn("[protection] " .. tostring(err))
                end
            end
        end
    end)
    function MS.destroy()
        MS.dead = true
        MS.holdCF = nil
        for _, connection in ipairs(MS.connections) do
            connection:Disconnect()
        end
        MS.connections = {}
        if MS.seats then
            pcall(MS.seats.release)
        end
    end
end)()
;(function()
    local D = { suspensions = {}, engaged = false, busy = false, mode = nil, serverCF = nil, pin = nil, connections = {} }
    Spin.desync = D
    local FLAG = "PhysicsSenderMaxBandwidthBps"
    local SETTLE = 1.1
    genv.DHDesyncOrigBw = genv.DHDesyncOrigBw or tostring(pcall(getfflag, FLAG) and getfflag(FLAG) or 38760)
    if genv.DHDesyncOrigBw == "1" then
        genv.DHDesyncOrigBw = "38760"
    end
    local origBw = genv.DHDesyncOrigBw
    local function setPackets(on)
        pcall(setfflag, FLAG, on and origBw or "1")
    end
    local function me()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        return character, humanoid, root
    end
    local function usable()
        local character, humanoid, root = me()
        return character ~= nil and humanoid ~= nil and root ~= nil and humanoid.Health > 0 and not isDead(character)
    end
    local Group = Tabs.Anti:AddGroupbox({ Side = "Left", Name = "Desync", IconName = "ghost", Collapsed = true })
    Group:AddToggle("Desync_Enabled", {
        Text = "Desync",
        Default = false,
    }):AddKeyPicker("Desync_Key", {
        Default = "None",
        Mode = "Toggle",
        SyncToggleState = true,
        Text = "Desync",
        NoUI = false,
    })
    Group:AddDropdown("Desync_Mode", {
        Text = "Mode",
        Values = { "Normal (Freeze)", "Invisible (Hidden Spot)" },
        Default = 1,
        Multi = false,
    })
    Group:AddSlider("Desync_Height", {
        Compact = true,
        Text = "Hidden Spot Height",
        Default = 1000,
        Min = 200,
        Max = 3000,
        Rounding = 0,
        Suffix = " studs",
    })
    Group:AddToggle("Desync_PauseFight", {
        Text = "Pause While Fighting",
        Default = true,
    })
    Group:AddToggle("Desync_Ghost", {
        Text = "Show Server Position",
        Default = true,
    }):AddColorPicker("Desync_GhostColor", {
        Default = Color3.fromRGB(150, 110, 255),
        Title = "Ghost Color",
    })
    Group:AddButton({
        Text = "Resync Now",
        Func = function()
            D.suspend("manual", 1.5)
        end,
    })
    local StatusLabel = Group:AddLabel({ Text = "Desync: off", DoesWrap = true })
    local function status(text)
        pcall(function()
            StatusLabel:SetText("Desync: " .. text)
        end)
    end
    function D.suspend(key, seconds)
        D.suspensions[key] = os.clock() + (seconds or 1)
    end
    function D.sync(key, seconds)
        D.suspend(key, seconds or 3)
        if D.engaged or D.busy then
            local began = os.clock()
            while (D.engaged or D.busy) and os.clock() - began < 4 do
                task.wait(0.05)
            end
            task.wait(SETTLE)
        end
    end
    local function suspended()
        local now = os.clock()
        for key, untilTime in pairs(D.suspensions) do
            if untilTime > now then
                return true
            end
            D.suspensions[key] = nil
        end
        if Toggles.Desync_PauseFight.Value then
            if Spin.combat and Spin.combat.busy then
                return true
            end
            if Spin.shop and Spin.shop.busy then
                return true
            end
            if Spin.misc and Spin.misc.running then
                return true
            end
            if Toggles.Misc_AutoStomp and Toggles.Misc_AutoStomp.Value then
                return true
            end
            local aura = Spin.killaura
            if aura and aura.isOn and aura.isOn() and aura.targets and #aura.targets > 0 then
                return true
            end
        end
        return false
    end
    local ghost
    local function clearGhost()
        if ghost then
            pcall(function()
                ghost:Destroy()
            end)
            ghost = nil
        end
    end
    local function makeGhost(cf)
        clearGhost()
        local character = LocalPlayer.Character
        if not character then
            return
        end
        character.Archivable = true
        local ok, copy = pcall(function()
            return character:Clone()
        end)
        if not ok or not copy then
            return
        end
        for _, v in ipairs(copy:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Anchored = true
                v.CanCollide = false
                v.CanQuery = false
                v.CanTouch = false
                v.Material = Enum.Material.ForceField
                v.Color = Options.Desync_GhostColor.Value
            elseif v:IsA("Script") or v:IsA("LocalScript") or v:IsA("Tool") or v:IsA("Humanoid") or v:IsA("Sound") then
                pcall(function()
                    v:Destroy()
                end)
            end
        end
        copy.Name = "DHDesyncGhost"
        copy:PivotTo(cf)
        copy.Parent = Workspace.CurrentCamera
        ghost = copy
    end
    D.connections[#D.connections + 1] = RunService.Heartbeat:Connect(function()
        local cf = D.pin
        if cf then
            local _, _, root = me()
            if root then
                root.CFrame = cf
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end)
    local function engage()
        local character, humanoid, root = me()
        if not root or D.busy then
            return
        end
        D.busy = true
        local mode = Options.Desync_Mode.Value
        D.mode = mode
        if mode == "Invisible (Hidden Spot)" then
            local home = root.CFrame
            local hidden = CFrame.new(home.X, Options.Desync_Height.Value, home.Z) * home.Rotation
            status("hiding at the spot above...")
            D.pin = hidden
            task.wait(1.1)
            if usable() then
                setPackets(false)
                D.engaged = true
                D.serverCF = hidden
                task.wait(0.25)
            end
            D.pin = nil
            local _, _, r2 = me()
            if r2 then
                r2.CFrame = home
                r2.AssemblyLinearVelocity = Vector3.zero
            end
            status("invisible, the server has you in the sky")
        else
            if humanoid then
                task.wait(0.3)
            end
            if usable() then
                local _, _, r2 = me()
                D.serverCF = r2.CFrame
                setPackets(false)
                D.engaged = true
                if Toggles.Desync_Ghost.Value then
                    makeGhost(D.serverCF)
                end
                status("frozen, the server keeps your old spot")
            end
        end
        D.busy = false
    end
    local function release(reason)
        setPackets(true)
        D.engaged = false
        D.pin = nil
        clearGhost()
        status(reason or "off")
    end
    D.release = release
    task.spawn(function()
        while not D.dead do
            task.wait(0.1)
            local ok, err = pcall(function()
                if not Toggles.Desync_Enabled then
                    return
                end
                local arBusy = Spin.antirage and Spin.antirage.evading
                local want = Toggles.Desync_Enabled.Value and usable() and not suspended() and not arBusy
                if D.engaged and Options.Desync_Mode.Value ~= D.mode then
                    release("changing mode")
                elseif want and not D.engaged and not D.busy then
                    engage()
                elseif not want and D.engaged then
                    if not Toggles.Desync_Enabled.Value then
                        release("off")
                    elseif arBusy then
                        release("paused for Anti Ragebot")
                    elseif not usable() then
                        release("dead, waiting for respawn")
                    else
                        release("paused, resyncing")
                    end
                elseif not D.engaged and not D.busy and not Toggles.Desync_Enabled.Value and ghost then
                    clearGhost()
                end
                if D.engaged and ghost and not Toggles.Desync_Ghost.Value then
                    clearGhost()
                end
            end)
            if not ok and not D.warned then
                D.warned = true
                warn("[desync] " .. tostring(err))
            end
        end
    end)
    function D.destroy()
        D.dead = true
        D.pin = nil
        setPackets(true)
        D.engaged = false
        clearGhost()
        for _, connection in ipairs(D.connections) do
            connection:Disconnect()
        end
        D.connections = {}
    end
end)()
;(function()
    local AC = Spin.combat
    local KA = { connections = {}, extra = {}, targets = {}, markers = {}, index = 0, alpha = 0, mix = 0, pulses = {} }
    Spin.killaura = KA
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    function KA.isOn()
        if not Toggles.KillAura_Enabled.Value then
            return false
        end
        local key = Options.KillAura_Key
        return key.Mode == "Always" or Library.DHKeyHeld(key) == true
    end
    local Group = Tabs.Rage:AddLeftGroupbox("Kill Aura", "radar")
    local Look = Tabs.Rage:AddRightGroupbox("Kill Aura Visuals", "sparkles")
    Group:AddToggle("KillAura_Enabled", {
        Text = "Kill Aura",
        Default = false,
    }):AddKeyPicker("KillAura_Key", {
        Default = "X",
        Mode = "Toggle",
        Text = "Kill Aura",
        NoUI = false,
    })
    Group:AddSlider("KillAura_Radius", {
        Compact = true,
        Text = "Radius",
        Default = 80,
        Min = 10,
        Max = 300,
        Rounding = 0,
        Suffix = " studs",
    })
    Group:AddDropdown("KillAura_Priority", {
        Values = { "Everyone", "Closest", "Lowest HP" },
        Default = "Everyone",
        Text = "Targeting",
    })
    Group:AddToggle("KillAura_WallCheck", {
        Text = "Wall Check",
        Default = true,
    })
    Group:AddToggle("KillAura_Armed", {
        Text = "Pause While Unarmed",
        Default = true,
    })
    KA.status = Group:AddLabel({ Text = "Off", DoesWrap = true })
    local PRESETS = {
        ["Violet / Cyan"] = { Color3.fromRGB(125, 95, 255), Color3.fromRGB(70, 200, 255), Color3.fromRGB(255, 70, 115), Color3.fromRGB(255, 170, 90) },
        ["Sunset"] = { Color3.fromRGB(255, 120, 90), Color3.fromRGB(255, 205, 105), Color3.fromRGB(255, 60, 90), Color3.fromRGB(255, 120, 200) },
        ["Aqua"] = { Color3.fromRGB(60, 210, 190), Color3.fromRGB(80, 140, 255), Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 190, 110) },
        ["Rose"] = { Color3.fromRGB(255, 120, 180), Color3.fromRGB(170, 120, 255), Color3.fromRGB(255, 80, 100), Color3.fromRGB(255, 180, 120) },
        ["Mono"] = { Color3.fromRGB(235, 235, 245), Color3.fromRGB(140, 140, 165), Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 170, 170) },
    }
    local function setColor(option, color)
        if option.SetValueRGB then
            option:SetValueRGB(color)
        else
            local h, sat, v = color:ToHSV()
            option:SetValue({ h, sat, v })
        end
    end
    Look:AddToggle("KAV_Enabled", { Text = "Show Aura", Default = true })
    Look:AddDropdown("KAV_Preset", {
        Values = { "Custom", "Violet / Cyan", "Sunset", "Aqua", "Rose", "Mono" },
        Default = "Custom",
        Text = "Color Preset",
        Callback = function(name)
            local set = PRESETS[name]
            if set then
                setColor(Options.KAV_Color, set[1])
                setColor(Options.KAV_Color2, set[2])
                setColor(Options.KAV_Alert, set[3])
                setColor(Options.KAV_Alert2, set[4])
            end
        end,
    })
    Look:AddLabel("Aura color"):AddColorPicker("KAV_Color", {
        Default = Color3.fromRGB(125, 95, 255),
        Title = "Kill Aura color (rim and outer edge)",
    })
    Look:AddLabel("Aura color 2"):AddColorPicker("KAV_Color2", {
        Default = Color3.fromRGB(70, 200, 255),
        Title = "Kill Aura second color (the rim flows to it, the glow ends in it)",
    })
    Look:AddLabel("Alert color"):AddColorPicker("KAV_Alert", {
        Default = Color3.fromRGB(255, 70, 115),
        Title = "Kill Aura alert color (targets in range)",
    })
    Look:AddLabel("Alert color 2"):AddColorPicker("KAV_Alert2", {
        Default = Color3.fromRGB(255, 170, 90),
        Title = "Kill Aura second alert color",
    })
    Look:AddDropdown("KAV_Gradient", {
        Values = { "Flow", "Static" },
        Default = "Flow",
        Text = "Gradient",
    })
    Look:AddSlider("KAV_Speed", {
        Compact = true,
        Text = "Animation Speed",
        Default = 1,
        Min = 0.2,
        Max = 3,
        Rounding = 1,
        Suffix = "x",
    })
    Look:AddSlider("KAV_Rate", {
        Compact = true,
        Text = "Aura Redraw Rate",
        Default = 24,
        Min = 8,
        Max = 60,
        Rounding = 0,
        Suffix = " /s",
    })
    Look:AddSlider("KAV_Fill", {
        Compact = true,
        Text = "Fill Glow",
        Default = 45,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Look:AddSlider("KAV_Glow", {
        Compact = true,
        Text = "Outer Glow",
        Default = 40,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Look:AddSlider("KAV_Rim", {
        Compact = true,
        Text = "Ring Thickness",
        Default = 4,
        Min = 1,
        Max = 10,
        Rounding = 0,
    })
    Look:AddToggle("KAV_Pulse", { Text = "Pulse Waves", Default = true, })
    Look:AddToggle("KAV_Markers", { Text = "Lock-On Markers", Default = true })
    Look:AddToggle("KAV_Beams", { Text = "Target Beams", Default = true })
    local function candidates()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                list[#list + 1] = { key = p, character = p.Character, player = p }
            end
        end
        for _, model in ipairs(KA.extra) do
            if model.Parent then
                list[#list + 1] = { key = model, character = model }
            end
        end
        return list
    end
    local function gunFor(character)
        local best, bestScore
        local function consider(tool)
            local ammo = tool:IsA("Tool") and tool:FindFirstChild("Ammo")
            if ammo and ammo:IsA("ValueBase") and isWeaponTool(tool) then
                local damage = tool:FindFirstChild("Damage")
                local cooldown = tool:FindFirstChild("ShootingCooldown")
                local score = (damage and tonumber(damage.Value) or 10) / math.max(cooldown and tonumber(cooldown.Value) or 0.2, 0.02)
                    + ((tonumber(ammo.Value) or 0) > 0 and 1e5 or 0) + (tool.Parent == character and 1e4 or 0)
                if not bestScore or score > bestScore then
                    best, bestScore = tool, score
                end
            end
        end
        for _, tool in ipairs(character:GetChildren()) do
            consider(tool)
        end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        for _, tool in ipairs(backpack and backpack:GetChildren() or {}) do
            consider(tool)
        end
        return best
    end
    local scanAt, nextShot, lastAmmo, lastGun, nextReload, nextEquip = 0, 0, nil, nil, 0, 0
    local function release()
        local shared = genv.DHSilentAimShared
        if shared and KA.holding and shared.fightTarget == KA.holding then
            shared.fightTarget = nil
        end
        if KA.holding then
            KA.holding = nil
            pcall(function()
                local gun = getEquippedWeapon()
                if gun then
                    gun:Deactivate()
                end
            end)
        end
    end
    local function setStatus(text)
        if text ~= KA.statusText then
            KA.statusText = text
            KA.status:SetText(text)
        end
    end
    local function scan(now, myRoot, radius, gunRange)
        scanAt = now + 0.08
        local shootable = {}
        local wall = Toggles.KillAura_WallCheck.Value
        for _, entry in ipairs(candidates()) do
            local character = entry.character
            local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local head = character:FindFirstChild("Head")
            if root and humanoid and head and humanoid.Health > 0 and getFlag(character, "Dead") ~= true
                and not character:FindFirstChildOfClass("ForceField") and (not entry.player or AC.inBounds(entry.player)) then
                local distance = (root.Position - myRoot.Position).Magnitude
                if distance <= radius then
                    entry.root, entry.head, entry.distance, entry.humanoid = root, head, distance, humanoid
                    if not isKnocked(character) and distance <= gunRange then
                        local clear = true
                        if wall then
                            local sight = Library.DHSight
                            local origin = sight.shotOrigin() or (myRoot.Position + Vector3.new(0, 1.5, 0))
                            clear = sight.clear(origin, head.Position, character, "shot")
                        end
                        if clear then
                            shootable[#shootable + 1] = entry
                        end
                    end
                end
            end
        end
        local mode = Options.KillAura_Priority.Value
        if mode == "Lowest HP" then
            table.sort(shootable, function(a, b)
                return a.humanoid.Health < b.humanoid.Health
            end)
        else
            table.sort(shootable, function(a, b)
                return a.distance < b.distance
            end)
        end
        KA.targets = shootable
    end
    local function fireStep(now)
        local character = LocalPlayer.Character
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not (myRoot and humanoid and humanoid.Health > 0) or isKnocked(character) or AC.busy then
            release()
            KA.targets = {}
            setStatus(AC.busy and "Paused (another action is running)" or "Waiting")
            return
        end
        local gun = gunFor(character)
        local rangeValue = gun and gun:FindFirstChild("Range")
        local gunRange = rangeValue and rangeValue:IsA("ValueBase") and tonumber(rangeValue.Value) or 300
        local radius = Options.KillAura_Radius.Value
        if now >= scanAt then
            scan(now, myRoot, radius, gunRange)
        end
        local shootable = KA.targets
        local shared = genv.DHSilentAimShared
        if #shootable == 0 then
            release()
            setStatus("Armed, nobody in range")
            return
        end
        if not (shared and shared.hooksInstalled) then
            local ensureHooks = genv.DHEnsureSilentHooks
            if ensureHooks and now >= (KA.nextHookTry or 0) then
                KA.nextHookTry = now + 2
                pcall(ensureHooks)
            end
            shared = genv.DHSilentAimShared
            if not (shared and shared.hooksInstalled) then
                release()
                setStatus("Silent aim hooks could not be installed (see F9 console)")
                return
            end
        end
        local held = getEquippedWeapon()
        if gun and held ~= gun and now >= nextEquip then
            nextEquip = now + 0.4
            pcall(function()
                humanoid:EquipTool(gun)
            end)
        end
        if (not held or held ~= gun) and Toggles.KillAura_Armed.Value then
            release()
            setStatus("Equipping a gun...")
            return
        end
        local tool = held or gun
        local ammo = tool and tool:FindFirstChild("Ammo")
        if not ammo then
            release()
            setStatus("No gun available")
            return
        end
        local rounds = tonumber(ammo.Value) or 0
        if rounds <= 0 then
            release()
            if now >= nextReload then
                nextReload = now + 1.6
                local remote = ReplicatedStorage_:FindFirstChild("MainEvent")
                if remote then
                    remote:FireServer("Reload", tool)
                end
            end
            setStatus("Reloading...")
            return
        end
        if lastGun ~= tool then
            lastGun, lastAmmo = tool, rounds
        end
        if lastAmmo and rounds < lastAmmo then
            if Options.KillAura_Priority.Value == "Everyone" then
                KA.index += 1
            end
            KA.burst(now)
        end
        lastAmmo = rounds
        local pick = shootable[(KA.index % #shootable) + 1]
        KA.current = pick
        KA.holding = pick.head
        shared.fightTarget = pick.head
        local cooldown = tool:FindFirstChild("ShootingCooldown")
        local baseCooldown = cooldown and tonumber(cooldown.Value) or 0.1
        local mods = Spin.mods
        if mods and mods.ownCooldown and cooldown then
            local okCd, original = pcall(mods.ownCooldown, tool)
            if okCd and tonumber(original) and tonumber(original) > 0 then
                baseCooldown = tonumber(original)
            end
        end
        local interval = math.max(baseCooldown * 0.99, 0.04)
        if tool:FindFirstChild("GunClientAutomatic") then
            tool:Activate()
        elseif now >= nextShot then
            nextShot = now + interval
            tool:Deactivate()
            tool:Activate()
        end
        setStatus(string.format("%d in range, firing at %s", #shootable, pick.player and pick.player.DisplayName or pick.character.Name))
    end
    local CANVAS = 1024
    local FILLS = 28
    local WHITE = Color3.new(1, 1, 1)
    local FX = {}
    KA.fx = FX
    local function make(class, props, parent)
        local inst = Instance.new(class)
        for key, value in pairs(props) do
            inst[key] = value
        end
        inst.Parent = parent
        return inst
    end
    local function circle(parent, scale, props)
        if props.BackgroundTransparency == nil then
            props.BackgroundTransparency = 1
        end
        props.BorderSizePixel = 0
        props.AnchorPoint = Vector2.new(0.5, 0.5)
        props.Position = UDim2.fromScale(0.5, 0.5)
        props.Size = UDim2.fromScale(scale, scale)
        local frame = make("Frame", props, parent)
        make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
        return frame
    end
    local function flowSequence(c1, c2)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(0.5, c2),
            ColorSequenceKeypoint.new(1, c1),
        })
    end
    local COMET = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.94),
        NumberSequenceKeypoint.new(0.5, 0.94),
        NumberSequenceKeypoint.new(0.93, 0.12),
        NumberSequenceKeypoint.new(1, 0),
    })
    local function sameColor(a, b)
        return (a.R - b.R) ^ 2 + (a.G - b.G) ^ 2 + (a.B - b.B) ^ 2 < 1e-5
    end
    local function destroyMarker(marker)
        pcall(function()
            marker.gui:Destroy()
        end)
        pcall(function()
            marker.beam:Destroy()
        end)
        pcall(function()
            marker.att:Destroy()
        end)
    end
    local function destroyFx()
        if FX.part then
            pcall(function()
                FX.part:Destroy()
            end)
        end
        for _, marker in pairs(KA.markers) do
            destroyMarker(marker)
        end
        KA.markers = {}
        for key in pairs(FX) do
            FX[key] = nil
        end
        table.clear(KA.pulses)
    end
    local function buildFx()
        destroyFx()
        local part = make("Part", {
            Name = "DHKillAura",
            Shape = Enum.PartType.Cylinder,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Massless = true,
            Material = Enum.Material.SmoothPlastic,
            Transparency = 1,
            Size = Vector3.new(0.05, 100, 100),
        }, Workspace.CurrentCamera)
        FX.part = part
        FX.core = make("Attachment", { Name = "Core", Position = Vector3.new(1.4, 0, 0) }, part)
        local gui = make("SurfaceGui", {
            Face = Enum.NormalId.Right,
            SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
            CanvasSize = Vector2.new(CANVAS, CANVAS),
            LightInfluence = 0,
            Brightness = 2,
            AlwaysOnTop = true,
            Adornee = part,
        }, part)
        local root = make("CanvasGroup", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            GroupTransparency = 1,
        }, gui)
        FX.gui, FX.root = gui, root
        FX.fills = {}
        for i = 1, FILLS do
            FX.fills[i] = circle(root, 0.98 - (i - 1) * (0.8 / (FILLS - 1)), { BackgroundColor3 = WHITE })
        end
        local glow = circle(root, 0.985, {})
        FX.glowStroke = make("UIStroke", { Thickness = 30, Transparency = 0.85, Color = WHITE }, glow)
        FX.glowGradient = make("UIGradient", { Color = flowSequence(WHITE, WHITE) }, FX.glowStroke)
        local rim = circle(root, 0.985, {})
        FX.rimStroke = make("UIStroke", { Thickness = 6, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rim)
        FX.rimGradient = make("UIGradient", { Color = flowSequence(WHITE, WHITE) }, FX.rimStroke)
        local rim2 = circle(root, 0.9, {})
        FX.rim2Stroke = make("UIStroke", { Thickness = 2.5, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rim2)
        FX.rim2Gradient = make("UIGradient", { Color = flowSequence(WHITE, WHITE), Transparency = COMET }, FX.rim2Stroke)
        for i = 1, 4 do
            local ring = circle(root, 0.1, { Visible = false })
            local stroke = make("UIStroke", { Thickness = 5, Color = WHITE, Transparency = 1 }, ring)
            KA.pulses[i] = { ring = ring, stroke = stroke, born = 0, dur = 1, alert = false }
        end
    end
    local function tint(c1, c2)
        local old = FX.tint
        if old and sameColor(old[1], c1) and sameColor(old[2], c2) then
            return
        end
        FX.tint = { c1, c2 }
        local flow = flowSequence(c1, c2)
        FX.rimGradient.Color = flow
        FX.rim2Gradient.Color = flow
        FX.glowGradient.Color = flow
        for i, disc in ipairs(FX.fills) do
            disc.BackgroundColor3 = c1:Lerp(c2, (i - 1) / (FILLS - 1))
        end
    end
    local function ease(t)
        return 1 - (1 - t) ^ 3
    end
    local function spawnPulse(now, alert, duration)
        for _, pulse in ipairs(KA.pulses) do
            if now - pulse.born > pulse.dur then
                pulse.born, pulse.dur, pulse.alert = now, duration, alert
                pulse.ring.Visible = true
                return
            end
        end
    end
    function KA.burst(now)
        if Toggles.KAV_Pulse.Value and FX.part then
            spawnPulse(now, true, 0.7)
        end
        KA.flash = now
    end
    local function ensureMarker(entry)
        local marker = KA.markers[entry.key]
        if marker and marker.gui.Parent and marker.head == entry.head then
            return marker
        end
        if marker then
            destroyMarker(marker)
        end
        local gui = make("BillboardGui", {
            Size = UDim2.fromOffset(84, 84),
            AlwaysOnTop = true,
            LightInfluence = 0,
            Adornee = entry.head,
            ResetOnSpawn = false,
        }, Workspace.CurrentCamera)
        local group = make("CanvasGroup", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), GroupTransparency = 1 }, gui)
        local scale = make("UIScale", {}, group)
        local ring = circle(group, 0.8, {})
        local ringStroke = make("UIStroke", { Thickness = 3, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
        local ringGradient = make("UIGradient", { Color = flowSequence(WHITE, WHITE), Transparency = COMET }, ringStroke)
        local inner = circle(group, 0.44, {})
        local innerStroke = make("UIStroke", { Thickness = 1.5, Transparency = 0.5, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inner)
        local dot = circle(group, 0.1, { BackgroundTransparency = 0, BackgroundColor3 = WHITE })
        local att = make("Attachment", { Name = "DHKillAuraAtt" }, entry.head)
        local beam = make("Beam", {
            Attachment0 = FX.core,
            Attachment1 = att,
            FaceCamera = true,
            LightEmission = 1,
            LightInfluence = 0,
            Segments = 1,
            Width0 = 0.05,
            Width1 = 0.14,
            Transparency = NumberSequence.new(0.4),
            Color = ColorSequence.new(WHITE),
        }, FX.part)
        marker = {
            gui = gui, group = group, scale = scale, ring = ring, ringStroke = ringStroke, ringGradient = ringGradient,
            innerStroke = innerStroke, dot = dot, beam = beam, att = att, head = entry.head, born = os.clock(),
        }
        KA.markers[entry.key] = marker
        return marker
    end
    local lastRadius, lastRim = 0, 0
    local groundY, ringAt = nil, 0
    local function renderStep(dt)
        local now = os.clock()
        local character = LocalPlayer.Character
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")
        local on = KA.isOn() and Toggles.KAV_Enabled.Value and myRoot ~= nil
        KA.alpha += ((on and 1 or 0) - KA.alpha) * math.min(dt * 7, 1)
        if not on and KA.alpha < 0.01 then
            if FX.part then
                destroyFx()
            end
            return
        end
        if not myRoot then
            return
        end
        if not (FX.part and FX.part.Parent) then
            buildFx()
        end
        local speed = Options.KAV_Speed.Value
        KA.spin = (KA.spin or 0) + dt * speed
        local count = #KA.targets
        local engaged = on and count > 0
        KA.mix += ((engaged and 1 or 0) - KA.mix) * math.min(dt * 6, 1)
        local position = myRoot.Position
        if now >= ringAt then
            ringAt = now + 0.05
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { character, Workspace:FindFirstChild("Ignored"), Workspace:FindFirstChild("Players"), Workspace.CurrentCamera }
            local hit = Workspace:Raycast(position, Vector3.new(0, -14, 0), params)
            local y = hit and hit.Position.Y + 0.12 or position.Y - 3
            groundY = groundY and groundY + (y - groundY) * 0.5 or y
        end
        local radius = Options.KillAura_Radius.Value
        local grow = 0.55 + 0.45 * ease(math.clamp(KA.alpha, 0, 1))
        local diameter = radius * 2 * grow
        FX.part.Size = Vector3.new(0.05, diameter, diameter)
        FX.part.CFrame = CFrame.new(position.X, groundY or position.Y - 3, position.Z) * CFrame.Angles(0, 0, math.pi / 2)
        local rimSetting = Options.KAV_Rim.Value
        if radius ~= lastRadius or rimSetting ~= lastRim then
            lastRadius, lastRim = radius, rimSetting
            local thick = math.clamp(rimSetting * 0.2 * CANVAS / (radius * 2), 2.5, 36)
            FX.rimStroke.Thickness = thick
            FX.rim2Stroke.Thickness = math.max(thick * 0.4, 1.5)
            FX.glowStroke.Thickness = thick * 4.5
        end
        FX.root.GroupTransparency = 1 - math.clamp(KA.alpha, 0, 1)
        if now < (KA.nextHeavy or 0) then
            return
        end
        KA.nextHeavy = now + 1 / math.max(Options.KAV_Rate.Value, 1)
        local alert1, alert2 = Options.KAV_Alert.Value, Options.KAV_Alert2.Value
        local c1 = Options.KAV_Color.Value:Lerp(alert1, KA.mix)
        local c2 = Options.KAV_Color2.Value:Lerp(alert2, KA.mix)
        tint(c1, c2)
        local t = KA.spin
        if Options.KAV_Gradient.Value == "Flow" then
            FX.rimGradient.Rotation = (t * 40) % 360
            FX.glowGradient.Rotation = (t * 40) % 360
            FX.rim2Gradient.Rotation = (-t * 85) % 360
        end
        local flash = KA.flash and math.max(0, 1 - (now - KA.flash) * 5) or 0
        local fill = Options.KAV_Fill.Value / 100
        local centre = math.clamp(fill * 0.6 * (1 + flash * 0.6), 0, 0.92)
        local layer = (1 - centre) ^ (1 / FILLS)
        for _, disc in ipairs(FX.fills) do
            disc.BackgroundTransparency = layer
        end
        FX.glowStroke.Transparency = math.clamp(1 - Options.KAV_Glow.Value / 100 * 0.45 * (1 + flash * 0.5), 0.3, 1)
        if Toggles.KAV_Pulse.Value and now >= (KA.nextPulse or 0) then
            KA.nextPulse = now + 3 / speed
            spawnPulse(now, false, 2.4 / speed)
        end
        for _, pulse in ipairs(KA.pulses) do
            local p = (now - pulse.born) / pulse.dur
            if p >= 0 and p < 1 then
                local e = ease(p)
                pulse.ring.Size = UDim2.fromScale(0.06 + 0.92 * e, 0.06 + 0.92 * e)
                pulse.stroke.Transparency = 0.2 + 0.8 * p ^ 1.3
                pulse.stroke.Color = pulse.alert and alert1:Lerp(WHITE, 0.2) or c2
                pulse.stroke.Thickness = math.max(2, 7 * (1 - p))
            elseif pulse.ring.Visible then
                pulse.ring.Visible = false
            end
        end
        local seen = {}
        local markersOn = Toggles.KAV_Markers.Value
        local beamsOn = Toggles.KAV_Beams.Value
        if on then
            for _, entry in ipairs(KA.targets) do
                seen[entry.key] = true
                local marker = ensureMarker(entry)
                local age = now - marker.born
                local lock = math.clamp(age / 0.35, 0, 1)
                local settle = 1 + 1.4 * (1 - ease(lock))
                local current = KA.current == entry or (KA.current and KA.current.key == entry.key)
                marker.gui.Enabled = markersOn
                marker.group.GroupTransparency = 1 - ease(lock) * (current and 1 or 0.7)
                marker.scale.Scale = settle * (current and 1 + 0.06 * math.sin(now * 12) or 0.9)
                marker.ringGradient.Rotation = (t * 150) % 360
                local m1 = current and alert1:Lerp(WHITE, 0.25) or alert1
                local m2 = alert2
                if not (marker.m1 and sameColor(marker.m1, m1) and sameColor(marker.m2, m2)) then
                    marker.m1, marker.m2 = m1, m2
                    marker.ringGradient.Color = flowSequence(m1, m2)
                    marker.innerStroke.Color = m1
                    marker.dot.BackgroundColor3 = m1
                end
                marker.beam.Enabled = beamsOn
                marker.beam.Color = ColorSequence.new(c1, m1)
                marker.beam.Width1 = current and (0.2 + 0.1 * flash) or 0.09
                marker.beam.Width0 = current and 0.07 or 0.03
                marker.beam.Transparency = NumberSequence.new(current and 0.2 or 0.65)
            end
        end
        for key, marker in pairs(KA.markers) do
            if not seen[key] then
                destroyMarker(marker)
                KA.markers[key] = nil
            end
        end
    end
    local stepAt = 0
    KA.connections[#KA.connections + 1] = RunService.Heartbeat:Connect(function()
        if not KA.isOn() then
            if KA.wasOn then
                KA.wasOn = false
                release()
                KA.targets = {}
                setStatus("Off")
            end
            return
        end
        KA.wasOn = true
        local now = os.clock()
        if now < stepAt then
            return
        end
        stepAt = now + 0.025
        local ok, err = pcall(fireStep, now)
        if not ok then
            release()
            if not KA.warned then
                KA.warned = true
                warn("[killaura] " .. tostring(err))
            end
            setStatus("Error: " .. tostring(err))
        end
    end)
    KA.connections[#KA.connections + 1] = RunService.RenderStepped:Connect(function(dt)
        local ok, err = pcall(renderStep, dt)
        if not ok and not KA.renderWarned then
            KA.renderWarned = true
            warn("[killaura] visuals: " .. tostring(err))
        end
    end)
    function KA.destroy()
        release()
        for _, connection in ipairs(KA.connections) do
            connection:Disconnect()
        end
        KA.connections = {}
        destroyFx()
    end
end)()
;(function()
    local NC = { saved = setmetatable({}, { __mode = "k" }) }
    Spin.noclip = NC
    local function release()
        for part in pairs(NC.saved) do
            pcall(function()
                if part.Parent then
                    part.CanCollide = true
                end
            end)
        end
        NC.saved = setmetatable({}, { __mode = "k" })
    end
    NC.connection = RunService.Stepped:Connect(function()
        local character = LocalPlayer.Character
        if not (Toggles.NoClip and Toggles.NoClip.Value) or not character then
            if next(NC.saved) then
                release()
            end
            return
        end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                NC.saved[part] = true
                part.CanCollide = false
            end
        end
    end)
    function NC.destroy()
        if NC.connection then
            NC.connection:Disconnect()
            NC.connection = nil
        end
        release()
    end
end)()
;(function()
    local FM = { alive = true }
    Spin.farm = FM
    local AC = Spin.combat
    local CFG = {
        reachMargin = 2.5,
        settle = 0.35,
        clickGap = 0.5,
        maxClicks = 3,
        failSkip = 120,
        missStop = 2,
        noDamageAfter = 3.5,
        maxPerRegister = 25,
        lootRadius = 20,
        eatTimeout = 3.5,
        stillStop = 2,
    }
    local Skinny = Tabs.Misc:AddLeftGroupbox("Skinny Farm", "leaf")
    local Money = Tabs.Misc:AddRightGroupbox("Money", "coins")
    Skinny:AddToggle("Skinny_Farm", {
        Text = "Skinny Farm",
        Default = false,
    })
    Skinny:AddSlider("Skinny_Target", {
        Compact = true,
        Text = "Stop At Muscle",
        Default = -10000,
        Min = -15000,
        Max = -7500,
        Rounding = 0,
    })
    FM.skinnyLabel = Skinny:AddLabel({ Text = "Off", DoesWrap = true })
    Money:AddToggle("Money_Aura", {
        Text = "Money Aura",
        Default = false,
    })
    Money:AddSlider("Money_AuraRange", {
        Compact = true,
        Text = "Aura Range",
        Default = 9,
        Min = 2,
        Max = 10,
        Rounding = 0,
        Suffix = " studs",
    })
    Money:AddSlider("Money_Depth", {
        Compact = true,
        Text = "Loot Depth",
        Default = 6,
        Min = 2,
        Max = 9,
        Rounding = 0,
        Suffix = " studs",
    })
    Money:AddToggle("Money_Farm", {
        Text = "Money Farm",
        Default = false,
    })
    Money:AddSlider("Money_FarmRange", {
        Compact = true,
        Text = "Farm Range",
        Default = 400,
        Min = 50,
        Max = 1500,
        Rounding = 0,
        Suffix = " studs",
    })
    Money:AddSlider("Money_FarmDepth", {
        Compact = true,
        Text = "Punch Depth",
        Default = 4,
        Min = 1,
        Max = 8,
        Rounding = 0,
        Suffix = " studs",
    })
    Money:AddButton({
        Text = "Clear Cashier Blacklist",
        Func = function()
            local list = getgenv().DHCashierBlacklist
            local n = 0
            for key in pairs(list or {}) do
                list[key] = nil
                n += 1
            end
            Library:Notify("Cashier blacklist cleared (" .. n .. ")", 3)
        end,
    })
    FM.moneyLabel = Money:AddLabel({ Text = "Off", DoesWrap = true })
    local function setLabel(label, key, text)
        if FM[key] ~= text then
            FM[key] = text
            label:SetText(text)
        end
    end
    local function setMoney(text)
        setLabel(FM.moneyLabel, "moneyText", text)
    end
    local function setSkinny(text)
        setLabel(FM.skinnyLabel, "skinnyText", text)
    end
    local function me()
        local character = LocalPlayer.Character
        return character,
            character and character:FindFirstChildOfClass("Humanoid"),
            character and character:FindFirstChild("HumanoidRootPart")
    end
    local function usable()
        local character, humanoid, root = me()
        return character ~= nil and humanoid ~= nil and root ~= nil and humanoid.Health > 0
            and not isKnocked(character) and not isDead(character)
    end
    local function paused()
        local ar = Spin.antirage
        return (AC ~= nil and (AC.busy or (AC.park and AC.park.active))) or Spin.voidActive == true
            or (ar ~= nil and ar.evading == true)
    end
    local function stillOn(id)
        local toggle = Toggles[id]
        return FM.alive and toggle ~= nil and toggle.Value == true and usable() and not paused()
    end
    local function syncDesync()
        if Spin.desync and Spin.desync.sync then
            pcall(Spin.desync.sync, "action", 8)
        end
    end
    local function cash()
        local ok, value = pcall(function()
            return LocalPlayer.DataFolder.Currency.Value
        end)
        return ok and tonumber(value) or 0
    end
    local HOLD = { cf = nil, saved = {}, conns = {} }
    local function holdApply()
        local _, _, root = me()
        if root and HOLD.cf then
            root.CFrame = HOLD.cf
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
    local function holdStart(cf)
        HOLD.cf = cf
        if #HOLD.conns > 0 then
            return
        end
        local character = LocalPlayer.Character
        for _, part in ipairs(character and character:GetDescendants() or {}) do
            if part:IsA("BasePart") and HOLD.saved[part] == nil then
                HOLD.saved[part] = part.CanCollide
                part.CanCollide = false
            end
        end
        HOLD.conns[1] = RunService.Stepped:Connect(holdApply)
        HOLD.conns[2] = RunService.Heartbeat:Connect(holdApply)
        holdApply()
    end
    local function holdMove(cf)
        HOLD.cf = cf
    end
    local function holdStop(finalCf)
        for _, connection in ipairs(HOLD.conns) do
            connection:Disconnect()
        end
        HOLD.conns = {}
        local _, _, root = me()
        if root and finalCf then
            root.CFrame = finalCf
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        for part, can in pairs(HOLD.saved) do
            pcall(function()
                part.CanCollide = can
            end)
        end
        HOLD.saved = {}
        HOLD.cf = nil
    end
    local function drops()
        local list = {}
        local ignored = Workspace:FindFirstChild("Ignored")
        local folder = ignored and ignored:FindFirstChild("Drop")
        for _, part in ipairs(folder and folder:GetChildren() or {}) do
            if part.Name == "MoneyDrop" and part:IsA("BasePart") then
                local detector = part:FindFirstChildOfClass("ClickDetector")
                if detector then
                    list[#list + 1] = { part = part, detector = detector }
                end
            end
        end
        return list
    end
    local function reachOf(entry)
        return math.max((entry.detector.MaxActivationDistance or 12) - CFG.reachMargin, 1)
    end
    local lastClick = setmetatable({}, { __mode = "k" })
    local failed = setmetatable({}, { __mode = "k" })
    local tries = setmetatable({}, { __mode = "k" })
    FM.misses = 0
    local function stopMoney(reason)
        setMoney(reason)
        Library:Notify(reason, 6)
        warn("[farm] " .. reason)
        Toggles.Money_Farm:SetValue(false)
        FM.misses = 0
    end
    local function click(entry, root, limit)
        local part = entry.part
        if (failed[part] or 0) > os.clock() then
            return false
        end
        local distance = (root.Position - part.Position).Magnitude
        if distance > math.min(reachOf(entry), limit or math.huge) then
            return false
        end
        local now = os.clock()
        if now - (lastClick[part] or 0) < CFG.clickGap * 0.8 then
            return false
        end
        if (tries[part] or 0) >= CFG.maxClicks then
            tries[part] = nil
            failed[part] = now + CFG.failSkip
            return false
        end
        tries[part] = (tries[part] or 0) + 1
        lastClick[part] = now
        pcall(fireclickdetector, entry.detector)
        return true
    end
    local function collectEntries(entries, depth, id)
        local got = 0
        for _, entry in ipairs(entries) do
            if not stillOn(id) then
                break
            end
            local part = entry.part
            if part.Parent then
                local under = math.min(depth, reachOf(entry) - 0.5)
                holdMove(CFrame.new(part.Position - Vector3.new(0, under, 0)))
                task.wait(CFG.settle)
                for _ = 1, CFG.maxClicks do
                    if not part.Parent or not stillOn(id) then
                        break
                    end
                    local _, _, root = me()
                    if root then
                        click(entry, root)
                    end
                    task.wait(CFG.clickGap)
                end
                task.wait(0.2)
                if not part.Parent then
                    got += 1
                    FM.misses = 0
                elseif stillOn(id) then
                    failed[part] = os.clock() + CFG.failSkip
                    FM.misses += 1
                    if FM.misses >= CFG.missStop then
                        stopMoney("Money: two drops in a row were not collected, stopped (the server is not taking the clicks here)")
                        break
                    end
                end
            end
        end
        return got
    end
    local function auraStep()
        local _, _, root = me()
        if not root then
            return
        end
        local range = Options.Money_AuraRange.Value
        for _, entry in ipairs(drops()) do
            click(entry, root, range)
        end
    end
    local farm = { home = nil }
    local blacklist = getgenv().DHCashierBlacklist
    if type(blacklist) ~= "table" then
        blacklist = {}
        getgenv().DHCashierBlacklist = blacklist
    end
    local function blacklistKey(head)
        local p = head.Position
        return string.format("%d,%d,%d", math.floor(p.X + 0.5), math.floor(p.Y + 0.5), math.floor(p.Z + 0.5))
    end
    local function blacklistCount()
        local n = 0
        for _ in pairs(blacklist) do
            n += 1
        end
        return n
    end
    local function meleeTool()
        local character = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        for _, name in ipairs({ "Combat", "[Knife]" }) do
            for _, container in ipairs({ character, backpack }) do
                local tool = container and container:FindFirstChild(name)
                if tool and tool:IsA("Tool") then
                    return tool
                end
            end
        end
        return nil
    end
    local function endFarm()
        if farm.home then
            holdMove(farm.home)
            task.wait(0.2)
            holdStop(farm.home)
            farm.home = nil
        end
    end
    local function farmStep()
        local _, humanoid, root = me()
        if not farm.home then
            syncDesync()
            farm.home = root.CFrame
            holdStart(root.CFrame)
        end
        local now = os.clock()
        local best, bestDist
        local folder = Workspace:FindFirstChild("Cashiers")
        for _, model in ipairs(folder and folder:GetChildren() or {}) do
            local registerHumanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head")
            if registerHumanoid and head and registerHumanoid.Health > 0 and not blacklist[blacklistKey(head)] then
                local distance = (head.Position - farm.home.Position).Magnitude
                if distance <= Options.Money_FarmRange.Value and (not bestDist or distance < bestDist) then
                    best, bestDist = { model = model, humanoid = registerHumanoid, head = head }, distance
                end
            end
        end
        if not best then
            setMoney(string.format("Money Farm: no register left in range, waiting (%d blacklisted)", blacklistCount()))
            endFarm()
            task.wait(2)
            return false
        end
        local tool = meleeTool()
        if not tool then
            setMoney("Money Farm: no Combat tool found")
            endFarm()
            task.wait(2)
            return false
        end
        pcall(function()
            humanoid:EquipTool(tool)
        end)
        local under = best.head.Position - Vector3.new(0, Options.Money_FarmDepth.Value, 0)
        holdMove(CFrame.lookAt(under, best.head.Position))
        setMoney(string.format("Money Farm: punching a register (%.0f studs from the start, %d blacklisted)", bestDist, blacklistCount()))
        task.wait(CFG.settle)
        local began = os.clock()
        local startHealth = best.humanoid.Health
        while stillOn("Money_Farm") and best.model.Parent and best.humanoid.Health > 0 do
            if tool.Parent ~= LocalPlayer.Character then
                pcall(function()
                    humanoid:EquipTool(tool)
                end)
            end
            pcall(function()
                tool:Activate()
            end)
            task.wait(0.07)
            pcall(function()
                tool:Deactivate()
            end)
            task.wait(0.1)
            local spent = os.clock() - began
            if best.humanoid.Health >= startHealth and spent > CFG.noDamageAfter then
                blacklist[blacklistKey(best.head)] = true
                setMoney(string.format("Money Farm: a register took no damage, blacklisted (%d now)", blacklistCount()))
                return true
            end
            if spent > CFG.maxPerRegister then
                blacklist[blacklistKey(best.head)] = true
                setMoney(string.format("Money Farm: a register would not break in %d s, blacklisted (%d now)", CFG.maxPerRegister, blacklistCount()))
                return true
            end
        end
        if not stillOn("Money_Farm") then
            return false
        end
        task.wait(0.5)
        local loot = {}
        for _, entry in ipairs(drops()) do
            if (entry.part.Position - best.head.Position).Magnitude <= CFG.lootRadius and (failed[entry.part] or 0) < os.clock() then
                loot[#loot + 1] = entry
            end
        end
        local got = collectEntries(loot, Options.Money_Depth.Value, "Money_Farm")
        setMoney(string.format("Money Farm: register broken, collected %d of %d drops", got, #loot))
        return true
    end
    local skinny = { lastWidth = nil, lastMuscle = nil, still = 0, fails = 0 }
    local function widthNow()
        local _, humanoid = me()
        local value = humanoid and humanoid:FindFirstChild("BodyWidthScale")
        return value and tonumber(value.Value) or nil
    end
    local function muscleNow()
        local ok, value = pcall(function()
            return LocalPlayer.DataFolder.Information.MuscleInformation.Value
        end)
        return ok and tostring(value) or nil
    end
    local function muscleNumber()
        return tonumber(muscleNow())
    end
    local function muscleFloor()
        local ok, value = pcall(function()
            return game:GetService("ReplicatedStorage").MaxMuscle.Value
        end)
        return -(ok and tonumber(value) or 15000)
    end
    local function lettuceTools()
        local list = {}
        for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack") }) do
            for _, tool in ipairs(container and container:GetChildren() or {}) do
                if tool:IsA("Tool") and tool.Name == "[Lettuce]" then
                    list[#list + 1] = tool
                end
            end
        end
        return list
    end
    local function lettuceSeller(rootPosition)
        local ignored = Workspace:FindFirstChild("Ignored")
        local shop = ignored and ignored:FindFirstChild("Shop")
        local best
        for _, entry in ipairs(shop and shop:GetChildren() or {}) do
            if entry.Name:match("^%d* ?%[Lettuce%] %- %$%d+$") then
                local detector = entry:FindFirstChildWhichIsA("ClickDetector", true)
                if detector then
                    local position = entry:GetPivot().Position
                    local distance = (position - rootPosition).Magnitude
                    if not best or distance < best.distance then
                        best = { detector = detector, position = position, distance = distance, price = tonumber(entry.Name:match("%$(%d+)$")) or 0 }
                    end
                end
            end
        end
        return best
    end
    local function skinnyDone(message)
        setSkinny(message)
        Library:Notify(message, 5)
        Toggles.Skinny_Farm:SetValue(false)
    end
    local function skinnyStep()
        local _, humanoid, root = me()
        local home = root.CFrame
        if skinny.lastWidth == nil and skinny.lastMuscle == nil then
            skinny.lastWidth, skinny.lastMuscle = widthNow(), muscleNow()
        end
        local target = Options.Skinny_Target.Value
        local current = muscleNumber()
        if current ~= nil and current <= target then
            return skinnyDone(string.format("Skinny Farm: already skinny enough (muscle %d, stop at %d)", current, target))
        end
        local have = lettuceTools()
        if #have == 0 then
            local seller = lettuceSeller(root.Position)
            if not seller then
                return skinnyDone("Skinny Farm: no lettuce seller found")
            end
            if cash() < seller.price then
                return skinnyDone("Skinny Farm: not enough cash for a lettuce")
            end
            syncDesync()
            setSkinny("Skinny Farm: buying a lettuce")
            holdStart(home)
            local ok, err = pcall(function()
                holdMove(CFrame.new(seller.position + Vector3.new(0, 1, 4)))
                task.wait(CFG.settle + 0.2)
                local before = #lettuceTools()
                for _ = 1, 6 do
                    local _, _, now = me()
                    if now and (now.Position - seller.position).Magnitude <= seller.detector.MaxActivationDistance - CFG.reachMargin then
                        pcall(fireclickdetector, seller.detector)
                    end
                    local waitFrom = os.clock()
                    while os.clock() - waitFrom < 1 and #lettuceTools() <= before do
                        task.wait(0.05)
                    end
                    if #lettuceTools() > before or not stillOn("Skinny_Farm") then
                        break
                    end
                end
                if #lettuceTools() <= before and stillOn("Skinny_Farm") then
                    error("the seller gave no lettuce (click not accepted)")
                end
                holdMove(home)
                task.wait(0.2)
            end)
            holdStop(home)
            if not ok then
                warn("[farm] skinny buy: " .. tostring(err))
                return skinnyDone("Skinny Farm: buying failed (" .. tostring(err) .. ")")
            end
            have = lettuceTools()
        end
        if #have == 0 or not stillOn("Skinny_Farm") then
            return false
        end
        local depth = math.max(-400, Workspace.FallenPartsDestroyHeight + 30)
        holdStart(CFrame.new(home.Position.X, depth, home.Position.Z))
        local stop
        local ok, err = pcall(function()
            for index, tool in ipairs(have) do
                if not stillOn("Skinny_Farm") then
                    break
                end
                if tool.Parent then
                    setSkinny(string.format("Skinny Farm: eating %d of %d (hidden)", index, #have))
                    pcall(function()
                        humanoid:EquipTool(tool)
                    end)
                    task.wait(0.3)
                    pcall(function()
                        tool:Activate()
                    end)
                    local began = os.clock()
                    while tool.Parent and os.clock() - began < CFG.eatTimeout and stillOn("Skinny_Farm") do
                        task.wait(0.1)
                    end
                    task.wait(0.5)
                    if tool.Parent then
                        skinny.fails += 1
                        if skinny.fails >= 2 then
                            stop = "Skinny Farm: the lettuce is not being eaten"
                            break
                        end
                    else
                        skinny.fails = 0
                        local width, muscle = widthNow(), muscleNow()
                        local moved = (width ~= nil and skinny.lastWidth ~= nil and math.abs(width - skinny.lastWidth) > 0.0005)
                            or muscle ~= skinny.lastMuscle
                        skinny.still = moved and 0 or skinny.still + 1
                        skinny.lastWidth, skinny.lastMuscle = width, muscle
                        local number = tonumber(muscle)
                        if number ~= nil and number <= target then
                            stop = string.format("Skinny Farm: skinny enough (muscle %d, stop at %d)", number, target)
                            break
                        end
                        if number ~= nil and number <= muscleFloor() + 1 then
                            stop = string.format("Skinny Farm: fully skinny (muscle %d, the lowest the game allows)", number)
                            break
                        end
                        setSkinny(string.format("Skinny Farm: ate %d of %d, muscle %s", index, #have, tostring(muscle)))
                        if skinny.still >= CFG.stillStop then
                            stop = string.format("Skinny Farm: fully skinny (width %s, muscle %s)", tostring(width), tostring(muscle))
                            break
                        end
                    end
                end
            end
        end)
        holdStop(home)
        if not ok then
            warn("[farm] skinny eat: " .. tostring(err))
            return skinnyDone("Skinny Farm: eating failed (" .. tostring(err) .. ")")
        end
        if stop then
            return skinnyDone(stop)
        end
        return true
    end
    task.spawn(function()
        while FM.alive do
            local ok, err = pcall(function()
                if usable() and not paused() then
                    if Toggles.Money_Farm.Value then
                        setSkinny("Off")
                        farmStep()
                    else
                        if farm.home then
                            endFarm()
                        end
                        if Toggles.Skinny_Farm.Value then
                            skinnyStep()
                        else
                            skinny.lastWidth, skinny.lastMuscle, skinny.still, skinny.fails = nil, nil, 0, 0
                            setSkinny("Off")
                            if not Toggles.Money_Aura.Value then
                                setMoney("Off")
                            end
                        end
                    end
                    if Toggles.Money_Aura.Value then
                        auraStep()
                        if not Toggles.Money_Farm.Value then
                            setMoney("Money Aura on")
                        end
                    end
                elseif HOLD.conns[1] then
                    holdStop(usable() and farm.home or nil)
                    farm.home = nil
                end
            end)
            if not ok then
                if not FM.warned then
                    FM.warned = true
                    warn("[farm] " .. tostring(err))
                end
                if HOLD.conns[1] then
                    holdStop(usable() and farm.home or nil)
                    farm.home = nil
                end
                task.wait(1)
            end
            task.wait(0.1)
        end
    end)
    function FM.destroy()
        FM.alive = false
        if HOLD.conns[1] then
            holdStop(usable() and farm.home or nil)
        end
        farm.home = nil
    end
end)()
;(function()
    local AN = {
        connections = {},
        originals = setmetatable({}, { __mode = "k" }),
        nextCheck = 0,
    }
    Spin.animations = AN
    local PACKS = {
        Astronaut = { idle = { 891621366, 891633237 }, walk = 891636393, run = 891636393, jump = 891627522, fall = 891617961, climb = 891609353 },
        Bubbly = { idle = { 910004836, 910009958 }, walk = 910034870, run = 910025107, jump = 910016857, fall = 910001910, climb = 909997997 },
        Cartoony = { idle = { 742637544, 742638445 }, walk = 742640026, run = 742638842, jump = 742637942, fall = 742637151, climb = 742636889 },
        Elder = { idle = { 845397899, 845400520 }, walk = 845403856, run = 845386501, jump = 845398858, fall = 845396048, climb = 845392038 },
        Knight = { idle = { 657595757, 657568135 }, walk = 657552124, run = 657564596, jump = 658409194, fall = 657600338, climb = 658360781 },
        Levitation = { idle = { 616006778, 616008087 }, walk = 616013216, run = 616010382, jump = 616008936, fall = 616005863, climb = 616003713 },
        Mage = { idle = { 707742142, 707855907 }, walk = 707897309, run = 707861613, jump = 707853694, fall = 707829716, climb = 707826056 },
        Ninja = { idle = { 656117400, 656118341 }, walk = 656121766, run = 656118852, jump = 656117878, fall = 656115606, climb = 656114359 },
        Pirate = { idle = { 750781874, 750782770 }, walk = 750785693, run = 750783738, jump = 750782230, fall = 750780242, climb = 750779899 },
        Robot = { idle = { 616088211, 616089559 }, walk = 616095330, run = 616091570, jump = 616090535, fall = 616087089, climb = 616086039 },
        Rthro = { idle = { 2510197257, 2510196951 }, walk = 2510202577, run = 2510198475, jump = 2510197830, fall = 2510195892, climb = 2510192778 },
        Stylish = { idle = { 616136790, 616138447 }, walk = 616146177, run = 616140816, jump = 616139451, fall = 616134815, climb = 616133594 },
        Superhero = { idle = { 616111295, 616113536 }, walk = 616122287, run = 616117076, jump = 616115533, fall = 616108001, climb = 616104706 },
        Toy = { idle = { 782841498, 782845736 }, walk = 782843345, run = 782842708, jump = 782847020, fall = 782846423, climb = 782843869 },
        Vampire = { idle = { 1083445855, 1083450166 }, walk = 1083473930, run = 1083462077, jump = 1083455352, fall = 1083443587, climb = 1083439238 },
        Werewolf = { idle = { 1083195517, 1083214717 }, walk = 1083178339, run = 1083216690, jump = 1083218792, fall = 1083189019, climb = 1083182000 },
        Zombie = { idle = { 616158929, 616160636 }, walk = 616168032, run = 616163682, jump = 616161997, fall = 616157476, climb = 616156119 },
    }
    AN.packs = PACKS
    local VALUES = { "Default" }
    do
        local names = {}
        for name in pairs(PACKS) do
            names[#names + 1] = name
        end
        table.sort(names)
        for _, name in ipairs(names) do
            VALUES[#VALUES + 1] = name
        end
    end
    local KINDS = {
        { key = "idle", text = "Idle", folder = "idle", slots = { "Animation1", "Animation2" } },
        { key = "walk", text = "Walk", folder = "walk", slots = { "WalkAnim" } },
        { key = "run", text = "Run", folder = "run", slots = { "RunAnim" } },
        { key = "jump", text = "Jump", folder = "jump", slots = { "JumpAnim" } },
        { key = "fall", text = "Fall", folder = "fall", slots = { "FallAnim" } },
        { key = "climb", text = "Climb", folder = "climb", slots = { "ClimbAnim" } },
    }
    local function slotOf(animate, kind, name)
        local folder = animate:FindFirstChild(kind.folder)
        local anim = folder and folder:FindFirstChild(name)
        return anim and anim:IsA("Animation") and anim or nil
    end
    function AN.apply()
        local character = LocalPlayer.Character
        local animate = character and character:FindFirstChild("Animate")
        if not animate then
            return
        end
        for _, kind in ipairs(KINDS) do
            local option = Options["Anim_" .. kind.key]
            local pack = option and PACKS[option.Value]
            for index, name in ipairs(kind.slots) do
                local anim = slotOf(animate, kind, name)
                if anim then
                    if AN.originals[anim] == nil then
                        AN.originals[anim] = anim.AnimationId
                    end
                    local want = AN.originals[anim]
                    if pack then
                        local id = pack[kind.key]
                        if type(id) == "table" then
                            id = id[index] or id[1]
                        end
                        want = "rbxassetid://" .. id
                    end
                    if anim.AnimationId ~= want then
                        anim.AnimationId = want
                    end
                end
            end
        end
    end
    local Group = Tabs.Misc:AddLeftGroupbox("Animations", "person-standing")
    Group:AddDropdown("Anim_All", {
        Text = "All Animations",
        Values = VALUES,
        Default = 1,
        Multi = false,
        Callback = function(value)
            for _, kind in ipairs(KINDS) do
                local option = Options["Anim_" .. kind.key]
                if option and option.Value ~= value then
                    option:SetValue(value)
                end
            end
        end,
    })
    for _, kind in ipairs(KINDS) do
        Group:AddDropdown("Anim_" .. kind.key, {
            Text = kind.text,
            Values = VALUES,
            Default = 1,
            Multi = false,
            Callback = function()
                if AN.apply then
                    pcall(AN.apply)
                end
            end,
        })
    end
    AN.connections[#AN.connections + 1] = RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now < AN.nextCheck then
            return
        end
        AN.nextCheck = now + 0.4
        pcall(AN.apply)
    end)
    function AN.destroy()
        for _, connection in ipairs(AN.connections) do
            connection:Disconnect()
        end
        AN.connections = {}
        for anim, id in pairs(AN.originals) do
            if anim.Parent and anim.AnimationId ~= id then
                pcall(function()
                    anim.AnimationId = id
                end)
            end
        end
    end
end)()
;(function()
    local WP = { connections = {} }
    Spin.weaponpath = WP
    local Group = Tabs.Visuals:AddGroupbox({ Side = "Right", Name = "Weapon Path", IconName = "spline", Collapsed = true })
    Group:AddToggle("WeaponPath_Enabled", {
        Text = "Weapon Path",
        Default = false,
    })
    do
        local Dep = Group:AddDependencyBox()
        Dep:AddLabel("Start Color"):AddColorPicker("WeaponPath_ColorStart", {
            Default = Color3.fromRGB(170, 85, 255),
            Title = "Start Color (at the gun tip)",
        })
        Dep:AddLabel("End Color"):AddColorPicker("WeaponPath_ColorEnd", {
            Default = Color3.fromRGB(60, 160, 255),
            Title = "End Color (oldest part)",
        })
        Dep:AddSlider("WeaponPath_Lifetime", {
            Compact = true,
            Text = "Length",
            Default = 1.5,
            Min = 0.2,
            Max = 8,
            Rounding = 1,
            Suffix = "s",
        })
        Dep:AddSlider("WeaponPath_Width", {
            Compact = true,
            Text = "Width",
            Default = 0.15,
            Min = 0.02,
            Max = 1.5,
            Rounding = 2,
            Suffix = " studs",
        })
        Dep:AddSlider("WeaponPath_Transparency", {
            Compact = true,
            Text = "Transparency",
            Default = 15,
            Min = 0,
            Max = 100,
            Rounding = 0,
            Suffix = "%",
        })
        Dep:AddSlider("WeaponPath_Glow", {
            Compact = true,
            Text = "Glow",
            Default = 0.6,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })
        Dep:AddToggle("WeaponPath_Fade", {
            Text = "Fade Out",
            Default = true,
        })
        Dep:AddToggle("WeaponPath_Taper", {
            Text = "Taper",
            Default = true,
        })
        Dep:AddToggle("WeaponPath_Marker", {
            Text = "Show Tip Marker",
            Default = false,
        })
        Dep:SetupDependencies({ { Toggles.WeaponPath_Enabled, true } })
    end
    WP.status = Group:AddLabel({ Text = "Off", DoesWrap = true })
    local state = { cache = {} }
    local marker = Drawing.new("Circle")
    marker.Filled = true
    marker.NumSides = 18
    marker.Radius = 3
    marker.Thickness = 1
    marker.ZIndex = 6
    marker.Visible = false
    local statusText
    local function setStatus(text)
        if text ~= statusText then
            statusText = text
            WP.status:SetText(text)
        end
    end
    local function destroyTrail()
        for _, name in ipairs({ "trail", "a0", "a1" }) do
            local instance = state[name]
            if instance then
                pcall(function()
                    instance:Destroy()
                end)
            end
            state[name] = nil
        end
        state.handle, state.offset, state.source = nil, nil, nil
        state.cache = {}
        state.calcAt = 0
    end
    local function ensureTrail(handle)
        if state.trail and state.trail.Parent then
            return
        end
        local a0 = Instance.new("Attachment")
        a0.Name = "DHWeaponPath0"
        a0.Parent = handle
        local a1 = Instance.new("Attachment")
        a1.Name = "DHWeaponPath1"
        a1.Parent = handle
        local trail = Instance.new("Trail")
        trail.Name = "DHWeaponPath"
        trail.Attachment0 = a0
        trail.Attachment1 = a1
        trail.FaceCamera = true
        trail.MinLength = 0.02
        trail.Lifetime = 0.05
        trail.Parent = handle
        local tweenTime = 0.5
        TweenService:Create(trail, TweenInfo.new(tweenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Lifetime = Options.WeaponPath_Lifetime.Value,
        }):Play()
        state.trail, state.a0, state.a1 = trail, a0, a1
        state.tweenUntil = os.clock() + tweenTime
        state.cache = {}
    end
    local function step()
        if not Toggles.WeaponPath_Enabled.Value then
            if state.trail or state.handle then
                destroyTrail()
            end
            marker.Visible = false
            setStatus("Off")
            return
        end
        local sight = Library.DHSight
        local gun = sight.gun()
        if not gun then
            if state.trail or state.handle then
                destroyTrail()
            end
            marker.Visible = false
            setStatus("No gun in hand")
            return
        end
        local handle = gun.Handle
        if state.handle ~= handle then
            destroyTrail()
            state.handle = handle
        end
        local now = os.clock()
        if now >= (state.calcAt or 0) then
            state.calcAt = now + 0.15
            local world, source = sight.tip(gun)
            if world then
                state.offset = handle.CFrame:PointToObjectSpace(world)
                state.source = source
                setStatus(string.format("%s: tip from %s", gun.Name, source))
            end
        end
        if not state.offset then
            return
        end
        ensureTrail(handle)
        local trail, cache = state.trail, state.cache
        local half = Options.WeaponPath_Width.Value * 0.5
        if cache.half ~= half or cache.offset ~= state.offset then
            cache.half = half
            cache.offset = state.offset
            state.a0.Position = state.offset + Vector3.new(0, half, 0)
            state.a1.Position = state.offset - Vector3.new(0, half, 0)
        end
        local lifetime = Options.WeaponPath_Lifetime.Value
        if now >= (state.tweenUntil or 0) and trail.Lifetime ~= lifetime then
            trail.Lifetime = lifetime
        end
        local c0, c1 = Options.WeaponPath_ColorStart.Value, Options.WeaponPath_ColorEnd.Value
        local startTransparency = Options.WeaponPath_Transparency.Value / 100
        local fade, taper, glow = Toggles.WeaponPath_Fade.Value, Toggles.WeaponPath_Taper.Value, Options.WeaponPath_Glow.Value
        if cache.c0 ~= c0 or cache.c1 ~= c1 or cache.t0 ~= startTransparency or cache.fade ~= fade or cache.taper ~= taper or cache.glow ~= glow then
            cache.c0, cache.c1, cache.t0, cache.fade, cache.taper, cache.glow = c0, c1, startTransparency, fade, taper, glow
            trail.Color = ColorSequence.new(c0, c1)
            trail.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, startTransparency),
                NumberSequenceKeypoint.new(1, fade and 1 or startTransparency),
            })
            trail.WidthScale = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, taper and 0 or 1),
            })
            trail.LightEmission = glow
            trail.Enabled = true
        end
        if Toggles.WeaponPath_Marker.Value then
            local camera = Workspace.CurrentCamera
            local screen = camera and projectPoint(camera, handle.CFrame:PointToWorldSpace(state.offset))
            if screen then
                marker.Position = screen
                marker.Color = c0
                marker.Visible = true
            else
                marker.Visible = false
            end
        else
            marker.Visible = false
        end
    end
    WP.connections[#WP.connections + 1] = RunService.RenderStepped:Connect(function()
        local ok, err = pcall(step)
        if not ok and not WP.warned then
            WP.warned = true
            warn("[weaponpath] " .. tostring(err))
        end
    end)
    function WP.destroy()
        for _, connection in ipairs(WP.connections) do
            connection:Disconnect()
        end
        WP.connections = {}
        destroyTrail()
        pcall(function()
            marker:Remove()
        end)
    end
end)()
;(function()
    local UserInputService_ = game:GetService("UserInputService")
    local CH = { lines = {}, outlines = {}, kick = 0, t0 = os.clock(), connections = {} }
    Spin.crosshair = CH
    local Group = Tabs.Visuals:AddGroupbox({ Side = "Left", Name = "Crosshair", IconName = "crosshair", Collapsed = true })
    Group:AddToggle("CH_Enabled", {
        Text = "Custom Crosshair",
        Default = false,
    })
    do
        local Dep = Group:AddDependencyBox()
        Dep:AddDropdown("CH_Style", {
            Text = "Style",
            Values = { "Cross", "Radial", "Circle", "Dot", "Square", "Diamond", "Triangle", "Hexagon", "Star", "Star of David" },
            Default = "Cross",
            Multi = false,
        })
        Dep:AddDropdown("CH_Position", {
            Text = "Position",
            Values = { "Mouse", "Center" },
            Default = "Mouse",
            Multi = false,
        })
        Dep:AddSlider("CH_Size", { Compact = true, Text = "Size", Default = 10, Min = 2, Max = 60, Rounding = 0 })
        Dep:AddSlider("CH_Gap", {
            Compact = true,
            Text = "Gap",
            Default = 4,
            Min = 0,
            Max = 30,
            Rounding = 0,
        })
        Dep:AddSlider("CH_Arms", {
            Compact = true,
            Text = "Arms / Points",
            Default = 4,
            Min = 2,
            Max = 16,
            Rounding = 0,
        })
        Dep:AddSlider("CH_Thickness", {
            Compact = true,
            Text = "Thickness",
            Default = 2,
            Min = 1,
            Max = 8,
            Rounding = 1,
        })
        Dep:AddSlider("CH_Dot", {
            Compact = true,
            Text = "Center Dot",
            Default = 0,
            Min = 0,
            Max = 8,
            Rounding = 0,
        })
        Dep:AddSlider("CH_Opacity", {
            Compact = true,
            Text = "Opacity",
            Default = 1,
            Min = 0.1,
            Max = 1,
            Rounding = 2,
        })
        Dep:AddToggle("CH_Outline", { Text = "Outline", Default = true })
        Dep:AddDropdown("CH_ColorMode", {
            Text = "Color Mode",
            Values = { "Static", "Rainbow", "Fade Between Two" },
            Default = "Static",
            Multi = false,
        })
        Dep:AddLabel("Color"):AddColorPicker("CH_Color", { Default = Color3.fromRGB(255, 255, 255), Title = "Crosshair Color" })
        Dep:AddLabel("Second Color"):AddColorPicker("CH_Color2", { Default = Color3.fromRGB(150, 110, 255), Title = "Second Color" })
        Dep:AddDropdown("CH_Anim", {
            Text = "Animation",
            Values = { "Rotate", "Pulse", "Kick On Shot" },
            Default = {},
            Multi = true,
        })
        Dep:AddSlider("CH_RotSpeed", {
            Compact = true,
            Text = "Rotation Speed",
            Default = 120,
            Min = -720,
            Max = 720,
            Rounding = 0,
            Suffix = " deg/s",
        })
        Dep:AddSlider("CH_PulseSpeed", {
            Compact = true,
            Text = "Pulse Speed",
            Default = 3,
            Min = 0.5,
            Max = 12,
            Rounding = 1,
        })
        Dep:AddSlider("CH_PulseAmount", {
            Compact = true,
            Text = "Pulse Amount",
            Default = 35,
            Min = 5,
            Max = 100,
            Rounding = 0,
            Suffix = " %",
        })
        Dep:AddSlider("CH_Kick", {
            Compact = true,
            Text = "Kick Amount",
            Default = 8,
            Min = 1,
            Max = 30,
            Rounding = 0,
        })
        Dep:AddToggle("CH_Rounded", {
            Text = "Rounded Ends",
            Default = true,
        })
        Dep:AddToggle("CH_HideGame", {
            Text = "Hide Da Hood Crosshair",
            Default = true,
        })
        Dep:SetupDependencies({ { Toggles.CH_Enabled, true } })
    end
    local MAX_LINES = 40
    local MAX_JOINTS = 44
    for i = 1, MAX_LINES do
        local line = Drawing.new("Line")
        line.Visible = false
        line.ZIndex = 2
        local outline = Drawing.new("Line")
        outline.Visible = false
        outline.ZIndex = 1
        CH.lines[i], CH.outlines[i] = line, outline
    end
    local joints, jointOutlines = {}, {}
    for i = 1, MAX_JOINTS do
        local joint = Drawing.new("Circle")
        joint.Filled = true
        joint.NumSides = 20
        joint.ZIndex = 3
        joint.Visible = false
        local jointOutline = Drawing.new("Circle")
        jointOutline.Filled = true
        jointOutline.NumSides = 20
        jointOutline.ZIndex = 1
        jointOutline.Visible = false
        joints[i], jointOutlines[i] = joint, jointOutline
    end
    local ring, ringOutline = Drawing.new("Circle"), Drawing.new("Circle")
    ring.Filled, ringOutline.Filled = false, false
    ring.NumSides, ringOutline.NumSides = 64, 64
    ring.ZIndex, ringOutline.ZIndex = 2, 1
    ring.Visible, ringOutline.Visible = false, false
    local dot, dotOutline = Drawing.new("Circle"), Drawing.new("Circle")
    dot.Filled, dotOutline.Filled = true, true
    dot.NumSides, dotOutline.NumSides = 24, 24
    dot.ZIndex, dotOutline.ZIndex = 3, 2
    dot.Visible, dotOutline.Visible = false, false
    local cache = {}
    local function put(obj, prop, value)
        local c = cache[obj]
        if not c then
            c = {}
            cache[obj] = c
        end
        if c[prop] ~= value then
            c[prop] = value
            obj[prop] = value
        end
    end
    local function hideAll()
        for i = 1, MAX_LINES do
            put(CH.lines[i], "Visible", false)
            put(CH.outlines[i], "Visible", false)
        end
        for i = 1, MAX_JOINTS do
            put(joints[i], "Visible", false)
            put(jointOutlines[i], "Visible", false)
        end
        put(ring, "Visible", false)
        put(ringOutline, "Visible", false)
        put(dot, "Visible", false)
        put(dotOutline, "Visible", false)
    end
    local shooting = false
    CH.connections[#CH.connections + 1] = UserInputService_.InputBegan:Connect(function(input, processed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not processed then
            shooting = true
            local character = LocalPlayer.Character
            if character and character:FindFirstChildWhichIsA("Tool") then
                CH.kick = 1
            end
        end
    end)
    CH.connections[#CH.connections + 1] = UserInputService_.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            shooting = false
        end
    end)
    local cursorWas
    local function restoreCursor()
        if cursorWas ~= nil then
            UserInputService_.MouseIconEnabled = cursorWas
            cursorWas = nil
        end
    end
    local gameAim, aimConnection
    local function hideGameCrosshair()
        if gameAim and gameAim.Parent then
            if gameAim.Visible then
                gameAim.Visible = false
            end
            return
        end
        local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local main = gui and gui:FindFirstChild("MainScreenGui")
        gameAim = main and main:FindFirstChild("Aim")
        if not gameAim then
            return
        end
        gameAim.Visible = false
        aimConnection = gameAim:GetPropertyChangedSignal("Visible"):Connect(function()
            if gameAim and gameAim.Visible and Toggles.CH_Enabled.Value and Toggles.CH_HideGame.Value then
                gameAim.Visible = false
            end
        end)
    end
    local function restoreGameCrosshair()
        if aimConnection then
            aimConnection:Disconnect()
            aimConnection = nil
        end
        if gameAim and gameAim.Parent then
            local character = LocalPlayer.Character
            local tool = character and character:FindFirstChildOfClass("Tool")
            gameAim.Visible = tool ~= nil and tool:FindFirstChild("Ammo") ~= nil
        end
        gameAim = nil
    end
    local function rotate(vec, angle)
        local c, s = math.cos(angle), math.sin(angle)
        return Vector2.new(vec.X * c - vec.Y * s, vec.X * s + vec.Y * c)
    end
    CH.connections[#CH.connections + 1] = RunService.RenderStepped:Connect(function(dt)
        if not Toggles.CH_Enabled.Value then
            hideAll()
            restoreCursor()
            restoreGameCrosshair()
            return
        end
        local camera = Workspace.CurrentCamera
        local t = os.clock() - CH.t0
        local anim = Options.CH_Anim.Value
        local center
        if Options.CH_Position.Value == "Mouse" then
            center = UserInputService_:GetMouseLocation()
        else
            center = camera.ViewportSize / 2
        end
        if Toggles.CH_HideGame.Value then
            hideGameCrosshair()
            if cursorWas == nil then
                cursorWas = UserInputService_.MouseIconEnabled
            end
            UserInputService_.MouseIconEnabled = false
        else
            restoreGameCrosshair()
            restoreCursor()
        end
        local angle = 0
        if anim.Rotate then
            angle = math.rad(Options.CH_RotSpeed.Value) * t
        end
        local scale = 1
        if anim.Pulse then
            scale = 1 + Options.CH_PulseAmount.Value / 100 * math.sin(t * Options.CH_PulseSpeed.Value * math.pi)
        end
        if shooting and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Tool") then
            CH.kick = math.max(CH.kick, 0.6)
        end
        CH.kick = CH.kick * math.exp(-dt * 9)
        local kick = anim["Kick On Shot"] and CH.kick * Options.CH_Kick.Value or 0
        local size = Options.CH_Size.Value * scale
        local gap = Options.CH_Gap.Value * scale + kick
        local thickness = Options.CH_Thickness.Value
        local opacity = Options.CH_Opacity.Value
        local arms = Options.CH_Arms.Value
        local style = Options.CH_Style.Value
        local outlineOn = Toggles.CH_Outline.Value
        local round = Toggles.CH_Rounded.Value and opacity >= 0.99
        local color = Options.CH_Color.Value
        local mode = Options.CH_ColorMode.Value
        if mode == "Rainbow" then
            color = Color3.fromHSV((t * 0.25) % 1, 1, 1)
        elseif mode == "Fade Between Two" then
            color = Options.CH_Color.Value:Lerp(Options.CH_Color2.Value, 0.5 + 0.5 * math.sin(t * 2))
        end
        local black = Color3.new(0, 0, 0)
        local used, usedJoints = 0, 0
        local function joint(p)
            if not round then
                return
            end
            usedJoints += 1
            if usedJoints > MAX_JOINTS then
                return
            end
            local j, jo = joints[usedJoints], jointOutlines[usedJoints]
            put(j, "Position", p)
            put(j, "Radius", thickness / 2)
            put(j, "Color", color)
            put(j, "Transparency", opacity)
            put(j, "Visible", true)
            if outlineOn then
                put(jo, "Position", p)
                put(jo, "Radius", thickness / 2 + 1)
                put(jo, "Color", black)
                put(jo, "Transparency", opacity)
                put(jo, "Visible", true)
            else
                put(jo, "Visible", false)
            end
        end
        local function segment(a, b, capA, capB)
            used += 1
            if used > MAX_LINES then
                return
            end
            local line, outline = CH.lines[used], CH.outlines[used]
            put(line, "From", a)
            put(line, "To", b)
            put(line, "Color", color)
            put(line, "Thickness", thickness)
            put(line, "Transparency", opacity)
            put(line, "Visible", true)
            if outlineOn then
                local from, to = a, b
                local delta = b - a
                if not round and delta.Magnitude > 1e-3 then
                    local unit = delta.Unit
                    from, to = a - unit, b + unit
                end
                put(outline, "From", from)
                put(outline, "To", to)
                put(outline, "Color", black)
                put(outline, "Thickness", thickness + 2)
                put(outline, "Transparency", opacity)
                put(outline, "Visible", true)
            else
                put(outline, "Visible", false)
            end
            if capA ~= false then
                joint(a)
            end
            if capB ~= false then
                joint(b)
            end
        end
        local function polygon(points)
            local count = #points
            for i = 1, count do
                segment(points[i], points[i % count + 1], false, false)
            end
            for _, p in ipairs(points) do
                joint(p)
            end
        end
        local ringShown = false
        local dotSize = Options.CH_Dot.Value
        if style == "Cross" or style == "Radial" then
            local count = style == "Cross" and 4 or arms
            for i = 0, count - 1 do
                local dir = rotate(Vector2.new(0, -1), angle + i * 2 * math.pi / count)
                segment(center + dir * gap, center + dir * (gap + size))
            end
        elseif style == "Circle" then
            local radius = size + gap
            ringShown = true
            put(ring, "Position", center)
            put(ring, "Radius", radius)
            put(ring, "Color", color)
            put(ring, "Thickness", thickness)
            put(ring, "Transparency", opacity)
            put(ring, "Visible", true)
            if outlineOn then
                put(ringOutline, "Position", center)
                put(ringOutline, "Radius", radius)
                put(ringOutline, "Color", black)
                put(ringOutline, "Thickness", thickness + 2)
                put(ringOutline, "Transparency", opacity)
                put(ringOutline, "Visible", true)
            else
                put(ringOutline, "Visible", false)
            end
        elseif style == "Dot" then
            dotSize = math.max(size * 0.3, 1.5)
        elseif style == "Square" or style == "Diamond" or style == "Triangle" or style == "Hexagon" then
            local count = (style == "Triangle" and 3) or (style == "Hexagon" and 6) or 4
            local base = style == "Square" and math.rad(45) or 0
            local radius = (size + gap) * (style == "Square" and 0.9 or 1)
            local points = {}
            for i = 0, count - 1 do
                points[#points + 1] = center + rotate(Vector2.new(0, -radius), base + angle + i * 2 * math.pi / count)
            end
            polygon(points)
        elseif style == "Star" then
            local points = {}
            local n = math.max(arms, 3)
            for i = 0, n * 2 - 1 do
                local r = (i % 2 == 0) and (size + gap) or (size + gap) * 0.42
                points[#points + 1] = center + rotate(Vector2.new(0, -r), angle + i * math.pi / n)
            end
            polygon(points)
        elseif style == "Star of David" then
            local r = size + gap
            local up, down = {}, {}
            for i = 0, 2 do
                up[#up + 1] = center + rotate(Vector2.new(0, -r), angle + i * 2 * math.pi / 3)
                down[#down + 1] = center + rotate(Vector2.new(0, r), angle + i * 2 * math.pi / 3)
            end
            for i = 1, 3 do
                segment(up[i], up[i % 3 + 1], false, false)
                segment(down[i], down[i % 3 + 1], false, false)
            end
            for i = 1, 3 do
                joint(up[i])
                joint(down[i])
            end
        end
        for i = math.min(used, MAX_LINES) + 1, MAX_LINES do
            put(CH.lines[i], "Visible", false)
            put(CH.outlines[i], "Visible", false)
        end
        for i = math.min(usedJoints, MAX_JOINTS) + 1, MAX_JOINTS do
            put(joints[i], "Visible", false)
            put(jointOutlines[i], "Visible", false)
        end
        if not ringShown then
            put(ring, "Visible", false)
            put(ringOutline, "Visible", false)
        end
        if dotSize > 0 then
            put(dot, "Position", center)
            put(dot, "Radius", dotSize)
            put(dot, "Color", color)
            put(dot, "Transparency", opacity)
            put(dot, "Visible", true)
            if outlineOn then
                put(dotOutline, "Position", center)
                put(dotOutline, "Radius", dotSize + 1.5)
                put(dotOutline, "Color", black)
                put(dotOutline, "Transparency", opacity)
                put(dotOutline, "Visible", true)
            else
                put(dotOutline, "Visible", false)
            end
        else
            put(dot, "Visible", false)
            put(dotOutline, "Visible", false)
        end
    end)
    function CH.destroy()
        for _, connection in ipairs(CH.connections) do
            connection:Disconnect()
        end
        CH.connections = {}
        restoreCursor()
        restoreGameCrosshair()
        for i = 1, MAX_LINES do
            pcall(function()
                CH.lines[i]:Remove()
                CH.outlines[i]:Remove()
            end)
        end
        for i = 1, MAX_JOINTS do
            pcall(function()
                joints[i]:Remove()
                jointOutlines[i]:Remove()
            end)
        end
        for _, d in ipairs({ ring, ringOutline, dot, dotOutline }) do
            pcall(function()
                d:Remove()
            end)
        end
    end
end)()
;(function()
    local HC = { connections = {}, active = {}, extra = {} }
    Spin.hitchams = HC
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    local Group = Tabs.Visuals:AddGroupbox({ Side = "Right", Name = "Hit Chams", IconName = "scan", Collapsed = true })
    Group:AddToggle("HitCham_Enabled", {
        Text = "Hit Chams",
        Default = false,
    })
    Group:AddDropdown("HitCham_Style", {
        Values = { "Fade", "Shrink", "Expand", "Rise", "Dissolve" },
        Default = "Fade",
        Text = "Animation",
    })
    Group:AddDropdown("HitCham_Material", {
        Values = { "ForceField", "Neon", "Glass", "SmoothPlastic" },
        Default = "ForceField",
        Text = "Material",
    })
    Group:AddLabel("Color"):AddColorPicker("HitCham_Color", {
        Default = Color3.fromRGB(120, 170, 255),
        Title = "Hit Cham Color",
    })
    Group:AddSlider("HitCham_Duration", {
        Compact = true,
        Text = "Duration",
        Default = 1.2,
        Min = 0.3,
        Max = 3,
        Rounding = 1,
        Suffix = " s",
    })
    Group:AddSlider("HitCham_Opacity", {
        Compact = true,
        Text = "Opacity",
        Default = 70,
        Min = 10,
        Max = 100,
        Rounding = 0,
        Suffix = "%",
    })
    Group:AddToggle("HitCham_Outline", {
        Text = "Outline",
        Default = true,
    })
    Group:AddToggle("HitCham_Wall", {
        Text = "Through Walls",
        Default = true,
    })
    local MAX_ACTIVE = 8
    local MAX_OUTLINES = 3
    local PER_TARGET_GAP = 0.22
    local drops = {}
    local last = {}
    local lastSpawn = {}
    local shotAt = nil
    local ammoSeen = {}
    local hitMarkerAt = nil
    local pollAt = 0
    local function candidates()
        local list = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                list[#list + 1] = { key = player, character = player.Character }
            end
        end
        for _, model in ipairs(HC.extra) do
            list[#list + 1] = { key = model, character = model }
        end
        return list
    end
    local function poll(now)
        local character = LocalPlayer.Character
        if character then
            local tool = character:FindFirstChildOfClass("Tool")
            local ammo = tool and tool:FindFirstChild("Ammo")
            if ammo then
                local before = ammoSeen[tool]
                if before and ammo.Value < before then
                    shotAt = now
                end
                ammoSeen[tool] = ammo.Value
            end
            if getFlag(character, "Attacking") == true or getFlag(character, "GunFiring") == true then
                shotAt = now
            end
        end
        for _, entry in ipairs(candidates()) do
            local humanoid = getHumanoid(entry.character)
            if humanoid then
                local health = humanoid.Health
                local armor = getArmor(entry.character)
                local before = last[entry.key]
                if before and (health < before[1] - 0.01 or armor < before[2] - 0.01) then
                    drops[entry.key] = now
                end
                last[entry.key] = { health, armor }
            end
        end
    end
    local SKIP = { HumanoidRootPart = true }
    local function snapshot(character, cfg)
        local root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
            or character:FindFirstChild("Head") or character:FindFirstChildWhichIsA("BasePart", true)
        if not root then
            return nil
        end
        local model = Instance.new("Model")
        model.Name = "DHHitCham"
        local parts = {}
        local minY, maxY = math.huge, -math.huge
        for _, inst in ipairs(character:GetDescendants()) do
            if #parts >= 48 then
                break
            end
            if inst:IsA("BasePart") and not SKIP[inst.Name] and inst.Transparency < 0.95 and not inst:FindFirstAncestorOfClass("Tool") then
                local ok, copy = pcall(function()
                    return inst:Clone()
                end)
                if ok and copy then
                    for _, child in ipairs(copy:GetChildren()) do
                        if not child:IsA("DataModelMesh") then
                            child:Destroy()
                        end
                    end
                    copy.Anchored = true
                    copy.CanCollide = false
                    copy.CanQuery = false
                    copy.CanTouch = false
                    copy.CastShadow = false
                    copy.Massless = true
                    copy.Material = cfg.material
                    copy.Color = cfg.color
                    copy.Transparency = 1
                    if copy:IsA("MeshPart") then
                        pcall(function()
                            copy.TextureID = ""
                        end)
                    end
                    copy.Parent = model
                    local cf = inst.CFrame
                    parts[#parts + 1] = { part = copy, cframe = cf, size = inst.Size }
                    minY = math.min(minY, cf.Y)
                    maxY = math.max(maxY, cf.Y)
                end
            end
        end
        if #parts == 0 then
            model:Destroy()
            return nil
        end
        local span = math.max(maxY - minY, 0.1)
        for _, item in ipairs(parts) do
            item.rel = (item.cframe.Y - minY) / span
        end
        return model, parts, root.Position
    end
    local function ease(t)
        return 1 - (1 - t) ^ 3
    end
    local function destroyCham(cham)
        pcall(function()
            cham.model:Destroy()
        end)
        pcall(function()
            if cham.highlight then
                cham.highlight:Destroy()
            end
        end)
    end
    local function spawn(entry, now)
        local cfg = {
            material = Enum.Material[Options.HitCham_Material.Value] or Enum.Material.ForceField,
            color = Options.HitCham_Color.Value,
        }
        local model, parts, center = snapshot(entry.character, cfg)
        if not model then
            return
        end
        local camera = Workspace.CurrentCamera
        model.Parent = camera
        local highlight
        if Toggles.HitCham_Outline.Value then
            highlight = Instance.new("Highlight")
            highlight.Adornee = model
            highlight.FillTransparency = 1
            highlight.OutlineColor = cfg.color
            highlight.OutlineTransparency = 1
            highlight.DepthMode = Toggles.HitCham_Wall.Value and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
            highlight.Parent = camera
        end
        HC.active[#HC.active + 1] = {
            model = model,
            parts = parts,
            center = center,
            highlight = highlight,
            born = now,
            duration = Options.HitCham_Duration.Value,
            style = Options.HitCham_Style.Value,
            startTransparency = 1 - Options.HitCham_Opacity.Value / 100,
        }
        while #HC.active > MAX_ACTIVE do
            destroyCham(table.remove(HC.active, 1))
        end
        local outlines = 0
        for index = #HC.active, 1, -1 do
            local cham = HC.active[index]
            if cham.highlight then
                outlines += 1
                if outlines > MAX_OUTLINES then
                    pcall(function()
                        cham.highlight:Destroy()
                    end)
                    cham.highlight = nil
                end
            end
        end
    end
    local function animate(now)
        for index = #HC.active, 1, -1 do
            local cham = HC.active[index]
            local t = (now - cham.born) / cham.duration
            if t >= 1 or not cham.model.Parent then
                destroyCham(cham)
                table.remove(HC.active, index)
            else
                local style = cham.style
                local start = cham.startTransparency
                local fade = start + (1 - start) * (t * t)
                local scale, lift = 1, 0
                if style == "Shrink" then
                    scale = 1 - 0.55 * ease(t)
                elseif style == "Expand" then
                    scale = 1 + 0.4 * ease(t)
                elseif style == "Rise" then
                    lift = 3.5 * ease(t)
                elseif style == "Dissolve" then
                    lift = 0.8 * ease(t)
                end
                local center = cham.center
                for _, item in ipairs(cham.parts) do
                    local part = item.part
                    local transparency = fade
                    if style == "Dissolve" then
                        local delay = (1 - item.rel) * 0.4
                        local progress = math.clamp((t - delay) / (1 - delay), 0, 1)
                        transparency = start + (1 - start) * progress * progress
                    end
                    part.Transparency = transparency
                    if scale ~= 1 or lift ~= 0 then
                        local base = item.cframe
                        local position = center + (base.Position - center) * scale + Vector3.new(0, lift, 0)
                        part.CFrame = CFrame.new(position) * base.Rotation
                        if scale ~= 1 then
                            part.Size = item.size * scale
                        end
                    elseif part.CFrame ~= item.cframe then
                        part.CFrame = item.cframe
                    end
                end
                if cham.highlight then
                    cham.highlight.OutlineTransparency = math.clamp(fade + 0.1, 0, 1)
                end
            end
        end
    end
    local function crosshairAngle(position)
        local camera = Workspace.CurrentCamera
        local look = camera.CFrame.LookVector
        local toTarget = position - camera.CFrame.Position
        local along = toTarget:Dot(look)
        if along <= 0 then
            return math.huge
        end
        return (toTarget - look * along).Magnitude / along
    end
    local function resolve(now)
        local mine = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local best, bestAngle
        for _, entry in ipairs(candidates()) do
            local key = entry.key
            local dropAt = drops[key]
            if dropAt and dropAt > 0 then
                local shot = shotAt and math.abs(dropAt - shotAt) < 0.6
                local marked = hitMarkerAt and math.abs(dropAt - hitMarkerAt) < 0.6
                local root = entry.character:FindFirstChild("HumanoidRootPart") or entry.character:FindFirstChild("Head")
                if (shot or marked) and root and mine and (root.Position - mine.Position).Magnitude < 800 then
                    local angle = crosshairAngle(root.Position)
                    if not bestAngle or angle < bestAngle then
                        best, bestAngle = entry, angle
                    end
                elseif now - dropAt > 0.8 then
                    drops[key] = -1
                end
            end
        end
        if best then
            drops[best.key] = -1
            if now - (lastSpawn[best.key] or 0) >= PER_TARGET_GAP then
                lastSpawn[best.key] = now
                spawn(best, now)
            end
        end
    end
    local mainEvent = ReplicatedStorage_ and ReplicatedStorage_:FindFirstChild("MainEvent")
    if mainEvent then
        HC.connections[#HC.connections + 1] = mainEvent.OnClientEvent:Connect(function(name)
            if name == "HitMarker" and Toggles.HitCham_Enabled.Value then
                hitMarkerAt = os.clock()
            end
        end)
    end
    HC.connections[#HC.connections + 1] = RunService.RenderStepped:Connect(function()
        local now = os.clock()
        if Toggles.HitCham_Enabled.Value then
            if now >= pollAt then
                pollAt = now + 0.03
                poll(now)
            end
            resolve(now)
        end
        if #HC.active > 0 then
            animate(now)
        end
    end)
    function HC.spawnFor(character)
        spawn({ key = character, character = character }, os.clock())
    end
    function HC.destroy()
        for _, connection in ipairs(HC.connections) do
            connection:Disconnect()
        end
        HC.connections = {}
        for _, cham in ipairs(HC.active) do
            destroyCham(cham)
        end
        HC.active = {}
    end
end)()
;(function()
    local DM = { connections = {}, watched = {}, active = {}, free = {}, stacks = {}, pending = {}, shown = 0 }
    Spin.damagemarker = DM
    genv.DHDamageMarker = DM
    local MAX_LABELS = 40
    local MAX_LIVE = 2.5
    local POP_TIME = 0.14
    local MIN_SHOWN = 0.5
    local Group = Tabs.Visuals:AddGroupbox({ Side = "Left", Name = "Damage Marker", IconName = "hash", Collapsed = true })
    Group:AddToggle("DamageMarker_Enabled", {
        Text = "Damage Marker",
        Default = false,
    })
    local Dep = Group:AddDependencyBox()
    Dep:AddDropdown("DamageMarker_Mode", {
        Values = { "Stack", "Separate" },
        Default = "Stack",
        Text = "Mode",
    })
    Dep:AddSlider("DamageMarker_Window", {
        Compact = true,
        Text = "Stack Window",
        Default = 0.7,
        Min = 0.2,
        Max = 2,
        Rounding = 1,
        Suffix = " s",
    })
    Dep:AddDropdown("DamageMarker_Style", {
        Values = { "Rise", "Arc", "Pop", "Static" },
        Default = "Rise",
        Text = "Animation",
    })
    Dep:AddDropdown("DamageMarker_Anchor", {
        Values = { "Head", "Chest", "Feet" },
        Default = "Head",
        Text = "Anchor",
    })
    Dep:AddSlider("DamageMarker_Side", {
        Compact = true,
        Text = "Side Offset",
        Default = 2,
        Min = -8,
        Max = 8,
        Rounding = 1,
        Suffix = " studs",
    })
    Dep:AddSlider("DamageMarker_Height", {
        Compact = true,
        Text = "Height Offset",
        Default = 0.5,
        Min = -4,
        Max = 8,
        Rounding = 1,
        Suffix = " studs",
    })
    Dep:AddSlider("DamageMarker_Size", {
        Compact = true,
        Text = "Text Size",
        Default = 22,
        Min = 12,
        Max = 48,
        Rounding = 0,
        Suffix = " px",
    })
    Dep:AddToggle("DamageMarker_Distance", {
        Text = "Scale With Distance",
        Default = true,
    })
    Dep:AddSlider("DamageMarker_Duration", {
        Compact = true,
        Text = "Duration",
        Default = 1,
        Min = 0.3,
        Max = 3,
        Rounding = 1,
        Suffix = " s",
    })
    Dep:AddSlider("DamageMarker_Spread", {
        Compact = true,
        Text = "Spread",
        Default = 28,
        Min = 0,
        Max = 80,
        Rounding = 0,
        Suffix = " px",
    })
    Dep:AddLabel("Color"):AddColorPicker("DamageMarker_Color", {
        Default = Color3.fromRGB(255, 222, 89),
        Title = "Damage Color",
    })
    Dep:AddLabel("Armor Color"):AddColorPicker("DamageMarker_ArmorColor", {
        Default = Color3.fromRGB(90, 170, 255),
        Title = "Armor Damage Color",
    })
    Dep:AddToggle("DamageMarker_ByDamage", {
        Text = "Color By Damage",
        Default = true,
    })
    Dep:AddLabel("High Damage Color"):AddColorPicker("DamageMarker_HighColor", {
        Default = Color3.fromRGB(255, 70, 70),
        Title = "High Damage Color",
    })
    Dep:AddSlider("DamageMarker_HighAt", {
        Compact = true,
        Text = "High Damage At",
        Default = 40,
        Min = 10,
        Max = 100,
        Rounding = 0,
    })
    Dep:AddToggle("DamageMarker_Outline", {
        Text = "Outline",
        Default = true,
    })
    Dep:AddDropdown("DamageMarker_Font", {
        Values = { "GothamBold", "GothamBlack", "SourceSansBold", "Code", "Arcade", "FredokaOne", "Bangers", "LuckiestGuy" },
        Default = "GothamBold",
        Text = "Font",
    })
    Dep:AddSlider("DamageMarker_Decimals", {
        Compact = true,
        Text = "Decimals",
        Default = 0,
        Min = 0,
        Max = 1,
        Rounding = 0,
    })
    Dep:AddToggle("DamageMarker_Minus", {
        Text = "Minus Sign",
        Default = false,
    })
    Dep:AddButton({
        Text = "Preview",
        Func = function()
            DM.preview()
        end,
    })
    Dep:SetupDependencies({ { Toggles.DamageMarker_Enabled, true } })
    local gui = Instance.new("ScreenGui")
    gui.Name = "DHDamageMarker"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 90
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okParent = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not okParent or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    DM.gui = gui
    local function takeLabel()
        local item = table.remove(DM.free)
        if not item then
            local label = Instance.new("TextLabel")
            label.AnchorPoint = Vector2.new(0.5, 0.5)
            label.BackgroundTransparency = 1
            label.BorderSizePixel = 0
            label.Size = UDim2.fromOffset(320, 120)
            label.TextWrapped = false
            label.TextStrokeTransparency = 1
            label.Visible = false
            label.Parent = gui
            local stroke = Instance.new("UIStroke")
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
            stroke.Color = Color3.new(0, 0, 0)
            stroke.Parent = label
            item = { label = label, stroke = stroke, text = nil, font = nil }
        end
        return item
    end
    local function giveBack(rec)
        local item = rec.item
        if item then
            item.label.Visible = false
            DM.free[#DM.free + 1] = item
            rec.item = nil
        end
        if DM.stacks[rec.key] == rec then
            DM.stacks[rec.key] = nil
        end
    end
    local function amountText(amount)
        local text
        if Options.DamageMarker_Decimals.Value >= 1 then
            text = (string.format("%.1f", amount):gsub("%.0$", ""))
        else
            text = tostring(math.max(1, math.floor(amount + 0.5)))
        end
        if Toggles.DamageMarker_Minus.Value then
            text = "-" .. text
        end
        return text
    end
    local function colorFor(rec)
        if rec.health <= 0.001 then
            return Options.DamageMarker_ArmorColor.Value
        end
        local low = Options.DamageMarker_Color.Value
        if Toggles.DamageMarker_ByDamage.Value then
            local k = math.clamp((rec.health + rec.armor) / math.max(1, Options.DamageMarker_HighAt.Value), 0, 1)
            return low:Lerp(Options.DamageMarker_HighColor.Value, k)
        end
        return low
    end
    local function spawnRecord(key, model, pos, health, armor, now, stack)
        while #DM.active >= MAX_LABELS do
            giveBack(table.remove(DM.active, 1))
        end
        local spread = stack and 0 or Options.DamageMarker_Spread.Value
        local style = Options.DamageMarker_Style.Value
        local rec = {
            key = key,
            model = model,
            pos = pos,
            anchor = Options.DamageMarker_Anchor.Value,
            health = health,
            armor = armor,
            hits = 1,
            born = now,
            lastHit = now,
            popAt = now,
            phase = stack and "live" or "fade",
            fadeAt = now,
            duration = Options.DamageMarker_Duration.Value,
            style = style,
            pop = style == "Pop" and 0.8 or 0.4,
            dir = math.random() < 0.5 and -1 or 1,
            sx = spread > 0 and (math.random() * 2 - 1) * spread or 0,
            sy = spread > 0 and (math.random() * 2 - 1) * spread * 0.35 or 0,
            item = takeLabel(),
        }
        rec.text = amountText(health + armor)
        rec.color = colorFor(rec)
        DM.active[#DM.active + 1] = rec
        if stack then
            DM.stacks[key] = rec
        end
        DM.shown += 1
        return rec
    end
    local function register(key, model, pos, health, armor, now)
        if health + armor < MIN_SHOWN then
            return
        end
        if Options.DamageMarker_Mode.Value == "Stack" then
            local rec = DM.stacks[key]
            if rec and rec.phase == "live" and now - rec.lastHit <= Options.DamageMarker_Window.Value then
                rec.health += health
                rec.armor += armor
                rec.hits += 1
                rec.lastHit, rec.popAt = now, now
                rec.text = amountText(rec.health + rec.armor)
                rec.color = colorFor(rec)
                return
            end
            spawnRecord(key, model, pos, health, armor, now, true)
        else
            spawnRecord(key, model, pos, health, armor, now, false)
        end
    end
    DM.register = register
    local function ease(t)
        return 1 - (1 - t) ^ 3
    end
    local function anchorPosition(rec)
        local model = rec.model
        if model then
            local part = rec.part
            if not part or not part.Parent then
                if rec.anchor == "Head" then
                    part = model:FindFirstChild("Head")
                elseif rec.anchor == "Chest" then
                    part = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
                end
                part = part or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
                rec.part = part
            end
            if part then
                local pos = part.Position
                if rec.anchor == "Feet" then
                    pos -= Vector3.new(0, 3, 0)
                end
                rec.pos = pos
            end
        end
        return rec.pos
    end
    local function render(now)
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        local size = Options.DamageMarker_Size.Value
        local height = Options.DamageMarker_Height.Value
        local side = Options.DamageMarker_Side.Value
        local window = Options.DamageMarker_Window.Value
        local byDistance = Toggles.DamageMarker_Distance.Value
        local outline = Toggles.DamageMarker_Outline.Value
        local fontName = Options.DamageMarker_Font.Value
        local font = Enum.Font[fontName] or Enum.Font.GothamBold
        local right = camera.CFrame.RightVector
        local cameraPosition = camera.CFrame.Position
        for index = #DM.active, 1, -1 do
            local rec = DM.active[index]
            if rec.phase == "live" and (now - rec.lastHit > window or now - rec.born > MAX_LIVE) then
                rec.phase, rec.fadeAt = "fade", now
                if DM.stacks[rec.key] == rec then
                    DM.stacks[rec.key] = nil
                end
            end
            local t = rec.phase == "fade" and (now - rec.fadeAt) / rec.duration or 0
            local item = rec.item
            if t >= 1 or not item then
                table.remove(DM.active, index)
                giveBack(rec)
            else
                local world = anchorPosition(rec)
                local label = item.label
                if not world then
                    label.Visible = false
                else
                    world = world + Vector3.new(0, height, 0) + right * side
                    local screen, onScreen = camera:WorldToViewportPoint(world)
                    if not onScreen or screen.Z <= 0 then
                        label.Visible = false
                    else
                        local scale = 1
                        if byDistance then
                            scale = math.clamp(32 / math.max((world - cameraPosition).Magnitude, 1), 0.5, 1.5)
                        end
                        local popT = (now - rec.popAt) / POP_TIME
                        local pop = popT < 1 and (1 + rec.pop * (1 - popT) ^ 2) or 1
                        local px = size * scale
                        local dx, dy = rec.sx, rec.sy
                        if rec.style == "Rise" then
                            dy -= px * 2.8 * ease(t)
                        elseif rec.style == "Arc" then
                            dx += rec.dir * px * 2.2 * ease(t)
                            dy += -px * 2.5 * math.sin(t * math.pi * 0.5) + px * 1.2 * t * t
                        elseif rec.style == "Pop" then
                            dy -= px * 0.8 * ease(t)
                        end
                        local shownSize = math.clamp(math.floor(px * pop + 0.5), 8, 100)
                        local fade = t * t
                        if item.text ~= rec.text then
                            item.text = rec.text
                            label.Text = rec.text
                        end
                        if item.font ~= font then
                            item.font = font
                            label.Font = font
                        end
                        label.TextSize = shownSize
                        label.TextColor3 = rec.color
                        label.TextTransparency = fade
                        label.Position = UDim2.fromOffset(screen.X + dx, screen.Y + dy)
                        item.stroke.Enabled = outline
                        item.stroke.Transparency = fade
                        item.stroke.Thickness = math.max(1, shownSize / 12)
                        label.Visible = true
                    end
                end
            end
        end
    end
    local function isMine(value)
        if value == nil then
            return false
        end
        local character = LocalPlayer.Character
        return value == LocalPlayer or (character ~= nil and value == character)
    end
    local function addDrop(model, health, armor)
        local p = DM.pending[model]
        if not p then
            p = { health = 0, armor = 0 }
            DM.pending[model] = p
        end
        p.health += health
        p.armor += armor
    end
    local function release(model)
        local entry = DM.watched[model]
        if type(entry) == "table" then
            for _, connection in ipairs(entry) do
                connection:Disconnect()
            end
        end
        DM.watched[model] = nil
        DM.pending[model] = nil
    end
    local function watch(model)
        if DM.watched[model] or model == LocalPlayer.Character then
            return
        end
        local conns = {}
        DM.watched[model] = conns
        local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 5)
        local effects = model:FindFirstChild("BodyEffects") or model:WaitForChild("BodyEffects", 5)
        local damager = effects and effects:WaitForChild("LastDamager", 5)
        if not humanoid or not damager or DM.watched[model] ~= conns then
            if DM.watched[model] == conns then
                DM.watched[model] = nil
            end
            return
        end
        local armorValue = effects:FindFirstChild("Armor")
        local lastHealth = humanoid.Health
        local lastArmor = armorValue and tonumber(armorValue.Value) or 0
        local function claim(health, armor)
            if Toggles.DamageMarker_Enabled.Value and model ~= LocalPlayer.Character and isMine(damager.Value) then
                addDrop(model, health, armor)
            end
        end
        conns[#conns + 1] = humanoid.HealthChanged:Connect(function(health)
            local drop = lastHealth - health
            lastHealth = health
            if drop > 0.01 then
                claim(drop, 0)
            end
        end)
        if armorValue then
            conns[#conns + 1] = armorValue:GetPropertyChangedSignal("Value"):Connect(function()
                local value = tonumber(armorValue.Value) or 0
                local drop = lastArmor - value
                lastArmor = value
                if drop > 0.01 then
                    claim(0, drop)
                end
            end)
        end
        conns[#conns + 1] = model.AncestryChanged:Connect(function()
            if not model:IsDescendantOf(game) then
                release(model)
            end
        end)
    end
    DM.watch = watch
    local function hookPlayer(player)
        if player == LocalPlayer then
            return
        end
        DM.connections[#DM.connections + 1] = player.CharacterAdded:Connect(function(character)
            task.spawn(watch, character)
        end)
        if player.Character then
            task.spawn(watch, player.Character)
        end
    end
    local playersFolder = Workspace:FindFirstChild("Players")
    if playersFolder then
        for _, model in ipairs(playersFolder:GetChildren()) do
            task.spawn(watch, model)
        end
        DM.connections[#DM.connections + 1] = playersFolder.ChildAdded:Connect(function(model)
            task.spawn(watch, model)
        end)
    end
    for _, player in ipairs(Players:GetPlayers()) do
        hookPlayer(player)
    end
    DM.connections[#DM.connections + 1] = Players.PlayerAdded:Connect(hookPlayer)
    DM.connections[#DM.connections + 1] = RunService.RenderStepped:Connect(function()
        local now = os.clock()
        if next(DM.pending) ~= nil then
            for model, p in pairs(DM.pending) do
                DM.pending[model] = nil
                register(model, model, nil, p.health, p.armor, now)
            end
        end
        if #DM.active > 0 then
            render(now)
        end
    end)
    function DM.preview()
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        local look = camera.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
        local pos = camera.CFrame.Position + flat * 16
        DM.previewId = (DM.previewId or 0) + 1
        local id = DM.previewId
        task.spawn(function()
            local function hit(health, armor)
                if DM.previewId == id then
                    register("preview", nil, pos, health, armor, os.clock())
                end
            end
            for _ = 1, 10 do
                hit(9 + math.random() * 3, 0)
                task.wait(0.07)
            end
            task.wait(Options.DamageMarker_Window.Value + 0.5)
            hit(48, 0)
            task.wait(Options.DamageMarker_Window.Value + 0.5)
            hit(0, 22)
            task.wait(Options.DamageMarker_Window.Value + 0.5)
            hit(14, 16)
        end)
    end
    function DM.destroy()
        for _, connection in ipairs(DM.connections) do
            connection:Disconnect()
        end
        DM.connections = {}
        for model in pairs(DM.watched) do
            release(model)
        end
        DM.previewId = (DM.previewId or 0) + 1
        DM.active, DM.free, DM.stacks, DM.pending = {}, {}, {}, {}
        if genv.DHDamageMarker == DM then
            genv.DHDamageMarker = nil
        end
        pcall(function()
            gui:Destroy()
        end)
    end
end)()
;(function()
    local PV = { connections = {} }
    Spin.espPreview = PV
    local W, H = 300, 336
    local sample = { name = "Player", weapon = "LMG", health = 72, armor = 90, fire = 0, respect = 1200 }
    local gui = Instance.new("ScreenGui")
    gui.Name = "DHEspPreview"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 250
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = false
    local okParent = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not okParent or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    PV.gui = gui
    local window = Instance.new("Frame")
    window.Name = "Window"
    window.AnchorPoint = Vector2.new(1, 0.5)
    window.Position = UDim2.new(1, -24, 0.5, 0)
    window.Size = UDim2.fromOffset(W + 12, H + 47)
    window.BorderSizePixel = 0
    window.Parent = gui
    Instance.new("UICorner", window).CornerRadius = UDim.new(0, 4)
    local windowStroke = Instance.new("UIStroke", window)
    windowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local title = Instance.new("TextLabel")
    title.Active = true
    title.Size = UDim2.new(1, 0, 0, 34)
    title.BackgroundTransparency = 1
    title.BorderSizePixel = 0
    title.TextSize = 12
    title.Text = "ESP Preview"
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = window
    local titlePad = Instance.new("UIPadding", title)
    titlePad.PaddingLeft = UDim.new(0, 62)
    local titleLogo = Instance.new("ImageLabel")
    titleLogo.BackgroundTransparency = 1
    titleLogo.Position = UDim2.fromOffset(-54, 3)
    titleLogo.Size = UDim2.fromOffset(47, 28)
    titleLogo.ScaleType = Enum.ScaleType.Fit
    titleLogo.Parent = title
    local titleLine = Instance.new("Frame")
    titleLine.BorderSizePixel = 0
    titleLine.Position = UDim2.fromOffset(0, 34)
    titleLine.Size = UDim2.new(1, 0, 0, 1)
    titleLine.Parent = window
    local area = Instance.new("Frame")
    area.Position = UDim2.fromOffset(6, 41)
    area.Size = UDim2.fromOffset(W, H)
    area.BorderSizePixel = 0
    area.ClipsDescendants = true
    area.Parent = window
    Instance.new("UICorner", area).CornerRadius = UDim.new(0, 4)
    local areaStroke = Instance.new("UIStroke", area)
    areaStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local function styleWindow()
        local scheme = Library.Scheme
        window.BackgroundColor3 = scheme.BackgroundColor
        windowStroke.Color = scheme.OutlineColor
        titleLine.BackgroundColor3 = scheme.OutlineColor
        area.BackgroundColor3 = scheme.MainColor
        areaStroke.Color = scheme.OutlineColor
        title.FontFace = scheme.Font
        title.TextColor3 = scheme.FontColor
        title.TextTransparency = 0.5
        PV.note.FontFace = scheme.Font
        PV.note.TextColor3 = scheme.FontColor
        PV.note.TextTransparency = 0.5
        if titleLogo.Image == "" then
            local ok, asset = pcall(getcustomasset, "astral_dahood_logo_small.png")
            titleLogo.Image = ok and asset or ""
        end
    end
    local note = Instance.new("TextLabel")
    note.AnchorPoint = Vector2.new(0, 1)
    note.Position = UDim2.new(0, 6, 1, -3)
    note.Size = UDim2.new(1, -12, 0, 14)
    note.BackgroundTransparency = 1
    note.Font = Enum.Font.Gotham
    note.TextSize = 11
    note.TextXAlignment = Enum.TextXAlignment.Left
    note.TextColor3 = Color3.fromRGB(150, 150, 160)
    note.ZIndex = 5000
    note.Text = ""
    note.Parent = area
    PV.note = note
    do
        local dragging, startMouse, startPos
        PV.connections[#PV.connections + 1] = title.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                startMouse = input.Position
                startPos = window.Position
            end
        end)
        PV.connections[#PV.connections + 1] = UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - startMouse
                window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        PV.connections[#PV.connections + 1] = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
    end
    local frames, labels = {}, {}
    local usedFrames, usedLabels = 0, 0
    local function newFrame()
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.Parent = area
        local corner = Instance.new("UICorner")
        corner.Parent = f
        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = f
        return { frame = f, corner = corner, stroke = stroke }
    end
    local function rect(x, y, w, h, color, opacity, outline, round)
        usedFrames += 1
        local item = frames[usedFrames]
        if not item then
            item = newFrame()
            frames[usedFrames] = item
        end
        local f = item.frame
        f.Visible = true
        f.ZIndex = usedFrames
        f.AnchorPoint = Vector2.zero
        f.Rotation = 0
        f.Position = UDim2.fromOffset(x, y)
        f.Size = UDim2.fromOffset(math.max(w, 0), math.max(h, 0))
        item.corner.CornerRadius = round and UDim.new(0.5, 0) or UDim.new(0, 0)
        if outline then
            f.BackgroundTransparency = 1
            item.stroke.Enabled = true
            item.stroke.Color = color
            item.stroke.Thickness = outline
            item.stroke.Transparency = 1 - opacity
        else
            f.BackgroundColor3 = color
            f.BackgroundTransparency = 1 - opacity
            item.stroke.Enabled = false
        end
    end
    local function line(x1, y1, x2, y2, thickness, color, opacity)
        usedFrames += 1
        local item = frames[usedFrames]
        if not item then
            item = newFrame()
            frames[usedFrames] = item
        end
        local f = item.frame
        local dx, dy = x2 - x1, y2 - y1
        f.Visible = true
        f.ZIndex = usedFrames
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
        f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), thickness)
        f.Rotation = math.deg(math.atan2(dy, dx))
        item.corner.CornerRadius = UDim.new(0, 0)
        item.stroke.Enabled = false
        f.BackgroundColor3 = color
        f.BackgroundTransparency = 1 - opacity
    end
    local function text(place, size, cfg, transparency)
        usedLabels += 1
        local label = labels[usedLabels]
        if not label then
            label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.BorderSizePixel = 0
            label.TextWrapped = false
            label.TextYAlignment = Enum.TextYAlignment.Top
            label.Parent = area
            labels[usedLabels] = label
        end
        label.Visible = true
        label.ZIndex = 3000 + usedLabels
        label.Font = cfg.infoFontEnum
        label.TextSize = size
        label.Size = UDim2.fromOffset(240, size + 2)
        label.Text = place.line.text
        label.TextColor3 = place.line.color
        label.TextTransparency = transparency
        label.TextStrokeColor3 = ESP_BLACK
        label.TextStrokeTransparency = cfg.infoOutline and math.clamp(transparency + 0.4, 0, 1) or 1
        label.AnchorPoint = Vector2.new(place.anchorX, 0)
        label.TextXAlignment = place.align
        label.Position = UDim2.fromOffset(place.x, place.y)
    end
    local function hideUnused()
        for i = usedFrames + 1, #frames do
            frames[i].frame.Visible = false
        end
        for i = usedLabels + 1, #labels do
            labels[i].Visible = false
        end
    end
    local BOX = { x = 62, y = 66, w = 96, h = 210 }
    local JOINTS = {
        Head = { 48, 22 }, Neck = { 48, 42 }, Pelvis = { 48, 112 },
        LeftUpperArm = { 28, 52 }, LeftLowerArm = { 20, 82 }, LeftHand = { 16, 108 },
        RightUpperArm = { 68, 52 }, RightLowerArm = { 76, 82 }, RightHand = { 80, 108 },
        LeftUpperLeg = { 40, 124 }, LeftLowerLeg = { 38, 166 }, LeftFoot = { 36, 205 },
        RightUpperLeg = { 56, 124 }, RightLowerLeg = { 58, 166 }, RightFoot = { 60, 205 },
    }
    local LIMBS = {
        { "Neck", "Pelvis", 30 }, { "Neck", "LeftUpperArm", 9 }, { "LeftUpperArm", "LeftLowerArm", 9 },
        { "LeftLowerArm", "LeftHand", 9 }, { "Neck", "RightUpperArm", 9 }, { "RightUpperArm", "RightLowerArm", 9 },
        { "RightLowerArm", "RightHand", 9 }, { "Pelvis", "LeftUpperLeg", 12 }, { "LeftUpperLeg", "LeftLowerLeg", 11 },
        { "LeftLowerLeg", "LeftFoot", 10 }, { "Pelvis", "RightUpperLeg", 12 }, { "RightUpperLeg", "RightLowerLeg", 11 },
        { "RightLowerLeg", "RightFoot", 10 },
    }
    local BODY_COLOR = Color3.fromRGB(88, 92, 104)
    local function jointPoint(name)
        local j = JOINTS[name]
        return BOX.x + j[1], BOX.y + j[2]
    end
    local function bar(bar_, fraction, extents, fade, key)
        fraction = math.clamp(fraction, 0, 1)
        local side, w = bar_.side, bar_.width
        local ext = extents[side] or 0
        local x, y, bw, bh
        if side == "Left" then
            bw, bh = w, BOX.h
            x, y = BOX.x - 3 - ext - w, BOX.y
        elseif side == "Right" then
            bw, bh = w, BOX.h
            x, y = BOX.x + BOX.w + 3 + ext, BOX.y
        elseif side == "Top" then
            bw, bh = BOX.w, w
            x, y = BOX.x, BOX.y - 3 - ext - w
        else
            bw, bh = BOX.w, w
            x, y = BOX.x, BOX.y + BOX.h + 3 + ext
        end
        extents[side] = ext + w + 3
        local alpha = drawAlpha(bar_.transparency) * fade
        local color = bar_.full
        if bar_.gradient then
            color = bar_.low:Lerp(bar_.full, fraction)
        end
        rect(x, y, bw, bh, ESP_BLACK, alpha * 0.55)
        if fraction > 0 then
            if side == "Left" or side == "Right" then
                local fh = math.max(1, math.floor(bh * fraction + 0.5))
                rect(x, y + bh - fh, bw, fh, color, alpha)
            else
                local fw = math.max(1, math.floor(bw * fraction + 0.5))
                rect(x, y, fw, bh, color, alpha)
            end
        end
        if bar_.outline then
            rect(x - 1, y - 1, bw + 2, bh + 2, ESP_BLACK, alpha, 1)
        end
        return color
    end
    local sizeMemory
    local function render()
        local cfg = readEspConfig()
        local distance = 60
        usedFrames, usedLabels = 0, 0
        local fade = 1
        if cfg.distFade and cfg.maxDistance > cfg.fadeStart and distance > cfg.fadeStart then
            local t = math.clamp((distance - cfg.fadeStart) / (cfg.maxDistance - cfg.fadeStart), 0, 1)
            t = t * t * (3 - 2 * t)
            fade *= 1 - t * (1 - cfg.fadeMinOpacity)
        end
        local outOfRange = distance > cfg.maxDistance
        if outOfRange then
            fade = 0
        end
        local tint = cfg.visCheck and cfg.visColor or nil
        if fade > 0.02 then
            for _, limb in ipairs(LIMBS) do
                local x1, y1 = jointPoint(limb[1])
                local x2, y2 = jointPoint(limb[2])
                line(x1, y1, x2, y2, limb[3], BODY_COLOR, fade)
            end
            local hx, hy = jointPoint("Head")
            rect(hx - 14, hy - 14, 28, 28, BODY_COLOR, fade, nil, true)
            if cfg.tracer then
                local ox, oy = W * 0.5, H - 2
                if cfg.tracerOrigin == "Top" then
                    oy = 0
                elseif cfg.tracerOrigin == "Center" then
                    oy = H * 0.5
                end
                local tx, ty = BOX.x + BOX.w * 0.5, BOX.y + BOX.h * 0.5
                if cfg.tracerTarget == "Head" then
                    tx, ty = jointPoint("Head")
                elseif cfg.tracerTarget == "Feet" then
                    ty = BOX.y + BOX.h
                end
                line(ox, oy, tx, ty, cfg.tracerThickness, tint or cfg.tracerColor, drawAlpha(cfg.tracerTransparency) * fade)
            end
            if cfg.skeleton then
                local color = tint or cfg.skeletonColor
                local alpha = drawAlpha(cfg.skeletonTransparency) * fade
                for _, pair in ipairs(ESP_SKELETON_LINES) do
                    if JOINTS[pair[1]] and JOINTS[pair[2]] then
                        local x1, y1 = jointPoint(pair[1])
                        local x2, y2 = jointPoint(pair[2])
                        line(x1, y1, x2, y2, cfg.skeletonThickness, color, alpha)
                    end
                end
            end
            if cfg.box2d then
                local color = tint or cfg.box2dColor
                local alpha = drawAlpha(cfg.box2dTransparency) * fade
                local t = cfg.box2dThickness
                if cfg.box2dFill then
                    rect(BOX.x, BOX.y, BOX.w, BOX.h, cfg.box2dFillColor, drawAlpha(cfg.box2dFillTransparency) * fade)
                end
                if cfg.box2dStyle == "Corners" then
                    local lx = math.max(2, BOX.w * cfg.box2dCorner / 100)
                    local ly = math.max(2, BOX.h * cfg.box2dCorner / 100)
                    local x0, y0, x1, y1 = BOX.x, BOX.y, BOX.x + BOX.w, BOX.y + BOX.h
                    local segs = {
                        { x0, y0, x0 + lx, y0 }, { x0, y0, x0, y0 + ly }, { x1, y0, x1 - lx, y0 }, { x1, y0, x1, y0 + ly },
                        { x0, y1, x0 + lx, y1 }, { x0, y1, x0, y1 - ly }, { x1, y1, x1 - lx, y1 }, { x1, y1, x1, y1 - ly },
                    }
                    if cfg.box2dOutline then
                        for _, sg in ipairs(segs) do
                            line(sg[1], sg[2], sg[3], sg[4], t + 2, ESP_BLACK, alpha)
                        end
                    end
                    for _, sg in ipairs(segs) do
                        line(sg[1], sg[2], sg[3], sg[4], t, color, alpha)
                    end
                else
                    if cfg.box2dOutline then
                        rect(BOX.x - 1, BOX.y - 1, BOX.w + 2, BOX.h + 2, ESP_BLACK, alpha, t + 2)
                    end
                    rect(BOX.x, BOX.y, BOX.w, BOX.h, color, alpha, t)
                end
            end
            local extents = {}
            local healthFraction = sample.health / 100
            local armorMax = cfg.armor.max
            local healthColor, armorColor
            if cfg.health.enabled then
                healthColor = bar(cfg.health, healthFraction, extents, fade)
            end
            if cfg.armor.enabled and not (cfg.armor.hideEmpty and sample.armor <= 0) then
                armorColor = bar(cfg.armor, sample.armor / armorMax, extents, fade)
            end
            if cfg.armor.enabled and cfg.armor.showFire and sample.fire > 0 then
                bar(cfg.fire, sample.fire / 200, extents, fade)
            end
            if cfg.anyInfo then
                local lines = {}
                if cfg.infoName then
                    lines[#lines + 1] = { slot = "name", text = sample.name, color = cfg.infoColor }
                end
                if cfg.infoWeapon then
                    lines[#lines + 1] = { slot = "weapon", text = sample.weapon, color = cfg.infoColor }
                end
                if cfg.infoHealth then
                    local color = cfg.infoColorize and cfg.health.low:Lerp(cfg.health.full, healthFraction) or cfg.infoColor
                    lines[#lines + 1] = { slot = "health", text = "HP " .. sample.health, color = color }
                end
                if cfg.infoArmor then
                    local color = cfg.infoColorize and cfg.armor.low:Lerp(cfg.armor.full, math.clamp(sample.armor / armorMax, 0, 1)) or cfg.infoColor
                    lines[#lines + 1] = { slot = "armor", text = "AP " .. sample.armor, color = color }
                end
                if cfg.infoDistance then
                    lines[#lines + 1] = { slot = "distance", text = math.floor(distance + 0.5) .. " studs", color = cfg.infoColor }
                end
                if cfg.infoRespect then
                    lines[#lines + 1] = { slot = "respect", text = "Respect " .. sample.respect, color = cfg.infoColor }
                end
                local rectInfo = { x = BOX.x, y = BOX.y, w = BOX.w, h = BOX.h }
                local size = INFO_AUTO_SLOT.size(cfg, distance, sizeMemory)
                sizeMemory = size
                PV.out = PV.out or {}
                PV.slots = PV.slots or { Top = {}, Bottom = {}, Right = {} }
                local count = INFO_AUTO_SLOT.layout(PV.out, PV.slots, rectInfo, lines, extents, cfg, size)
                local transparency = 1 - (1 - math.clamp(cfg.infoTransparency / 100, 0, 1)) * fade
                for i = 1, count do
                    text(PV.out[i], size, cfg, transparency)
                end
            end
        end
        local notes = {}
        if not Toggles.ESP_Enabled.Value then
            notes[#notes + 1] = "ESP is off"
        end
        if outOfRange then
            notes[#notes + 1] = "beyond Max Distance"
        end
        if cfg.box3d or cfg.highlight or cfg.path then
            notes[#notes + 1] = "3D box, highlight and path are not previewed"
        end
        note.Text = table.concat(notes, " | ")
        hideUnused()
    end
    local nextRender = 0
    PV.connections[#PV.connections + 1] = RunService.Heartbeat:Connect(function()
        local show = Toggles.ESP_Preview.Value == true and Library.Toggled == true
        if gui.Enabled ~= show then
            gui.Enabled = show
        end
        if not show then
            return
        end
        local now = os.clock()
        if now < nextRender then
            return
        end
        nextRender = now + 0.1
        pcall(styleWindow)
        local ok, err = pcall(render)
        if not ok and not PV.warned then
            PV.warned = true
            warn("[esp preview] " .. tostring(err))
        end
    end)
    function PV.destroy()
        for _, connection in ipairs(PV.connections) do
            connection:Disconnect()
        end
        PV.connections = {}
        pcall(function()
            gui:Destroy()
        end)
    end
end)()
;(function()
    local GX = { connections = {} }
    Spin.graphics = GX
    local Group = Tabs.World:AddGroupbox({ Side = "Right", Name = "Graphics", IconName = "gauge", Collapsed = true })
    Group:AddToggle("Gfx_Textures", {
        Text = "Delete Textures",
        Default = false,
    })
    Group:AddToggle("Gfx_Decals", {
        Text = "Delete Decals",
        Default = false,
    })
    Group:AddToggle("Gfx_Props", {
        Text = "Delete Props",
        Default = false,
    })
    Group:AddDropdown("Gfx_Particles", {
        Values = { "All", "Low", "No" },
        Default = "All",
        Multi = false,
        Text = "Particles",
    })
    Group:AddToggle("Gfx_Plastic", {
        Text = "Plastic Material Parts",
        Default = false,
    })
    Group:AddDivider()
    Group:AddToggle("Gfx_FarCull", {
        Text = "Hide Far Details",
        Default = false,
    })
    local FarDep = Group:AddDependencyBox()
    FarDep:AddSlider("Gfx_FarDistance", {
        Text = "Detail Distance",
        Default = 500,
        Min = 150,
        Max = 1500,
        Rounding = 0,
        Suffix = " studs",
    })
    FarDep:AddDropdown("Gfx_FarKinds", {
        Values = { "Small Parts", "Decals", "Particles" },
        Default = { "Small Parts", "Decals" },
        Multi = true,
        Text = "Hide Far",
    })
    FarDep:SetupDependencies({ { Toggles.Gfx_FarCull, true } })
    local StatusLabel = Group:AddLabel("Graphics: nothing changed")
    local weak = { __mode = "k" }
    local saved = {
        material = {},
        meshTexture = {},
        particle = {},
        textures = {},
        decals = {},
        props = {},
    }
    local count = { material = 0, mesh = 0, particle = 0, textures = 0, decals = 0, props = 0 }
    local cfg = { textures = false, decals = false, props = false, particles = "All", plastic = false }
    GX.cfg = cfg
    local scan = nil
    local characterModels = setmetatable({}, weak)
    local partClass = {}
    local nextProps = 0
    local function inCharacter(inst)
        local model = inst:FindFirstAncestorOfClass("Model")
        if not model then
            return false
        end
        local known = characterModels[model]
        if known == nil then
            known = model:FindFirstChildOfClass("Humanoid") ~= nil
            characterModels[model] = known
        end
        return known
    end
    local function isPart(inst)
        local className = inst.ClassName
        local known = partClass[className]
        if known == nil then
            known = inst:IsA("BasePart") and className ~= "Terrain"
            partClass[className] = known
        end
        return known
    end
    local EMITTERS = { ParticleEmitter = true, Smoke = true, Fire = true, Sparkles = true, Trail = true, Beam = true }
    local function removeInst(inst, bucket)
        if bucket[inst] == nil then
            bucket[inst] = inst.Parent or false
            inst.Parent = nil
        end
    end
    local function applyParticle(inst, mode)
        local original = saved.particle[inst]
        if mode == "All" then
            return
        end
        if not original then
            original = {}
            saved.particle[inst] = original
            count.particle += 1
            local className = inst.ClassName
            if className == "ParticleEmitter" then
                original.Rate = inst.Rate
                original.Lifetime = inst.Lifetime
            elseif className == "Trail" then
                original.Lifetime = inst.Lifetime
            end
            original.Enabled = inst.Enabled
        end
        local className = inst.ClassName
        if mode == "No" then
            if inst.Enabled then
                inst.Enabled = false
            end
            if className == "ParticleEmitter" then
                inst.Rate = 0
                inst.Lifetime = NumberRange.new(0, 0)
            end
        else
            if className == "ParticleEmitter" then
                local rate = math.max(original.Rate * 0.25, original.Rate > 0 and 1 or 0)
                if inst.Rate ~= rate then
                    inst.Rate = rate
                end
            elseif className == "Trail" then
                local lifetime = original.Lifetime * 0.5
                if inst.Lifetime ~= lifetime then
                    inst.Lifetime = lifetime
                end
            elseif inst.Enabled and (className == "Fire" or className == "Smoke" or className == "Sparkles") then
                inst.Enabled = false
            end
        end
    end
    local function restoreParticle(inst, original)
        pcall(function()
            if original.Rate ~= nil then
                inst.Rate = original.Rate
            end
            if original.Lifetime ~= nil then
                inst.Lifetime = original.Lifetime
            end
            inst.Enabled = original.Enabled
        end)
    end
    local function apply(inst)
        local className = inst.ClassName
        if EMITTERS[className] then
            if cfg.particles ~= "All" then
                applyParticle(inst, cfg.particles)
            end
            return
        end
        if className == "Decal" then
            if cfg.decals and not inCharacter(inst) then
                removeInst(inst, saved.decals)
                count.decals += 1
            end
            return
        end
        if className == "Texture" or className == "SurfaceAppearance" then
            if cfg.textures and not inCharacter(inst) then
                removeInst(inst, saved.textures)
                count.textures += 1
            end
            return
        end
        if className == "SpecialMesh" then
            if cfg.textures and inst.TextureId ~= "" and not saved.meshTexture[inst] and not inCharacter(inst) then
                saved.meshTexture[inst] = { prop = "TextureId", value = inst.TextureId }
                count.mesh += 1
                inst.TextureId = ""
            end
            return
        end
        if not isPart(inst) then
            return
        end
        local skip = false
        if cfg.plastic or cfg.textures then
            skip = inCharacter(inst)
        end
        if skip then
            return
        end
        if cfg.plastic and inst.Material ~= Enum.Material.Plastic and saved.material[inst] == nil then
            saved.material[inst] = inst.Material
            count.material += 1
            inst.Material = Enum.Material.Plastic
        end
        if cfg.textures and className == "MeshPart" and inst.TextureID ~= "" and not saved.meshTexture[inst] then
            saved.meshTexture[inst] = { prop = "TextureID", value = inst.TextureID }
            count.mesh += 1
            inst.TextureID = ""
        end
    end
    local function restoreBucket(bucket, counter)
        for inst, parent in pairs(bucket) do
            if parent then
                pcall(function()
                    inst.Parent = parent
                end)
            end
            bucket[inst] = nil
        end
        count[counter] = 0
    end
    local function restoreMaterials()
        for part, material in pairs(saved.material) do
            if part.Parent then
                pcall(function()
                    part.Material = material
                end)
            end
            saved.material[part] = nil
        end
        count.material = 0
    end
    local function restoreMeshTextures()
        for inst, original in pairs(saved.meshTexture) do
            pcall(function()
                inst[original.prop] = original.value
            end)
            saved.meshTexture[inst] = nil
        end
        count.mesh = 0
    end
    local function restoreParticles()
        for inst, original in pairs(saved.particle) do
            restoreParticle(inst, original)
            saved.particle[inst] = nil
        end
        count.particle = 0
    end
    local PROP_WORDS = {
        "tree", "bush", "trash", "grave", "bench", "picnic", "chair", "couch", "gnome", "spray",
        "cracks", "poop", "tire", "cinder", "box", "light", "props", "photo", "swing", "slide",
        "fridge", "oven", "sign", "billboard", "poster", "radioactive", "graffiti",
    }
    local function isProp(inst)
        local name = string.lower(inst.Name)
        local matched = false
        for _, word in ipairs(PROP_WORDS) do
            if string.find(name, word, 1, true) then
                matched = true
                break
            end
        end
        if not matched then
            return false
        end
        if inst:IsA("Seat") or inst:IsA("VehicleSeat") or inst:IsA("ClickDetector") then
            return false
        end
        if inst:FindFirstChildWhichIsA("ClickDetector", true) or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
            or inst:FindFirstChildWhichIsA("Seat", true) or inst:FindFirstChildWhichIsA("Humanoid", true)
        then
            return false
        end
        return true
    end
    local function propsPass()
        local map = Workspace:FindFirstChild("MAP")
        if not map then
            return
        end
        local containers = { map, map:FindFirstChild("Map") }
        for _, container in ipairs(containers) do
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Model") or child:IsA("BasePart") or child:IsA("Folder") then
                    if saved.props[child] == nil and isProp(child) then
                        removeInst(child, saved.props)
                        count.props += 1
                    end
                end
            end
        end
    end
    local function startScan()
        scan = { list = Workspace:GetDescendants(), index = 1 }
    end
    local function readConfig()
        return {
            textures = Toggles.Gfx_Textures.Value,
            decals = Toggles.Gfx_Decals.Value,
            props = Toggles.Gfx_Props.Value,
            particles = Options.Gfx_Particles.Value,
            plastic = Toggles.Gfx_Plastic.Value,
        }
    end
    local function anyOn(c)
        return c.textures or c.decals or c.props or c.particles ~= "All" or c.plastic
    end
    local dirty = true
    local function refresh()
        local new = readConfig()
        local old = {}
        for key, value in pairs(cfg) do
            old[key] = value
        end
        for key, value in pairs(new) do
            cfg[key] = value
        end
        if not new.props and old.props then
            restoreBucket(saved.props, "props")
        end
        if not new.textures and old.textures then
            restoreBucket(saved.textures, "textures")
            restoreMeshTextures()
        end
        if not new.decals and old.decals then
            restoreBucket(saved.decals, "decals")
        end
        if new.particles ~= old.particles and old.particles ~= "All" then
            restoreParticles()
        end
        if not new.plastic and old.plastic then
            restoreMaterials()
        end
        if anyOn(cfg) then
            if cfg.props then
                propsPass()
            end
            startScan()
        else
            scan = nil
        end
    end
    local function onConfigChanged()
        dirty = true
    end
    for _, name in ipairs({ "Gfx_Textures", "Gfx_Decals", "Gfx_Props", "Gfx_Plastic" }) do
        Toggles[name]:OnChanged(onConfigChanged)
    end
    Options.Gfx_Particles:OnChanged(onConfigChanged)
    local FAR = {
        list = {},
        known = {},
        hidden = {},
        hiddenCount = 0,
        index = 1,
        on = false,
        scan = nil,
    }
    local FAR_VOLUME = 1000
    local FAR_BUDGET = 0.0008
    local HYSTERESIS = 25
    local function farKinds()
        local selected = Options.Gfx_FarKinds.Value
        return selected["Small Parts"] == true, selected["Decals"] == true, selected["Particles"] == true
    end
    local function farShow(inst, kind)
        if kind == "emitter" then
            pcall(function()
                inst.Enabled = true
            end)
        else
            pcall(function()
                inst.LocalTransparencyModifier = 0
            end)
        end
        FAR.hidden[inst] = nil
        FAR.hiddenCount -= 1
    end
    local function farHide(inst, kind)
        if kind == "emitter" then
            if not inst.Enabled then
                return
            end
            inst.Enabled = false
        else
            if inst.LocalTransparencyModifier ~= 0 then
                return
            end
            inst.LocalTransparencyModifier = 1
        end
        FAR.hidden[inst] = kind
        FAR.hiddenCount += 1
    end
    local function farShowAll()
        for inst, kind in pairs(FAR.hidden) do
            farShow(inst, kind)
        end
        FAR.hidden = {}
        FAR.hiddenCount = 0
    end
    local function farRegister(inst)
        if FAR.known[inst] then
            return
        end
        local kind, holder
        if isPart(inst) then
            local size = inst.Size
            if size.X * size.Y * size.Z >= FAR_VOLUME or inst.Transparency >= 1 then
                return
            end
            kind, holder = "part", inst
        elseif inst:IsA("Decal") then
            local parent = inst.Parent
            if not (parent and isPart(parent)) then
                return
            end
            kind, holder = "decal", parent
        elseif inst.ClassName == "ParticleEmitter" then
            local parent = inst.Parent
            if parent and parent:IsA("Attachment") then
                parent = parent.Parent
            end
            if not (parent and isPart(parent)) then
                return
            end
            kind, holder = "emitter", parent
        else
            return
        end
        if inCharacter(inst) or inst:FindFirstAncestorOfClass("Tool") then
            return
        end
        FAR.known[inst] = true
        local entry = { inst, kind, holder.Anchored and holder.Position or nil, holder }
        FAR.list[#FAR.list + 1] = entry
    end
    local function farStart()
        FAR.on = true
        FAR.scan = { list = Workspace:GetDescendants(), index = 1 }
    end
    local function farStop()
        FAR.on = false
        FAR.scan = nil
        farShowAll()
        FAR.list, FAR.known, FAR.index = {}, {}, 1
    end
    local function farStep(now)
        local enabled = Toggles.Gfx_FarCull.Value
        if enabled ~= FAR.on then
            if enabled then
                farStart()
            else
                farStop()
            end
        end
        if not FAR.on then
            return
        end
        local frameEnd = now + FAR_BUDGET
        local scanState = FAR.scan
        if scanState then
            local list, index = scanState.list, scanState.index
            local total = #list
            while index <= total do
                local inst = list[index]
                index += 1
                if inst.Parent then
                    pcall(farRegister, inst)
                end
                if index % 256 == 0 and os.clock() >= frameEnd then
                    break
                end
            end
            scanState.index = index
            if index > total then
                FAR.scan = nil
            end
            frameEnd = os.clock() + FAR_BUDGET
        end
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        local eye = camera.CFrame.Position
        local far = Options.Gfx_FarDistance.Value
        local near = far - HYSTERESIS
        local wantParts, wantDecals, wantEmitters = farKinds()
        local list = FAR.list
        local count = #list
        if count == 0 then
            return
        end
        local index = FAR.index
        local done = 0
        while done < count do
            if index > count then
                index = 1
            end
            local entry = list[index]
            local inst, kind = entry[1], entry[2]
            if inst.Parent == nil then
                if FAR.hidden[inst] then
                    FAR.hidden[inst] = nil
                    FAR.hiddenCount -= 1
                end
                FAR.known[inst] = nil
                list[index] = list[count]
                list[count] = nil
                count -= 1
                if count == 0 then
                    break
                end
            else
                local wanted = (kind == "part" and wantParts) or (kind == "decal" and wantDecals) or (kind == "emitter" and wantEmitters)
                local pos = entry[3] or entry[4].Position
                local distance = (pos - eye).Magnitude
                local isHidden = FAR.hidden[inst] ~= nil
                if isHidden then
                    if not wanted or distance < near then
                        farShow(inst, kind)
                    end
                elseif wanted and distance > far then
                    pcall(farHide, inst, kind)
                end
                index += 1
            end
            done += 1
            if done % 128 == 0 and os.clock() >= frameEnd then
                break
            end
        end
        FAR.index = index
    end
    GX.far = FAR
    GX.connections[#GX.connections + 1] = Workspace.DescendantAdded:Connect(function(inst)
        if FAR.on and not FAR.scan then
            pcall(farRegister, inst)
        end
        if scan or anyOn(cfg) then
            local ok = pcall(apply, inst)
            if not ok then
                return
            end
        end
    end)
    local statusAt = 0
    local function updateStatus(now)
        if now < statusAt then
            return
        end
        statusAt = now + 0.5
        local parts = {}
        local function add(label, value)
            if value > 0 then
                parts[#parts + 1] = label .. " " .. value
            end
        end
        add("plastic", count.material)
        add("textures", count.textures + count.mesh)
        add("decals", count.decals)
        add("props", count.props)
        add("particles", count.particle)
        add("far hidden", FAR.hiddenCount)
        local text = #parts > 0 and ("Changed: " .. table.concat(parts, ", ")) or "Graphics: nothing changed"
        if scan or FAR.scan then
            text ..= " (working...)"
        end
        StatusLabel:SetText(text)
    end
    local BUDGET = 0.0015
    GX.connections[#GX.connections + 1] = RunService.Heartbeat:Connect(function()
        local now = os.clock()
        local frameEnd = now + BUDGET
        if dirty then
            dirty = false
            local ok, err = pcall(refresh)
            if not ok then
                warn("[graphics] " .. tostring(err))
            end
        end
        if scan then
            local list = scan.list
            local total = #list
            local index = scan.index
            while index <= total do
                local inst = list[index]
                index += 1
                if inst.Parent then
                    pcall(apply, inst)
                end
                if index % 64 == 0 and os.clock() >= frameEnd then
                    break
                end
            end
            scan.index = index
            if index > total then
                scan = nil
            end
        elseif cfg.props and now >= nextProps then
            nextProps = now + 5
            pcall(propsPass)
        end
        local okFar, errFar = pcall(farStep, now)
        if not okFar and not GX.farWarned then
            GX.farWarned = true
            warn("[graphics] far details: " .. tostring(errFar))
        end
        updateStatus(now)
    end)
    function GX.destroy()
        for _, connection in ipairs(GX.connections) do
            connection:Disconnect()
        end
        GX.connections = {}
        scan = nil
        pcall(farStop)
        pcall(restoreMaterials)
        pcall(restoreMeshTextures)
        pcall(restoreParticles)
        pcall(restoreBucket, saved.textures, "textures")
        pcall(restoreBucket, saved.decals, "decals")
        pcall(restoreBucket, saved.props, "props")
    end
end)()
local RENDER_NAME = "DHCamLock"
local frameGuard = { warned = {} }
function frameGuard.run(name, fn, arg)
    local ok, err = pcall(fn, arg)
    if not ok and not frameGuard.warned[name] then
        frameGuard.warned[name] = true
        warn("[astral dahood] " .. name .. " failed: " .. tostring(err))
    end
end
local function onRenderStep(dt)
    local now = os.clock()
    local run = frameGuard.run
    run("screenFov", updateScreenFov)
    run("autoEquip", updateAutoEquip)
    run("silentAim", updateSilentAim)
    run("triggerbot", updateTriggerbot, now)
    updateSilentVisuals()
    run("fovCircle", updateFovCircle, dt)
    run("movement", updateMovement, dt)
    run("natural", updateNatural, dt)
    run("fly", updateFly, dt)
    run("miscMovement", updateMiscMovement, dt)
    run("hop", miscMove.hop, dt)
    run("spin", Spin.update, dt)
    run("jitter", Spin.jitterUpdate, dt)
    run("anim", Spin.animUpdate, dt)
    run("lighting", updateLighting)
    run("colorCorrection", updateColorCorrection)
    run("weaponVisuals", updateWeaponVisuals, now)
    run("characterVisuals", updateCharacterVisuals, now)
    run("camLock", updateCamLock, dt)
end
RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Camera.Value + 1, onRenderStep)
local function teardown()
    pcall(function()
        Library.DHWatermark.destroy()
    end)
    pcall(function()
        genv.DHErrorReport.destroy()
    end)
    pcall(function()
        RunService:UnbindFromRenderStep(RENDER_NAME)
    end)
    pcall(function()
        RunService:UnbindFromRenderStep(SCREEN_RENDER_NAME)
    end)
    pcall(function()
        local camera = Workspace.CurrentCamera
        if camera then
            if screenState.appliedFov ~= nil and screenState.baseFov then
                camera.FieldOfView = screenState.baseFov
            end
            if screenState.originalFov ~= nil then
                camera.FieldOfView = screenState.originalFov
            end
        end
    end)
    for _, line in ipairs(fovLines) do
        pcall(function()
            line:Remove()
        end)
    end
    fovLines = {}
    for _, triangle in ipairs(fovFill) do
        pcall(function()
            triangle:Remove()
        end)
    end
    fovFill = {}
    fovRotation = 0
    silentState.enabled = false
    silentState.currentTarget = nil
    local shared = genv.DHSilentAimShared
    if shared then
        shared.silentState = { enabled = false, currentTarget = nil, gaveUp = false, nextAcquire = 0 }
        shared.fightTarget = nil
    end
    pcall(removeSilentHooks)
    pcall(silentVisuals.destroy)
    destroyAllEsp()
    stopFly()
    if Spin.tracers.destroy then
        Spin.tracers.destroy()
    end
    if Spin.sounds and Spin.sounds.destroy then
        Spin.sounds.destroy()
    end
    if Spin.antirage and Spin.antirage.destroy then
        Spin.antirage.destroy()
    end
    if Spin.shop and Spin.shop.destroy then
        Spin.shop.destroy()
    end
    if Spin.sky and Spin.sky.destroy then
        Spin.sky.destroy()
    end
    if Spin.screenfx and Spin.screenfx.destroy then
        Spin.screenfx.destroy()
    end
    if Spin.rage and Spin.rage.destroy then
        Spin.rage.destroy()
    end
    if Spin.mods and Spin.mods.destroy then
        Spin.mods.destroy()
    end
    if Spin.farm and Spin.farm.destroy then
        Spin.farm.destroy()
    end
    if Spin.noclip and Spin.noclip.destroy then
        Spin.noclip.destroy()
    end
    if Spin.misc and Spin.misc.destroy then
        Spin.misc.destroy()
    end
    if Spin.desync and Spin.desync.destroy then
        Spin.desync.destroy()
    end
    if Spin.crosshair and Spin.crosshair.destroy then
        Spin.crosshair.destroy()
    end
    if Spin.multiequip and Spin.multiequip.destroy then
        Spin.multiequip.destroy()
    end
    if Spin.animations and Spin.animations.destroy then
        Spin.animations.destroy()
    end
    if Library.DHAutoEquip and Library.DHAutoEquip.destroy then
        Library.DHAutoEquip.destroy()
    end
    if Spin.weaponpath and Spin.weaponpath.destroy then
        Spin.weaponpath.destroy()
    end
    if Spin.graphics and Spin.graphics.destroy then
        Spin.graphics.destroy()
    end
    if Spin.killaura and Spin.killaura.destroy then
        Spin.killaura.destroy()
    end
    if Spin.hitchams and Spin.hitchams.destroy then
        Spin.hitchams.destroy()
    end
    if Spin.damagemarker and Spin.damagemarker.destroy then
        Spin.damagemarker.destroy()
    end
    if Spin.espPreview and Spin.espPreview.destroy then
        Spin.espPreview.destroy()
    end
    if Spin.target and Spin.target.destroy then
        Spin.target.destroy()
    end
    Spin.replicate.destroy()
    Spin.release()
    Spin.jitterRelease()
    Spin.animRelease()
    pcall(function()
        miscMove.jumpConnection:Disconnect()
    end)
    pcall(function()
        local humanoid = getHumanoid(LocalPlayer.Character)
        if humanoid and miscMove.jumpOriginal ~= nil and humanoid.JumpPower > 0 then
            humanoid.JumpPower = miscMove.jumpOriginal
        end
    end)
    releaseMovement()
    restoreLighting()
    destroyColorEffect()
    restoreWeaponVisuals()
    restoreCharacterVisuals()
    pcall(function()
        Library:Unload()
    end)
    if genv.DHCamLockTeardown == teardown then
        genv.DHCamLockTeardown = nil
    end
end
genv.DHCamLockTeardown = teardown
Library:OnUnload(teardown)
