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
    gui_maxbeams = 12,
    input_maxbeams = 12,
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

gui.add_to_menu_bar(function()
	Options.beam_limit = ImGui.Checkbox("Enable Beam Limit (can crash in multiplayer)", Options.beam_limit)
    Options.input_maxbeams = ImGui.DragFloat("Max Beams", Options.input_maxbeams, 1, 0, 600)
	if Options.beam_limit then
		Options.gui_maxbeams = math.max(0, math.floor(Options.input_maxbeams))
    else
        Options.gui_maxbeams = math.huge
	end
    Options.offscr_destroy = ImGui.Checkbox("Destroy Offscreen Beams", Options.offscr_destroy)
    Options.solid_ice = ImGui.Checkbox("Fully Solid Ice Blocks", Options.solid_ice)
	Options.experimental[1] = ImGui.Checkbox("Experimental Settings: Missile Collection", Options.experimental[1])
	Options.experimental[2] = ImGui.Checkbox("Experimental Settings: Grapple Beam", Options.experimental[2])
	Options.experimental[3] = ImGui.Checkbox("Experimental Settings: Missile Drops", Options.experimental[3])
	Options.experimental[4] = ImGui.Checkbox("Experimental Settings: Energy Drops", Options.experimental[4])
end)

local modOptions = ModOptions.new()
local beamLimitCheckbox = modOptions:add_checkbox("beamLimit")
beamLimitCheckbox:add_getter(function()
    return Options.beam_limit
end)
beamLimitCheckbox:add_setter(function(value)
    Options.beam_limit = value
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