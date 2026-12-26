-- One presentation palette for inventory text, world lights and HUD labels.
local R=require('scripts.ashenloot.rules')
local M={}
local mythic={1,0.35,0.47}
local supply={0.83,0.82,0.73}
function M.tier(meta)
    if not meta then return 0 end
    if meta.mythic then return 7 end
    return math.max(1,math.min(6,tonumber(meta.tier) or 1))
end
function M.color(tier)
    if tier==7 then return mythic end
    return R.rarities[tier] and R.rarities[tier].color or supply
end
return M
