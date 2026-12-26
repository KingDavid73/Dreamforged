local core,world,I=require('openmw.core'),require('openmw.world'),require('openmw.interfaces')
local storage=require('openmw.storage')
local C,R=require('scripts.ashenloot.config'),require('scripts.ashenloot.rules')
local P=require('scripts.ashenloot.encounter_policy')
local Pace=require('scripts.ashenloot.delve_pacing')
local json=require('scripts.ashenloot_test.balance_json')
local ran=false
local function check(ok,label)
    assert(ok,label)
    print('[ENCOUNTERS] PASS '..label)
end
local function sampleWorld(pressure)
    local newCount,oldCount,newOrd,oldOrd,newProm,oldProm=0,0,0,0,0,0
    local base,groupMin,groupMax=C.outdoorDirectorChance,C.exteriorGroupMin,C.exteriorGroupMax
    local chance=P.promotionChance(C.eliteChance,false)
    local oldChance=.25*(.65+pressure/100*1.35)
    local oldMin=2+math.floor((1-pressure/100)*2+.5)
    for i=1,20000 do
        local roll=R.stream(i,'outdoor-director-v1')
        local rollChance=roll(100)
        roll(61)
        local n=P.groupSize(groupMin,groupMax,pressure,roll)
        local oldSize=oldMin+roll(5-oldMin)-1
        for j=1,math.max(n,oldSize) do
            local x=R.stream((i-1)*5+j,'promotion-gate-v1')()
            if j<=n and rollChance<=math.min(95,base+pressure) then
                newCount=newCount+1
                if x<chance then newProm=newProm+1 else newOrd=newOrd+1 end
            end
            if j<=oldSize and rollChance<=math.min(95,35+pressure) then
                oldCount=oldCount+1
                if x<oldChance then oldProm=oldProm+1 else oldOrd=oldOrd+1 end
            end
        end
    end
    print('[ENCOUNTERS] COHORT '..json({pressure=pressure,checks=20000,oldActors=oldCount,newActors=newCount,
        oldOrdinary=oldOrd,newOrdinary=newOrd,oldPromoted=oldProm,newPromoted=newProm}))
    check(newOrd>oldOrd and newProm<oldProm,'more ordinary requests with fewer promotions at pressure '..pressure)
end
local function sampleFloor(depth)
    local n=Pace.ambientTarget(depth)
    local counts={depth=depth,floors=3000,initial=n,champions=0,elites=0,uniques=0,oldPromoted=0,newPromoted=0}
    local unique,elite=P.rankChances(C.uniquePercent,C.eliteTierPercent,1,depth,0)
    local chance=P.promotionChance(C.eliteChance,true)
    for floor=1,counts.floors do
        local old,new=0,0
        for j=1,n do
            local actor=(floor-1)*n+j
            local x=R.stream(actor,'promotion-gate-v1')()
            if x<.08 and old<2 then old=old+1 end
            if x<chance and new<Pace.promotionCap then
                new=new+1
                if R.stream(actor,'promotion-unique-v1')(100)<=unique then counts.uniques=counts.uniques+1
                elseif R.stream(actor,'promotion-elite-v1')(100)<=elite then counts.elites=counts.elites+1
                else counts.champions=counts.champions+1 end
            end
        end
        counts.newPromoted=counts.newPromoted+new
        counts.oldPromoted=counts.oldPromoted+old
    end
    print('[ENCOUNTERS] COHORT '..json(counts))
    check(counts.newPromoted<counts.oldPromoted and counts.newPromoted>counts.floors and counts.newPromoted<counts.floors*1.5,'one to 1.5 ambient names on average at depth '..depth)
    return (counts.uniques+counts.elites)/counts.newPromoted
end
local function run()
    local A=I.AshenLoot
    check(C.preset=='Crawler' and C.eliteChance==.08,'Crawler defaults')
    local settings=storage.globalSection(C.groupKey('preset'))
    settings:set('preset','Balanced')
    check(C.eliteChance==.05,'Balanced preset')
    settings:set('preset','Custom')
    settings:set('elitePercent',0)
    check(P.promotionChance(C.eliteChance,true)==0 and P.promotionChance(C.eliteChance,false)==0,'custom zero promotion chance')
    settings:set('preset','Crawler')
    local a,b=P.rankChances(0,0,500,200,100)
    check(a==0 and b==0,'zero rank settings stay disabled under pressure')
    local cfg=storage.globalSection(C.groupKey('exteriorBudget'))
    local function budget() return P.outdoorCap(C.exteriorBudget,C.encounterDensity,C.directorIntensity) end
    check(budget()==9,'default nine-point outdoor budget')
    cfg:set('exteriorBudget',0)
    check(budget()==0,'zero exterior budget stops additions')
    cfg:set('exteriorBudget',30)
    cfg:set('encounterDensity',3)
    check(budget()==27,'maximum exterior allowance remains bounded')
    cfg:set('exteriorBudget',6)
    cfg:set('encounterDensity',1.5)
    local peak={nearbyCap=12,phase='peak'}
    check(Pace.capacity(peak,30,2,2,2)==3 and Pace.capacity(peak,47,2,0,0)==1 and Pace.capacity(peak,24,9,3,3)==0,
        'peak packs admit up to three inside all caps')
    check(Pace.interval(peak)==6 and Pace.interval({phase='build'})==9,'build and peak cadence')
    local classify=A.progression.test.ordinaryCreatureRecord
    check(not classify({id='guar_pack'}) and not classify({id='mod_dead_wolf'}) and not classify({id='netch_bull_ranched'}),
        'domestic and dead records cannot become ordinary pack members')
    local rng=R.stream(34,'encounter-matrix')
    for theme=1,4 do
        for _,depth in ipairs({(theme-1)*3+1,(theme-1)*3+13,121}) do
            local unique={}
            for i=1,500 do
                local id,e=A.delve.test.selectEnemy(theme,false,rng,depth,false)
                assert(e.theme==theme and e.optional==false,'theme mismatch')
                unique[id]=true
            end
            local count=0
            for _ in pairs(unique) do count=count+1 end
            check(count>=2,'curated variety theme '..theme..' depth '..depth..' species '..count)
        end
    end
    require('scripts.ashenloot_test.enemy_depth_checks')(A.delve,function(ok,label) assert(ok,label) end)
    for _,pressure in ipairs({0,50,100}) do sampleWorld(pressure) end
    local early=sampleFloor(1)
    local deep=sampleFloor(31)
    check(deep>early+.20,'deep floors increase conditional rank share by over twenty points')
    local record=A.progression.test.pickDungeonCreature
    local cell={name='Ancient Dwemer Ruin'}
    local started=core.getRealTime()
    for i=1,4000 do assert(record(cell,300,rng)~='rat','exhausted theme lost its strongest candidate') end
    print('[ENCOUNTERS] 4000 repeated world selections ms='..(core.getRealTime()-started)*1000)
    print('[ENCOUNTERS] ALL PASS')
end
return {engineHandlers={onUpdate=function()
    if ran or not world.players[1] or not I.AshenLoot then return end
    ran=true
    local ok,err=pcall(run)
    if not ok then print('[ENCOUNTERS] FAIL '..tostring(err)) end
    core.quit()
end}}
