-- ============================================================================
-- 1. LEADER & CORE OPTIONS
-- ============================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.updatetime = 500
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.termguicolors = true
opt.cursorline = true
opt.scrolloff = 8
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.completeopt = { "menu", "menuone", "noselect" }
opt.confirm = true

-- ============================================================================
-- 2. NATIVE PACKAGE MANAGER (vim.pack - Neovim 0.12+)
-- ============================================================================
vim.pack.add({
	-- Colorscheme
	{ src = "https://github.com/catppuccin/nvim", name = "catppuccin" },

	-- Treesitter
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },

	-- LSP & Tooling
	{ src = "https://github.com/williamboman/mason.nvim" },
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/mrcjkb/rustaceanvim" },

	-- Quality of Life (mini.nvim ecosystem)
	{ src = "https://github.com/echasnovski/mini.nvim" },

	--EZZ formatting
	{ src = "https://github.com/stevearc/conform.nvim" },

	--NOTE do :lua require("blink.cmp").build():wait(60000) once to build blink
	--EZZ completions
	{ src = "https://github.com/Saghen/blink.cmp" },
	{ src = "https://github.com/Saghen/blink.lib" },

	--codesnap because why the fuck not?
	{ src = "https://github.com/michaelrommel/nvim-silicon" },
})

-- ============================================================================
-- 3. COLORSCHEME (Catppuccin)
-- ============================================================================
require("catppuccin").setup({
	flavour = "mocha", -- latte, frappe, macchiato, mocha
	transparent_background = true,
	integrations = {
		treesitter = true,
		mason = true,
		mini = { enabled = true },
		native_lsp = {
			enabled = true,
			underlines = {
				errors = { "undercurl" },
				hints = { "undercurl" },
				warnings = { "undercurl" },
				information = { "undercurl" },
			},
		},
	},
})
vim.cmd.colorscheme("catppuccin")

-- ============================================================================
-- 4. TREESITTER
-- ============================================================================
require("nvim-treesitter").setup({
	-- Optional custom parser install dir (defaults to stdpath('data') .. '/site')
})

local parsers = {
	"lua",
	"vim",
	"vimdoc",
	"rust",
	"c",
	"cpp",
	"toml",
	"markdown",
	"markdown_inline",
}

-- Install missing parsers once available
vim.defer_fn(function()
	require("nvim-treesitter").install(parsers)
end, 100)

-- Enable Treesitter highlighting & indentation for filetypes with installed parsers
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserTreesitterInit", { clear = true }),
	callback = function(ev)
		if ev.match == "minifiles" or ev.match == "minipick" or vim.bo[ev.buf].buftype ~= "" then
			return
		end
		local lang = vim.treesitter.language.get_lang(ev.match) or ev.match
		if pcall(vim.treesitter.language.add, lang) then
			pcall(vim.treesitter.start, ev.buf, lang)
			pcall(function()
				vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end)
		end
	end,
})

-- Open file or enter directory with <CR> in mini.files
vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesBufferCreate",
	group = vim.api.nvim_create_augroup("UserMiniFiles", { clear = true }),
	callback = function(args)
		vim.keymap.set("n", "<CR>", function()
			local fs_entry = require("mini.files").get_fs_entry()
			require("mini.files").go_in({ close_on_file = true })
			if fs_entry and fs_entry.fs_type == "file" then
				require("mini.files").close()
			end
		end, { buffer = args.data.buf_id, desc = "Open file or directory" })
	end,
})

-- ============================================================================
-- 5. MASON & LSP CONFIGURATION (lua_ls, clangd, rustaceanvim)
-- ============================================================================
require("mason").setup({
	ui = {
		border = "rounded",
		icons = {
			package_installed = "✓",
			package_pending = "➜",
			package_uninstalled = "✗",
		},
	},
})

-- Auto-install required LSP servers via Mason if missing
local ensure_installed = { "lua-language-server", "clangd" }
local mr = require("mason-registry")
mr.refresh(function()
	for _, tool in ipairs(ensure_installed) do
		local p = mr.get_package(tool)
		if not p:is_installed() then
			p:install()
		end
	end
end)

-- Configure rustaceanvim BEFORE opening Rust files (it manages rust-analyzer itself)
vim.g.rustaceanvim = {
	server = {
		default_settings = {
			["rust-analyzer"] = {
				cargo = { allFeatures = true },
				checkOnSave = true,
				check = { command = "clippy" },
			},
		},
	},
}

-- Native Neovim 0.11+ / 0.12+ LSP Configuration (pulls defaults from nvim-lspconfig)
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			diagnostics = { globals = { "vim" } },
			workspace = {
				checkThirdParty = false,
				library = vim.api.nvim_get_runtime_file("", true),
			},
			telemetry = { enable = false },
		},
	},
})

