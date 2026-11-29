-- Exercise temporarily unavailable character identity and later recovery.
Enum={BagIndex={Backpack=0}}; UnitName=function()return nil end; UnitGUID=function()return 'Player-1' end
GetNormalizedRealmName=function()return '' end;GetRealmName=function()return 'Test Realm' end
UnitClass=function()return 'Shaman','SHAMAN' end;GetMoney=function()return 1234 end;time=function()return 99 end
wipe=function(t)for k in pairs(t)do t[k]=nil end end
C_Container={GetContainerNumSlots=function()return 1 end,GetContainerItemInfo=function()return {itemID=42,stackCount=3}end}
GetInboxNumItems=function()return 0 end;GetInboxItem=function()end
AltInventoryDB={chars={['Other-Realm']={bags={[99]=2},bank={[88]=1},mail={}}},names={},collapsed={}}
local ns={};assert(loadfile(arg[1]))('AltInventory',ns);ns.InitDB()
ns.ScanBags();ns.ScanBank();ns.ScanMail();ns.ScanMoney();ns.ScanCurrencies()
assert(AltInventoryDB.chars['Other-Realm'].bags[99]==2,'prior data preserved')
assert(next(AltInventoryDB.chars,'Other-Realm')==nil,'no guessed record')
UnitName=function()return 'Example','Surname' end
ns.ScanBags();ns.ScanMoney();ns.ScanBank();ns.ScanMail();ns.NoteSeen()
local key='Example Surname-TestRealm';local data=AltInventoryDB.chars[key]
assert(data and data.bags[42]==3 and data.money==1234 and data.seenAt==99,'scanning resumes once identity is available')
assert(data.bank and data.mail and AltInventoryDB.chars['Other-Realm'].bags[99]==2)
print('Alt Inventory unavailable identity and recovery tests passed')
