-- The number of promoted enemies and the strength of a promotion are separate rolls.
local M = {}

function M.promotionChance(base, dense)
    if dense then return math.min(base, 0.055) end
    return base
end

function M.rankChances(unique, elite, level, depth, pressure)
    -- A depth-scaled enemy already contains the player's power. Use the larger
    -- signal so a strong character entering a deep floor doesn't pay twice.
    local progress = math.min(1, math.max(0, ((level or 1) - 1) / 50, ((depth or 1) - 1) / 30))
    local heat = math.max(0, math.min(1, (pressure or 0) / 100))
    local strength = math.min(1, progress + heat * 0.4)
    -- Both are conditional percentages. Zero always disables a rank.
    return math.min(100, math.floor(unique * (1 + 2 * strength) + 0.5)),
        math.min(100, math.floor(elite * (1 + strength) + 0.5))
end

function M.outdoorCap(budget, density, intensity)
    -- Keep the previous upper bound even when several controls are maxed.
    return math.min(27, math.max(0, math.floor(budget * density * intensity + 0.5)))
end

function M.groupSize(minimum, maximum, pressure, rng)
    local low = math.max(1, math.floor(minimum))
    local high = math.max(low, math.floor(maximum))
    local heat = math.max(0, math.min(1, (pressure or 0) / 100))
    low = low + math.floor((high - low) * heat + 0.5)
    return low + rng(high - low + 1) - 1
end

return M
