local core,types,world,I=require('openmw.core'),require('openmw.types'),require('openmw.world'),require('openmw.interfaces')
local storage,C=require('openmw.storage'),require('scripts.ashenloot.config')
local elapsed,stage=0,0
local cfg=storage.globalSection(C.groupKey('gearLevelInfluence'))
local function run(dt)
    elapsed=elapsed+dt
    local A,p=I.AshenLoot,world.players[1]
    if stage==99 or elapsed<2 or not A or not p then return end
    local s=A.getState()
    local function add(id,count,meta)
        local obj=world.createObject(id,count)
        s.records[obj.recordId]=meta
        obj:moveInto(types.Actor.inventory(p))
    end
    if stage==0 then
        cfg:set('gearLevelInfluence',1)
        add('common_ring_01',2,{tier=6,level=20,baseQualityTier=2}) -- 44 twice
        add('common_shoes_01',1,{tier=1,dropLevel=10}) -- 10
        add('iron longsword',1,{tier=6,mythic='fixture',level=30}) -- 56
        s.cooldowns.expired={[-1]=0}
        s.cooldowns.mixed={[1]=0,[2]=core.getSimulationTime()+120}
        s.itemCooldowns.testExpired=0;s.itemCooldowns.testLive=core.getSimulationTime()+120
        stage=1
    elseif stage==1 and elapsed>3 then
        local function expect(n)
            local score=A.progression.gearLevel()
            assert(score==n,'expected '..n..', measured '..score)
        end
        expect(39)
        local base=types.Actor.stats.level(p).current
        cfg:set('gearLevelInfluence',0);expect(base)
        cfg:set('gearLevelInfluence',.5);expect(math.floor((38.5+base)*.5+.5))
        cfg:set('gearLevelInfluence',1)
        add('common_ring_02',1,{tier=4,level=60,baseQualityTier=8}) -- 86 replaces one 44
        stage=2
    elseif stage==2 and elapsed>4 then
        assert(A.progression.gearLevel()==49,'ring replacement or stale inventory')
        print('[SCORE] PASS two stacked rings, new ring, footwear, legacy level fallback, quality, Mythic, live influence')
        stage=3
    elseif stage==3 and elapsed>62 then
        assert(not s.cooldowns.expired and not s.cooldowns.mixed[1] and s.cooldowns.mixed[2],'actor expiry')
        assert(not s.itemCooldowns.testExpired and s.itemCooldowns.testLive,'item expiry')
        print('[SCORE] ALL PASS expired cooldowns pruned, active timers retained')
        stage=99;core.quit()
    end
end
return {engineHandlers={onUpdate=function(dt)
    local ok,e=pcall(run,dt)
    if not ok then print('[SCORE] FAIL '..tostring(e));stage=99;core.quit() end
end}}