vim.lsp.config("clangd", {
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=iwyu",
		"--completion-style=detailed",
	},
})

-- Enable only lua_ls and clangd (do NOT enable rust_analyzer here; rustaceanvim handles it)
vim.lsp.enable({ "lua_ls", "clangd" })

-- Universal LSP Keymaps on LspAttach
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
	callback = function(ev)
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = "LSP: " .. desc })
		end

		map("gd", vim.lsp.buf.definition, "Goto Definition")
		map("gD", vim.lsp.buf.declaration, "Goto Declaration")
		map("gr", vim.lsp.buf.references, "Goto References")
		map("gi", vim.lsp.buf.implementation, "Goto Implementation")
		map("K", vim.lsp.buf.hover, "Hover Documentation")
		map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
		map("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
		map("<leader>f", function()
			vim.lsp.buf.format({ async = true })
		end, "Format Buffer")
		map("[d", function()
			vim.diagnostic.jump({ count = -1 })
		end, "Previous Diagnostic")
		map("]d", function()
			vim.diagnostic.jump({ count = 1 })
		end, "Next Diagnostic")
		map("<leader>e", vim.diagnostic.open_float, "Line Diagnostics")
	end,
})

-- ============================================================================
-- 6. MINI.NVIM QUALITY OF LIFE SUITE
-- ============================================================================
-- Editing & Text Objects
require("mini.ai").setup() -- Enhanced a/i textobjects (e.g., va), yinq)
require("mini.surround").setup() -- Add/delete/replace surroundings (sa, sd, sr)
require("mini.pairs").setup() -- Auto-close brackets & quotes
require("mini.comment").setup() -- Comment lines/blocks with gc
require("mini.starter").setup() -- Comment lines/blocks with gc

local function greeting()
	local hour = tonumber(os.date("%H"))
	if hour < 5 then
		return "Good night, saxam"
	elseif hour < 12 then
		return "Good morning, saxam"
	elseif hour < 17 then
		return "Good afternoon, saxam"
	elseif hour < 21 then
		return "Good evening, saxam"
	else
		return "Good night, saxam"
	end
end
local starter = require("mini.starter")

starter.setup({
	evaluate_single = true,
	header = table.concat({
		[[    /\_/\                                         ]],
		[[   ( o.o )   ▄▀▀▀ ▄▀▀▄ ▀▀█▀▀ ▄   ▄ ▄▄▄ ▄▄   ▄▄    ]],
		[[    > ^ <    █    █▄▄█   █   █   █  █  █ █ █ █    ]],
		[[             ▀▄▄▄ █  █   █    ▀▄▀  ▄▄▄ █  █  █    ]],
		[[                                                  ]],
		"              " .. greeting(),
	}, "\n"),

	items = {
		starter.sections.recent_files(5, true),
		{
			{ name = "New file", action = "ene | startinsert", section = "Actions" },
			{ name = "Find file", action = "Pick files", section = "Actions" }, -- swap for your picker if not mini.pick
			{ name = "Config", action = "edit $MYVIMRC", section = "Actions" },
			{ name = "Quit", action = "qall", section = "Actions" },
		},
	},

	content_hooks = {
		starter.gen_hook.adding_bullet(" "),
		starter.gen_hook.aligning("center", "center"),
	},

	footer = "", -- kills the default keybind hints
})

-- Navigation & Fuzzy Finding
require("mini.pick").setup() -- Fast fuzzy finder (files, grep, buffers)
require("mini.files").setup() -- Column-based file explorer

-- Enable Treesitter highlighting & indentation (skip special/UI filetypes)
local ts_ignore_filetypes = {
	"minifiles",
	"minipick",
	"mason",
	"help",
	"lazy",
	"TelescopePrompt",
}

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
	callback = function(ev)
		if vim.tbl_contains(ts_ignore_filetypes, ev.match) then
			return
		end
		if vim.bo[ev.buf].buftype ~= "" then
			return
		end

		local lang = vim.treesitter.language.get_lang(ev.match) or ev.match
		if pcall(vim.treesitter.language.add, lang) then
			local ok = pcall(vim.treesitter.start, ev.buf, lang)
			if ok then
				pcall(function()
					vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end)
			end
		end
	end,
})

