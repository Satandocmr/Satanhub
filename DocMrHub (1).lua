--[[
    Doc&mrHub - Versão Simples
    Apenas: UI do Hub + Sistema de Tags + Owner Room (gerenciar cargos)
    Tecla G = abrir/fechar
]]

if _G.DocMrHubLoaded then _G.DocMrHubLoaded:Destroy() end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

------------------------------------------------------------
-- CONFIGURAÇÃO DE CARGOS
------------------------------------------------------------
-- rank => { color = Color3, priority = number (maior = mais alto) }
local RANK_INFO = {
    Owner     = { color = Color3.fromRGB(0, 0, 0),       priority = 100 },
    Dev       = { color = Color3.fromRGB(150, 0, 220),   priority = 80  },
    Admin     = { color = Color3.fromRGB(220, 30, 30),   priority = 70  },
    Marketing = { color = Color3.fromRGB(30, 200, 60),   priority = 60  },
    MVP       = { color = Color3.fromRGB(40, 110, 240),  priority = 50  },
    VIP       = { color = Color3.fromRGB(245, 210, 40),  priority = 40  },
}

local RANK_ORDER = {"Owner", "Dev", "Admin", "Marketing", "MVP", "VIP"}

-- DONOS FIXOS (não podem ser removidos)
local OWNERS = {
    ["josejojobr12344"] = true,
    ["merxgfas"] = true,
}

-- Cargos atribuídos em runtime: ["nickdoroblox"] = "Admin"
local ASSIGNED = {}

local function getRank(name)
    name = string.lower(name)
    for owner,_ in pairs(OWNERS) do
        if string.lower(owner) == name then return "Owner" end
    end
    return ASSIGNED[name]
end

local function isOwner(plr)
    return OWNERS[string.lower(plr.Name)] == true
end

------------------------------------------------------------
-- SISTEMA DE TAGS
------------------------------------------------------------
local function removeTag(char)
    local h = char:FindFirstChild("Head")
    if h then
        local old = h:FindFirstChild("DocMrTag")
        if old then old:Destroy() end
    end
end

local function applyTag(plr)
    local char = plr.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    removeTag(char)

    local rank = getRank(plr.Name)
    if not rank then return end
    local info = RANK_INFO[rank]
    if not info then return end

    local bg = Instance.new("BillboardGui")
    bg.Name = "DocMrTag"
    bg.Adornee = head
    bg.Size = UDim2.new(0, 160, 0, 28)
    bg.StudsOffset = Vector3.new(0, 1.2, 0) -- pouco acima da cabeça
    bg.AlwaysOnTop = true
    bg.Parent = head

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 16
    lbl.Text = rank
    lbl.TextColor3 = info.color
    lbl.TextStrokeTransparency = 0.2
    lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    lbl.Parent = bg
end

local function hookCharacter(plr)
    local function onChar(c)
        task.wait(0.5)
        applyTag(plr)
    end
    if plr.Character then onChar(plr.Character) end
    plr.CharacterAdded:Connect(onChar)
end

local function refreshAllTags()
    for _,p in ipairs(Players:GetPlayers()) do
        if p.Character then applyTag(p) end
    end
end

for _,p in ipairs(Players:GetPlayers()) do hookCharacter(p) end
Players.PlayerAdded:Connect(hookCharacter)

------------------------------------------------------------
-- INTERFACE (UI)
------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "DocMrHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
_G.DocMrHubLoaded = gui

local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not ok then gui.Parent = LP:WaitForChild("PlayerGui") end

-- Cores tema (preto + vermelho sangue)
local C_BG     = Color3.fromRGB(15, 15, 18)
local C_PANEL  = Color3.fromRGB(22, 22, 26)
local C_ACCENT = Color3.fromRGB(170, 20, 30)
local C_TEXT   = Color3.fromRGB(235, 235, 240)
local C_MUTE   = Color3.fromRGB(140, 140, 150)

-- ====== JANELA PRINCIPAL ======
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 560, 0, 360)
main.Position = UDim2.new(0.5, -280, 0.5, -180)
main.BackgroundColor3 = C_BG
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local mc = Instance.new("UICorner", main); mc.CornerRadius = UDim.new(0, 10)
local ms = Instance.new("UIStroke", main)
ms.Color = C_ACCENT; ms.Thickness = 1.5; ms.Transparency = 0.3

-- Topbar
local top = Instance.new("Frame", main)
top.Size = UDim2.new(1, 0, 0, 38)
top.BackgroundColor3 = C_PANEL
top.BorderSizePixel = 0
local tc = Instance.new("UICorner", top); tc.CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel", top)
title.BackgroundTransparency = 1
title.Position = UDim2.new(0, 14, 0, 0)
title.Size = UDim2.new(1, -90, 1, 0)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = C_TEXT
title.Text = "Doc&mrHub"

