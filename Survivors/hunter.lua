local grappleables = {
    gm.constants.pEnemy, gm.constants.pActorHitbox, gm.constants.oConsRod, gm.constants.oConsRodB
}

local frozen_drawscript = Global.DrawScript_actor_frozen

local actor_script_names = {
    "boost_charge",
    "boost_boost"
}

local hunter_lblue = Color(0x73eeff)

local hunterVC_effect_display = EffectDisplay.func(function(actorval)
    local actor = Instance.wrap(actorval)
    local data = Instance.get_data(actor)
    
    local fxalpha = (data.boost_charge / 50) * 0.8
    gm.gpu_set_blendmode(bm_add)
    gm.gpu_set_fog(1, hunter_lblue, 0, 0)
    gm.draw_set_alpha(0.5)
    GM.draw_sprite_ext(actor.sprite_index, actor.image_index, actor.x, actor.y - 1, actor.image_xscale * 1.2, actor.image_yscale * 1.2, actor.image_angle, hunter_lblue, fxalpha)
    gm.draw_set_alpha(1)
    GM.gpu_set_fog(0, Color.BLACK, 0, 0)
    gm.gpu_set_blendmode(0)
end, EffectDisplay.DrawPriority.POST)
EffectDisplays.EffectDisplay_hunterVC = hunterVC_effect_display.value

local EffectDisplay_hunter_boost_charge = EffectDisplays.EffectDisplay_hunterVC

-- Load the common survivor sprites into a table
local sprites = {
    idle = rapi_sprite_brief("sHunterIdle", 1, 14, 15),
    walk = rapi_sprite_brief("sHunterRun", 4, 12, 24),
    jump = rapi_sprite_brief("sHunterSault", 4, 14, 14),
    jump_peak = rapi_sprite_brief("sHunterSault", 4, 14, 14),
    fall = rapi_sprite_brief("sHunterSault", 4, 14, 14),
    climb = rapi_sprite_brief("sHunterElevator", 1, 14, 15),
    climb_hurt = rapi_sprite_brief("sHunterElevator", 1, 14, 18), 
    death = rapi_sprite_brief("sHunterDeath", 20, 34, 58),
    decoy = rapi_sprite_brief("sHunterDecoy", 1, 17, 20),
}
local sHunterFlashShift = rapi_sprite_brief("sHunterFlashShift", 4, 19, 17)
local sHunterMorph = rapi_sprite_brief("sHunterMorph", 8, 6, 0)
local sHunterMorphSpider = rapi_sprite_brief("sHunterMorphSpider", 8, 6, 0)

--half-sprites
local sHunterIdleHalf = rapi_sprite_brief("sHunterIdleHalf", 1, 14, 15)
local sHunterRunHalf = rapi_sprite_brief("sHunterRunHalf", 4, 12, 24)
local sHunterJumpHalf = rapi_sprite_brief("sHunterJumpHalf", 1, 12, 24)
local sHunterJumpPeakHalf = rapi_sprite_brief("sHunterJumpHalf", 1, 12, 24)
local sHunterFallHalf = rapi_sprite_brief("sHunterJumpHalf", 1, 12, 24)

local sHunterShoot1Half = rapi_sprite_brief("sHunterShoot1Half", 4, 13, 25)
local sPMaskHalf = rapi_sprite_brief("sPMaskHalf", 1, 6, -1)

--UI
local sHunterSkills = rapi_sprite_brief("sHunterSkills", 11, 0, 0)
local sSelectHunter = rapi_sprite_brief("sSelectHunter", 18, 28)
local sHunterPortrait = rapi_sprite_brief("sHunterPortrait", 3)
local sHunterPortraitSmall = rapi_sprite_brief("sHunterPortraitSmall")
local sHunterPortraitC = rapi_sprite_brief("sHunterPortraitC")
local sHunterPalette = rapi_sprite_brief("sHunterPalette")
local sPortraitHunter = rapi_sprite_brief("sPortraitHunter")

--Objects
local sHunterBeam = rapi_sprite_brief("sHunterBeam", 4)
local sHunterBeamC0000 = rapi_sprite_brief("sHunterBeamC0000", 4, 14, 4)
local sHunterBeamCS000 = rapi_sprite_brief("sHunterBeamCS000", 4, 14, 2)
local sHunterBeamCSI00 = rapi_sprite_brief("sHunterBeamCSI00", 4, 14, 2)
local sHunterBeamCSIW0 = rapi_sprite_brief("sHunterBeamCSIW0", 4, 14, 2)
local sHunterBeamCSIWP = rapi_sprite_brief("sHunterBeamCSIWP", 4, 14, 2)
local sHunterBeam0S000 = rapi_sprite_brief("sHunterBeam0S000", 4)
local sHunterBeam0SI00 = rapi_sprite_brief("sHunterBeam0SI00", 4)
local sHunterBeam0SIW0 = rapi_sprite_brief("sHunterBeam0SIW0", 4)
local sHunterBeam0SIWP = rapi_sprite_brief("sHunterBeam0SIWP", 4)
local sSparksHunterChargeFlare = rapi_sprite_brief("sSparksHunterChargeFlare", 5, 12, 12)
local sPickupMissile = rapi_sprite_brief("sPickupMissile", 4, 4, 7)
local sPickupEnergy = rapi_sprite_brief("sPickupEnergy", 4, 11, 11)
local sHunterBomb = rapi_sprite_brief("sHunterBomb")
local sHunterPowerBomb = rapi_sprite_brief("sHunterPowerBomb")
local sHunterPowerBombExplode = rapi_sprite_brief("sHunterPowerBombExplode", 8, 889, 499)

-- Colour for the character's skill names on character select
hunter.primary_color = Color.from_rgb(8, 253, 142)

--snd
local snd_chargeloop = rapi_sound("hunter_chargeloop", "wDivineTP_CompleteAmbience_Loopable_steeled.ogg")
local snd_ondeath = rapi_sound("hunter_explode", "snd_badexplosion.ogg")

-- Assign sprites to various survivor fields
hunter.sprite_loadout = sSelectHunter
hunter.sprite_portrait = sHunterPortrait
hunter.sprite_portrait_small = sHunterPortraitSmall
hunter.sprite_portrait_palette = sHunterPortraitC
hunter.sprite_palette = sHunterPalette
hunter.sprite_title = sprites.walk
hunter.sprite_idle = sprites.idle
hunter.sprite_credits = sprites.idle
--hunter:set_animations(sprites)
-- Offset for the Prophet's Cape
hunter.cape_offset = Array.new({-1, -6, -8, -1})
hunter:add_skin("power", sHunterPalette, sHunterPalette, sHunterPalette)

-- Grab references to skills. Consider renaming the variables to match your skill names, in case 
-- you want to switch which skill they're assigned to in future
local hunterZ = hunter:get_skills(0)[1]
local hunterX = hunter:get_skills(1)[1]
local hunterC = hunter:get_skills(2)[1]
local hunterC2 = Skill.new("hunterC2")
if Options.experimental[2] then
    hunter:add_skill(Skill.Slot.UTILITY, hunterC2)
end
local hunterV = hunter:get_skills(3)[1]
local hunterVBoosted = Skill.new("hunterVBoosted")
local hunterVZ = Skill.new("hunterVZ")
local hunterVX = Skill.new("hunterVX")
local hunterVC = Skill.new("hunterVC")
local hunterVX_CB = Skill.new("hunterVX_CB")
local hunterVX_PB = Skill.new("hunterVX_PB")
local hunterLockedSkill = Skill.new("hunterLockedSkill")

local function hunter_spider_get_side(actor, data)
    local lb = actor.bbox_left - 1
    local rb = actor.bbox_right + 1
    local ub = actor.bbox_top - 1
    local db = actor.bbox_bottom + 1
    local solid_collisions = actor:get_collisions_rectangle(gm.constants.pBlock, lb, ub, rb, db)
    local sides = {}
    for block_num, block in ipairs(solid_collisions) do
        local lb_b = block.bbox_left
        local rb_b = block.bbox_right
        local ub_b = block.bbox_top
        local db_b = block.bbox_bottom
        local l_o = lb - rb_b
        local r_o = lb_b - rb
        local u_o = ub - db_b
        local d_o = ub_b - db
        local tsides = {
            [l_o] = Hunter.Spider.LEFT,
            [r_o] = Hunter.Spider.RIGHT,
            [u_o] = Hunter.Spider.CEILING,
            [d_o] = Hunter.Spider.FLOOR,
        }
        local points = 0
        local corner = false
        local my_side = tsides[math.max(l_o, r_o, u_o, d_o)]
        print("my side =", Util.table_find(Hunter.Spider, my_side), block_num)
        for k, v in pairs(tsides) do
            points = points + 1
        end
        if points < 4 then
            corner = true
            my_side = Hunter.Spider.CORNER
        end
        table.insert(sides, my_side)
    end
    if #sides == 1 then
        return sides[1]
    else
        while Util.table_has(sides, Hunter.Spider.CORNER) do
            Util.table_remove_value(sides, Hunter.Spider.CORNER)
            if #sides == 1 then
                return sides[1]
            end
        end
        local combined_sides = 0
        for k, side in pairs(sides) do
            print("s", Util.table_find(Hunter.Spider, side))
            combined_sides = combined_sides | side
        end
        
        print("combined_sides = ", Util.table_find(Hunter.Spider, combined_sides))
        for k, flag in pairs(Hunter.Spider) do
            if combined_sides | flag == flag then
                print("flag", flag)
                return flag
            end
        end
    end
    return 1
end

local function hunter_step_spider_attempt_0(actor, data)
    local maxspeed = actor.pHmax / 2
    local l = Util.bool(actor.moveLeft)
    local r = Util.bool(actor.moveRight)
    local u = Util.bool(actor.ropeUp)
    local d = Util.bool(actor.ropeDown)
    local lr = l ~= r
    local ud = u ~= d
    local lrud = l or r or u or d
    local lb = actor.bbox_left - 1
    local rb = actor.bbox_right + 1
    local ub = actor.bbox_top - 1
    local db = actor.bbox_bottom + 1
    local solid_collisions = actor:get_collisions_rectangle(gm.constants.pBlock, lb, ub, rb, db)
    local total_blocks = 0
    for block_num, block in ipairs(solid_collisions) do
        total_blocks = block_num
    end
    print("b", Util.table_find(Hunter.Spider, data.spider))
    local cases = {
        [Hunter.Spider.NONE] = function()
            actor.activity_type = 3
            actor.pHspeed = Math.clamp(actor.pHspeed, -maxspeed, maxspeed)
        end,
        [Hunter.Spider.RIGHT] = function()
            actor.activity_type = 8
            actor.pHspeed = 0
            actor.pVspeed = 0
            actor.pVspeed = ud and (u and -maxspeed or (d and maxspeed)) or (lr and (r and -maxspeed or (l and maxspeed)) or 0)
        end,
        [Hunter.Spider.CEILING] = function()
            actor.activity_type = 8
            actor.pHspeed = 0
            actor.pVspeed = 0
            actor.pHspeed = lr and (l and -maxspeed or (r and maxspeed)) or (ud and (u and -maxspeed or (d and maxspeed)) or 0)
        end,
        [Hunter.Spider.LEFT] = function()
            actor.activity_type = 8
            actor.pHspeed = 0
            actor.pVspeed = 0
            actor.pVspeed = ud and (u and -maxspeed or (d and maxspeed)) or (lr and (r and maxspeed or (l and -maxspeed)) or 0)
        end,
        [Hunter.Spider.FLOOR] = function()
            actor.activity_type = 8
            actor.pHspeed = 0
            actor.pVspeed = 0
            actor.pHspeed = lr and (l and -maxspeed or (r and maxspeed)) or (ud and (u and maxspeed or (d and -maxspeed)) or 0)
        end
    }
    cases[Hunter.Spider.RIGHT_CEILING] = function()
        cases[Hunter.Spider.LEFT]()
        if not lrud then
            data.spider = Hunter.Spider.RIGHT
        end
    end
    cases[Hunter.Spider.CEILING_LEFT] = function()
        cases[Hunter.Spider.FLOOR]()
        if not lrud then
            data.spider = Hunter.Spider.CEILING
        end
    end
    cases[Hunter.Spider.LEFT_CEILING] = function()
        cases[Hunter.Spider.RIGHT]()
        if not lrud then
            data.spider = Hunter.Spider.LEFT
        end
    end
    cases[Hunter.Spider.FLOOR_LEFT] = function()
        cases[Hunter.Spider.CEILING]()
        if not lrud then
            data.spider = Hunter.Spider.FLOOR
        end
    end
    cases["default"] = cases[Hunter.Spider.NONE]
    switch(data.spider, cases)
    print("a", Util.table_find(Hunter.Spider, data.spider))
    data.spider = hunter_spider_get_side(actor, data)
end

local function hunter_set_spider(actor, data, set)
    if not data then data = Instance.get_data(actor) end
    local wSpeed = 2
    if set then
        actor:sound_play(gm.constants.wReload, 1, wSpeed)
        --data.spider = hunter_spider_get_side(actor, data)
        actor.sprite_index = sHunterMorphSpider
        actor.image_speed = 0.05
        data.spider = 0
    else
        if data.spider then actor:sound_play(gm.constants.wReload, 1, wSpeed) end
        data.spider = false
        actor.activity_type = 0
        actor:skill_util_update_free()
    end
    data:hunter_set_morph_sprites(actor)
