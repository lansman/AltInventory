-- Run from the repository root: lua tests/money_tooltip.lua
Enum = { BagIndex = {} }
CLASS_ICON_TCOORDS = { MAGE = { 0, 0.25, 0, 0.25 }, SHAMAN = { 0.25, 0.5, 0, 0.25 } }
RAID_CLASS_COLORS = {
    MAGE = { WrapTextInColorCode = function(_, name) return "<mage>" .. name end },
    SHAMAN = { WrapTextInColorCode = function(_, name) return "<shaman>" .. name end },
}
AltInventoryDB = {
    chars = {
        ["Nixie-Server"] = { class = "MAGE", money = 106539 },
        ["Richard-Server"] = { class = "SHAMAN", money = 7257 },
    },
}

local function Frame()
    return { HookScript = function(self, script, fn)
        assert(not self[script], "duplicate hook: " .. script)
        self[script] = fn
    end }
end
GameTooltip = {
    SetOwner = function(self, owner) self.owner, self.lines = owner, {} end,
    GetOwner = function(self) return self.owner end,
    SetText = function(self, title) self.title = title end,
    AddLine = function(self, line) self.note = line end,
    AddDoubleLine = function(self, left, right) self.lines[#self.lines + 1] = { left, right } end,
    Show = function(self) self.shown = true end,
    Hide = function(self) self.shown = false end,
}
UIParent = {}
local checks, menuItems = {}, {}
local function Widget()
    return {
        SetPoint = function() end,
        SetText = function(self, text) self.text = text end,
        SetScript = function(self, event, fn) self[event] = fn end,
        SetChecked = function(self, checked) self.checked = checked end,
        GetChecked = function(self) return self.checked end,
        CreateFontString = function() return Widget() end,
    }
end
CreateFrame = function(kind, name, _, template)
    local frame = Widget()
    if template == "InterfaceOptionsCheckButtonTemplate" then
        frame.Text = Widget()
        checks[#checks + 1] = frame
    end
    if name then _G[name] = frame end
    return frame
end
UIDropDownMenu_SetWidth = function() end
UIDropDownMenu_Initialize = function(frame, fn) frame.initialize = fn end
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_AddButton = function(info) menuItems[#menuItems + 1] = info end
UIDropDownMenu_SetSelectedValue = function(frame, value) frame.value = value end
UIDropDownMenu_SetText = function(frame, value) frame.text = value end
Settings = {
    RegisterCanvasLayoutCategory = function() return { GetID = function() return 123 end } end,
    RegisterAddOnCategory = function() end,
    OpenToCategory = function(id) assert(id == 123) end,
}

for _, locale in ipairs({ "ruRU", "enUS" }) do
    GetLocale = function() return locale end
    local ns = {}
    assert(loadfile("altinventory/Core.lua"))("AltInventory", ns)
    assert(loadfile("altinventory/UI/MinimapButton.lua"))("AltInventory", ns)
    local list, total = ns.GoldList()
    assert(#list == 2 and total == 113796 and list[1].class == "MAGE")
    assert(ns.MoneyText(106539, 1):find("10|TInterface", 1, true))
    assert(not ns.MoneyText(106539, 1):find("SilverIcon", 1, true))
    assert(ns.MoneyText(106539, 2):find("65|TInterface\\MoneyFrame\\UI-SilverIcon", 1, true))
    assert(not ns.MoneyText(106539, 2):find("CopperIcon", 1, true))
    assert(ns.MoneyText(106539, 3):find("39|TInterface\\MoneyFrame\\UI-CopperIcon", 1, true))
    local silverIcon = "|TInterface\\MoneyFrame\\UI-SilverIcon:13:13:2:0|t"
    local copperIcon = "|TInterface\\MoneyFrame\\UI-CopperIcon:13:13:2:0|t"
    local smallBalance = "72" .. silverIcon .. " 57" .. copperIcon
    assert(ns.MoneyText(7257, 3) == smallBalance)
    assert(ns.MoneyText(39, 3) == "39" .. copperIcon)
    assert(ns.MoneyText(7257, 2) == "72" .. silverIcon)
    assert(ns.MoneyText(39, 2) == "<1" .. silverIcon)
    assert(ns.MoneyText(7257, 1):match("^<1|T.*GoldIcon"))
    assert(ns.MoneyText(0, 3) == "0")

    ContainerFrame1MoneyFrame = Frame()
    ContainerFrame1MoneyFrameGoldButton = Frame()
    ContainerFrame1MoneyFrameSilverButton = Frame()
    ContainerFrame1MoneyFrameCopperButton = Frame()
    ContainerFrameCombinedBags = nil
    ns.MinimapButton:HookBagMoney()
    -- The combined backpack uses an anonymous MoneyFrame and parent keys.
    local combined = Frame()
    for _, key in ipairs({ "GoldButton", "SilverButton", "CopperButton" }) do combined[key] = Frame() end
    ContainerFrameCombinedBags = { MoneyFrame = combined }
    ns.MinimapButton:HookBagMoney()
    ns.MinimapButton:HookBagMoney()
    for _, target in ipairs({ combined, combined.GoldButton, combined.SilverButton, combined.CopperButton }) do
        target:OnEnter()
        assert(GameTooltip.owner == target and GameTooltip.shown and #GameTooltip.lines == 3)
        target:OnLeave()
        assert(not GameTooltip.shown)
    end
    combined.GoldButton:OnEnter()
    combined.SilverButton:OnEnter()
    combined.GoldButton:OnLeave()
    assert(GameTooltip.shown and GameTooltip.owner == combined.SilverButton)
    ContainerFrame1MoneyFrameGoldButton.OnEnter(ContainerFrame1MoneyFrameGoldButton)
    assert(GameTooltip.shown and #GameTooltip.lines == 3)
    assert(GameTooltip.lines[2][1]:find("<mage>Nixie", 1, true))
    assert(GameTooltip.lines[2][1]:find("UI-CharacterCreate-Classes", 1, true))
    assert(GameTooltip.lines[2][2]:find("39|TInterface\\MoneyFrame\\UI-CopperIcon", 1, true))
    assert(GameTooltip.lines[1][1] == (locale == "ruRU" and "Всего" or "Total"))
    assert(GameTooltip.lines[3][2] == smallBalance)
    AltInventory_OnAddonCompartmentEnter(nil, UIParent)
    assert(GameTooltip.lines[3][2] == smallBalance)
    AltInventoryDB.moneyTooltip.precision = 2
    ContainerFrame1MoneyFrameSilverButton.OnEnter(ContainerFrame1MoneyFrameSilverButton)
    assert(not GameTooltip.lines[2][2]:find("CopperIcon", 1, true))
    AltInventoryDB.moneyTooltip.bags = false
    GameTooltip.shown = false
    ContainerFrame1MoneyFrameCopperButton.OnEnter(ContainerFrame1MoneyFrameCopperButton)
    assert(not GameTooltip.shown)
    AltInventoryDB.moneyTooltip.bags, AltInventoryDB.moneyTooltip.precision = nil, nil

    checks, menuItems = {}, {}
    ns.MinimapButton:RegisterMoneyOptions()
    AltInventoryMoneyOptions.OnShow()
    assert(#checks == 1 and checks[1].checked)
    assert(AltInventoryMoneyPrecision.value == 3)
    AltInventoryMoneyPrecision.initialize()
    assert(#menuItems == 3)
    assert(menuItems[1].text:find(locale == "ruRU" and "Золото" or "Gold", 1, true))
    assert(menuItems[3].text:find(locale == "ruRU" and "Медь" or "Copper", 1, true))
    menuItems[2].func()
    assert(AltInventoryDB.moneyTooltip.precision == 2 and AltInventoryMoneyPrecision.value == 2)
    checks[1].checked = false
    checks[1].OnClick(checks[1])
    assert(AltInventoryDB.moneyTooltip.bags == false)
    ns.MinimapButton:OpenSettings()
    AltInventoryDB.moneyTooltip.bags, AltInventoryDB.moneyTooltip.precision = nil, nil
end
print("money tooltip: OK")
