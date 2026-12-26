-- Exercise real lights, HUD handles, collectible references and save/load in an isolated run.
local core,types,world,I=require('openmw.core'),require('openmw.types'),require('openmw.world'),require('openmw.interfaces')
local storage,util=require('openmw.storage'),require('openmw.util')
local C,D=require('scripts.ashenloot.config'),require('scripts.ashenloot.loot_display')
local Records=require('scripts.ashenloot.records')
local t,at,stage,labels,rat,items=0,2,0,nil,nil,{}
local function set(k,v) storage.globalSection(C.groupKey(k)):set(k,v) end
local function pass(s) print('[PICKUP] PASS '..s) end
local function update(dt)
    t=t+dt
    local A,p=I.AshenLoot,world.players[1]
    if not A or not p or stage==99 then return end
    assert(t<55,'timeout stage '..stage)
    if t<at then return end
    local s=A.getState()
    local d=A.delve.test.data()
    if stage==0 then
        set('groundDrops',true);set('groundGlow',true);set('groundLabels',true);set('extraEncounters',false)
        set('directorVoiceFrequency',0);set('autoSalvageUncommon',false)
        p:teleport('Dreamforged Depth 01',util.vector3(1792,2304,8),{onGround=true})
        d.baseline=1;d.depth=1;d.slots[1]={depth=1,cell='Dreamforged Depth 01',objects={},serial=0,nextWave=10000,promotions=0}
        rat=world.createObject('df_delve_enemy_rat',1);s.rewards[rat.id]=true
        rat:teleport('Dreamforged Depth 01',util.vector3(1792,2900,8),{onGround=true})
        rat:addScript('scripts/ashenloot_test/enemy_actor.lua')
        stage=1;at=t+1
    elseif stage==1 then
        rat:sendEvent('EnemyTest_Health',0)
        stage=2;at=t+1.5
    elseif stage==2 then
        assert(types.Actor.isDead(rat),'corpse fixture')
        for tier=1,6 do
            local id=A.test.giveLoot(rat,'visible:'..tier,tier,'iron longsword',tier,nil,nil,nil,nil,tier)
            assert(id and D.tier(s.records[id])==tier,'tier '..tier)
        end
        local potion=world.createObject(A.progression.test.supplyRecord(10,'health',false),1)
        assert(A.progression.ground(potion,rat,7),'supply')
        for _,def in ipairs(A.test.mythicDefinitions) do
            if def.id=='godmaker' then
                local id,meta=Records.makeMythic(types.Weapon.record(def.base) or types.Weapon.record('wooden staff'),types.Weapon,def)
                s.records[id]=meta
                local mythic=world.createObject(id,1)
                assert(D.tier(meta)==7 and A.progression.ground(mythic,rat,8),'Mythic ground tier')
            end
        end
        local native=world.createObject('p_restore_health_b',1)
        native:teleport(p.cell,p.position+util.vector3(100,0,16))
        items.native=native
        stage=3;at=t+3.5
    elseif stage==3 or stage==4 then
        local n,lightCount,positions=0,0,{}
        for id,v in pairs(s.director.loose) do
            local a=v.item
            if a and a:isValid() and a.count>0 and a.cell==p.cell then
                local tier=D.tier(s.records[a.recordId])
                assert(a.id~=items.native.id and not a:hasScript('scripts/ashenloot/drop.lua'),'native or lingering helper')
                assert(math.abs(a.position.z-8)<10,'floor height '..a.position.z)
                if v.light then
                    assert(v.light:isValid() and (v.light.position-a.position):length()<18,'light alignment')
                    lightCount=lightCount+1
                end
                for _,pos in ipairs(positions) do assert((pos-a.position):length()>18,'overlapping drops') end
                positions[#positions+1]=a.position;items[tier+1]=a;n=n+1
            end
        end
        assert(n==8 and lightCount==6,'drop/light totals '..n..'/'..lightCount)
        assert(labels and labels.tracked==8 and #labels.visible>=1 and #labels.visible<=6,
            'HUD tracked '..tostring(labels and labels.tracked)..' visible '..tostring(labels and #labels.visible))
        for _,id in ipairs(labels.visible) do assert(s.director.loose[id],'non-reward label') end
        local g,b=D.color(2),D.color(3)
        assert(g[2]>g[1] and g[2]>g[3] and b[3]>b[2] and b[3]>b[1] and D.tier({mythic=true,tier=6})==7,'palette')
        pass('eight separated generated stacks including Mythic, six lights, native control excluded, '..#labels.visible..' visible HUD labels, stage '..stage)
        if stage==3 then
            p:sendEvent('DF_CaptureLoot',{})
            stage=31;at=t+1
        else
            -- Simulate grabbing the item between scheduling and resolving a ground probe.
            items[3]:addScript('scripts/ashenloot/drop.lua',{origin=p.position})
            items[3]:moveInto(types.Actor.inventory(p))
            items[1]:moveInto(types.Actor.inventory(p))
            set('groundLabels',false)
            stage=5;at=t+2.5
        end
    elseif stage==31 then
        stage=99;types.Player.sendMenuEvent(p,'DF_SavePickup',{})
    elseif stage==5 then
        assert(labels and #labels.visible==0 and labels.tracked==0,'disabled labels')
        assert(types.Actor.inventory(p):countOf(items[3].recordId)==1 and types.Actor.inventory(p):countOf(items[1].recordId)==1,'pickup')
        assert(not s.director.loose[items[3].id] and not s.director.loose[items[1].id],'pickup cleanup')
        for _,a in ipairs(types.Actor.inventory(p):getAll(types.Weapon)) do
            assert(not a:hasScript('scripts/ashenloot/drop.lua'),'pick-up left a live helper')
        end
        pass('reload, pickup, label toggle and light cleanup')
        set('autoSalvageUncommon',true)
        set('groundLabels',true)
        stage=6;at=t+2
    elseif stage==6 then
        assert(types.Actor.inventory(p):countOf(items[3].recordId)==1,'existing item consumed')
        world.createObject(items[3].recordId,1):moveInto(types.Actor.inventory(p))
        stage=7;at=t+2.5
    elseif stage==7 then
        assert(types.Actor.inventory(p):countOf(items[3].recordId)==1 and s.forgePoints[p.id][2]==1,'one new copy salvaged')
        pass('enabling salvage protects existing equipment and grants one coin for the new copy')
        s.forgePoints[p.id][2]=5
        core.sendGlobalEvent('AshenLoot_Reforge',{player=p,tier=2})
        d.depth=12;A.delve.test.descend(p)
        stage=8;at=t+3
    elseif stage==8 then
        assert(d.depth==13,'recycled depth')
        assert(s.forgePoints[p.id][2]==0 and types.Actor.inventory(p):countOf(items[3].recordId)>=1,'reforge was salvaged')
        for _,v in pairs(s.director.loose) do assert(v.item.cell~=p.cell,'stale reward after recycling') end
        assert(items.native:isValid() and items.native.count>0,'native pickup was destroyed')
        pass('floor recycling preserves native items, carried gear and intentional reforge')
        print('[PICKUP] ALL PASS');stage=99;core.quit()
    end
end
return {eventHandlers={DF_LabelSample=function(v) labels=v end},engineHandlers={
    onUpdate=function(dt)
        local ok,e=pcall(update,dt)
        if not ok then print('[PICKUP] FAIL '..tostring(e));stage=99;core.quit() end
    end,
    onSave=function()return {items=items}end,
    onLoad=function(v) if v then items=v.items;stage=4;at=4 end end,
}}
