-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = "catppuccin",

	-- hl_override = {
	-- 	Comment = { italic = true },
	-- 	["@comment"] = { italic = true },
	-- },
	hl_override = {
		Comment = {
			fg = "#bac2de",
			italic = false,
		},
		["@comment"] = {
			fg = "#bac2de",
			italic = false,
		},
	},
}

M.nvdash = { load_on_startup = true }
-- M.ui = {
--       tabufline = {
--          lazyload = false
--      }
--}
M.ui = {
	-- keep your existing theme or other ui settings here
	statusline = {
		separator_style = "round",
	},
}

return M
