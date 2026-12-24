----------------------------------------
---- LAZYVIM-STYLE MODAL KEYBINDINGS ----
----------------------------------------

local defaults = require("defaults")
local terminal = defaults.terminal
local fileManager = defaults.fileManager
local menu = defaults.menu
local browser = defaults.browser
local locker = defaults.locker
local toggleBar = defaults.toggleBar

local active_hint = nil
local scroll_hint = nil

local mode_hints = {
	NORMAL = {
		color = "rgba(89b4faee)",
		text = "-- NORMAL --  [h/j/k/l] focus  [H/L or `,`/`.`] ws  [1-0] ws  [d] close  [v] float  [f] full  [p] pseudo  [b] bar  [s] scratch  [Tab] layout  [S-Tab] scroll-dir  [r/R] size/all  [w] window  [Space] leader  [Esc/Win] exit",
	},
	LEADER = {
		color = "rgba(cba6f7ee)",
		text = "-- LEADER --  [Space] launcher  [t/Enter] terminal  [e] files  [b] browser  [m/M] capture  [r/R] record  [c/C/W] theme  [l] lock  [w] window  [BackSpace] normal  [Esc/Win] exit",
	},
	WINDOW = {
		color = "rgba(a6e3a1ee)",
		text = "-- WINDOW --  [h/j/k/l] move  [H/J/K/L] resize  [1-0/,/.] move ws  [s] split  [f] float  [m] scratch  [d] close  [BackSpace] normal  [Esc/Win] exit",
	},
}

local function dismiss_hint()
	if active_hint and active_hint:is_alive() then
		active_hint:dismiss()
	end
	active_hint = nil
end

local function enter_mode(mode)
	dismiss_hint()
	hl.dispatch(hl.dsp.submap(mode))

	local hint = mode_hints[mode]
	if hint then
		active_hint = hl.notification.create({
			text = hint.text,
			timeout = 12000,
			color = hint.color,
			font_size = 13,
		})
	end
end

local function run_and_reset(dispatcher_or_fn)
	return function()
		if type(dispatcher_or_fn) == "function" then
			dispatcher_or_fn()
		else
			hl.dispatch(dispatcher_or_fn)
		end
		enter_mode("reset")
	end
end

local mode_trigger_keys = { "XF86Tools", "F13" }

local function bind_exit_keys()
	hl.bind("Escape", function()
		enter_mode("reset")
	end)
	for _, key in ipairs(mode_trigger_keys) do
		hl.bind(key, function()
			enter_mode("reset")
		end)
	end
	-- Must be last in each submap: swallow any unmapped key so focused apps never receive it
	hl.bind("catchall", hl.dsp.no_op(), { ignore_mods = true })
end

local function focus_horizontal(dir, monocle_action)
	return function()
		local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
		if ws and ws.tiled_layout == "monocle" then
			hl.dispatch(hl.dsp.layout(monocle_action))
		else
			hl.dispatch(hl.dsp.focus({ direction = dir }))
		end
	end
end

