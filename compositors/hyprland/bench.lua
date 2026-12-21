-- Hyprland como se costuma usar, só para comparar a memória: barra, papel de parede e avisos.
hl.monitor({ output = "", mode = "1600x900", position = "auto", scale = 1 })
hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -i /mnt/project/duck-shell/assets/wallpaper.jpg -m fill")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
end)
hl.config({ decoration = { rounding = 12, blur = { enabled = true, size = 8, passes = 3 } }, animations = { enabled = true }, misc = { disable_hyprland_logo = true } })
