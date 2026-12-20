-- Change the default Omarchy look'n'feel.

-- SUPER+CTRL+BACKSPACE crea/borra este flag y recarga Hyprland: con el flag,
-- todas las ventanas quedan opacas (mismo patrón que los toggles de Omarchy).
local opaque_flag = io.open(os.getenv("HOME") .. "/.local/state/omarchy/toggles/opaque-all", "r")
if opaque_flag then opaque_flag:close() end
local active_opacity = 1
local inactive_opacity = opaque_flag and 1 or 0.99

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
hl.config({
  general = {
    -- No gaps between windows or borders.
    gaps_in = 2,
    gaps_out = 2,
    border_size = 1,
  },

  decoration = {
    -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
    dim_inactive = true,
    dim_strength = 0.15,
    -- Transparencia sutil en todas las ventanas; SUPER+BACKSPACE la saca por ventana.
    active_opacity = active_opacity,
    inactive_opacity = inactive_opacity,
  },
})

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

-- Las ventanas que Omarchy ya hace transparentes (terminales, Nautilus, 1Password)
-- multiplicarían su 0.985/0.96 por el global; "override" las deja en el mismo 1/0.99.
o.window({ tag = "transparent-window" }, { opacity = active_opacity .. " override " .. inactive_opacity .. " override" })

-- Animaciones fluidas (Omarchy trae "workspaces" apagado).
-- speed más bajo = más lento. Curvas definidas en los defaults de Omarchy.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slidevert" })
-- Ventanas que se reacomodan dentro del monitor: se deslizan en vez de saltar.
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "easeOutQuint" })
-- Pero una ventana mandada a un workspace de otro monitor (Super+Shift+número) entraba
-- deslizándose desde el lado contrario: ahí solo se anima el cambio de workspace.
-- El evento llega antes de que la ventana aterrice, así que no_anim se aplica a tiempo.
hl.on("window.move_to_workspace", function(window, workspace)
  if not (window and workspace and window.monitor and workspace.monitor) then return end
  if window.monitor.id == workspace.monitor.id then return end
  local target = "address:" .. window.address
  hl.dispatch(hl.dsp.window.set_prop({ prop = "no_anim", value = "1", window = target }))
  hl.timer(function()
    hl.dispatch(hl.dsp.window.set_prop({ prop = "no_anim", value = "unset", window = target }))
  end, { timeout = 600, type = "oneshot" })
end)
-- Abrir/cerrar ventanas (terminales incluidas) más notorio que el popin 87% de Omarchy.
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "popin 60%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "popin 60%" })
