local sHunterMissile = rapi_sprite_brief("sHunterMissile", 3, 22)
local sEfMissileExplosion = gm.constants.sEfMissileExplosion
local sMTank = rapi_sprite_brief("sMTank", 1, 14, 16)
missileTank = Item.new("missileTank")
missileTank:set_sprite(sMTank)
missileTank:set_tier(ItemTier.NOTIER)
missileTank:toggle_loot(false)
oHunterMissile = Object.new("HunterMissile")
oHunterMissile:set_sprite(sHunterMissile)
oHunterMissile:set_depth(1)

function fireMissile(actor, spawn_offset, direction, damage, doproc, i)
    local missile = oHunterMissile:create(actor.x + spawn_offset, actor.y - 10)
    missile.image_speed = 0.25
    missile.image_xscale = direction
    missile.lifetime = 0
    local missile_data = Instance.get_data(missile)
    missile_data.shadowclimb = i
    missile_data.parent = actor
    missile_data.horizontal_velocity = 0
    missile_data.damage_coefficient = damage
    missile_data.doproc = doproc
end

Callback.add(Callback.ON_HIT_PROC, function(actor, target, hit_info)
    if actor.class == Survivor.find("hunter", "hunter").value then return end
    local stack = actor:item_count(missileTank)
    if stack <= 0 then return end

    if Util.chance(stack / 20) or hit_info.attack_info:get_flag(AttackFlag.FORCE_PROC) then
        local dir = Math.dcos(actor:skill_util_facing_direction())
        fireMissile(actor, 16 * dir, dir, 3 + math.max(0, (stack - 20) / 10), false, 0)
        actor:sound_play(gm.constants.wMissileLaunch, 1, 0.8 + math.random() * 0.2)
    end
end)
    
Callback.add(oHunterMissile.on_step, function(instance)
    local data = Instance.get_data(instance)
    instance.x = instance.x + data.horizontal_velocity + data.parent.pHspeed
    if data.horizontal_velocity < 16
        and data.horizontal_velocity > - 16
    then
        data.horizontal_velocity = Math.sign(instance.image_xscale) * 16 * ((1.15^instance.lifetime - 1) / (1.125^32 - 1))
    end
    -- Hit the first enemy actor that's been collided with
    local actor_collisions, _ = instance:get_collisions(gm.constants.pActorCollisionBase)
    for _, other_actor in ipairs(actor_collisions) do
        if data.parent:attack_collision_canhit(other_actor) then
            -- Deal damage
            if data.parent:is_authority() then
                local attack = data.parent:fire_explosion(instance.x, instance.y, 64, 64, data.damage_coefficient, sEfMissileExplosion, spr_none, data.doproc)
                attack.attack_info.climb = data.shadowclimb * 8
            end
            if data.parent:item_count(Item.find("brilliantBehemoth", "ror")) == 0 then
                instance:sound_play(gm.constants.wExplosiveShot, 0.8, 1)
            end
            -- Destroy the missile
            instance:destroy()
            return
        end
    end

    -- Hitting terrain destroys the missile
    if instance:is_colliding(gm.constants.pSolidBulletCollision) then
        if data.parent:is_authority() then
            local attack = data.parent:fire_explosion(instance.x, instance.y, 64, 64, data.damage_coefficient, sEfMissileExplosion, spr_none, data.doproc)
            attack.attack_info.climb = data.shadowclimb * 8
        end
        if data.parent:item_count(Item.find("brilliantBehemoth", "ror")) == 0 then
            instance:sound_play(gm.constants.wExplosiveShot, 0.8, 1)
        end
        instance:destroy()
        return
    end

    -- Check we're within stage bounds
    local stage_width = gm._mod_room_get_current_width()
    local stage_height = gm._mod_room_get_current_height()
    if instance.x < -16 or instance.x > stage_width + 16 
       or instance.y < -16 or instance.y > stage_height + 16 
    then 
        instance:destroy()
        return
    end

    -- The missile cannot exist for too long
    if instance.lifetime >= 360 then
        instance:destroy()
        return
    end

    local trail = Instance.create(instance.x - 18 * instance.image_xscale, instance.y + 5, gm.constants.oEfTrail)
    trail.sprite_index = gm.constants.sEfMissileTrail
    trail.image_index = 0
    trail.image_speed = 8 / 9
    trail.image_xscale = instance.image_xscale * (data.horizontal_velocity / 16)
    trail.image_yscale = 0.8
    trail.depth = instance.depth + 1
    instance.lifetime = instance.lifetime + 1
end)

Callback.add(missileTank.on_acquired, function(actor, stack)
    if actor.class ~= Survivor.find("hunter", "hunter").value then return end
    --local skill2 = actor:get_active_skill(Skill.Slot.SECONDARY)
    --skill2.stock = skill2.stock + ((Options.experimental[3]) and 2 or 1)
    local missileSkill
    for i = 0, 2 do
        local skill = actor:get_default_skill(i)
        if skill.skill_id == Skill.find("hunterX", "hunter").value then
            missileSkill = skill
            break
        end
    end
    if missileSkill then
        missileSkill:add_stock((Options.experimental[3]) and 2 or 1, true)
    end
end)

RecalculateStats.add(function(actor, api)
    if actor.class ~= Survivor.find("hunter", "hunter").value then return end
    local stack = actor:item_count(missileTank)
    if stack <= 0 then return end
    if actor:get_active_skill(Skill.Slot.SECONDARY).skill_id ~= Skill.find("hunterX", "hunter").value then return end
    api.skill_secondary.max_stock_add(stack * (Options.experimental[3] and 2 or 1))
end)