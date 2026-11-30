local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.font = wezterm.font("Cascadia Mono")
if wezterm.target_triple:find("apple") then
  config.font_size = 14
else
  config.font_size = 12
end
config.harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' }

config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

local function scheme_for_appearance(appearance)
	if appearance:find("Dark") then
		return {
			color_scheme = "Catppuccin Mocha",
			tab_bar = {
				background = "#181825",
				active_tab = {
					bg_color = "#cba6f7",
					fg_color = "#11111b",
				},
				inactive_tab = {
					bg_color = "#313244",
					fg_color = "#6c7086",
				},
				inactive_tab_hover = {
					bg_color = "#313244",
					fg_color = "#cdd6f4",
				},
				new_tab = {
					bg_color = "#181825",
					fg_color = "#6c7086",
				},
				new_tab_hover = {
					bg_color = "#cba6f7",
					fg_color = "#11111b",
				},
			},
		}
	else
		return {
			color_scheme = "Catppuccin Latte",
			tab_bar = {
				background = "#e6e9ef",
				active_tab = {
					bg_color = "#8839ef",
					fg_color = "#eff1f5",
				},
				inactive_tab = {
					bg_color = "#ccd0da",
					fg_color = "#9ca0b0",
				},
				inactive_tab_hover = {
					bg_color = "#ccd0da",
					fg_color = "#4c4f69",
				},
				new_tab = {
					bg_color = "#eff1f5",
					fg_color = "#9ca0b0",
				},
				new_tab_hover = {
					bg_color = "#8839ef",
					fg_color = "#eff1f5",
				},
			},
		}
	end
end

local scheme = scheme_for_appearance(wezterm.gui.get_appearance())
config.color_scheme = scheme.color_scheme
config.colors = { tab_bar = scheme.tab_bar }
config.set_environment_variables = {
	TERMINAL_THEME = scheme.color_scheme:find("Latte") and "light" or "dark",
	WSLENV = "TERMINAL_THEME",
}
config.warn_about_missing_glyphs = false
config.enable_scroll_bar = true
config.window_decorations = "RESIZE"

local act = wezterm.action

config.keys = {
	{ key = "Enter", mods = "ALT", action = act.DisableDefaultAssignment },
}

if wezterm.target_triple:find("windows") then
	local program_files = os.getenv("ProgramFiles") or "C:\\Program Files"
	config.default_domain = "local"
	config.default_prog = { program_files .. "\\Git\\bin\\bash.exe", "-l" }

	local wsl_domains = wezterm.default_wsl_domains()
	for _, domain in ipairs(wsl_domains) do
		domain.default_prog = { "bash", "-l" }
	end
	config.wsl_domains = wsl_domains

	table.insert(config.keys, {
		key = "g",
		mods = "LEADER",
		action = act.SpawnTab("DefaultDomain"),
	})
	if #wsl_domains > 0 then
		table.insert(config.keys, {
			key = "w",
			mods = "LEADER",
			action = act.SpawnTab({ DomainName = wsl_domains[1].name }),
		})
	end
end

return config
