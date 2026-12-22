local function read_gofile_token()
    local path = mp.command_native({ "expand-path", "~~/secrets.conf" })
    local f = io.open(path, "r")
    if not f then return nil end
    for line in f:lines() do
        local token = line:match("^%s*GOFILE_TOKEN%s*=%s*(.-)%s*$")
        if token and token ~= "" then
            f:close()
            return token
        end
    end
    f:close()
    return nil
end

local function paste_gofile()
    local token = read_gofile_token()
    if not token then
        mp.osd_message("Missing GOFILE_TOKEN in secrets.conf")
        return
    end
    local url = mp.get_property("clipboard/text", ""):gsub("[\r\n]+$", "")
    if url == "" then
        mp.osd_message("Clipboard is empty")
        return
    end
    mp.set_property("ytdl", "no")
    mp.commandv("loadfile", url, "replace", "0", "http-header-fields=Cookie: accountToken=" .. token)
    mp.osd_message("Streaming (Gofile): " .. url)
end

mp.add_key_binding("Alt+v", "paste-gofile", paste_gofile)
mp.add_key_binding("Alt+V", "paste-gofile-cap", paste_gofile)