-- Autocompletion & Snippets
-- require("mini.completion").setup({
-- 	delay = { completion = 10, info = 100, signature = 10 },
-- 	window = {
-- 		info = { border = "rounded" },
-- 		signature = { border = "rounded" },
-- 	},
-- 	lsp_completion = {
-- 		source_func = "omnifunc",
-- 		auto_setup = true,
-- 	},
-- })
require("blink.cmp").setup({
	fuzzy = {
		implementation = "prefer_rust_with_warning",
	},

	keymap = {
		preset = "none",
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
		["<CR>"] = { "accept", "fallback" },
		["<C-e>"] = { "hide", "fallback" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
	},

	completion = {
		list = {
			selection = {
				preselect = true,
				auto_insert = false,
			},
		},
		menu = {
			border = "rounded",
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 100,
			window = {
				border = "rounded",
			},
		},
	},

	signature = {
		enabled = true,
		window = {
			border = "rounded",
		},
	},
})

-- UI, Statusline, Icons & Keybind Hints
require("mini.icons").setup()
require("mini.statusline").setup({ use_icons = true })
require("mini.indentscope").setup({ symbol = "│" })

local hipatterns = require("mini.hipatterns")
hipatterns.setup({
	highlighters = {
		fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
		hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
		todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
		note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
		hex_color = hipatterns.gen_highlighter.hex_color(),
	},
})

local miniclue = require("mini.clue")
miniclue.setup({
	triggers = {
		{ mode = "n", keys = "<Leader>" },
		{ mode = "x", keys = "<Leader>" },
		{ mode = "n", keys = "g" },
		{ mode = "n", keys = "[" },
		{ mode = "n", keys = "]" },
	},
	clues = {
		miniclue.gen_clues.builtin_completion(),
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		{ mode = "n", keys = "<Leader>s", desc = "+Search" },
		{ mode = "n", keys = "<Leader>c", desc = "+Code" },
	},
})

-- ============================================================================
-- 7. GENERAL KEYMAPS & AUTOCOMMANDS
-- ============================================================================
-- Clear search highlights with Esc & quick command entry
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("n", ";", ":")

-- Better window navigation
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

--Move files
local map = vim.keymap.set
map("n", "K", ":m .-2<CR>==", { silent = true, desc = "Move line up" })
map("n", "J", ":m .+1<CR>==", { silent = true, desc = "Move line down" })
map("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })
map("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
-- Mini.pick & Mini.files keymaps
vim.keymap.set("n", "<leader>sf", "<cmd>Pick files<CR>", { desc = "Search Files" })
vim.keymap.set("n", "<leader>sg", "<cmd>Pick grep_live<CR>", { desc = "Search Grep" })
vim.keymap.set("n", "<leader>sb", "<cmd>Pick buffers<CR>", { desc = "Search Buffers" })
vim.keymap.set("n", "<leader>sh", "<cmd>Pick help<CR>", { desc = "Search Help" })
vim.keymap.set("n", "<C-n>", function()
	local MiniFiles = require("mini.files")
	if not MiniFiles.close() then
		local buf_path = vim.api.nvim_buf_get_name(0)
		local target = vim.fn.filereadable(buf_path) == 1 and buf_path or vim.fn.getcwd()
		MiniFiles.open(target, false)
		vim.defer_fn(function()
			MiniFiles.reveal_cwd()
		end, 20)
	end
end, { desc = "Toggle mini.files explorer" })

-- Navigate completion menu with Tab / Shift-Tab, confirm with Enter
vim.keymap.set("i", "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-n>"
	end
	return "<Tab>"
end, { expr = true, desc = "Next completion item" })

vim.keymap.set("i", "<S-Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-p>"
	end
	return "<S-Tab>"
end, { expr = true, desc = "Previous completion item" })

vim.keymap.set("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-y>"
	end
	return "<CR>"
end, { expr = true, desc = "Confirm completion item" })

--Update plugins
vim.keymap.set("n", "<leader>pu", function()
	vim.pack.update()
end, { desc = "Update plugins" })
-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})

--Format on save
require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		rust = { "rustfmt", lsp_format = "fallback" },
	},
	format_on_save = {
		timeout_ms = 500,
		lsp_format = "fallback",
	},
})

-- ============================================================================
-- 8. DIAGNOSTICS POP-UP & ROUNDED BORDERS
-- ============================================================================
vim.diagnostic.config({
	virtual_text = false,
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = "if_many",
		header = "",
		prefix = "",
	},
})

vim.api.nvim_create_autocmd("CursorHold", {
	group = vim.api.nvim_create_augroup("DiagnosticPopup", { clear = true }),
	callback = function()
		if vim.fn.mode() ~= "n" then
			return
		end
		if vim.bo.filetype == "minifiles" or vim.bo.filetype == "minipick" then
			return
		end

		vim.diagnostic.open_float({
			focusable = false,
			close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
			border = "rounded",
			source = "if_many",
			prefix = " ",
			scope = "line",
		})
	end,
})

