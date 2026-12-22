local options = {
    indicator_icon = "pause",
    indicator_stay = true,
    indicator_timeout = 0.5,
    indicator_pos = "top_right",

    keybind_allow = false,
    keybind_set = "ctrl+mbtn_left",
    keybind_mode = "onpause",
    keybind_eof_disable = true,

    icon_color = "#FFFFFF",
    icon_border_color = "#000000",
    icon_border_width = 2,
    icon_opacity = 100,

    rectangles_width = 14,
    rectangles_height = 42,
    rectangles_spacing = 12,

    triangle_width = 40,
    triangle_height = 42,

    flash_play_icon = true,
    flash_icon_timeout = 0.5,

    icon_theme = "fluent",
    theme_style = "filled",
    themed_icons = false,
    themed_icon_size = 80,

    mute_indicator = true,
    mute_indicator_pos = "top_right",
    mute_icon_size = 38,
}

require 'mp.options'.read_options(options, "pause_indicator_lite")

local function create_overlay()
    local ov = mp.create_osd_overlay("ass-events")
    ov.res_x = 1280
    ov.res_y = 720
    return ov
end

local state = {
    indicator_overlay = create_overlay(),
    flash_overlay = create_overlay(),
    mute_overlay = create_overlay(),
    aspect = 0,
    indicator_visible = false,
    mute_visible = false,
    indicator_timer = nil,
    flash_timer = nil,
    mute_timer = nil,
    paused = false,
    toggled = false,
    paused = false,
    toggled = false,
    mute_toggled = false,
    indicator_dismissed = false,
}

local function convert_color(color)
    if color:find("^#%x%x%x%x%x%x$") == nil then
        return "FFFFFF"
    end
    return color:sub(6,7) .. color:sub(4,5) .. color:sub(2,3)
end

local function convert_opacity(value)
    value = math.max(0, math.min(100, value))
    return string.format("%02X", (255 - (value * 2.55)))
end

local icon_style = {
    color = convert_color(options.icon_color),
    border_color = convert_color(options.icon_border_color),
    opacity = convert_opacity(options.icon_opacity),
}

-- \an9\pos(...) placed BEFORE \p1 so libass respects the top-right anchor
local function draw_rectangles()
    local rw = options.rectangles_width
    local rh = options.rectangles_height
    local sp = options.rectangles_spacing
    local y = 30

    local right_edge_2 = 1280 - 30
    local right_edge_1 = right_edge_2 - rw - sp

    local bar1 = string.format([[{\\rDefault\\an9\\pos(%d,%d)\\alpha&H%s\\bord%s\\1c&H%s&\\3c&H%s&\\p1}m 0 0 l %d 0 l %d %d l 0 %d{\\p0}]],
        right_edge_1, y, icon_style.opacity, options.icon_border_width, icon_style.color, icon_style.border_color, rw, rw, rh, rh)

    local bar2 = string.format([[{\\rDefault\\an9\\pos(%d,%d)\\alpha&H%s\\bord%s\\1c&H%s&\\3c&H%s&\\p1}m 0 0 l %d 0 l %d %d l 0 %d{\\p0}]],
        right_edge_2, y, icon_style.opacity, options.icon_border_width, icon_style.color, icon_style.border_color, rw, rw, rh, rh)

    return bar1 .. "\n" .. bar2
end

local function draw_triangle()
    local tw = options.triangle_width
    local th = options.triangle_height

    return string.format([[{\\rDefault\\an9\\pos(%d,30)\\alpha&H%s\\bord%s\\1c&H%s&\\3c&H%s&\\p1}m 0 0 l %d %d l 0 %d{\\p0}]],
        1280 - 30, icon_style.opacity, options.icon_border_width, icon_style.color, icon_style.border_color, tw, math.floor(th / 2), th)
end

local function draw_mute()
    local scale = math.floor(options.mute_icon_size / 509.47 * 100 + 0.5)
    local total_pause_w = (options.rectangles_width * 2) + options.rectangles_spacing
    local mute_right_edge = 1280 - 30 - total_pause_w - 18

    local vol_mute = "{\\p1}" ..
        "m 0 0 m 509.47 430.82 " ..
        "m 287.33 0 " .. "l 106.77 135.6 " .. "l 104.06 138.85 " .. "l 0 138.85 " ..
        "l 0 292.05 " .. "l 104.06 292.05 " .. "l 106.77 295.3 " .. "l 287.33 430.82 " ..
        "l 304.67 422.16 " .. "l 304.67 8.66 " .. "l 287.33 0 " ..
        "m 487.07 305.01 " .. "l 509.47 282.6 " .. "l 442.27 215.4 " .. "l 509.47 148.2 " ..
        "l 487.07 125.8 " .. "l 419.87 193 " .. "l 352.67 125.8 " .. "l 330.27 148.2 " ..
        "l 397.47 215.4 " .. "l 330.27 282.6 " .. "l 352.67 305 " .. "l 419.87 237.8 " ..
        "l 487.07 305 " .. "{\\p0}"

    return string.format([[{\\rDefault\\an9\\pos(%d,32)\\alpha&H%s\\bord%s\\1c&H%s&\\3c&H%s&\\fscx%s\\fscy%s}%s]],
        mute_right_edge, icon_style.opacity, options.icon_border_width,
        icon_style.color, icon_style.border_color, scale, scale, vol_mute)
end

