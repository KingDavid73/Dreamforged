local core,types,world,I=require('openmw.core'),require('openmw.types'),require('openmw.world'),require('openmw.interfaces')
local R,Affix=require('scripts.ashenloot.rules'),require('scripts.ashenloot.enemy_affixes')
local Records,util=require('scripts.ashenloot.records'),require('openmw.util')
local C,storage=require('scripts.ashenloot.config'),require('openmw.storage')
local hub=require('scripts.ashenloot.delve_rules').hub
local function pass(s) print('[AFFIX] PASS '..s) end
local families={'beast','undead','construct','daedra','npc'}
local signature={4,2,3,1,6}
local elapsed,at,stage,tests=0,2,0,0
local rat,staff,previous,offers
local function check(i,family)
    local mods=Affix.roll(i,families[family],6)
    assert(#mods==6,'incomplete boss')
    local seen={}
    for _,j in ipairs(mods) do
        local mod=R.elites[j]
        assert(not seen[mod.effect],'duplicate base effect')
        seen[mod.effect]=true
        if mod.proc then
            local effect=mod.proc.effect
            assert(effect~='damagefatigue','fatigue')
            local group=(effect=='blind' or effect=='silence') and 'control' or effect
            assert(not seen[group],'repeated proc '..effect)
            seen[group]=true
        end
    end
    return mods[1]
end
local hits,other=0,0
local function run(dt)
    elapsed=elapsed+dt
    local A,p=I.AshenLoot,world.players[1]
    if not A or not p or elapsed<at or stage==99 then return end
    assert(elapsed<50,'timeout '..stage)
    local s,D=A.getState(),A.delve
    if stage==0 then
        for _=1,25 do
            tests=tests+1
            local k=(tests-1)%#families+1
            local first=check(tests,k)
            if first==signature[k] then hits=hits+1 end
            if first==signature[k%#families+1] then other=other+1 end
            if tests<10 then assert(Affix.roll(tests,families[k],1)[1]==first,'inconsistent lead') end
        end
        if tests<5000 then return end
        assert(hits>2*other,'weighting')
        pass('5000 complete six-trait rolls, distinct effects, no repeated control or fatigue. Favored leads '..hits..' vs '..other)
        storage.globalSection(C.groupKey('extraEncounters')):set('extraEncounters',false)
        p:teleport('Dreamforged Depth 01',util.vector3(1792,2304,8),{onGround=true})
        rat=world.createObject('df_delve_enemy_rat',1);s.elites[rat.id]=false
        rat:teleport('Dreamforged Depth 01',util.vector3(1792,3750,8),{onGround=true})
        for _,def in ipairs(A.test.mythicDefinitions) do
            if def.id=='godmaker' then
                local id,meta=Records.makeMythic(types.Weapon.record(def.base) or types.Weapon.record('wooden staff'),types.Weapon,def)
                s.records[id]=meta;staff=world.createObject(id,1)
                assert(types.Weapon.record(staff).value==0,'Mythic value')
            end
        end
        stage=1;at=elapsed+1
    elseif stage<=5 then
        if previous and not types.Actor.spells(rat)[previous] then
            assert(elapsed<at+6,'missing ability '..stage)
            return -- Actor scripts settle and apply on their one-second tick.
        end
        A.test.mythicImpact(staff,p,rat)
        local e=s.elites[rat.id]
        assert(e and e.rank==math.min(3,stage) and #e.modifiers==(stage>=4 and 6 or stage),'rank '..stage..' fight '..types.Actor.stats.ai.fight(rat).base)
        if stage>=4 then assert(e.worldBoss,'missing boss flag') end
        if stage==5 then
            assert(e.spellId==previous,'rerolled committed boss')
            pass('Godmaker raised a hostile through four ranks, applied each ability, preserved the boss on repeat')
            p:teleport(hub,util.vector3(850,150,8),{onGround=true})
        end
        previous=e.spellId
        stage=stage+1;at=elapsed+.75
    elseif stage==6 then
        D.test.shop(p)
        stage=61;at=elapsed+1.5 -- Give the queued transfer to escrow one frame to commit.
    elseif stage==61 then
        local d=D.test.data()
        offers=d.offers;assert(#offers==3,'offers')
        for _,o in ipairs(offers) do assert(o.item.type.record(o.item).value==0,'broker item value') end
        local o=offers[1]
        s.forgePoints[p.id]={0,0,7,0,0,0}
        local order={player=p,action='buy',index=1,epoch=d.offeredEpoch}
        D.action(order)
        assert(not o.sold and s.forgePoints[p.id][3]==7,'insufficient funds')
        s.forgePoints[p.id][3]=20
        D.action(order);D.action(order)
        assert(o.sold and s.forgePoints[p.id][3]==12,'duplicate charge')
        stage=7;at=elapsed+1.5
    else
        local item=offers[1].item
        assert(item.parentContainer==p and types.Actor.inventory(p):countOf(item.recordId)==1,'purchase')
        pass('three zero-gold broker offers, rejected insufficient funds, charged eight coins once and delivered one item')
        print('[AFFIX] ALL PASS');stage=99;core.quit()
    end
end
return {engineHandlers={onUpdate=function(dt)
    local ok,e=pcall(run,dt)
    if not ok then print('[AFFIX] FAIL '..tostring(e));stage=99;core.quit() end
end}}
