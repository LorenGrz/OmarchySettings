-- Keep only your personal input overrides here. Uncommented settings below
-- replace Omarchy's defaults.

-- Keyboard layout and options.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "altgr-intl", -- English (US, intl., with AltGr dead keys): AltGr+n = ñ
    kb_options = "compose:caps", -- ,grp:alts_toggle

    -- Change speed of keyboard repeat.
    repeat_rate = 40,
    repeat_delay = 250,

    -- Start with numlock on by default.
    numlock_by_default = true,

    touchpad = {
      -- Use natural (inverse) scrolling.
      natural_scroll = true,

      -- Use two-finger clicks for right-click instead of lower-right corner.
      clickfinger_behavior = false,

      -- Control the speed of your scrolling.
      scroll_factor = 0.4,
    },
  },
})

-- App-specific touchpad scroll speeds.
o.window("(Alacritty|kitty|foot)", { scroll_touchpad = 1.5 })
o.window("com.mitchellh.ghostty", { scroll_touchpad = 0.2 })

-- Omarchy disables focus-follows-mouse for JetBrains IDEs
-- (default/hypr/apps/jetbrains.lua). Re-enable it so Android Studio becomes
-- the active window on hover like every other app. Remove this line if IDE
-- popups/autocomplete start losing focus.
o.window("^(jetbrains-.*)$", { no_follow_mouse = false })

-- Invert Omarchy's 3-finger horizontal swipe to match natural scrolling:
-- swipe left goes to the next workspace, swipe right to the previous one.
-- Hyprland rejects a second gesture on the same fingers/direction, so unset first.
hl.gesture({ fingers = 3, direction = "left", action = "unset" })
hl.gesture({ fingers = 3, direction = "right", action = "unset" })
hl.gesture({ fingers = 3, direction = "left", action = function() hl.dispatch(hl.dsp.focus({ workspace = "r+1" })) end })
hl.gesture({ fingers = 3, direction = "right", action = function() hl.dispatch(hl.dsp.focus({ workspace = "r-1" })) end })
