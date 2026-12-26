-- Run against the packaged prior build and candidate with the same official masters.
local core, world, types, I = require('openmw.core'), require('openmw.world'), require('openmw.types'), require('openmw.interfaces')
local C = require('scripts.ashenloot.config')
local t, added, runs = 0, false, 0
local configSamples, gearSamples = {}, {}
local function median(a)
    table.sort(a)
    return a[math.ceil(#a/2)]
end
local function run(p, api)
    local state = api.getState()
    if not added then
        local inv = types.Actor.inventory(p)
        local ids = {}
        for _, r in pairs(types.Weapon.records) do
            if r.type <= types.Weapon.TYPE.MarksmanCrossbow and not r.mwscript and r.value > 0 then ids[#ids+1] = r.id end
        end
        table.sort(ids)
        for i=1,96 do
            local id = assert(ids[i])
            state.records[id] = {name=id, level=10+i%32, tier=1+i%5}
            world.createObject(id,1):moveInto(inv)
        end
        added = true
        return
    end
    local count = 0
    for _, item in ipairs(types.Actor.inventory(p):getAll()) do if state.records[item.recordId] then count=count+1 end end
    assert(count >= 96, 'missing test gear')
    local sum = 0
    local start = core.getRealTime()
    for i=1,1000 do
        sum = sum + C.gearLevelInfluence + C.enemyHealth + C.directorIntensity
    end
    configSamples[#configSamples+1] = 1000*(core.getRealTime()-start)
    assert(sum == 2500, 'unexpected settings in isolated profile')
    local score = api.progression.gearLevel()
    start = core.getRealTime()
    for i=1,32 do assert(score==api.progression.gearLevel(), 'unstable score') end
    gearSamples[#gearSamples+1] = 1000*(core.getRealTime()-start)
    assert(score > 1, 'gear was ignored')
    runs = runs+1
    if runs==11 then
        print(string.format('[PERF 012] PASS stacks=%d score=%d median of 11 batches: 3000 settings reads %.4f ms, 32 same-frame gear queries %.4f ms',count,score,median(configSamples),median(gearSamples)))
        core.quit()
    end
end
return {engineHandlers={onUpdate=function(dt)
    t=t+dt
    if t<2 or not world.players[1] or runs>=11 then return end
    local ok,err=pcall(run,world.players[1],I.AshenLoot)
    if not ok then print('[PERF 012] FAIL '..tostring(err)); core.quit() end
end}}
