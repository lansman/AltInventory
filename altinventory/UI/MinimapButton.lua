-- Alt Inventory - the minimap button and the addon compartment entry (the
-- addon list button on the minimap). Both open the search window.
--
--   AltInventoryDB.minimap = { angle = degrees around the minimap, hide = true|nil }

local _, ns = ...

local Button = {}
ns.MinimapButton = Button

local RADIAN = math.pi / 180
local DEFAULT_ANGLE = 225
local L = GetLocale() == "ruRU" and {
    search = "Нажмите, чтобы найти вещи персонажей, в банках и почте.",
    total = "Всего",
    warband = "Банк отряда",
    move = "Перетащите для перемещения. ПКМ: настройки.",
    bags = "Показывать деньги персонажей при наведении на монеты в сумке",
    precision = "Точность суммы в подсказках",
    gold = "Золото",
    silver = "Серебро",
    copper = "Медь",
    settings = "Деньги персонажей",
    saved = "Другие персонажи: сумма при последнем входе.",
} or {
    search = "Click to search all your characters, banks and mail.",
    total = "Total",
    warband = "Warband Bank",
    move = "Drag to move. Right-click for settings.",
    bags = "Show character money when hovering over bag coins",
    precision = "Money detail in tooltips",
    gold = "Gold",
    silver = "Silver",
    copper = "Copper",
    settings = "Character money",
    saved = "Other characters: amount at last login.",
}
local ICON = "Interface\\AddOns\\AltInventory\\icon"
local COIN_ICON = {
    gold = "|TInterface\\MoneyFrame\\UI-GoldIcon:15:15:2:0|t ",
    silver = "|TInterface\\MoneyFrame\\UI-SilverIcon:15:15:2:0|t ",
    copper = "|TInterface\\MoneyFrame\\UI-CopperIcon:15:15:2:0|t ",
}
local PRECISION_LABELS = {
    COIN_ICON.gold .. L.gold,
    COIN_ICON.gold .. L.gold .. " + " .. COIN_ICON.silver .. L.silver,
    COIN_ICON.gold .. L.gold .. " + " .. COIN_ICON.silver .. L.silver .. " + " .. COIN_ICON.copper .. L.copper,
}

local atan2 = math.atan2 or function(y, x)
    if x > 0 then return math.atan(y / x) end
    if x < 0 then return math.atan(y / x) + (y >= 0 and math.pi or -math.pi) end
    if y > 0 then return math.pi / 2 end
    if y < 0 then return -math.pi / 2 end
    return 0
end

local function MinimapSettings()
    AltInventoryDB.minimap = AltInventoryDB.minimap or {}
    return AltInventoryDB.minimap
end

local function MoneySettings()
    AltInventoryDB.moneyTooltip = AltInventoryDB.moneyTooltip or {}
    return AltInventoryDB.moneyTooltip
end

local function ClassIcon(class)
    local coords = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if not coords then return "|TInterface\\Icons\\INV_Misc_QuestionMark:14:14:0:0|t " end
    return ("|TInterface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes:14:14:0:0:256:256:%d:%d:%d:%d|t "):format(
        math.floor(coords[1] * 256 + 0.5), math.floor(coords[2] * 256 + 0.5),
        math.floor(coords[3] * 256 + 0.5), math.floor(coords[4] * 256 + 0.5))
end

