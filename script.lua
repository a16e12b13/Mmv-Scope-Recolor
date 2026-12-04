--[[
    ZYIKS RECOLOR V49 - SANS PURPLE EDITION
    ♡ MOBILE UI FIXED EDITION ♡

    74 VoidScopes + 5 GingerScopes = 79 + Custom IDs

    Mobile-safe menu
    Centered opening
    Bounded dragging
    Free-roam launcher + corner tuck + hide toggle
    Scope search + persistent custom ID recolors + shot color selector
    Themes
    Real texture replacement attempts
    Shot beam / trail recoloring
    BlackScope passcode + smoke

    Client-side cosmetics only.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local ENV = _G
pcall(function()
    if type(getgenv) == "function" then
        ENV = getgenv()
    end
end)

if type(ENV.ZyiksRecolorCleanup) == "function" then
    pcall(ENV.ZyiksRecolorCleanup)
end

for _, name in ipairs({
    "ZyiksRecolorV40",
    "ZyiksRecolorV48",
    "ZyiksRecolorV49",
    "ZyiksRecolorDecorations",
    "ZYIKS_RECOLOR_V46",
    "ZYIKS_RECOLOR_V47"
}) do
    local old = PG:FindFirstChild(name)
    if old then old:Destroy() end
end

local alive = true
local connections = {}
local textureOriginals = {}
local shotOriginals = {}
local shotLocks = {}
local watchedTools = setmetatable({}, {__mode = "k"})
local smokeVisuals = {}

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections, c)
    return c
end

local function rgb(r,g,b)
    return Color3.fromRGB(r,g,b)
end

local WHITE = rgb(255,255,255)
local BLACK = rgb(0,0,0)

-- Paleta variada de morados
local PURPLE_DARK = rgb(45,18,75)
local PURPLE_DEEP = rgb(75,32,125)
local PURPLE_ROYAL = rgb(108,45,185)
local PURPLE_NEON = rgb(146,72,235)
local PURPLE_LILAC = rgb(178,124,248)
local PURPLE_LAVENDER = rgb(214,186,252)
local PURPLE_SOFT = rgb(235,220,255)
local PURPLE_TEXT_DARK = rgb(36,12,62)
local PURPLE_TEXT_LIGHT = rgb(244,234,255)
local PURPLE_BORDER = rgb(162,96,242)
local PURPLE_MUTED = rgb(138,96,196)

-- Misma altura (590) pero más larga a lo ancho (560)
local PANEL_W = 560
local PANEL_H = 590
local SIDEBAR_W = 148

local CHRISTMAS = "rbxassetid://130031151722681"
local FONT = Enum.Font.FredokaOne

local function make(class,parent,props)
    local obj = Instance.new(class)

    for k,v in pairs(props or {}) do
        pcall(function()
            obj[k] = v
        end)
    end

    obj.Parent = parent
    return obj
end

local function corner(obj,r)
    make("UICorner",obj,{
        CornerRadius = UDim.new(0,r or 12)
    })
end

local function stroke(obj,color,thickness)
    make("UIStroke",obj,{
        Color = color or PURPLE_BORDER,
        Thickness = thickness or 1
    })
end

local function button(parent,label)
    local b = make("TextButton",parent,{
        BackgroundColor3 = PURPLE_LAVENDER,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = PURPLE_TEXT_DARK,
        Font = FONT,
        TextSize = 13,
        TextWrapped = true,
        AutoButtonColor = true,
        ZIndex = 8
    })

    corner(b,11)
    stroke(b,PURPLE_BORDER,1.2)

    return b
end

local function label(parent,value,size)
    return make("TextLabel",parent,{
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = PURPLE_TEXT_LIGHT,
        Font = FONT,
        TextSize = size or 14,
        TextWrapped = true,
        ZIndex = 8
    })
end

local function tween(obj,properties,duration)
    if not alive or not obj.Parent then return end

    local t = TS:Create(
        obj,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        ),
        properties
    )

    t:Play()
    return t
end

-- =========================================
-- ALL 79 SCOPE PRESETS
-- =========================================

local scopes = {
    VoidScope = {},
    GingerScope = {}
}

local function add(category,name,id,...)
    table.insert(scopes[category],{
        name = name,
        id = tostring(id),
        colors = {...}
    })
end

local V = "VoidScope"
local G = "GingerScope"

add(V,"Chrome Chains Scope",89011297789911,
    rgb(170,183,202),rgb(244,247,255),rgb(83,103,127))
add(V,"ChromeScope",92721203897057,
    rgb(255,59,117),rgb(255,179,71),rgb(255,247,138),
    rgb(87,247,176),rgb(91,203,255),rgb(166,107,255))
add(V,"Cherry Blossom Scope",71388376520884,
    rgb(255,134,183),rgb(255,225,237),rgb(201,138,255))
add(V,"HackerScope",113547863710933,
    rgb(0,255,101),rgb(0,47,24),rgb(180,255,0))
add(V,"RedScope",89421027141827,
    rgb(255,0,0),rgb(255,128,80),rgb(129,0,0))
add(V,"YellowScope",118507091753068,
    rgb(255,245,0),rgb(255,153,0),rgb(255,251,176))
add(V,"CoolScope",106349999686565,
    rgb(0,223,255),rgb(0,109,255),rgb(197,255,255))
add(V,"PurpleScope",91431058867138,
    rgb(224,174,255),rgb(166,93,224),rgb(73,31,110))
add(V,"WhiteScope",138494542305273,
    WHITE,rgb(188,223,255),rgb(228,228,255))
add(V,"PurpleBlackHoleScope",100593936768139,
    rgb(23,0,36),rgb(158,0,255),BLACK)
add(V,"OrangeScope",138675106444675,
    rgb(255,106,0),rgb(255,208,0),rgb(255,49,0))
add(V,"RoseScope",98671498958418,
    rgb(255,112,176),rgb(255,224,237),rgb(200,90,152))
add(V,"RealVoidScope",138251909648943,
    rgb(126,54,255),rgb(226,170,255),rgb(49,16,111))
add(V,"Blood Moon Scope",77829814616900,
    rgb(255,22,22),rgb(69,0,0),rgb(255,107,61))
add(V,"Cotton Candy Galaxy Scope",89525299941655,
    rgb(255,138,212),rgb(156,117,255),rgb(116,230,255))
add(V,"Abyssal Lightning Scope",87564917363234,
    rgb(0,234,255),rgb(113,45,255),rgb(4,21,78))