local accentDot = Instance.new("Frame", top)
accentDot.Size = UDim2.new(0, 8, 0, 8)
accentDot.Position = UDim2.new(0, 130, 0.5, -4)
accentDot.BackgroundColor3 = C_ACCENT
accentDot.BorderSizePixel = 0
local dc = Instance.new("UICorner", accentDot); dc.CornerRadius = UDim.new(1, 0)

local closeBtn = Instance.new("TextButton", top)
closeBtn.Size = UDim2.new(0, 32, 0, 24)
closeBtn.Position = UDim2.new(1, -40, 0.5, -12)
closeBtn.BackgroundColor3 = C_ACCENT
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = C_TEXT
closeBtn.Text = "X"
local cc = Instance.new("UICorner", closeBtn); cc.CornerRadius = UDim.new(0, 6)

-- Sidebar (abas)
local side = Instance.new("Frame", main)
side.Position = UDim2.new(0, 0, 0, 38)
side.Size = UDim2.new(0, 140, 1, -38)
side.BackgroundColor3 = C_PANEL
side.BorderSizePixel = 0

local sideList = Instance.new("UIListLayout", side)
sideList.Padding = UDim.new(0, 6)
sideList.SortOrder = Enum.SortOrder.LayoutOrder
local sidePad = Instance.new("UIPadding", side)
sidePad.PaddingTop = UDim.new(0, 10)
sidePad.PaddingLeft = UDim.new(0, 10)
sidePad.PaddingRight = UDim.new(0, 10)

-- Conteúdo
local content = Instance.new("Frame", main)
content.Position = UDim2.new(0, 140, 0, 38)
content.Size = UDim2.new(1, -140, 1, -38)
content.BackgroundTransparency = 1

local pages = {}
local function makePage(name)
    local p = Instance.new("Frame", content)
    p.Name = name
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.Visible = false
    pages[name] = p
    return p
end

local activeTabBtn
local function makeTab(name, label, ownerOnly)
    local b = Instance.new("TextButton", side)
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = C_BG
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    b.TextColor3 = C_MUTE
    b.Text = label
    b.AutoButtonColor = false
    local bc = Instance.new("UICorner", b); bc.CornerRadius = UDim.new(0, 6)

    if ownerOnly and not isOwner(LP) then
        b.Visible = false
    end

    b.MouseButton1Click:Connect(function()
        for _,pg in pairs(pages) do pg.Visible = false end
        pages[name].Visible = true
        if activeTabBtn then
            activeTabBtn.BackgroundColor3 = C_BG
            activeTabBtn.TextColor3 = C_MUTE
        end
        b.BackgroundColor3 = C_ACCENT
        b.TextColor3 = C_TEXT
        activeTabBtn = b
    end)
    return b
end

------------------------------------------------------------
-- PAGE: HOME
------------------------------------------------------------
local home = makePage("Home")
local homePad = Instance.new("UIPadding", home)
homePad.PaddingTop = UDim.new(0, 20)
homePad.PaddingLeft = UDim.new(0, 20)
homePad.PaddingRight = UDim.new(0, 20)

local welcome = Instance.new("TextLabel", home)
welcome.BackgroundTransparency = 1
welcome.Size = UDim2.new(1, 0, 0, 30)
welcome.Font = Enum.Font.GothamBlack
welcome.TextSize = 22
welcome.TextXAlignment = Enum.TextXAlignment.Left
welcome.TextColor3 = C_TEXT
welcome.Text = "Bem-vindo ao Doc&mrHub"

local sub = Instance.new("TextLabel", home)
sub.BackgroundTransparency = 1
sub.Position = UDim2.new(0, 0, 0, 36)
sub.Size = UDim2.new(1, 0, 0, 20)
sub.Font = Enum.Font.Gotham
sub.TextSize = 13
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = C_MUTE
sub.Text = "Tecla G para abrir/fechar o menu."

local userInfo = Instance.new("TextLabel", home)
userInfo.BackgroundTransparency = 1
userInfo.Position = UDim2.new(0, 0, 0, 80)
userInfo.Size = UDim2.new(1, 0, 0, 20)
userInfo.Font = Enum.Font.GothamSemibold
userInfo.TextSize = 14
userInfo.TextXAlignment = Enum.TextXAlignment.Left
userInfo.TextColor3 = C_TEXT
userInfo.Text = "Você: " .. LP.Name .. "  |  Cargo: " .. (getRank(LP.Name) or "Nenhum")

------------------------------------------------------------
-- PAGE: OWNER ROOM
------------------------------------------------------------
local owner = makePage("Owner")
local ownPad = Instance.new("UIPadding", owner)
ownPad.PaddingTop = UDim.new(0, 16)
ownPad.PaddingLeft = UDim.new(0, 16)
ownPad.PaddingRight = UDim.new(0, 16)
ownPad.PaddingBottom = UDim.new(0, 16)

