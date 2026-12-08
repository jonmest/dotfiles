-- ~/.wezterm.lua
local wezterm = require("wezterm")
local mux = wezterm.mux

wezterm.on("gui-startup", function(cmd)
	local tab, pane, window = mux.spawn_window(cmd or {})
	window:gui_window():maximize()
end)

return {
	-- ---------- Core look ----------
	font = wezterm.font_with_fallback({
		{ family = "Iosevka Term", weight = "Regular" }, -- "Iosevka Term Slab" for the slab cut; Light/Thin for lighter
		"JetBrainsMono Nerd Font", -- fallback for nerd-font glyphs/icons
	}),
	italic_font = wezterm.font("Iosevka Term", { style = "Italic" }),
	harfbuzz_features = { "calt", "liga", "ss01", "ss02", "ss03" },
	font_size = 12.0,
	line_height = 1.0,
	cell_width = 1.0,

	-- Warm One Dark palette (warm charcoal + purple/gold/amber accents)
	colors = {
		foreground = "#d4d4d4",
		background = "#282828",
		cursor_bg = "#c678dd",
		cursor_fg = "#282828",
		cursor_border = "#c678dd",
		selection_bg = "#473e4c",
		selection_fg = "#d4d4d4",
		ansi = {
			"#3c3836", -- black
			"#e06c75", -- red
			"#98c379", -- green
			"#e5c07b", -- yellow
			"#61afef", -- blue
			"#c678dd", -- magenta
			"#56b6c2", -- cyan
			"#d4d4d4", -- white
		},
		brights = {
			"#5c6370", -- bright black
			"#eb858d", -- bright red
			"#aed492", -- bright green
			"#f0cf8e", -- bright yellow
			"#7cc0f7", -- bright blue
			"#d89be8", -- bright magenta
			"#73cbd6", -- bright cyan
			"#f0ece6", -- bright white
		},
		tab_bar = {
			background = "#1f1f1f",
			active_tab = {
				bg_color = "#282828",
				fg_color = "#e5c07b",
			},
			inactive_tab = {
				bg_color = "#1f1f1f",
				fg_color = "#7a7571",
			},
			inactive_tab_hover = {
				bg_color = "#32302f",
				fg_color = "#d4d4d4",
			},
			new_tab = {
				bg_color = "#1f1f1f",
				fg_color = "#7a7571",
			},
			new_tab_hover = {
				bg_color = "#32302f",
				fg_color = "#c678dd",
			},
		},
	},

	window_background_opacity = 0.95,
	macos_window_background_blur = 20, -- frosted glass effect (macOS; no-op on Linux)
	enable_tab_bar = true,
	hide_tab_bar_if_only_one_tab = false,
	use_fancy_tab_bar = false,
	window_decorations = "RESIZE",
	tab_bar_at_bottom = false,
	show_new_tab_button_in_tab_bar = true,

	-- ---------- Quality of Life ----------
	check_for_updates = false,
	scrollback_lines = 5000,
	automatically_reload_config = true,
	adjust_window_size_when_changing_font_size = false,
	window_padding = {
		left = 16,
		right = 16,
		top = 12,
		bottom = 16,
	},
	cursor_blink_rate = 500,
	default_cursor_style = "BlinkingBlock",

	-- ---------- Key bindings ----------
	keys = {
		-- New tab
		{ key = "t", mods = "CTRL|SHIFT", action = wezterm.action({ SpawnTab = "CurrentPaneDomain" }) },
		-- Split horizontally / vertically
		{
			key = "|",
			mods = "CTRL|SHIFT",
			action = wezterm.action({ SplitHorizontal = { domain = "CurrentPaneDomain" } }),
		},
		{
			key = "_",
			mods = "CTRL|SHIFT",
			action = wezterm.action({ SplitVertical = { domain = "CurrentPaneDomain" } }),
		},
		-- Pane navigation uses WezTerm's built-in defaults (CTRL+SHIFT+Arrows)
		-- Close pane/tab
		{ key = "w", mods = "CTRL|SHIFT", action = wezterm.action({ CloseCurrentPane = { confirm = true } }) },
		-- Quick reload config
	},

	-- ---------- Behavior ----------
	enable_kitty_graphics = true, -- enables inline image protocol for neovim plugins etc
	warn_about_missing_glyphs = false,
	enable_wayland = false,
}