add(V,"Frozen Crystal Scope",83555779459860,
    WHITE,rgb(123,220,255),rgb(44,124,255))
add(V,"Toxic Slime Scope",135405854735405,
    rgb(197,255,0),rgb(0,230,83),rgb(30,104,0))
add(V,"Rose Gold Scope",96017056259067,
    rgb(255,187,172),rgb(255,224,161),rgb(215,124,156))
add(V,"GreenScope",107785539336433,
    rgb(0,255,90),rgb(190,255,0),rgb(0,100,55))
add(V,"CherryScope",116967488721010,
    rgb(255,183,210),rgb(255,225,238),rgb(255,115,175))
add(V,"HotPinkScope",109569323795920,
    rgb(255,20,147),rgb(255,105,180),rgb(199,21,133))
add(V,"BlueScope",137458554478558,
    rgb(0,100,255),rgb(0,190,255),rgb(10,25,125))
add(V,"CyanScope",118198204691185,
    rgb(0,255,255),rgb(120,255,245),rgb(0,120,150))
add(V,"SpiderScope",106127693338329,
    rgb(101,0,0),rgb(240,25,41),rgb(18,10,18))
add(V,"HalloweenScope",78855076452029,
    rgb(255,121,0),rgb(140,32,232),rgb(255,177,43))
add(V,"ChristmasScope",70567062837178,
    rgb(217,0,24),WHITE,rgb(157,0,24))
add(V,"AmericaScope",134320447853136,
    rgb(215,25,56),WHITE,rgb(23,78,166))
add(V,"GoldScope",90285221313816,
    rgb(166,91,0),rgb(255,224,122),rgb(255,174,0))
add(V,"GojoScope",118373398983463,
    rgb(52,0,92),rgb(187,63,255),rgb(240,198,255))
add(V,"GoldDiamondScope",137217613360948,
    rgb(217,154,0),WHITE,rgb(255,215,106))
add(V,"CrimsonScope",105062792534372,
    rgb(82,0,11),rgb(220,20,60),rgb(255,82,104))
add(V,"LavaScope",116410139676399,
    rgb(181,0,0),rgb(255,69,0),rgb(255,208,0))
add(V,"MeiMeiScope",128578646191684,
    WHITE,rgb(174,181,192),rgb(32,35,43))
add(V,"LadybugScope",81799898172130,
    rgb(255,32,44),rgb(181,0,22),rgb(18,9,12))
add(V,"AutumnScope",111008837768377,
    rgb(214,90,18),rgb(184,115,51),rgb(230,173,85))
add(V,"PinkDragonScope",115729260393472,
    rgb(255,54,213),rgb(165,44,222),WHITE)
add(V,"WoodScope",137395201108472,
    rgb(74,36,21),rgb(150,81,45),rgb(200,132,78))
add(V,"GlassScope",120196396881002,
    rgb(245,252,255),rgb(201,217,223),WHITE)
add(V,"GraveyardScope",94822780469065,
    rgb(36,17,51),rgb(167,123,217),rgb(241,232,255))
add(V,"PurpleVortexScope",128233143427951,
    rgb(23,6,34),rgb(139,25,255),rgb(193,122,255))
add(V,"WhiteVortexScope",73369779872481,
    rgb(8,8,12),rgb(174,178,191),WHITE)
add(V,"CosmicScope",139394822253711,
    rgb(41,16,94),rgb(136,81,245),rgb(244,238,255))
add(V,"ChainedGalaxyScope",139286523160275,
    rgb(16,18,79),rgb(25,124,255),rgb(163,55,255))
add(V,"AngelScope",124383569086781,
    rgb(34,87,181),rgb(145,207,255),WHITE)
add(V,"HeavenlyScope",136726132031346,
    rgb(255,212,92),WHITE,rgb(120,185,255))
add(V,"MoonlightScope",72779774935963,
    rgb(8,21,45),rgb(71,127,205),rgb(220,234,255))
add(V,"NebulaScope",89552795828568,
    rgb(194,31,255),rgb(18,223,255),rgb(121,51,232))
add(V,"BlackChainsScope",71691975025595,
    rgb(8,8,11),rgb(169,169,181),WHITE)
add(V,"CyberScope",133896069405310,
    rgb(0,85,255),rgb(0,229,255),rgb(160,32,240))
add(V,"RetrofantasyScope",80473799883435,
    rgb(133,91,255),rgb(255,130,210),rgb(255,198,107))
add(V,"DarkPurpleScope",134774749406354,
    rgb(22,0,31),rgb(82,0,128),rgb(160,32,240))
add(V,"BubblegumScope",93260110013377,
    rgb(255,0,140),rgb(255,115,203),WHITE)
add(V,"RainbowCloudScope",74365710518249,
    rgb(255,48,48),rgb(255,223,0),rgb(39,237,100),
    rgb(35,138,255),rgb(162,44,255))
add(V,"GasolineScope",74498204052075,
    rgb(255,49,200),rgb(122,24,255),
    rgb(0,217,255),rgb(255,146,75))
add(V,"FutigerAeroScope",118255991818587,
    rgb(0,107,255),rgb(56,207,255),
    WHITE,rgb(124,230,92))
add(V,"RubyScope",72964570850620,
    rgb(255,16,31),rgb(128,0,16),
    rgb(17,24,39),rgb(192,202,216))
add(V,"LightScope",102549210371348,
    rgb(201,151,72),rgb(248,228,162),
    rgb(255,249,218),rgb(248,228,162),
    rgb(201,151,72))
add(V,"Xchampulsescope",102825288638476,
    rgb(120,0,0),rgb(255,16,31),
    rgb(255,48,48),rgb(255,16,31),
    rgb(120,0,0))
add(V,"TianluScope",135752938667175,
    WHITE,rgb(191,250,255),
    rgb(69,213,232),rgb(191,250,255),WHITE)

add(V,"DonkeyScope",133327993843894,
    rgb(85,60,45),rgb(160,120,90),rgb(80,60,50))
add(V,"HeatScope",125825381971059,
    rgb(150,0,0),rgb(255,120,0),rgb(255,230,0))
add(V,"BananaScope",73001343336219,
    rgb(180,130,0),rgb(255,230,0),rgb(255,255,130))
add(V,"HolographicScope",109379901851195,
    rgb(50,220,255),rgb(255,90,210),rgb(125,255,180))
add(V,"StrawberryScope",75065964035523,
    rgb(180,0,50),rgb(255,75,110),rgb(100,190,70))
