-- auto-cut video filename to 25 characters max for screenshots
mp.observe_property("filename/no-ext", "string", function(_, name)
    if not name then return end
    local short = name:sub(1, 25):gsub('[\\/:*?"<>|]', "_")
    mp.set_property("screenshot-template", "%tY-%tm/%tY-%tm-%td-%tH%tM%tS-" .. short .. "-%wH.%wM.%wS")
end)