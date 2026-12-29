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

local cat_logo = table.concat({
	[[    /\_/\                                         ]],
	[[   ( o.o )   ▄▀▀▀ ▄▀▀▄ ▀▀█▀▀ ▄   ▄ ▄▄▄ ▄▄   ▄▄    ]],
	[[    > ^ <    █    █▄▄█   █   █   █  █  █ █ █ █    ]],
	[[             ▀▄▄▄ █  █   █    ▀▄▀  ▄▄▄ █  █  █    ]],
	[[                                                  ]],
	"              " .. greeting(),
}, "\n")

-- ============================================================================
-- 2. BOOTSTRAP lazy.nvim
-- ============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- ============================================================================
-- 3. PLUGINS (lazy.nvim)
-- ============================================================================
require("lazy").setup({
	ui = { border = "rounded" },

	-- Colorscheme
	{
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000,
		config = function()
			require("catppuccin").setup({
				flavour = "mocha",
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
		end,
	},

	-- Treesitter
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").setup({})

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

			vim.defer_fn(function()
				require("nvim-treesitter").install(parsers)
			end, 100)

			local ts_ignore = {
				"oil",
				"minipick",
				"mason",
				"help",
				"lazy",
				"dashboard",
				"TelescopePrompt",
			}

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("UserTreesitterInit", { clear = true }),
				callback = function(ev)
					if vim.tbl_contains(ts_ignore, ev.match) or vim.bo[ev.buf].buftype ~= "" then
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
		end,
	},

	-- LSP & Tooling
	{
		"williamboman/mason.nvim",
		config = function()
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

			local ensure_installed = { "lua-language-server", "clangd" }
			local mr = require("mason-registry")
			mr.refresh(function()
				for _, tool in ipairs(ensure_installed) do
					local p = mr.get_package(tool)
					if not p:is_installed() and not p:is_installing() then
						p:install()
					end
				end
			end)
		end,
	},

	{
		"neovim/nvim-lspconfig",
		dependencies = { "williamboman/mason.nvim" },
		config = function()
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

			-- Do NOT enable rust_analyzer here; rustaceanvim handles it
			vim.lsp.enable({ "lua_ls", "clangd" })
		end,
	},

	{
		"mrcjkb/rustaceanvim",
		version = "^5",
		lazy = false,
		init = function()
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
		end,
	},

	-- Dashboard / Starter (snacks.nvim dashboard)
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			dashboard = {
				enabled = true,
				preset = {
					header = cat_logo,
					keys = {
						{ icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
						{ icon = " ", key = "f", desc = "Find file", action = ":Pick files" },
						{ icon = " ", key = "r", desc = "Recent files", action = ":Pick oldfiles" },
						{ icon = " ", key = "c", desc = "Config", action = ":edit $MYVIMRC" },
						{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
					},
				},
				sections = {
					{ section = "header" },
					{ section = "keys", gap = 1, padding = 1 },
					{ section = "startup" },
				},
			},
		},
	},

	-- File manager (oil.nvim)
	{
		"stevearc/oil.nvim",
		dependencies = { "echasnovski/mini.icons" },
		lazy = false,
		config = function()
			require("oil").setup({
				default_file_explorer = true,
				delete_to_trash = true,
				skip_confirm_for_simple_edits = true,
				view_options = {
					show_hidden = true,
				},
				float = {
					padding = 2,
					max_width = 90,
					max_height = 30,
					border = "rounded",
				},
				keymaps = {
					["<C-s>"] = false,
					["<C-h>"] = false,
					["<C-l>"] = false,
					["q"] = "actions.close",
				},
			})
		end,
	},

	-- mini.nvim ecosystem (starter removed in favor of snacks.dashboard; files in favor of oil.nvim)
	{
		"echasnovski/mini.nvim",
		version = false,
		config = function()
			require("mini.ai").setup()
			require("mini.surround").setup()
			require("mini.pairs").setup()
			require("mini.comment").setup()
			require("mini.pick").setup()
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
		end,
	},

	-- Formatting
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		config = function()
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
		end,
	},

	-- Completions
	{
		"Saghen/blink.cmp",
		version = "*",
		dependencies = { "Saghen/blink.lib" },
		config = function()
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
					menu = { border = "rounded" },
					documentation = {
						auto_show = true,
						auto_show_delay_ms = 100,
						window = { border = "rounded" },
					},
				},
				signature = {
					enabled = true,
					window = { border = "rounded" },
				},
			})
		end,
	},

	-- Code snapshots
	{
		"michaelrommel/nvim-silicon",
		cmd = "Silicon",
		config = function()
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
		end,
	},
})