add(V,"GlowScope",109191078587806,
    rgb(100,190,255),WHITE,rgb(180,120,255))
add(V,"CandycaneScope",90984440412156,
    rgb(255,0,0),WHITE,rgb(255,0,0))
add(V,"ConstellationScope",97839654053094,
    rgb(10,20,70),rgb(140,170,255),WHITE)
add(V,"Hello Kitty Scope",94384865528578,
    rgb(255,135,190),WHITE,rgb(255,135,190))
add(V,"Cinnamoroll Scope",74237551801907,
    rgb(130,200,255),WHITE,rgb(130,200,255))
add(V,"My Melody Scope",126809009282219,
    rgb(255,100,170),WHITE,rgb(255,160,210))
add(V,"TacticalScope",118575208363243,
    rgb(35,50,35),rgb(100,115,85),rgb(30,35,30))
add(V,"Content Creator Scope",107993800698671,
    rgb(110,0,160),rgb(255,70,185),WHITE)
add(V,"BlackScope (Void)",93946368710281,
    BLACK,BLACK,BLACK)

add(G,"Pink Sci-Fi",117227915790509,
    rgb(255,20,147),rgb(255,105,210),WHITE)
add(G,"Blue Sci-Fi",128592793058217,
    rgb(0,59,255),rgb(0,140,255),rgb(200,245,255))
add(G,"Championscope",107417008695054,
    rgb(21,0,0),rgb(160,0,0),rgb(255,16,16))
add(G,"Beastscope",100126583443070,
    rgb(36,0,71),rgb(101,0,184),rgb(160,32,240))
add(G,"Kittyscope",138130527508034,
    rgb(255,74,168),rgb(255,182,223),WHITE)

-- =========================================
-- PERSISTENT CUSTOM RECOLORS STORAGE
-- =========================================

local SAVE_FILE = "ZyiksRecolorV49_CustomScopes.json"
local savedCustomScopes = {}

local function loadSavedCustomScopes()
    local decoded = nil

    if type(readfile) == "function" and type(isfile) == "function" then
        pcall(function()
            if isfile(SAVE_FILE) then
                local raw = readfile(SAVE_FILE)
                if type(raw) == "string" and raw ~= "" then
                    decoded = HttpService:JSONDecode(raw)
                end
            end
        end)
    end

    if type(decoded) ~= "table" and type(ENV.ZyiksSavedCustomScopes) == "table" then
        decoded = ENV.ZyiksSavedCustomScopes
    end

    if type(decoded) == "table" then
        savedCustomScopes = decoded
        ENV.ZyiksSavedCustomScopes = decoded
    end
end

local function persistCustomScopes()
    ENV.ZyiksSavedCustomScopes = savedCustomScopes

    if type(writefile) == "function" then
        pcall(function()
            writefile(SAVE_FILE, HttpService:JSONEncode(savedCustomScopes))
        end)
    end
end

loadSavedCustomScopes()

-- =========================================
-- GRADIENT & SHOT COLOR SYSTEM
-- =========================================

local selected = nil
local gradientCache = {}
local customShotColorSeq = nil

local shotColorOptions = {
    {name = "Automático (Scope)", seq = nil},
    {name = "Morado Neón", seq = ColorSequence.new(PURPLE_NEON)},
    {name = "Uva Real", seq = ColorSequence.new(PURPLE_ROYAL)},
    {name = "Lila Eléctrico", seq = ColorSequence.new(PURPLE_LILAC)},
    {name = "Violeta Galaxia", seq = ColorSequence.new({
        ColorSequenceKeypoint.new(0, rgb(92,32,175)),
        ColorSequenceKeypoint.new(0.5, PURPLE_NEON),
        ColorSequenceKeypoint.new(1, PURPLE_LAVENDER)
    })},
    {name = "Cyan", seq = ColorSequence.new(rgb(0,225,255))},
    {name = "Rojo", seq = ColorSequence.new(rgb(255,35,55))},
    {name = "Dorado", seq = ColorSequence.new(rgb(255,205,45))},
    {name = "Blanco", seq = ColorSequence.new(WHITE)}
}

local shotColorIndex = 2
customShotColorSeq = shotColorOptions[shotColorIndex].seq

