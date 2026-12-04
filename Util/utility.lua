-- Utility function for getting paths concisely
function rapi_sprite(identifier, filename, image_number, x_origin, y_origin)
    local sprite_path = path.combine(PATH, "Sprites", filename)
    return Sprite.new(identifier, sprite_path, image_number, x_origin, y_origin)
end
hotload_registered_sprites = {}
function rapi_sprite_brief(identifier, image_number, x_origin, y_origin)
    local sprite_path = path.combine(PATH, "Sprites", identifier..".png")
    local sprite = Sprite.find(identifier, "hunter")
    if sprite then
        if hotload then
            if Util.table_has(hotload_registered_sprites, sprite) then
                local index = 1
                local ogid = identifier
                while Util.table_has(hotload_registered_sprites, sprite) do
                    index = index + 1
                    identifier = table.concat({identifier, index})
                    if index > 100 then
                        log.error("rapi_sprite: too many sprites with the same identifier")
                        break
                    end
                    sprite = Sprite.find(identifier, "hunter")
                end
                table.insert(hotload_registered_sprites, sprite)
                log.debug(table.concat({"Sprite ", ogid, " already registered, registering as ", ogid, index}))
            else
                table.insert(hotload_registered_sprites, sprite)
                return sprite
            end
        else
            local index = 1
            local ogid = identifier
            while Sprite.find(identifier, "hunter") do
                index = index + 1
                identifier = table.concat({identifier, index})
                if index > 100 then
                    log.error("rapi_sprite: too many sprites with the same identifier")
                    break
                end
            end
            log.debug(table.concat({"Sprite ", ogid, " already registered, registering as ", ogid, index}))
        end
    end
    return Sprite.new(identifier, sprite_path, image_number, x_origin, y_origin)
end
function rapi_sound(id, filename)
    local sound_path = path.combine(PATH, "Sounds", filename)
    return Sound.new(id, sound_path)
end
function rapi_sound_brief(id)
    local sound_path = path.combine(PATH, "Sounds", id..".ogg")
    return Sound.new(id, sound_path)
end
function math_random_float(maximum)
    return (math.random(0, (2 ^ 31) - 1)) / ((2 ^ 31) - 1) * maximum
end
function switch(input, case)
    if case[input] then
        return case[input]()
    end
    return case.default()
end
function gm_real(str)
    local result = tonumber(str)
    if not result then
        if type(str) == "boolean" then
            return str and 1 or 0
        end
        log.error("gm_real: string is invalid")
    end
    return result
end
function with(input, func)
    if type(func) ~= "function" then log.error("with: function is invalid") end
    if type(input) == "number" then
        if input < 0 then log.error("with: object is invalid")
        elseif input < 100000 then
            input = Object.wrap(input)
        else
            input = Instance.wrap(input)
        end
    end
    if type(input) == "Object" then
        input = Instance.find_all(input)
    elseif type(input) == "Instance" then
        if input.value then
            input = {input}
        else
            return
        end
    else
        log.error("with: input is invalid")
    end
    for _, instance in ipairs(input) do
        if func(instance) then
            break
        end
    end
end