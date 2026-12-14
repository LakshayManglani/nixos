{ pkgs, ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    extraConfig = ''
      -- 1. Load Hyprland's built-in default config
      require("${pkgs.hyprland}/share/hypr/hyprland.lua")

      -- 2. Unbind conflicting defaults (exact case match required)
      hl.unbind("SUPER + Q") -- stop default terminal
      hl.unbind("SUPER + R") -- stop default launcher
      hl.unbind("SUPER + J") -- stop default togglesplit

      -- 3. Local variables for this file's scope
      local mainMod = "SUPER"
      local terminal = "kitty"
      local browser = "firefox"
      local menu = "hyprlauncher"

      -- 4. App & window shortcuts
      hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
      hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
      hl.bind(mainMod .. " + space",  hl.dsp.exec_cmd(menu))
      hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browser))

      -- 5. Switch workspaces left/right (Super + < / >)
      hl.bind(mainMod .. " + comma",  hl.dsp.focus({ workspace = "r-1" }))
      hl.bind(mainMod .. " + period", hl.dsp.focus({ workspace = "r+1" }))

      -- 6. Move active window to left/right workspace (Alt + < / >)
      hl.bind("ALT + comma",  hl.dsp.window.move({ workspace = "r-1" }))
      hl.bind("ALT + period", hl.dsp.window.move({ workspace = "r+1" }))

      -- 7. Move window focus with Super + H/J/K/L
   --   hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H", function()
  local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
  if ws and ws.tiled_layout == "monocle" then
    hl.dispatch(hl.dsp.layout("cycleprev"))
  else
    hl.dispatch(hl.dsp.focus({ direction = "left" }))
  end
end)

hl.bind(mainMod .. " + L", function()
  local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
  if ws and ws.tiled_layout == "monocle" then
    hl.dispatch(hl.dsp.layout("cyclenext"))
  else
    hl.dispatch(hl.dsp.focus({ direction = "right" }))
  end
end)
      hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
    --  hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

      -- 8. Move active window in direction with Alt + H/J/K/L
      hl.bind("ALT + H", hl.dsp.window.move({ direction = "left" }))
      hl.bind("ALT + J", hl.dsp.window.move({ direction = "down" }))
      hl.bind("ALT + K", hl.dsp.window.move({ direction = "up" }))
      hl.bind("ALT + L", hl.dsp.window.move({ direction = "right" }))

      -- 9. Move active window to workspaces 1–10 with Alt + [1-9, 0]
      -- (Super + [1-9, 0] workspace switching is already loaded from the default config)
      for i = 1, 10 do
          local key = i % 10
          hl.bind("ALT + " .. key, hl.dsp.window.move({ workspace = i }))
      end

      hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))

      hl.bind(mainMod .. " + Tab", function()
        local layouts = { "dwindle", "master", "scrolling", "monocle" }
        local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
        if not ws then return end

        local next_layout = layouts[1]
        for i = 1, #layouts do
          if layouts[i] == ws.tiled_layout then
            next_layout = layouts[(i % #layouts) + 1]
            break
          end
        end

        hl.workspace_rule({ workspace = ws.name, layout = next_layout })
      end)
    '';
  };
}
