local version = assert(arg[1])
local locale = arg[2] or "ruRU"
local russian = locale == "ruRU"
local timers, globalHooks = {}, {}
local function noOp() end
local function frame()
    return {
        SetScript = function(self, key, fn) self[key] = fn end,
        HookScript = function(self, key, fn) assert(not self[key]); self[key] = fn end,
        RegisterEvent = noOp, UnregisterEvent = noOp, SetPoint = noOp, SetText = noOp,
        CreateFontString = function() return { SetPoint = noOp, SetText = noOp } end,
        Text = { SetText = noOp },
    }
end

function CreateFrame()
    local object = frame()
    if not login then login = object end
    return object
end
function GetLocale() return locale end
function hooksecurefunc(name, fn) globalHooks[name] = fn end
function ToggleAllBags() globalHooks.ToggleAllBags() end
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
UIDropDownMenu_SetWidth, UIDropDownMenu_Initialize = noOp, noOp
WOW_PROJECT_ID, WOW_PROJECT_MAINLINE = 99, 1
AltInventoryDB = { chars = {
    a = { money = 10001, class = "HUNTER" },
    b = { money = 42 },
}, warbandMoney = 50000 }
CLASS_ICON_TCOORDS = { HUNTER = { 0, 0.25, 0.25, 0.5 } }
GameTooltip = {
    SetOwner = function(self, owner) self.owner, self.rows = owner, {} end,
    GetOwner = function(self) return self.owner end,
    SetText = noOp, AddLine = noOp,
    AddDoubleLine = function(self, left, right) self.rows[#self.rows + 1] = {left, right} end,
    Show = function(self) self.shown = true end,
    Hide = function(self) self.shown = false end,
}
ContainerFrame1 = { MoneyFrame = frame() }
ContainerFrame1.MoneyFrame.GoldButton = frame()
ContainerFrame1.MoneyFrame.SilverButton = frame()
ContainerFrame1.MoneyFrame.CopperButton = frame()
local ns = {
    GoldList = function()
        return {{key = "a", name = "Hunter", money = 10001}, {key = "b", name = "Mage", money = 42}},
            60043, 50000
    end,
}
assert(loadfile(version .. "/UI/MinimapButton.lua"))("AltInventory", ns)
assert(login and login.OnEvent, "install the coin hover handlers on login")
login:OnEvent("PLAYER_LOGIN")
timers[1]()

local function hover(target)
    target:OnEnter()
    assert(GameTooltip:GetOwner() == target and GameTooltip.shown)
    assert(#GameTooltip.rows == 3)
    assert(GameTooltip.rows[1][1] == (russian and "Всего" or "Total"))
    local total = GameTooltip.rows[1][2]
    assert(total:find("1|T", 1, true) and total:find("0|T", 1, true) and total:find("43|T", 1, true))
    assert(GameTooltip.rows[2][1]:find("Classes", 1, true))
    assert(GameTooltip.rows[3][2]:find("42|T", 1, true) and not GameTooltip.rows[3][2]:find("Silver", 1, true))
    target:OnLeave()
    assert(not GameTooltip.shown)
end

hover(ContainerFrame1.MoneyFrame)
for _, suffix in ipairs({"GoldButton", "SilverButton", "CopperButton"}) do
    hover(ContainerFrame1.MoneyFrame[suffix])
end
ContainerFrameCombinedBags = { MoneyFrame = frame(), TokenTracker = frame() }
ContainerFrameCombinedBags.MoneyFrame.GoldButton = frame()
ToggleAllBags()
ToggleAllBags()
hover(ContainerFrameCombinedBags.MoneyFrame.GoldButton)
assert(not ContainerFrameCombinedBags.TokenTracker.OnEnter)
AltInventoryDB.moneyTooltip.bags = false
ContainerFrame1.MoneyFrame:OnEnter()
assert(not GameTooltip.shown)
print("PASS: gold tooltip on stock and combined bags, denominations, scope and toggle (" .. locale .. ")")
