# WoW Forever 2.0.1: missing character key causes repeated scan errors

Alt Inventory 2.0.1, WoW Forever 1.60.1 (interface 16001).

The game log repeatedly reported:

```text
Interface/AddOns/altinventory/Core.lua:189: table index is nil
  Core.lua:189 in GetCharData
  Core.lua:320 in ScanMoney
  AltInventory.lua:309 in event handler
```

The same error also occurred through ScanBags. An earlier error points to DropOldNames calling key:match() with a nil key. The conditions under which the client returned an unavailable identity are not yet confirmed.

GetCharKey() can return nil when the player name or realm is unavailable, but GetCharData() passes that key to DropOldNames() and later assigns AltInventoryDB.chars[key]. GetNormalizedRealmName() or ... does not fall back when the normalized realm is an empty string, because empty strings are truthy in Lua.

Locally tested mitigation:

- Fall back to GetRealmName() if the normalized realm is nil or empty; do not invent an identity if neither is available.
- Guard GetCharData() and character bag, bank, mail, money and currency scans while identity is unavailable, preserving saved data.
- Retry initial scans briefly after login if identity is missing, so recording resumes once available.

A Lua test simulated missing identity followed by a valid name and realm: existing inventory remained intact, there were no nil-key errors, and bag and money scanning resumed. Not yet verified in the live game. A separate blocked-interface-action warning has not been attributed to this error.
