-- Hyprland settings: look, shortcuts and window rules. All options: https://wiki.hypr.land/configuring/

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1.25,
})


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "ghostty"
local fileManager = "thunar"
local menu = "qs ipc call launcher toggle"


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-CrimsonDusk")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")  -- Qt apps follow the dark GTK theme


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 5,

        border_size = 2,

        col = {
            active_border   = "rgba(c0101fee)",
            inactive_border = "rgba(2b3a47aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,    -- switched on only for floating windows, at the end of this file

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 6,
            passes    = 2,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 2.2, bezier = "easeInOutCubic" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.2, bezier = "easeInOutCubic", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.2, bezier = "easeInOutCubic", style = "slide" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 2.2, bezier = "easeInOutCubic" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 2.2, bezier = "easeInOutCubic" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.8, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 3.8, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.8, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        focus_on_activate = true,    -- clicking a link jumps to the browser
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",    -- install.sh puts your own layout here
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
            scroll_factor = 0.5,    -- slower scrolling in every app (1 is the default)
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
-- The floating keyboard is not a window, so Super+C closes it first when it is open.
KeyboardHas = false    -- is the mouse on the on-screen keyboard? Set by Keyboard.qml
function CloseTopThing()    -- Super+C closes what the mouse is on
    if #hl.get_layers({ namespace = "keyboard" }) > 0 and (KeyboardHas or not hl.get_active_window()) then
        hl.dispatch(hl.dsp.exec_cmd("qs ipc call keyboard toggle"))
    else
        CloseWindow()
    end
end
function CloseWindow()
    local w = hl.get_active_window()
    if w and w.class:lower() == "spotify" then
        -- Hide it, so the music goes on. Ctrl+Q inside Spotify quits it.
        hl.dispatch(hl.dsp.window.move({ workspace = "special:spotify", window = w, follow = false }))
    else
        hl.dispatch(hl.dsp.window.close())
    end
end
-- Used by spotify-open.sh, which the launcher entry runs.
function ShowSpotify()
    for _, w in ipairs(hl.get_windows()) do
        if w.class:lower() == "spotify" then
            hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace().id, window = w }))
            hl.dispatch(hl.dsp.focus({ window = w }))
        end
    end
end
hl.bind(mainMod .. " + C", CloseTopThing)
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", function()
    if EndQuietLinks then EndQuietLinks() end    -- a recent Ctrl+click must not keep Firefox in the background
    hl.dispatch(hl.dsp.exec_cmd("firefox"))
end)
-- Only one calculator. It lives on its own "special" workspace, a layer that slides up over
-- the screen: showing and hiding it is instant and keeps your numbers.
-- Also used by the launcher entry (~/.local/share/applications/org.gnome.Calculator.desktop).
function OpenCalculator(toggle)    -- toggle: hide it if it is already in front of you
    local open = hl.get_windows({ class = "org.gnome.Calculator" })[1]
    if not open then
        hl.dispatch(hl.dsp.exec_cmd("env -u QT_SCALE_FACTOR gnome-calculator"))
        return
    end
    if open.workspace.name ~= "special:calculator" then
        hl.dispatch(hl.dsp.window.move({ workspace = "special:calculator", window = open, follow = false }))
    end
    local shown = hl.get_active_special_workspace()
    if toggle or not (shown and shown.name == "special:calculator") then
        hl.dispatch(hl.dsp.workspace.toggle_special("calculator"))
    end
end
hl.bind(mainMod .. " + K", function() OpenCalculator(true) end)
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("qs ipc call keyboard toggle"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("~/.config/hypr/lock.sh"))
hl.bind("Print",         hl.dsp.exec_cmd("~/.config/hypr/screenshot.sh"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("~/.config/hypr/screenshot.sh area"))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("qs ipc call bars toggle"))
-- A tiled window is nearly the whole screen: when it starts floating, shrink it to a medium size.
local floatStart = {}    -- size and place each window started floating with, for Super+Shift+V
local function rememberStart(w)
    if w and w.floating then floatStart[w.address] = { at = { w.at.x, w.at.y }, size = { w.size.x, w.size.y } } end
end
-- Apps that open already floating (calculator, dialogs). A moment later, so their size rules are done.
hl.on("window.open", function(w)
    local address = w.address
    hl.timer(function() rememberStart(hl.get_window("address:" .. address)) end, { timeout = 300, type = "oneshot" })
end)
hl.on("window.close", function(w) floatStart[w.address] = nil end)
function ToggleFloat()    -- named so it can be tried with: hyprctl eval "ToggleFloat()"
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    local w = hl.get_active_window()
    if w and w.floating and (w.size.x > 920 or w.size.y > 560) then
        hl.dispatch(hl.dsp.window.resize({ x = math.min(w.size.x, 920), y = math.min(w.size.y, 560) }))
        hl.dispatch(hl.dsp.window.center())
    end
    rememberStart(hl.get_active_window())
end
hl.bind(mainMod .. " + V", ToggleFloat)

local lateSettle    -- the edge resize's last adjustment, 0.3 s after letting go
local function cancelLateSettle()    -- you are placing the window yourself now
    if lateSettle then lateSettle:set_enabled(false) end
