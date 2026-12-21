-- Hyprland em modo "desktop comum": tudo flutuante, sem tiling.
local use_dms = os.getenv("DESKTOP_SHELL") == "dms" -- VM de comparação
local shell = "qs -p /mnt/project/shell"
local launcher = use_dms and "dms ipc call spotlight toggle" or shell .. " ipc call launcher toggle"
local mod = "SUPER"
local MINIMIZED = "special:minimized"

hl.monitor({ output = "", mode = "1600x900", position = "auto", scale = 1 })

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpm reload -n") -- carrega o hyprbars
    if use_dms then
        hl.exec_cmd("dms run >/tmp/shell.log 2>&1")
    else
        hl.exec_cmd("swaybg -c '#2b3a55'")
        hl.exec_cmd(shell .. " >/tmp/shell.log 2>&1")
    end
    -- O Hyprland ignora o botão de minimizar dos apps GTK, então ele não é exibido.
    hl.exec_cmd("gsettings set org.gnome.desktop.wm.preferences button-layout ':maximize,close'")
end)

hl.config({
    general = { gaps_in = 0, gaps_out = 0, border_size = 1, resize_on_border = true,
        snap = { enabled = true, window_gap = 10, monitor_gap = 16 },
        col = { active_border = "rgba(ffffff33)", inactive_border = "rgba(ffffff1a)" } },
    decoration = { rounding = 12, shadow = { enabled = true, range = 24, render_power = 3, color = 0x66000000 },
        blur = { enabled = true, size = 8, passes = 3 } },
    animations = { enabled = true },
    input = { kb_layout = "us", follow_mouse = 2 },
    misc = { disable_hyprland_logo = true },
})

hl.curve("smooth", { type = "bezier", points = { { 0.2, 0.9 }, { 0.3, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "smooth", style = "popin 85%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "smooth", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "smooth", style = "fade" })

for i = 1, 4 do hl.workspace_rule({ workspace = tostring(i), persistent = true }) end
hl.window_rule({ name = "float-all", match = { class = ".*" }, float = true })
hl.layer_rule({ name = "shell-blur", match = { namespace = "^mini-shell-(dock|launcher)$" }, blur = true, ignore_alpha = 0.3 })

---------------- Minimizar ----------------
-- O Hyprland não tem minimizar: guardamos a janela num workspace oculto e a
-- devolvemos ao workspace de origem quando o dock pede.
local origin = {}
local function sel(w) return "address:" .. w.address end

local function minimize(w)
    if not w or not w.workspace or w.workspace.name == MINIMIZED then return end
    origin[w.address] = w.workspace.id
    hl.dispatch(hl.dsp.window.move({ workspace = MINIMIZED, window = sel(w), follow = false }))
end

local function restore(w)
    if not w or not w.workspace or w.workspace.name ~= MINIMIZED then return end
    local ws = origin[w.address] or hl.get_active_workspace().id
    origin[w.address] = nil
    hl.dispatch(hl.dsp.window.move({ workspace = ws, window = sel(w), follow = true }))
end

hl.on("window.minimize", function(w, on) if on then minimize(w) else restore(w) end end)
-- Docks de terceiros só focam a janela, sem pedir para restaurar.
hl.on("window.active", restore)
hl.on("window.destroy", function(w) if w then origin[w.address] = nil end end)
function minimize_active() minimize(hl.get_active_window()) end -- usado pelo botão da barra

---------------- Metades da tela ----------------
local TOP, DOCK, TITLE = 32, 80, 30
local function has_bar(w) -- mesma lista da regra "own-titlebar"
    return hl.plugin.hyprbars and not (w.class:match("^org%.gnome%.") or w.class:match("^dev%.duxlabs%.") or w.class == "spectacle")
end
local function half(side)
    return function()
        local w, m = hl.get_active_window(), hl.get_active_monitor()
        if not w or not m then return end
        if (w.fullscreen or 0) ~= 0 then hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" })) end
        local title = has_bar(w) and TITLE or 0
        local mw, mh = m.width / m.scale, m.height / m.scale
        hl.dispatch(hl.dsp.window.resize({ x = mw / 2 - 2, y = mh - TOP - DOCK - title, window = sel(w) }))
        hl.dispatch(hl.dsp.window.move({ x = m.x + (side == "left" and 1 or mw / 2 + 1), y = m.y + TOP + title, window = sel(w) }))
    end
end

---------------- Barra de título (hyprbars) ----------------
if hl.plugin.hyprbars then
    local maximize = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
    hl.config({ plugin = { hyprbars = {
        bar_height = 30, bar_color = "rgb(242428)", bar_text_font = "Inter", bar_text_size = 11,
        bar_part_of_window = true, bar_precedence_over_border = true,
        bar_padding = 10, bar_button_padding = 8, on_double_click = maximize,
    } } })
    local function button(icon, action)
        hl.plugin.hyprbars.add_button({ bg_color = "rgb(3d3d42)", fg_color = "rgb(ffffff)", size = 18, icon = icon, action = action })
    end
    button("✕", "hyprctl dispatch 'hl.dsp.window.close()'")
    button("□", maximize)
    button("–", "hyprctl eval 'minimize_active()'")
    -- Apps que já desenham a própria barra
    hl.window_rule({ name = "own-titlebar", match = { class = "^(org\\.gnome\\..*|spectacle|dev\\.duxlabs\\..*)$" }, ["hyprbars:no_bar"] = true })
end

---------------- Atalhos ----------------
hl.bind(mod .. " + Return", hl.dsp.exec_cmd("foot"))
hl.bind(mod .. " + space",  hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + Q",      hl.dsp.window.close())
hl.bind(mod .. " + Up",     hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + Down",   minimize_active)
hl.bind(mod .. " + Left",   half("left"))
hl.bind(mod .. " + Right",  half("right"))
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end)
for i = 1, 4 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
