local core = require('openmw.core')
local types = require('openmw.types')
local world = require('openmw.world')
local I = require('openmw.interfaces')
local storage = require('openmw.storage')
local util = require('openmw.util')
local C = require('scripts.ashenloot.config')
local R = require('scripts.ashenloot.rules')
local A = require('scripts.ashenloot.advancement')
local Records = require('scripts.ashenloot.records')
local Progress = require('scripts.ashenloot.progression')
local Narration = require('scripts.ashenloot.narration')
local Delve = require('scripts.ashenloot.delve')
local EnemyAffixes = require('scripts.ashenloot.enemy_affixes')
local EncounterPolicy = require('scripts.ashenloot.encounter_policy')
local Context=require('scripts.ashenloot.encounter_context')
local script = 'scripts/ashenloot/actor.lua'
local state = {version = 35, records = {}, cache = {}, elites = {}, rewards = {}, abilities = {}, procs = {}, cooldowns = {},
    itemSpells={},itemCooldowns={},itemProcRoll=0,count = 0}
local pool
local mythicDefinitions={
 {id='wabbajack',name='Wabbajack',base='wooden staff',description='Safe creatures become a different level-scaled creature.'},
 {id='corruption',name='Skull of Corruption',base='staff_magnus_unique',description='Creates an evil duplicate that fights its original.'},
 {id='worms',name='Staff of Worms',base='wooden staff',description='Recreates a safe fallen actor as a temporary ally.'},
 {id='wild_friend',name='Staff of the Helpful Accident',base='wooden staff',description='Calls a random level-scaled creature ally.'},
 {id='wild_hostile',name='Staff of Immediate Regret',base='wooden staff',description='Calls a random level-scaled creature that attacks the wielder.'},
 {id='kingmaker',name='Kingmaker',base='staff_hasedoki_unique',description='Rerolls a safe NPC and raises them to Champion rank.'},
 {id='godmaker',name='Godmaker',base='staff_magnus_unique',description='Raises a hostile target one rank, up to World Boss.'},
 {id='sanguine_rose',name='Sanguine Rose',base='wooden staff',description='Calls a random Daedra ally.'},
 {id='apotheosis',name='Apotheosis',base='staff_magnus_unique',kind='weapon',description='A brutally excessive tri-elemental staff.',effects={{'firedamage',20,3,core.magic.RANGE.Target},{'frostdamage',20,3,core.magic.RANGE.Target},{'shockdamage',25,2,core.magic.RANGE.Target}}},
 {id='hasedokis_rebuke',name="Hasedoki's Rebuke",base='staff_hasedoki_unique',kind='weapon',description='Crushes a target under invisible force.',effects={{'burden',100,8,core.magic.RANGE.Target},{'damagefatigue',25,4,core.magic.RANGE.Target}}},
 {id='levitating_pants',name='Pants of the Unending Sky',base='common_pants_01',kind='clothing',description='You always levitate. This may be deeply inconvenient.',effects={{'levitate',1,0}}},
 {id='reckless_boots',name='Boots of Catastrophic Momentum',base='common_shoes_01',kind='clothing',description='Five hundred Speed and Acrobatics. Steering is your problem.',effects={{'fortifyattribute',500,0,nil,'speed'},{'fortifyskill',500,0,nil,nil,'acrobatics'}}},
 {id='too_many_thoughts',name='Helm of Too Many Thoughts',base='iron_helmet',kind='armor',description='Great intellect, terrible silence.',effects={{'fortifyattribute',50,0,nil,'intelligence'},{'silence',1,0}}},
 {id='elsewhere_ring',name='Ring of Being Elsewhere',base='common_ring_01',kind='clothing',description='Hard to see and mysteriously heavy.',effects={{'chameleon',35,0},{'burden',50,0}}},
}
for _,def in ipairs(mythicDefinitions) do
    if not def.kind then def.kind='weapon';def.effects={{'restorehealth',1,1,core.magic.RANGE.Target}} end
end
local enrollmentTimer, lastCoverage = 0, ''
local voiceElapsed,summonCheckElapsed,cleanupElapsed=0,0,0
local settingsResetPending = false
local beastHandlerRegistered = false
local projectileHandlerRegistered = false
local tomeHandlerRegistered = false
local function advancementEffect(data,targeted)
    local effect={id=data[1],magnitudeMin=data[2],magnitudeMax=data[2],duration=data[3] or 0,area=0,
        range=targeted and core.magic.RANGE.Touch or core.magic.RANGE.Self}
    if data[4] then effect.affectedAttribute=data[4] end
    if data[5] then effect.affectedSkill=data[5] end
    return effect
