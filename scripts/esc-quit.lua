local function smart_esc()
    if mp.get_property_native("fullscreen") then
        mp.set_property_native("fullscreen", false)
    else
        mp.set_property_native("window-minimized", true)
    end
end

mp.add_forced_key_binding("ESC", "smart-esc", smart_esc)