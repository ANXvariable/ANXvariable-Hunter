local sHiJump = rapi_sprite_brief("sHiJump", 1, 12, 17)

hijump = Item.new("hiJumpBoots")
hijump:set_sprite(sHiJump)
hijump:set_tier(5)
hijump:toggle_loot(false)

RecalculateStats.add(function(actor, api)
    local stack = actor:item_count(hijump)
    if stack <= 0 then return end
    api.pVmax_add(2.4 * stack)
end)

spacejumpboots = Item.new("spaceJumpBoots")
spacejumpboots:set_sprite(gm.constants.sJetpack)
spacejumpboots:set_tier(5)
spacejumpboots:toggle_loot(false)
spacejumpboots.is_hidden = true

RecalculateStats.add(Callback.Priority.AFTER, function(actor, api)
    local stack = actor:item_count(spacejumpboots)
    if stack <= 0 then return end
    api.pGravity2_mult(0.9 ^ (stack ^ 0.2))
end)

varsuit = Item.new("variaSuit")
varsuit:set_sprite(gm.constants.sShellPiece)
varsuit:set_tier(5)
varsuit:toggle_loot(false)
varsuit.is_hidden = true

Callback.add(Callback.POST_STEP, function()
    local actors = varsuit:get_holding_actors()
    
    for _, actor in ipairs(actors) do
        actor.buff_immune:set(Buff.find("slow2", "ror"))
    end
end)

RecalculateStats.add(function(actor, api)
    local stack = actor:item_count(varsuit)
    if stack <= 0 then return end
    api.armor_add(50 * stack)
end)

gravsuit = Item.new("gravitySuit")
gravsuit:set_sprite(gm.constants.sPauldron)
gravsuit:set_tier(5)
--gravsuit:set_loot_tags(Item.LOOT_TAG.item_blacklist_engi_turrets)
gravsuit:toggle_loot(false)
gravsuit.is_hidden = true
gravsuit.effect_display = EffectDisplay.func(function(actorval)
    local actor = Instance.wrap(actorval)
    
    local fxalpha = 1
    local rx = (0.5 - math.random()) * 2
    local ry = (0.5 - math.random()) * 2
    gm.gpu_set_blendmode(bm_add)
    GM.gpu_set_fog(1, Color.PURPLE, 0, 0)
    gm.draw_set_alpha(0.5)
    GM.draw_sprite_ext(actor.sprite_index, actor.image_index, actor.x, actor.y, actor.image_xscale * 1.1 + rx/8, actor.image_yscale * 1.1 + ry/8, actor.image_angle, Color.PURPLE, fxalpha)
    GM.draw_sprite_ext(actor.sprite_index, actor.image_index, actor.x, actor.y, actor.image_xscale / 1.2 + rx/8, actor.image_yscale / 1.2 + ry/8, actor.image_angle, Color.PURPLE, fxalpha)
    if actor.actor_state_current_id ~= -1 and not actor:actor_state_is_climb_state(actor.actor_state_current_id) and actor.sprite_index2 then
        GM.draw_sprite_ext(actor.sprite_index2, actor.image_index, actor.x, actor.y, actor.image_xscale * 1.1 + rx/8, actor.image_yscale * 1.1 + ry/8, actor.image_angle, Color.PURPLE, fxalpha)
        GM.draw_sprite_ext(actor.sprite_index2, actor.image_index, actor.x, actor.y, actor.image_xscale / 1.2 + rx/8, actor.image_yscale / 1.2 + ry/8, actor.image_angle, Color.PURPLE, fxalpha)
    end
    gm.draw_set_alpha(1)
    GM.gpu_set_fog(0, Color.BLACK, 0, 0)
    gm.gpu_set_blendmode(0)
end, EffectDisplay.DrawPriority.POST)

local wetprev = -1--initialize a method to detect if the variable "wet" has changed
local shouldStatRecalc = false--my data.fired for calling a stats recalc
Callback.add(Callback.POST_STEP, function()
    local actors = gravsuit:get_holding_actors()
    
    for _, actor in ipairs(actors) do
        local stack = actor:item_count(gravsuit)
        if stack <= 0 then return end
        actor.buff_immune:set(Buff.find("slowGoop", "ror"), true)
        
        if wetprev ~= actor.wet then--now we make the gravity suit make you immune to the effects of water. if you choose.
            wetprev = actor.wet
            if (not Util.bool(actor.moveUpHold) and not Util.bool(actor.moveUp)) and actor.pVspeed > 0 then--you choose by not holding the jump button
                --log.info("notjump")
                actor.pGravity1 = actor.pGravity1_base * 2
                shouldStatRecalc = true
                --log.info(shouldStatRecalc)
            elseif shouldStatRecalc then--the reason i call stats recalc is because i think it works better if other mods are also modifying pGravity1?
                --log.info("jump")
                actor.pGravity1 = actor.pGravity1_base
                actor:recalculate_stats()
                --log.info(shouldStatRecalc)
                shouldStatRecalc = nil
            end
            --log.info("underwater")
            --log.info(shouldStatRecalc)
        elseif shouldStatRecalc then
            actor.pGravity1 = actor.pGravity1_base
            actor:recalculate_stats()
            shouldStatRecalc = nil
        end
        --log.info("also, gravity1 is")
        --log.info(actor.pGravity1)
        --log.info("vspeed = "..math.floor(actor.pVspeed*100)/100)
        --log.info("vmax = "..actor.pVmax)  
    end          
end)

RecalculateStats.add(function(actor, api)
    local stack = actor:item_count(gravsuit)
    if stack <= 0 then return end
    api.armor_add(50 * stack)
end)

Hook.add_pre("gml_Object_oLava_Collision_pActorCollisionBase", function(self, other)
    local actor = GM.attack_collision_resolve(other)
    if actor ~= -4 then
        if actor:item_count(gravsuit) > 0 then
            return false
        end
    end
end)

--Callback.add(gravsuit.on_removed, function(actor, stack)
--    actor.image_blend = Color.WHITE
--end)

spazerbeam = Item.new("spazerBeam")
spazerbeam:set_sprite(gm.constants.sJewel)
spazerbeam:set_tier(5)
spazerbeam.loot_tags = Item.LootTag.CATEGORY_DAMAGE
spazerbeam:toggle_loot(false)
spazerbeam.is_hidden = true

icebeam = Item.new("iceBeam")
icebeam:set_sprite(gm.constants.sIceRelic)
icebeam:set_tier(5)
icebeam.loot_tags = Item.LootTag.CATEGORY_DAMAGE
icebeam:toggle_loot(false)
icebeam.is_hidden = true

wavebeam = Item.new("waveBeam")
wavebeam:set_sprite(gm.constants.sTesla)
wavebeam:set_tier(5)
wavebeam.loot_tags = Item.LootTag.CATEGORY_DAMAGE
wavebeam:toggle_loot(false)
wavebeam.is_hidden = true

plasmabeam = Item.new("plasmaBeam")
plasmabeam:set_sprite(gm.constants.sOrbiter)
plasmabeam:set_tier(5)
plasmabeam.loot_tags = Item.LootTag.CATEGORY_DAMAGE
plasmabeam:toggle_loot(false)
plasmabeam.is_hidden = true