end
local function advancementRecord(key,name,spellType,effects,targeted)
    state.advancementRecords=state.advancementRecords or {}
    local id=state.advancementRecords[key]
    if id and core.magic.spells.records[id] then return id end
    local made={};for _,effect in ipairs(effects) do made[#made+1]=advancementEffect(effect,targeted) end
    id=world.createRecord(core.magic.spells.createRecordDraft{name='Dreamforged: '..name,type=spellType,cost=0,
        isAutocalc=false,alwaysSucceedFlag=true,effects=made}).id
    state.advancementRecords[key]=id;return id
end
local function activeDefinitions(snapshot)
    local list={}
    for _,level in ipairs(A.activeLevels) do
        local def=A.actives[snapshot.specialty] and A.actives[snapshot.specialty][level]
        if def and snapshot.level>=level then list[#list+1]=def end
    end
    for skill,def in pairs(A.skillActives) do
        if (snapshot.skills[skill] or 0)>=def.level then list[#list+1]=def end
    end
    table.sort(list,function(a,b)return a.name<b.name end);return list
end
local function reconcileAdvancement(event)
    local player=event.player;if not player or not player:isValid() then return end
    state.advancementEarned=state.advancementEarned or {};local earned=state.advancementEarned
    local newly=0
    local function grant(key,name,effects)
        local id=advancementRecord(key,name,core.magic.SPELL_TYPE.Ability,effects,false)
        if not types.Actor.spells(player)[id] then types.Actor.spells(player):add(id) end
        if not earned[key] then newly=newly+1 end;earned[key]=true
    end
    for skill,spec in pairs(A.skills) do
        local value=event.skills[skill] or 0
        if value>=50 then grant('skill:'..skill..':50',skill..' Adept',{{'fortifyattribute',2,0,A.attributes[spec]}}) end
        if value>=75 then grant('skill:'..skill..':75',skill..' Expert',{{'fortifyskill',5,0,nil,skill}}) end
        if value>=100 then
            local m=A.masteries[skill];grant('skill:'..skill..':100',skill..' Mastery',{{m[1],m[3],0,m[2]}})
        end
    end
    for _,level in ipairs(A.passiveLevels) do if event.level>=level then
        local effects=event.specialty=='combat' and {{'fortifyhealth',3+math.floor(level/10),0}}
            or event.specialty=='magic' and {{'fortifymagicka',6+math.floor(level/5),0}}
            or {{'fortifyfatigue',5+math.floor(level/5),0}}
        grant('level:'..event.specialty..':'..level,event.specialty..' Path '..level,effects)
    end end
    local active={};for _,def in ipairs(activeDefinitions(event)) do
        advancementRecord('active:'..def.id,def.name,core.magic.SPELL_TYPE.Spell,def.effects,def.target)
        active[#active+1]={id=def.id,name=def.name,cost=def.cost,cooldown=def.cooldown,charges=def.charges,
            recharge=def.recharge,gameTime=def.gameTime,target=def.target}
        earned['active:'..def.id]=true
    end
    state.advancementSnapshot=event
    player:sendEvent('AshenLoot_AdvancementList',active)
    if newly>0 then player:sendEvent('AshenLoot_AdvancementResult',{ok=true,
        message=newly==1 and 'A new Dreamforged milestone was unlocked.' or (newly..' Dreamforged milestones were unlocked.')}) end
end
local function useAdvancement(event)
    local player=event.player;local snapshot=state.advancementSnapshot
    if not player or not player:isValid() or not snapshot then return end
    local found;for _,def in ipairs(activeDefinitions(snapshot)) do if def.id==event.id then found=def;break end end
    if not found then return end
    local target=found.target and event.target or player
    if not target or not target:isValid() or not types.Actor.objectIsInstance(target) or types.Actor.isDead(target) then
        player:sendEvent('AshenLoot_AdvancementResult',{ok=false,message='No valid target.'});return
    end
    state.advancementUses=state.advancementUses or {};local uses=state.advancementUses[found.id] or {}
    local now=found.gameTime and core.getGameTime() or core.getSimulationTime()
    local recovery=found.recharge or found.cooldown or 0;local live={}
    for _,used in ipairs(uses) do if now-used<recovery then live[#live+1]=used end end
    if found.charges and #live>=found.charges then
        player:sendEvent('AshenLoot_AdvancementResult',{ok=false,message=found.name..' has no charges ready.'});return
    elseif not found.charges and live[1] then
        player:sendEvent('AshenLoot_AdvancementResult',{ok=false,message=found.name..' is cooling down.'});return
    end
    local cost=found.cost or {};local hp=types.Actor.stats.dynamic.health(player)
    local mp=types.Actor.stats.dynamic.magicka(player);local fp=types.Actor.stats.dynamic.fatigue(player)
    local hc=(cost.health or 0)+(cost.healthPercent or 0)*math.max(1,hp.base+hp.modifier)
    local mc=(cost.magicka or 0)+(cost.magickaPercent or 0)*math.max(1,mp.base+mp.modifier)
    local fc=(cost.fatigue or 0)+(cost.fatiguePercent or 0)*math.max(1,fp.base+fp.modifier)
    if hp.current-hc<1 or mp.current<mc or fp.current<fc then
        player:sendEvent('AshenLoot_AdvancementResult',{ok=false,message='Not enough Health, Magicka, or Fatigue.'});return
    end
    local record=advancementRecord('active:'..found.id,found.name,core.magic.SPELL_TYPE.Spell,found.effects,found.target)
    local indexes={};for n=0,#core.magic.spells.records[record].effects-1 do indexes[#indexes+1]=n end
    live[#live+1]=now;state.advancementUses[found.id]=live
    player:sendEvent('AshenLoot_ApplyAdvancement',{record=record,target=target,indexes=indexes,
        health=hc,magicka=mc,fatigue=fc,name=found.name})
end
local function applyTargetedAdvancement(event)
    if not event or not event.target or not event.target:isValid() then return end
    types.Actor.activeSpells(event.target):add{id=event.record,effects=event.indexes,
        caster=event.player,stackable=false}
end
local startingKits = {
    al_warrior = {{'iron longsword', 1}, {'iron_shield', 1}, {'iron_cuirass', 1},
        {'iron_greaves', 1}, {'iron boots', 1}, {'p_restore_health_b', 3}, {'p_restore_fatigue_b', 2}},
    al_warmage = {{'steel mace', 1}, {'chitin cuirass', 1}, {'chitin_shield', 1},
        {'p_restore_health_b', 2}, {'p_restore_magicka_b', 4}},
    al_archer = {{'chitin short bow', 1}, {'iron arrow', 60}, {'chitin cuirass', 1},
        {'chitin boots', 1}, {'steel shortsword', 1}, {'p_restore_health_b', 2}, {'p_restore_fatigue_b', 2}},
    al_rogue = {{'steel dagger', 1}, {'chitin cuirass', 1}, {'chitin boots', 1},
        {'pick_apprentice_01', 3}, {'probe_apprentice_01', 3}, {'p_restore_health_b', 2}, {'p_restore_fatigue_b', 2}},
    al_conjurer = {{'steel staff', 1}, {'common_robe_01', 1}, {'steel dagger', 1},
        {'p_restore_magicka_b', 5}, {'p_restore_health_b', 2}},
}
local startingSpells = {
    al_warmage = {'fire bite', 'hearth heal', 'Shield', 'bound mace'},
    al_conjurer = {'summon ancestral ghost', 'bound dagger', 'Chameleon', 'detect_creature', 'water walking'},
}
local tomeDefinitions={
 {id='ember_dart',name='Ember Dart',tier=1,cost=6,e={{'firedamage',6,2,'target'}}},
 {id='frost_shard',name='Frost Shard',tier=1,cost=6,e={{'frostdamage',6,2,'target'}}},
 {id='spark_lance',name='Spark Lance',tier=1,cost=7,e={{'shockdamage',7,2,'target'}}},
 {id='hearth_mend',name='Hearth Mend',tier=1,cost=8,e={{'restorehealth',5,3,'self'}}},
 {id='ash_shell',name='Ash Shell',tier=1,cost=9,e={{'shield',10,20,'self'}}},
 {id='pilgrims_step',name="Pilgrim's Step",tier=1,cost=8,e={{'fortifyattribute',15,20,'self','speed'}}},
 {id='triune_bolt',name='Triune Bolt',tier=2,cost=18,e={{'firedamage',6,3,'target'},{'frostdamage',6,3,'target'},{'shockdamage',6,3,'target'}}},
 {id='grave_grasp',name='Grave Grasp',tier=2,cost=16,e={{'damagehealth',8,3,'target'},{'burden',25,8,'target'}}},
 {id='ghostguard',name='Ghostguard',tier=2,cost=17,e={{'shield',18,25,'self'},{'resistnormalweapons',20,25,'self'}}},
 {id='velothi_mending',name='Velothi Mending',tier=2,cost=15,e={{'restorehealth',8,4,'self'},{'restorefatigue',10,4,'self'}}},
 {id='netch_leap',name='Netch Leap',tier=2,cost=13,e={{'jump',35,15,'self'},{'feather',35,15,'self'}}},
 {id='ancestors_call',name="Ancestor's Call",tier=2,cost=20,e={{'summonancestralghost',1,35,'self'}}},
 -- Curated tomes are vendor-like spellbook fillers, not the endgame loot
 -- chase. Keep their encounter availability in the early/mid band (tiers 1
 -- and 2); powerful effects still have higher magicka costs and remain rare
 -- because a tome only replaces a successful mage weapon roll.
 {id='red_mountain_breath',name="Red Mountain's Breath",tier=2,cost=32,e={{'firedamage',16,4,'target'},{'weaknesstofire',20,6,'target'}}},
 {id='winter_of_skyrim',name='Winter of Skyrim',tier=2,cost=32,e={{'frostdamage',16,4,'target'},{'weaknesstofrost',20,6,'target'}}},
 {id='storm_of_azura',name='Storm of Azura',tier=2,cost=34,e={{'shockdamage',18,4,'target'},{'weaknesstoshock',20,6,'target'}}},
 {id='sanctuary_of_mercy',name='Sanctuary of Mercy',tier=2,cost=28,e={{'sanctuary',30,30,'self'}}},
 {id='aether_well',name='Aether Well',tier=2,cost=26,e={{'restoremagicka',10,8,'self'},{'spellabsorption',15,25,'self'}}},
 {id='daedric_envoy',name='Daedric Envoy',tier=2,cost=38,e={{'summondremora',1,45,'self'}}},
 {id='elemental_ruin',name='Elemental Ruin',tier=2,cost=60,e={{'firedamage',18,5,'target'},{'frostdamage',18,5,'target'},{'shockdamage',18,5,'target'}}},
 {id='heart_of_lorkhan',name='Heart of Lorkhan',tier=2,cost=52,e={{'fortifyhealth',60,45,'self'},{'fortifymagicka',60,45,'self'}}},
 {id='ghostwalk',name='Ghostwalk',tier=2,cost=45,e={{'chameleon',60,25,'self'},{'fortifyattribute',35,25,'self','speed'}}},
 {id='tribunal_ward',name='Tribunal Ward',tier=2,cost=55,e={{'reflect',25,35,'self'},{'spellabsorption',25,35,'self'},{'resistmagicka',25,35,'self'}}},
 {id='sixth_house_dream',name='Sixth House Dream',tier=2,cost=58,e={{'paralyze',1,5,'target'},{'damagehealth',16,5,'target'}}},
 {id='gate_of_oblivion',name='Gate of Oblivion',tier=2,cost=65,e={{'summongoldensaint',1,60,'self'}}},
}
local function ensureSpellTomes()
    state.spellTomes=state.spellTomes or {};state.spellTomesByRecord=state.spellTomesByRecord or {}
    local base
    for _,rec in pairs(types.Book.records) do
        if not rec.isScroll and not rec.mwscript and rec.value>0 then base=rec;break end
    end
    if not base then return end
    local ranges={self=core.magic.RANGE.Self,touch=core.magic.RANGE.Touch,target=core.magic.RANGE.Target}
    for _,def in ipairs(tomeDefinitions) do
        local saved=state.spellTomes[def.id]
        if not saved or not core.magic.spells.records[saved.spell] or not types.Book.record(saved.book) then
            local effects={}
            for _,e in ipairs(def.e) do effects[#effects+1]=Records.effect(e[1],e[2],ranges[e[4]],e[3],e[5]) end
            local spell=world.createRecord(core.magic.spells.createRecordDraft{name='Dreamforged: '..def.name,
                type=core.magic.SPELL_TYPE.Spell,cost=def.cost,isAutocalc=false,effects=effects})
            local book=world.createRecord(types.Book.createRecordDraft{template=base,name='Spell Tome: '..def.name,
                text='The sigils settle into memory. Use this tome to permanently learn '..def.name..'.',skill='',value=0})
            saved={spell=spell.id,book=book.id,tier=def.tier,name=def.name};state.spellTomes[def.id]=saved
        end
        -- Retain the old record and its learning handler for books in saves.
        -- New drops use a zero-value book bound to exactly the same spell.
        if types.Book.record(saved.book).value~=0 then
            state.spellTomesByRecord[saved.book]=saved
            local book=world.createRecord(types.Book.createRecordDraft{template=types.Book.record(saved.book),value=0})
            saved={spell=saved.spell,book=book.id,tier=def.tier,name=def.name}
            state.spellTomes[def.id]=saved
        end
        -- Refresh the availability band for existing saves when the tome
        -- table changes; the generated spell/book records themselves remain
        -- stable and duplicate protection still works as before.
        saved.tier=def.tier
        state.spellTomesByRecord[saved.book]=saved
    end
end
local function supported()
    return core.magic.enchantments.createRecordDraft and core.magic.spells.createRecordDraft
end
local function beastArmorEquip(armor, actor)
    if not I.protectedbeasts or not armor or not actor then return end
    local meta = state.records[armor.recordId]
    if not meta or not meta.baseId then return end
    local original = types.Armor.record(armor.recordId)
    if not original then return end
    return I.protectedbeasts.onArmorEquip(armor, actor, meta.baseId, function(beastBaseId)
        local key = 'beast:' .. armor.recordId .. ':' .. beastBaseId
        if state.cache[key] then return state.cache[key] end
        local beastBase = types.Armor.record(beastBaseId)
        if not beastBase then return end
        local id = world.createRecord(types.Armor.createRecordDraft {
            template = beastBase, name = original.name, enchant = original.enchant,
            value = original.value, weight = original.weight, health = original.health,
            baseArmor = original.baseArmor,
        }).id
        state.cache[key] = id
        state.records[id] = meta
        return id
    end)
end
local function eligible(actor)
    if not C.enabled or not supported() or types.Player.objectIsInstance(actor) then return false end
    if Context.kind(actor.cell)=='refuge' then return false end
    if actor.recordId=='df_delve_attendant' or actor.recordId=='df_delve_broker' then return false end
    if not actor.enabled or actor.scale < 0.001 then return false end
    if not (types.Creature.objectIsInstance(actor) or types.NPC.objectIsInstance(actor)) then return false end
    local rec = actor.type.record(actor)
    if not rec or (not C.unsafeContent and C.protectQuestActors and
        (rec.isEssential or (rec.mwscript and (not types.Creature.objectIsInstance(actor) or not rec.isRespawning)))) then return false end
    if not C.unsafeContent then for _, offered in pairs(rec.servicesOffered or {}) do if offered then return false end end end
    if types.NPC.objectIsInstance(actor) then return C.npcProgression or (C.allowRespawningNPCs and rec.isRespawning) end
    return true
end
local family
local function bossName(actor,rec)
    if types.NPC.objectIsInstance(actor) then
        local classRecord=types.NPC.classes and types.NPC.classes.records and types.NPC.classes.records[rec.class]
        return R.worldBossNpcName(actor.id,rec.name,rec.race,classRecord and classRecord.specialization)
    end
    return R.worldBossName(actor.id,rec.name,family(rec))
end
local function biography(actor,elite,rec)
    local specialization
    if types.NPC.objectIsInstance(actor) then
        local classRecord=types.NPC.classes and types.NPC.classes.records and types.NPC.classes.records[rec.class]
        specialization=classRecord and classRecord.specialization
    end
    return R.biography(actor.id,{name=elite.name,baseName=rec.name,family=elite.family or family(rec),
        modifiers=elite.modifiers,worldBoss=elite.worldBoss,npc=types.NPC.objectIsInstance(actor),
        race=rec.race,specialization=specialization})
end
local function demoteInvalidWorldBoss(actor)
    local elite=state.elites[actor.id]
    if not elite or not elite.worldBoss or C.unsafeContent or types.Actor.stats.ai.fight(actor).base>=80 then return end
    local director=state.director
    if director and director.outdoor and director.outdoor.activeBossId==actor.id then
        -- If an invalid/non-aggressive actor is demoted before death, release
        -- the outdoor climax lock so the director cannot remain paused forever.
        director.outdoor.activeBossId=false
        director.outdoor.activeBossActor=false
    end
    local actorState=director and director.actors and director.actors[actor.id]
    if actorState and actorState.bossOriginalScale then actor:setScale(actorState.bossOriginalScale)
    else actor:setScale(math.max(0.01,actor.scale/1.45)) end
    state.elites[actor.id]=false
    if director and director.cells then
        for _,cellState in pairs(director.cells) do
            if cellState.boss==actor.id then cellState.boss=false end
        end
    end
    actor:sendEvent('AshenLoot_EncounterResult',{elite=false})
    local player=world.players[1]
    if player then player:sendEvent('AshenLoot_Elite',{id=actor.id,metadata=false,actor=actor}) end
end
local function attach(actor)
    if actor and actor:isValid() then demoteInvalidWorldBoss(actor) end
    local elite=actor and state.elites[actor.id]
    -- Old saves can contain a living outdoor World Boss created before the
    -- climax lock existed. Rehydrate the lock when that actor becomes active;
    -- the first boss remains authoritative if an unusual save has several.
    if elite and elite.worldBoss and actor.cell and actor.cell.isExterior and actor.enabled
        and state.director and state.director.outdoor
        and not state.director.outdoor.activeBossId then
        state.director.outdoor.activeBossId=actor.id
        state.director.outdoor.activeBossActor=actor
    end
    local requiredNameVersion=types.NPC.objectIsInstance(actor) and 3 or 2
    if elite and elite.worldBoss and elite.nameVersion~=requiredNameVersion then
        local rec=actor.type.record(actor)
        elite.family=family(rec)
        elite.name=bossName(actor,rec)
        elite.nameVersion=requiredNameVersion
    end
    if elite and (elite.worldBoss or elite.rank==3) and not elite.biography then
        local rec=actor.type.record(actor)
        elite.family=elite.family or family(rec)
        elite.biography=biography(actor,elite,rec)
    end
    if elite and elite.worldBoss then
        local player=world.players[1]
        if player then player:sendEvent('AshenLoot_Elite',{id=actor.id,metadata=elite,actor=actor}) end
    end
    if eligible(actor) and not actor:hasScript(script) then actor:addScript(script) end
end
family=function(rec)
    local id = (rec.id .. ' ' .. rec.name .. ' ' .. (rec.model or '')):lower()
    if id:find('centurion') or id:find('automaton') or id:find('construct') then return 'construct' end
    if rec.type == types.Creature.TYPE.Undead then return 'undead' end
    if rec.type == types.Creature.TYPE.Daedra then return 'daedra' end
    return 'beast'
end
local function prepareAbility(elite, actor)
    if elite.healthModel == 1 then return end -- Preserve existing 0.1 elites without doubling their base-health bonus.
    elite.healthModel = 2
    elite.healthReference = types.Actor.stats.dynamic.health(actor).base
    elite.healthBonus = math.max(1, math.min(30000, math.floor(elite.healthReference * (elite.healthScale - 1) + 0.5)))
    local spellKey = (elite.rulesVersion == 3 and 'v3:' or 'v2:') .. table.concat(elite.modifiers, ':') .. ':' .. (elite.effectScale or 1)
    -- Saved pre-0.3 elites keep their recorded ability and original behavior.
    if elite.rulesVersion ~= 3 and elite.spellId then return end
    if not state.abilities[spellKey] then state.abilities[spellKey] = Records.ability(elite) end
    elite.spellId = state.abilities[spellKey]
end
local function applyCombatDurability(elite,actor,dps,band)
    if not dps or dps<=0 then return end
    local hp=types.Actor.stats.dynamic.health(actor).base
    if not hp or hp<=0 then return end
    -- First-person Morrowind needs ordinary promoted enemies to fall quickly,
    -- while a World Boss should anchor a real climax. Use a bounded number of
    -- charged hits (about two seconds each), not a long sustained-DPS timer.
    -- These are pre-affix base-health targets; promotion abilities such as
    -- Juggernaut/Life-Drinker add their health afterward.
    -- This keeps movement, misses, healing, and multiple attackers from being
    -- converted into runaway HP. Pressure changes encounter quantity/tier,
    -- never this durability calculation.
    local hits=elite.worldBoss and 18 or ({4,6,9})[elite.rank or 1] or 4
    local margin=1.15+math.min(0.10,math.max(0,(tonumber(band) or 1)-1)*0.01)
    local desired=math.max(hp*elite.healthScale,dps*2*hits*margin)
    local targetScale=desired/hp
    local ceiling=elite.worldBoss and 30 or ({4,6,9})[elite.rank or 1] or 4
    elite.targetHits=hits
    elite.combatBand=tonumber(band) or 1
    elite.healthScale=math.max(elite.healthScale,math.min(ceiling,targetScale))
end
-- Non-persistent indices live only for the lifetime of this content pool.
local qualityPools,baseKinds
local function getPool()
    if pool then return pool end
    pool = {}
    local qualityGroups={}
    local function qualityMetric(kind,rec)
        local value=math.max(1,tonumber(rec.value) or 1)
        if kind==types.Weapon then
            local damage=math.max(rec.chopMaxDamage or 0,rec.slashMaxDamage or 0,rec.thrustMaxDamage or 0)
            return damage*30+(rec.health or 0)*0.025+(rec.enchantCapacity or 0)*0.5+math.log(value+1)*4
        elseif kind==types.Armor then
            return (rec.baseArmor or 0)*22+(rec.health or 0)*0.02+(rec.enchantCapacity or 0)*0.5+math.log(value+1)*4
        end
        return (rec.enchantCapacity or 0)*2+math.log(value+1)*12
    end
    for _, kind in ipairs({types.Weapon, types.Armor, types.Clothing}) do
        for _, rec in pairs(kind.records) do
            local id = rec.id
            local text = ((rec.id or '') .. ' ' .. (rec.name or '')):lower()
            local blocked=text:find('unique',1,true) or text:find('artifact',1,true) or text:find('quest',1,true)
                or text:find('testing',1,true) or text:find('placeholder',1,true)
            if (C.unsafeContent or (not blocked and not rec.mwscript and not rec.enchant)) and rec.value > 0
                and (kind ~= types.Weapon or rec.type <= types.Weapon.TYPE.MarksmanCrossbow) then
                -- Clothing records cover both wearable garments and the
                -- accessory slots (rings, amulets, charms, etc.). Keep those
                -- as separate loot families so the family roll can give
                -- garments and jewelry their own, small shares.
                local category = kind == types.Armor and 'armor'
                    or (kind == types.Clothing and
                        ((text:find('ring', 1, true) or text:find('amulet', 1, true)
                            or text:find('charm', 1, true) or text:find('necklace', 1, true)
                            or text:find('pendant', 1, true)) and 'accessory' or 'clothing'))
                    or ((text:find('staff', 1, true) or text:find('wand', 1, true)) and 'staff')
                    or ((text:find('bow', 1, true) or text:find('crossbow', 1, true)) and 'ranged')
                    or 'melee'
                local entry={id=id,kind=kind,value=rec.value,category=category,
                    qualityMetric=qualityMetric(kind,rec),qualityGroup=tostring(kind)..':'..tostring(rec.type)}
                pool[#pool+1]=entry
                qualityGroups[entry.qualityGroup]=qualityGroups[entry.qualityGroup] or {}
                qualityGroups[entry.qualityGroup][#qualityGroups[entry.qualityGroup]+1]=entry
            end
        end
    end
    -- Rank every loaded subtype against its peers. Mod-added equipment is thus
    -- placed beside statistically comparable vanilla gear without requiring a
    -- brittle list of material names.
    for _,entries in pairs(qualityGroups) do
        table.sort(entries,function(a,b)
            return a.qualityMetric==b.qualityMetric and a.id<b.id or a.qualityMetric<b.qualityMetric
        end)
        for index,entry in ipairs(entries) do
            entry.qualityTier=math.min(8,1+math.floor((index-1)*8/#entries))
        end
    end
    table.sort(pool, function(a, b) return a.id < b.id end)
    qualityPools,baseKinds={},{}
    for _,entry in ipairs(pool) do
        local quality=entry.qualityTier
        qualityPools[quality]=qualityPools[quality] or {}
        table.insert(qualityPools[quality],entry)
        baseKinds[entry.id]=entry.category
    end
    assert(#pool > 0, 'Ashen Loot: no suitable base items in loaded content')
    return pool
end
local function rollBaseQuality(random,dropLevel)
    -- A level-1 perfect roll can reach tier 8. Levels improve the odds gently
    -- rather than locking low or high material bands out of the pool.
    local bonus=math.min(35,math.max(0,math.floor(math.log(math.max(1,dropLevel)+1)/math.log(2)*2)-1))
    local score=random(100)+bonus
    for tier,threshold in ipairs({35,55,70,82,90,96,100}) do if score<=threshold then return tier end end
    return 8
end
local function sumPlayerSkills(player, names)
    local total = 0
    for _, name in ipairs(names) do
        local stat = types.NPC.stats.skills[name](player)
        total = total + (stat and stat.base or 0)
    end
    return total
end
local function lootProfile()
    local player = world.players[1]
    if not player or not types.NPC.objectIsInstance(player) then return end
    local rec = types.NPC.record(player)
    local class = ((rec and rec.class) or ''):lower()
    -- Ashen classes are explicit. The order matters because War Mage contains
    -- both "war" and "mage" in its display name.
    if class:find('warmage', 1, true) or class:find('war mage', 1, true) then
        return {key = 'warmage', staff = 55, melee = 22.5, ranged = 22.5}
    elseif class:find('conjurer', 1, true) then
        return {key = 'conjurer', staff = 55, melee = 22.5, ranged = 22.5}
    elseif class:find('archer', 1, true) then
        return {key = 'archer', ranged = 55, melee = 22.5, staff = 22.5}
    elseif class:find('rogue', 1, true) or class:find('thief', 1, true) then
        return {key = 'rogue', ranged = 45, melee = 40, staff = 15}
    elseif class:find('warrior', 1, true) or class:find('fighter', 1, true) then
        return {key = 'warrior', melee = 55, ranged = 22.5, staff = 22.5}
    end
    local classRecord=types.NPC.classes and types.NPC.classes.records and types.NPC.classes.records[rec.class]
    local specialization=classRecord and (classRecord.specialization or ''):lower()
    if specialization=='combat' then
        return {key = 'combat', melee = 55, ranged = 22.5, staff = 22.5}
    elseif specialization=='magic' then
        return {key = 'magic', staff = 55, melee = 22.5, ranged = 22.5}
    elseif specialization=='stealth' then
        return {key = 'stealth', ranged = 55, melee = 30, staff = 15}
    end
    -- Vanilla classes do not share stable names across overhaul mods. Infer a
    -- broad specialization from current skill totals instead of restricting
    -- their drops to a brittle class-name list.
    local combat = sumPlayerSkills(player, {'armorer','athletics','axe','block','bluntweapon','heavyarmor','longblade','mediumarmor','spear'})
    local magic = sumPlayerSkills(player, {'alchemy','alteration','conjuration','destruction','enchant','illusion','mysticism','restoration'})
    local stealth = sumPlayerSkills(player, {'acrobatics','lightarmor','marksman','mercantile','security','shortblade','sneak','speechcraft'})
    if combat >= magic and combat >= stealth then
        return {key = 'combat', melee = 55, ranged = 22.5, staff = 22.5}
    elseif magic >= stealth then
        return {key = 'magic', staff = 55, melee = 22.5, ranged = 22.5}
    end
    return {key = 'stealth', ranged = 55, melee = 30, staff = 15}
end
-- Group each quality band once. Rebuilding the pool also discards all
-- indices, so turning unsafe content off cannot leak previously cached bases.
local familyOrder={'weapon','armor','clothing','accessory'}
local weaponOrder={'melee','ranged','staff'}
local familyWeights={weapon=50,armor=40,clothing=5,accessory=5}
local function indexCandidates(candidates)
    local index={weapon=0,armor=0,clothing=0,accessory=0,melee=0,ranged=0,staff=0,groups={}}
    for _,entry in ipairs(candidates) do
        local category=entry.category
        index[category]=index[category]+1
        if entry.kind==types.Weapon then index.weapon=index.weapon+1 end
        local groups=index.groups[category]
        if not groups then groups={keys={}};index.groups[category]=groups end
        local key=entry.qualityGroup or category
        if not groups[key] then groups[key]={};groups.keys[#groups.keys+1]=key end
        table.insert(groups[key],entry)
    end
    for _,groups in pairs(index.groups) do table.sort(groups.keys) end
    candidates.index=index
    return index
end
local function pickCategory(index,order,weights,random)
    local total=0
    for _,key in ipairs(order) do if index[key]>0 then total=total+(weights and weights[key] or 1) end end
    local roll=random()*total
    for _,key in ipairs(order) do
        if index[key]>0 then
            roll=roll-(weights and weights[key] or 1)
            if roll<=0 then return key end
        end
    end
end
local function chooseLootEntry(candidates,random,profile,forcedFamily,equalFamilies)
    if #candidates==1 then return candidates[1] end
    local index=candidates.index or indexCandidates(candidates)
    local family=forcedFamily
    if not family or not index[family] or index[family]==0 then
        family=pickCategory(index,familyOrder,not equalFamilies and familyWeights or nil,random)
    end
    if family=='weapon' then family=pickCategory(index,weaponOrder,profile,random) end
    -- Choosing a subtype before its base record protects small modded slots.
    local groups=index.groups[family]
    local group=groups[groups.keys[random(#groups.keys)]]
    return group[random(#group)]
end
local function giveLoot(actor, seed, minimum, forcedBase, forcedTier, trophy, destination, forcedFamily, rarityBonus,dropIndex)
    local player = world.players[1]
    -- Drops use the encounter's persisted scaled level, not the player's raw
    -- level. This keeps a boss's reward on the same level band as its stats.
    local dropLevel = player and Progress.actorLevel(actor) or 1
    local spec = R.item(seed, dropLevel, minimum,rarityBonus,forcedTier)
    spec.dropLevel = dropLevel
    if trophy then
        spec.prefix = trophy.prefix or spec.prefix
        spec.suffix = trophy.suffix or spec.suffix
    end
    local candidates = {}
    local baseRandom=R.stream(seed,'gear-base-v1')
    local desiredQuality=rollBaseQuality(baseRandom,dropLevel)
    if forcedBase then
        for _,kind in ipairs({types.Weapon,types.Armor,types.Clothing}) do
            -- Querying a valid Armor ID through Weapon.record throws instead
            -- of returning nil, so probe forced iconic bases defensively.
            local ok,rec=pcall(function() return kind.record(forcedBase) end)
            if ok and rec and (C.unsafeContent or not rec.mwscript) then
                candidates[1]={id=rec.id,kind=kind,value=rec.value,qualityTier=8};break
            end
        end
    end
    if not forcedBase then
        getPool()
        candidates=qualityPools[desiredQuality]
        if not candidates then
            -- Sparse/filtered installations can omit a quality band. Cache
            -- the union of the two equidistant bands in the original order.
            candidates={}
            local nearest=9
            for _,candidate in ipairs(pool) do
                local distance=math.abs(candidate.qualityTier-desiredQuality)
                if distance<nearest then candidates={};nearest=distance end
                if distance==nearest then candidates[#candidates+1]=candidate end
            end
            qualityPools[desiredQuality]=candidates
        end
    end
    assert(#candidates > 0, 'Ashen Loot: base item is not in the supported loot pool')
    local profile = player and lootProfile()
    -- Legendary and Relic rewards should not be quietly skewed by the broad
    -- everyday weapon/armor family gradient.  Their family roll is equal;
    -- class archetype weighting still applies inside the weapon branch.
    local entry = chooseLootEntry(candidates, baseRandom, profile,
        spec.tier<5 and forcedFamily or nil, spec.tier>=5)
    spec.baseQualityTier=entry.qualityTier or desiredQuality
    entry = Records.prepareItem(entry, spec, seed, forcedBase, trophy)
    local key = Records.itemKey(entry, spec)
    local id = state.cache[key]
    if not id then
        if state.count >= C.maxGeneratedItems then
            -- Stored Mythics report tier six. Never substitute them for Relics,
            -- upgrade a Common via cap reuse, or trade a regular roll for a
            -- signature. An unavailable signature can fall back to plain gear.
            local matching,bestScore,bestDistance={},nil,nil
            for rid,meta in pairs(state.records) do
                if meta.zeroGold and not meta.mythic and meta.tier==spec.tier
                    and (not meta.signature or meta.signature==spec.signature)
                    and (not forcedBase or meta.baseId==entry.id) then
                    local score=(meta.signature==spec.signature and 4 or 0)
                        +(meta.baseId==entry.id and 2 or 0)
                        +(baseKinds and entry.category and baseKinds[meta.baseId]==entry.category and 1 or 0)
                    local distance=math.abs((tonumber(meta.level or meta.dropLevel) or dropLevel)-dropLevel)
                    if not bestScore or score>bestScore or (score==bestScore and distance<bestDistance) then
                        matching={rid};bestScore=score;bestDistance=distance
                    elseif score==bestScore and distance==bestDistance then matching[#matching+1]=rid end
                end
            end
            if #matching==0 then return false end
            table.sort(matching)
            id=matching[R.stream(seed,'equipment-reuse-v1')(#matching)]
        else
            local metadata
            id, metadata = Records.makeItem(entry.kind.record(entry.id), entry.kind, spec)
            state.records[id], state.cache[key] = metadata, id
            state.count = state.count + 1
        end
    end
    local item = world.createObject(id, 1)
    if type(destination)=='table' and destination.worldCell then
        item:teleport(destination.worldCell,destination.position,destination.rotation)
        if destination.scale and destination.scale~=1 then item:setScale(destination.scale) end
    elseif destination then item:moveInto(destination)
    elseif not Progress.ground(item,actor,dropIndex) then item:moveInto(types.Actor.inventory(actor)) end
    if player then player:sendEvent('AshenLoot_Record', {id = id, metadata = state.records[id]}) end
    return id
end
local function gearOverage()
    local player=world.players[1]
    if not player then return 0 end
    return math.max(0,Progress.gearLevel()-types.Actor.stats.level(player).current)
end
local function mythicChance()
    return 6 -- ceiling in percent at maximum reward power
end
local function worldBossRewardBonus(actor)
    local levelBonus=R.levelRarityBonus(Progress.actorLevel(actor))
    local overgear=math.min(30,gearOverage())
    local difficulty=math.floor(math.max(0,C.enemyHealth-1)*10
        +math.max(0,C.enemyDamage-1)*10+0.5)
    return math.min(75,levelBonus+overgear+difficulty)
end
local function giveMythic(actor,seed,dropIndex)
    local rng=R.stream(seed or actor.id,'mythic-definition-v1')
    local def=mythicDefinitions[rng(#mythicDefinitions)]
    local kind=def.kind=='armor' and types.Armor or (def.kind=='clothing' and types.Clothing or types.Weapon)
    local base=kind.record(def.base) or (kind==types.Weapon and kind.record('wooden staff'))
    if base then
        local level=Progress.actorLevel(actor)
        local key='mythic-v1:'..def.id..':'..level
        local id=state.cache[key]
        local meta=id and state.records[id]
        if not meta then
            id,meta=Records.makeMythic(base,kind,def)
            meta.dropLevel=level;meta.level=level
            state.records[id],state.cache[key]=meta,id
        end
        local item=world.createObject(id,1)
        if not Progress.ground(item,actor,dropIndex) then item:moveInto(types.Actor.inventory(actor)) end
        local player=world.players[1];if player then player:sendEvent('AshenLoot_Record',{id=id,metadata=meta}) end
        return id
    end
end
local function safeMythicActor(actor,allowDead)
    if not actor or not actor:isValid() or types.Player.objectIsInstance(actor) then return false end
    if not allowDead and types.Actor.isDead(actor) then return false end
    local rec=actor.type.record(actor)
    if not rec or (not C.unsafeContent and (rec.mwscript or rec.isEssential)) then return false end
    if not C.unsafeContent then for _,service in pairs(rec.servicesOffered or {}) do if service then return false end end end
    return true
end
local function randomCreatureId(seed,daedraOnly)
    local choices={}
    for _,rec in pairs(types.Creature.records) do
        if Progress.test.safeRecord(rec) and (rec.canWalk or rec.canFly)
            and not (rec.canSwim and not rec.canWalk and not rec.canFly)
            and (not daedraOnly or rec.type==types.Creature.TYPE.Daedra) then choices[#choices+1]=rec.id end
    end
    table.sort(choices);return #choices>0 and choices[R.rng(seed)(#choices)]
end
local function spawnMythicCreature(id,target,caster,friendly)
    if not id or not target.cell then return end
    local spawn=world.createObject(id,1);spawn:teleport(target.cell,target.position+util.vector3(80,0,8))
    if not spawn:hasScript(script) then spawn:addScript(script) end
    state.mythicSummons=state.mythicSummons or {};state.mythicSummons[spawn.id]=core.getSimulationTime()+120
    spawn:sendEvent(friendly and 'AshenLoot_MythicFollow' or 'AshenLoot_MythicAttack',friendly and caster or caster)
    return spawn
end
local encounter -- Mythic promotion effects call the same handler as the director.
local function mythicImpact(item,caster,target)
    local meta=item and state.records[item.recordId]
    if not meta or not meta.mythic or not caster or not target or not types.Actor.objectIsInstance(target) then return end
    local power=meta.mythic
    if power=='wabbajack' and types.Creature.objectIsInstance(target) and safeMythicActor(target) then
        local id=randomCreatureId(target.id..':wabbajack')
        if id and id~=target.recordId then
            local cell,pos,rotation,scale=target.cell,target.position,target.rotation,target.scale
            target:remove();local replacement=world.createObject(id,1);replacement:teleport(cell,pos,rotation);replacement:setScale(scale)
            if not replacement:hasScript(script) then replacement:addScript(script) end
            replacement:sendEvent('AshenLoot_Spawned')
        end
    elseif power=='corruption' and safeMythicActor(target)
        and (not types.NPC.objectIsInstance(target) or target.type.record(target).isRespawning) then
        local copy=spawnMythicCreature(target.recordId,target,caster,false)
        if copy then target:sendEvent('AshenLoot_MythicAttack',copy);copy:sendEvent('AshenLoot_MythicAttack',target) end
    elseif power=='worms' and safeMythicActor(target,true) and types.Actor.isDead(target)
        and (not types.NPC.objectIsInstance(target) or target.type.record(target).isRespawning) then
        spawnMythicCreature(target.recordId,target,caster,true)
    elseif power=='wild_friend' or power=='wild_hostile' or power=='sanguine_rose' then
        local id=randomCreatureId(item.id..':'..core.getSimulationTime(),power=='sanguine_rose')
        spawnMythicCreature(id,target,caster,power~='wild_hostile')
    elseif power=='kingmaker' and types.NPC.objectIsInstance(target) and safeMythicActor(target) then
        Progress.test.randomizeInventory(target,types.Actor.inventory(target),Progress.actorLevel(target),target.id..':kingmaker:'..core.getSimulationTime(),false,{rank=1})
        encounter{actor=target,force=true,rank=1}
    elseif power=='godmaker' and safeMythicActor(target) and (C.unsafeContent or types.Actor.stats.ai.fight(target).base>=80) then
        local old=state.elites[target.id];local rank=old and old.rank or 0
        if old and old.worldBoss then return end
        if old and old.spellId and types.Actor.spells(target)[old.spellId] then types.Actor.spells(target):remove(old.spellId) end
        if rank>=3 then encounter{actor=target,force=true,rank=3,worldBoss=true}
        else encounter{actor=target,force=true,rank=rank+1} end
    end
end
local function trigger(actor, target, retaliate)
    local elite = state.elites[actor.id]
    if not elite or elite.rulesVersion ~= 3 or not eligible(actor) then return end
    if not actor:isValid() or not target:isValid() or not target.enabled or actor.id == target.id
        or types.Actor.isDead(actor) or types.Actor.isDead(target) then return end
    local now = core.getSimulationTime()
    local cooldowns = state.cooldowns[actor.id] or {}
    state.cooldowns[actor.id] = cooldowns
    for _, index in ipairs(elite.modifiers) do
        local proc = R.elites[index].proc
        if proc and (proc.retaliate == true) == retaliate and now >= (cooldowns[index] or 0) then
            local procKey=elite.effectScale and (index..':'..elite.effectScale) or index
            if not state.procs[procKey] then state.procs[procKey] = Records.proc(index,elite.effectScale) end
            cooldowns[index] = now + proc.cooldown
            types.Actor.activeSpells(target):add {id = state.procs[procKey], effects = {0},
                caster = actor, stackable = false}
            local effect = core.magic.effects.records[proc.effect]
            local static = effect.hitStatic and types.Static.record(effect.hitStatic)
            if static then target:sendEvent('AddVfx', {model = static.model,
                options = {particleTextureOverride = effect.particle, loop = false}}) end
            if effect.hitSound and effect.hitSound ~= '' then core.sound.playSound3d(effect.hitSound, target) end
        end
    end
end
local function itemSpell(effect,magnitude,duration)
    local key=table.concat({effect,magnitude,duration or 1},':')
    if not state.itemSpells[key] then
        state.itemSpells[key]=world.createRecord(core.magic.spells.createRecordDraft {
            name='Dreamforged proc',type=core.magic.SPELL_TYPE.Spell,cost=0,isAutocalc=false,
            effects={Records.effect(effect,magnitude,core.magic.RANGE.Touch,duration or 1)},
        }).id
    end
    return state.itemSpells[key]
end
local function applyItemSpell(caster,target,effect,magnitude,duration)
    if not target or not target:isValid() or types.Actor.isDead(target) then return end
    types.Actor.activeSpells(target):add {id=itemSpell(effect,math.max(1,math.floor(magnitude+0.5)),duration),
        effects={0},caster=caster,stackable=false}
end
local function safeCommandTarget(target)
    if types.Player.objectIsInstance(target) then return false end
    local rec=target.type.record(target)
    if not rec or (not C.unsafeContent and (rec.isEssential or rec.mwscript)) then return false end
    for _,offered in pairs(rec.servicesOffered or {}) do if offered then return false end end
    return true
end
local function itemProcs(actor,triggerName)
    local strongest={}
    for slot,item in pairs(types.Actor.getEquipment(actor)) do
        local meta=state.records[item.recordId]
        if meta and meta.procs and (meta.itemType~='weapon' or slot==types.Actor.EQUIPMENT_SLOT.CarriedRight) then
            for _,proc in ipairs(meta.procs) do
                local rule=R.itemProcs[proc.id]
                local current=strongest[proc.id]
                if rule and rule.trigger==triggerName and (not current or proc.level>current.proc.level
                    or (proc.level==current.proc.level and (proc.tier>current.proc.tier
                        or (proc.tier==current.proc.tier and item.recordId<current.recordId)))) then
                    strongest[proc.id]={proc=proc,recordId=item.recordId}
                end
            end
        end
    end
    return strongest
end
local function hostileCandidate(actor,source)
    if actor==source or not actor:isValid() or types.Actor.isDead(actor) then return false end
    if types.Player.objectIsInstance(source) then return types.Actor.stats.ai.fight(actor).base>=80 end
    return types.Player.objectIsInstance(actor)
end
local function triggerItemProcs(owner,target,triggerName,melee,force)
    local now=core.getSimulationTime()
    for id,entry in pairs(itemProcs(owner,triggerName)) do
        local rule,proc=R.itemProcs[id],entry.proc
        local cooldownKey=owner.id..':'..entry.recordId..':'..id
        local ready=now>=(state.itemCooldowns[cooldownKey] or 0) and (id~='thorns' or melee)
        if ready then state.itemProcRoll=(state.itemProcRoll or 0)+1 end
        if ready and (force or rule.chance>=1
            or R.stream(cooldownKey..':'..state.itemProcRoll,'gear-proc-v1')()<rule.chance) then
            state.itemCooldowns[cooldownKey]=now+rule.cooldown
            local amount=3+proc.tier*2+math.floor(proc.level*0.25)
            if id=='thorns' and melee then
                applyItemSpell(owner,target,'damagehealth',amount,1)
            elseif id=='castOnHit' then
                local elements={'firedamage','frostdamage','shockdamage'}
                applyItemSpell(owner,target,elements[(state.itemProcRoll%3)+1],amount+2,1)
            elseif id=='castWhenStruck' then
                local seen={[owner.id]=true}
                applyItemSpell(owner,target,'shockdamage',amount+3,1);seen[target.id]=true
                for _,other in ipairs(world.activeActors) do
                    if not seen[other.id] and other.cell==owner.cell and (other.position-owner.position):length()<=350
                        and hostileCandidate(other,owner) then
                        applyItemSpell(owner,other,'shockdamage',amount+3,1);seen[other.id]=true
                    end
                end
            elseif id=='command' and safeCommandTarget(target) then
                local effect=types.NPC.objectIsInstance(target) and 'commandhumanoid' or 'commandcreature'
                applyItemSpell(owner,target,effect,100,6)
            elseif id=='crushing' then
                local hp=types.Actor.stats.dynamic.health(target)
                local cap=8+proc.tier*3+proc.level*0.35
                local damage=math.min(hp.current*0.06,cap)
                local elite=state.elites[target.id]
                if elite and elite.worldBoss then damage=damage*0.35 end
                applyItemSpell(owner,target,'damagehealth',damage,1)
            elseif id=='chain' then
                local nearest,distance
                for _,other in ipairs(world.activeActors) do
                    if other~=target and other.cell==target.cell and hostileCandidate(other,owner) then
                        local d=(other.position-target.position):length()
                        if d<=500 and (not distance or d<distance) then nearest,distance=other,d end
                    end
                end
                if nearest then applyItemSpell(owner,nearest,'shockdamage',amount+1,1) end
            end
        end
    end
end
local function physicalHit(event)
    local a, b = event.attacker, event.target
    if not C.enabled or not a or not b or not a:isValid() or not b:isValid()
        or not types.Actor.objectIsInstance(a) or not types.Actor.objectIsInstance(b) then return end
    trigger(a, b, false)
    if event.melee then trigger(b, a, true) end
    triggerItemProcs(a,b,'hit',event.melee,event.forceItemProcs)
    triggerItemProcs(b,a,'struck',event.melee,event.forceItemProcs)
end
encounter=function(data)
    local actor = data.actor
    if not actor or not actor:isValid() or not eligible(actor) then return end
    local key = actor.id
    if types.Actor.isDead(actor) then
        if state.elites[key] == nil then state.elites[key] = false end
        actor:sendEvent('AshenLoot_EncounterResult', {elite = false})
        return
    end
    if state.elites[key] == nil or (data.force and (not state.elites[key] or data.rank)) then
        local actorState=state.director and state.director.actors and state.director.actors[key]
        local directorActor=state.director and state.director.generated
            and state.director.generated[key]=='director'
        local directorPressure=directorActor and math.max(0,math.min(100,
            tonumber(actorState and actorState.directorPressure) or 0)) or 0
        local delveInfo=Delve.context(actor)
        local dense=delveInfo and delveInfo.density and not delveInfo.boss
        local promotionChance=EncounterPolicy.promotionChance(C.eliteChance,dense)
        if dense and not Delve.allowPromotion(actor) then promotionChance=0 end
        if data.force or R.stream(key,'promotion-gate-v1')() < promotionChance then
            local rec = actor.type.record(actor)
            local elite = {baseName=rec.name,rulesVersion=3}
            -- World Boss is the top rung of the promotion ladder. This roll is
            -- conditional on the actor first passing the promotion roll (or
            -- being force-promoted as a dungeon leader).
            local bossChance=math.max(0,math.min(100,tonumber(data.worldBossChance) or C.worldBossChance))
            local worldBoss=data.worldBoss or (data.allowWorldBoss and R.stream(key,'promotion-boss-v1')(100)<=bossChance)
            local uniqueChance,eliteChance=EncounterPolicy.rankChances(C.uniquePercent,C.eliteTierPercent,
                Progress.actorLevel(actor),delveInfo and delveInfo.depth,directorPressure)
            elite.rank = worldBoss and 3 or (data.rank or (R.stream(key,'promotion-unique-v1')(100)<=uniqueChance and 3
                or (R.stream(key,'promotion-elite-v1')(100)<=eliteChance and 2 or 1)))
            elite.tier = elite.rank >= 2 and 2 or 1
            local species=types.NPC.objectIsInstance(actor) and 'npc' or family(rec)
            elite.modifiers=EnemyAffixes.roll(key,species,worldBoss and 6 or elite.rank)
            if worldBoss then
                elite.worldBoss=true
                elite.family=family(rec)
                elite.name=bossName(actor,rec)
                elite.nameVersion=types.NPC.objectIsInstance(actor) and 3 or 2
                elite.healthScale=4.5
            end
            if not elite.worldBoss then
                elite.name=rec.name .. ' ' .. R.elites[elite.modifiers[1]].epithet
                elite.healthScale=({1.2,1.5,1.9})[elite.rank]
            end
            applyCombatDurability(elite,actor,data.combatDps,data.combatBand)
            if elite.worldBoss or elite.rank==3 then
                elite.family=elite.family or family(rec)
                elite.biography=biography(actor,elite,rec)
            end
            elite.itemLevel=Progress.actorLevel(actor)
            elite.effectScale=math.min(elite.worldBoss and 2.5 or 2,1+math.floor(elite.itemLevel/10)*0.15)
            state.elites[key] = elite
            Delve.promoted(actor)
            if directorActor and Progress.debugAction then
                local tierName=elite.worldBoss and 'World Boss'
                    or ({'Champion','Elite','Unique'})[elite.rank] or 'Champion'
                Progress.debugAction(elite.worldBoss and 'World Boss promoted' or 'Promotion',
                    elite.name..' ('..tierName..').')
            end
            local princeActor=state.director and state.director.specialActors
                and state.director.specialActors[key]
            local delveGuardian=Delve.context(actor) and Delve.context(actor).boss
            if elite.worldBoss and not princeActor and not delveGuardian then
                Narration.emitChance(state,C,world.players[1],core.getSimulationTime(),'boss',
                    {enemy=elite.name,kind=rec.name,sourceCell=actor.cell.id},100)
            elseif not princeActor and not delveGuardian then
                local tierNames={'Champion','Elite','Unique'}
                local tierChance=({25,40,60})[elite.rank] or 25
                Narration.emitChance(state,C,world.players[1],core.getSimulationTime(),'promotion',
                    {enemy=elite.name,tier=tierNames[elite.rank] or 'Champion',kind=rec.name,sourceCell=actor.cell.id},tierChance)
            end
        else state.elites[key] = false end
    end
    if state.elites[key] then prepareAbility(state.elites[key], actor) end
    actor:sendEvent('AshenLoot_EncounterResult', {elite = state.elites[key]})
end
local function giveSpellTome(actor,dropIndex)
    local player=world.players[1]
    if not player then return end
    local rng=R.stream(actor.id,'spell-tome-v1')
    ensureSpellTomes()
    local level=Progress.actorLevel(actor)
    local cap=math.max(1,math.min(4,1+math.floor((level-1)/12)))
    if cap<4 and rng(100)<=10 then cap=cap+1 end
    local carried={}
    for _,book in ipairs(types.Actor.inventory(player):getAll(types.Book)) do
        local saved=state.spellTomesByRecord[book.recordId]
        if saved then carried[saved.spell]=true end
    end
    local spells=types.Actor.spells(player);local candidates={}
    for _,saved in pairs(state.spellTomes) do
        if saved.tier<=cap and not spells[saved.spell] and not carried[saved.spell] then candidates[#candidates+1]=saved end
    end
    table.sort(candidates,function(a,b) return a.book<b.book end)
    if #candidates==0 then return end
    local selected=candidates[rng(#candidates)]
    local book=world.createObject(selected.book,1)
    if not Progress.ground(book,actor,dropIndex) then book:moveInto(types.Actor.inventory(actor)) end
    return true
end
local function learnSpellTome(book,actor)
    if not book or not actor or not types.Player.objectIsInstance(actor) then return end
    local saved=state.spellTomesByRecord and state.spellTomesByRecord[book.recordId]
    if not saved then return end
    local spells=types.Actor.spells(actor)
    if spells[saved.spell] then return false end
    spells:add(saved.spell);book:remove(1)
    actor:sendEvent('AshenLoot_ForgeResult',{message='Learned Dreamforged spell: '..saved.name..'.'})
    return false
end
local function spellTomeUse(book,actor) return learnSpellTome(book,actor) end
local function spellTomeActivate(book,actor) return learnSpellTome(book,actor) end
local tomePickupElapsed=0
local function updateSpellTomePickup(dt)
    tomePickupElapsed=tomePickupElapsed+dt
    -- Inventory pickup is not combat-critical.  Polling five times per second
    -- made every active save pay for a full book scan even when standing still.
    if tomePickupElapsed<1 then return end
    tomePickupElapsed=0
    if not state.spellTomesByRecord or not next(state.spellTomesByRecord) then return end
    local player=world.players[1]
    if not player then return end
    for _,book in ipairs(types.Actor.inventory(player):getAll(types.Book)) do
        local tome=state.spellTomesByRecord[book.recordId]
        if tome and not types.Actor.spells(player)[tome.spell] then
            learnSpellTome(book,player)
            return
        end
    end
end
local function enemyLootBudget(actor,rank)
    -- Actor level already includes the level/gear baseline. Count that once.
    -- Depth and difficulty now add bounded quality headroom instead of
    -- multiplying accumulated credit into piles of top-tier gear.
    local level=math.min(70,math.max(0,Progress.actorLevel(actor)-1)*0.75)
    local delve=Delve.context(actor)
    local depth=delve and math.min(18,math.max(0,delve.depth-1)*0.6) or 0
    local difficulty=2*(math.max(0,C.enemyHealth-1)+math.max(0,C.enemyDamage-1))
    return level+depth+difficulty
end
local function rewardDirectorBudget(actor,rank,rng)
    state.rewardDirector=state.rewardDirector or {bank=0,hunger=0,kills=0,sprees=0}
    local director=state.rewardDirector
    director.kills=(director.kills or 0)+1
    if not C.adaptiveLootDirector then return 0,director end
    local strength=C.lootDirectorStrength
    local levelFactor=1+math.min(200,Progress.actorLevel(actor))*0.0025
    local earned=({[0]=0.35,[1]=3,[2]=7,[3]=14,[4]=25})[rank]*levelFactor*strength
    director.bank=math.min(C.lootDirectorReserve,math.max(0,(director.bank or 0)+earned))
    if rank<=0 then return 0,director end
    local spend,mood=R.lootDirectorSpend(rng,director.bank,director.hunger or 0,rank,strength,C.lootDirectorSpreeChance)
    director.bank=math.max(0,director.bank-spend);director.lastMood=mood
    if mood=='spree' then director.sprees=(director.sprees or 0)+1 end
    return math.min(15,spend*0.30),director
end
local function settleRewardHunger(director,rank,tiers)
    if not director or rank<=0 then return end
    local highest=0
    for _,tier in ipairs(tiers) do highest=math.max(highest,tier) end
    local target=({1,2,3,3})[rank]
    if highest==7 then director.hunger=math.max(0,(director.hunger or 0)-45)
    elseif highest>target then director.hunger=math.max(0,(director.hunger or 0)-12*(highest-target))
    else director.hunger=math.min(100,(director.hunger or 0)+({4,7,10,14})[rank]) end
    director.lastTier=highest
end
local function death(actor)
    if not actor or not actor:isValid() or not eligible(actor) or not types.Actor.isDead(actor) then return end
    if state.rewards[actor.id] then return end
    state.rewards[actor.id] = true
    local elite = state.elites[actor.id]
    Progress.recordKillTime(actor,elite)
    Progress.victoryRespite(actor,elite)
    if not Delve.rewardEligible(actor) then return end
    local supplySlots=Progress.supplies(actor) or 0
    local worldBoss=elite and elite.worldBoss
    local rank=elite and (worldBoss and 4 or (elite.rank or 1)) or 0
    local rng=R.stream(actor.id,'loot-budget-v1')
    local directorSpend,rewardDirector=rewardDirectorBudget(actor,rank,rng)
    -- Basis points preserve fractional settings. Zero stays disabled at every level.
    local ordinaryChance=C.normalDropChance*(3000+math.min(1000,math.max(0,Progress.actorLevel(actor)-1)*10))
    local player=world.players[1]
    local enemyName=elite and elite.name or actor.type.record(actor).name
    local enemyKind=actor.type.record(actor).name
    local now=core.getSimulationTime()
    if rank==0 and R.stream(actor.id,'equipment-gate-v1')(10000)>ordinaryChance then return end
    local tiers=R.lootBudgetPlan(rng,rank,enemyLootBudget(actor,rank)+directorSpend,mythicChance())
    settleRewardHunger(rewardDirector,rank,tiers)
    local profile=lootProfile();local magicProfile=profile and
        (profile.key=='magic' or profile.key=='warmage' or profile.key=='conjurer')
    local bestTier,bestName=0,nil
    for attempt,tier in ipairs(tiers) do
        local dropIndex=attempt+supplySlots
        local familyRoll=rng(100)
        local family=familyRoll<=50 and 'weapon' or (familyRoll<=90 and 'armor'
            or (familyRoll<=95 and 'clothing' or 'accessory'))
        local tomeChance=math.min(90,C.spellTomePercent*(magicProfile and 3 or 0.5)*0.2)
        local madeTome=attempt==1 and tier<=3 and not worldBoss and family=='weapon'
            and rng(100)<=tomeChance and giveSpellTome(actor,dropIndex)
        if not madeTome then
            local seed=actor.id..':budget-loot:'..attempt..':'..tier
            local id
            if tier==7 then id=giveMythic(actor,seed,dropIndex)
            else id=giveLoot(actor,seed,1,nil,tier,nil,nil,family,0,dropIndex) end
            if id and tier>bestTier then
                bestTier=tier
                bestName=state.records[id] and state.records[id].name
            end
        end
    end
    local values={enemy=enemyName,kind=enemyKind,item=bestName,sourceCell=actor.cell.id}
    local scheduledGuardian=Delve.context(actor) and Delve.context(actor).boss
    if worldBoss and bestTier==7 and bestName then
        Narration.emitChance(state,C,player,now,scheduledGuardian and 'mythicPrize' or 'bossMythic',values,100)
    elseif worldBoss and not scheduledGuardian then
        Narration.emitChance(state,C,player,now,'bossVictory',values,100)
    elseif bestTier==7 and bestName then
        Narration.emitChance(state,C,player,now,'mythicPrize',values,100)
    elseif bestTier==6 and bestName then
        Narration.emitChance(state,C,player,now,'relicPrize',values,50)
    elseif rank>0 and not scheduledGuardian then
        local tierNames={'Champion','Elite','Unique'}
        local tierChance=({25,40,60})[math.min(3,rank)] or 25
        Narration.emitChance(state,C,player,now,'promotedKill',
            {enemy=enemyName,kind=enemyKind,tier=tierNames[math.min(3,rank)] or 'Champion',sourceCell=actor.cell.id},tierChance)
    end
end
Progress.bind(state,giveLoot,encounter,eligible)
local function snapshot(player)
    player = player or world.players[1]
    if not player then return end
    local forge=state.forgePoints and state.forgePoints[player.id] or {0,0,0,0,0,0}
    player:sendEvent('AshenLoot_Snapshot', {records = state.records, elites = state.elites, forgePoints=forge})
    -- Fresh Loot owns its state. Read only the current inventory's tracked items.
    if I.FreshLoot and I.FreshLoot.getState then
        local fresh = I.FreshLoot.getState()
        local items = {}
        for _, item in ipairs(types.Actor.inventory(player):getAll()) do
            local old = fresh.items and fresh.items[item.id]
            if old then items[#items + 1] = {recordId = item.recordId, lvlModIds = old.lvlModIds} end
        end
        player:sendEvent('FreshLoot_save_modded_records', items)
    end
end
local autoSalvageCounts,autoSalvageElapsed=nil,0
local autoSalvageSettings={'autoSalvageCommon','autoSalvageUncommon','autoSalvageRare','autoSalvageEpic','autoSalvageLegendary','autoSalvageRelic'}
local function generatedInventoryCounts(player)
    local counts={}
    for _,item in ipairs(types.Actor.inventory(player):getAll()) do
        if state.records[item.recordId] then counts[item.recordId]=(counts[item.recordId] or 0)+item.count end
    end
    return counts
end
local function refreshAutoSalvageBaseline(player)
    if player and player:isValid() then autoSalvageCounts=generatedInventoryCounts(player) end
end
local function updateAutoSalvage(dt)
    autoSalvageElapsed=autoSalvageElapsed+dt
    -- A one-second poll keeps newly acquired loot responsive while avoiding a
    -- repeated full-inventory scan on every quarter-second frame.
    if autoSalvageElapsed<1 then return end
    autoSalvageElapsed=0
    local player=world.players[1]
    if not player then return end
    local enabled=false
    if C.enabled then
        for _,key in ipairs(autoSalvageSettings) do if C[key] then enabled=true;break end end
    end
    -- Dormant filters require no inventory polls. Enabling them establishes
    -- a fresh baseline so already-owned items can never be consumed retroactively.
    if not enabled then autoSalvageCounts=nil;return end
    local current=generatedInventoryCounts(player)
    if not autoSalvageCounts then autoSalvageCounts=current;return end
    local equipped={}
    for _,item in pairs(types.Actor.getEquipment(player)) do equipped[item.recordId]=true end
    local points=state.forgePoints and state.forgePoints[player.id] or {0,0,0,0,0,0}
    local salvaged={0,0,0,0,0,0};local total=0
    local inventory=types.Actor.inventory(player)
    for recordId,count in pairs(current) do
        local meta=state.records[recordId]
        local tier=meta and math.max(1,math.min(6,math.floor(meta.tier or 1))) or 1
        local added=count-(autoSalvageCounts[recordId] or 0)
        if added>0 and not meta.mythic and not meta.signature and C[autoSalvageSettings[tier]] and not equipped[recordId] then
            local remaining=added
            for _,stack in ipairs(inventory:findAll(recordId)) do
                if not types.Actor.hasEquipped(player,stack) then
                    local take=math.min(remaining,stack.count)
                    stack:remove(take);remaining=remaining-take
                    if remaining<=0 then break end
                end
            end
            local removed=added-remaining
            if removed>0 then
                current[recordId]=count-removed
                points[tier]=(points[tier] or 0)+removed;salvaged[tier]=salvaged[tier]+removed;total=total+removed
            end
        end
    end
    state.forgePoints=state.forgePoints or {};state.forgePoints[player.id]=points
    autoSalvageCounts=current
    if total>0 then
        local parts={}
        for tier=1,6 do if salvaged[tier]>0 then parts[#parts+1]=salvaged[tier]..' '..R.rarities[tier].name end end
        snapshot(player);player:sendEvent('AshenLoot_ForgeResult',{message='Auto-salvaged '..table.concat(parts,', ')..' item(s) into forging coins.'})
    end
end
local function forgeResult(player,message)
    snapshot(player);player:sendEvent('AshenLoot_ForgeResult',{message=message})
end
local function salvage(data)
    local player,item=data and data.player,data and data.item
    if not player or not player:isValid() or not item or not item:isValid()
        or item.parentContainer~=player then return end
    if types.Actor.hasEquipped(player,item) then forgeResult(player,'Equipped items are protected.');return end
    local meta=state.records[item.recordId]
    if not meta or not meta.tier then forgeResult(player,'Only Dreamforged generated items can be salvaged.');return end
    if meta.mythic then forgeResult(player,'Mythic artifacts cannot be reduced to ordinary forging coins.');return end
    local tier=math.max(1,math.min(6,math.floor(meta.tier)))
    state.forgePoints=state.forgePoints or {}
    local points=state.forgePoints[player.id] or {0,0,0,0,0,0}
    points[tier]=(points[tier] or 0)+1;state.forgePoints[player.id]=points
    item:remove(1)
    forgeResult(player,'Salvaged '..meta.name..' for 1 forging coin.')
end
local function reforge(data)
    local player=data and data.player
    local tier=math.max(1,math.min(6,math.floor(tonumber(data and data.tier) or 1)))
    if not player or not player:isValid() then return end
    state.forgePoints=state.forgePoints or {}
    local points=state.forgePoints[player.id] or {0,0,0,0,0,0}
    if (points[tier] or 0)<5 then forgeResult(player,'You need 5 '..R.rarities[tier].name..' forging coins.');return end
    local inventory=types.Actor.inventory(player)
    points[tier]=points[tier]-5;state.forgePoints[player.id]=points
    state.forgeSerial=(state.forgeSerial or 0)+1
    local made=giveLoot(player,player.id..':reforge:'..state.forgeSerial,tier,nil,tier,nil,inventory)
    if not made then
        points[tier]=points[tier]+5
        forgeResult(player,'The reforge failed; your coins were returned.');return
    end
    -- moveInto commits later. Reserve exactly the purchased copy now.
    if autoSalvageCounts then autoSalvageCounts[made]=(autoSalvageCounts[made] or 0)+1 end
    forgeResult(player,'Reforged a random '..R.rarities[tier].name..' item for 5 coins.')
end
local function combineForgeCoins(data)
    local player=data and data.player
    local tier=math.max(1,math.min(5,math.floor(tonumber(data and data.tier) or 1)))
    if not player or not player:isValid() then return end
    state.forgePoints=state.forgePoints or {}
    local points=state.forgePoints[player.id] or {0,0,0,0,0,0}
    if (points[tier] or 0)<3 then
        forgeResult(player,'You need 3 '..R.rarities[tier].name..' forging coins to combine them.');return
    end
    points[tier]=points[tier]-3
    points[tier+1]=(points[tier+1] or 0)+1
    state.forgePoints[player.id]=points
    forgeResult(player,'Combined 3 '..R.rarities[tier].name..' coins into 1 '..R.rarities[tier+1].name..' forging coin.')
end
local function guard(fn)
    return function(data)
        local ok, err = pcall(fn, data)
        if not ok then print('[AshenLoot] ERROR: ' .. tostring(err)) end
    end
end
local function startingKit(data)
    if not data or not data.player or not data.player:isValid() then return end
    local kit = startingKits[data.class]
    if not kit then return end
    local inventory = types.Actor.inventory(data.player)
    for _, entry in ipairs(kit) do
        world.createObject(entry[1], entry[2]):moveInto(inventory)
    end
    local spells = types.Actor.spells(data.player)
    for _, id in ipairs(startingSpells[data.class] or {}) do
        if not spells[id] then spells:add(id) end
    end
end
local function bindDelve()
    Delve.bind(state,{giveLoot=giveLoot,progress=Progress,snapshot=snapshot,refreshBaseline=refreshAutoSalvageBaseline})
    Progress.setDungeonDebugProvider(Delve.debugState)
end
bindDelve()
return {
    interfaceName = 'AshenLoot',
    interface = {version = 4, eligible = eligible, getState = function() return state end, progression=Progress,delve=Delve,
        test = {giveLoot = giveLoot, encounter = encounter, death = death, snapshot = snapshot, physicalHit=physicalHit,
            startingKit = startingKit,reconcileAdvancement=reconcileAdvancement,useAdvancement=useAdvancement,
            mythicImpact=mythicImpact,mythicDefinitions=mythicDefinitions,getPool=getPool,mythicChance=mythicChance,
            worldBossRewardBonus=worldBossRewardBonus,
            ensureSpellTomes=ensureSpellTomes,tomeDefinitions=tomeDefinitions,learnSpellTome=learnSpellTome,
            refreshContentPools=function() pool=nil;Progress.refreshPools() end}},
    engineHandlers = {
        onInit = function()
            assert(supported(), 'Ashen Loot requires OpenMW 0.51 or newer')
            if I.ItemUsage and not tomeHandlerRegistered then
                I.ItemUsage.addHandlerForType(types.Book,spellTomeUse);tomeHandlerRegistered=true
            end
            if I.Activation then I.Activation.addHandlerForType(types.Book,spellTomeActivate) end
            if I.protectedbeasts and not beastHandlerRegistered then
                I.ItemUsage.addHandlerForType(types.Armor, beastArmorEquip)
                beastHandlerRegistered = true
            end
            if I.Projectiles and not projectileHandlerRegistered then
                I.Projectiles.addOnProjectileHitHandler(I.Projectiles.TYPES.Magic,function(projectile,hit)
                    local data=projectile.userData or {}
                    local target=hit and hit.hitObject
                    local item=data.item or data.sourceItem
                    local caster=data.caster or data.actor
                    local ok,err=pcall(mythicImpact,item,caster,target)
                    if not ok then print('[AshenLoot] ERROR mythic projectile: '..tostring(err)) end
                end)
                projectileHandlerRegistered=true
            end
        end,
        onActorActive = guard(attach), onPlayerAdded = guard(function(player) snapshot(player);refreshAutoSalvageBaseline(player) end),
        onUpdate = function(dt)
            local delveOk,delveErr=pcall(Delve.update,dt)
            if not delveOk then print('[Dreamforged Delve] ERROR: '..tostring(delveErr)) end
            if settingsResetPending then
                settingsResetPending = false
                local okReset, errReset = pcall(function()
                    -- Reset only Dreamforged settings that are actually
                    -- registered with OpenMW's native menu. C.defaults also
                    -- contains internal compatibility values (and legacy
                    -- keys) that are not visible settings; writing those
                    -- emits unknown-key callbacks and can make the menu lose
                    -- its controls. Other mods' groups are left untouched.
                    local groups = storage.globalSection('OmwSettingGroups'):asTable()
                    for _, group in pairs(groups) do
                        local isDreamforged = group and group.key
                            and (group.key == 'SettingsAshenLoot'
                                or group.key:sub(1, #'SettingsDreamforged') == 'SettingsDreamforged')
                        if isDreamforged and group.settings then
                            local section = storage.globalSection(group.key)
                            for key, setting in pairs(group.settings) do
                                section:set(key, setting.default)
                            end
                        end
                    end
                    local player = world.players[1]
                    if player and player:isValid() then
                        player:sendEvent('AshenLoot_ForgeResult',
                            {message='Dreamforged settings restored to defaults.'})
                    end
                end)
                if not okReset then print('[AshenLoot] ERROR resetting settings: '..tostring(errReset)) end
            end
            local ok,err=pcall(Progress.update,dt)
            if not ok then print('[AshenLoot] ERROR director: '..tostring(err)) end
            voiceElapsed=voiceElapsed+dt
            if voiceElapsed>=5 then
                voiceElapsed=0
                local player=world.players[1]
                if player and player:isValid() and not types.Actor.isDead(player) and Context.kind(player.cell)=='wilderness' then
                    local outdoor=state.director and state.director.outdoor
                    if outdoor then
                        local pressure=tonumber(outdoor.pressure) or 0
                        local targetStage=Narration.pressureStage(pressure)
                        local shown=tonumber(outdoor.pressureVoiceStage) or 0
                        if targetStage<shown then
                            outdoor.pressureVoiceStage=targetStage
                        elseif targetStage>shown then
                            -- Preserve each crossed status tier if pressure
                            -- jumps over more than one threshold in a single
                            -- encounter. The shared voice cooldown will pace
                            -- the backlog across later director ticks.
                            local stage=shown+1
                            local voiceOk,voiceErr=pcall(Narration.emitPressure,state,C,player,
                                core.getSimulationTime(),pressure,stage)
                            if voiceOk and voiceErr then outdoor.pressureVoiceStage=stage end
                            if not voiceOk then print('[AshenLoot] ERROR pressure voice: '..tostring(voiceErr)) end
                        end
                    end
                end
            end
            local salvageOk,salvageErr=pcall(updateAutoSalvage,dt)
            if not salvageOk then print('[AshenLoot] ERROR auto-salvage: '..tostring(salvageErr)) end
            local tomeOk,tomeErr=pcall(updateSpellTomePickup,dt)
            if not tomeOk then print('[AshenLoot] ERROR spell tome pickup: '..tostring(tomeErr)) end
            cleanupElapsed=cleanupElapsed+dt
            if cleanupElapsed>=60 then
                cleanupElapsed=0
                local now=core.getSimulationTime()
                for key,expiry in pairs(state.itemCooldowns) do
                    if now>=expiry then state.itemCooldowns[key]=nil end
                end
                for id,timers in pairs(state.cooldowns) do
                    for key,expiry in pairs(timers) do if now>=expiry then timers[key]=nil end end
                    if not next(timers) then state.cooldowns[id]=nil end
                end
            end
            summonCheckElapsed=summonCheckElapsed+dt
            if summonCheckElapsed>=1 then
                summonCheckElapsed=0
                if state.mythicSummons then
                    local now=core.getSimulationTime()
                    local expired={}
                    for id,expires in pairs(state.mythicSummons) do
                        if now>=expires then expired[id]=true;state.mythicSummons[id]=nil end
                    end
                    -- Searching the active actor list is only needed when a
                    -- summon expires, not on every frame of its lifetime.
                    if next(expired) then
                        for _,actor in ipairs(world.activeActors) do
                            if expired[actor.id] then
                                if actor:isValid() then actor:remove() end
                                expired[actor.id]=nil
                            end
                        end
                    end
                end
            end
            enrollmentTimer = enrollmentTimer + dt
            if enrollmentTimer < 1 then return end
            enrollmentTimer = 0
            local coverage = tostring(C.enabled) .. tostring(C.protectQuestActors) .. tostring(C.allowRespawningNPCs)
                .. tostring(C.unsafeContent)
            if coverage == lastCoverage then return end
            lastCoverage = coverage
            pool=nil;Progress.refreshPools()
            for _, actor in ipairs(world.activeActors) do attach(actor) end
        end,
        onSave = function() return state end,
        onLoad = function(data)
            state = data or state; pool = nil; lastCoverage = '';autoSalvageCounts=nil;autoSalvageElapsed=0;voiceElapsed=0;summonCheckElapsed=0;cleanupElapsed=0
            local oldVersion=state.version or 1
            state.procs, state.cooldowns = state.procs or {}, state.cooldowns or {}
            state.itemSpells,state.itemCooldowns,state.itemProcRoll=state.itemSpells or {},state.itemCooldowns or {},state.itemProcRoll or 0
            state.advancementRecords,state.advancementEarned,state.advancementUses=
                state.advancementRecords or {},state.advancementEarned or {},state.advancementUses or {}
            state.mythicSummons=state.mythicSummons or {}
            state.forgePoints,state.forgeSerial=state.forgePoints or {},state.forgeSerial or 0
            state.spellTomes,state.spellTomesByRecord=state.spellTomes or {},state.spellTomesByRecord or {}
            if state.version == 1 then
                for _, elite in pairs(state.elites) do if elite then elite.healthModel = 1 end end
                state.version = 2
            end
            if oldVersion<6 then
                local settings=storage.globalSection(C.groupKey('exteriorSpread'))
                if settings:get('exteriorSpread')==3000 then settings:set('exteriorSpread',1000) end
            end
            if oldVersion<8 and state.director and state.director.loose then
                for _,loose in pairs(state.director.loose) do
                    if type(loose)=='table' and loose.light and loose.light:isValid() then loose.light:remove();loose.light=nil end
                end
            end
            if oldVersion<14 and state.director then
                -- Reconsider native anchors as their cells reactivate. Existing
                -- generated counts persist, so only unfilled budget is added.
                state.director.actors={}
            end
            if oldVersion<15 then
                -- Preserve the user's existing values while splitting the old
                -- monolithic settings list into player-facing category groups.
                local legacy=storage.globalSection('SettingsAshenLoot')
                for key in pairs(C.defaults) do
                    local destination=C.groupKey(key)
                    if destination~='SettingsAshenLoot' then
                        local value=legacy:get(key)
                        if value~=nil then storage.globalSection(destination):set(key,value) end
                    end
                end
            end
            if oldVersion<16 and state.director then
                -- Reconsider native exterior anchors under the adjacent-cell
                -- activation band while preserving already-generated counts.
                state.director.actors={}
            end
            if oldVersion<20 then
                -- Insert Common below the legacy five-tier ladder without
                -- downgrading saved equipment or coin balances.
                for _,meta in pairs(state.records or {}) do
                    if meta and meta.tier then
                        meta.tier=math.min(6,meta.tier+1)
                        meta.rarity=meta.mythic and 'Mythic' or R.rarities[meta.tier].name
                    end
                end
                for playerId,old in pairs(state.forgePoints or {}) do
                    state.forgePoints[playerId]={0,old[1] or 0,old[2] or 0,old[3] or 0,old[4] or 0,old[5] or 0}
                end
                local lootSettings=storage.globalSection(C.groups.loot)
                if lootSettings:get('autoSalvageMagic') then lootSettings:set('autoSalvageUncommon',true) end
            end
            if oldVersion<21 then
                local interfaceSettings=storage.globalSection(C.groups.interface)
                if interfaceSettings:get('forgeKey')=='F9' then interfaceSettings:set('forgeKey','F10') end
            end
            if oldVersion<22 then
                local interfaceSettings=storage.globalSection(C.groups.interface)
                local forgeKey=interfaceSettings:get('forgeKey')
                if forgeKey=='F9' or forgeKey=='F10' then interfaceSettings:set('forgeKey','F2') end
            end
            if oldVersion<23 then
                local interfaceSettings=storage.globalSection(C.groups.interface)
                if interfaceSettings:get('forgeKey')=='F2' then interfaceSettings:set('forgeKey','F7') end
            end
            if oldVersion<24 and state.director and state.director.cells then
                -- Make the population budget's meaning explicit for old saves:
                -- it tracks Dreamforged additions only, never native actors.
                for _,cellState in pairs(state.director.cells) do
                    cellState.additionalCount=math.max(0,tonumber(cellState.additionalCount)
                        or tonumber(cellState.count) or 0)
                    cellState.count=nil
                end
            end
            if oldVersion<25 then
                local encounterSettings=storage.globalSection(C.groups.encounters)
                if encounterSettings:get('exteriorSpawnMin')==450 then encounterSettings:set('exteriorSpawnMin',1200) end
                if encounterSettings:get('exteriorSpread')==1000 then encounterSettings:set('exteriorSpread',2200) end
            end
            state.version = 35
            Progress.bind(state,giveLoot,encounter,eligible)
            bindDelve()
        end,
    },
    eventHandlers = {
        Dreamforged_DelveAction = guard(Delve.action),
        Dreamforged_DelveAnchor = guard(Delve.anchor),
        Dreamforged_DelvePopulation = guard(Delve.population),
        Dreamforged_DelveCombat = guard(Delve.combat),
        Dreamforged_DelveEntrance = guard(Delve.groundEntrance),
        AshenLoot_Prepare = guard(Progress.prepare),
        AshenLoot_Salvage = guard(salvage),
        AshenLoot_Reforge = guard(reforge),
        AshenLoot_CombineForgeCoins = guard(combineForgeCoins),
        AshenLoot_PrepareFighting = guard(function(actor) Progress.prepare(actor,true) end),
        AshenLoot_SpawnResult = guard(function(event)
            local made,director,den,special=Progress.spawnResult(event)
            if director and made and made>0 and not special then
                local now=core.getSimulationTime()
                if den then
                    Narration.emit(state,C,world.players[1],now,'den',{count=made})
                else
                    Narration.emitChance(state,C,world.players[1],now,'group',
                        {count=made},25)
                end
            end
        end),
        AshenLoot_BossWave = guard(Progress.bossWave),
        AshenLoot_ReplacementResult = guard(Progress.replaceResult),
        AshenLoot_Scavenge = guard(Progress.scavenge),
        AshenLoot_SafeSleep = guard(function(event)
            if event and event.town then
                Progress.safeSleep(event.player or world.players[1],event.duration)
                Narration.emit(state,C,world.players[1],core.getSimulationTime(),'sleep',nil,true)
            end
        end),
        AshenLoot_AlignGroundDropResult = guard(function(event)
            local loose=event and state.director and state.director.loose and state.director.loose[event.id]
            local item=loose and loose.item
            if not item or not item:isValid() or item.count<=0 then return end
            if event.position and not item.parentContainer and item.cell then
                item:teleport(item.cell,event.position,item.rotation)
                local light=loose.light
                if light and light:isValid() and light.cell==item.cell then
                    light:teleport(item.cell,event.position+util.vector3(0,0,6),light.rotation)
                end
            end
            if item:hasScript('scripts/ashenloot/drop.lua') then
                item:removeScript('scripts/ashenloot/drop.lua')
            end
        end),
        AshenLoot_PhysicalHit = guard(physicalHit),
        AshenLoot_Encounter = guard(encounter), AshenLoot_Death = guard(death),
        AshenLoot_Promoted = guard(function(actor)
            if not actor or not actor:isValid() or not eligible(actor) then return end
            local elite, player = state.elites[actor.id], world.players[1]
            if player then player:sendEvent('AshenLoot_Elite', {id = actor.id, metadata = elite,actor=actor}) end
        end),
        AshenLoot_Request = guard(function() snapshot() end),
        AshenLoot_StartingKit = guard(startingKit),
        AshenLoot_AdvancementReconcile = guard(reconcileAdvancement),
        AshenLoot_UseAdvancement = guard(useAdvancement),
        AshenLoot_ApplyTargetedAdvancement = guard(applyTargetedAdvancement),
        Dreamforged_ResetSettings = guard(function() settingsResetPending = true end),
        AshenLoot_Demo = guard(function()
            for tier = 1, 4 do giveLoot(world.players[1], 'demo:' .. tier, tier, 'iron longsword', tier) end
            snapshot()
        end),
    },
}