local function draw_unmute()
    local scale = math.floor(options.mute_icon_size / 509.47 * 100 + 0.5)
    local total_pause_w = (options.rectangles_width * 2) + options.rectangles_spacing
    local mute_right_edge = 1280 - 30 - total_pause_w - 18

    local vol_unmute = "{\\p1}" ..
        "m 0 0 m 509.47 430.82 " ..
        -- speaker shape
        "m 287.33 0 " .. "l 106.77 135.6 " .. "l 104.06 138.85 " .. "l 0 138.85 " ..
        "l 0 292.05 " .. "l 104.06 292.05 " .. "l 106.77 295.3 " .. "l 287.33 430.82 " ..
        "l 304.67 422.16 " .. "l 304.67 8.66 " .. "l 287.33 0 " ..
        -- inner sound wave
        "m 355 145 " .. "l 378 128 " .. "b 415 178 415 252 378 302 " .. "l 355 285 " ..
        "b 384 245 384 185 355 145 " ..
        -- outer sound wave
        "m 415 95 " .. "l 438 78 " .. "b 495 155 495 275 438 352 " .. "l 415 335 " ..
        "b 464 268 464 162 415 95 " .. "{\\p0}"

    return string.format([[{\\rDefault\\an9\\pos(%d,32)\\alpha&H%s\\bord%s\\1c&H%s&\\3c&H%s&\\fscx%s\\fscy%s}%s]],
        mute_right_edge, icon_style.opacity, options.icon_border_width,
        icon_style.color, icon_style.border_color, scale, scale, vol_unmute)
end

local function kill_timer(key)
    if state[key] then
        state[key]:kill()
        state[key] = nil
    end
end

local function update_indicator(force)
    if not state.aspect or state.aspect == 0 then return end
    if not force and state.indicator_visible then return end
    state.indicator_overlay:remove()
    state.indicator_overlay.data = (options.indicator_icon == "play") and draw_triangle() or draw_rectangles()
    state.indicator_overlay:update()
    state.indicator_visible = true

    if not options.indicator_stay then
        kill_timer("indicator_timer")
        state.indicator_timer = mp.add_timeout(options.indicator_timeout, function()
            state.indicator_overlay:remove()
            state.indicator_visible = false
            state.indicator_dismissed = true
        end)
    end
end

local function update_flash_icon()
    if not state.aspect or state.aspect == 0 or not options.flash_play_icon then return end
    kill_timer("flash_timer")
    state.flash_overlay:remove()
    state.flash_overlay.data = draw_triangle()
    state.flash_overlay:update()
    state.flash_timer = mp.add_timeout(options.flash_icon_timeout, function()
        state.flash_overlay:remove()
    end)
end

local function update_mute_icon(is_muted)
    if not state.aspect or state.aspect == 0 then return end
    state.mute_overlay:remove()
    state.mute_overlay.data = is_muted and draw_mute() or draw_unmute()
    state.mute_overlay:update()
end

local function is_video()
    local t = mp.get_property_native("current-tracks/video")
    return t ~= nil and not t.image and not t.albumart
end

local pause_observer = function(_, paused)
    state.paused = paused
    if paused then
        update_indicator()
        state.toggled = true
        kill_timer("flash_timer")
        state.flash_overlay:remove()
    else
        kill_timer("indicator_timer")
        state.indicator_overlay:remove()
        state.indicator_visible = false
        state.indicator_dismissed = false
        if state.toggled then
            update_flash_icon()
            state.toggled = false
        end
    end
end

local dimensions_observer = function()
    local _, _, aspect = mp.get_osd_size()
    if not aspect or aspect == 0 then return end
    state.aspect = aspect

    if state.paused and not state.indicator_visible and not state.indicator_dismissed then
        update_indicator(true)
        state.toggled = true
    elseif state.indicator_visible then
        update_indicator(true)
    end

    if state.mute_visible then
        update_mute_icon(mp.get_property_bool("mute"))
    end
end

local mute_observer = function(_, val)
    kill_timer("mute_timer")
    if val then
        state.mute_toggled = true
        update_mute_icon(true)
        state.mute_visible = true
        state.mute_timer = mp.add_timeout(options.indicator_timeout, function()
            state.mute_overlay:remove()
            state.mute_visible = false
        end)
    else
        if state.mute_toggled then
            update_mute_icon(false)
            state.mute_visible = true
            state.mute_timer = mp.add_timeout(options.indicator_timeout, function()
                state.mute_overlay:remove()
                state.mute_visible = false
            end)
        else
            state.mute_overlay:remove()
            state.mute_visible = false
        end
    end
end

local function unobserve()
    mp.unobserve_property(pause_observer)
    mp.unobserve_property(dimensions_observer)
    mp.unobserve_property(mute_observer)
end

local function shutdown()
    kill_timer("indicator_timer")
    kill_timer("flash_timer")
    kill_timer("mute_timer")

    state.flash_overlay:remove()
    state.indicator_overlay:remove()
    state.mute_overlay:remove()

    state.indicator_visible = false
    state.mute_visible = false
    state.toggled = false
    unobserve()
end

mp.register_event("file-loaded", function()
    unobserve()
    if is_video() then
        local _, _, aspect = mp.get_osd_size()
        state.aspect = aspect
        state.indicator_dismissed = false
        state.mute_toggled = false
        state.paused = mp.get_property_bool("pause") or false
        state.indicator_visible = false
        mp.observe_property("pause", "bool", pause_observer)
        mp.observe_property("osd-dimensions", "native", dimensions_observer)
        if options.mute_indicator then
            mp.observe_property("mute", "bool", mute_observer)
        end
    else
        shutdown()
    end
end)