local function MoneyText(copper)
    copper = math.max(0, math.floor(tonumber(copper) or 0))
    local precision = tonumber(MoneySettings().precision) or 3
    local gold = math.floor(copper / 10000)
    local silver = math.floor(copper / 100) % 100
    local bronze = copper % 100
    if copper == 0 then return "0" end
    local goldIcon = "|TInterface\\MoneyFrame\\UI-GoldIcon:13:13:2:0|t"
    local silverIcon = "|TInterface\\MoneyFrame\\UI-SilverIcon:13:13:2:0|t"
    local parts = {}
    if gold > 0 then
        local text = BreakUpLargeNumbers and BreakUpLargeNumbers(gold) or tostring(gold)
        parts[#parts + 1] = text .. goldIcon
    elseif precision < 2 then
        return "<1" .. goldIcon
    end
    if precision >= 2 and (gold > 0 or silver > 0) then
        parts[#parts + 1] = silver .. silverIcon
    elseif precision >= 2 and precision < 3 then
        return "<1" .. silverIcon
    end
    if precision >= 3 then
        parts[#parts + 1] = bronze .. "|TInterface\\MoneyFrame\\UI-CopperIcon:13:13:2:0|t"
    end
    return table.concat(parts, " ")
end

local function AddMoneyLines()
    local list, total, warband = ns.GoldList()
    if #list == 0 then return end
    if warband and WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE then
        total, warband = total - warband, nil
    end
    GameTooltip:AddDoubleLine(L.total, MoneyText(total), 1, 0.82, 0, 1, 0.82, 0)
    for _, c in ipairs(list) do
        local character = AltInventoryDB.chars and AltInventoryDB.chars[c.key]
        GameTooltip:AddDoubleLine(ClassIcon(character and character.class) .. c.name, MoneyText(c.money), 1, 1, 1, 1, 1, 1)
    end
    if warband then
        GameTooltip:AddDoubleLine("|cff99ccff" .. L.warband .. "|r",
            ns.WithAge(MoneyText(warband), AltInventoryDB.warbandMoneyAt), 1, 1, 1, 1, 1, 1)
    end
end

local function Place(button)
    local angle = MinimapSettings().angle or DEFAULT_ANGLE
    local radius = (Minimap:GetWidth() / 2) + 6
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", radius * math.cos(angle * RADIAN), radius * math.sin(angle * RADIAN))
end

local function ShowTooltip(owner, anchor)
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
    GameTooltip:SetText("Alt Inventory")
    GameTooltip:AddLine(L.search, 1, 1, 1, true)
    GameTooltip:AddLine(" ")
    AddMoneyLines()
    GameTooltip:AddLine(L.saved, 0.6, 0.6, 0.6, true)
    if owner == Button.frame then
        GameTooltip:AddLine(L.move, 0.6, 0.6, 0.6, true)
    end
    GameTooltip:Show()
end

function Button:Create()
    if self.frame or not Minimap then return end
    local button = CreateFrame("Button", "AltInventoryMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER")
    icon:SetTexture(ICON)
    local mask = button:CreateMaskTexture()
    mask:SetAllPoints(icon)
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    icon:AddMaskTexture(mask)

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(54, 54)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    button:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function(self)
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            MinimapSettings().angle = atan2(cy / scale - my, cx / scale - mx) / RADIAN
            Place(self)
        end)
    end)
    button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    button:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then Button:OpenSettings() else ns.SearchWindow:Toggle() end
    end)
    button:SetScript("OnEnter", function(self) ShowTooltip(self) end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)

    self.frame = button
    Place(button)
    button:SetShown(not MinimapSettings().hide)
end

local optionsPanel, optionsCategory