local ownTitle = Instance.new("TextLabel", owner)
ownTitle.BackgroundTransparency = 1
ownTitle.Size = UDim2.new(1, 0, 0, 24)
ownTitle.Font = Enum.Font.GothamBlack
ownTitle.TextSize = 18
ownTitle.TextXAlignment = Enum.TextXAlignment.Left
ownTitle.TextColor3 = C_TEXT
ownTitle.Text = "Owner Room — Gerenciar Cargos"

-- Input nick + dropdown rank + botão
local row = Instance.new("Frame", owner)
row.Position = UDim2.new(0, 0, 0, 36)
row.Size = UDim2.new(1, 0, 0, 36)
row.BackgroundTransparency = 1

local nickBox = Instance.new("TextBox", row)
nickBox.Size = UDim2.new(0, 200, 1, 0)
nickBox.BackgroundColor3 = C_PANEL
nickBox.BorderSizePixel = 0
nickBox.Font = Enum.Font.Gotham
nickBox.TextSize = 13
nickBox.TextColor3 = C_TEXT
nickBox.PlaceholderText = "@nickdoroblox"
nickBox.PlaceholderColor3 = C_MUTE
nickBox.Text = ""
nickBox.ClearTextOnFocus = false
local nbc = Instance.new("UICorner", nickBox); nbc.CornerRadius = UDim.new(0, 6)
local nbp = Instance.new("UIPadding", nickBox)
nbp.PaddingLeft = UDim.new(0, 10)

-- Dropdown simples (ciclo entre cargos)
local rankBtn = Instance.new("TextButton", row)
rankBtn.Position = UDim2.new(0, 210, 0, 0)
rankBtn.Size = UDim2.new(0, 130, 1, 0)
rankBtn.BackgroundColor3 = C_PANEL
rankBtn.BorderSizePixel = 0
rankBtn.Font = Enum.Font.GothamSemibold
rankBtn.TextSize = 13
rankBtn.TextColor3 = C_TEXT
rankBtn.Text = "Cargo: VIP ▼"
local rbc = Instance.new("UICorner", rankBtn); rbc.CornerRadius = UDim.new(0, 6)

local selectableRanks = {"VIP", "MVP", "Marketing", "Admin", "Dev"}
local rankIdx = 1
rankBtn.MouseButton1Click:Connect(function()
    rankIdx = rankIdx % #selectableRanks + 1
    rankBtn.Text = "Cargo: " .. selectableRanks[rankIdx] .. " ▼"
end)

local applyBtn = Instance.new("TextButton", row)
applyBtn.Position = UDim2.new(0, 350, 0, 0)
applyBtn.Size = UDim2.new(0, 60, 1, 0)
applyBtn.BackgroundColor3 = C_ACCENT
applyBtn.BorderSizePixel = 0
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 13
applyBtn.TextColor3 = C_TEXT
applyBtn.Text = "Dar"
local abc = Instance.new("UICorner", applyBtn); abc.CornerRadius = UDim.new(0, 6)

local removeBtn = Instance.new("TextButton", row)
removeBtn.Position = UDim2.new(0, 416, 0, 0)
removeBtn.Size = UDim2.new(0, 70, 1, 0)
removeBtn.BackgroundColor3 = C_PANEL
removeBtn.BorderSizePixel = 0
removeBtn.Font = Enum.Font.GothamBold
removeBtn.TextSize = 13
removeBtn.TextColor3 = C_TEXT
removeBtn.Text = "Tirar"
local rmc = Instance.new("UICorner", removeBtn); rmc.CornerRadius = UDim.new(0, 6)
local rms = Instance.new("UIStroke", removeBtn); rms.Color = C_ACCENT; rms.Thickness = 1

-- Status
local status = Instance.new("TextLabel", owner)
status.Position = UDim2.new(0, 0, 0, 80)
status.Size = UDim2.new(1, 0, 0, 18)
status.BackgroundTransparency = 1
status.Font = Enum.Function and Enum.Font.Gotham or Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = C_MUTE
status.Text = ""

-- Lista de cargos atribuídos
local listLabel = Instance.new("TextLabel", owner)
listLabel.Position = UDim2.new(0, 0, 0, 104)
listLabel.Size = UDim2.new(1, 0, 0, 18)
listLabel.BackgroundTransparency = 1
listLabel.Font = Enum.Font.GothamSemibold
listLabel.TextSize = 13
listLabel.TextXAlignment = Enum.TextXAlignment.Left
listLabel.TextColor3 = C_TEXT
listLabel.Text = "Cargos atuais:"