-- Rounded borders for hover & signature help (Neovim 0.11+ / 0.12+)
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspRoundedBorders", { clear = true }),
	callback = function(ev)
		vim.keymap.set("n", "K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end, { buffer = ev.buf, desc = "LSP: Hover Documentation" })

		vim.keymap.set({ "n", "i" }, "<C-k>", function()
			vim.lsp.buf.signature_help({ border = "rounded" })
		end, { buffer = ev.buf, desc = "LSP: Signature Help" })
	end,
})

-- ============================================================================
-- 9. FLOATING TERMINAL (Rounded Border)
-- ============================================================================
local float_term = { buf = nil, win = nil }

local function open_float_win(buf)
	local width = math.floor(vim.o.columns * 0.85)
	local height = math.floor(vim.o.lines * 0.8)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	return vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
	})
end

local function toggle_float_term(cmd)
	if not cmd and float_term.win and vim.api.nvim_win_is_valid(float_term.win) then
		vim.api.nvim_win_close(float_term.win, true)
		float_term.win = nil
		return
	end

	-- If running a new command, recreate the buffer so output stays clean
	if cmd and float_term.buf and vim.api.nvim_buf_is_valid(float_term.buf) then
		vim.api.nvim_buf_delete(float_term.buf, { force = true })
		float_term.buf = nil
	end

	local buf_valid = float_term.buf and vim.api.nvim_buf_is_valid(float_term.buf)
	if not buf_valid then
		float_term.buf = vim.api.nvim_create_buf(false, true)
	end

	if not float_term.win or not vim.api.nvim_win_is_valid(float_term.win) then
		float_term.win = open_float_win(float_term.buf)
	else
		vim.api.nvim_set_current_win(float_term.win)
		vim.api.nvim_win_set_buf(float_term.win, float_term.buf)
	end

	if not buf_valid then
		vim.fn.jobstart(cmd or vim.o.shell, { term = true })
	end

	vim.cmd("startinsert")
end

-- ============================================================================
-- 10. CODE RUNNER (NvChad style)
-- ============================================================================
local function run_code()
	vim.cmd("silent! write")
	local ft = vim.bo.filetype
	local file = vim.fn.expand("%:p")
	local file_no_ext = vim.fn.expand("%:p:r")
	local dir = vim.fn.expand("%:p:h")

	local runners = {
		lua = "lua " .. vim.fn.shellescape(file),
		python = "python3 " .. vim.fn.shellescape(file),
		sh = "sh " .. vim.fn.shellescape(file),
		bash = "bash " .. vim.fn.shellescape(file),
		zsh = "zsh " .. vim.fn.shellescape(file),
		go = "go run " .. vim.fn.shellescape(file),
		rust = "cd " .. vim.fn.shellescape(dir) .. " && cargo run",
		c = "gcc "
			.. vim.fn.shellescape(file)
			.. " -o "
			.. vim.fn.shellescape(file_no_ext)
			.. " && "
			.. vim.fn.shellescape(file_no_ext),
		cpp = "g++ -std=c++20 "
			.. vim.fn.shellescape(file)
			.. " -o "
			.. vim.fn.shellescape(file_no_ext)
			.. " && "
			.. vim.fn.shellescape(file_no_ext),
	}

	local cmd = runners[ft]
	if not cmd then
		vim.notify("No code runner configured for filetype: " .. ft, vim.log.levels.WARN)
		return
	end

	toggle_float_term(cmd)
end

vim.keymap.set({ "t", "n" }, "<leader>t", function()
	toggle_float_term()
end, { desc = "Toggle floating terminal" })
vim.keymap.set("n", "\\", run_code, { desc = "Run current file" })

-- ============================================================================
-- 11. Code Snap
-- ============================================================================

local home = vim.env.HOME

require("nvim-silicon").setup({
	font = "CaskaydiaCoveNerdFont=20",
	theme = home .. "/dotfiles/bat/.config/bat/themes/catppuccin-mocha.tmtheme",
	output = function()
		local dir = home .. "/Pictures/Codesnaps"
		vim.fn.mkdir(dir, "p")
		return string.format("%s/snap_%s.png", dir, os.date("%Y-%m-%d_%H-%M-%S"))
	end,
	background = "#1e1e2e",
	window_title = function()
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":t")
		return name ~= "" and name or "[No Name]"
	end,
	to_clipboard = true,
})

vim.keymap.set("v", "<leader>sc", ":Silicon<CR>", { desc = "Snapshot Code" })