end
function RestoreFloatSize()
    local w = hl.get_active_window()
    local start = w and w.floating and floatStart[w.address]
    if not start then return end
    cancelLateSettle()
    hl.dispatch(hl.dsp.window.resize({ x = start.size[1], y = start.size[2] }))
    -- kept inside the screen you are on: the saved place may be from a screen that is now unplugged
    local x, y, mon = start.at[1], start.at[2], hl.get_active_monitor()
    if mon then
        local left, top = mon.x + mon.reserved.left, mon.y + mon.reserved.top
        x = math.max(left, math.min(x, math.floor(mon.x + mon.width / mon.scale) - mon.reserved.right - start.size[1]))
        y = math.max(top, math.min(y, math.floor(mon.y + mon.height / mon.scale) - mon.reserved.bottom - start.size[2]))
    end
    hl.dispatch(hl.dsp.window.move({ x = x, y = y }))
end
hl.bind(mainMod .. " + SHIFT + V", RestoreFloatSize)
hl.bind(mainMod .. " + R", function()
    if EndQuietLinks then EndQuietLinks() end    -- an app opened from here gets the focus
    hl.dispatch(hl.dsp.exec_cmd(menu))
end)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })    -- not repeating: holding it would flip it on and off
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.on("hyprland.start", function()
	hl.exec_cmd("qs")
	hl.exec_cmd("hyprpaper")
	hl.exec_cmd("blueman-applet")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-- Every app is see-through, except the ones listed here; fullscreen stays solid.
hl.window_rule({ name = "glass-apps", match = { class = "negative:^(com\\.anthropic\\.Claude|firefox|vlc|imv|com\\.microsoft\\.VSCode|com\\.mitchellh\\.ghostty|[Gg]imp.*|org\\.gimp\\..*|md\\.obsidian\\.Obsidian|ONLYOFFICE|org\\.gnome\\.Calculator|com\\.rtosta\\.zapzap|GitHub Desktop|teams-for-linux|simulide|[Aa]rduino.*|com\\.github\\.maoschanz\\.drawing)$" }, opacity = "0.85 0.80 1.0" })

-- X11 apps draw at real pixels instead of being stretched (they looked pixelated).
hl.config({ xwayland = { force_zero_scaling = true } })

-- The calculator is a small floating window.
hl.window_rule({ name = "small-calculator", match = { class = "^org\\.gnome\\.Calculator$" }, float = true, workspace = "special:calculator", size = "360 520", center = true })

-- Windows resize at the same pace as the bars slide (Super+F).
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "easeInOutCubic" })

-- ZapZap is only slightly see-through.
hl.window_rule({ name = "light-glass-zapzap", match = { class = "^com\\.rtosta\\.zapzap$" }, opacity = "0.94 0.91 1.0" })
-- The calculator's layer rises from the bottom, without darkening the rest; clicks beside it reach the windows below.
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.8, bezier = "easeOutQuint", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3.4, bezier = "easeInOutCubic", style = "slidevert" })    -- gentler on the way down
hl.config({ decoration = { dim_special = 0 }, input = { special_fallthrough = true } })
-- A special workspace that is showing covers every workspace, and new windows open inside it. Spotify's
-- must never show (it does when a hidden Spotify asks for attention), and the calculator's is only for
-- the calculator: anything else goes to the workspace you are on.
local function leaveLayer(w)
    local layer = w and w.workspace and w.workspace.name
    if layer == "special:spotify" or (layer == "special:calculator" and w.class ~= "org.gnome.Calculator") then
        hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace().id, window = w }))
        hl.dispatch(hl.dsp.focus({ window = w }))
    end
end
hl.on("window.active", leaveLayer)
hl.on("window.open", leaveLayer)
-- The keyboard slides by itself (Keyboard.qml); no extra animation from Hyprland.
hl.layer_rule({ name = "no-anim-keyboard", match = { namespace = "^keyboard$" }, no_anim = true })
-- While the keyboard is open, tell it about clicks: it swaps places with the calculator (Keyboard.qml).
hl.bind("mouse:272", function()
    if #hl.get_layers({ namespace = "keyboard" }) > 0 then
        hl.dispatch(hl.dsp.exec_cmd("qs ipc call keyboard clicked"))
    end
end, { non_consuming = true })

-- Ctrl+click on a link in any app: it opens in Firefox without jumping there.
local refocus
-- If Firefox is closed, its new window would take the focus anyway: this rule stops that.
local quietFirefox = hl.window_rule({ name = "quiet-firefox", match = { class = "^firefox$" }, no_initial_focus = true })
quietFirefox:set_enabled(false)
function EndQuietLinks()
    hl.config({ misc = { focus_on_activate = true } })
    quietFirefox:set_enabled(false)
end
function QuietLinks()
    hl.config({ misc = { focus_on_activate = false } })
    quietFirefox:set_enabled(true)
    if refocus then refocus:set_enabled(false) end
    refocus = hl.timer(EndQuietLinks, { timeout = 5000, type = "oneshot" })    -- long enough for Firefox to start
end
hl.bind("CTRL + mouse:272", QuietLinks, { non_consuming = true })

