local core,world,types=require('openmw.core'),require('openmw.world'),require('openmw.types')
local I, vfs = require('openmw.interfaces'),require('openmw.vfs')
local R, Records = require('scripts.ashenloot.rules'),require('scripts.ashenloot.records')
local stage, t, items, attacker = 0,0,{}
local function checked(id, kind, meta)
    local record=kind.record(id)
    assert(record.name==meta.name and record.value==0 and meta.zeroGold,'record/metadata mismatch')
    local enchant=core.magic.enchantments.records[record.enchant]
    assert(#enchant.effects>0,'empty enchant')
    for _,e in ipairs(enchant.effects) do
        assert(core.magic.effects.records[e.id],'unknown magic effect '..e.id)
        if e.id=='fortifyattribute' or e.id=='drainattribute' then assert(e.affectedAttribute,'missing attribute') end
        if e.id=='fortifyattribute' then assert(e.magnitudeMax<=14,'runaway attribute') end
        if kind~=types.Weapon and e.id=='restorehealth' then assert(e.magnitudeMax<=1,'runaway passive healing') end
    end
    return record,enchant
end
local function signatures()
    local seen, n = {},0
    for _,fixture in ipairs({{'melee','emberwrit','dwarven claymore'}, {'ranged','reedwake','chitin short bow'}, {'staff','hushglass','ebony staff'}}) do
        local entry={kind=types.Weapon,id='iron longsword',category=fixture[1]}
        for _,tier in ipairs({4,5,6}) do
            local count=0
            for i=1,10000 do
                local seed='gear-test:'..i
                local spec={tier=tier,level=351,dropLevel=351,prefix=1,suffix=2}
                local base=Records.prepareItem(entry,spec,seed)
                if spec.signature then
                    assert(spec.signature==fixture[2] and base.id==fixture[3],'family mismatch')
                    count=count+1
                    if count==1 then
                        local id,meta=Records.makeItem(types.Weapon.record(base.id),base.kind,spec)
                        local record,enchant=checked(id,base.kind,meta)
                        local path='icons/df/'..fixture[2]..'.dds'
                        print('[GEAR] '..record.name..' icon='..record.icon)
                        assert(record.icon==path and vfs.fileExists(path),'icon unresolved '..record.icon)
                        assert(meta.signature==fixture[2] and #enchant.effects==3,'missing identity')
                        assert(enchant.type==(fixture[1]=='melee' and core.magic.ENCHANTMENT_TYPE.CastOnStrike or core.magic.ENCHANTMENT_TYPE.CastOnUse),'delivery')
                        assert(enchant.effects[1].range==(fixture[1]=='melee' and core.magic.RANGE.Touch or core.magic.RANGE.Target),'range')
                        local peak=math.max(record.chopMaxDamage,record.slashMaxDamage,record.thrustMaxDamage)
                        assert(peak<=72,'signature cap')
                        assert(not seen[fixture[1]] or peak>seen[fixture[1]],'Relic sidegrade did not grow')
                        seen[fixture[1]]=peak
                        local forced={tier=tier,prefix=1,suffix=2}
                        assert(Records.prepareItem(entry,forced,seed,'iron longsword')==entry and not forced.signature,'forced base overridden')
                        n=n+1
                    end
                end
            end
            assert(tier==4 and count==0 or tier>=5 and math.abs(count-(tier==5 and 2000 or 3000))<200,'signature frequency '..count)
            if fixture[1]=='melee' then print('[GEAR] signature tier='..tier..' count='..count..'/10000') end
        end
    end
    assert(n==6,'signature coverage')
end
local function combinations()
    local count=0
    for _,fixture in ipairs({{types.Weapon,'iron longsword'}, {types.Weapon,'chitin short bow'},
        {types.Armor,'iron_cuirass'}, {types.Clothing,'common_ring_01'}}) do
        local kind,base=fixture[1],fixture[1].record(fixture[2])
        for p,pre in ipairs(R.prefixes) do
            for s,suf in ipairs(R.suffixes) do
                local spec={tier=6,level=351,roll=8,style=3,power=36,prefix=p,suffix=s}
                local id,meta=Records.makeItem(base,kind,spec)
                local rec,enchant=checked(id,kind,meta)
                if kind==types.Weapon then
                    assert(math.max(rec.chopMaxDamage,rec.slashMaxDamage,rec.thrustMaxDamage)<=120,'weapon cap')
                    if fixture[2]=='chitin short bow' then
                        for _,e in ipairs(enchant.effects) do assert(e.range~=core.magic.RANGE.Touch,'touch-only ranged effect') end
                    end
                elseif kind==types.Armor then assert(rec.baseArmor<=base.baseArmor*1.85,'armor cap') end
                for _,proc in ipairs(meta.procs) do assert(proc.level<=100,'proc cap') end
                count=count+1
            end
        end
    end
    print('[GEAR] PASS '..count..' real affix pairs at level 351 across melee, bow, armor and ring')
end
local function progression(A,p)
    local seenPre,seenSuf,elemental,matched={},{},0,0
    local entry={id='iron longsword',kind=types.Weapon,category='melee'}
    local primers={firedamage='weaknesstofire',frostdamage='weaknesstofrost',shockdamage='weaknesstoshock'}
    for i=1,20000 do
        local seed='gear-pair-test:'..i
        local spec=R.item(seed,30,1,0,3)
        Records.prepareItem(entry,spec,seed,entry.id)
        local first,last=R.prefixes[spec.prefix],R.suffixes[spec.suffix]
        assert(first.effect~=last.effect,'duplicate affix')
        seenPre[spec.prefix]=true
        seenSuf[spec.suffix]=true
        if primers[first.effect] then
            elemental=elemental+1
            if primers[first.effect]==last.effect then matched=matched+1 end
        end
    end
    for i=1,#R.prefixes do assert(seenPre[i],'missing prefix '..i) end
    for i=1,#R.suffixes do assert(seenSuf[i],'missing suffix '..i) end
    assert(matched/elemental>0.25 and matched/elemental<0.35,'elemental pairing')
    print('[GEAR] PASS all '..#R.prefixes..' prefixes and '..#R.suffixes..' suffixes in 20000 rolls, elemental matches '..matched..'/'..elemental)
    local inv=types.Actor.inventory(p)
    local first=A.test.giveLoot(p,'common-first',1,entry.id,1,nil,inv)
    for i=1,50 do
        assert(first==A.test.giveLoot(p,'common-reuse:'..i,1,entry.id,1,nil,inv),'Common record duplicated')
    end
    local last=0
    for _,level in ipairs({1,16,50,100,351}) do
        local spec=R.item('curve',level,6,0,6)
        spec.prefix=13;spec.suffix=3
        local id,meta=Records.makeItem(types.Armor.record('iron_cuirass'),types.Armor,spec)
        local rec,enchant=checked(id,types.Armor,meta)
        local amount=enchant.effects[2].magnitudeMax
        assert(amount>=last and (level<100 or amount==14),'attribute curve failure')
        last=amount
        print('[GEAR] Relic level='..level..' strength='..amount..' health/s='..enchant.effects[1].magnitudeMax..' armor='..rec.baseArmor)
    end
    print('[GEAR] PASS 51 equal Commons share one record and capped Relic progression')
end
local function equip(A,p)
    local inv=types.Actor.inventory(p)
    for _,fixture in ipairs({{'ring',types.Clothing,'common_ring_01',10},{'armor',types.Armor,'iron_cuirass',80}}) do
        local spec={tier=3,level=fixture[4],roll=3,style=2,power=4,prefix=2,suffix=15}
        local id,meta=Records.makeItem(fixture[2].record(fixture[3]),fixture[2],spec)
        A.getState().records[id]=meta
        local item=world.createObject(id,1)
        item:moveInto(inv)
        items[fixture[1]]=item
    end
    attacker=world.createObject('rat',1)
    attacker:teleport(p.cell,p.position+require('openmw.util').vector3(450,0,0))
    p:sendEvent('GearTest_Equip',items)
end
local function lifecycle(A,p)
    local inv=types.Actor.inventory(p)
    local seen={}
    for i=1,500 do
        local seed='gear-integration:'..i
        local id=A.test.giveLoot(p,seed,6,nil,6,nil,inv)
        local meta=A.getState().records[id]
        if meta.signature then
            assert(types.Weapon.record(id).icon=='icons/df/'..meta.signature..'.dds','live icon')
            local reuse=A.test.giveLoot(p,seed,6,nil,6,nil,inv)
            assert(reuse==id,'signature cache miss')
            seen[meta.signature]=true
            if seen.emberwrit and seen.reedwake and seen.hushglass then
                print('[GEAR] PASS all signature variants from production giveLoot, deterministic cache, '..i..' forced Relic rolls')
                return
            end
        end
    end
    error('signature not reachable')
end
return {engineHandlers={onUpdate=function(dt)
    t=t+dt
    local p,A=world.players[1],I.AshenLoot
    if not p or not A then return end
    local ok,e=pcall(function()
        if stage==0 and t>1 then
            signatures()
            combinations()
            progression(A,p)
            lifecycle(A,p)
            equip(A,p)
            t=0;stage=1
        elseif stage==1 and t>1 then
            local equipped=types.Actor.getEquipment(p)
            assert(equipped[types.Actor.EQUIPMENT_SLOT.Cuirass] and equipped[types.Actor.EQUIPMENT_SLOT.LeftRing],'duplicate proc fixture not equipped')
            local key=p.id..':'..items.armor.recordId..':thorns'
            local event={attacker=attacker,target=p,melee=true,forceItemProcs=true}
            A.test.physicalHit(event)
            local s=A.getState()
            assert(s.itemCooldowns[key] and not s.itemCooldowns[p.id..':'..items.ring.recordId..':thorns'],'expected one stronger proc')
            local rolls=s.itemProcRoll
            A.test.physicalHit(event)
            assert(s.itemProcRoll==rolls,'proc rolled on cooldown')
            print('[GEAR] ALL PASS signatures, VFS icons, bounded gear, cache and duplicate equipped thorns')
            stage=2;core.quit()
        end
    end)
    if not ok then print('[GEAR] FAIL '..tostring(e));stage=2;core.quit() end
end}}