local scroll = Instance.new("ScrollingFrame", owner)
scroll.Position = UDim2.new(0, 0, 0, 126)
scroll.Size = UDim2.new(1, 0, 1, -126)
scroll.BackgroundColor3 = C_PANEL
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = C_ACCENT
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local scc = Instance.new("UICorner", scroll); scc.CornerRadius = UDim.new(0, 6)
local scList = Instance.new("UIListLayout", scroll)
scList.Padding = UDim.new(0, 4)
local scPad = Instance.new("UIPadding", scroll)
scPad.PaddingTop = UDim.new(0, 8); scPad.PaddingLeft = UDim.new(0, 10)
scPad.PaddingRight = UDim.new(0, 10); scPad.PaddingBottom = UDim.new(0, 8)

local function refreshList()
    for _,c in ipairs(scroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    local function addRow(nick, rank, fixed)
        local f = Instance.new("Frame", scroll)
        f.Size = UDim2.new(1, 0, 0, 26)
        f.BackgroundColor3 = C_BG
        f.BorderSizePixel = 0
        local fc = Instance.new("UICorner", f); fc.CornerRadius = UDim.new(0, 4)
        local n = Instance.new("TextLabel", f)
        n.BackgroundTransparency = 1
        n.Position = UDim2.new(0, 10, 0, 0)
        n.Size = UDim2.new(0.6, 0, 1, 0)
        n.Font = Enum.Font.Gotham
        n.TextSize = 12
        n.TextXAlignment = Enum.TextXAlignment.Left
        n.TextColor3 = C_TEXT
        n.Text = "@" .. nick
        local r = Instance.new("TextLabel", f)
        r.BackgroundTransparency = 1
        r.Position = UDim2.new(0.6, 0, 0, 0)
        r.Size = UDim2.new(0.4, -10, 1, 0)
        r.Font = Enum.Font.GothamBold
        r.TextSize = 12
        r.TextXAlignment = Enum.TextXAlignment.Right
        r.TextColor3 = (RANK_INFO[rank] and RANK_INFO[rank].color) or C_MUTE
        r.Text = rank .. (fixed and " (fixo)" or "")
    end
    for nick,_ in pairs(OWNERS) do addRow(nick, "Owner", true) end
    for nick, rank in pairs(ASSIGNED) do addRow(nick, rank, false) end
end

applyBtn.MouseButton1Click:Connect(function()
    local nick = nickBox.Text:gsub("@", ""):gsub("%s", "")
    if nick == "" then status.Text = "Digite um @nick."; return end
    local lower = string.lower(nick)
    if OWNERS[lower] then status.Text = "Esse user é Owner fixo."; return end
    ASSIGNED[lower] = selectableRanks[rankIdx]
    status.Text = "Cargo " .. selectableRanks[rankIdx] .. " dado para @" .. nick
    refreshList()
    refreshAllTags()
end)

removeBtn.MouseButton1Click:Connect(function()
    local nick = nickBox.Text:gsub("@", ""):gsub("%s", "")
    if nick == "" then status.Text = "Digite um @nick."; return end
    local lower = string.lower(nick)
    if OWNERS[lower] then status.Text = "Não dá pra remover Owner fixo."; return end
    if ASSIGNED[lower] then
        ASSIGNED[lower] = nil
        status.Text = "Cargo removido de @" .. nick
        refreshList()
        refreshAllTags()
    else
        status.Text = "@" .. nick .. " não tem cargo."
    end
end)

------------------------------------------------------------
-- TABS
------------------------------------------------------------
local homeBtn = makeTab("Home", "🏠 Home", false)
local ownBtn  = makeTab("Owner", "👑 Owner Room", true)

-- ativa Home por padrão
pages.Home.Visible = true
homeBtn.BackgroundColor3 = C_ACCENT
homeBtn.TextColor3 = C_TEXT
activeTabBtn = homeBtn

------------------------------------------------------------
-- BOTÃO FLUTUANTE (quando fecha)
------------------------------------------------------------
local float = Instance.new("TextButton", gui)
float.Size = UDim2.new(0, 46, 0, 46)
float.Position = UDim2.new(0, 20, 0.5, -23)
float.BackgroundColor3 = C_ACCENT
float.BorderSizePixel = 0
float.Font = Enum.Font.GothamBlack
float.TextSize = 20
float.TextColor3 = C_TEXT
float.Text = "D"
float.Visible = false
float.Active = true
float.Draggable = true
local fc = Instance.new("UICorner", float); fc.CornerRadius = UDim.new(1, 0)
local fs = Instance.new("UIStroke", float); fs.Color = C_BG; fs.Thickness = 2

local function setOpen(open)
    main.Visible = open
    float.Visible = not open
end

closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
float.MouseButton1Click:Connect(function() setOpen(true) end)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.G then
        setOpen(not main.Visible)
    end
end)

-- Inicializa
refreshList()
task.spawn(function()
    task.wait(1)
    refreshAllTags()
end)

print("[Doc&mrHub] carregado. Tecla G para abrir/fechar.")