end

local function hunter_step_spider(actor, data)
    actor.activity_type = 8
    local l = Util.bool(actor.moveLeft)
    local r = Util.bool(actor.moveRight)
    local u = Util.bool(actor.ropeUp)
    local d = Util.bool(actor.ropeDown)
    local lb = actor.bbox_left - 1
    local rb = actor.bbox_right + 1
    local ub = actor.bbox_top - 1
    local db = actor.bbox_bottom + 1
    local sbmove = data.sbmove or 0
    actor.pHspeed = 0
    local maxspeed = 2
    local substate = 0
    local edgedl = actor:is_colliding(gm.constants.pBlock, lb, db)
    local edgedr = actor:is_colliding(gm.constants.pBlock, rb, db)
    local edgeul = actor:is_colliding(gm.constants.pBlock, lb, ub - 2)
    local edgeur = actor:is_colliding(gm.constants.pBlock, rb, ub - 2)
    local isCollisionLeft = false
    local isCollisionRight = false
    local isCollisionTop = false
    local isCollisionBottom = false
    local solid_collisions = actor:get_collisions_rectangle(gm.constants.pBlock, lb, ub, rb, db)
    local sides = {}
    for block_num, block in ipairs(solid_collisions) do
        local lb_b = block.bbox_left
        local rb_b = block.bbox_right
        local ub_b = block.bbox_top
        local db_b = block.bbox_bottom
        local l_o = lb - rb_b
        local r_o = lb_b - rb
        local u_o = ub - db_b
        local d_o = ub_b - db
        if l_o == 0 then isCollisionLeft = true end
        if r_o == 0 then isCollisionRight = true end
        if u_o == 0 then isCollisionTop = true end
        if d_o == 0 then isCollisionBottom = true end
    end

    if isCollisionBottom and not (isCollisionRight or isCollisionLeft) then
        substate = 1
    elseif isCollisionRight and not (isCollisionBottom or isCollisionTop) then
        substate = 2
    elseif isCollisionTop and not (isCollisionRight or isCollisionLeft) then
        substate = 3
    elseif isCollisionLeft and not (isCollisionBottom or isCollisionTop) then
        substate = 4
    elseif isCollisionBottom and isCollisionRight then
        substate = 5
    elseif isCollisionTop and isCollisionRight then
        substate = 6
    elseif isCollisionTop and isCollisionLeft then
        substate = 7
    elseif isCollisionBottom and isCollisionLeft then
        substate = 8
    end

    if not (isCollisionBottom or isCollisionLeft or isCollisionRight or isCollisionTop) then
        if edgedl and not (edgeul or edgeur or edgedr) then
            substate = 9
        elseif edgeul and not (edgedl or edgeur or edgedr) then
            substate = 10
        elseif edgeur and not (edgedl or edgeul or edgedr) then
            substate = 11
        elseif edgedr and not (edgedl or edgeul or edgeur) then
            substate = 12
        elseif edgedl and edgedr and not (edgeul or edgeur) then
            substate = 1
        elseif edgeur and edgedr and not (edgeul or edgedl) then
            substate = 2
        elseif edgeul and edgeur and not (edgedl or edgedr) then
            substate = 3
        elseif edgedl and edgeul and not (edgedr or edgeur) then
            substate = 4
        end
    end

    if substate == 0 then
        actor.activity_type = 0
    else
        actor.moveLeft = 0
        actor.moveRight = false
        actor.ropeUp = false
        actor.ropeDown = 0
        --if actor.pVspeed >= 10 and actor:place_meeting(actor.x, actor.y + 1, gm.constants.pBlock) == 1 then
        --    actor:actor_phy_on_landed()
        --end
        actor.pVspeed = 0
    end

    if 0 < substate and substate < 5 then
        actor:move_contact_solid(90 * substate + 180, 1)
    end

    if r and sbmove == 0 then
        if substate == 1 or substate == 5 or substate == 8 or substate == 9 or substate == 12 then
            sbmove = 1
        elseif substate == 3 or substate == 6 or substate == 7 or substate == 10 or substate == 11 then
            sbmove = -1
        end
    end
    if l and sbmove == 0 then
        if substate == 1 or substate == 5 or substate == 8 or substate == 9 or substate == 12 then
            sbmove = -1
        elseif substate == 3 or substate == 6 or substate == 7 or substate == 10 or substate == 11 then
            sbmove = 1
        end
    end
    if u and sbmove == 0 then
        if substate == 2 or substate == 5 or substate == 6 or substate == 11 or substate == 12 then
            sbmove = 1
        elseif substate == 4 or substate == 7 or substate == 8 or substate == 9 or substate == 10 then
            sbmove = -1
        end
    end
    if d and sbmove == 0 then
        if substate == 2 or substate == 5 or substate == 6 or substate == 11 or substate == 12 then
            sbmove = -1
        elseif substate == 4 or substate == 7 or substate == 8 or substate == 9 or substate == 10 then
            sbmove = 1
        end
    end

    if not (r or l or u or d) then
        sbmove = 0
    end

    if substate <= 1 then
        actor.x = actor.x + (sbmove * maxspeed)
    elseif substate == 2 then
        actor.y = actor.y - (sbmove * maxspeed)
    elseif substate == 3 then
        actor.x = actor.x - (sbmove * maxspeed)
    elseif substate == 4 then
        actor.y = actor.y + (sbmove * maxspeed)
    elseif substate == 5 then
        if sbmove == 1 then
            actor.y = actor.y - 1
        elseif sbmove == -1 then
            actor.x = actor.x - 1
        end
    elseif substate == 6 then
        if sbmove == 1 then
            actor.x = actor.x - 1
        elseif sbmove == -1 then
            actor.y = actor.y + 1
        end
    elseif substate == 7 then
        if sbmove == 1 then
            actor.y = actor.y + 1
        elseif sbmove == -1 then
            actor.x = actor.x + 1
        end
    elseif substate == 8 then
        if sbmove == 1 then
            actor.x = actor.x + 1
        elseif sbmove == -1 then
            actor.y = actor.y - 1
        end
    elseif substate == 9 then
        if sbmove == 1 then
            actor.y = actor.y + 1
        elseif sbmove == -1 then
            actor.x = actor.x - 1
        end
    elseif substate == 10 then
        if sbmove == 1 then
            actor.x = actor.x - 1
        elseif sbmove == -1 then
            actor.y = actor.y - 1
        end
    elseif substate == 11 then
        if sbmove == 1 then
            actor.y = actor.y - 1
        elseif sbmove == -1 then
            actor.x = actor.x + 1
        end
    elseif substate == 12 then
        if sbmove == 1 then
            actor.x = actor.x + 1
        elseif sbmove == -1 then
            actor.y = actor.y + 1
        end
    end
    data.sbmove = sbmove
    data.spider = substate
    actor.ghost_x = actor.x
    actor.ghost_y = actor.y
end

local function morph_set_override_storage(actor, data, index)
    local tindex = index
    if type(index) == "string" then tindex = 0 end
    local tskill = actor:get_active_skill(tindex)
    if GM.stopwatch_is_active(tskill.cooldown_stopwatch) then
        data.morph_skills[index].stored_cooldown = GM.stopwatch_get_duration_remaining(tskill.cooldown_stopwatch)
    else
        data.morph_skills[index].stored_cooldown = 0
    end
    data.morph_skills[index].stored_stock = tskill.stock
    data.morph_skills[index].max_stock = tskill.max_stock
end

local function morph_get_override_storage(actor, data, index)
    local tindex = index
    if type(index) == "string" then tindex = 0 end
    local tskill = actor:get_active_skill(tindex)
    tskill.stock = data.morph_skills[index].stored_stock
    if data.morph_skills[index].stored_cooldown > 0 then
        tskill:override_cooldown(data.morph_skills[index].stored_cooldown)
    end
end

Callback.add(hunter.on_init, function(actor)
    local data = Instance.get_data(actor)
    local main_sprites = {
        sprite_idle          = sprites.idle,
        sprite_walk          = sprites.walk,
        sprite_jump          = sprites.jump,
        sprite_jump_peak     = sprites.jump_peak,
        sprite_fall          = sprites.fall,
        sprite_climb         = sprites.climb,
        sprite_climb_hurt    = sprites.climb_hurt,
        sprite_death         = sprites.death
    }
    local half_sprites = {
        sprite_idle_half = Array.new({sprites.idle, sHunterIdleHalf, 0}),
        sprite_walk_half = Array.new({sprites.walk, sHunterRunHalf, 0}),
        sprite_jump_half = Array.new({sprites.jump, sHunterJumpHalf, 0}),
        sprite_jump_peak_half = Array.new({sprites.jump_peak, sHunterJumpPeakHalf, 0}),
        sprite_fall_half = Array.new({sprites.fall, sHunterFallHalf, 0})
    }
    data.hunter_sprites = Util.table_merge(main_sprites, half_sprites)
    for instance_variable, sprite in pairs(data.hunter_sprites) do
        actor[instance_variable] = sprite
    end
    actor.sprite_decoy = sprites.decoy
    actor.sprite_palette = sHunterPalette

    data.morph = false
    data.scepter = false
    data.spider = false
    data.sprite_morph = Array.new({sHunterMorph, sHunterMorph, 0})
    data.sprite_morph_spider = Array.new({sHunterMorphSpider, sHunterMorphSpider, 0})
    data.morph_skills = {
        [0] = hunterVZ,
        [1] = hunterVX,
        [2] = hunterVC
    }
    data.morph_skills = {
        [0] = {skill = hunterVZ},
        [1] = {skill = hunterVX},
        [2] = {skill = hunterVC},
        ["hunterVX_PB"] = {skill = hunterVX_PB}
    }
    for _, tskill in pairs(data.morph_skills) do
        tskill.max_stock = tskill.skill.max_stock
        tskill.stored_stock = tskill.max_stock
        tskill.stored_cooldown = 0
    end
    function data.hunter_set_morph_sprites(self, _actor)
        local morph = self.morph
        local spider = data.spider
        for instance_variable, sprite in pairs(self.hunter_sprites) do
            local sprite_morph = spider and self.sprite_morph_spider or (instance_variable:find("climb") and self.sprite_morph_spider or self.sprite_morph)
            if type(sprite) ~= "Array" then sprite_morph = sprite_morph[1] end
            _actor[instance_variable] = morph and sprite_morph or sprite
        end
    end
    function data.hunter_transition_morph_state(self, _actor)
        local morph = self.morph
        self:hunter_set_morph_sprites(_actor)
        if morph then
            for i = 0, 2 do
                _actor:add_skill_override(i, data.scepter and self.morph_skills[i].skill or (i == 0 and self.morph_skills[i].skill or hunterLockedSkill), 0)
                if data.scepter then
                    morph_get_override_storage(actor, data, i)
                end
            end
        else
            for i = 0, 2 do
                if data.scepter then
                    morph_set_override_storage(actor, data, i)
                end
                _actor:remove_skill_override(i, self.morph_skills[i].skill, 0)
                _actor:remove_skill_override(i, hunterLockedSkill, 0)
            end
        end
        _actor.mask_index = morph and sPMaskHalf.value or gm.constants.sPMask
        if self.morph then
            _actor.can_rope = self.scepter
        else
            _actor.can_rope = true
            _actor:skill_util_update_free()
            for i, name in ipairs(actor_script_names) do
                _actor:actor_script_remove(_actor.value, 0, actor_script_names[i])
            end
            _actor:actor_effectdisplay_remove(_actor, EffectDisplay_hunter_boost_charge)
        end
        hunter_set_spider(_actor, self, false)
        _actor:survivor_util_init_half_sprites()
        _actor:queue_recalculate_stats()
    end

    data.mtanks = 0
    data.HJB = 0
    data.SpJB = 0
    data.varsuit = 0
    data.gravsuit = 0
    data.spazer = 0
    data.ice = 0
    data.wave = 0
    data.plasma = 0

    data.spacejump_count = 0
    data.shiftedfrom = 0
    data.crosscharge = 0
    data.crosscharge_sound = -1
    data.storeMySkills = true

    actor:survivor_util_init_half_sprites()
    do_chinytozo_spawn = true
end)

Callback.add(Callback.ON_PLAYER_DEATH, function(actor)
    if actor.sprite_death ~= sHunterMorph.value then return end
    actor.sprite_death = sprites.death
end)

-- Survivor stats
hunter:set_stats_base({
    health = 99,
    damage = 12,
    regen = Options.experimental[4] and 0 or 0.01
})

hunter:set_stats_level({
    health = 32,
    damage = 3,
    regen = Options.experimental[4] and 0 or 0.002,
    armor = 0,
})

--Create Survivor Log
local hunter_log = SurvivorLog.new_from_survivor(hunter)
hunter_log.portrait_id = sPortraitHunter
hunter_log.sprite_id = sprites.walk
hunter_log.sprite_icon_id = sHunterPortrait

local oHunterBeam = Object.new("HunterBeam")
oHunterBeam.obj_sprite = sHunterBeam
oHunterBeam.obj_depth = 1