-- Drag edges to resize floating windows only (Super+V). Hyprland has one switch for all windows,
-- so it follows the focused one.
local function edgeResize()
    local w = hl.get_active_window()
    hl.config({ general = { resize_on_border = w ~= nil and w.floating == true } })
end
hl.on("window.active", edgeResize)
hl.on("window.update_state", edgeResize)

-- One direction at a time, like Windows: Hyprland's own edge drag always pulls a corner, so it is
-- switched off for the click and this does the resizing. It never takes clicks away from apps.
local drag
-- Keeps the far edge still, using the size the window really has: an app may refuse a size (its
-- smallest or largest) or be slow to redraw, and a left or top drag must not push it along.
local function settle(d)
    local real = hl.get_window(d.target)
    if not real then return false end
    local x = d.dx == -1 and d.right - real.size.x or d.x
    local y = d.dy == -1 and d.bottom - real.size.y or d.y
    if real.at.x ~= x or real.at.y ~= y then hl.dispatch(hl.dsp.window.move({ x = x, y = y, window = d.target })) end
    return true
end
local function stopDrag()
    if not drag then return end
    drag.timer:set_enabled(false)
    local d = drag
    if d.swapped and (d.dx == -1 or d.dy == -1) then    -- once more, for a redraw that arrives late
        settle(d)
        lateSettle = hl.timer(function() settle(d) end, { timeout = 300, type = "oneshot" })
    end
    -- the short wait lets the resize arrow's own command finish first
    if drag.swapped then hl.dispatch(hl.dsp.exec_cmd("sleep 0.1; hyprctl setcursor Bibata-CrimsonDusk 24")) end
    drag = nil
    hl.config({ animations = { enabled = true } })
end
hl.bind("mouse:272", function()
    stopDrag()
    cancelLateSettle()
    local w, m = hl.get_active_window(), hl.get_cursor_pos()
    if not (w and m and w.floating) or w.fullscreen ~= 0 then return end
    -- a press on the side bar or top bar is for the bar, even next to a window
    local mon = hl.get_monitor_at_cursor()
    if mon and (m.x < mon.x + mon.reserved.left or m.y < mon.y + mon.reserved.top) then return end
    -- the same for popups (layer 3 is "overlay") and the on-screen keyboard
    for _, l in ipairs(hl.get_layers({ namespace = "quickshell" })) do
        if l.layer == 3 and l.mapped and m.x >= l.x and m.x < l.x + l.w and m.y >= l.y and m.y < l.y + l.h then return end
    end
    if KeyboardHas and #hl.get_layers({ namespace = "keyboard" }) > 0 then return end
    local x, y, wide, high = w.at.x, w.at.y, w.size.x, w.size.y
    local grab, corner = 17, 20    -- same reach as Hyprland: border + 15, and its corner zone
    local inside = m.x >= x and m.x < x + wide and m.y >= y and m.y < y + high
    if inside or m.x < x - grab or m.x > x + wide + grab or m.y < y - grab or m.y > y + high + grab then return end
    local dx = m.x < x + corner and -1 or m.x > x + wide - corner and 1 or 0
    local dy = m.y < y + corner and -1 or m.y > y + high - corner and 1 or 0

    hl.config({ general = { resize_on_border = false } })    -- Hyprland reads this right after us
    hl.timer(edgeResize, { timeout = 1, type = "oneshot" })    -- back on, so hovering shows the arrow
    local shape = dx == 0 and "v" or dy == 0 and "h" or dx == dy and "d" or "u"
    hl.config({ animations = { enabled = false } })    -- the edge follows the mouse without lag
    local target, lastW, lastH, ticks = "address:" .. w.address, wide, high, 0
    drag = { target = target, dx = dx, dy = dy, x = x, y = y, right = x + wide, bottom = y + high }
    drag.timer = hl.timer(function()
        local now = hl.get_cursor_pos()
        ticks = ticks + 1
        if not now or ticks > 2000 then return stopDrag() end    -- half a minute: a release got lost
        local newW = math.max(120, math.floor(wide + dx * (now.x - m.x)))
        local newH = math.max(80, math.floor(high + dy * (now.y - m.y)))
        if newW == lastW and newH == lastH then
            if drag.swapped and not settle(drag) then stopDrag() end
            return
        end
        lastW, lastH = newW, newH
        -- While a button is held Hyprland shows only the normal pointer, so make that one the right
        -- arrow. Only once the window really changes: a tap leaves the pointer alone.
        if not drag.swapped then
            drag.swapped = true
            hl.dispatch(hl.dsp.exec_cmd("hyprctl setcursor Resize-" .. shape .. " 24"))
        end
        hl.dispatch(hl.dsp.window.resize({ x = newW, y = newH, window = target }))
        if not settle(drag) then stopDrag() end
    end, { timeout = 15, type = "repeat" })
end, { non_consuming = true })
hl.bind("mouse:272", stopDrag, { release = true, non_consuming = true, ignore_mods = true })
-- The pointer swaps above are Hyprland's own business; apps keep the theme they already have.
hl.config({ cursor = { sync_gsettings_theme = false } })
