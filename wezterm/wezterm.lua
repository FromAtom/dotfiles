local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.front_end = "WebGpu"
config.check_for_updates = false

config.initial_rows = 40
config.initial_cols = 120
config.color_scheme = "Dracula+"
config.font = wezterm.font("HackGen Console NF", { weight = "Regular", stretch = "Normal", style = "Normal" })
config.font_size = 18.0
config.use_ime = true
config.enable_scroll_bar = true
config.window_background_opacity = 0.9
config.macos_window_background_blur = 20
config.window_decorations = "RESIZE"
config.use_fancy_tab_bar = true
config.colors = {
  tab_bar = {
    inactive_tab_edge = "none",
  },
}

return config
