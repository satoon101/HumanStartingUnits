-- ===========================================================================
--  Add Human Starting Units - Gameplay Script
--  Spawns extra units when human players create their first city.
-- ===========================================================================

print("=== Add Human Starting Units (Gameplay) Loading ===")

ENABLE_SPAWNING_UNITS = false

function IsGoodSpawnPlot(plot)
    if plot:IsImpassable() then
        return false
    end
    if plot:IsWater() then
        return false
    end
    if plot:IsUnit() then
        return false
    end
    if plot:IsCity() then
        return false
    end
    return true
end


function AddExtraUnits(playerID, cityID, iX, iY)
    if not ENABLE_SPAWNING_UNITS then
        return
    end

    --local currentTurn = Game.GetCurrentGameTurn()
    --local gameStartTurn = GameConfiguration.GetStartTurn()
    --if currentTurn ~= gameStartTurn then
    --    return
    --end

    local player = Players[playerID]
    -- only run for human players
    if not player:IsHuman() then
        return
    end

    -- only run for the first city, once it's built
    local cities = player:GetCities()
    if cities:GetCount() > 1 then
        return
    end

    local city = cities:FindID(cityID)
    if not city then
        return
    end

    local cityPlots = city:GetOwnedPlots()
    local settlerUnitTypeID = GameInfo.Units["UNIT_SETTLER"].Index
    local count = 0
    for _, plot in ipairs(cityPlots) do
        if count < 3 then
            if IsGoodSpawnPlot(plot) then
                UnitManager.InitUnit(playerID, settlerUnitTypeID, plot:GetX(), plot:GetY())
                count = count + 1
            end
        end
    end
    local scoutUnitTypeID = GameInfo.Units["UNIT_SCOUT"].Index
    for _ = 1, 6 do
        UnitManager.InitUnit(playerID, scoutUnitTypeID, iX, iY)
    end
    local builderUnitTypeID = GameInfo.Units["UNIT_BUILDER"].Index
    UnitManager.InitUnit(playerID, builderUnitTypeID, iX, iY)
end

Events.CityAddedToMap.Add(AddExtraUnits)

function EnableSpawningUnits()
    ENABLE_SPAWNING_UNITS = true
end

Events.LoadGameViewStateDone.Add(EnableSpawningUnits)

print("=== Add Human Starting Units (Gameplay) Loaded ===")
