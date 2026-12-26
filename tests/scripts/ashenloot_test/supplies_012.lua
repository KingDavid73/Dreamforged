local core,types,world,I=require('openmw.core'),require('openmw.types'),require('openmw.world'),require('openmw.interfaces')
local storage,util=require('openmw.storage'),require('openmw.util')
local C,R=require('scripts.ashenloot.config'),require('scripts.ashenloot.rules')
local t,stage,at,rat=0,0,2
local items,learn={},{}
local function set(k,v) storage.globalSection(C.groupKey(k)):set(k,v) end
local function run(dt)
    t=t+dt
    local A,p=I.AshenLoot,world.players[1]
    if t<at or stage==99 or not p or not A then return end
    local s,inv=A.getState(),types.Actor.inventory(p)
    if stage==0 then
        set('healingPercent',0);set('supplyPercent',0);set('ammunitionPercent',100)
        set('extraEncounters',false);set('groundDrops',true)
        p:teleport('Dreamforged Depth 01',util.vector3(1792,2304,8),{onGround=true})
        for _=1,100 do
            rat=world.createObject('df_delve_enemy_rat',1)
            if R.stream(rat.id,'supplies-v1')()<.15 then break end
            rat:remove();rat=nil
        end
        assert(rat,'no ammo seed')
        s.rewards[rat.id]=true;s.elites[rat.id]=false
        rat:teleport('Dreamforged Depth 01',util.vector3(1792,2900,8),{onGround=true})
        rat:addScript('scripts/ashenloot_test/enemy_actor.lua')
        stage=1;at=t+1
    elseif stage==1 then
        rat:sendEvent('EnemyTest_Health',0)
        stage=2;at=t+1.5
    elseif stage==2 then
        assert(types.Actor.isDead(rat) and A.progression.supplies(rat)==1,'ammo generation')
        local function drop(id,index)
            assert(A.progression.ground(world.createObject(id,1),rat,index),'ground')
        end
        drop(A.progression.test.supplyRecord(5,'scroll',false,1),2)
        drop(A.progression.test.supplyRecord(5,'health',false),3)
        A.test.ensureSpellTomes()
        for _,v in pairs(s.spellTomes) do
            if not types.Actor.spells(p)[v.spell] then
                learn[#learn+1]=v
                drop(v.book,3+#learn)
                if #learn==2 then break end
            end
        end
        assert(#learn==2,'missing tomes')
        stage=3;at=t+2
    elseif stage==3 then
        local n=0
        for id,v in pairs(s.director.loose) do
            local a=v.item
            if a and a:isValid() and a.cell==p.cell then
                assert(a.type.record(a).value==0 and not v.light and not a:hasScript('scripts/ashenloot/drop.lua'),'supply record or helper')
                if types.Weapon.objectIsInstance(a) then assert(a.count>1 and not types.Weapon.record(a).mwscript,'ammo') end
                items[id]={id=a.recordId,count=a.count,before=inv:countOf(a.recordId)}
                a:moveInto(inv)
                n=n+1
            end
        end
        assert(n==5,'wrong count '..n)
        stage=4;at=t+4
    else
        for _,v in ipairs(learn) do assert(types.Actor.spells(p)[v.spell],'spell not learned') end
        for key,row in pairs(items) do
            local consumed=s.spellTomesByRecord[row.id] and 1 or 0
            assert(inv:countOf(row.id)==row.before+row.count-consumed,'stack count '..row.id)
            assert(not s.director.loose[key],'leftover ground tracking')
        end
        print('[SUPPLIES] ALL PASS ammo stack, potion, scroll, two pickup spells, exact counts and cleanup')
        stage=99;core.quit()
    end
end
return {engineHandlers={onUpdate=function(dt)
    local ok,e=pcall(run,dt)
    if not ok then print('[SUPPLIES] FAIL '..tostring(e));stage=99;core.quit() end
end}}
