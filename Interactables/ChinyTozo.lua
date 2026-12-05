local sChinyTozo = rapi_sprite_brief("sChinyTozo", 2, 16, 32)

local oChinyTozo = Object.new("ChinyTozo", Object.Parent.INTERACTABLE)
oChinyTozo:set_sprite(sChinyTozo)
oChinyTozo:set_depth(90)

local function chinytozo_get_candidates()
    local stage = Stage.wrap(Global.stage_id)
    local spawn_enemies = List.wrap(stage.spawn_enemies)
    local candidates = Array.new()
    for i = 0, (math.max(0, spawn_enemies:size() - 1)) do
        local card = MonsterCard.wrap(spawn_enemies:get(i))
        if card.can_be_blighted and card.spawn_cost < 760 then
            candidates:push(card)
        end
    end
    return candidates
end

local function chinytozo_give_reward_alarm(instance, item)
    if not Instance.exists(instance) then return end
    local target
    if Instance.exists(instance.activator) then target = instance.activator end
    Sound.wrap(gm.constants.wChest1):play(instance.x, instance.y, 1, 1)
    if Net.host then item:create(instance.x, instance.y, target) end
    instance.rewards = instance.rewards - 1
    if instance.rewards > 0 then Alarm.add(45, chinytozo_give_reward_alarm, instance, item, target) end
end

Callback.add(oChinyTozo.on_create, function(instance)
    while instance:is_colliding(gm.constants.pBlock, instance.x, instance.bbox_top) do
        instance.y = instance.y + 1
    end
    instance:move_contact_solid(270, -1)
    instance.sprite_ping = sChinyTozo
    GM.interactable_init_cost(instance, 0, 0)
    instance:interactable_init_name()
    instance.candidates = chinytozo_get_candidates()
    instance.minions = Array.new()
    instance.minions_max = math.max(1, math.floor((math.log(gm._mod_game_getDirector().enemy_buff) / math.log(2))))
    instance.minions_dead = 0
    instance.spawn_elite = math.random(0, 5)
    instance.rewards = math.random(3)
    instance.has_item = true
end)

Callback.add(oChinyTozo.on_step, function(instance)
    if instance.active == 1 then
        instance:sound_play(gm.constants.wShrine1, 1, 1)
        local director = gm._mod_game_getDirector()
        local card = instance.candidates:get(math.random(0, instance.candidates:size() - 1))
        if ssrOn and math.random() > 0.5 and director.stages_passed > 8 then
            instance.spawn_elite = Elite.find("empyrean", "ssr").value
            instance.minions_max = math.max(1, math.floor(instance.minions_max / 2))
        elseif gm.elite_can_spawn_blighted_enemies() then
            instance.spawn_elite = Elite.find("blighted", "ror").value
        else
            instance.minions_max = math.min(32, math.ceil(2 ^ instance.minions_max))
        end
        local preserve_elite = director.spawn_elite
        for i = 1, instance.minions_max do
            local spawn = director:director_spawn_monster_card(instance.x, instance.y, card, director.bonus_rate)
            director.spawn_elite = instance.spawn_elite
            director:director_try_elite_spawn(spawn, card, false)
            if MonsterCard.wrap(card).spawn_type ~= 3 then
                GM.teleport_nearby(spawn, instance.x + math.random(-960 , 960), instance.y)
            end
            instance.minions:push(spawn)
        end
        director.spawn_elite = preserve_elite
        local ep = Instance.wrap(instance.minions:get(0)):actor_create_enemy_party_from_ids(instance.minions)
        director.register_boss_party(director, nil, ep.value)
    elseif instance.active == 2 then
        if math.fmod(Global._current_frame, 60) == 0 then
            local dead = 0
            for i = 0, instance.minions:size() - 1 do
                if not Instance.exists(instance.minions:get(i)) then
                    dead = dead + 1
                end
            end
            instance.minions_dead = dead
        end
        if instance.minions_dead == instance.minions_max and instance.has_item then
            chinytozo_give_reward_alarm(instance, Item.find("missileTank", "hunter"))
            instance.has_item = false
        end
    end
end)

Callback.add(Callback.ON_GAME_START, function()
    local Init = Instance.find(gm.constants.oInit, 1)
    for i = 1, Init.player_max_chosen do
        local p = Init.player:get(i - 1)
        if p.survivor_choice == hunter.value then
            do_chinytozo_spawn = true
            break
        end
    end
end)

Callback.add(Callback.ON_GAME_END, function()
    do_chinytozo_spawn = true
end)

Callback.add(Callback.ON_STAGE_START, function()
	if Net.client or Global.__gamemode_current >= 2 or Stage.wrap(Global.stage_id).identifier == "riskOfRain" then return end
    -- host handles spawning, don't spawn in trials or tutorial, don't spawn on contact light
    local players = Instance.find_all(gm.constants.oP)
    local hunters = {}
    for _, player in ipairs(players) do
        if player.class == hunter.value then
            --do_chinytozo_spawn = true
            table.insert(hunters, player)
        end
    end
    if not do_chinytozo_spawn or not Options.experimental[1] then return end
    local attempts = 0
    while Instance.count(oChinyTozo) < #hunters * 2 do
	    gm._mod_game_getDirector():mapobject_spawn(oChinyTozo.value, 1, nil, nil, nil, nil, gm.constants.oB, nil, nil, nil, nil, nil, nil, attempts > 32)
        attempts = attempts + 1
    end
end)

Hook.add_post("gml_Object_oBookDropEnvironment_Create_0", function(self, other)
    if not do_chinytozo_spawn or not Options.experimental[1] then return end
    local x, y = self.x, self.y
    Alarm.add(1, function()
        local rh32 = Global.room_height + 32
        local ground, gx, gy = self:collision_line(x, y, x, rh32, gm.constants.pBlock, false, false)
        if Instance.exists(ground) then
            gx, gy = x, y
        else
            ground = self:collision_line(x - 1, y, x - 1, rh32, gm.constants.pBlock, false, false)
            if Instance.exists(ground) then
                gx, gy = x, y
            else
                local g = self:ground_nearest(x, rh32, gm.constants.oB)
                gx = Math.clamp(x, g.x + 16, (g.x + (g.width_box * 32)) - 16)
                gy = g.y - 12
            end
        end
        oChinyTozo:create(gx, gy)
    end)
end)