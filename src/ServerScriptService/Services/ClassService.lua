-- ClassService.lua
-- Class lookup and lobby-only selection rules.
local ClassService = {}

function ClassService.GetDefinition(definitions, className)
    if type(className) ~= "string" then return nil end
    return definitions[className]
end

function ClassService.CanSelect(currentWave)
    return (tonumber(currentWave) or 0) <= 0
end

function ClassService.CanChangeDifficulty(currentWave)
    return ClassService.CanSelect(currentWave)
end

function ClassService.GetWalkSpeed(definitions, className)
    local data = ClassService.GetDefinition(definitions, className) or definitions.Assault
    return data and data.WalkSpeed or 16
end

return ClassService