function Button:OpenSettings()
    if not optionsPanel then return end
    if optionsCategory and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(optionsCategory:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(optionsPanel)
    end
end

function Button:RegisterMoneyOptions()
    if optionsPanel then return end
    local panel = CreateFrame("Frame", "AltInventoryMoneyOptions", UIParent)
    panel.name = "Alt Inventory"
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|T" .. ICON .. ":20:20|t Alt Inventory — " .. L.settings)

    local function AddOption(label, field, previous)
        local box = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        box:SetPoint("TOPLEFT", previous or title, "BOTTOMLEFT", 0, -18)
        box.Text:SetText(label)
        box:SetScript("OnClick", function(self) MoneySettings()[field] = self:GetChecked() and true or false end)
        return box
    end
    local bags = AddOption(L.bags, "bags")
    local precisionLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    precisionLabel:SetPoint("TOPLEFT", bags, "BOTTOMLEFT", 0, -20)
    precisionLabel:SetText(L.precision)
    local dropdown = CreateFrame("Frame", "AltInventoryMoneyPrecision", panel, "UIDropDownMenuTemplate")
    dropdown:SetPoint("TOPLEFT", precisionLabel, "BOTTOMLEFT", -16, -6)
    UIDropDownMenu_SetWidth(dropdown, 300)
    UIDropDownMenu_Initialize(dropdown, function()
        for precision, label in ipairs(PRECISION_LABELS) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = label
            info.value = precision
            info.checked = MoneySettings().precision == precision or
                (MoneySettings().precision == nil and precision == 3)
            info.func = function()
                MoneySettings().precision = precision
                UIDropDownMenu_SetSelectedValue(dropdown, precision)
                UIDropDownMenu_SetText(dropdown, label)
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    panel:SetScript("OnShow", function()
        local options = MoneySettings()
        bags:SetChecked(options.bags ~= false)
        local precision = options.precision or 3
        UIDropDownMenu_SetSelectedValue(dropdown, precision)
        UIDropDownMenu_SetText(dropdown, PRECISION_LABELS[precision])
    end)
    optionsPanel = panel
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        optionsCategory = Settings.RegisterCanvasLayoutCategory(panel, "|T" .. ICON .. ":16:16|t Alt Inventory")
        Settings.RegisterAddOnCategory(optionsCategory)
    elseif InterfaceOptions_AddCategory then
        panel.name = "|T" .. ICON .. ":16:16|t Alt Inventory"
        InterfaceOptions_AddCategory(panel)
    end
end

local hookedMoney = setmetatable({}, { __mode = "k" })
local function ShowBagMoney(owner)
    if not AltInventoryDB or MoneySettings().bags == false then return end
    GameTooltip:SetOwner(owner, "ANCHOR_TOPRIGHT")
    GameTooltip:SetText("Alt Inventory")
    AddMoneyLines()
    GameTooltip:AddLine(L.saved, 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
end

local function HookMoneyTarget(target)
    if not target or not target.HookScript or hookedMoney[target] then return end
    target:HookScript("OnEnter", ShowBagMoney)
    target:HookScript("OnLeave", function(self)
        if GameTooltip:GetOwner() == self then GameTooltip:Hide() end
    end)
    hookedMoney[target] = true
end

function Button:HookBagMoney()
    for _, name in ipairs({ "ContainerFrame1", "ContainerFrameCombinedBags" }) do
        local bag = _G[name]
        local legacyName = name .. "MoneyFrame"
        local moneyFrame = (bag and bag.MoneyFrame) or _G[legacyName]
        if moneyFrame then
            HookMoneyTarget(moneyFrame)
            for _, suffix in ipairs({ "GoldButton", "SilverButton", "CopperButton" }) do
                HookMoneyTarget(moneyFrame[suffix] or _G[legacyName .. suffix])
            end
        end
    end
end

function Button:InitMoneyTooltip()
    self:RegisterMoneyOptions()
    self:HookBagMoney()
    if hooksecurefunc then
        for _, name in ipairs({ "OpenBackpack", "ToggleBackpack", "OpenAllBags", "ToggleAllBags",
                "OpenBag", "ToggleBag", "ContainerFrame_Update" }) do
            if type(_G[name]) == "function" then
                hooksecurefunc(name, function() self:HookBagMoney() end)
            end
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(1, function() self:HookBagMoney() end)
    end
end

local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    -- Register options on the next frame, after AltInventory has loaded its saved data.
    C_Timer.After(0, function()
        if AltInventoryDB then Button:InitMoneyTooltip() end
    end)
end)

-- /altinv minimap: show or hide the button. Returns whether it's shown now.
function Button:Toggle()
    local settings = MinimapSettings()
    settings.hide = not settings.hide or nil
    if not self.frame then self:Create() end
    if self.frame then self.frame:SetShown(not settings.hide) end
    return not settings.hide
end

-- Addon compartment (named in the .toc).
function AltInventory_OnAddonCompartmentClick()
    ns.SearchWindow:Toggle()
end

function AltInventory_OnAddonCompartmentEnter(_, button)
    ShowTooltip(button or GameTooltip:GetOwner() or UIParent, "ANCHOR_LEFT")
end

function AltInventory_OnAddonCompartmentLeave()
    GameTooltip:Hide()
end
