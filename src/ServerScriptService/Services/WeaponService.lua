-- WeaponService.lua
-- Authoritative weapon rules shared by firing, reload and inventory systems.
local WeaponService = {}

function WeaponService.GetDefinition(definitions, weaponName, fallbackName)
    local selected = type(weaponName) == "string" and definitions[weaponName] or nil
    return selected or definitions[fallbackName]
end

function WeaponService.CanFireAtTime(state, weapon, now)
    return state ~= nil and weapon ~= nil and not state.reloading
        and (now - (state.lastShot or 0)) >= weapon.FireRate
end

function WeaponService.CalculateDamage(weapon, damageLevel, classMultiplier, temporaryBoost)
    local base = weapon.Damage * (1 + math.max(0, damageLevel or 0) * 0.15)
    return math.floor(base * (classMultiplier or 1) * (temporaryBoost or 1))
end

function WeaponService.GetReloadAmount(state, weapon)
    return math.max(0, math.min(weapon.MagazineSize - state.ammo, state.reserve))
end

return WeaponService