--i make you shoot a beam in multiple places so i made it a function
function fireBeam(data, actor, spawn_offset, direction, damage, doproc, i)
    for b = 1, data.shots do
        local beam = oHunterBeam:create(actor.x + spawn_offset, actor.y - 10 + math.min(data.spazer, 1))
        local beam_data = Instance.get_data(beam)
        beam.image_speed = 0.25
        beam.image_xscale = direction
        --lots of jank to set the sprite of the beam depending on what kind of beam you're firing
        if data.beamcharged == 1 then
            beam.sprite_index = sHunterBeamC0000
            beam.mask_index = beam.sprite_index
            if data.spazer >= 1 then
                beam.sprite_index = sHunterBeamCS000
                beam.mask_index = beam.sprite_index
                if data.ice >= 1 then
                    beam.sprite_index = sHunterBeamCSI00
                    beam.mask_index = beam.sprite_index
                    if data.wave >= 1 then
                        beam.sprite_index = sHunterBeamCSIW0
                        if data.plasma >= 1 then
                            beam.sprite_index = sHunterBeamCSIWP
                        end
                    end
                end
            end
            --firing a charged beam creates a damaging flare at your muzzle
            if actor:is_authority() and b == 1 then
                local attack = actor:fire_explosion(actor.x + spawn_offset + direction * 5, actor.y - 6, 24, 24, damage * 0.6, spr_none, spr_none)
                attack.attack_info.climb = i * 8 + 16
            end
            local chargeflare = Instance.create(actor.x + spawn_offset + direction * 5, actor.y - 6, gm.constants.oEfSparks)
            chargeflare.sprite_index = sSparksHunterChargeFlare
            chargeflare.image_xscale = direction
            chargeflare.image_yscale = 1
            chargeflare.image_speed = 0.25
        elseif data.spazer == 1 then
            beam.sprite_index = sHunterBeam0S000
            if data.ice == 1 then
                beam.sprite_index = sHunterBeam0SI00
                beam.mask_index = beam.sprite_index
                if data.wave >= 1 then
                    beam.sprite_index = sHunterBeam0SIW0
                    if data.plasma >= 1 then
                        beam.sprite_index = sHunterBeam0SIWP
                    end
                end
            end
        end
        beam_data.lifetime = 0--this tracks how long the beam object has existed, it increments by 1 in oHunterBeam on_step and i use it to do things
        beam.duration = math.min(actor.level * 10, 170)--like compare it to this variable and destroy it if it has existed too long
        beam_data.shadowclimb = i
        beam_data.parent = actor
        beam_data.horizontal_velocity = 10 * direction * (1 + 0.5 * data.beamcharged)--it should move faster if charged
        if b > 1 then--spazer nerf, main beam still does the most damage
            beam_data.damage_coefficient = damage / 2
        else
            beam_data.damage_coefficient = damage
        end
        beam_data.doproc = doproc--damage, doproc, and i get defined in stateHunterZ on_step
        beam_data.canhit = 1
        beam_data.shot = b
        beam_data.beamcharged = data.beamcharged
        beam_data.spazer = data.spazer
        beam_data.ice = data.ice
        beam_data.wave = data.wave
        beam_data.plasma = data.plasma
    end
end

local function hunter_get_aim_direction(actor)
    local dir = 0
    local vector = Vector.RIGHT
    local l = Util.bool(actor.moveLeft)
    local r = Util.bool(actor.moveRight)
    local u = Util.bool(actor.ropeUp)
    local d = Util.bool(actor.ropeDown)
    local free = actor.free
    local lr = l ~= r
    local ud = u ~= d
    if actor.is_local and actor:player_util_get_use_mouse_aim(actor) then
        local angles = {}
        for i = 0, 7 do
            angles[i + 1] = i * 45
        end
        local tdir = Math.direction(actor.x, actor.y, Global.mouse_x, Global.mouse_y)
        local range = 45 / 2
        for i, angle in ipairs(angles) do
            local tangle, tangleknight = angle + range, angle - range--hi tangoknight!! !!!
            if tangle >= 360 then tangle = tangle - 360 end
            if tangleknight < 0 then tangleknight = tangleknight + 360 end
            if tangleknight < tdir and tdir <= tangle then
                if free or angle <= 180 then
                    dir = angle
                    break
                else
                    dir = math.deg(math.acos(Math.sign(actor.image_xscale)))
                end
            end
        end
    else
        vector.x = actor.local_aim_dir == 0 and (lr and ((l and -1) or (r and 1)) or (ud and 0 or (Math.sign(actor.image_xscale)))) or actor.local_aim_dir
        vector.y = ud and ((u and -1) or (d and free and 1)) or 0
        dir = vector.direction
    end
    return dir
end

Callback.add(hunter.on_step, function(actor)
    local data = Instance.get_data(actor)
    local ssrData = Instance.get_data(actor, "main", "RobomandosLab-Starstorm Returns")
    local free = Util.bool(actor.free)
    local usedAllFeathers = actor.jump_count >= actor:item_count(Item.find("hopooFeather", "ror"))
    local climbing = actor:actor_state_is_climb_state(actor.actor_state_current_id)
    local stunned = actor:alarm_get(7) ~= -1
    local cv = actor.actor_state_current_id == ActorState.find("hunterC").value or data.morph
    --walljumping, i used iceTool's but i tried to make it feel more like walljumping from the survivor's game of origin
    local pHcollide = 0
    local pVcollide = 0

    if actor:is_colliding(gm.constants.pSolidBulletCollision, actor.x - 3 - actor.pHmax / 2.8) and Util.bool(actor.moveRight) then
        pHcollide = -1
    elseif actor:is_colliding(gm.constants.pSolidBulletCollision, actor.x + 3 + actor.pHmax / 2.8) and Util.bool(actor.moveLeft) then
        pHcollide = 1
    end
    local walljumpable = free and pHcollide ~= 0

    if walljumpable and not data.hunterJump_feather_preserve and not ssrData.iceTool_feather_preserve then
        data.hunterJump_feather_preserve = actor.jump_count
        actor.jump_count = math.huge
    elseif walljumpable and not data.hunterJump_feather_preserve and ssrData.iceTool_feather_preserve and ssrData.iceTool_feather_preserve ~= math.huge then
        data.hunterJump_feather_preserve = ssrData.iceTool_feather_preserve
    elseif walljumpable and not data.hunterJump_feather_preserve then
        data.hunterJump_feather_preserve = math.max(0, actor:item_count(Item.find("hopooFeather", "ror")) - 1)
    elseif not walljumpable and data.hunterJump_feather_preserve and ssrData.iceTool_feather_preserve ~= math.huge and data.hunterJump_feather_preserve ~= math.huge then
        actor.jump_count = data.hunterJump_feather_preserve
        data.hunterJump_feather_preserve = nil
    end
--    if actor.jump_count ~= math.huge and (data.hunterJump_feather_preserve or data.iceTool_feather_preserve) then
--        actor.jump_count = math.huge
--    end
--    the above lines stay commented or iceTool fucking kills me apparently even though that's where i got this from

    if Util.bool(actor.moveUp) and walljumpable and not cv then
        actor.pVspeed = -actor.pVmax - 1.5
		actor.free_jump_timer = 0
		actor.jumping = true
		actor.moveUp = false
		actor.moveUp_buffered = false
		actor.pHspeed = -actor.pHmax * pHcollide
		actor.image_xscale = -pHcollide
		actor.image_xscale2 = -pHcollide
        if not climbing then
            actor:sound_play(gm.constants.wClayHit, 1, 1.25)
        end
    end

    --Space Jumping (boots)
    --You can only Space Jump while falling just as it was originally
    if not free or climbing or actor:is_colliding(gm.constants.oGeyser) then
        data.spacejump_count = 0
    end
    local spacejumpable = free and actor.pVspeed > 0 and usedAllFeathers and data.spacejump_count < data.SpJB and not (walljumpable or cv or actor.jump_count == math.huge)
    if Util.bool(actor.moveUp) and spacejumpable then
        actor.pVspeed = -actor.pVmax
		actor.free_jump_timer = 0
		actor.jumping = true
		actor.moveUp = false
		actor.moveUp_buffered = false
        data.spacejump_count = data.spacejump_count + 1
        local SJfx = Instance.create(actor.x, actor.y + 11, gm.constants.oEfTrail)
        SJfx.parent = actor
        SJfx.image_yscale = 0.5
        SJfx.sprite_index = gm.constants.sEfJetpack
        SJfx.image_speed = 0.25
        SJfx.image_alpha = 0.75
    end

    if data.morph then
        if not stunned and data.scepter then
            if actor:control("skill2", 0) and data.hunterVX_active and not Util.bool(actor.z_skill) then
                data.crosscharge = data.crosscharge + 1
                actor:get_active_skill(Skill.Slot.SECONDARY):freeze_cooldown()
                if data.crosscharge == 70 then
                    actor:sound_play(gm.constants.wMercenary_Parry_Ready, 1, 1)
                    data.dopb = true
                    actor:add_skill_override(Skill.Slot.PRIMARY, hunterVX_PB, 1)
                    morph_get_override_storage(actor, data, "hunterVX_PB")
                end
            else
                gm._mod_sound_stop(data.crosscharge_sound)
                if data.crosscharge > 0 then
                    data.crosscharge = 0
                    data.hunterVX_active = false
                    if data.dopb and actor:skill_can_activate(Skill.Slot.PRIMARY) then
                        data.dopb = false
                        actor:_skill_system_update_skill_used(Skill.Slot.PRIMARY)
                        actor.force_z = 0
                        actor.z_skill = false
                        actor.z_skill_buffered = 0
                        actor.z_tap_buffered = 0
                        actor.z_skill_used_last = Global._current_frame
                        morph_set_override_storage(actor, data, "hunterVX_PB")
                    else
                        actor:sound_play(gm.constants.wPlayer_TakeDamage, 0.75, 1.5)
                        local buff_shadow_clone = Buff.find("shadowClone", "ror")
                        for i=0, actor:buff_count(buff_shadow_clone) do
                            local crossbomb = Object.find("HunterCrossBomb", "hunter"):create(actor.x - 4, actor.y + 3)
                            local crossbomb_data = Instance.get_data(crossbomb)
                            crossbomb_data.parent = actor
                            local damage = actor:skill_get_damage(hunterVX)
                            crossbomb_data.damage_coefficient = damage
                        end
                        actor.force_z = 0
                        actor.z_skill = false
                        actor.z_skill_buffered = 0
                        actor.z_tap_buffered = 0
                        actor.z_skill_used_last = Global._current_frame
                    end
                end
                actor:remove_skill_override(Skill.Slot.PRIMARY, hunterVX_CB, 1)
                actor:remove_skill_override(Skill.Slot.PRIMARY, hunterVX_PB, 1)
            end
            if not climbing then
                if actor:control("down", 1) and not data.spider then
                    hunter_set_spider(actor, data, true)
                elseif actor:control("jump", 1) and data.spider then
                    hunter_set_spider(actor, data, false)
                end
            end
            if data.spider then
                hunter_step_spider(actor, data)
            end
        end
    end
    for _, tskill in pairs(data.morph_skills) do
        if tskill.stored_cooldown > 0 then
            tskill.stored_cooldown = tskill.stored_cooldown - 1
            if tskill.stored_cooldown <= 0 and tskill.stored_stock < tskill.max_stock then
                tskill.stored_stock = tskill.stored_stock + 1
                tskill.stored_cooldown = tskill.skill.cooldown
            end
        end
    end

    --Various powerups granted on-level
    data.mtanks = actor:item_count(missileTank)
    if not Options.experimental[1] and data.mtanks < actor.level - 1 then
        give_and_display_item(actor, missileTank)
    end

    data.HJB = actor:item_count(hijump)
    if actor.level >= 8 and not Util.bool(data.HJB) then
        give_and_display_item(actor, hijump)
    end

    data.SpJB = actor:item_count(spacejumpboots)
    if data.SpJB <= actor.level - 16 then
        actor:item_give(spacejumpboots)
    end
    
    data.varsuit = actor:item_count(varsuit)
    if actor.level >= 12 and not Util.bool(data.varsuit) then
        actor:item_give(varsuit)
    end
    
    data.gravsuit = actor:item_count(gravsuit)
    if actor.level >= 16 and not Util.bool(data.gravsuit) then
        actor:item_give(gravsuit)
    end
    
    data.spazer = actor:item_count(spazerbeam)
    if actor.level >= 11 and not Util.bool(data.spazer) then
        actor:item_give(spazerbeam)
    end
    
    data.ice = actor:item_count(icebeam)
    if actor.level >= 13 and not Util.bool(data.ice) then
        actor:item_give(icebeam)
    end
    
    data.wave = actor:item_count(wavebeam)
    if actor.level >= 15 and not Util.bool(data.wave) then
        actor:item_give(wavebeam)
    end
    
    data.plasma = actor:item_count(plasmabeam)
    if actor.level >= 17 and not Util.bool(data.plasma) then
        actor:item_give(plasmabeam)
    end
end)

--ice beam debuff
--bunch of jank to be able to freeze an enemy completely and stand on them
local freeze86 = Buff.new("freeze86")
freeze86.icon_sprite = gm.constants.sBuffs
freeze86.icon_subimage = 7
freeze86.is_debuff = true

local obj_iceBlock_86 = Object.new("iceBlock_86")
obj_iceBlock_86.obj_sprite = gm.constants.sNoSpawn
obj_iceBlock_86.obj_depth = 1

--BEHOLD THE WORST POSSIBLE IMPLEMENTATION OF CUSTOM SOLID??
--first, we make a custom object that has the behavior i want but isn't actually solid because i can't make it i guess.
--i need it to move with the actor and disappear if they die.
Callback.add(obj_iceBlock_86.on_create, function(instance)
    instance.visible = false
    --instance.solid = true--this doesn't do anything
    instance.parent = -4
    instance.trueblock = -4
end)

