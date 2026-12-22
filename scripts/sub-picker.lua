local function open_sub_dialog()
    local was_ontop = mp.get_property_native("ontop")
    if was_ontop then mp.set_property_native("ontop", false) end

    local ps_cmd = [[
        Add-Type -AssemblyName System.Windows.Forms
        $f = New-Object System.Windows.Forms.OpenFileDialog
        $f.Title = "Select Subtitle File"
        $f.Filter = "Subtitle Files (*.srt;*.ass;*.ssa;*.vtt;*.sub)|*.srt;*.ass;*.ssa;*.vtt;*.sub|All Files (*.*)|*.*"
        $form = New-Object System.Windows.Forms.Form
        $form.TopMost = $true
        if ($f.ShowDialog($form) -eq "OK") {
            Write-Output $f.FileName
        }
    ]]

    local res = mp.command_native({
        name = "subprocess",
        playback_only = false,
        capture_stdout = true,
        args = {
            [[C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe]],
            "-NoProfile", "-STA", "-WindowStyle", "Hidden", "-Command", ps_cmd
        }
    })

    if was_ontop then mp.set_property_native("ontop", true) end

    if res and res.status == 0 and res.stdout and res.stdout ~= "" then
        local file = res.stdout:gsub("[\r\n]+$", "")
        mp.commandv("sub-add", file)
        mp.osd_message("Loaded subtitle: " .. file:match("([^\\]+)$"))
    end
end

mp.add_key_binding("c", "open-sub-dialog", open_sub_dialog)
mp.add_key_binding("C", "open-sub-dialog-cap", open_sub_dialog)