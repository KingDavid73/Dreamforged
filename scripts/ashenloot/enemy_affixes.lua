-- Weighted draws without replacement. Keep each family's tell recognizable
-- while allowing any eligible trait on the first roll, including mod creatures.
local R=require('scripts.ashenloot.rules')
local M={}
local favored={
    beast={[4]=true,[6]=true,[8]=true,[13]=true},
    undead={[2]=true,[9]=true,[15]=true,[16]=true},
    construct={[3]=true,[11]=true,[12]=true,[14]=true},
    daedra={[1]=true,[10]=true,[14]=true,[15]=true},
    npc={[6]=true,[11]=true,[12]=true,[14]=true},
}
local allowed=R.allowedEliteIndexes()
local function conflicts(a,b)
    if a.effect==b.effect then return true end
    local x,y=a.proc and a.proc.effect,b.proc and b.proc.effect
    if not x or not y then return false end
    return x==y or ((x=='silence' or x=='blind') and (y=='silence' or y=='blind'))
end
local excluded={}
for _,i in ipairs(allowed) do
    excluded[i]={}
    for _,j in ipairs(allowed) do
        if conflicts(R.elites[i],R.elites[j]) then excluded[i][j]=true end
    end
end
function M.roll(seed,family,count)
    local random=R.stream(seed,'promotion-modifiers-v2')
    local weights=favored[family] or favored.beast
    local picked,blocked={},{}
    for slot=1,count do
        local total=0
        for _,i in ipairs(allowed) do
            if not blocked[i] then total=total+(weights[i] and 3 or 1) end
        end
        if total==0 then break end
        local draw=random(total)
        for _,i in ipairs(allowed) do
            if not blocked[i] then
                draw=draw-(weights[i] and 3 or 1)
                if draw<=0 then
                    picked[slot]=i
                    for other in pairs(excluded[i]) do blocked[other]=true end
                    break
                end
            end
        end
    end
    return picked
end
return M
