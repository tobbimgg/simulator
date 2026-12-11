-- ZombieService.lua
-- Shared zombie tagging and validation rules.
local ZombieService = {}

function ZombieService.Tag(model, zombieType, isBoss)
    assert(model and model:IsA("Model"), "ZombieService.Tag expects a Model")
    model:SetAttribute("IsZombie", true)
    model:SetAttribute("ZombieType", zombieType or "Walker")
    model:SetAttribute("IsBoss", isBoss == true)
end

function ZombieService.IsZombie(model)
    return model ~= nil and model:IsA("Model") and model:GetAttribute("IsZombie") == true
end

function ZombieService.GetLivingHumanoid(model)
    if not ZombieService.IsZombie(model) then return nil end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health > 0 then return humanoid end
    return nil
end

return ZombieService