Callback.add(obj_iceBlock_86.on_destroy, function(instance)
    if Instance.exists(instance.trueblock) then
        instance.trueblock:destroy()
        return
    end
end)

Callback.add(obj_iceBlock_86.on_step, function(instance)
    if not Instance.exists(instance.parent) then
        instance:destroy()
        return
    end
    instance.x = instance.parent.x
    instance.y = instance.parent.y
    instance.trueblock.x = instance.x
    instance.trueblock.y = instance.y
end)

Callback.add(freeze86.on_apply, function(actor, stack)
    local data = Instance.get_data(actor)
    data.freeze86_removed = nil
    actor.image_speed = 0
    if Options.solid_ice then
        actor._myblock_freeze86_anx = obj_iceBlock_86:create(actor.x, actor.y)
        if actor.mask_index >= 0 then
            actor._myblock_freeze86_anx.sprite_index = actor.mask_index
        else
            actor._myblock_freeze86_anx.sprite_index = actor.sprite_index
        end
        actor._myblock_freeze86_anx.parent = actor
        --then we create a real solid from the game that you can actually stand on and just put it where the custom object is. like an insane person would, i think
        actor._myblock_freeze86_anx.trueblock = Instance.create(actor.x, actor.y, gm.constants.oBNoSpawn)
        actor._myblock_freeze86_anx.trueblock.sprite_index = actor._myblock_freeze86_anx.sprite_index
    end
    if not GM.actor_drawscript_attached(actor, frozen_drawscript) then
        GM.actor_drawscript_attach(actor, frozen_drawscript)
    end
    actor:sound_play(gm.constants.wFrozen, 1, 0.9 + math.random() * 0.2)
    if actor.speed > 0 then
        data.freeze86_stored_speed = actor.speed
        actor.speed = 0
    end
    if actor:object_is(actor, gm.constants.pEnemyFlying) then
        gm.event_hook_pre_add(actor.value, gm.constants.ev_step, 2, "freeze86_step", function(self, other, object_index)
            self = Instance.wrap(self)
            self:step_actor()
            self:actor_death(self.force_death)
            self:alarm_set(3, 240)
            local monsterZ = actor:get_active_skill(0)
            if monsterZ then
                monsterZ:freeze_cooldown()
            end
            return false
        end)
    else
        actor.is_update_enabled = false
    end
    gm.event_hook_pre_add(actor.value, gm.constants.ev_collision, gm.constants.oP, "freeze86_collision", function(self, other, object_index)
        return false
    end)
end)

RecalculateStats.add(Callback.Priority.AFTER, function(actor, api)
    local stack = actor:buff_count(freeze86)
    if stack <= 0 then return end
    api.damage_mult(0)
    api.pHmax_mult(0)
    api.pVmax_mult(0)
end)

local oRidableDisplay = Object.new("RidableDisplay")
oRidableDisplay:set_sprite(gm.constants.sSinglePixel)
Callback.add(oRidableDisplay.on_create, function(instance)
    Alarm.add(180, function()
        if Instance.exists(instance) then instance:destroy() end
    end)
end)

Callback.add(Callback.POST_STEP, function()
    local actors = freeze86:get_holding_actors()
    
    for _, actor in ipairs(actors) do
        local data = Instance.get_data(actor)
        if data.freeze86_removed then return end
        local bufftime = GM.get_buff_time(actor, freeze86)
        actor.pHspeed = 0
        actor.pVspeed = 0
        actor.activity = 50
	    actor:alarm_set(7, 10)
	    actor:alarm_set(2, 10)
        actor.image_speed = 0
        if not Options.solid_ice then
            if Instance.exists(actor) then
                if not Instance.exists(actor.ridable_collider) then
                    data.needs_ridable_collider = true
                    local ridable_collider = Instance.create(actor.x, actor.y, gm.constants.oRidableCollider)
                    if actor.mask_index >= 0 then
                        ridable_collider.mask_index = actor.mask_index
                    else
                        ridable_collider.sprite_index = actor.sprite_index
                        --ridable_collider.mask_index = actor.sprite_index
                        ridable_collider.image_index = actor.image_index
                        ridable_collider.direction = actor.direction
                        ridable_collider.image_angle = actor.image_angle
                    end
                    ridable_collider.parent_object = actor.object_index
                    ridable_collider.parent_mid = actor.m_id
                    ridable_collider.x = actor.x
                    ridable_collider.y = actor.y
                    actor.ridable_collider = ridable_collider
                    --[[local ridable_display = oRidableDisplay:create(ridable_collider.x, ridable_collider.y)
                    ridable_display.sprite_index = ridable_collider.sprite_index
                    ridable_display.image_index = ridable_collider.image_index
                    ridable_display.direction = ridable_collider.direction
                    ridable_display.image_angle = ridable_collider.image_angle]]
                end
                --if bufftime < 1 and Instance.exists(actor.ridable_collider) then
                --    Instance.destroy(actor.ridable_collider)
                --end
            elseif Instance.exists(actor.ridable_collider) then
                Instance.destroy(actor.ridable_collider)
            end
        end
        if Global.time_stop > 0 and bufftime > 1 then
            GM.set_buff_time(actor, freeze86, bufftime + 1)
        end
        actor.is_update_enabled = false
    end
end)

Callback.add(freeze86.on_remove, function(actor, stack)
    local data = Instance.get_data(actor)
    data.freeze86_removed = true
    actor:skill_util_reset_activity_state()
    if GM.actor_drawscript_attached(actor, frozen_drawscript) then
        GM.actor_drawscript_remove(actor, frozen_drawscript)
    end
    if Instance.exists(actor._myblock_freeze86_anx) then
        actor._myblock_freeze86_anx:destroy()
    end
    if data.freeze86_stored_speed then
        actor.speed = data.freeze86_stored_speed
    end
    if not Options.solid_ice and Instance.exists(actor.ridable_collider) then
        --Destroy this in a 1-frame alarm because it otherwise persists for some reason
        Alarm.add(1, function()
            if data.needs_ridable_collider and Instance.exists(actor.ridable_collider) then Instance.destroy(actor.ridable_collider) end
        end)
    end
    gm.event_hook_pre_remove(actor.value, gm.constants.ev_step, 2, "freeze86_step")
    gm.event_hook_pre_remove(actor.value, gm.constants.ev_collision, gm.constants.oP, "freeze86_collision")
end)

Hook.add_post("gml_Object_pActor_CleanUp_0", function(self, other)
    if Options.solid_ice then return end
    if Instance.exists(self.ridable_collider) then
        Instance.destroy(self.ridable_collider)
    end
end)

Callback.add(oHunterBeam.on_step, function(instance)
    local data = Instance.get_data(instance)
    local actor = data.parent
    if Util.bool(data.wave) and instance.depth > -300 then
        instance.depth = -301
    end
    if Util.bool(data.plasma) and not (Options.beam_limit or Options.offscr_destroy) then
        local trail = Instance.create(instance.x, instance.y, gm.constants.oEfTrail)
        trail.sprite_index = instance.sprite_index
        trail.image_index = 0
        trail.image_alpha = 0.375
        trail.image_speed = instance.image_speed
        trail.image_xscale = instance.image_xscale
        trail.image_yscale = instance.image_yscale
        trail.depth = instance.depth + 1
        trail.rate = 0.25
    end
    
    local maxbeams = Options.gui_maxbeams
    if Util.bool(data.spazer) then
        --has_spazer = true
    end
    if Util.bool(data.plasma) then
        --has_plasma = true
    end
    if Options.beam_limit then
        local all, _ = Instance.find_all(oHunterBeam)--too many of these lag so we KILL them
        for _, other_beam in ipairs(all) do
            if _ > maxbeams then
                instance:destroy()
                return
            end
        end
    end
    
    local slow2 = Buff.find("slow2", "ror")
    local snare = Buff.find("snare", "ror")
    instance.x = instance.x + data.horizontal_velocity + data.parent.pHspeed--my beam inherits the momentum of its creator in real-time
    if data.lifetime < 3 and not Util.bool(data.wave) then--this is to reposition extra beams from the spazer upgrade
        if data.shot == 2 then
            instance.y = instance.y - 3
        end
        if data.shot == 3 then
            instance.y = instance.y + 3
        end
    end
    if Util.bool(data.wave) and Util.bool(data.spazer) then--wave shots move... in a wave
        if data.shot == 2 then
            instance.y = instance.y - GM.cos(data.lifetime / 10)
        end
        if data.shot == 3 then
            instance.y = instance.y + GM.cos(data.lifetime / 10)
        end
    end
    -- Hit the first enemy actor that's been collided with
    local actor_collisions, _ = instance:get_collisions(gm.constants.pActorCollisionBase)
    for _, other_actor in ipairs(actor_collisions) do
        local resolved_actor = GM.attack_collision_resolve(other_actor)
        if data.parent:attack_collision_canhit(other_actor) then
            -- Deal damage
            local damage_direction = 0
            if data.horizontal_velocity < 0 then
                damage_direction = 180
            end
            if data.parent:is_authority() and data.canhit >= 1 then--authoritative attack to prevent double networked hitboxes
                if GM.actor_is_boss(resolved_actor) and Util.bool(data.beamcharged) then
                    data.damage_coefficient = data.damage_coefficient * 1.25
                end
                local attack = data.parent:fire_direct(other_actor, data.damage_coefficient, damage_direction, instance.x, instance.y, spr_none, data.doproc)
                attack.attack_info.climb = (data.shadowclimb + data.shot - 1) * 8--this is accounting for being from a shadow clone and which beam it is
                data.canhit = 0
            end
            if Util.bool(data.ice) then--the following is supposed to apply the ice debuff, 20%-100% chance based on the base damage and only if the actor is alive and not a boss
                if math.random() <= math.max(0.2, math.min(1, data.damage_coefficient / 9)) and resolved_actor.hp > 0 and not GM.actor_is_boss(other_actor) then
                    if resolved_actor:buff_count(freeze86) == 0 then
                        GM.apply_buff(resolved_actor, freeze86, 4 * 60, 1)
                    else
                        GM.set_buff_time(resolved_actor, freeze86, 4 * 60)
                    end
                end
            end
            -- Destroy the beam if not plasma
            if not Util.bool(data.plasma) or GM.actor_is_boss(resolved_actor) then
                instance:destroy()
                return
            end
        end
    end
    local canhitwhen = 2
    if Util.bool(data.plasma) and data.canhit < 1 then
        data.canhit = data.canhit + (1 / canhitwhen)
    end
    --i want the beam to break blocks and hit buttons, so i made it fire a damageless explosion when it collides with one
    if instance:is_colliding(gm.constants.pEnvironmentShootable) then
        data.parent:fire_explosion(instance.x, instance.y, 32, 32, 0, spr_none, spr_none, false)
    end
    -- Hitting terrain destroys the beam
    if instance:is_colliding(gm.constants.pSolidBulletCollision) and not Util.bool(data.wave) then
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
    --Check if we've gone offscreen if the "Destroy Offscreen Beams" GUI option is set
    if (Options.offscr_destroy) and not Util.bool(GM.inside_view(instance.x, instance.y)) then
        instance:destroy()
        return
    end
    -- The beam cannot exist for too long
    if (Options.offscr_destroy) and gm._mod_net_isOnline() and not actor:is_authority() and data.lifetime >= 20 then
        instance:destroy()
        return
    end
    if data.lifetime >= 20 + (instance.duration) then
        instance:destroy()
        return
    end
    data.lifetime = data.lifetime + 1--lifetime tracks how long the beam has existed, duration is set by the creator
end)

local oHunterPickup = Object.new("HunterPickup")
oHunterPickup:set_sprite(sPickupMissile)
oHunterPickup:set_depth(1)
Object.add_serializers(oHunterPickup,
function(instance, buffer)
	buffer:write_int(Instance.get_data(instance).pickup_type)
    buffer:write_float(instance.speed)
    buffer:write_float(Instance.get_data(instance).accel)
	buffer:write_int(instance.direction)
end,
function(instance, buffer)
	Instance.get_data(instance).pickup_type = buffer:read_int()
    instance.speed = buffer:read_float()
    Instance.get_data(instance).accel = buffer:read_float()
	instance.direction = buffer:read_int()
end)

local function init_pickup(instance, data, pickup_type)
    data = data or Instance.get_data(instance)
    data.pickup_type = pickup_type
    switch(pickup_type, {
        [Hunter.Pickup.ENERGY_SMALL] = function()
            instance.sprite_index = sPickupEnergy
            data.amount = 5
            instance.image_speed = 0.2
            instance.image_xscale = 0.5
            instance.image_yscale = 0.5
        end,
        [Hunter.Pickup.ENERGY_MED] = function()
            instance.sprite_index = sPickupEnergy
            data.amount = 10
            instance.image_speed = 0.2
            instance.image_xscale = 0.75
            instance.image_yscale = 0.75
        end,
        [Hunter.Pickup.ENERGY_LARGE] = function()
            instance.sprite_index = sPickupEnergy
            data.amount = 20
            instance.image_speed = 0.2
        end,
        [Hunter.Pickup.MISSILE] = function()
            instance.sprite_index = sPickupMissile
            data.amount = 1
            instance.image_speed = 0.5
            data.circle = Color.RED
        end,
        ["default"] = function()
            instance.sprite_index = sPickupEnergy
            data.amount = 5
            instance.image_speed = 0.5
            instance:destroy()
        end
    })
