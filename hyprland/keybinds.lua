local mainMod = "SUPER" -- Sets "Windows" key as main modifier

---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal = "ghostty"
local fileManager = "nemo"
local menu = "hyprlauncher"
local browser = "brave"

-- closeWindowBind:set_enabled(false)
-- hl.bind(
-- 	mainMod .. " + M",
-- 	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
-- )
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move window to workspace [0-9]
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind("ALT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Applications

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(menu))

-- Lock screen
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))

-- Focus: Super + H/J/K/L

hl.bind(mainMod .. " + H", function()
	local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
	if ws and ws.tiled_layout == "monocle" then
		hl.dispatch(hl.dsp.layout("cycleprev"))
	else
		hl.dispatch(hl.dsp.focus({ direction = "left" }))
	end
end)

hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + L", function()
	local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
	if ws and ws.tiled_layout == "monocle" then
		hl.dispatch(hl.dsp.layout("cyclenext"))
	else
		hl.dispatch(hl.dsp.focus({ direction = "right" }))
	end
end)

hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))

-- Move window: Alt + H/J/K/L

hl.bind("ALT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind("ALT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind("ALT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind("ALT + L", hl.dsp.window.move({ direction = "right" }))

-- Workspace navigation

hl.bind(mainMod .. " + comma", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + period", hl.dsp.focus({ workspace = "r+1" }))

-- Move window to previous/next workspace

hl.bind("ALT + comma", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("ALT + period", hl.dsp.window.move({ workspace = "r+1" }))

-- Toggle split

hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))

-- Super + Tab: cycle through windows

hl.bind(mainMod .. " + Tab", function()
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
end)

-- Screenshots & Screen Recording (HyprCapture)
hl.bind("Print", function()
	hl.plugin.hyprcapture.open_editor()
end)
hl.bind("SHIFT + Print", function()
	hl.plugin.hyprcapture.open("fullscreen")
end)
hl.bind("ALT + Print", function()
	hl.plugin.hyprcapture.record_toggle()
end)

-- Screenshots & Screen Recording (HyprCapture)
hl.bind(mainMod .. " + m", function()
	hl.plugin.hyprcapture.open_editor()
end)
hl.bind(mainMod .. " + SHIFT + m", function()
	hl.plugin.hyprcapture.record_toggle()
end)

-- Wallpaper & Theme Picker (Rofi + wallr + Matugen)
hl.bind(mainMod .. " + w", hl.dsp.exec_cmd("wallpaper-picker --static"))
hl.bind("ALT + w", hl.dsp.exec_cmd("wallpaper-picker --live"))
hl.bind(mainMod .. " + SHIFT + w", hl.dsp.exec_cmd("wallpaper-picker --random"))
