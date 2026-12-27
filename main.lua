-- Hunter
-- good morning morioh-cho
-- i tried leaving comments here and there to clear some things up, plus some old comments from copying dixie's tutorial (skull emoji)
-- if you have questions let me know so i can try to expand my comments more

log.info("Loading ".._ENV["!guid"]..".")
local envy = mods["LuaENVY-ENVY"]
envy.auto()
mods["ReturnsAPI-ReturnsAPI"].auto{
    namespace = "hunter",
    mp = true
}

PATH = _ENV["!plugins_mod_folder_path"]
debugmsg = "If you're reading this, I forgot to remove the debug message."
do_chinytozo_spawn = true
if not hotload then
    EffectDisplays = Struct.new()
end

local ssrOn = false
mods.on_all_mods_loaded(function()
    --for k,v in pairs(mods) do print(k,v) end
    --print("on_all_mods_loaded", debugmsg)
    if mods["StarstormReturns-StarstormReturns"] or mods["RobomandosLab-StarstormReturns"] then
        ssrOn = true
    end
end)

--settings
Options = {
    beam_limit = false,
    offscr_destroy = true,
    max_beams = 12,
    solid_ice = false,
    experimental = {
        false,
        false,
        false,
        false
    }
}

local OptionsTOML = TOML.new()
if not OptionsTOML:read() then
    OptionsTOML:write(Options)
else
    Options = OptionsTOML:read()
    if type(Options.experimental) == "boolean" then
        Options.experimental = {
            Options.experimental,
            false
        }
    end
    OptionsTOML:write(Options)
end

local modOptions = ModOptions.new()
local beamLimitCheckbox = modOptions:add_checkbox("beamLimit")
beamLimitCheckbox:add_getter(function()
    return Options.beam_limit
end)
beamLimitCheckbox:add_setter(function(value)
    Options.beam_limit = value
    OptionsTOML:write(Options)
end)

local beamLimitConfig = modOptions:add_textfield("beamLimitConfig", nil, true)
--[[
local function beamLimitConfigCallback()
    local obox = Instance.create(0, 0, gm.constants.oOptionsMenuConfirmation)
    obox.depth = -16202
    obox.menu_parent = gm.constants.oOptionsMenu
    obox.button1_style = obox.button2_style
    obox.button1_key = "ui.confirm"
    obox.show_type_field = true
    obox.text = gm.translate("ui.options.hunter.beamLimitConfig.text")
    obox.button1_pressed = Script.bind(function()
        local true_self = Instance.find(gm.constants.oOptionsMenu, 1)
        if not true_self.value then return end
        local input_limit = true_self:ui_get_element_value("options_popup_text")
        local lim = tonumber(input_limit)
        if lim then
            lim = Math.round(lim)
            local lim_pre = Options.max_beams
            Options.max_beams = lim
            local obox2 = Instance.create(0, 0, gm.constants.oOptionsMenuConfirmation)
            obox2.depth = obox.depth - 190
            obox2.menu_parent = gm.constants.oOptionsMenu
            obox2.button1_style = obox.button2_style
            obox2.button1_key = "ui.confirm"
            obox2.text = gm.translate("ui.options.hunter.beamLimitConfig.success", lim)
            obox2.button2_pressed = Script.bind(function()
                Options.max_beams = lim_pre
                beamLimitConfigCallback()
            end).value
        else
            local uierror = Instance.create(0, 0, gm.constants.oUIErrorPopup)
            uierror.menu_parent = gm.constants.oOptionsMenu
            uierror.depth = obox.depth - 190
            uierror.text = gm.translate("ui.options.hunter.beamLimitConfig.error")
        end
    end).value
end]]
beamLimitConfig:add_getter(function()
    return string.format("%d", Options.max_beams)
end)
beamLimitConfig:add_setter(function(value)
    value = tonumber(value)
    Options.max_beams = value and math.max(0, math.floor(value)) or 12
    OptionsTOML:write(Options)
end)