end

local function grant_pickup(instance, data, actor)
    local pickup_type = data.pickup_type
    switch(pickup_type, {
        [Hunter.Pickup.ENERGY_SMALL] = function()
            if Net.host then
                actor:heal(data.amount)
                instance:sound_play(gm.constants.wUse, 1, (math.random(12, 16) / 10))
            end
        end,
        [Hunter.Pickup.ENERGY_MED] = function()
            if Net.host then
                actor:heal(data.amount)
                instance:sound_play(gm.constants.wUse, 1, (math.random(8, 12) / 10))
            end
        end,
        [Hunter.Pickup.ENERGY_LARGE] = function()
            if Net.host then
                actor:heal(data.amount)
                instance:sound_play(gm.constants.wUse, 1, (math.random(4, 8) / 10))
            end
        end,
        [Hunter.Pickup.MISSILE] = function()
            local missileSkill
            for i = 0, 2 do
                local skill = actor:get_default_skill(i)
                if skill.skill_id == Skill.find("hunterX", "hunter").value then
                    missileSkill = skill
                    break
                end
            end
            if missileSkill then
                missileSkill:add_stock(data.amount, false)
                instance:sound_play(gm.constants.wAmethyst, 0.6, 2)
            end
        end,
        ["default"] = function()
            instance:sound_play(gm.constants.wError, 1, 1)
        end
    })
end

Callback.add(oHunterPickup.on_create, function(instance)
    local data = Instance.get_data(instance)
    data.spawned = false
    data.parent = -4
    data.lifetime = 0
    data.pickup_type = 0
    data.amount = 5
    instance.speed = 5 * math.random()
    data.accel = instance.speed / 20
    instance.direction = math.random(0, 359)
    instance.image_alpha = 0
    instance.image_speed = 0.2
    instance:instance_sync()
end)

Callback.add(oHunterPickup.on_step, function(instance)
    local data = Instance.get_data(instance)
    if not Instance.exists(data.parent) then
        for _, actor in ipairs(Instance.find_all(gm.constants.oP)) do
            data.parent = actor
            if actor.class == hunter.value then break end
        end
    end
    local parent = data.parent
    if not data.spawned then
        instance.speed = math.max(0, instance.speed - data.accel)
        instance.image_alpha = math.min(1, instance.image_alpha + 0.05)
        if instance.speed == 0 and math.floor(instance.image_alpha) == 1 then
            data.spawned = Global._current_frame
            data.lifetime = data.spawned
        end
    else
        if math.fmod(data.spawned, 120) == 0 and data.circle then
            local circle = Instance.create(instance.x, instance.y, gm.constants.oEfCircle)
            circle.depth = instance.depth + 1
            circle.rate = 8
            circle.image_blend = data.circle
        end
        if instance:is_colliding(parent) then
            grant_pickup(instance, data, parent)
            instance:destroy()
            return
        else
            for _, actor in ipairs(instance:get_collisions(gm.constants.oP)) do
                if actor.class == hunter.value then
                    grant_pickup(instance, data, actor)
                    instance:destroy()
                    return
                end
            end
        end
        if data.lifetime + 600 < data.spawned then
            instance.image_alpha = instance.image_alpha - 0.01
            if instance.image_alpha <= 0 then instance:destroy() return end
        end
        data.spawned = data.spawned + 1
    end
end)

Callback.add(Callback.ON_KILL_PROC, function(victim, killer)
    if not ((Options.experimental[3] or Options.experimental[4]) and killer and victim) or killer.class ~= hunter.value then return end
    local count = 1
    local limit = 50
    local htotal = 0
    local mtotal = 0
    local elite = GM.actor_is_elite(victim)
    local boss = GM.actor_is_boss(victim)
    if elite then
        count = count + 2
    end
    if boss then
        count = (count + 3) * 3
    end
    limit = math.min(200, limit * Instance.find(gm.constants.oInit, 1).player_max_chosen)
    while Instance.count(oHunterPickup) < limit do
        local hd = oHunterPickup:create(victim.x, victim.y)
        local pickup_type
        local hp_percent = killer.hp / killer.maxhp
        local skill2 = killer:get_default_skill(Skill.Slot.SECONDARY)
        local m_percent = skill2.stock / skill2.max_stock
        local weights = {}
        local do_edrops = Options.experimental[4] and hp_percent < 1
        local do_mdrops = Options.experimental[3] and m_percent < 1
        if do_edrops then
            weights[Hunter.Pickup.ENERGY_SMALL] = 20 * hp_percent
            weights[Hunter.Pickup.ENERGY_MED] = 30
            weights[Hunter.Pickup.ENERGY_LARGE] = 20 / hp_percent
        end
        if do_mdrops then
            weights[Hunter.Pickup.MISSILE] = 50 / m_percent
        end
        --local table_length = 0
        --for k, v in pairs(weights) do
        --    table_length = table_length + 1
        --end
        --if table_length == 0 then
        --    weights[0] = 1
        --    table_length = 1
        --end
        local total_weight = 0
        for i, weight in pairs(weights) do
            if weight < math.huge then
                total_weight = total_weight + weight
            else
                total_weight = math.huge
                pickup_type = i
                break
            end
        end
        if total_weight ~= math.huge then
            local chance = math_random_float(total_weight)
            local check = 0
            local pickup_selected = false
            if weights[0] then
                check = check + weights[0]
                if chance <= check then
                    pickup_type = i
                    pickup_selected = true
                end
            end
            if not pickup_selected then
                for i, weight in pairs(weights) do
                    if i ~= 0 then
                        check = check + weight
                        if chance <= check then
                            pickup_type = i
                            break
                        end
                    end
                end
            end
        end
        init_pickup(hd, Instance.get_data(hd), pickup_type)
        count = count - 1
        if count <= 0 then
            break
        end
    end
end)

local mstock = {}
Callback.add(Callback.ON_DIRECTOR_POPULATE_SPAWN_ARRAYS, function()
    if not Options.experimental[3] then return end
    for _, actor in ipairs(Instance.find_all(gm.constants.oP)) do
        if actor.class == hunter.value then
            local skill2 = actor:get_default_skill(Skill.Slot.SECONDARY)
            mstock[actor.id] = skill2.stock
        end
    end
end)

Callback.add(Callback.ON_STAGE_START, function()
    if not Options.experimental[3] then return end
    for _, actor in ipairs(Instance.find_all(gm.constants.oP)) do
        if actor.class == hunter.value then
            local skill2 = actor:get_default_skill(Skill.Slot.SECONDARY)
            local id = actor.id
            if mstock[id] then
                skill2.stock = mstock[id]
                mstock[id] = nil
            end
        end
    end
end)

local oGrapplePoint = Object.new("GrapplePoint")
oGrapplePoint.obj_sprite = gm.constants.sLoaderHand
oGrapplePoint.obj_depth = -206

local GrapplePacket = Packet.new("GrapplePacket")
GrapplePacket:set_serializers(
function(buffer, instance)
    buffer:write_int(instance.parent.m_id)
    buffer:write_float(instance.x)
    buffer:write_float(instance.y)
	buffer:write_int(instance.direction)
end,
function(buffer, player)
    local m_id = buffer:read_int()
    local x = buffer:read_float()
    local y = buffer:read_float()
	local dir = buffer:read_int()
    local instance = -4
    local actor = GM.find_object(gm.constants.oP, m_id)
    if Instance.exists(actor) then
        for _, grapple in ipairs(Instance.find_all(oGrapplePoint)) do
            if grapple.parent == actor then
                instance = grapple
                grapple.x = x
                grapple.y = y
                grapple.direction = dir
                break
            end
        end
    end
end)

Callback.add(oGrapplePoint.on_create, function(instance)
    local data = Instance.get_data(instance)
    instance.sprite_index = gm.constants.sNone
    instance.mask_index = gm.constants.sLoaderHand
    data.done = false
    data.lifetime = 0
    data.hittime = -1
    data.failed = false
    data.hit = false
    instance.target = -4
    instance.parent = -4
    data.xo = 0
    data.yo = 0
    instance.speed = 28
    instance.image_speed = 0.5
end)

Callback.add(oGrapplePoint.on_step, function(instance)
    local data = Instance.get_data(instance)
    local actor = instance.parent
    if not instance:actor_is_alive(actor) then
        instance:destroy()
        return
    elseif actor.actor_state_current_id ~= ActorState.find("stateHunterC2Fire").value and actor.actor_state_current_id ~= ActorState.find("stateHunterC2Swing").value then
        instance:destroy()
        return
    end
    if data.failed then
        actor:get_active_skill(Skill.Slot.UTILITY):reset_cooldown()
        instance:destroy()
        return
    end
    actor:get_active_skill(Skill.Slot.UTILITY):freeze_cooldown()
    if instance:is_colliding(gm.constants.pPickup) then
        for _, pickup in ipairs(instance:get_collisions(gm.constants.pPickup)) do
            local is_equipment = pickup:__lf_pPickup_step_get_equipment_id() ~= -1
            if pickup.spawned then
                if Net.client and (not is_equipment) then
                    pickup.force_pickup = actor.m_id
                elseif pickup:alarm_get(0) == -1 then
                    local x = actor.x
                    local y = actor.y
                    actor.x = pickup.x
                    actor.y = pickup.y
                    pickup:event_perform(gm.constants.ev_step, 0)
                    actor.x = x
                    actor.y = y
                end
            end
        end
    end
    if instance:is_colliding(gm.constants.pClientPickup) then
        for _, pickup in ipairs(instance:get_collisions(gm.constants.pClientPickup)) do
            if actor:is_authority() then
                pickup.x = actor.x
                pickup.y = actor.y
            end
        end
    end
    local _pickup = Instance.nearest(instance.x, instance.y, oHunterPickup)
    local pData = {}
    if _pickup.value then
        pData = Instance.get_data(_pickup)
    end
    while _pickup.value do
        if Math.distance(instance.x, instance.y, _pickup.x, _pickup.y) <= 26 and pData.spawned then
            grant_pickup(_pickup, pData, actor)
            _pickup:destroy()
            _pickup = Instance.nearest(instance.x, instance.y, oHunterPickup)
        else
            break
        end
    end
    if not data.done then
        if instance:is_colliding(gm.constants.pBlock, instance.x, instance.y) or instance:is_colliding(gm.constants.pBlock, instance.x, instance.y - 3) or instance:is_colliding(gm.constants.pBlock, instance.x, instance.y + 3) then
            data.done = true
            instance.target = -4
        else
            local ti = instance:instance_place(instance.x, instance.y, gm.constants.pEnemy)
            for i = 1, 4 do
                if ti ~= -4 then
                    break
                end
                ti = instance:instance_place(instance.x, instance.y, grappleables[i])
            end
            if ti ~= -4 then
                data.done = true
                data.hit = true
                instance.target = ti
                data.xo = instance.target.x - instance.x
                data.yo = instance.target.y - instance.y
            end
        end
        if data.done then
            instance.speed = 0
            data.hittime = Global._current_frame
            if actor:is_authority() then
                for i=0, actor:buff_count(Buff.find("shadowClone", "ror")) do
                    local attack = actor:fire_explosion(instance.x, instance.y, 56, 40, hunterC2.damage)
                    attack.attack_info.climb = i * 8
                end
            end
            if Net.online and actor:is_authority() then
                GrapplePacket:send_to_all(instance)
            end
        end
    else
        instance.image_speed = 0
        instance.image_index = 1
        instance.speed = 0
        if Instance.exists(instance.target) then
            instance.x = instance.target.x - data.xo
            instance.y = instance.target.y - data.yo
            local enemy = instance:attack_collision_resolve(instance.target)
            if instance:object_is(enemy, gm.constants.pActor) and enemy.team ~= actor.team then
                if enemy.elite_type == Elite.find("overloading", "ror").value and math.fmod(Global._current_frame - data.hittime, 15) == 0 then
                    local enemyshock = Object.find("ChainLightning", "ror"):create(actor.x, actor.y)
                    enemyshock.parent = enemy
                    enemyshock.team = enemy.team
                    enemyshock.damage = (actor.maxhp_base + ((actor.level - 1) * actor.maxhp_level)) / 40
                    enemyshock.range = 100
                    local frnlyshock = Object.find("ChainLightning", "ror"):create(instance.x, instance.y)
                    frnlyshock.parent = actor
                    frnlyshock.team = actor.team
                    frnlyshock.damage = ((enemy.maxhp / 10) + ((actor.damage / (actor.damage_base + ((actor.level - 1) * actor.damage_level))) - 1)) / 2
                    frnlyshock.range = math.max(100, (gm.sprite_get_width(enemy.sprite_index) / 2) + 25)
                end
            --Instance.get_data(actor).incur_cooldown = true
            end
        elseif data.hit then
            instance:destroy()
            return
        end
    end
    if data.lifetime >= 60 and instance.speed > 0 then
        data.failed = true
    end
    data.lifetime = data.lifetime + 1
end)

