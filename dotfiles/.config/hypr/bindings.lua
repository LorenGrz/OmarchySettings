-- Keep only your personal keybinding overrides here. Omarchy's defaults
-- already cover terminal/browser/file-manager/editor/tmux/music/etc, so this
-- file only tracks what's actually different from those defaults.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- Free up default webapp/app shortcuts this setup doesn't use.
hl.unbind("SUPER + SHIFT + A") -- was: ChatGPT
hl.unbind("SUPER + SHIFT + ALT + A") -- was: Grok
hl.unbind("SUPER + SHIFT + C") -- was: Calendar
hl.unbind("SUPER + SHIFT + E") -- was: Email
hl.unbind("SUPER + SHIFT + ALT + G") -- was: WhatsApp (moved to plain W below)
hl.unbind("SUPER + SHIFT + CTRL + G") -- was: Google Messages
hl.unbind("SUPER + SHIFT + P") -- was: Google Photos
hl.unbind("SUPER + SHIFT + X") -- was: X
hl.unbind("SUPER + SHIFT + ALT + X") -- was: X Post
hl.unbind("SUPER + SHIFT + SLASH") -- was: Passwords
hl.unbind("SUPER + SHIFT + S") -- was: Google Maps (moved to Spotify below)
hl.unbind("SUPER + SHIFT + W") -- was: Omawrite (moved to WhatsApp below)
hl.unbind("SUPER + SHIFT + G") -- was: Signal (moved to Gemini below)
hl.unbind("SUPER + SHIFT + RETURN") -- was: Browser (moved to Zen below)

o.bind("SUPER + SHIFT + RETURN", "Zen", "zen-browser")
-- Lenovo snip key (scissors) sends SUPER + SHIFT + S: use it for screenshots.
o.bind("SUPER + SHIFT + S", "Screenshot", "omarchy-capture-screenshot")
-- Spotify stays on SUPER + SHIFT + M, but the default omarchy-launch-spotify
-- also matches window titles, so any window titled "...spotify..." (e.g. a
-- terminal) got focused instead of opening the app. Match the class only.
o.rebind("SUPER + SHIFT + M", "Music", [=[addr=$(hyprctl clients -j | jq -r '[.[] | select(.class | test("^spotify$"; "i"))][0].address // empty'); if [ -n "$addr" ]; then hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"; else setsid uwsm-app -- /usr/bin/spotify; fi]=]) -- was: omarchy-launch-spotify
o.bind("SUPER + SHIFT + G", "Gemini", { webapp = "https://gemini.google.com/app", focus = true })
o.bind("SUPER + CTRL + SHIFT + D", "Discord", { webapp = "https://discord.com/channels/@me", focus = true })
o.rebind("SUPER + SHIFT + B", "Chrome", { launch = "google-chrome-stable" })
o.bind("SUPER + SHIFT + W", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
o.bind("SUPER + SHIFT + K", "Slack", { webapp = "https://app.slack.com/client", focus = true })
o.bind("SUPER + SHIFT + L", "Google Chat", { webapp = "https://chat.google.com/", focus = true })
o.bind("SUPER + SHIFT + V", "VSCode", "code")
o.bind("SUPER + SHIFT + Z", "Zed", "zeditor")
o.rebind("SUPER + SHIFT + O", "Orca", { launch = "orca-ide", focus = "^orca$" }) -- was: Obsidian
o.bind("SUPER + SHIFT + CTRL + W", "Cerrar ventana activa", "hyprctl dispatch closewindow")
o.bind("SUPER + SHIFT + ALT + CTRL + W", "Forzar cierre de ventana activa", "kill -9 $(hyprctl activewindow -j | jq '.pid')")

-- Extra mouse resize modifier (default only binds plain SUPER + mouse:273).
o.bind("SUPER + ALT + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- Continuous keyboard resize while held (arrows and HJKL).
o.bind("SUPER + ALT + RIGHT", "Resize active window", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
o.bind("SUPER + ALT + LEFT", "Resize active window", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
o.bind("SUPER + ALT + UP", "Resize active window", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
o.bind("SUPER + ALT + DOWN", "Resize active window", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })

o.bind("SUPER + ALT + L", "Resize active window", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
o.bind("SUPER + ALT + H", "Resize active window", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
o.bind("SUPER + ALT + K", "Resize active window", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
o.bind("SUPER + ALT + J", "Resize active window", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })

-- No Delete key on this keyboard. 3-modifier combos with RETURN don't
-- register on this keyboard (likely rollover/ghosting), so use 2 modifiers
-- with a different key instead.
hl.unbind("SUPER + CTRL + ALT + Delete") -- was: Toggle laptop display mirroring
hl.unbind("SUPER + CTRL + Delete") -- was: Toggle laptop display
o.bind("SUPER + CTRL + U", "Toggle laptop display", "omarchy-hyprland-monitor-internal toggle")
o.bind("SUPER + CTRL + M", "Toggle laptop display mirroring", "omarchy-hyprland-monitor-internal-mirror toggle")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.bind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- AltGr (Right Alt) is needed for typing ñ: drop Omarchy's push-to-talk on it.
hl.unbind("ALT + Alt_R") -- was: Start/Stop dictation (push-to-talk)

-- Switch monitor focus with Super + Ctrl + arrows (Ctrl + Alt + Tab still works).
o.rebind("SUPER + CTRL + LEFT", "Focus left monitor", hl.dsp.focus({ monitor = "l" })) -- was: Move grouped window focus left
o.rebind("SUPER + CTRL + RIGHT", "Focus right monitor", hl.dsp.focus({ monitor = "r" })) -- was: Move grouped window focus right
o.bind("SUPER + CTRL + UP", "Focus up monitor", hl.dsp.focus({ monitor = "u" }))
o.bind("SUPER + CTRL + DOWN", "Focus down monitor", hl.dsp.focus({ monitor = "d" }))

-- Transparencia global de todas las ventanas (opaco <-> transparente), con el
-- flag que lee looknfeel.lua. Reemplaza el toggle de single-window square aspect.
o.rebind("SUPER + CTRL + BACKSPACE", "Toggle transparency on all windows", "f=$HOME/.local/state/omarchy/toggles/opaque-all; if [ -f $f ]; then rm $f; omarchy-notification-send 'Ventanas transparentes'; else mkdir -p ${f%/*}; touch $f; omarchy-notification-send 'Ventanas opacas'; fi; omarchy-restart-hyprctl") -- was: Toggle single-window square aspect
