-- Engine integration smoke test. Only load in an isolated new-game profile.
local core,world,I,types=require('openmw.core'),require('openmw.world'),require('openmw.interfaces'),require('openmw.types')
local storage,util=require('openmw.storage'),require('openmw.util')
local C,R=require('scripts.ashenloot.config'),require('scripts.ashenloot.rules')
local json=require('scripts.ashenloot_test.balance_json')
local t,at,stage,batch=0,0,0,0
local actors,drops={},{}
local totals={ordinary=0,empty=0,gear=0,supplies=0,promoted=0,boss=0,corpse=0,types={},tiers={}}
local function set(k,v) storage.globalSection(C.groupKey(k)):set(k,v) end
local function check(v,label) assert(v,label);print('[REWARDS 012] PASS '..label) end
local function remove(o) if o and o:isValid() and o.count>0 then o:remove() end end
local function unit(A,p)
    local s=A.getState()
    for _,power in ipairs({-100,0,50,100,100000}) do
        for rank=0,4 do
            local random=R.stream(rank..':'..power,'test-package-v1')
            for i=1,10000 do
                local plan=R.lootBudgetPlan(random,rank,power,A.test.mythicChance())
                assert(#plan>=1 and #plan<=(rank<3 and 1 or 2),'slot bound')
                assert(plan[1]>=R.lootBudgetProfiles[rank].floor and plan[1]<=(rank==4 and 7 or 6),'quality bound')
                assert(not plan[2] or plan[2]<=3,'secondary rarity bound')
            end
        end
    end
    check(true,'250000 packages bounded across negative, normal and extreme power')
    A.test.ensureSpellTomes()
    local definition=next(s.spellTomes)
    local first=s.spellTomes[definition]
    local old=world.createRecord(types.Book.createRecordDraft{template=types.Book.record(first.book),value=75})
    s.spellTomes[definition]={book=old.id,spell=first.spell,tier=first.tier,name=first.name}
    A.test.ensureSpellTomes()
    check(s.spellTomesByRecord[old.id].spell==first.spell and types.Book.record(old.id).value==75
        and types.Book.record(s.spellTomes[definition].book).value==0,'old tome alias retained, replacement zero value')
    local inv=types.Actor.inventory(p)
    local low=A.test.giveLoot(p,'cap-low',1,'iron longsword',1,nil,inv)
    local high=A.test.giveLoot(p,'cap-high',1,'iron longsword',6,nil,inv)
    local before=s.count
    s.count=C.maxGeneratedItems
    local reused=A.test.giveLoot(p,'cap-reuse',1,'iron longsword',6,nil,inv)
    check(reused==high and s.count==C.maxGeneratedItems,'exact-tier cap reuse')
    s.records[high].mythic='test-alias'
    check(not A.test.giveLoot(p,'cap-no-mythic',1,'iron longsword',6,nil,inv),'no Mythic substitution for Relic')
    s.records[high].mythic=nil
    check(not A.test.giveLoot(p,'cap-no-upgrade',1,'iron longsword',3,nil,inv),'no promotion of missing tier at cap')
    s.count=before
    check(s.records[low].tier==1 and s.records[high].tier==6,'existing items retain tier metadata')
end
local function spawn(A,p)
    batch=batch+1;actors={};drops={}
    local s=A.getState()
    set('groundDrops',batch~=10)
    set('spellTomePercent',batch<=6 and 25 or 100)
    if batch>=7 then set('healingPercent',0);set('supplyPercent',100);set('ammunitionPercent',100)
    elseif batch==1 then set('healingPercent',65);set('supplyPercent',25);set('ammunitionPercent',15) end
    for i=1,40 do
        local a=world.createObject('df_delve_enemy_rat',1)
        actors[i]=a;drops[a.id]={}
        s.elites[a.id]=false
        s.director.actors[a.id]={level=batch<=6 and 1 or 80,cell='dreamforged depth 01'}
        s.director.generated[a.id]='delve'
        a:teleport('Dreamforged Depth 01',util.vector3(4376+((i-1)%10)*240,1504+math.floor((i-1)/10)*300,8),{onGround=true})
        a:addScript('scripts/ashenloot_test/enemy_actor.lua')
    end
    stage=1;at=t+1
end
local function update(dt)
    t=t+dt
    local p,A=world.players[1],I.AshenLoot
    if not p or not A or t<3 then return end
    local s=A.getState()
    if stage==0 then
        set('extraEncounters',false);set('directorVoiceFrequency',0)
        unit(A,p)
        local original=A.progression.ground
        A.progression.ground=function(item,actor,index,...)
            local placed=original(item,actor,index,...)
            local items=drops[actor.id]
            if items then
                assert(index==#items+1,'duplicated fan index')
                items[#items+1]={item=item,placed=placed}
            end
            return placed
        end
        local d=A.delve.test.data()
        d.baseline=1;d.slots[1]={depth=1,cell='Dreamforged Depth 01',objects={},serial=0,nextWave=10000,promotions=0}
        p:teleport('Dreamforged Depth 01',util.vector3(1792,2304,8),{onGround=true})
        spawn(A,p)
    elseif stage==1 and t>at then
        for i,a in ipairs(actors) do
            if batch>6 then
                local rank=batch==9 and 4 or (batch==10 and 1 or (i%3+1))
                A.test.encounter{actor=a,force=true,rank=math.min(3,rank),worldBoss=rank==4}
                assert(s.elites[a.id] and s.elites[a.id].rank==math.min(3,rank) and (rank~=4 or s.elites[a.id].worldBoss),'promotion fixture failed')
            end
            a:sendEvent('EnemyTest_Health',0)
        end
        stage=2;at=t+1.5
    elseif stage==2 and t>at then
        for _,a in ipairs(actors) do
            assert(types.Actor.isDead(a),'kill did not commit')
            A.test.death(a)
            local count=#drops[a.id]
            A.test.death(a)
            assert(s.rewards[a.id] and #drops[a.id]==count,'death deduplication')
        end
        stage=3;at=t+1
    elseif stage==3 and t>at then
        for _,a in ipairs(actors) do
            local eq,supply,chase=0,0,0
            for _,v in ipairs(drops[a.id]) do
                local item=v.item
                local meta=s.records[item.recordId]
                local kind=meta and 'gear' or (s.spellTomesByRecord[item.recordId] and 'tome')
                    or (types.Potion.objectIsInstance(item) and 'potion') or (types.Weapon.objectIsInstance(item) and 'ammo') or 'scroll'
                local rec=item.type.record(item)
                assert(rec.value==0,'generated value '..kind..' '..tostring(rec.value))
                if batch==10 then
                    assert(not v.placed and types.Actor.inventory(a):countOf(item.recordId)>0,'corpse fallback missing')
                    totals.corpse=totals.corpse+1
                else
                    assert(v.placed and item.cell and not item.parentContainer,'ground item missing')
                    assert(types.Actor.inventory(a):countOf(item.recordId)==0,'duplicate on corpse')
                end
                totals.types[kind]=(totals.types[kind] or 0)+1
                if meta or kind=='tome' then
                    eq=eq+1
                    if meta then
                        local tier=meta.mythic and 7 or meta.tier
                        totals.tiers[tier]=(totals.tiers[tier] or 0)+1
                        if tier>=5 then chase=chase+1 end
                    end
                else supply=supply+1 end
                local loose=s.director.loose[item.id]
                if type(loose)=='table' then remove(loose.light);s.director.loose[item.id]=nil end
                if v.placed then remove(item) end
            end
            assert(supply<=1 and chase<=1,'supply or chase pile')
            if batch<=6 then
                totals.ordinary=totals.ordinary+1
                if #drops[a.id]==0 then totals.empty=totals.empty+1 end
                totals.gear=totals.gear+eq;totals.supplies=totals.supplies+supply
                assert(eq<=1,'ordinary repeated equipment')
            else
                assert(eq>=1 and eq<=2,'promoted package '..batch..' '..tostring(eq))
                totals.promoted=totals.promoted+1
                if batch==9 then totals.boss=totals.boss+1 end
            end
            remove(a)
        end
        if batch==10 then
            print('[REWARDS 012] RESULTS '..json(totals))
            check(totals.empty>totals.ordinary/2 and totals.supplies>totals.gear and totals.gear>0,'ordinary scarcity and supply priority')
            check(totals.types.potion and totals.types.scroll and totals.types.ammo and totals.types.gear,'supply and equipment routes')
            check(totals.boss==40 and totals.promoted==160 and totals.corpse>=40,'promoted, boss and corpse fallback routes')
            print('[REWARDS 012] ALL PASS');stage=99;core.quit()
        else spawn(A,p) end
    end
    if t>150 and stage~=99 then error('reward test timeout') end
end
return {engineHandlers={onUpdate=function(dt)
    local ok,e=pcall(update,dt)
    if not ok then print('[REWARDS 012] FAIL '..tostring(e));stage=99;core.quit() end
end}}
