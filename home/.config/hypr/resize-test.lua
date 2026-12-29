-- lua ~/.config/hypr/resize-test.lua
-- Loads the real hyprland.lua with a pretend Hyprland and a pretend app (300 to 500 wide, 200 to 450 tall),
-- then drives the edge resizing and Super+Shift+V.
local binds, timers, ran = {}, {}, {}
local win, mouse
local layers = {}
local slow, history = 0, {}
local any = {}
setmetatable(any, { __index = function() return any end, __call = function() return any end })
local mon = { x = 0, y = 0, width = 1920, height = 1080, scale = 1.25, reserved = { left = 48, top = 38, right = 0, bottom = 0 } }
local function copy() return win and { address = "a", floating = true, fullscreen = 0, at = { x = win.x, y = win.y }, size = { x = win.w, y = win.h } } end
hl = setmetatable({
    bind = function(key, fn, opts) if key == "mouse:272" or key:match("SHIFT %+ V") then binds[#binds + 1] = { key = key, fn = fn, opts = opts or {} } end end,
    on = function() end,
    timer = function(fn, o)
        local t = { fn = fn, kind = o.type, on = true }
        t.set_enabled = function(_, v) t.on = v end
        timers[#timers + 1] = t
        return t
    end,
    get_active_window = copy,
    get_window = function()    -- a slow app still reports its old size for a few looks
        local w = copy()
        if slow > 0 then
            table.insert(history, 1, w.size)
            w.size = history[math.min(slow + 1, #history)]
        end
        return w
    end,
    get_cursor_pos = function() return { x = mouse.x, y = mouse.y } end,
    get_active_monitor = function() return mon end, get_monitor_at_cursor = function() return mon end,
    get_layers = function(f) return layers[f and f.namespace] or {} end,
    dispatch = function(d)
        if type(d) ~= "table" or rawequal(d, any) then return end
        if d.op == "resize" then win.w, win.h = math.max(300, math.min(500, d.x)), math.max(200, math.min(450, d.y))
        elseif d.op == "move" then win.x, win.y = d.x, d.y
        elseif d.op == "exec" then ran[#ran + 1] = d.cmd end
    end,
    dsp = setmetatable({
        exec_cmd = function(cmd) return { op = "exec", cmd = cmd } end,
        window = setmetatable({
            resize = function(a) return a and { op = "resize", x = a.x, y = a.y } or any end,
            move = function(a) return a and a.x and { op = "move", x = a.x, y = a.y } or any end,
        }, { __index = function() return any end }),
    }, { __index = function() return any end }),
}, { __index = function() return any end })
dofile((arg[0]:match("(.*/)") or "./") .. "hyprland.lua")

local presses, release, restore = {}, nil, nil
for _, b in ipairs(binds) do
    if b.key:match("SHIFT") then restore = b.fn
    elseif b.key == "mouse:272" then
        if b.opts.release then release = b.fn else presses[#presses + 1] = b.fn end
    end
end
local function fire(list) for _, f in ipairs(list) do f() end end
local function drag(from, to, after)    -- after: what you do within 0.3 s of letting go
    timers, ran, history = {}, {}, { { x = win.w, y = win.h } }
    mouse = { x = from[1], y = from[2] }
    fire(presses)
    for i = 1, 40 do    -- 20 moves, then the mouse rests
        local i = math.min(i, 20)
        mouse = { x = from[1] + (to[1] - from[1]) * i / 20, y = from[2] + (to[2] - from[2]) * i / 20 }
        for _, t in ipairs(timers) do if t.on and t.kind == "repeat" then t.fn() end end
    end
    release()
    if after then after() end
    for _, t in ipairs(timers) do if t.on and t.kind == "oneshot" then for _ = 1, 20 do t.fn() end end end
end
local function start() win = { x = 600, y = 300, w = 400, h = 300 } end
local function is(what, x, y, w, h)
    assert(win.x == x and win.y == y and win.w == w and win.h == h,
        ("%s: got %d %d %d %d, expected %d %d %d %d"):format(what, win.x, win.y, win.w, win.h, x, y, w, h))
end

start(); drag({ 592, 450 }, { 900, 450 }); is("left edge in, past the smallest", 700, 300, 300, 300)
start(); drag({ 592, 450 }, { 300, 450 }); is("left edge out, past the largest", 500, 300, 500, 300)
start(); drag({ 800, 292 }, { 800, 500 }); is("top edge down, past the smallest", 600, 400, 400, 200)
start(); drag({ 800, 292 }, { 800, 60 });  is("top edge up, past the largest", 600, 150, 400, 450)
start(); drag({ 1008, 450 }, { 1040, 450 }); is("right edge out", 600, 300, 432, 300)
start(); drag({ 800, 608 }, { 800, 640 }); is("bottom edge out", 600, 300, 400, 332)
assert(table.concat(ran, ";"):match("Resize%-v.*sleep.*Bibata"), "a drag shows the arrow, then restores the pointer")
start(); drag({ 592, 450 }, { 592, 450 }); is("tap", 600, 300, 400, 300)
assert(#ran == 0, "a tap must not touch the pointer")
win = { x = 55, y = 300, w = 400, h = 300 }; drag({ 40, 450 }, { 10, 450 }); is("press on the side bar", 55, 300, 400, 300)
win = { x = 600, y = 45, w = 400, h = 300 }; drag({ 800, 30 }, { 800, 5 }); is("press on the top bar", 600, 45, 400, 300)
-- Super+Shift+V with a place saved on a screen that is gone
timers, win = {}, { x = 2500, y = 1400, w = 400, h = 300 }
ToggleFloat()
win = { x = 100, y = 100, w = 320, h = 220 }
restore(); is("restore stays on screen", 1136, 564, 400, 300)
slow = 4
start(); drag({ 1008, 450 }, { 1040, 450 }); is("slow app still grows", 600, 300, 432, 300)
start(); drag({ 592, 450 }, { 632, 450 }); is("slow app still shrinks", 640, 300, 360, 300)
slow = 12
start(); drag({ 1008, 450 }, { 1040, 450 }); is("very slow app still grows", 600, 300, 432, 300)
start(); drag({ 592, 450 }, { 560, 450 }); is("very slow app grows to the left", 568, 300, 432, 300)
slow = 0
start(); drag({ 592, 450 }, { 560, 450 }, function() mouse = { x = 700, y = 290 }; fire(presses); win.x = 100; release() end)
is("moved by its title bar right after", 100, 300, 432, 300)
start(); timers, win = {}, { x = 600, y = 300, w = 400, h = 300 }; ToggleFloat()
start(); drag({ 592, 450 }, { 560, 450 }, function() restore() end)
assert(win.w == 400, "restore right after keeps its size"); assert(win.x ~= 568, "a late adjustment undid Super+Shift+V")
layers = { quickshell = { { layer = 2, mapped = true, x = 0, y = 0, w = 62, h = 864 }, { layer = 3, mapped = true, x = 48, y = 365, w = 540, h = 499 } } }
start(); drag({ 586, 450 }, { 500, 450 }); is("press on a popup beside the window", 600, 300, 400, 300)
start(); drag({ 592, 350 }, { 560, 350 }); is("press beside the popup still resizes", 568, 300, 432, 300)
layers = { keyboard = { {} } }; KeyboardHas = true
start(); drag({ 592, 450 }, { 560, 450 }); is("press on the on-screen keyboard", 600, 300, 400, 300)
KeyboardHas = false
start(); drag({ 592, 450 }, { 560, 450 }); is("keyboard open elsewhere", 568, 300, 432, 300)
print("OK")
