-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Since the Quattro update, idle/lock is handled by omarchy-shell's built-in
-- IdleMonitor, which only respects the Wayland idle-inhibit protocol (no more
-- hypridle). Brave/Chromium only request that inhibitor for real fullscreen
-- video, not plain windowed YouTube playback, so the screensaver/lock could
-- kick in mid-video. Force idle-inhibit whenever the browser itself is
-- fullscreen (same pattern Omarchy uses for retroarch/steam/moonlight).
o.window("^(brave-browser|zen)$", { idle_inhibit = "fullscreen" })

-- Per-machine overrides (monitor layout, bindings to private URLs...) live in
-- ~/.config/hypr/local.lua, outside this repo. Loaded last, only if it exists;
-- errors inside it are not swallowed.
local local_overrides = io.open(os.getenv("HOME") .. "/.config/hypr/local.lua", "r")
if local_overrides then
  local_overrides:close()
  require("hypr.local")
end
