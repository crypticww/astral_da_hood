local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local REPO = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"

local genv = getgenv()

if genv.DHCamLockTeardown then
    pcall(genv.DHCamLockTeardown)
end

local Library = loadstring(game:HttpGet(REPO .. "Library.lua"))()

Library.DHKeyHeld = function(picker)
    if picker.Mode == "Hold" and (picker.Value == "MB2" or picker.Value == "MB3") then
        local UIS = game:GetService("UserInputService")
        local button = picker.Value == "MB2" and Enum.UserInputType.MouseButton2 or Enum.UserInputType.MouseButton3
        return UIS:IsMouseButtonPressed(button) and not UIS:GetFocusedTextBox()
    end
    return picker:GetState()
end
local ThemeManager = loadstring(game:HttpGet(REPO .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(REPO .. "addons/SaveManager.lua"))()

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
    Visuals = Window:AddTab("Visuals", "paintbrush"),
    Sound = Window:AddTab("Sound", "volume-2"),
    ["Shop / TP"] = Window:AddTab("Shop / TP", "shopping-cart"),
    World = Window:AddTab("World", "globe"),
    ["UI Settings"] = Window:AddTab("UI Settings", "settings"),
}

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
    })

    Dep:AddToggle("SilentAim_Dot", {
        Text = "Target Dot",
        Default = true,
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

WeaponGroup:AddToggle("Weapon_Replicated", {
    Text = "Self (Replicated)",
    Default = false,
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

CharacterGroup:AddToggle("Character_SelfReplicated", {
    Text = "Self (Replicated)",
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
        Default = { "Spin-Bot", "Jitter", "Animations" },
        Multi = true,
        Text = "Used By",
    })

    Dep:AddLabel({ Text = "More customization is available in Visuals -> Character (Self = real character, Self (Replicated) = duplicate)", DoesWrap = true })

    Dep:AddDivider("Real Character Marker")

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

MenuGroup:AddToggle("ShowCustomCursor", {
    Text = "Custom Cursor",
    Default = false,
    Callback = function(value)
        Library.ShowCustomCursor = value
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

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("astral-dahood")
SaveManager:SetFolder("astral-dahood")
SaveManager:BuildConfigSection(Tabs["UI Settings"])
ThemeManager:ApplyToTab(Tabs["UI Settings"])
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

local function tryAutoEquip()
    local character = LocalPlayer.Character
    local humanoid = getHumanoid(character)
    if not humanoid or humanoid.Health <= 0 or humanoid.PlatformStand then
        return
    end
    if isKnocked(character) or isDead(character) then
        return
    end
    if hasWeaponEquipped() then
        return
    end

    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not backpack then
        return
    end

    local chosen
    local chosenPriority
    for _, tool in ipairs(backpack:GetChildren()) do
        if isWeaponTool(tool) then

            local priority = tool:FindFirstChild("Ammo") and 1 or 2
            if not chosenPriority or priority < chosenPriority then
                chosen, chosenPriority = tool, priority
            end
        end
    end

    if chosen then
        pcall(function()
            humanoid:EquipTool(chosen)
        end)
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

local function isVisible(character, position)
    local camera = Workspace.CurrentCamera
    if not camera then
        return true
    end

    local filter = {}
    if LocalPlayer.Character then
        table.insert(filter, LocalPlayer.Character)
    end
    if character and character ~= LocalPlayer.Character then
        table.insert(filter, character)
    end
    rayParams.FilterDescendantsInstances = filter

    local origin = camera.CFrame.Position
    local direction = position - origin
    if direction.Magnitude < 1e-3 then
        return true
    end

    local result = Workspace:Raycast(origin, direction, rayParams)
    if not result then
        return true
    end
    if result.Instance.Transparency >= 0.95 then
        return true
    end
    return false
end

local function isWithinFov(position)
    local camera = Workspace.CurrentCamera
    if not camera then
        return true
    end

    local fov = Options.CamLock_FOV.Value
    if fov >= 180 then
        return true
    end

    local toTarget = position - camera.CFrame.Position
    if toTarget.Magnitude < 1e-3 then
        return true
    end

    local angle = math.deg(math.acos(math.clamp(camera.CFrame.LookVector:Dot(toTarget.Unit), -1, 1)))
    return angle <= fov * 0.5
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

local function acquireSilentTarget()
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
                local ok = isWithinFov(part.Position)
                if ok and Toggles.SilentAim_KnockedCheck.Value and isKnocked(character) then
                    ok = false
                end
                if ok and Toggles.SilentAim_WallCheck.Value and not isVisible(character, part.Position) then
                    ok = false
                end

                if ok then
                    local score
                    if mouseMode and ray then
                        score = distanceToRay(ray, part.Position)
                    else
                        score = (part.Position - origin).Magnitude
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
        return false
    end
    local character = target.Parent
    if not character or not target.Parent then
        return false
    end
    local humanoid = getHumanoid(character)
    if not humanoid then
        return false
    end
    if isDead(character) then
        local player = Players:GetPlayerFromCharacter(character)
        if player then
            excluded[player] = character
        end
        return false
    end
    if Toggles.SilentAim_KnockedCheck.Value and isKnocked(character) then
        return false
    end
    if Toggles.SilentAim_WallCheck.Value and not isVisible(character, target.Position) then
        return false
    end
    return true
end

local function updateSilentAim()
    if not silentAimAllowed() then
        silentState.enabled = false
        silentState.currentTarget = nil
        silentState.gaveUp = false
        return
    end

    if not silentState.enabled then
        silentState.enabled = true
        silentState.currentTarget = nil
        silentState.gaveUp = false
        silentState.nextAcquire = 0
    end

    if silentState.currentTarget and not validateSilentTarget() then
        silentState.currentTarget = nil
        if not Toggles.SilentAim_AutoRelock.Value and not isSilentAlways() then
            silentState.gaveUp = true
        end
    end

    if not silentState.gaveUp then
        local now = os.clock()

        local permanentRecheck = isSilentAlways()
        if (permanentRecheck or not silentState.currentTarget) and now >= silentState.nextAcquire then
            silentState.nextAcquire = now + 0.1
            local target = acquireSilentTarget()
            if target then
                silentState.currentTarget = target
            elseif permanentRecheck then
                silentState.currentTarget = nil
            end
        end
    end
end

local function getDirection(origin, position)
    return (position - origin).Unit * 1000
end

local function installSilentHooks()
    local hookmetamethodFn = genv.hookmetamethod or hookmetamethod
    local getnamecallmethodFn = genv.getnamecallmethod or getnamecallmethod
    local checkcallerFn = genv.checkcaller or checkcaller
    if not hookmetamethodFn or not getnamecallmethodFn or not checkcallerFn then
        warn("[astral dahood] executor is missing hookmetamethod/getnamecallmethod/checkcaller - silent aim disabled")
        return
    end

    local HOOK_VERSION = 16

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
            if s and s.enabled and s.currentTarget and not checkcallerFn() then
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
                if s and s.enabled and s.currentTarget then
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

    genv.DHSilentAimShared = shared
end

installSilentHooks()

local tracerLine = Drawing.new("Line")
tracerLine.Thickness = 1
tracerLine.Visible = false

local dotCircle = Drawing.new("Circle")
dotCircle.Thickness = 2
dotCircle.Filled = false
dotCircle.Visible = false

local function updateSilentVisuals()
    local active = silentState.enabled and silentState.currentTarget ~= nil

    if Toggles.SilentAim_Tracer.Value and active then
        local camera = Workspace.CurrentCamera
        if camera then
            local screen, onScreen = camera:WorldToViewportPoint(silentState.currentTarget.Position)
            local viewport = camera.ViewportSize
            if onScreen then
                tracerLine.From = Vector2.new(viewport.X * 0.5, viewport.Y)
                tracerLine.To = Vector2.new(screen.X, screen.Y)
                tracerLine.Color = Options.CamLock_FOVColor.Value
                tracerLine.Transparency = 0.35
                tracerLine.Visible = true
            else
                tracerLine.Visible = false
            end
        else
            tracerLine.Visible = false
        end
    else
        tracerLine.Visible = false
    end

    if Toggles.SilentAim_Dot.Value and active then
        local camera = Workspace.CurrentCamera
        local character = silentState.currentTarget and silentState.currentTarget.Parent
        local part
        if character then
            if Options.SilentAim_DotPart.Value == "Body" then
                part = character:FindFirstChild("HumanoidRootPart")
                    or character:FindFirstChild("UpperTorso")
                    or character:FindFirstChild("Torso")
            else
                part = character:FindFirstChild("Head")
            end
        end

        if camera and part then
            local screen, onScreen = camera:WorldToViewportPoint(part.Position)
            if onScreen then
                dotCircle.Position = Vector2.new(screen.X, screen.Y)
                dotCircle.Radius = 6
                dotCircle.Thickness = 2
                dotCircle.Color = Options.CamLock_FOVColor.Value
                dotCircle.Transparency = 0.1
                dotCircle.Visible = true
            else
                dotCircle.Visible = false
            end
        else
            dotCircle.Visible = false
        end
    else
        dotCircle.Visible = false
    end
end

local function updateAutoEquip()
    if Toggles.CamLock_AutoEquip.Value ~= true then
        return
    end

    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        return
    end

    local now = os.clock()
    if now >= nextAutoEquip then
        nextAutoEquip = now + 0.4
        tryAutoEquip()
    end
end

local triggerTimers = { fire = 0, scan = 0 }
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
local wallParams = RaycastParams.new()
wallParams.FilterType = Enum.RaycastFilterType.Exclude
wallParams.IgnoreWater = true

local function lineClear(origin, target, baseFilter)
    local filter = table.clone(baseFilter)
    local direction = target - origin
    if direction.Magnitude < 1e-3 then
        return true
    end
    for _ = 1, 10 do
        wallParams.FilterDescendantsInstances = filter
        local result = Workspace:Raycast(origin, direction, wallParams)
        if not result then
            return true
        end
        local part = result.Instance
        if part.Transparency >= 0.95 or not part.CanCollide then
            table.insert(filter, part)
        else
            return false
        end
    end
    return false
end

local function shotOrigin()
    local character = LocalPlayer.Character
    local tool = getEquippedWeapon()
    if tool then
        local mesh = tool:FindFirstChild("Default")
        mesh = mesh and mesh:FindFirstChild("Mesh")
        local muzzle = mesh and mesh:FindFirstChild("Muzzle")
        if muzzle and muzzle:IsA("Attachment") then
            return muzzle.WorldPosition
        end
        local handle = tool:FindFirstChild("Handle")
        if handle then
            return handle.Position
        end
    end
    local head = character and character:FindFirstChild("Head")
    return head and head.Position
end

local function triggerLineClear_(character, position)
    local camera = Workspace.CurrentCamera
    local baseFilter = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            table.insert(baseFilter, player.Character)
        end
    end

    local gun = shotOrigin()
    if gun and not lineClear(gun, position, baseFilter) then
        return false
    end
    if camera and not lineClear(camera.CFrame.Position, position, baseFilter) then
        return false
    end
    return true
end

    triggerLineClear = triggerLineClear_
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
    local fov = Options.CamLock_FOV.Value
    local cameraFov = camera.FieldOfView

    local radius = 0
    if fov >= 180 then
        radius = viewport.Y
    elseif fov > 0 and cameraFov > 0 then
        radius = math.tan(math.rad(fov) * 0.5) / math.tan(math.rad(cameraFov) * 0.5) * (viewport.Y * 0.5)
    end

    if radius ~= radius then
        radius = 0
    end
    radius = math.clamp(radius, 1, 10000)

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
        movement.originalAutoRotate = humanoid.AutoRotate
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
    if moving and camera then
        local look = camera.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 1e-3 then
            targetRotation = CFrame.lookAt(Vector3.zero, flatLook.Unit).Rotation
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

    local tool = getEquippedWeapon()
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
    if not any or not replicatedTool or not Toggles.Weapon_Replicated.Value then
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
        if Toggles.Character_Self.Value and LocalPlayer.Character then
            wanted[LocalPlayer.Character] = true
        end
        local duplicate = Spin.replicate.clone
        if Toggles.Character_SelfReplicated.Value and duplicate and duplicate.Parent then
            wanted[duplicate] = true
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
            local head = character:FindFirstChild("Head")
            entry.visible = head ~= nil and isVisible(character, head.Position)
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
        espState.nextRead = now + 0.1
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

            local ok, shown = pcall(updateEspEntry, entry, camera, cameraPosition, now, dt, cfg, look)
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
        if flyState.autoRotate ~= nil then
            Spin.originalAutoRotate = flyState.autoRotate
        else
            Spin.originalAutoRotate = humanoid.AutoRotate
        end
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

Spin.jitter = { offset = 0, timer = 0, sign = 1, root = nil, floorY = 0, holdY = 0, floorMode = false, floorUp = nil, groups = {} }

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
    for part, group in pairs(J.groups) do
        pcall(function()
            part.CollisionGroup = group
        end)
        J.groups[part] = nil
    end
end

function Spin.floorUpdate(dt, character, humanoid, root)
    local J = Spin.jitter

    local position = root.Position
    local wasDown = J.floorY ~= 0
    local y = wasDown and J.holdY or position.Y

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

    if down or wasDown then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { character, Workspace.CurrentCamera }
        params.RespectCanCollide = true
        local result = Workspace:Raycast(Vector3.new(position.X, y + 2, position.Z), Vector3.new(0, -14, 0), params)
        if result then
            y = result.Position.Y + humanoid.HipHeight + root.Size.Y / 2
        end
    end

    if not down then

        for part, group in pairs(J.groups) do
            pcall(function()
                part.CollisionGroup = group
            end)
            J.groups[part] = nil
        end
        if wasDown then
            root.CFrame = CFrame.new(position.X, y, position.Z) * root.CFrame.Rotation
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end
        J.floorY = 0
        J.holdY = y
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
    root.CFrame = CFrame.new(position.X, y + J.floorY, position.Z) * root.CFrame.Rotation
    local velocity = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(velocity.X, 0, velocity.Z)
end

function Spin.jitterRelease()
    local J = Spin.jitter
    Spin.floorRestore(J.root)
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
        J.floorY = 0
        J.floorUp = nil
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

        if not R.yaw then
            local look = root.CFrame.LookVector
            R.yaw = math.atan2(-look.X, -look.Z)
        end
        local move = humanoid.MoveDirection
        local flat = Vector3.new(move.X, 0, move.Z)

        local detached = Spin.voidFake ~= nil or Spin.actionAnchor ~= nil
        local floorMode = not detached and Spin.jitterActive == true and Spin.jitter.floorMode == true
        local driven = detached or floorMode
        local previous = R.pos

        if flat.Magnitude > 0.05 then
            local target = math.atan2(-flat.X, -flat.Z)
            local diff = (target - R.yaw + math.pi) % (2 * math.pi) - math.pi
            R.yaw += diff * (1 - math.exp(-dt * (driven and 22 or 14)))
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
            local base = root.Position
            if Spin.jitter.floorY ~= 0 then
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
                grounded, vy = true, 0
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
        local vp = camera:WorldToViewportPoint(root.Position)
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

    local function newEmitter(parent, color, cfg, transparency, lifetimeMin, lifetimeMax, speedMin, speedMax)
        local emitter = Instance.new("ParticleEmitter")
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
        emitter.Parent = parent
        return emitter
    end

    local function buildPoints(cfg, startPos, endPos)
        local points = { startPos }
        local length = (endPos - startPos).Magnitude
        local frame = CFrame.lookAt(startPos, endPos)

        if cfg.style == "Lightning" then
            local count = math.clamp(math.floor(length / 2.5), 4, 24)
            for i = 1, count - 1 do
                local base = startPos:Lerp(endPos, i / count)
                local offset = frame.RightVector * (math.random() * 2 - 1) * cfg.amplitude
                    + frame.UpVector * (math.random() * 2 - 1) * cfg.amplitude
                table.insert(points, base + offset)
            end
        elseif cfg.style == "Spiral" then
            local count = math.clamp(math.floor(length / 1.2), 8, 40)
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
        for _, instance in ipairs(rec.instances) do
            pcall(function()
                instance:Destroy()
            end)
        end
        rec.instances = {}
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
        else
            local points = buildPoints(cfg, startPos, endPos)
            local count = #points - 1
            for i = 1, count do
                local t = (i - 0.5) / count
                local color = colorAt(rec, t)
                local main = newPart(rec, cfg.material, color, cfg.transparency)
                place(main, points[i], points[i + 1], cfg.thickness)
                table.insert(rec.instances, main)
                table.insert(rec.segments, { part = main, a = points[i], b = points[i + 1], width = 1, glow = false })
                if cfg.glow then
                    local halo = newPart(rec, Enum.Material.Neon, color, 0.7)
                    place(halo, points[i], points[i + 1], cfg.thickness * 3)
                    table.insert(rec.instances, halo)
                    table.insert(rec.segments, { part = halo, a = points[i], b = points[i + 1], width = 3, glow = true })
                end
            end
        end

        if cfg.trail then
            local length = (endPos - startPos).Magnitude
            local holder = anchorPart((startPos + endPos) / 2, Vector3.new(0.4, 0.4, length))
            holder.CFrame = CFrame.lookAt((startPos + endPos) / 2, endPos)
            local emitter = newEmitter(holder, cfg.match and baseColor or cfg.trailColor, cfg, cfg.trailTransparency, 0.3, 0.7, 0.5, 2)
            emitter.Shape = Enum.ParticleEmitterShape.Box
            emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
            emitter:Emit(math.clamp(math.floor(length * cfg.trailDensity), 1, 400))
            Debris:AddItem(holder, 1.5)
        end
        if cfg.impact then
            local holder = anchorPart(endPos)
            local emitter = newEmitter(holder, cfg.match and colorAt(rec, 1) or cfg.impactColor, cfg, cfg.impactTransparency, 0.3, 0.8, 6, 18)
            emitter:Emit(cfg.impactCount)
            Debris:AddItem(holder, 1.5)
        end
        if cfg.muzzle then
            local holder = anchorPart(startPos)
            local emitter = newEmitter(holder, cfg.match and baseColor or cfg.muzzleColor, cfg, cfg.muzzleTransparency, 0.15, 0.4, 4, 12)
            emitter:Emit(math.max(math.floor(cfg.impactCount / 2), 3))
            Debris:AddItem(holder, 1)
        end
        if cfg.light then
            local holder = anchorPart(endPos)
            local light = Instance.new("PointLight")
            light.Color = cfg.match and colorAt(rec, 1) or cfg.lightColor
            light.Range = cfg.lightRange
            light.Brightness = cfg.lightBrightness
            light.Parent = holder
            rec.light = light
            table.insert(rec.instances, holder)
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
                if rec.beam then
                    local transparency = cfg.transparency
                    if cfg.fade then
                        transparency = transparency + (1 - transparency) * eased
                    end
                    rec.beam.Transparency = NumberSequence.new(transparency)
                    if cfg.shrink then
                        local width = cfg.thickness * (1 - frac)
                        rec.beam.Width0 = width
                        rec.beam.Width1 = width
                    end
                else
                    for _, segment in ipairs(rec.segments) do
                        local base = segment.glow and 0.7 or cfg.transparency
                        local transparency = base
                        if cfg.fade then
                            transparency = base + (1 - base) * eased
                        end
                        segment.part.Transparency = transparency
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
        { key = "Hit", title = "Hit Sound", icon = "target", side = "Left", default = "MC hitsound",  vol = 1 },
        { key = "Gunshot", title = "Custom Gunshot Sound", icon = "crosshair", side = "Left", default = "Pop",  vol = 1 },
        { key = "Knock", title = "Knock Sound", icon = "zap", side = "Right", default = "Neverlose",  vol = 1.5 },
        { key = "Stomp", title = "Stomp Sound", icon = "footprints", side = "Right", default = "Game Stomp 2",  vol = 1.5 },
    }

    local S = { dropdowns = {}, last = {} }
    Spin.sounds = S

    for _, cat in ipairs(categories) do
        local g = Tabs.Sound:AddGroupbox({ Side = cat.side, Name = cat.title, IconName = cat.icon, Collapsed = true })
        g:AddToggle(cat.key .. "Sound_Enabled", { Text = "Enabled", Default = false, })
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
        local character = LocalPlayer.Character
        return character ~= nil and value == character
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
        track(humanoid.HealthChanged:Connect(function(health)
            if health < lastHealth - 0.01 and isMine(damager.Value) then
                S.play("Hit")
            end
            lastHealth = health
        end))
        if knocked then
            track(knocked:GetPropertyChangedSignal("Value"):Connect(function()
                if knocked.Value and isMine(damager.Value) then
                    S.play("Knock")
                end
            end))
        end
        if dead then
            track(dead:GetPropertyChangedSignal("Value"):Connect(function()
                if dead.Value and isMine(damager.Value) and (not S.lastStompAnim or os.clock() - S.lastStompAnim > 1.5) then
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
                    S.play("Stomp")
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

    track(RunService.Heartbeat:Connect(function()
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

    local STRENGTH = {
        ["Very Low"] = { desync = false, flicker = false, far = false, void = true, distance = 1000, rate = 30, burst = 0, park = 0, min = 1, max = 4, voidOffset = 0, vel = 200, sens = 1.4, safe = 150, returnRange = 0, remember = 60, near = 0, stay = 0 },
        ["Low"] = { desync = false, flicker = false, far = true, void = false, distance = 50000, rate = 30, burst = 0, park = 0, min = 1.5, max = 6, voidOffset = 0, vel = 1000, sens = 1.2, safe = 150, returnRange = 0, remember = 90, near = 0, stay = 0 },
        ["Medium"] = { desync = false, flicker = true, far = true, void = true, distance = 500000, rate = 60, burst = 0, park = 0, min = 1.5, max = 8, voidOffset = 3000, vel = 5000, sens = 1, safe = 200, returnRange = 300, remember = 120, near = 0, stay = 0 },
        ["High"] = { desync = true, flicker = true, far = true, void = true, distance = 100000000, rate = 240, burst = 0.2, park = 0.3, min = 2, max = 12, voidOffset = 3000, vel = 5000000, sens = 0.8, safe = 300, returnRange = 800, remember = 300, near = 40, stay = 90 },
        ["Very High"] = { desync = true, flicker = true, far = true, void = true, distance = 500000000, rate = 360, burst = 0.25, park = 0.35, min = 3, max = 20, voidOffset = 3000, vel = 50000000, sens = 0.6, safe = 500, returnRange = 1500, remember = 600, near = 70, stay = 300 },
        ["Max"] = { desync = true, flicker = true, far = true, void = true, distance = 1000000000, rate = 600, burst = 0.3, park = 0.4, min = 4, max = 30, voidOffset = 3000, vel = 500000000, sens = 0.35, safe = 800, returnRange = 2500, remember = 1800, near = 100, stay = 900 },
    }
    local function cfg()
        return STRENGTH[Options.AntiRage_Strength.Value] or STRENGTH.High
    end
    local VOID_Y, LOCK_RANGE = -400, 400

    local RN = rawget(getgenv(), "RakNet") or rawget(getgenv(), "raknet") or RakNet or raknet
    local rak = { block = false, physicsId = nil, counts = nil, hook = nil, sent = 0 }
    AR.rak = rak

    function rak.available()
        return RN ~= nil and RN.is_enabled == true and rak.hook ~= nil
    end

    function rak.ready()

        if rak.available() and not rak.physicsId and not rak.calibrating and rak.calibrate then
            task.spawn(rak.calibrate)
        end
        return rak.available() and rak.physicsId ~= nil
    end

    function rak.setBlock(on)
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
        RN.add_send_hook(rak.hook)
    end

    function rak.calibrate()
        if not rak.available() or rak.calibrating then
            return
        end
        if AR.evading then
            return
        end
        rak.calibrating = true
        local expected = tonumber(getfflag and getfflag("DFIntS2PhysicsSenderRate")) or 15
        local function window(seconds)
            rak.counts = {}
            task.wait(seconds)
            local counts = rak.counts
            rak.counts = nil
            return counts
        end
        local a = window(1.5)
        local b = window(1.5)
        local bestId, bestErr
        for id, n in pairs(a) do
            local ra, rb = n / 1.5, (b[id] or 0) / 1.5
            local err = math.abs(ra - expected) + math.abs(rb - expected)
            if math.abs(ra - expected) <= expected * 0.3 and math.abs(rb - expected) <= expected * 0.3 then
                if not bestErr or err < bestErr then
                    bestId, bestErr = id, err
                end
            end
        end
        rak.physicsId = bestId
        rak.calibrating = false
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
        Dep:AddDropdown("AntiRage_Strength", {
            Values = { "Very Low", "Low", "Medium", "High", "Very High", "Max" },
            Default = "High",
            Text = "Strength",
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
        Dep:AddToggle("FightBack_Enabled", {
            Text = "Fight Back",
            Default = false,
        })

        Dep:AddToggle("AntiRage_RakNet", {
            Text = "RakNet Desync",
            Default = true,
        })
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
            }
            AR.stats[p] = s
        end
        return s
    end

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
        task.spawn(function()
            local original = root.CFrame

            local oldRate
            pcall(function()
                oldRate = getfflag("DFIntS2PhysicsSenderRate")
                setfflag("DFIntS2PhysicsSenderRate", "60")
            end)
            local camera = Workspace_.CurrentCamera
            local savedCamType, savedCamCFrame = camera.CameraType, camera.CFrame
            local frozen = Toggles.AntiRage_FreezeCam.Value

            if Spin.jitterActive then
                pcall(Spin.jitterRelease)
            end
            Spin.voidActive = true
            Spin.voidFake = original.Position

            local C = cfg()
            local desync = C.desync
            local useRak = Toggles.AntiRage_RakNet.Value and rak.ready()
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
                    local back = chooseReturn(original.Position, theirRoot0, C.returnRange)
                    home = back
                    release()
                    root.CFrame = CFrame.new(back) * original.Rotation
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    Spin.voidActive = false
                    Spin.voidFake = nil
                    setStatus(useRak and "Desynced (RakNet) - the server sees you far away" or "Desynced - the server sees you far away")

                    if useRak then
                        hopping = true
                        task.spawn(function()
                            while hopping and not AR.dead and root.Parent do
                                task.wait(0.25 + math.random() * 0.35)
                                if not hopping or AR.dead or not root.Parent then
                                    break
                                end
                                if AR.fightWindow then
                                    continue
                                end
                                hopBusy = true
                                AR.hopBusy = true
                                local realCF, realV = root.CFrame, root.AssemblyLinearVelocity
                                local a, k = math.random() * math.pi * 2, math.random(3)
                                local d = (k == 1) and (2e5 + 8e5 * math.random())
                                    or (k == 2) and (2000 + 40000 * math.random())
                                    or (500 + 3000 * math.random())
                                local gy = (k == 2) and (5000 + 40000 * math.random()) or -400
                                local ghost = CFrame.new(original.X + math.cos(a) * d, gy, original.Z + math.sin(a) * d)
                                local sent0, began = rak.sent, os.clock()
                                rak.setBlock(false)
                                local hold = RunService_.Heartbeat:Connect(function()
                                    if root.Parent then
                                        root.CFrame = ghost
                                        root.AssemblyLinearVelocity = Vector3.zero
                                    end
                                end)
                                while rak.sent - sent0 < 2 and os.clock() - began < 0.4 and root.Parent do
                                    RunService_.Heartbeat:Wait()
                                end
                                rak.setBlock(true)
                                hold:Disconnect()
                                if root.Parent then
                                    root.CFrame = realCF
                                    root.AssemblyLinearVelocity = realV
                                end
                                hopBusy = false
                                AR.hopBusy = false
                            end
                            hopBusy = false
                            AR.hopBusy = false
                        end)
                    end

                    local vy, yaw = 0, select(2, original:ToOrientation())
                    if not useRak then driver = RunService_.Heartbeat:Connect(function(dt)
                        if not root.Parent then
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
            local lastFire = started

            local stayMode = desync and C.stay > 0 and attacker ~= nil and stat(attacker).flagged
            while true do
                task.wait(0.1)
                local now = os.clock()
                local elapsed = now - started
                if not root.Parent or humanoid.Health <= 0 or AR.dead or AR.forceEnd or not Toggles.AntiRage_Enabled.Value then
                    break
                end
                if stayMode then
                    local theirChar = attacker.Character
                    setStatus(string.format("Hidden from %s (%ds)", attacker.Name, elapsed))
                    if not attacker.Parent or not theirChar or not alive(theirChar) or elapsed >= C.stay then
                        break
                    end
                    continue
                end
                local theirChar = attacker and attacker.Character
                if theirChar and firing(theirChar) then
                    lastFire = now
                end
                if elapsed >= C.max then
                    break
                end
                if elapsed >= C.min then
                    local safe = false
                    if not attacker or not theirChar or not alive(theirChar) then
                        safe = true
                    else
                        local theirRoot = rootOf(theirChar)
                        if theirRoot and (theirRoot.Position - home).Magnitude > C.safe then
                            safe = true
                        elseif now - lastFire > 1.5 then
                            safe = true
                        end
                    end
                    if safe then
                        break
                    end
                end
            end

            hopping = false
            do
                local waited = os.clock()
                while (hopBusy or AR.fightWindow) and os.clock() - waited < 1.5 do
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

                    local lockedOn = (firing(theirChar) and angleToMe < 35) or now - s.orbitAt < 0.4
                        or (now - s.tpAt < 0.5 and s.radius < 40)
                        or (cfg().near > 0 and s.radius < cfg().near and theirChar:FindFirstChildOfClass("Tool") ~= nil
                            and theirChar:FindFirstChildOfClass("Tool"):FindFirstChild("Ammo") ~= nil)
                    if s.flagged and lockedOn
                        and (pos - myRoot.Position).Magnitude < LOCK_RANGE then
                        AR.start(p, "lock-on from " .. p.Name)
                        return
                    end
                elseif s and s.visibleSince then
                    s.visibleSince = nil
                end
            end
        end

        if cfg().stay > 0 and Toggles.AntiRage_Remember.Value then
            for p, s in pairs(AR.stats) do
                if s.flagged and p.Parent and p.Character and alive(p.Character) then
                    AR.start(p, p.Name .. " is still here")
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

    local FB = { nextShot = 0, target = nil }
    AR.fight = FB

    local function fightShared()
        return genv.DHSilentAimShared
    end

    local function releaseTrigger()
        pcall(function()
            local tool = getEquippedWeapon and getEquippedWeapon()
            if tool then
                tool:Deactivate()
            end
        end)
    end

    local function fightClear()
        releaseTrigger()
        local shared = fightShared()
        if shared then
            shared.fightTarget = nil
        end
        FB.target = nil
    end

    local function gunRangeOf(tool)
        local rangeValue = tool and tool:FindFirstChild("Range")
        return rangeValue and rangeValue:IsA("ValueBase") and tonumber(rangeValue.Value) or 300
    end

    local function bestWeapon()
        local best, bestScore
        local function consider(tool)
            if tool:IsA("Tool") and tool:FindFirstChild("Ammo") then
                local ammo = tool.Ammo

                if ammo:IsA("ValueBase") then
                    local damage = tool:FindFirstChild("Damage")
                    local cooldown = tool:FindFirstChild("ShootingCooldown")
                    local dps = (damage and tonumber(damage.Value) or 10) / math.max(cooldown and tonumber(cooldown.Value) or 0.2, 0.02)
                    local score = dps + (tool:FindFirstChild("GunClientAutomatic") and 1e6 or 0) + ((tonumber(ammo.Value) or 0) > 0 and 1e9 or 0)
                    if not bestScore or score > bestScore then
                        best, bestScore = tool, score
                    end
                end
            end
        end
        local backpack = player:FindFirstChildOfClass("Backpack")
        for _, tool in ipairs(backpack and backpack:GetChildren() or {}) do
            consider(tool)
        end
        local character = player.Character
        for _, tool in ipairs(character and character:GetChildren() or {}) do
            consider(tool)
        end
        return best
    end

    local function fightPick(gunRange, myRoot)
        local limit = gunRange
        local best, bestDist
        for _, other in ipairs(Players_:GetPlayers()) do
            if other ~= player then
                local s = AR.stats[other]
                local recent = AR.lastAttacker == other and os.clock() - (AR.lastAttackedAt or -100) < 20
                if recent or (s and s.flagged) then
                    local character = other.Character
                    local head = character and character:FindFirstChild("Head")
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if head and root and humanoid and humanoid.Health > 0 and not isKnocked(character) then
                        local dist = (root.Position - myRoot.Position).Magnitude
                        if dist <= limit and (not bestDist or dist < bestDist) then
                            best, bestDist = head, dist
                        end
                    end
                end
            end
        end
        return best
    end

    FB.connection = RunService_.Heartbeat:Connect(function()
        if AR.dead then
            return
        end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")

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
        local tool = getEquippedWeapon and getEquippedWeapon()
        if tool and tool:FindFirstChild("Ammo") == nil then
            tool = nil
        end
        if not (Toggles.FightBack_Enabled.Value and Toggles.AntiRage_Enabled.Value) or not myRoot or not humanoid or humanoid.Health <= 0
            or isKnocked(character) or Spin.voidActive or AR.hopBusy then
            if FB.target or FB.held then
                FB.held = false
                fightClear()
            end
            return
        end
        local shared = fightShared()
        if not shared then
            return
        end

        local empty = tool and (tonumber(tool.Ammo.Value) or 0) <= 0
        if (not tool or empty) and os.clock() >= (FB.nextEquip or 0) then
            FB.nextEquip = os.clock() + 0.4
            if fightPick(math.huge, myRoot) then
                local best = bestWeapon()
                if best and best ~= tool and (not tool or (tonumber(best.Ammo.Value) or 0) > 0) then
                    pcall(function()
                        humanoid:EquipTool(best)
                    end)
                end
            end
        end
        if not tool then
            if FB.target or FB.held then
                FB.held = false
                fightClear()
            end
            return
        end
        local target = fightPick(gunRangeOf(tool), myRoot)
        FB.target = target
        shared.fightTarget = target

        local far = (not target) and fightPick(math.huge, myRoot) or nil
        local known = target or far
        if known and (rak.block or far) and not FB.window and not AR.hopBusy and humanoid.Health >= 60 and os.clock() >= (FB.nextWindow or 0) then
            FB.window = true
            AR.fightWindow = true
            FB.shootFrom = math.huge
            local wasBlocked = rak.block
            local weaponRange = gunRangeOf(tool)
            task.spawn(function()

                local realCF = myRoot.CFrame
                local hold
                if known.Parent and known.Parent:FindFirstChild("HumanoidRootPart") then

                    local radius = math.clamp(weaponRange * 0.6, 20, FB.orbitRadius or 55)
                    local angle = 0
                    local spin = math.rad(FB.orbitDeg or 900) * (math.random() < 0.5 and -1 or 1)
                    hold = RunService_.Heartbeat:Connect(function(dt)
                        if myRoot.Parent and known.Parent then
                            local center = known.Position
                            angle += spin * dt
                            local offset = CFrame.fromEulerAnglesXYZ(angle, angle * 0.73, angle * 1.19) * Vector3.new(radius, 0, 0)

                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = { character, known.Parent }
                            if Workspace_:Raycast(center, offset, params) then
                                offset = Vector3.new(offset.X, math.abs(offset.Y), offset.Z)
                            end
                            local pos = center + offset
                            if humanoid.Sit then
                                humanoid.Sit = false
                            end
                            myRoot.CFrame = CFrame.lookAt(pos, center)
                            myRoot.AssemblyLinearVelocity = Vector3.zero
                            myRoot.AssemblyAngularVelocity = Vector3.zero
                        end
                    end)
                end
                if wasBlocked then
                    local sent0, began = rak.sent, os.clock()
                    rak.setBlock(false)
                    while rak.sent - sent0 < 2 and os.clock() - began < 0.4 and not AR.dead do
                        RunService_.Heartbeat:Wait()
                    end
                end
                task.wait(0.05)
                FB.shootFrom = os.clock()

                local fired = os.clock()
                local startHp = humanoid.Health
                while os.clock() - fired < 0.4 and not AR.dead do
                    local victim = known.Parent
                    if not victim or not known:IsDescendantOf(Workspace_) or isKnocked(victim) or humanoid.Health < startHp - 25 then
                        break
                    end
                    RunService_.Heartbeat:Wait()
                end
                FB.shootFrom = nil
                releaseTrigger()
                if hold then
                    hold:Disconnect()
                    if myRoot.Parent then
                        myRoot.CFrame = realCF
                        myRoot.AssemblyLinearVelocity = Vector3.zero
                    end
                end
                if wasBlocked and AR.evading and not AR.dead then
                    rak.setBlock(true)
                end
                FB.window = false
                AR.fightWindow = false
                FB.nextWindow = os.clock() + 2.5
            end)
        end
        if target and not rak.block and os.clock() >= (FB.shootFrom or 0) then
            if os.clock() >= FB.nextShot then
                FB.nextShot = os.clock() + 0.06
                pcall(function()
                    tool:Activate()
                end)
                FB.held = true
            end
        elseif FB.held then

            FB.held = false
            releaseTrigger()
        end
    end)

    task.delay(2, function()
        if not AR.dead and Toggles.AntiRage_Enabled.Value and Toggles.AntiRage_RakNet.Value and rak.available() and not rak.physicsId then
            rak.calibrate()
        end
    end)

    Toggles.AntiRage_Enabled:OnChanged(function()
        if Toggles.AntiRage_Enabled.Value then
            if Toggles.AntiRage_RakNet.Value and not (RN and RN.is_enabled) then
                notify("RakNet is off in Real's client settings, using the anchor desync")
            elseif Toggles.AntiRage_RakNet.Value and not rak.physicsId then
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
        pcall(function()
            if FB.connection then
                FB.connection:Disconnect()
            end
            fightClear()
        end)
        rak.setBlock(false)
        pcall(function()
            if rak.hook then
                RN.remove_send_hook(rak.hook)
            end
        end)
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
        local shared = genv.DHSilentAimShared
        if not (shared and shared.hooksInstalled) then
            error("silent aim hooks are not installed")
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
                params.FilterDescendantsInstances = { char2, tChar, ignored }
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
            while live(tok) and os.clock() - began < limit do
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
                task.wait(0.05)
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

    local function stompBody(p, tok)
        local remote = mainEvent()
        for _ = 1, 6 do
            if not live(tok) or isDead_(p) then
                break
            end
            local character = theirs(p)
            if not character or not isKnocked(character) then
                break
            end
            checkSelf()
            AC.setStatus("Stomping...")
            standOnTop(p)
            if not pause(0.25, tok) then
                break
            end
            remote:FireServer(REMOTE.stomp)
            if not pause(0.5, tok) then
                break
            end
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
            return stomp(p, tok)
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
        local connection
        local flung = false

        local ok, err = pcall(function()
            for _ = 1, 2 do

                local _, r0 = me()
                local _, t0 = theirs(p)
                if r0 and t0 then
                    r0.CFrame = t0.CFrame
                    r0.AssemblyLinearVelocity = Vector3.zero
                end
                connection = RunService.Heartbeat:Connect(function()
                    local _, r2 = me()
                    local _, t2 = theirs(p)
                    if r2 and t2 then
                        r2.CFrame = t2.CFrame
                        r2.AssemblyLinearVelocity = Vector3.zero
                        r2.AssemblyAngularVelocity = Vector3.new(0, 9e4, 0)
                    end
                end)
                local began = os.clock()
                while live(tok) and os.clock() - began < 2.5 and not flung do
                    checkSelf()
                    local _, t2 = theirs(p)
                    local _, r2 = me()
                    if not t2 or not r2 then
                        break
                    end

                    if os.clock() - began > 0.3 and (r2.Position - t2.Position).Magnitude > 40 then
                        break
                    end
                    if (t2.Position - startPos).Magnitude > 150 or t2.AssemblyLinearVelocity.Magnitude > 150 then
                        flung = true
                    end
                    task.wait(0.05)
                end
                connection:Disconnect()
                connection = nil
                if flung or not live(tok) then
                    break
                end
                local _, hereRoot = me()
                if hereRoot then
                    settle(hereRoot.CFrame, 6)
                end
                if not pause(0.3, tok) then
                    break
                end
            end
        end)
        if connection then
            connection:Disconnect()
        end
        local _, r3 = me()
        if r3 then
            r3.AssemblyAngularVelocity = Vector3.zero
            r3.AssemblyLinearVelocity = Vector3.zero
        end
        if not ok then
            error(err)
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
        local _, startRoot = me()
        if not startRoot then
            error("you are dead")
        end
        activeCfg = cfg or TARGET_CFG
        AC.targetName = p.Name
        AC.target = p
        AC.taskName = LABEL[name]
        local origin = startRoot.CFrame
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
            local voidIdle = activeCfg.idleVoid() and not ENDS_AT_START[name] and not stopped
            local goHome = ENDS_AT_START[name] or stopped or activeCfg.returnHome()
            if goHome then
                AC.setStatus("Returning...")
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
    for _, entry in ipairs({
        { "fling", "Fling" },
        { "knock", "Knock" },
        { "kill", "Kill" },
    }) do
        local key = entry[1]
        ActionGroup:AddButton({
            Text = entry[2],

            Func = function()
                AC.run(key)
            end,
        })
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
        Default = Color3.fromRGB(125, 85, 255),
        Title = "Target HUD accent color",
    })
    InfoTab:AddDropdown("Rage_InfoFont", {
        Values = ESP_FONT_NAMES,
        Default = "GothamMedium",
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
        Default = 0.15,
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
    local HUD_W, HUD_H = 236, 122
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

    local function bar(parent, y, label)
        local back = make("Frame", {
            BackgroundColor3 = Color3.fromRGB(38, 38, 46),
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(70, y),
            Size = UDim2.fromOffset(158, 12),
        }, parent)
        make("UICorner", { CornerRadius = UDim.new(0, 4) }, back)
        local fill = make("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, back)
        make("UICorner", { CornerRadius = UDim.new(0, 4) }, fill)
        local text = make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            TextSize = 10,
            TextColor3 = Color3.new(1, 1, 1),
            TextStrokeTransparency = 0.5,
            Text = label,
            ZIndex = 3,
        }, back)
        return { fill = fill, text = text, shown = 1 }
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
            BackgroundColor3 = Color3.fromRGB(18, 18, 24),
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(HUD_W, HUD_H),
            Visible = false,
        }, gui)
        make("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)
        local stroke = make("UIStroke", { Thickness = 1.5 }, frame)
        local scale = make("UIScale", {}, frame)

        local titleBar = make("Frame", {
            Name = "Title",
            Active = true,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
        }, frame)
        local accentLine = make("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(8, 21),
            Size = UDim2.new(1, -16, 0, 1),
        }, frame)
        local title = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 1, 0),
            Text = "astral dahood  |  target",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(235, 235, 245),
        }, titleBar)

        local portrait = make("ImageLabel", {
            BackgroundColor3 = Color3.fromRGB(38, 38, 46),
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(8, 30),
            Size = UDim2.fromOffset(54, 54),
        }, frame)
        make("UICorner", { CornerRadius = UDim.new(0, 8) }, portrait)

        local nameLabel = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(70, 28),
            Size = UDim2.fromOffset(158, 16),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.new(1, 1, 1),
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, frame)
        local hpBar = bar(frame, 47, "HP")
        local armorBar = bar(frame, 63, "Armor")

        local task_ = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 90),
            Size = UDim2.new(1, -20, 0, 14),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(235, 235, 245),
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, frame)
        local statusLabel = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 105),
            Size = UDim2.new(1, -20, 0, 14),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(190, 190, 205),
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, frame)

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
            frame = frame, stroke = stroke, scale = scale, accent = accentLine, title = title,
            portrait = portrait, name = nameLabel, hp = hpBar, armor = armorBar,
            task = task_, status = statusLabel,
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
        if not Toggles.Rage_InfoEnabled.Value then
            hideInfo()
            return
        end

        local aura = Spin.killaura
        local auraOn = aura ~= nil and aura.isOn ~= nil and aura.isOn()
        local auraShown = auraOn and not AC.busy and aura.current ~= nil and #aura.targets > 0
        local active = AC.isActive("Rage") or AC.isActive("Target") or RG.loopRunning or auraOn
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
        local character = target and target.Parent == Players and target.Character or nil
        if auraShown and not target then
            character = aura.current.character
        end
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        local frame = hud.frame
        frame.Visible = true
        frame.BackgroundTransparency = Options.Rage_InfoBg.Value
        hud.scale.Scale = Options.Rage_InfoSize.Value / 14
        hud.stroke.Color = accent
        hud.accent.BackgroundColor3 = accent
        for _, label in ipairs({ hud.title, hud.name, hud.task, hud.status, hud.hp.text, hud.armor.text }) do
            label.Font = font
        end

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
            hud.name.Text = auraShown and aura.current.character.Name or (not (auraOn and not AC.busy) and AC.targetName) or "-"
        end

        local hp, maxHp = 0, 100
        if humanoid then
            hp, maxHp = math.max(humanoid.Health, 0), math.max(humanoid.MaxHealth, 1)
        end
        local hpFrac = hp / maxHp
        setBar(hud.hp, hp, maxHp, character and string.format("HP  %d / %d", math.floor(hp + 0.5), math.floor(maxHp + 0.5)) or "HP  -",
            Color3.fromRGB(235, 70, 70):Lerp(Color3.fromRGB(80, 220, 110), hpFrac), dt)
        local armor, maxArmor = 0, getGameMaxArmor()
        if character then
            armor = getArmor(character)
        end
        setBar(hud.armor, armor, maxArmor, character and string.format("Armor  %d / %d", math.floor(armor + 0.5), maxArmor) or "Armor  -",
            Color3.fromRGB(70, 150, 245), dt)

        local taskText = AC.taskName or "-"
        if AC.loopLabel and active then
            taskText = taskText .. " (Loop)"
        end
        local statusText = AC.status.text
        if auraOn and not AC.busy then
            taskText = "Kill Aura"
            statusText = aura.statusText or "On"
        end
        hud.task.Text = "Task: " .. taskText
        hud.status.Text = "Status: " .. statusText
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

    local function ownCooldown(tool)
        local entry = MD.cooldowns[tool]
        if entry then
            return entry.original
        end
        return tool.ShootingCooldown.Value
    end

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
        if silent and silent.enabled and silent.currentTarget and silent.currentTarget.Parent then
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
        local seller = nearestSeller((AMMO_ALIAS[name] or name) .. " Ammo", root.Position)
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

        local wantRecoil = Toggles.Mods_NoRecoil.Value
        if wantRecoil ~= shared.noRecoil then
            shared.noRecoil = wantRecoil
        end
        local wantSpread = Toggles.Mods_NoSpread.Value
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

        local pressed = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            and not UserInputService:GetFocusedTextBox()
            and not Library.Toggled

        if not isReloading and not down and not busyElsewhere() and (reserve == nil or reserve > 0) then
            if Toggles.Mods_AutoReload.Value and ammo <= Options.Mods_ReloadAt.Value then
                reloadNow(tool)
            end
        end

        local fast = Toggles.Mods_FastShoot.Value
        local full = Toggles.Mods_FullAuto.Value
        if fast and kind and kind ~= "shotgun" then
            lowerCooldown(tool)
        else
            restoreCooldowns()
        end
        if pressed and kind and (fast or full) and not busyElsewhere() and not down and not isReloading and ammo > 0 then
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

    Look:AddToggle("KAV_Enabled", { Text = "Show Aura", Default = true })
    Look:AddLabel("Aura color"):AddColorPicker("KAV_Color", {
        Default = Color3.fromRGB(125, 95, 255),
        Title = "Kill Aura color",
    })
    Look:AddLabel("Alert color"):AddColorPicker("KAV_Alert", {
        Default = Color3.fromRGB(255, 70, 115),
        Title = "Kill Aura alert color (targets in range)",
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
    Look:AddSlider("KAV_Fill", {
        Compact = true,
        Text = "Fill Glow",
        Default = 22,
        Min = 0,
        Max = 70,
        Rounding = 0,
        Suffix = "%",
    })
    Look:AddToggle("KAV_Sweep", { Text = "Scanner Sweep", Default = true })
    Look:AddToggle("KAV_Ticks", { Text = "Tick Ring", Default = true })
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
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = { LocalPlayer.Character, character, Workspace:FindFirstChild("Ignored") }
                            local origin = myRoot.Position + Vector3.new(0, 1.5, 0)
                            clear = Workspace:Raycast(origin, head.Position - origin, params) == nil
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
            setStatus("Silent aim hooks are not installed")
            return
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
        local interval = math.max(cooldown and tonumber(cooldown.Value) or 0.1, 0.04)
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

    local function cometGradient(stroke, width)
        return make("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.5),
                NumberSequenceKeypoint.new(0.5 - width, 0.5),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.5 + width, 0.5),
                NumberSequenceKeypoint.new(1, 0.5),
            }),
        }, stroke)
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
        for _, pulse in ipairs(KA.pulses) do
            KA.pulses[_] = nil
        end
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

        local themed = {}
        FX.themed = themed
        local function theme(inst, prop)
            themed[#themed + 1] = { inst, prop }
        end

        FX.fills = {}
        for i, scale in ipairs({ 0.98, 0.78, 0.56, 0.34 }) do
            local disc = circle(root, scale, { BackgroundColor3 = Color3.new(1, 1, 1) })
            theme(disc, "BackgroundColor3")
            FX.fills[i] = disc
        end

        local glow = circle(root, 0.985, {})
        FX.glowStroke = make("UIStroke", { Thickness = 22, Transparency = 0.86, Color = Color3.new(1, 1, 1) }, glow)
        theme(FX.glowStroke, "Color")

        local rim = circle(root, 0.985, {})
        FX.rimStroke = make("UIStroke", { Thickness = 6, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rim)
        theme(FX.rimStroke, "Color")
        FX.rimGradient = cometGradient(FX.rimStroke, 0.16)

        local rim2 = circle(root, 0.93, {})
        FX.rim2Stroke = make("UIStroke", { Thickness = 3, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rim2)
        theme(FX.rim2Stroke, "Color")
        FX.rim2Gradient = cometGradient(FX.rim2Stroke, 0.1)

        local rim3 = circle(root, 0.5, {})
        FX.rim3Stroke = make("UIStroke", { Thickness = 2, Transparency = 0.7, Color = Color3.new(1, 1, 1) }, rim3)
        theme(FX.rim3Stroke, "Color")

        local ticks = make("Frame", {
            Name = "Ticks",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
        }, root)
        FX.ticks = ticks
        local radius = CANVAS * 0.5 * 0.87
        for i = 0, 71 do
            local angle = math.rad(i * 5)
            local major = i % 6 == 0
            local tick = make("Frame", {
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.sin(angle) * radius, 0.5, -math.cos(angle) * radius),
                Size = UDim2.fromOffset(major and 6 or 3, major and 34 or 16),
                Rotation = i * 5,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = major and 0.05 or 0.45,
            }, ticks)
            theme(tick, "BackgroundColor3")
        end

        local sweep = make("Frame", {
            Name = "Sweep",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
        }, root)
        FX.sweep = sweep
        for k = 0, 17 do
            local holder = make("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(1, 1),
                Rotation = -k * 2.2,
            }, sweep)
            local line = make("Frame", {
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(0, k == 0 and 5 or 14, 0.46, 0),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = k == 0 and 0.05 or math.min(0.55 + k * 0.026, 0.98),
            }, holder)
            theme(line, "BackgroundColor3")
            make("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.35, 0.6),
                    NumberSequenceKeypoint.new(1, 1),
                }),
            }, line)
        end

        for i = 1, 6 do
            local ring = circle(root, 0.1, { Visible = false })
            local stroke = make("UIStroke", { Thickness = 5, Color = Color3.new(1, 1, 1), Transparency = 1 }, ring)
            KA.pulses[i] = { ring = ring, stroke = stroke, born = 0, dur = 1, alert = false }
        end
    end

    local function tint(color)
        if FX.tint and (FX.tint.R - color.R) ^ 2 + (FX.tint.G - color.G) ^ 2 + (FX.tint.B - color.B) ^ 2 < 1e-5 then
            return
        end
        FX.tint = color
        for _, item in ipairs(FX.themed) do
            item[1][item[2]] = color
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
            Size = UDim2.fromOffset(96, 96),
            AlwaysOnTop = true,
            LightInfluence = 0,
            Adornee = entry.head,
            ResetOnSpawn = false,
        }, Workspace.CurrentCamera)
        local group = make("CanvasGroup", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), GroupTransparency = 1 }, gui)
        local scale = make("UIScale", {}, group)
        local ring = circle(group, 0.72, {})
        local ringStroke = make("UIStroke", { Thickness = 2.5, Color = Color3.new(1, 1, 1) }, ring)
        local diamond = circle(group, 0.46, {})
        diamond.Rotation = 45
        diamond:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 3)
        local diamondStroke = make("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1), Transparency = 0.2 }, diamond)
        local dot = circle(group, 0.08, { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1) })
        local brackets = {}
        for i = 0, 3 do
            local a = math.rad(i * 90)
            brackets[i + 1] = make("Frame", {
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.sin(a) * 44, 0.5, -math.cos(a) * 44),
                Size = i % 2 == 0 and UDim2.fromOffset(16, 3) or UDim2.fromOffset(3, 16),
                BackgroundColor3 = Color3.new(1, 1, 1),
            }, group)
        end
        local att = make("Attachment", { Name = "DHKillAuraAtt" }, entry.head)
        local beam = make("Beam", {
            Attachment0 = FX.core,
            Attachment1 = att,
            FaceCamera = true,
            LightEmission = 1,
            LightInfluence = 0,
            Segments = 1,
            Width0 = 0.06,
            Width1 = 0.16,
            Transparency = NumberSequence.new(0.35),
            Color = ColorSequence.new(Color3.new(1, 1, 1)),
        }, FX.part)
        marker = {
            gui = gui, group = group, scale = scale, ring = ring, diamond = diamond, ringStroke = ringStroke,
            diamondStroke = diamondStroke, dot = dot, brackets = brackets, beam = beam, att = att,
            head = entry.head, born = os.clock(),
        }
        KA.markers[entry.key] = marker
        return marker
    end

    local lastRadius = 0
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
        local alert = Options.KAV_Alert.Value
        local color = Options.KAV_Color.Value:Lerp(alert, KA.mix)
        tint(color)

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
        if radius ~= lastRadius then
            lastRadius = radius
            local thick = math.clamp(0.7 * CANVAS / (radius * 2), 6, 24)
            FX.rimStroke.Thickness = thick
            FX.rim2Stroke.Thickness = math.max(thick * 0.5, 2)
            FX.rim3Stroke.Thickness = math.max(thick * 0.35, 1.5)
            FX.glowStroke.Thickness = thick * 3
        end
        FX.root.GroupTransparency = 1 - math.clamp(KA.alpha, 0, 1)

        local t = KA.spin
        FX.rimGradient.Rotation = (t * 70) % 360
        FX.rim2Gradient.Rotation = (-t * 110) % 360
        local sweepOn = Toggles.KAV_Sweep.Value
        FX.sweep.Visible = sweepOn
        if sweepOn then
            FX.sweep.Rotation = (t * 150) % 360
        end
        local ticksOn = Toggles.KAV_Ticks.Value
        FX.ticks.Visible = ticksOn
        if ticksOn then
            FX.ticks.Rotation = (-t * 12) % 360
        end

        local fill = Options.KAV_Fill.Value / 100
        local flash = KA.flash and math.max(0, 1 - (now - KA.flash) * 5) or 0
        local layer = 1 - (fill * 0.42 + flash * 0.2 * fill)
        for _, disc in ipairs(FX.fills) do
            disc.BackgroundTransparency = math.clamp(layer, 0, 1)
        end

        if Toggles.KAV_Pulse.Value and now >= (KA.nextPulse or 0) then
            KA.nextPulse = now + 2.4 / speed
            spawnPulse(now, false, 2.2 / speed)
        end
        for _, pulse in ipairs(KA.pulses) do
            local p = (now - pulse.born) / pulse.dur
            if p >= 0 and p < 1 then
                local e = ease(p)
                pulse.ring.Size = UDim2.fromScale(0.06 + 0.92 * e, 0.06 + 0.92 * e)
                pulse.stroke.Transparency = 0.15 + 0.85 * p ^ 1.4
                pulse.stroke.Color = pulse.alert and alert:Lerp(Color3.new(1, 1, 1), 0.25) or color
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
                local settle = 1 + 1.6 * (1 - ease(lock))
                local current = KA.current == entry or (KA.current and KA.current.key == entry.key)
                marker.gui.Enabled = markersOn
                marker.group.GroupTransparency = 1 - ease(lock) * (current and 1 or 0.75)
                marker.scale.Scale = settle * (current and 1 + 0.08 * math.sin(now * 14) or 0.9)
                marker.diamond.Rotation = 45 + (t * 120) % 360
                marker.ring.Rotation = -(t * 60) % 360
                local c = current and alert:Lerp(Color3.new(1, 1, 1), 0.3) or alert
                marker.ringStroke.Color = c
                marker.diamondStroke.Color = c
                marker.dot.BackgroundColor3 = c
                for _, b in ipairs(marker.brackets) do
                    b.BackgroundColor3 = c
                end
                marker.beam.Enabled = beamsOn
                marker.beam.Color = ColorSequence.new(color, c)
                marker.beam.Width1 = current and (0.24 + 0.12 * flash) or 0.1
                marker.beam.Width0 = current and 0.08 or 0.03
                marker.beam.Transparency = NumberSequence.new(current and 0.15 or 0.6)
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

    local MAX_ACTIVE = 14
    local PER_TARGET_GAP = 0.1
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
    window.Size = UDim2.fromOffset(W, H + 26)
    window.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    window.BorderSizePixel = 0
    window.Parent = gui
    Instance.new("UICorner", window).CornerRadius = UDim.new(0, 8)
    local windowStroke = Instance.new("UIStroke", window)
    windowStroke.Color = Color3.fromRGB(60, 60, 72)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 26)
    title.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
    title.BorderSizePixel = 0
    title.Font = Enum.Font.GothamMedium
    title.TextSize = 13
    title.TextColor3 = Color3.fromRGB(230, 230, 235)
    title.Text = "ESP Preview"
    title.Parent = window
    Instance.new("UICorner", title).CornerRadius = UDim.new(0, 8)

    local area = Instance.new("Frame")
    area.Position = UDim2.fromOffset(0, 26)
    area.Size = UDim2.fromOffset(W, H)
    area.BackgroundTransparency = 1
    area.ClipsDescendants = true
    area.Parent = window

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

    GX.connections[#GX.connections + 1] = Workspace.DescendantAdded:Connect(function(inst)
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
        local text = #parts > 0 and ("Changed: " .. table.concat(parts, ", ")) or "Graphics: nothing changed"
        if scan then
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

        updateStatus(now)
    end)

    function GX.destroy()
        for _, connection in ipairs(GX.connections) do
            connection:Disconnect()
        end
        GX.connections = {}
        scan = nil
        pcall(restoreMaterials)
        pcall(restoreMeshTextures)
        pcall(restoreParticles)
        pcall(restoreBucket, saved.textures, "textures")
        pcall(restoreBucket, saved.decals, "decals")
        pcall(restoreBucket, saved.props, "props")
    end
end)()

local RENDER_NAME = "DHCamLock"

local function onRenderStep(dt)
    local now = os.clock()
    updateScreenFov()
    updateAutoEquip()
    updateSilentAim()
    updateTriggerbot(now)
    updateSilentVisuals()
    updateFovCircle(dt)
    updateMovement(dt)
    updateNatural(dt)
    updateFly(dt)
    updateMiscMovement(dt)
    miscMove.hop(dt)
    Spin.update(dt)
    Spin.jitterUpdate(dt)
    Spin.animUpdate(dt)
    updateLighting()
    updateColorCorrection()
    updateWeaponVisuals(now)
    updateCharacterVisuals(now)
    updateCamLock(dt)
end

RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Camera.Value + 1, onRenderStep)

local function teardown()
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
    end

    pcall(function()
        tracerLine:Remove()
    end)
    pcall(function()
        dotCircle:Remove()
    end)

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
    if Spin.graphics and Spin.graphics.destroy then
        Spin.graphics.destroy()
    end
    if Spin.killaura and Spin.killaura.destroy then
        Spin.killaura.destroy()
    end
    if Spin.hitchams and Spin.hitchams.destroy then
        Spin.hitchams.destroy()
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