local function gradient(scope)
    if customShotColorSeq then
        return customShotColorSeq
    end

    if not scope then
        return ColorSequence.new(PURPLE_NEON)
    end

    if gradientCache[scope] then
        return gradientCache[scope]
    end

    local points = {}
    local colors = scope.colors or {PURPLE_ROYAL, PURPLE_NEON, PURPLE_LILAC}

    if #colors == 1 then
        gradientCache[scope] = ColorSequence.new(colors[1])
        return gradientCache[scope]
    end

    for i,c in ipairs(colors) do
        table.insert(points,
            ColorSequenceKeypoint.new(
                (i-1)/(#colors-1),
                c
            )
        )
    end

    gradientCache[scope] = ColorSequence.new(points)
    return gradientCache[scope]
end

local function scopeSwatchGradient(scope)
    if not scope then
        return ColorSequence.new(PURPLE_NEON)
    end

    local points = {}
    local colors = scope.colors or {PURPLE_ROYAL, PURPLE_NEON, PURPLE_LILAC}

    if #colors == 1 then
        return ColorSequence.new(colors[1])
    end

    for i,c in ipairs(colors) do
        table.insert(points,
            ColorSequenceKeypoint.new(
                (i-1)/(#colors-1),
                c
            )
        )
    end

    return ColorSequence.new(points)
end

-- =========================================
-- TEXTURE ENGINE
-- =========================================

local function isGun(obj)
    local n = obj.Name:lower():gsub("%s+","")

    return n == "gun"
        or n == "gundisplay"
        or n:find("voidscope",1,true)
        or n:find("gingerscope",1,true)
        or n:find("sniper",1,true)
        or n:find("revolver",1,true)
        or n:find("pistol",1,true)
        or n:find("rifle",1,true)
end

local function textureProperty(obj)
    if obj:IsA("MeshPart") then
        return "TextureID"
    elseif obj:IsA("SpecialMesh") then
        return "TextureId"
    elseif obj:IsA("SurfaceAppearance") then
        return "ColorMap"
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        return "Texture"
    end
end

local function applyTexture(obj)
    if not selected then return end

    local property = textureProperty(obj)
    if not property then return end

    pcall(function()
        local current = obj[property]

        if type(current) ~= "string" then return end

        if not textureOriginals[obj] then
            textureOriginals[obj] = {
                property,
                current
            }
        end

        local wanted = "rbxassetid://"..selected.id

        if current ~= wanted then
            obj[property] = wanted
        end
    end)
end

local function scanContainer(container)
    if not container then return end

    if isGun(container) then
        applyTexture(container)

        for _,obj in ipairs(container:GetDescendants()) do
            applyTexture(obj)
        end

        return
    end

    for _,obj in ipairs(container:GetDescendants()) do
        if isGun(obj) then
            applyTexture(obj)

            for _,child in ipairs(obj:GetDescendants()) do
                applyTexture(child)
            end
        end
    end
end

local function scanGuns()
    local char = LP.Character

    scanContainer(char)
    scanContainer(LP:FindFirstChildOfClass("Backpack"))

    if char then
        local ref = char:FindFirstChild("DisplayRefGun",true)

        if ref and ref:IsA("ObjectValue") then
            scanContainer(ref.Value)
        end
    end

    local cam = WS.CurrentCamera
    if cam then
        for _,child in ipairs(cam:GetChildren()) do
            if isGun(child) then
                scanContainer(child)
            end
        end
    end
end

local function restoreTextures()
    for obj,data in pairs(textureOriginals) do
        pcall(function()
            if obj.Parent then
                obj[data[1]] = data[2]
            end
        end)
    end

    table.clear(textureOriginals)
end

-- =========================================
-- REAL SHOT RECOLORING
-- =========================================

local shotUntil = 0

local function isShotEffect(obj)
    return obj:IsA("Beam")
        or obj:IsA("Trail")
        or obj:IsA("ParticleEmitter")
end

local function recolorShot(obj)
    if not alive or not obj.Parent then
        return
    end

    if not selected and not customShotColorSeq then
        return
    end

    if shotOriginals[obj] == nil then
        local ok,value = pcall(function()
            return obj.Color
        end)

        if not ok then return end
        shotOriginals[obj] = value
    end

    local changing = false

    local function enforce()
        if changing or not alive or not obj.Parent then
            return
        end

        if not selected and not customShotColorSeq then
            return
        end

        changing = true

        pcall(function()
            obj.Color = gradient(selected)
        end)

        changing = false
    end

    enforce()

    if not shotLocks[obj] then
        shotLocks[obj] =
            obj:GetPropertyChangedSignal("Color"):Connect(enforce)
    end
end

local function refreshActiveShots()
    for obj,_ in pairs(shotLocks) do
        if obj and obj.Parent then
            pcall(function()
                obj.Color = gradient(selected)
            end)
        end
    end
end

local function markShot()
    if selected or customShotColorSeq then
        shotUntil = os.clock()+1.5
    end
end

local function watchTool(tool)
    if not tool:IsA("Tool") or watchedTools[tool] then
        return
    end

    watchedTools[tool] = true

    connect(tool.Activated,markShot)

    connect(tool.DescendantAdded,function(obj)
        if (selected or customShotColorSeq) and isShotEffect(obj) then
            task.defer(function()
                if alive and obj.Parent then
                    recolorShot(obj)
                end
            end)
        end
    end)
end

local function watchCharacter(char)
    for _,child in ipairs(char:GetChildren()) do
        watchTool(child)
    end

    connect(char.ChildAdded,watchTool)
end

if LP.Character then
    watchCharacter(LP.Character)
end

connect(LP.CharacterAdded,watchCharacter)

connect(UIS.InputBegan,function(input,processed)
    if processed then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
        or input.KeyCode == Enum.KeyCode.ButtonR2 then
        markShot()
    end
end)

connect(WS.DescendantAdded,function(obj)
    if not alive or not isShotEffect(obj) then
        return
    end

    if not selected and not customShotColorSeq then
        return
    end

    if os.clock() > shotUntil then return end

    task.defer(function()
        if not alive or not obj.Parent then return end

        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local part = obj:FindFirstAncestorWhichIsA("BasePart")

        if root and part then
            if (root.Position-part.Position).Magnitude > 75 then
                return
            end
        end

        recolorShot(obj)
    end)
end)

local function restoreShots()
    for _,c in pairs(shotLocks) do
        pcall(function() c:Disconnect() end)
    end

    table.clear(shotLocks)

    for obj,value in pairs(shotOriginals) do
        pcall(function()
            if obj.Parent then
                obj.Color = value
            end
        end)
    end

    table.clear(shotOriginals)
end

-- =========================================
-- EQUIPPED GUN
-- =========================================

local function equippedGun()
    local char = LP.Character
    if not char then return nil end

    local tool = char:FindFirstChildOfClass("Tool")

    if tool then
        local handle = tool:FindFirstChild("Handle")

        if handle and handle:IsA("BasePart") then
            return handle
        end

        local part = tool:FindFirstChildWhichIsA("BasePart",true)
        if part then return part end
    end

    local ref = char:FindFirstChild("DisplayRefGun",true)

    if ref and ref:IsA("ObjectValue") and ref.Value then
        if ref.Value:IsA("BasePart") then
            return ref.Value
        end

        return ref.Value:FindFirstChildWhichIsA("BasePart",true)
    end

    local gun = char:FindFirstChild("Gun",true)

    if gun then
        if gun:IsA("BasePart") then return gun end
        return gun:FindFirstChildWhichIsA("BasePart",true)
    end

    return nil
end

-- =========================================
-- BLACKSCOPE SMOKE
-- =========================================

local function clearSmoke()
    for _,obj in ipairs(smokeVisuals) do
        pcall(function() obj:Destroy() end)
    end

    table.clear(smokeVisuals)
end

local function createSmoke()
    clearSmoke()

    if not selected
        or selected.name ~= "BlackScope (Void)" then
        return
    end

    local gun = equippedGun()
    if not gun then return end

    local scopePart = gun
    local tool = gun:FindFirstAncestorOfClass("Tool")

    if tool then
        for _,obj in ipairs(tool:GetDescendants()) do
            if obj:IsA("BasePart")
                and (
                    obj.Name:lower():find("scope",1,true)
                    or obj.Name:lower():find("sight",1,true)
                ) then
                scopePart = obj
                break
            end
        end
    end

    local a = make("Attachment",scopePart,{
        Name = "ZyiksBlackSmokeAttachment"
    })

    table.insert(smokeVisuals,a)

    make("ParticleEmitter",a,{
        Name = "ZyiksBlackSmoke",
        Texture = "rbxasset://textures/particles/smoke_main.dds",
        Color = ColorSequence.new(BLACK),
        Rate = 2,
        Lifetime = NumberRange.new(0.5,0.85),
        Speed = NumberRange.new(0.1,0.35),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0,0.1),
            NumberSequenceKeypoint.new(1,0.3)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0,0.6),
            NumberSequenceKeypoint.new(1,1)
        }),
        LightEmission = 0,
        Enabled = true
    })
