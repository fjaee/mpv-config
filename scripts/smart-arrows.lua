local image_exts = {
    jpg = true, jpeg = true, png = true, webp = true,
    gif = true, bmp = true, tif = true, tiff = true, svg = true
}

local audio_exts = {
    mp3 = true, flac = true, wav = true, m4a = true,
    aac = true, ogg = true, opus = true, wma = true
}

local function is_pure_image()
    local path = mp.get_property("path", "")
    local ext = path:match("%.([^%.]+)$")
    if ext then
        local lower = ext:lower()
        if audio_exts[lower] then return false end
        if image_exts[lower] then return true end
    end
    local t = mp.get_property_native("current-tracks/video")
    return t ~= nil and t.image and not t.albumart
end

-- Smart RIGHT: flips photos; seeks 5s in videos/audio, or jumps to next file at the end
mp.add_forced_key_binding("RIGHT", "smart_right", function()
    if is_pure_image() then
        mp.commandv("playlist-next", "weak")
    else
        local time_pos = mp.get_property_number("time-pos", 0)
        local duration = mp.get_property_number("duration", 0)
        if duration > 0 and (duration - time_pos) <= 1.0 then
            mp.commandv("playlist-next", "weak")
        else
            mp.commandv("seek", "5")
        end
    end
end, { repeatable = true })

-- Smart LEFT: flips photos; seeks -5s in videos/audio, or jumps to previous file at the start
mp.add_forced_key_binding("LEFT", "smart_left", function()
    if is_pure_image() then
        mp.commandv("playlist-prev", "weak")
    else
        local time_pos = mp.get_property_number("time-pos", 0)
        if time_pos <= 1.5 then
            mp.commandv("playlist-prev", "weak")
        else
            mp.commandv("seek", "-5")
        end
    end
end, { repeatable = true })

-- Instant next/prev anytime (even mid-video)
mp.add_forced_key_binding("Shift+RIGHT", "force_next", function()
    mp.commandv("playlist-next", "weak")
end, { repeatable = true })

mp.add_forced_key_binding("Shift+LEFT", "force_prev", function()
    mp.commandv("playlist-prev", "weak")
end, { repeatable = true })

-- Loop single files forever, but switch to playlist loop when multiple files are loaded
mp.observe_property("playlist-count", "number", function(_, count)
    if count and count > 1 then
        mp.set_property("loop-file", "no")
        mp.set_property("loop-playlist", "inf")
    else
        mp.set_property("loop-file", "inf")
        mp.set_property("loop-playlist", "no")
    end
end)

-- Smart UP/DOWN: opens playlist & scrolls through files when playlist-count > 1; seeks 60s on single files
mp.add_forced_key_binding("UP", "smart_up", function()
    local count = mp.get_property_number("playlist-count", 0)
    if count > 1 then
        mp.commandv("script-message", "playlistmanager", "show", "playlist")
    else
        mp.commandv("seek", "60")
    end
end, { repeatable = true })

mp.add_forced_key_binding("DOWN", "smart_down", function()
    local count = mp.get_property_number("playlist-count", 0)
    if count > 1 then
        mp.commandv("script-message", "playlistmanager", "show", "playlist")
    else
        mp.commandv("seek", "-60")
    end
end, { repeatable = true })