local offscreenLimitCheckbox = modOptions:add_checkbox("offscreenLimit")
offscreenLimitCheckbox:add_getter(function()
    return Options.offscr_destroy
end)
offscreenLimitCheckbox:add_setter(function(value)
    Options.offscr_destroy = value
    OptionsTOML:write(Options)
end)

local solidIceCheckbox = modOptions:add_checkbox("solidIce")
solidIceCheckbox:add_getter(function()
    return Options.solid_ice
end)
solidIceCheckbox:add_setter(function(value)
    Options.solid_ice = value
    OptionsTOML:write(Options)
end)

local experimentalCheckbox = modOptions:add_checkbox("experimentalSettings")
experimentalCheckbox:add_getter(function()
    return Options.experimental[1]
end)
experimentalCheckbox:add_setter(function(value)
    Options.experimental[1] = value
    OptionsTOML:write(Options)
end)

local experimentalGrappleCheckbox = modOptions:add_checkbox("experimentalGrapple")
experimentalGrappleCheckbox:add_getter(function()
    return Options.experimental[2]
end)
experimentalGrappleCheckbox:add_setter(function(value)
    Options.experimental[2] = value
    OptionsTOML:write(Options)
end)

local experimentalMDropsCheckbox = modOptions:add_checkbox("experimentalMDrops")
experimentalMDropsCheckbox:add_getter(function()
    return Options.experimental[3]
end)
experimentalMDropsCheckbox:add_setter(function(value)
    Options.experimental[3] = value
    OptionsTOML:write(Options)
    local _hunterX = Skill.find("hunterX", "hunter")
    if _hunterX then
        if value then
            _hunterX.max_stock = 30
            _hunterX.auto_restock = false
        else
            _hunterX.max_stock = 5
            _hunterX.auto_restock = true
        end
    end
end)

local experimentalEDropsCheckbox = modOptions:add_checkbox("experimentalEDrops")
experimentalEDropsCheckbox:add_getter(function()
    return Options.experimental[4]
end)
experimentalEDropsCheckbox:add_setter(function(value)
    Options.experimental[4] = value
    OptionsTOML:write(Options)
    local _hunter = Survivor.find("hunter", "hunter")
    if _hunter then
    _hunter:set_stats_base({
        health = 99,
        damage = 12,
        regen = value and 0 or 0.01
    })
    
    _hunter:set_stats_level({
        health = 32,
        damage = 3.3125,
        regen = value and 0 or 0.002,
        armor = 0,
    })
    end
end)

--blendmodes from gm
bm_normal = 0
bm_add = 1
bm_max = 2
bm_subtract = 3

Hunter = {
    Pickup = {
        ENERGY_SMALL = 0,
        ENERGY_MED = 1,
        ENERGY_LARGE = 2,
        MISSILE = 3,
        BOMB_POWER = 4
    },
    Spider = {--[[
        NONE = (1 << 0),
        RIGHT = (1 << 1),
        CEILING = (1 << 2),
        LEFT = (1 << 3),
        FLOOR = (1 << 4),
        RIGHT_CEILING = (1 << 1) + (1 << 2),
        CEILING_LEFT = (1 << 2) + (1 << 3),
        LEFT_CEILING = (1 << 1) + (1 << 4),
        FLOOR_LEFT = (1 << 3) + (1 << 4),
        CORNER = (1 << 5)
    ]]}
}
local len = 0
for k, v in pairs(Hunter.Pickup) do
    len = len + 1
end
Hunter.Pickup.table_length = len
len = nil


-- ========== Main ==========

local initialize = function()
    hunter = Survivor.new("hunter")
    for _, folder in ipairs({
        "Util",
        "Items",
        "Survivors",
        "Interactables"
    }) do
        for _, file in ipairs(path.get_files(table.concat({PATH, "\\", folder}))) do
            require(file)
        end
    end
    hotload = true
end
Initialize.add(initialize)

-- ** Uncomment the two lines below to re-call initialize() on hotload **
if hotload then
    hotload_registered_sprites = {}
    initialize()
    for _, actor in ipairs(Instance.find_all(gm.constants.oP)) do
        if actor.class == Survivor.find("hunter", "hunter").value then
            do_chinytozo_spawn = true
            break
        end
    end
end