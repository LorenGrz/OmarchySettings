-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Optimized for retina-class 2x displays, like 13" 2.8K, 27" 5K, 32" 6K.
-- mode = "highres" always picks the highest supported resolution, unlike
-- "preferred" which uses whatever the display's EDID marks as preferred.
hl.env("GDK_SCALE", "1")
-- Orca IDE's launcher forces x11 by default; native Wayland respects the monitor scale
hl.env("ORCA_IDE_OZONE_PLATFORM", "wayland")
-- Any external monitor: use its preferred mode (keeps the high refresh rate)
-- and let Hyprland pick a sane scale for its DPI.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- Rules for a specific machine (laptop panel scale, where each named output
-- sits) go in ~/.config/hypr/local.lua, loaded last by hyprland.lua.