local function _mod_draw_lightning(xx, yy, xdes, ydes, deviance, spread, blend, alpha)
    local graphics = Global.__pref_graphics_quality
    if graphics < 2 then return end
    alpha = alpha or gm.draw_get_alpha()
    local tnum = math.floor((Math.distance(xx, yy, xdes, ydes) -10) / 60)
    local tlen = Math.distance(xx, yy, xdes, ydes) / (tnum + 2)
    for qq = 0, tnum do
        local xo = gm.lengthdir_x(tlen, (Math.direction(xx, yy, xdes, ydes) - deviance) + (spread * math.random()))
        local yo = gm.lengthdir_y(tlen, (Math.direction(xx, yy, xdes, ydes) - deviance) + (spread * math.random()))
        if graphics >= 3 then
            gm.draw_set_alpha(alpha - 0.4)
            gm.draw_line_width_color(xx, yy, xx + xo, yy + yo, 6, blend, blend)
            gm.draw_set_alpha(alpha)
        end
        gm.draw_line_width_color(xx, yy, xx + xo, yy + yo, 1, Color.WHITE, Color.WHITE)
        xx = xx + xo
        yy = yy + yo
    end
    if graphics >= 3 then
        gm.draw_set_alpha(alpha - 0.4)
        gm.draw_line_width_color(xx, yy, xdes, ydes, 6, blend, blend)
        gm.draw_set_alpha(alpha)
    end
    gm.draw_line_width_color(xx, yy, xdes, ydes, 1, Color.WHITE, Color.WHITE)
end

Callback.add(oGrapplePoint.on_draw, function(instance)
    local colour, alpha
    if Instance.exists(instance.parent) then
        colour = gm.draw_get_colour()
        alpha = gm.draw_get_alpha()
        gm.draw_set_colour(hunter_lblue)
        local xx = instance.x
        local yy = instance.y
        local xdes = instance.parent.ghost_x - (3 * instance.parent.image_xscale)
        local ydes = instance.parent.ghost_y - 8
        local len = Math.distance(xx, yy, xdes, ydes)
        local spread_clamper = 6 + (len / 256)
        for i = 0, 3 do
            _mod_draw_lightning(xx, yy, xdes, ydes, 30 / spread_clamper, 60 / spread_clamper, hunter_lblue, 0.7)
        end
        gm.draw_set_alpha(0.4)
        gm.draw_line(xx, yy, xdes, ydes)
        gm.draw_circle(xx, yy, 4 + (2 * math.random()), 0)
        gm.draw_set_colour(Color.WHITE)
        gm.draw_set_alpha(alpha)
        gm.draw_circle(xx, yy, 2 + (2 * math.random()), 0)
        gm.draw_set_colour(colour)
    end
end)

local function hunter_bomb_boost(self)
    local alignx = self.x + 4
    for _, actor in ipairs(Instance.find_all(gm.constants.oP)) do
        if Math.distance(self.x, self.y, actor.x, actor.y + 11) <= 22 then
            local data = Instance.get_data(actor)
            if data.spider then
                hunter_set_spider(actor, data, false)
            end
            if alignx ~= actor.x then
                actor.pHspeed = actor.pHspeed + 2.8 * Math.sign(actor.x - alignx)
            end
            actor.pVspeed = -8
        end
    end
end

local oHunterBomb = Object.new("HunterBomb")
oHunterBomb:set_sprite(sHunterBomb)
oHunterBomb:set_depth(-501)
Callback.add(oHunterBomb.on_step, function(instance)
    local data = Instance.get_data(instance)
    local actor = data.parent
    -- Fuse
    if data.lifetime >= 30 then
        if data.fired == 0 then
            hunter_bomb_boost(instance)
            if actor:is_authority() then
                local attack = actor:fire_explosion(instance.x, instance.y, 64, 64, data.damage_coefficient, gm.constants.sEfMissileExplosion, spr_none)
                attack.attack_info.climb = data.shadowclimb * 8
            end
            if actor:item_count(Item.find("brilliantBehemoth", "ror")) == 0 then
                --to make sure it doesn't play the sound twice
                instance:sound_play(gm.constants.wExplosiveShot, 0.8, 1)
            end
            instance.image_alpha = 0
            --return stocks to the user after exploding
            local bombskill
            for i = 0, 2 do
                local skill = actor:get_active_skill(i)
                if skill.skill_id == hunterVZ.value then
                    bombskill = skill
                    break
                end
            end
            if bombskill and data.shadowclimb < 1 then
                bombskill:add_stock(1)
            end
            data.fired = 1
        end
    end
    if data.lifetime >= 32 then
        instance:destroy()
        return
    end
    data.lifetime = data.lifetime + 1
end)

local oHunterCrossBomb = Object.new("HunterCrossBomb")
oHunterCrossBomb:set_sprite(sHunterBomb)
oHunterCrossBomb:set_depth(-501)
Callback.add(oHunterCrossBomb.on_create, function(instance)
    local data = Instance.get_data(instance)
    instance.image_blend = Color.from_rgb(8, 253, 142)
    data.parent = -4
    data.shadowclimb = 0
    data.fired = 0
    data.damage_coefficient = 3
    data.lifetime = 0
    data.bombs = 3
    data.direction_radians = 0
end)

Callback.add(oHunterCrossBomb.on_step, function(instance)
    local data = Instance.get_data(instance)
    local actor = data.parent
    -- Fuse
    if data.lifetime >= 30 then
        --bomb jumping
        hunter_bomb_boost(instance)
        if data.fired == 0 then
            if actor:is_authority() then
                local attack = actor:fire_explosion(instance.x, instance.y, 64, 64, data.damage_coefficient, gm.constants.sEfMissileExplosion, spr_none)
                attack.attack_info.climb = data.shadowclimb * 8
            end
            if actor:item_count(Item.find("brilliantBehemoth", "ror")) == 0 then
                --to make sure it doesn't play the sound twice
                instance:sound_play(gm.constants.wExplosiveShot, 0.8, 1)
            end
            local spawn_offset = 40
            if data.bombs > 0 then
                for i = 0, 3 do
                    local theta = data.bombs == 3 and (math.pi / 2) * i or data.direction_radians
                    local x = (spawn_offset * math.cos(theta)) + instance.x
                    local y = (spawn_offset * math.sin(theta)) + instance.y
                    local crossbomb = oHunterCrossBomb:create(x, y)
                    local crossbomb_data = Instance.get_data(crossbomb)
                    crossbomb_data.parent = actor
                    crossbomb_data.shadowclimb = data.shadowclimb
                    crossbomb_data.damage_coefficient = data.damage_coefficient
                    crossbomb_data.lifetime = 25
                    crossbomb_data.bombs = data.bombs - 1
                    crossbomb_data.direction_radians = theta
                    if data.bombs ~= 3 then break end
                end
            end
            instance.image_alpha = 0
            data.fired = 1
        end
    end
    if data.lifetime >= 32 then
        instance:destroy()
        return
    end
    data.lifetime = data.lifetime + 1
end)

local oHunterPowerBomb = Object.new("HunterPowerBomb")
oHunterPowerBomb:set_sprite(sHunterPowerBomb)
oHunterPowerBomb:set_depth(-501)

local oHunterPowerBombExplode = Object.new("HunterPowerBombExplode")
oHunterPowerBombExplode.obj_sprite = sHunterPowerBombExplode
oHunterPowerBombExplode.obj_depth = -501
Callback.add(oHunterPowerBomb.on_step, function(instance)
    local data = Instance.get_data(instance)
    -- Fuse
    if data.lifetime >= 70 then
        if data.fired == 0 then
            hunter_bomb_boost(instance)
            local powerbombex = oHunterPowerBombExplode:create(instance.x + 4, instance.y + 4)
            powerbombex.image_xscale = 0
            powerbombex.image_yscale = 0
            powerbombex.image_alpha = 0.8
            powerbombex.image_speed = 0.25
            local powerbombex_data = Instance.get_data(powerbombex)
            powerbombex_data.lifetime = 0
            powerbombex_data.shadowclimb = data.shadowclimb
            powerbombex_data.parent = data.parent
            local damage = data.damage_coefficient
            powerbombex_data.damage_coefficient = damage
            powerbombex_data.fired = 0
            instance.image_alpha = 0
            data.fired = 1
        end
    end
    if data.lifetime >= 72 then
        instance:destroy()
        return
    end
    data.lifetime = data.lifetime + 1
end)
--i have a custom object to handle the slowly expanding explosion
Callback.add(oHunterPowerBombExplode.on_step, function(instance)
    local data = Instance.get_data(instance)
    local actor_collisions, _ = instance:get_collisions(gm.constants.pActorCollisionBase)
    if instance.image_xscale < 1 then
        instance.image_xscale = instance.image_xscale + 0.02
        instance.image_yscale = instance.image_yscale + 0.02
        if instance.image_index >= 4 then
            instance.image_index = 3
        end
        if math.fmod(data.lifetime, 5) == 0 then
            if data.parent:is_authority() then
                local attack = data.parent:fire_explosion(instance.x, instance.y,  1366 * instance.image_xscale, 768 * instance.image_yscale, 0, spr_none, spr_none)
                attack.attack_info.climb = data.shadowclimb * 8
            end
            for _, other_actor in ipairs(actor_collisions) do
                if data.parent:attack_collision_canhit(other_actor) then
                    if other_actor.x == instance.x then
                        local damage_direction = 0
                    else
                        local damage_direction = GM.darccos(Math.sign(other_actor.x - instance.x))
                    end
                    if data.parent:is_authority() then
                        local attack = data.parent:fire_direct(other_actor, data.damage_coefficient / 10, damage_direction, other_actor.x, other_actor.y, spr_none)
                        attack.attack_info.climb = data.shadowclimb * 8
                    end
                end
            end
        end
    else
        if data.fired == 0 then
            for _, other_actor in ipairs(actor_collisions) do
                if data.parent:attack_collision_canhit(other_actor) then
                    if other_actor.x == instance.x then
                        local damage_direction = 0
                    else
                        local damage_direction = GM.darccos(Math.sign(other_actor.x - instance.x))
                    end
                    if data.parent:is_authority() then
                        local attack = data.parent:fire_direct(other_actor, data.damage_coefficient / 10, damage_direction, other_actor.x, other_actor.y, spr_none)
                        attack.attack_info.climb = data.shadowclimb * 8
                    end
                end
            end
            data.fired = 1
        end
        instance.image_alpha = instance.image_alpha - 0.025
        if instance.image_index >= 7 then
            instance.image_index = 7
        end
    end
    if instance.image_alpha <= 0 then
        instance:destroy()
        return
    end
    data.lifetime = data.lifetime + 1
end)

hunterV.upgrade_skill = hunterVBoosted.value
-- Set the animations for each skill
hunterZ.animation = sprites.walk
hunterX.animation = sprites.walk
hunterC.animation = sHunterFlashShift
hunterC2.animation = sprites.walk
hunterV.animation = sprites.jump
hunterVBoosted.animation = sprites.jump
hunterVZ.animation = sHunterMorph
hunterVX.animation = sHunterMorph
hunterVC.animation = sHunterMorph

-- Set the icons for each skill, specifying the icon spritesheet and the specific subimage
hunterZ.sprite = sHunterSkills
hunterZ.subimage = 0
hunterX.sprite = sHunterSkills
hunterX.subimage = 1
hunterC.sprite = sHunterSkills
hunterC.subimage = 2
hunterC2.sprite = gm.constants.sLoaderSkills
hunterC2.subimage = 2
hunterV.sprite = sHunterSkills
hunterV.subimage = 3
hunterVBoosted.sprite = sHunterSkills
hunterVBoosted.subimage = 4
hunterVZ.sprite = sHunterSkills
hunterVZ.subimage = 5
hunterVX.sprite = sHunterSkills
hunterVX.subimage = 6
hunterVX_CB.sprite = sHunterSkills
hunterVX_CB.subimage = 8
hunterVX_PB.sprite = sHunterSkills
hunterVX_PB.subimage = 9
hunterVC.sprite = sHunterSkills
hunterVC.subimage = 7
hunterLockedSkill.sprite = sHunterSkills
hunterLockedSkill.subimage = 10

-- Set the damage coefficient and cooldown for each skill. A damage coefficient of 100% is equal
-- to 1.0, 150% to 1.5, 200% to 2.0, and so on. Cooldowns are specified in frames, so multiply by
-- 60 to turn that into actual seconds.
hunterZ.damage = 1.2
hunterZ.cooldown = 0
hunterZ.require_key_press = true
hunterZ.use_delay = 5
hunterX.damage = 4.0
hunterX.cooldown = 120
if Options.experimental[3] then
    hunterX.max_stock = 30
    hunterX.auto_restock = false
else
    hunterX.max_stock = 5
    hunterX.auto_restock = true
end
hunterX.start_with_stock = true
hunterC.damage = 0
hunterC.cooldown = 240
hunterC.max_stock = 2
hunterC.start_with_stock = true
hunterC.is_utility = true
hunterC2.damage = 2
hunterC2.cooldown = 180
hunterC2.require_key_press = true
hunterC2.is_utility = true
hunterC2.disable_aim_stall = true
hunterV.cooldown = 30
hunterV.is_utility = true
hunterVZ.damage = 1.5
hunterVZ.cooldown = 0
hunterVZ.is_primary = true
hunterVZ.max_stock = 3
hunterVZ.start_with_stock = true
hunterVZ.auto_restock = false
hunterVZ.require_key_press = true
hunterVX.damage = 1.5
hunterVX.cooldown = 45
hunterVX_CB.damage = 1.5
hunterVX_CB.is_primary = true
hunterVX_CB.require_key_press = true
hunterVX_PB.damage = 30
hunterVX_PB.cooldown = 900
hunterVX_PB.is_primary = false
hunterVX_PB.require_key_press = true
hunterVC.damage = 1
hunterVC.cooldown = 300
hunterVC.start_with_stock = true
hunterVC.is_utility = true
hunterVBoosted.cooldown = 30

