local I,core,world=require('openmw.interfaces'),require('openmw.core'),require('openmw.world')
local R=require('scripts.ashenloot.rules')
local ran=false
local function benchmark()
    local A=I.AshenLoot
    local rng=R.stream('pack-benchmark','encounter-benchmark')
    local cell={name='Cave'}
    local selectWorld=A.progression.test.pickDungeonCreature
    local selectFloor=A.delve.test.selectEnemy
    local function run(label,n,fn)
        local times={}
        assert(fn(),'pool warmup failed')
        for sample=1,5 do
            local start=core.getRealTime()
            for i=1,n do assert(fn(),'empty creature selection') end
            times[sample]=(core.getRealTime()-start)*1000
        end
        table.sort(times)
        print('[ENCOUNTER BENCH] '..label..' count='..n..' medianMs='..times[3]..' minMs='..times[1]..' maxMs='..times[5])
    end
    run('wilderness',400,function()return selectWorld(cell,10,rng)end)
    run('floor',10000,function()return selectFloor(1,false,rng,13,true)end)
    print('[ENCOUNTER BENCH] ALL PASS')
end
return {engineHandlers={onUpdate=function()
    if ran or not world.players[1] or not I.AshenLoot then return end
    ran=true
    local ok,err=pcall(benchmark)
    if not ok then print('[ENCOUNTER BENCH] FAIL '..tostring(err)) end
    core.quit()
end}}