local function cycle_layout()
	local layouts = { "dwindle", "master", "scrolling", "monocle" }
	local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
	if not ws then
		return
	end

	local next_layout = layouts[1]
	for i = 1, #layouts do
		if layouts[i] == ws.tiled_layout then
			next_layout = layouts[(i % #layouts) + 1]
			break
		end
	end

	hl.workspace_rule({ workspace = ws.name, layout = next_layout })
end

local scroll_sizes = { 0.5, 0.85, 1.0 }
local scroll_size_idx = 3

local function show_scroll_toast(text)
	if scroll_hint and scroll_hint:is_alive() then
		scroll_hint:dismiss()
	end
	scroll_hint = hl.notification.create({
		text = text,
		timeout = 2500,
		color = "rgba(f9e2afee)",
		font_size = 13,
	})
end

local function toggle_scrolling_direction()
	local current = hl.get_config("scrolling.direction")
	local next_dir = (current == "down") and "right" or "down"
	local next_width = (next_dir == "down") and 1.0 or 0.5
	scroll_size_idx = (next_dir == "down") and 3 or 1
	hl.config({
		scrolling = {
			direction = next_dir,
			column_width = next_width,
		},
	})
	hl.dispatch(hl.dsp.layout("colresize all " .. tostring(next_width)))
	show_scroll_toast(string.format(
		"Scrolling: %s (%.0f%%)",
		next_dir == "down" and "vertical (down)" or "horizontal (right)",
		next_width * 100
	))
end

local function cycle_all_scrolling_sizes()
	scroll_size_idx = (scroll_size_idx % #scroll_sizes) + 1
	local next_size = scroll_sizes[scroll_size_idx]
	hl.config({
		scrolling = {
			column_width = next_size,
		},
	})
	hl.dispatch(hl.dsp.layout("colresize all " .. tostring(next_size)))
	show_scroll_toast(string.format("All windows size: %.0f%%", next_size * 100))
end

-- Tap & release Win (emits KEY_F13 -> XKB XF86Tools/F13 via keyd overload) enters LazyVim-style NORMAL mode
for _, key in ipairs(mode_trigger_keys) do
	hl.bind(key, function()
		enter_mode("NORMAL")
	end)
end

-------------------------------------
---- NORMAL MODE (Nav & Buffers) ----
-------------------------------------
hl.define_submap("NORMAL", function()
	-- Window focus (hjkl, monocle-aware on h/l)
	hl.bind("h", focus_horizontal("left", "cycleprev"))
	hl.bind("j", hl.dsp.focus({ direction = "down" }))
	hl.bind("k", hl.dsp.focus({ direction = "up" }))
	hl.bind("l", focus_horizontal("right", "cyclenext"))

	-- Previous / Next workspace (<S-h>/<S-l> and `,` / `.` , mirroring LazyVim buffer motions)
	hl.bind("SHIFT + h", hl.dsp.focus({ workspace = "r-1" }))
	hl.bind("SHIFT + l", hl.dsp.focus({ workspace = "r+1" }))
	hl.bind("comma", hl.dsp.focus({ workspace = "r-1" }))
	hl.bind("period", hl.dsp.focus({ workspace = "r+1" }))

	-- Direct workspace jump 1..10
	for i = 1, 10 do
		hl.bind(tostring(i % 10), hl.dsp.focus({ workspace = i }))
	end

	-- Window & workspace toggles
	hl.bind("d", hl.dsp.window.close())
	hl.bind("v", hl.dsp.window.float({ action = "toggle" }))
	hl.bind("f", hl.dsp.window.fullscreen({ action = "toggle" }))
	hl.bind("p", hl.dsp.window.pseudo())
	if toggleBar ~= "" then
		hl.bind("b", run_and_reset(hl.dsp.exec_cmd(toggleBar)))
	end
	hl.bind("s", hl.dsp.workspace.toggle_special("magic"))
	hl.bind("Tab", cycle_layout)
	for _, key in ipairs({ "SHIFT + Tab", "SHIFT + ISO_Left_Tab" }) do
		hl.bind(key, toggle_scrolling_direction)
	end
	hl.bind("r", hl.dsp.layout("colresize +conf"))
	hl.bind("SHIFT + r", cycle_all_scrolling_sizes)

	-- Sub-modes: <leader> (Space) and window (<C-w> -> w)
	hl.bind("space", function()
		enter_mode("LEADER")
	end)
	hl.bind("w", function()
		enter_mode("WINDOW")
	end)

	bind_exit_keys()
end)

--------------------------------------------
---- LEADER MODE (<leader> = Space) --------
--------------------------------------------
hl.define_submap("LEADER", function()
	-- Launchers & core apps (app launches keep LEADER active until Esc/Win or BackSpace)
	hl.bind("space", run_and_reset(hl.dsp.exec_cmd(menu)))
	hl.bind("e", hl.dsp.exec_cmd(fileManager))
	hl.bind("t", hl.dsp.exec_cmd(terminal))
	hl.bind("Return", hl.dsp.exec_cmd(terminal))
	hl.bind("b", hl.dsp.exec_cmd(browser))

	-- Screenshots & screen recording (HyprCapture)
	hl.bind(
		"m",
		run_and_reset(function()
			hl.plugin.hyprcapture.open_editor()
		end)
	)
	hl.bind(
		"SHIFT + m",
		run_and_reset(function()
			hl.plugin.hyprcapture.open("fullscreen")
		end)
	)
	hl.bind(
		"r",
		run_and_reset(function()
			hl.plugin.hyprcapture.record_toggle()
		end)
	)
	hl.bind(
		"SHIFT + r",
		run_and_reset(function()
			hl.plugin.hyprcapture.record_toggle("fullscreen")
		end)
	)

	-- Wallpaper & Matugen theme picker
	hl.bind("c", run_and_reset(hl.dsp.exec_cmd("wallpaper-picker --static")))
	hl.bind("SHIFT + c", run_and_reset(hl.dsp.exec_cmd("wallpaper-picker --live")))
	hl.bind("SHIFT + w", hl.dsp.exec_cmd("wallpaper-picker --random"))

	-- Session lock
	hl.bind("l", run_and_reset(hl.dsp.exec_cmd(locker)))

	-- Window sub-mode (<leader>w)
	hl.bind("w", function()
		enter_mode("WINDOW")
	end)

	hl.bind("BackSpace", function()
		enter_mode("NORMAL")
	end)
	bind_exit_keys()
end)

--------------------------------------------
---- WINDOW MODE (Move, Resize, Split) -----
--------------------------------------------
hl.define_submap("WINDOW", function()
	-- Move active window
	hl.bind("h", hl.dsp.window.move({ direction = "left" }))
	hl.bind("j", hl.dsp.window.move({ direction = "down" }))
	hl.bind("k", hl.dsp.window.move({ direction = "up" }))
	hl.bind("l", hl.dsp.window.move({ direction = "right" }))

	-- Resize active window (repeating while held or tapped repeatedly)
	hl.bind("SHIFT + h", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
	hl.bind("SHIFT + j", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })
	hl.bind("SHIFT + k", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
	hl.bind("SHIFT + l", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })

	-- Move active window to workspace 1..10
	for i = 1, 10 do
		hl.bind(tostring(i % 10), hl.dsp.window.move({ workspace = i }))
	end

	-- Move active window to workspace left or right
	hl.bind("comma", hl.dsp.window.move({ workspace = "r-1" }))
	hl.bind("period", hl.dsp.window.move({ workspace = "r+1" }))

	-- Split, float, scratchpad, close
	hl.bind("s", hl.dsp.layout("togglesplit"))
	hl.bind("f", hl.dsp.window.float({ action = "toggle" }))
	hl.bind("m", hl.dsp.window.move({ workspace = "special:magic" }))
	hl.bind("d", hl.dsp.window.close())

	hl.bind("BackSpace", function()
		enter_mode("NORMAL")
	end)
	bind_exit_keys()
end)

--------------------------------------------
---- GLOBAL MOUSE & HARDWARE MEDIA KEYS ----
--------------------------------------------

-- Scroll through existing workspaces with Win + scroll
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { submap_universal = true })
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { submap_universal = true })

-- Move/resize windows with Win + LMB/RMB dragging
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true, submap_universal = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true, submap_universal = true })

-- Dedicated Print key shortcuts
hl.bind("Print", function()
	hl.plugin.hyprcapture.open_editor()
end, { submap_universal = true })
hl.bind("SHIFT + Print", function()
	hl.plugin.hyprcapture.open("fullscreen")
end, { submap_universal = true })
hl.bind("ALT + Print", function()
	hl.plugin.hyprcapture.record_toggle()
end, { submap_universal = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true, submap_universal = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true, submap_universal = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true, submap_universal = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true, submap_universal = true }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),
	{ locked = true, repeating = true, submap_universal = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),
	{ locked = true, repeating = true, submap_universal = true }
)

-- Media playback (playerctl)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, submap_universal = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, submap_universal = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, submap_universal = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, submap_universal = true })