-- actor states
local stateHunterZ = ActorState.new(hunterZ.identifier)
local stateHunterX = ActorState.new(hunterX.identifier)
local stateHunterC = ActorState.new(hunterC.identifier)
stateHunterC.activity_flags = ActorState.ActivityFlag.ALLOW_ROPE_CANCEL
local stateHunterC2Fire = ActorState.new("stateHunterC2Fire")
local stateHunterC2Swing = ActorState.new("stateHunterC2Swing")
local stateHunterV = ActorState.new(hunterV.identifier)

-- Register callbacks that switch states when skills are activated
Callback.add(hunterZ.on_activate, function(actor, skill, slot)
    actor:set_state(stateHunterZ)
end)

Callback.add(hunterX.on_activate, function(actor, skill, slot)
    actor:set_state(stateHunterX)
end)
--Callback.add(hunterX.on_step, function(actor, skill)
--    local data = Instance.get_data(actor)
--end)

Callback.add(hunterC.on_activate, function(actor, skill, slot)
    actor:set_state(stateHunterC)
end)

Callback.add(hunterC2.on_activate, function(actor, skill, slot)
    actor:set_state(stateHunterC2Fire)
end)

Callback.add(hunterV.on_activate, function(actor, skill, slot)
    Instance.get_data(actor).scepter = false
    actor:set_state(stateHunterV)
end)

local function morph_can_activate(actor, skill, slot)
    if Instance.get_data(actor).morph then
        return not actor:is_colliding(gm.constants.pBlock, actor.x, actor.y - 11) and actor:skill_can_activate_default(actor, skill) or 0
    end
end

local function morph_skill_step(actor, skill, slot)
    if not Instance.get_data(actor).morph then return end
    if actor:item_count(hijump) == 0 then
        actor.moveUp = 0
        actor.moveUp_buffered = 0
    end
end

Callback.add(hunterV.on_can_activate, morph_can_activate)

Callback.add(hunterV.on_step, morph_skill_step)

Callback.add(hunterVBoosted.on_activate, function(actor, skill, slot)
    Instance.get_data(actor).scepter = true
    actor:set_state(stateHunterV)
end)

Callback.add(hunterVBoosted.on_can_activate, morph_can_activate)

Callback.add(hunterVBoosted.on_step, morph_skill_step)

local function actor_script_attached(actor, _type, name)
    local array = actor.component_scripts[_type + 1]
    for _, actor_script in ipairs(array) do
        if actor_script.name == name then
            return true
        end
    end
    return false
end

Callback.add(hunterVZ.on_activate, function(actor, skill, slot)
    actor:sound_play(gm.constants.wPlayer_TakeDamage, 0.75, 1.5)
    local buff_shadow_clone = Buff.find("shadowClone", "ror")
    for i=0, actor:buff_count(buff_shadow_clone) do
        local bomb = oHunterBomb:create(actor.x - 4, actor.y + 3)
        local bomb_data = Instance.get_data(bomb)
        bomb_data.lifetime = 0
        bomb_data.shadowclimb = i
        bomb_data.parent = actor
        local damage = actor:skill_get_damage(hunterV)
        bomb_data.damage_coefficient = damage
        bomb_data.fired = 0
    end
end)

Callback.add(hunterVZ.on_can_activate, function(actor, skill, slot)
    local data = Instance.get_data(actor)
    return actor:alarm_get(7) == -1 and not data.hunterVX_active or 0
end)

Callback.add(hunterVX.on_activate, function(actor, skill, slot)
    local data = Instance.get_data(actor)
    data.crosscharge = 1
    data.hunterVX_active = true
    actor:add_skill_override(Skill.Slot.PRIMARY, hunterVX_CB, 1)
    if actor:is_authority() then
        data.crosscharge_sound = actor:sound_play(gm.constants.wCutsceneAlarm, 0.2, 0.97)
    end
end)

Callback.add(hunterVX.on_can_activate, function(actor, skill, slot)
    return actor:alarm_get(7) == -1 or 0
end)

Callback.add(hunterVX_PB.on_activate, function(actor, skill, slot)
    actor:sound_play(gm.constants.wBossLaser1Fire, 0.8, 1)
    local buff_shadow_clone = Buff.find("shadowClone", "ror")
    for i=0, actor:buff_count(buff_shadow_clone) do
        local powerbomb = Object.find("HunterPowerBomb", "hunter"):create(actor.x - 4, actor.y + 3)
        local powerbomb_data = Instance.get_data(powerbomb)
        powerbomb_data.lifetime = 0
        powerbomb_data.shadowclimb = i
        powerbomb_data.parent = actor
        local damage = actor:skill_get_damage(hunterVX_PB)
        powerbomb_data.damage_coefficient = damage
        powerbomb_data.fired = 0
    end
end)

Callback.add(hunterVX_CB.on_can_activate, function(actor, skill, slot)
    return 0
end)

Callback.add(hunterVX_PB.on_can_activate, function(actor, skill, slot)
    return actor:alarm_get(7) == -1 or 0
end)

local boostcancel = {
    [-1] = "moveRight",
    [1] = "moveLeft"
}

Callback.add(hunterVC.on_activate, function(actor, skill, slot)
    local data = Instance.get_data(actor)
    data.hit = {}
    data.boost_charge = 1
    data.boost_length = 0
    if actor:is_authority() then
        data.charge_sound = actor:sound_play(snd_chargeloop, 1, 1)
        actor:_mod_sound_gain(data.charge_sound, 0, 0)
        actor:_mod_sound_gain(data.charge_sound, 1, 1000000)
    else
        data.charge_sound = -1
    end
    actor:actor_effectdisplay_attach(actor, EffectDisplay_hunter_boost_charge)
    actor.activity = 3
	actor:actor_script_attach(actor.value, 0, actor_script_names[1], Script.bind(function()
        if Util.bool(actor.c_skill) or not actor:is_authority() then
            data.boost_charge = math.min(50, data.boost_charge + 1)
            skill:freeze_cooldown()
        else
            data.boost_direction = actor.image_xscale
            actor:_mod_sound_stop(data.charge_sound)
            actor:sound_play(gm.constants.wBoss1Death, 0.75, 2.5)
            actor:actor_script_remove(actor.value, 0, actor_script_names[1])
            actor:actor_script_attach(actor.value, 0, actor_script_names[2], Script.bind(function()
                actor.pHspeed = (4 * actor.pHmax * data.boost_direction)
                data.boost_length = data.boost_length + 1
                local trail = Instance.create(actor.x, actor.y + 6, gm.constants.oEfTrail)
                trail.sprite_index = gm.constants.sEfMissileTrail
                trail.image_index = 0
                trail.image_speed = 8 / 9
                --trail.image_xscale = data.boost_direction
                trail.image_angle = Vector(actor.pHspeed, actor.pVspeed).direction
                trail.image_alpha = actor.image_alpha - 0.25
                trail.image_blend = hunter_lblue
                trail.depth = actor.depth + 1
                actor[boostcancel[-data.boost_direction]] = 0
                for _, other_actor in ipairs(actor:get_collisions(gm.constants.pActorCollisionBase)) do
                    if actor:attack_collision_canhit(other_actor) and not Util.table_has(data.hit, other_actor) then
                        for i = 0, actor:buff_count(Buff.find("shadowClone", "ror")) do
                            local attack = actor:fire_direct(other_actor, actor:skill_get_damage(skill.skill_id), math.acos(data.boost_direction) * Math.RAD2DEG, actor.x, actor.y)
                            attack.attack_info.climb = i * 8 * 1.35
                        end
                        table.insert(data.hit, other_actor)
                    end
                end
                if data.boost_length > 10 + data.boost_charge or Util.bool(actor[boostcancel[data.boost_direction]]) then
                    actor:actor_effectdisplay_remove(actor, EffectDisplay_hunter_boost_charge)
                    actor:actor_script_remove(actor.value, 0, actor_script_names[2])
                    actor.activity = 0
                end
            end).value)
        end
	end).value)
end)

Callback.add(hunterVC.on_can_activate, function(actor, skill, slot)
    for i, name in ipairs(actor_script_names) do
        if actor_script_attached(actor, 0, name) then
            return 0
        end
    end
    return actor:alarm_get(7) == -1 or 0
end)

Callback.add(hunterLockedSkill.on_can_activate, function(actor, skill, slot)
    return 0
end)

-- Executed when stateHunterZ is entered
Callback.add(stateHunterZ.on_enter, function(actor, data_table)
    actor:skill_util_strafe_init()
    actor:skill_util_strafe_turn_init()
    local data = Instance.get_data(actor)
    local played_sounds = {
        snd_charge = 0
    }
    --if actor:is_authority() then
        actor.image_index2 = 0 -- Make sure our animation starts on its first frame
        -- index2 is needed for strafe sprites to work. From here we can setup custom data that we might want to refer back to in on_step
        -- Our flag to prevent firing more than once per attack
        data.fired = 0
        data.charge = 0--how long we've been charging, this will scale with attack speed
        data.beamcharged = 0--if the beam is fully charged or not
        data.released = 0--a variable to stop you from staying in the state if you release-and-press before the state ends
        data.wannacharge = 0--how long you've held the button to start charging. this is essentially a "charge delay" and will not scale with speed
        for i in pairs(played_sounds) do
            played_sounds[i] = 0
        end
        data.sound_has_played = played_sounds
    --end
    data.lifetime = 0
end)

-- Executed every game tick during this state
Callback.add(stateHunterZ.on_step, function(actor, data_table)
    actor.sprite_index2 = sHunterShoot1Half
    -- index2 is needed for strafe sprites to work
    actor:skill_util_strafe_update(0.25 * actor.attack_speed, 1.0) -- 0.25 means 4 ticks per frame at base attack speed
    actor:skill_util_step_strafe_sprites()
    actor:skill_util_strafe_turn_update()
    local data = Instance.get_data(actor)
    local release = false
    if Util.bool(actor.is_local) then
        release = not GM.SO.control(actor, nil, "skill1", 0)
    elseif not actor:is_authority() then
        release = Util.bool(actor.activity_var2)
    end--i took some code from nemmando, this gets referenced later
    local damage = actor:skill_get_damage(hunterZ)
    local direction = GM.cos(GM.degtorad(actor:skill_util_facing_direction()))
    local buff_shadow_clone = Buff.find("shadowClone", "ror")
    local spawn_offset = 5 * direction
    local doproc = true--i stick this into the "can_proc" arg for fire_direct
    data.shots = 1
    if data.spazer > 0 then
        data.shots = 3
    end
    if data.ice > 0 then
        damage = damage * 1.25
    end
    if data.wave > 0 then
        damage = damage * 1.25
    end
    if actor.local_aim_dir ~= 0 then
        actor.image_xscale = actor.local_aim_dir
        actor.image_xscale2 = actor.local_aim_dir
    end
    --if actor:is_authority() then
        if actor.image_index2 >= 0 and data.fired == 0 then--fire an uncharged beam as soon as the skill starts, it's just how i want the attack to work
            data.fired = 1
            if actor:skill_util_update_heaven_cracker(actor, damage) then
                doproc = false
            end
                for i=0, actor:buff_count(buff_shadow_clone) do
                    fireBeam(data, actor, spawn_offset, direction, damage, doproc, i)
                end
            actor:sound_play(gm.constants.wGuardDeathOLD, 0.4, 2 + math.random() * 0.1)
        end
        if not release and data.released == 0 then--as long as you hold the button down
            data.wannacharge = data.wannacharge + 1
            if actor.image_index2 > 0 then
                actor.image_index2 = 0--freeze you at the first image index
            end
            if data.wannacharge >= 10 then--the charge delay is 10 frames
                if data.charge < 50 then--the charge windup is 50 frames at base attack speed
                    data.charge = data.charge + 1 + ((actor.attack_speed - 1) * 2.5)
                    if data.sound_has_played["snd_charge"] == 0 then--play a sound and stop it from playing every frame. it's a table because i was planning on adding more
                        local chargeinitsfx = actor:sound_play(gm.constants.wLoader_BulletPunch_Start, 1, math.max(0, 1 + ((actor.attack_speed - 1) * 2) - 0.24))
                        data.sound_has_played["snd_charge"] = 1
                    end
                else--once you finish the 50 frame windup
                    if data.beamcharged == 0 then
                        data.beamcharged = 1
                        actor:sound_play(gm.constants.wSpiderSpawn, 1, 0.9)
                        actor:sound_play(gm.constants.wSpiderHit, 1, 0.9)
                        if actor:is_authority() then
                            local chargeloopsfx = GM.sound_loop(snd_chargeloop, 1)
                        end
                        local sparks = Instance.create(actor.x + spawn_offset + direction * 5, actor.y - 6, gm.constants.oEfSparks)
                        sparks.sprite_index = gm.constants.sSparks18
                        sparks.depth = actor.depth - 2
                        sparks.image_blend = Color.YELLOW
                    end
                    if data.beamcharged == 1 then--this should probably just say else, i want you to flash while charging
                        if math.fmod(data.wannacharge, 6) == 0 then
                            local chargeflash = Instance.create(actor.x, actor.y, gm.constants.oEfFlash)
		                    chargeflash.parent = actor
		                    chargeflash.rate = 1 / 6
		                    chargeflash.image_alpha = 0.5
                        end
                    end
                    for _, pickup in ipairs(Instance.find_all(oHunterPickup)) do
                        local pData = Instance.get_data(pickup)
                        if pData.spawned then
                            local dist = Math.distance(pickup.x, pickup.y, actor.x, actor.y)
                            local maxdist = 300
                            local dir = Math.direction(pickup.x, pickup.y, actor.x, actor.y)
                            local vector = Vector.RIGHT
                            vector.direction = dir
                            if dist <= maxdist then
                                pickup.x = pickup.x + vector.x * math.min(3, 1 + ((maxdist - dist) / maxdist) * 4)
                                pickup.y = pickup.y + vector.y * math.min(3, 1 + ((maxdist - dist) / maxdist) * 4)
                            end
                        end
                    end
                end
            end
        else
            if actor:is_authority() then--this is where the nemmando code goes into play, this is some packet stuff to try to sync the held-down charge
                if Net.host then
                    GM.server_message_send(0, 43, actor:get_object_index_self(), actor.m_id, 1, Math.sign(actor.image_xscale))
                else
                    GM.client_message_send(43, 1, Math.sign(actor.image_xscale))
                end
            end
            if actor.image_index2 >= 0 and data.fired == 1 and data.wannacharge >= 10 then
                data.fired = 2--since i'm firing a second beam
                if data.beamcharged == 1 then
                    damage = damage * 5
                end
                if actor:skill_util_update_heaven_cracker(actor, damage) then
                    doproc = false
                end
                    for i=0, actor:buff_count(buff_shadow_clone) do 
                        fireBeam(data, actor, spawn_offset, direction, damage, doproc, i)
                    end
                actor:sound_play(gm.constants.wGuardDeathOLD, 0.4, 1.5 + math.random() * 0.1)
                data.released = 1
                if actor:is_authority() and GM._mod_sound_isPlaying(snd_chargeloop) then
                    GM._mod_sound_stop(snd_chargeloop)
                end
            end
            if data.wannacharge < 10 then--if you let go of the button quickly because you didn't "wanna charge"
                data.released = 1
            end
        end
    --end


    -- A convenience function that exits this state automatically once the animation ends
    actor:skill_util_exit_state_on_anim_end()
end)