-- ============================================================================
-- 4. KEYMAPS & AUTOCOMMANDS
-- ============================================================================
local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", ";", ":")

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Move lines (kept off K/J so LSP hover & join stay intact)
map("n", "<M-k>", ":m .-2<CR>==", { silent = true, desc = "Move line up" })
map("n", "<M-j>", ":m .+1<CR>==", { silent = true, desc = "Move line down" })
map("v", "<M-k>", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })
map("v", "<M-j>", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })

-- Pickers & explorer
map("n", "<leader>sf", "<cmd>Pick files<CR>", { desc = "Search Files" })
map("n", "<leader>sg", "<cmd>Pick grep_live<CR>", { desc = "Search Grep" })
map("n", "<leader>sb", "<cmd>Pick buffers<CR>", { desc = "Search Buffers" })
map("n", "<leader>sh", "<cmd>Pick help<CR>", { desc = "Search Help" })
map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory (Oil)" })
map("n", "<C-n>", function()
	require("oil").open_float()
end, { desc = "Toggle oil.nvim floating explorer" })

-- Fallback pum navigation (for non-blink menus)
map("i", "<Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Next completion item" })
map("i", "<S-Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Previous completion item" })
map("i", "<CR>", function()
	return vim.fn.pumvisible() == 1 and "<C-y>" or "<CR>"
end, { expr = true, desc = "Confirm completion item" })

-- Plugin manager UI & snapshot
map("n", "<leader>pu", "<cmd>Lazy sync<CR>", { desc = "Sync plugins" })
map("v", "<leader>sc", ":Silicon<CR>", { desc = "Snapshot Code" })

-- Yank highlight
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- ============================================================================
-- 5. DIAGNOSTICS & LSP ATTACH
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
		if vim.bo.filetype == "oil" or vim.bo.filetype == "minipick" or vim.bo.filetype == "snacks_dashboard" then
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

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
	callback = function(ev)
		local bmap = function(keys, func, desc)
			map("n", keys, func, { buffer = ev.buf, desc = "LSP: " .. desc })
		end

		bmap("gd", vim.lsp.buf.definition, "Goto Definition")
		bmap("gD", vim.lsp.buf.declaration, "Goto Declaration")
		bmap("gr", vim.lsp.buf.references, "Goto References")
		bmap("gi", vim.lsp.buf.implementation, "Goto Implementation")
		bmap("K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end, "Hover Documentation")
		bmap("<leader>ca", vim.lsp.buf.code_action, "Code Action")
		bmap("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
		bmap("<leader>f", function()
			vim.lsp.buf.format({ async = true })
		end, "Format Buffer")
		bmap("[d", function()
			vim.diagnostic.jump({ count = -1 })
		end, "Previous Diagnostic")
		bmap("]d", function()
			vim.diagnostic.jump({ count = 1 })
		end, "Next Diagnostic")
		bmap("<leader>e", vim.diagnostic.open_float, "Line Diagnostics")
		map({ "n", "i" }, "<C-k>", function()
			vim.lsp.buf.signature_help({ border = "rounded" })
		end, { buffer = ev.buf, desc = "LSP: Signature Help" })
	end,
})

-- ============================================================================
-- 6. FLOATING TERMINAL & CODE RUNNER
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

map({ "t", "n" }, "<leader>t", function()
	toggle_float_term()
end, { desc = "Toggle floating terminal" })
map("n", "\\", run_code, { desc = "Run current file" })