end

local function activateScope(scope)
    restoreTextures()
    restoreShots()
    clearSmoke()

    selected = scope
    scanGuns()

    local gun = equippedGun()

    if gun then
        local tool = gun:FindFirstAncestorOfClass("Tool")

        if tool then
            for _,obj in ipairs(tool:GetDescendants()) do
                if isShotEffect(obj) then
                    recolorShot(obj)
                end
            end
        end
    end

    if scope.name == "BlackScope (Void)" then
        createSmoke()
    end
end

-- =========================================
-- MOBILE-SAFE UI
-- =========================================

local gui = make("ScreenGui",PG,{
    Name = "ZyiksRecolorV49",
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    DisplayOrder = 300,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local launcher = make("ImageButton",gui,{
    Size = UDim2.fromOffset(62,62),
    Position = UDim2.fromOffset(14,180),
    BackgroundColor3 = PURPLE_ROYAL,
    BackgroundTransparency = 0.25,
    Image = CHRISTMAS,
    ScaleType = Enum.ScaleType.Fit,
    AutoButtonColor = true,
    ZIndex = 50
})

corner(launcher,18)
stroke(launcher,PURPLE_LILAC,2)

local panel = make("Frame",gui,{
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5),
    Size = UDim2.fromOffset(PANEL_W,PANEL_H),
    BackgroundColor3 = PURPLE_DARK,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 1
})

corner(panel,20)
stroke(panel,PURPLE_NEON,2)

local panelScale = make("UIScale",panel,{
    Scale = 1
})

local function viewport()
    local cam = WS.CurrentCamera

    return cam and cam.ViewportSize
        or Vector2.new(800,600)
end

local function fittedScale()
    local v = viewport()

    return math.min(
        1,
        math.max(
            0.25,
            math.min(
                (v.X-20)/PANEL_W,
                (v.Y-40)/PANEL_H
            )
        )
    )
end

local function centerPanel()
    panelScale.Scale = fittedScale()
    panel.Position = UDim2.fromScale(0.5,0.5)
end

local sidebar = make("Frame",panel,{
    Size = UDim2.fromOffset(SIDEBAR_W,PANEL_H),
    BackgroundColor3 = PURPLE_DEEP,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    ZIndex = 2
})

corner(sidebar,18)
stroke(sidebar,PURPLE_ROYAL,1)

local sideTitle = label(sidebar,"Sans",22)
sideTitle.Position = UDim2.fromOffset(6,18)
sideTitle.Size = UDim2.fromOffset(SIDEBAR_W-12,34)
sideTitle.TextColor3 = PURPLE_SOFT
sideTitle.ZIndex = 3

local content = make("Frame",panel,{
    Position = UDim2.fromOffset(SIDEBAR_W,0),
    Size = UDim2.new(1,-SIDEBAR_W,1,0),
    BackgroundTransparency = 1,
    ZIndex = 2
})

local header = make("Frame",content,{
    Size = UDim2.new(1,0,0,65),
    BackgroundTransparency = 1,
    Active = true,
    ZIndex = 4
})

local title = label(header,"♡ VoidScope ♡",20)
title.Position = UDim2.fromOffset(14,12)
title.Size = UDim2.new(1,-66,0,38)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = PURPLE_SOFT
title.ZIndex = 5

local close = button(header,"×")
close.Position = UDim2.new(1,-42,0,15)
close.Size = UDim2.fromOffset(32,32)
close.BackgroundColor3 = PURPLE_ROYAL
close.BackgroundTransparency = 0.2
close.TextColor3 = WHITE
close.TextSize = 23
close.ZIndex = 10

local pages = {}
local navButtons = {}

local navColors = {
    VoidScope = PURPLE_LAVENDER,
    GingerScope = PURPLE_LILAC,
    Recolores = PURPLE_SOFT,
    Themes = PURPLE_LAVENDER
}

local function selectPage(name)
    for pageName,page in pairs(pages) do
        page.Visible = pageName == name

        navButtons[pageName].BackgroundColor3 =
            pageName == name and PURPLE_NEON or navColors[pageName]
        navButtons[pageName].TextColor3 =
            pageName == name and WHITE or PURPLE_TEXT_DARK
    end

    title.Text = "♡ "..name.." ♡"
end

for i,name in ipairs({
    "VoidScope",
    "GingerScope",
    "Recolores",
    "Themes"
}) do
    local nav = button(sidebar,"♡ "..name)

    nav.Position = UDim2.fromOffset(
        8,72+(i-1)*50
    )
    nav.Size = UDim2.new(1,-16,0,42)
    nav.BackgroundColor3 = navColors[name]
    nav.ZIndex = 5

    navButtons[name] = nav

    local page = make("Frame",content,{
        Position = UDim2.fromOffset(10,66),
        Size = UDim2.new(1,-20,1,-78),
        BackgroundColor3 = PURPLE_DEEP,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 3
    })

    corner(page,14)
    stroke(page,PURPLE_ROYAL,1)

    pages[name] = page

    connect(nav.Activated,function()
        selectPage(name)
    end)
end

local function scrolling(parent,pos,size)
    local scroll = make("ScrollingFrame",parent,{
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = PURPLE_NEON,
        CanvasSize = UDim2.fromOffset(0,0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ZIndex = 6
    })

    make("UIListLayout",scroll,{
        Padding = UDim.new(0,7),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    return scroll
end

-- =========================================
-- BLACKSCOPE PASSCODE
-- =========================================

local lock = make("Frame",gui,{
    Size = UDim2.fromScale(1,1),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 100
})

local lockTitle = label(
    lock,
    "BLACKSCOPE // VOID ACCESS",
    24
)

lockTitle.AnchorPoint = Vector2.new(0.5,0.5)
lockTitle.Position = UDim2.fromScale(0.5,0.34)
lockTitle.Size = UDim2.new(0.9,0,0,55)
lockTitle.TextColor3 = WHITE
lockTitle.ZIndex = 101

local passcode = make("TextBox",lock,{
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.51),
    Size = UDim2.new(0.7,0,0,48),
    BackgroundColor3 = rgb(25,25,25),
    TextColor3 = WHITE,
    PlaceholderText = "ENTER PASSCODE",
    PlaceholderColor3 = rgb(130,130,130),
    Text = "",
    Font = FONT,
    TextSize = 19,
    ClearTextOnFocus = false,
    ZIndex = 102
})

corner(passcode,10)

make("UISizeConstraint",passcode,{
    MaxSize = Vector2.new(300,48)
})

local unlock = button(lock,"UNLOCK")
unlock.AnchorPoint = Vector2.new(0.5,0.5)
unlock.Position = UDim2.fromScale(0.5,0.62)
unlock.Size = UDim2.new(0.7,0,0,44)
unlock.BackgroundColor3 = rgb(50,50,50)
unlock.BackgroundTransparency = 0
unlock.TextColor3 = WHITE
unlock.ZIndex = 102

make("UISizeConstraint",unlock,{
    MaxSize = Vector2.new(300,44)
})

local cancel = button(lock,"CANCEL")
cancel.AnchorPoint = Vector2.new(0.5,0.5)
cancel.Position = UDim2.fromScale(0.5,0.72)
cancel.Size = UDim2.new(0.7,0,0,40)
cancel.BackgroundColor3 = rgb(35,35,35)
cancel.BackgroundTransparency = 0
cancel.TextColor3 = WHITE
cancel.ZIndex = 102

make("UISizeConstraint",cancel,{
    MaxSize = Vector2.new(300,40)
})

local lockStatus = label(lock,"",15)
lockStatus.AnchorPoint = Vector2.new(0.5,0.5)
lockStatus.Position = UDim2.fromScale(0.5,0.82)
lockStatus.Size = UDim2.new(0.9,0,0,35)
lockStatus.TextColor3 = rgb(255,75,75)
lockStatus.ZIndex = 102

local pendingBlack = nil

local function openLock(scope)
    pendingBlack = scope
    passcode.Text = ""
    lockStatus.Text = ""
    lock.Visible = true
end

local function checkPasscode()
    if passcode.Text == "Black" then
        lock.Visible = false

        if pendingBlack then
            activateScope(pendingBlack)
        end

        pendingBlack = nil
    else
        lockStatus.Text = "INCORRECT PASSCODE"
        passcode.Text = ""
    end
end

connect(unlock.Activated,checkPasscode)

connect(passcode.FocusLost,function(enter)
    if enter then checkPasscode() end
end)

connect(cancel.Activated,function()
    lock.Visible = false
    pendingBlack = nil
    passcode.Text = ""
end)

-- =========================================
-- SCOPE LISTS
-- =========================================

local scopeButtons = {}
local categoryLists = {}
local categorySearchBoxes = {}

local function highlightScope(scope)
    for item,entry in pairs(scopeButtons) do
        local active = (item == scope)
        entry.button.BackgroundColor3 =
            active and PURPLE_NEON or entry.baseColor
        entry.button.TextColor3 =
            active and WHITE or PURPLE_TEXT_DARK
    end
end

local function createScopeButton(category,scope)
    local list = categoryLists[category]
    if not list then return end

    local i = #scopes[category]
    local rowColor = (i % 2 == 0) and PURPLE_LILAC or PURPLE_LAVENDER
    local b = button(list,"♡ "..scope.name)

    b.Size = UDim2.new(1,-6,0,43)
    b.LayoutOrder = i
    b.BackgroundColor3 = rowColor
    b.BackgroundTransparency = 0.25
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.ZIndex = 7

    local swatch = make("Frame",b,{
        Size = UDim2.fromOffset(42,17),
        Position = UDim2.new(1,-50,0.5,-8),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 8
    })

    corner(swatch,7)

    make("UIGradient",swatch,{
        Color = scopeSwatchGradient(scope)
    })

    scopeButtons[scope] = {
        button = b,
        baseColor = rowColor
    }

    local box = categorySearchBoxes[category]
    if box and box.Text ~= "" then
        b.Visible = scope.name:lower():find(box.Text:lower(),1,true) ~= nil
    end

    connect(b.Activated,function()
        if scope.name == "BlackScope (Void)" then
            openLock(scope)
        else
            activateScope(scope)
            highlightScope(scope)
        end
    end)
end

for _,category in ipairs({V,G}) do
    local page = pages[category]

    local search = make("TextBox",page,{
        Position = UDim2.fromOffset(9,9),
        Size = UDim2.new(1,-18,0,36),
        BackgroundColor3 = PURPLE_SOFT,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        PlaceholderText = "♡ Search "..category.."...",
        PlaceholderColor3 = PURPLE_MUTED,
        Text = "",
        TextColor3 = PURPLE_TEXT_DARK,
        Font = FONT,
        TextSize = 13,
        ClearTextOnFocus = false,
        ZIndex = 7
    })

    corner(search,12)
    stroke(search,PURPLE_LILAC,1.2)
    categorySearchBoxes[category] = search

    local list = scrolling(
        page,
        UDim2.fromOffset(9,54),
        UDim2.new(1,-18,1,-63)
    )
    categoryLists[category] = list

    for _,scope in ipairs(scopes[category]) do
        createScopeButton(category,scope)
    end

    connect(search:GetPropertyChangedSignal("Text"),function()
        local query = search.Text:lower()

        for _,scope in ipairs(scopes[category]) do
            local entry = scopeButtons[scope]
            if entry then
                entry.button.Visible =
                    query == ""
                    or scope.name:lower():find(
                        query,1,true
                    ) ~= nil
            end
        end
    end)
end

-- Cargar recolores guardados anteriormente
for _,item in ipairs(savedCustomScopes) do
    if type(item) == "table" and item.id and item.name then
        add(V,tostring(item.name),tostring(item.id),PURPLE_ROYAL,PURPLE_NEON,PURPLE_LILAC)
        createScopeButton(V,scopes[V][#scopes[V]])
    end
end

-- =========================================
-- APARTADO RECOLORES (IDs + COLOR DISPARO)
-- =========================================

local recoloresPage = pages.Recolores
local customCount = #savedCustomScopes

local customNameInput = make("TextBox",recoloresPage,{
    Position = UDim2.fromOffset(12,14),
    Size = UDim2.new(1,-24,0,38),
    BackgroundColor3 = PURPLE_SOFT,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    PlaceholderText = "Nombre del recolor (opcional)...",
    PlaceholderColor3 = PURPLE_MUTED,
    Text = "",
    TextColor3 = PURPLE_TEXT_DARK,
    Font = FONT,
    TextSize = 13,
    ClearTextOnFocus = false,
    ZIndex = 7
})

corner(customNameInput,12)
stroke(customNameInput,PURPLE_LILAC,1.2)

local customIdInput = make("TextBox",recoloresPage,{
    Position = UDim2.fromOffset(12,60),
    Size = UDim2.new(1,-24,0,42),
    BackgroundColor3 = PURPLE_SOFT,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    PlaceholderText = "Escribe aquí el ID del recolor...",
    PlaceholderColor3 = PURPLE_MUTED,
    Text = "",
    TextColor3 = PURPLE_TEXT_DARK,
    Font = FONT,
    TextSize = 14,
    ClearTextOnFocus = false,
    ZIndex = 7
})

corner(customIdInput,12)
stroke(customIdInput,PURPLE_NEON,1.4)

local applyRecolorBtn = button(recoloresPage,"aplicar recolor")
applyRecolorBtn.Position = UDim2.fromOffset(12,110)
applyRecolorBtn.Size = UDim2.new(1,-24,0,42)
applyRecolorBtn.BackgroundColor3 = PURPLE_NEON
applyRecolorBtn.BackgroundTransparency = 0.1
applyRecolorBtn.TextColor3 = WHITE
applyRecolorBtn.TextSize = 15

local shotColorSection = make("Frame",recoloresPage,{
    Position = UDim2.fromOffset(12,162),
    Size = UDim2.new(1,-24,0,118),
    BackgroundColor3 = PURPLE_ROYAL,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    ZIndex = 6
})

corner(shotColorSection,13)
stroke(shotColorSection,PURPLE_LILAC,1.2)

local shotColorLabel = label(shotColorSection,"Color del disparo:",14)
shotColorLabel.Position = UDim2.fromOffset(10,8)
shotColorLabel.Size = UDim2.new(1,-20,0,24)
shotColorLabel.TextXAlignment = Enum.TextXAlignment.Left
shotColorLabel.TextColor3 = PURPLE_SOFT

local shotColorCycleBtn = button(
    shotColorSection,
    "Disparo: "..shotColorOptions[shotColorIndex].name
)
shotColorCycleBtn.Position = UDim2.fromOffset(10,36)
shotColorCycleBtn.Size = UDim2.new(1,-20,0,34)
shotColorCycleBtn.BackgroundColor3 = PURPLE_LAVENDER
shotColorCycleBtn.TextColor3 = PURPLE_TEXT_DARK

local shotQuickScroll = make("ScrollingFrame",shotColorSection,{
    Position = UDim2.fromOffset(10,76),
    Size = UDim2.new(1,-20,0,34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = PURPLE_LILAC,
    CanvasSize = UDim2.fromOffset(0,0),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollingDirection = Enum.ScrollingDirection.X,
    ZIndex = 7
})

make("UIListLayout",shotQuickScroll,{
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0,6),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local function applyShotColorOption(idx)
    shotColorIndex = idx
    local opt = shotColorOptions[shotColorIndex]
    customShotColorSeq = opt.seq
    shotColorCycleBtn.Text = "Disparo: "..opt.name
    refreshActiveShots()
end

for idx,opt in ipairs(shotColorOptions) do
    local chip = button(shotQuickScroll,opt.name)
    chip.Size = UDim2.fromOffset(118,28)
    chip.LayoutOrder = idx
    chip.BackgroundColor3 = (idx % 2 == 0) and PURPLE_LILAC or PURPLE_SOFT

    connect(chip.Activated,function()
        applyShotColorOption(idx)
    end)
end

connect(shotColorCycleBtn.Activated,function()
    local nextIdx = (shotColorIndex % #shotColorOptions) + 1
    applyShotColorOption(nextIdx)
end)

local recolorStatus = label(recoloresPage,"Recolores guardados: "..#savedCustomScopes,13)
recolorStatus.Position = UDim2.fromOffset(12,288)
recolorStatus.Size = UDim2.new(1,-24,0,28)
recolorStatus.TextColor3 = PURPLE_LAVENDER

local function sanitizeAssetId(raw)
    local cleaned = tostring(raw or ""):gsub("rbxassetid://",""):gsub("%D","")
    return cleaned
end

connect(applyRecolorBtn.Activated,function()
    local cleanId = sanitizeAssetId(customIdInput.Text)
    if cleanId == "" then
        recolorStatus.Text = "Escribe un ID válido primero"
        recolorStatus.TextColor3 = rgb(255,145,180)
        return
    end

    customCount += 1
    local typedName = customNameInput.Text:gsub("^%s+",""):gsub("%s+$","")
    local finalName = typedName ~= "" and typedName or ("CustomScope #"..customCount)

    table.insert(savedCustomScopes,{
        name = finalName,
        id = cleanId
    })
    persistCustomScopes()

    add(V,finalName,cleanId,PURPLE_ROYAL,PURPLE_NEON,PURPLE_LILAC)
    local newScope = scopes[V][#scopes[V]]
    createScopeButton(V,newScope)

    activateScope(newScope)
    highlightScope(newScope)

    customIdInput.Text = ""
    customNameInput.Text = ""
    recolorStatus.Text = "Guardado y aplicado: "..finalName.." ("..cleanId..")"
    recolorStatus.TextColor3 = PURPLE_SOFT
end)

-- =========================================
-- THEMES & BOTÓN
-- =========================================

local purpleThemes = {
    ["Uva Real"] = {
        panel = rgb(45,18,75),
        sidebar = rgb(75,32,125),
        nav = rgb(146,72,235)
    },
    ["Lavanda Nocturna"] = {
        panel = rgb(54,24,92),
        sidebar = rgb(88,42,148),
        nav = rgb(168,108,248)
    },
    ["Violeta Amatista"] = {
        panel = rgb(62,16,88),
        sidebar = rgb(104,34,142),
        nav = rgb(182,78,238)
    },
    ["Morado Galaxia"] = {
        panel = rgb(34,14,64),
        sidebar = rgb(62,28,112),
        nav = rgb(124,62,215)
    },
    ["Lila Pastel"] = {
        panel = rgb(84,48,136),
        sidebar = rgb(118,74,178),
        nav = rgb(192,148,252)
    },
    ["Ciruela Intenso"] = {
        panel = rgb(72,18,68),
        sidebar = rgb(112,32,108),
        nav = rgb(195,72,188)
    }
}

local hideButtonBtn = button(pages.Themes,"Ocultar botón")
hideButtonBtn.Position = UDim2.fromOffset(9,9)
hideButtonBtn.Size = UDim2.new(1,-18,0,40)
hideButtonBtn.BackgroundColor3 = PURPLE_NEON
hideButtonBtn.TextColor3 = WHITE

local themeList = scrolling(
    pages.Themes,
    UDim2.fromOffset(9,56),
    UDim2.new(1,-18,1,-65)
)

for idx,name in ipairs({
    "Uva Real",
    "Lavanda Nocturna",
    "Violeta Amatista",
    "Morado Galaxia",
    "Lila Pastel",
    "Ciruela Intenso"
}) do
    local b = button(themeList,name)
    b.Size = UDim2.new(1,-6,0,43)
    b.BackgroundColor3 = (idx % 2 == 0) and PURPLE_LILAC or PURPLE_LAVENDER

    connect(b.Activated,function()
        local t = purpleThemes[name]

        panel.BackgroundColor3 = t.panel
        sidebar.BackgroundColor3 = t.sidebar
        panel.BackgroundTransparency = 0.35
        sidebar.BackgroundTransparency = 0.35

        for _,nav in pairs(navButtons) do
            nav.BackgroundColor3 = t.nav
            nav.TextColor3 = WHITE
        end
    end)
end

-- =========================================
-- FIXED OPEN / CLOSE
-- =========================================

local function show(visible)
    if visible then
        panelScale.Scale = fittedScale()
        panel.Visible = true
    else
        panel.Visible = false
    end
end

connect(hideButtonBtn.Activated,function()
    launcher.Visible = not launcher.Visible
    hideButtonBtn.Text = launcher.Visible and "Ocultar botón" or "Mostrar botón"
end)

connect(close.Activated,function()
    show(false)
end)

connect(UIS.InputBegan,function(input,processed)
    if not processed
        and input.KeyCode == Enum.KeyCode.RightShift then
        show(not panel.Visible)
    end
end)

-- =========================================
-- DRAGGING (BOTÓN LIBRE POR TODA LA PANTALLA + VENTANA)
-- =========================================

local function dragControl(target,handle,isLauncher)
    local active = false
    local dragInput = nil
    local startInput = nil
    local startPosition = nil
    local moved = false

    connect(handle.InputBegan,function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~=
                Enum.UserInputType.MouseButton1 then
            return
        end

        active = true
        dragInput = input
        startInput = input.Position
        startPosition = target.Position
        moved = false
    end)

    connect(UIS.InputChanged,function(input)
        if not active then return end

        if input ~= dragInput
            and input.UserInputType ~=
                Enum.UserInputType.MouseMovement then
            return
        end

        local delta = input.Position-startInput

        if delta.Magnitude > 8 then
            moved = true
        end

        if not moved then return end

        local v = viewport()

        if isLauncher then
            local x = startPosition.X.Offset+delta.X
            local y = startPosition.Y.Offset+delta.Y

            -- Permite moverlo por todos lados y meterlo en cualquier esquina
            target.Position = UDim2.fromOffset(
                math.clamp(x,-42,math.max(-42,v.X-20)),
                math.clamp(y,-42,math.max(-42,v.Y-20))
            )
        else
            local scale = panelScale.Scale
            local halfW = PANEL_W*scale*0.5
            local halfH = PANEL_H*scale*0.5

            local centerX = v.X*startPosition.X.Scale
                +startPosition.X.Offset+delta.X

            local centerY = v.Y*startPosition.Y.Scale
                +startPosition.Y.Offset+delta.Y

            centerX = math.clamp(
                centerX,
                halfW*0.35,
                math.max(halfW*0.35,v.X-halfW*0.35)
            )

            centerY = math.clamp(
                centerY,
                halfH*0.25,
                math.max(halfH*0.25,v.Y-halfH*0.25)
            )

            target.Position = UDim2.fromOffset(
                centerX,centerY
            )
        end
    end)

    connect(UIS.InputEnded,function(input)
        if not active then return end

        if input ~= dragInput
            and input.UserInputType ~=
                Enum.UserInputType.MouseButton1 then
            return
        end

        active = false
        dragInput = nil

        if isLauncher and not moved then
            show(not panel.Visible)
        end
    end)
end

dragControl(panel,header,false)
dragControl(launcher,launcher,true)

-- =========================================
-- SCREEN RESIZE SAFETY
-- =========================================

local lastViewport = viewport()

connect(RS.Heartbeat,function()
    if not alive then return end

    local current = viewport()

    if current ~= lastViewport then
        lastViewport = current
        panelScale.Scale = fittedScale()
    end
end)

-- =========================================
-- LIVE GUN UPDATES
-- =========================================

local scanTimer = 0
local visualTimer = 0
local lastGun = nil

connect(RS.Heartbeat,function(dt)
    if not alive then return end

    scanTimer += dt
    visualTimer += dt

    if visualTimer >= 0.2 then
        visualTimer = 0

        local gun = equippedGun()

        if gun ~= lastGun then
            lastGun = gun

            if selected
                and selected.name == "BlackScope (Void)" then
                createSmoke()
            end
        end
    end

    if scanTimer >= 0.5 then
        scanTimer = 0

        if selected then
            scanGuns()
        end

        for obj,c in pairs(shotLocks) do
            if not obj.Parent then
                c:Disconnect()
                shotLocks[obj] = nil
                shotOriginals[obj] = nil
            end
        end
    end
end)

connect(LP.CharacterAdded,function(char)
    lastGun = nil
    clearSmoke()

    task.delay(0.5,function()
        if alive then
            scanGuns()

            if selected
                and selected.name == "BlackScope (Void)" then
                createSmoke()
            end
        end
    end)
end)

-- =========================================
-- CLEANUP
-- =========================================

local function cleanup()
    if not alive then return end
    alive = false

    clearSmoke()
    restoreTextures()
    restoreShots()

    for _,c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end

    gui:Destroy()
end

ENV.ZyiksRecolorCleanup = cleanup

-- =========================================
-- START
-- =========================================

selectPage("VoidScope")
centerPanel()

print("[ZYIKS RECOLOR V49 - SANS PURPLE EDITION] Loaded ♡")
print("VoidScopes:",#scopes.VoidScope)
print("GingerScopes:",#scopes.GingerScope)
print("Total:",#scopes.VoidScope+#scopes.GingerScope)
print("Mobile-safe UI enabled")