Callback.add(stateHunterZ.on_exit, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor:skill_util_strafe_exit()
    data.lifetime = 0
    --if actor:is_authority() and GM._mod_sound_isPlaying(snd_chargeloop) then
    --    GM._mod_sound_stop(snd_chargeloop)
    --end
end)

-- Executed when stateHunterX is entered
Callback.add(stateHunterX.on_enter, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor:skill_util_strafe_init()
    actor:skill_util_strafe_turn_init()
    actor.image_index2 = 0 -- Make sure our animation starts on its first frame
    -- index2 is needed for strafe sprites to work. From here we can setup custom data that we might want to refer back to in on_step
    -- Our flag to prevent firing more than once per attack
    data.fired = 0

end)

-- Executed every game tick during this state
Callback.add(stateHunterX.on_step, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor.sprite_index2 = sHunterShoot1Half
    -- index2 is needed for strafe sprites to work    
    actor:skill_util_strafe_update(0.25 * actor.attack_speed, 1.0) -- 0.25 means 4 ticks per frame at base attack speed
    actor:skill_util_step_strafe_sprites()
    actor:skill_util_strafe_turn_update()
    if actor.image_index2 >= 0 and data.fired == 0 then
        data.fired = 1

        local direction = Math.dcos(actor:skill_util_facing_direction())
        local spawn_offset = 16 * direction
        local damage = actor:skill_get_damage(hunterX)
        local buff_shadow_clone = Buff.find("shadowClone", "ror")
        for i=0, actor:buff_count(buff_shadow_clone) do
            fireMissile(actor, spawn_offset, direction, damage, true, i)
        end
        actor:sound_play(gm.constants.wMissileLaunch, 1, 0.8 + math.random() * 0.2)
    end


    -- A convenience function that exits this state automatically once the animation ends
    actor:skill_util_exit_state_on_anim_end()
end)

Callback.add(stateHunterX.on_exit, function(actor, data_table)
    actor:skill_util_strafe_exit()
end)

-- Executed when stateHunterC is entered
Callback.add(stateHunterC.on_enter, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor.image_index = 0 -- Make sure our animation starts on its first frame
    -- From here we can setup custom data that we might want to refer back to in on_step
    actor:sound_play(gm.constants.wHuntressShoot3, 1, 0.8 + math.random() * 0.2)
    data.shiftedfrom = actor.y
    local circle = Instance.create(actor.x, actor.y, gm.constants.oEfCircle)
    circle.parent = actor
    circle.radius = 20
    circle.image_blend = hunter_lblue
    if Util.bool(actor.moveLeft) then
        data.direction = -1
    elseif Util.bool(actor.moveRight) then
        data.direction = 1
    else
        data.direction = GM.cos(GM.degtorad(actor:skill_util_facing_direction()))
    end
    if data.direction ~= GM.cos(GM.degtorad(actor:skill_util_facing_direction())) then
        actor.image_xscale = -actor.image_xscale
    end
end)

-- Executed every game tick during this state
Callback.add(stateHunterC.on_step, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor:skill_util_fix_hspeed()
    -- Set the animation and animation speed. This speed will automatically have the survivor's 
    -- attack speed bonuses applied (e.g. from Soldier's Syringe)
    local animation = actor:actor_get_skill_animation(hunterC)
    local animation_speed = 0.25
    -- We don't want attack speed to speed up the dodge itself, because that could end up
    -- reducing the dodge window, so we undo its benefit ahead of time
    if actor.attack_speed > 0 then
        animation_speed = animation_speed / actor.attack_speed
    end
    actor:actor_animation_set(animation, animation_speed)
    local direction = data.direction
    local buff_shadow_clone = Buff.find("shadowClone", "ror")
    if actor.invincible <= 3 then 
        actor.invincible = 3
    end
    actor.pHspeed = direction * actor.pHmax * 6 * (math.min(actor.attack_speed, 3))
    actor.pVspeed = 0
    actor.y = data.shiftedfrom
    local trail = Instance.create(actor.x, actor.y, gm.constants.oEfTrail)
    trail.sprite_index = sHunterFlashShift
    trail.image_index = actor.image_index - 1
    trail.image_xscale = direction
    trail.image_alpha = actor.image_alpha - 0.25
    trail.depth = actor.depth + 1
    
    -- A convenience function that exits this state automatically once the animation ends
    actor:skill_util_exit_state_on_anim_end()
end)

Callback.add(stateHunterC.on_exit, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor.pHspeed = 0
    data.direction = nil
end)

-- Executed when stateHunterC is entered
Callback.add(stateHunterC2Fire.on_enter, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor:actor_animation_set(actor:actor_get_skill_animation(hunterC2), 0, false)
    actor.image_index = 3 -- Make sure our animation starts on its first frame
    -- From here we can setup custom data that we might want to refer back to in on_step
    data.grapple_point = -4
    data.fired = 0
    data.sHspeed = actor.pHspeed
    data.sVspeed = actor.pVspeed
    actor.pVspeed = 0
    actor.pHspeed = 0
    actor.activity_type = 8
end)

-- Executed every game tick during this state
Callback.add(stateHunterC2Fire.on_step, function(actor, data_table)
    local data = Instance.get_data(actor)
    if data.fired == 0 then
        data.fired = 1
        actor:sound_play(gm.constants.wChainLightning, 1, 0.6 + math.random() * 0.2)
        actor:sound_play(gm.constants.wGuardDeathOLD, 0.4, 2 + math.random() * 0.1)
        local g = oGrapplePoint:create(actor.x, actor.y - 8)
        data.grapple_point = g
        g.direction = hunter_get_aim_direction(actor)
        g.parent = actor
        g.image_angle = g.direction
        g.image_yscale = actor.image_xscale
        Alarm.add(1, function()
            if not (Instance.exists(actor) and Instance.exists(g)) then return end
            if Net.online and actor:is_authority() then
                GrapplePacket:send_to_all(g)
            end
        end)
    end
    actor.moveLeft = 0
    actor.moveRight = false
    if data.fired > 0 then
        local grapple_point = data.grapple_point
        if not Instance.exists(grapple_point) then
            actor:set_state_networked(ActorState.wrap(-1))
            actor.pHspeed = data.sHspeed
            actor.pVspeed = data.sVspeed
        elseif actor:is_authority() then
            if not (actor:control("skill3", 0) or actor.x_skill) then
                grapple_point.failed = true
            end
            if Instance.get_data(grapple_point).done then
                actor:set_state_networked(stateHunterC2Swing)
            elseif grapple_point.failed then
                actor:get_active_skill(Skill.Slot.UTILITY):reset_cooldown()
                actor:set_state_networked(ActorState.wrap(-1))
                actor.pHspeed = data.sHspeed
                actor.pVspeed = data.sVspeed
            end
        end
    end
end)

Callback.add(stateHunterC2Swing.on_enter, function(actor, data_table)
    local data = Instance.get_data(actor)
    if not data.grapple_point then
        data.grapple_point = -4
    end
    data.ran_once = false
    actor:sound_play(gm.constants.wChainLightning2, 1, 0.6 + math.random() * 0.2)
    actor:actor_animation_set(actor:actor_get_skill_animation(hunterC2), 0)
    local grapple_point = data.grapple_point
    if not Instance.exists(grapple_point) then return end
    data.grapple_x = grapple_point.x
    data.grapple_y = grapple_point.y
    if Instance.get_data(grapple_point).done then
        local dir = Math.direction(actor.x, actor.y, data.grapple_x, data.grapple_y)
        actor.pHspeed = gm.lengthdir_x(16, dir) + gm.lengthdir_x(math.max(0, actor.pHmax - 2.8), dir)
        actor.pVspeed = gm.lengthdir_y(16, dir) + gm.lengthdir_y(math.max(0, actor.pHmax - 2.8), dir)
        data.rHspeed = actor.pHspeed
    end
end)

Callback.add(stateHunterC2Swing.on_step, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor.image_index = 3
    local grapple_point = data.grapple_point
    if not Instance.exists(grapple_point) then
        actor:set_state_networked(ActorState.wrap(-1))
    elseif Instance.get_data(grapple_point).done then
        if not (actor:control("skill3", 0) or actor.x_skill) then
            actor:set_state_networked(ActorState.wrap(-1))
            return
        end
        data.grapple_x = grapple_point.x
        data.grapple_y = grapple_point.y
        local grapple_x = data.grapple_x
        local grapple_y = data.grapple_y
        if Math.distance(actor.x, actor.y, grapple_x, grapple_y) <= 32 or (actor:is_colliding(gm.constants.pBlock, actor.x + actor.pHspeed, actor.y + actor.pVspeed) and not Instance.exists(grapple_point.target)) then
            data.use_release_speed = true
            actor.activity_type = 8
            actor.pVspeed = 0
            actor.pHspeed = 0
            actor.moveLeft = 0
            actor.moveRight = false
        else
            data.use_release_speed = false
            actor.activity_type = 1
            local dir = Math.direction(actor.x, actor.y, grapple_x, grapple_y)
            actor.pHspeed = gm.lengthdir_x(16, dir) + gm.lengthdir_x(math.max(0, actor.pHmax - 2.8), dir)
            actor.pVspeed = gm.lengthdir_y(16, dir) + gm.lengthdir_y(math.max(0, actor.pHmax - 2.8), dir)
        end
    end
end)

Callback.add(stateHunterC2Swing.on_exit, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor.jump_count = 0
    if Instance.exists(data.grapple_point) then data.grapple_point:destroy() end
    if data.use_release_speed then
        data.use_release_speed = false
        actor.pHspeed = data.rHspeed or actor.pHmax * actor.image_xscale
        actor.pVspeed = -0.75 * actor.pVmax
    end
    --if data.incur_cooldown then
    --    data.incur_cooldown = false
    --else
    --    actor:get_active_skill(Skill.Slot.UTILITY):reset_cooldown()
    --end
end)

-- Executed when stateHunterV is entered
Callback.add(stateHunterV.on_enter, function(actor, data_table)
    local data = Instance.get_data(actor)
    actor:actor_animation_set(hunterV.animation, 1, false)
    actor.image_index = 0 -- Make sure our animation starts on its first frame
    if not data.morph then 
        actor:sound_play(gm.constants.wCommandoRoll, 0.75, 1.5)
    end
end)

Callback.add(stateHunterV.on_step, function(actor, data_table)
    actor:skill_util_exit_state_on_anim_end()
end)

Callback.add(stateHunterV.on_exit, function(actor, data_table)
    local data = Instance.get_data(actor)
    data.morph = not data.morph
    data:hunter_transition_morph_state(actor)
end)

Callback.add(Callback.ON_MINUTE, function(minute, second)
    for _, actor in ipairs(Instance.find_all(gm.constants.oP)) do
        if actor.class == hunter.value then
            local artifact_lock_choice = actor.artifact_lock_choice
            if artifact_lock_choice == 3 then
                artifact_lock_choice = math.random(0, 2)
            end
            if Net.online and Net.host then
                gm.server_message_send(0, 68, gm.constants.oP, actor.m_id, artifact_lock_choice)
            elseif Net.client then
                gm.client_message_send(68, artifact_lock_choice)
            end
            actor.artifact_lock_choice = artifact_lock_choice
        end
    end
end)