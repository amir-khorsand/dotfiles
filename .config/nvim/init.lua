-- ==========================================
-- Jay's Neovim Configuration
-- Theme: Kanagawa (Wave)
-- ==========================================

-- Leader keys
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true

-- ==========================================
-- General Settings
-- ==========================================

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true

opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

opt.splitright = true
opt.splitbelow = true

opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 400

opt.showmode = false
opt.laststatus = 3
opt.cmdheight = 1
opt.fillchars = { eob = " " }

opt.clipboard = "unnamedplus"
opt.confirm = true

-- ==========================================
-- Keymaps
-- ==========================================

local map = vim.keymap.set

-- Save and quit
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>confirm quit<cr>", { desc = "Quit" })
map("n", "<leader>h", "<cmd>nohlsearch<cr>", { desc = "Clear search" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")

-- Better window navigation
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

-- Move lines
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- Stay centered while navigating
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Paste without overwriting register
map("x", "<leader>p", '"_dP', { desc = "Paste without yanking" })

-- ==========================================
-- Telescope
-- ==========================================

vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>", {
	desc = "Find Files",
})

vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", {
	desc = "Live Grep",
})

vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>", {
	desc = "Find Buffers",
})

vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", {
	desc = "Help Tags",
})

vim.keymap.set("n", "<leader>fr", "<cmd>Telescope oldfiles<cr>", {
	desc = "Recent Files",
})

vim.keymap.set("n", "<leader>f/", "<cmd>Telescope current_buffer_fuzzy_find<cr>", {
	desc = "Search in Current File",
})
-- ==========================================
-- Neo-tree
-- ==========================================

vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<cr>", {
	desc = "Toggle File Explorer",
})

-- ==========================================
-- Git Signs
-- ==========================================

vim.keymap.set("n", "]c", function()
	require("gitsigns").nav_hunk("next")
end, {
	desc = "Next Git Hunk",
})

vim.keymap.set("n", "[c", function()
	require("gitsigns").nav_hunk("prev")
end, {
	desc = "Previous Git Hunk",
})

vim.keymap.set("n", "<leader>gp", function()
	require("gitsigns").preview_hunk()
end, {
	desc = "Preview Git Hunk",
})

vim.keymap.set("n", "<leader>gb", function()
	require("gitsigns").blame_line()
end, {
	desc = "Git Blame",
})

-- ==========================================
-- Diagnostics
-- ==========================================

vim.keymap.set("n", "<leader>xx", vim.diagnostic.setqflist, {
	desc = "Diagnostics List",
})

vim.keymap.set("n", "<leader>xd", vim.diagnostic.open_float, {
	desc = "Line Diagnostics",
})

vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, {
	desc = "Previous Diagnostic",
})

vim.keymap.set("n", "]d", vim.diagnostic.goto_next, {
	desc = "Next Diagnostic",
})

-- ==========================================
-- Lazy.nvim Bootstrap
-- ==========================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
	local out = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})

	if vim.v.shell_error ~= 0 then
		error("Failed to install lazy.nvim:\n" .. out)
	end
end

vim.opt.rtp:prepend(lazypath)

-- ==========================================
-- Plugins
-- ==========================================

require("lazy").setup(
	{

		-- Better file icons
		{
			"nvim-tree/nvim-web-devicons",
			lazy = true,
		},

		-- Better notifications and UI
		{
			"folke/noice.nvim",
			event = "VeryLazy",
			dependencies = {
				"MunifTanjim/nui.nvim",
				"rcarriga/nvim-notify",
			},
			opts = {
				presets = {
					bottom_search = true,
					command_palette = true,
					long_message_to_split = true,
					lsp_doc_border = true,
				},
			},
		},

		-- Which-key
		{
			"folke/which-key.nvim",
			event = "VeryLazy",
			opts = {
				delay = 500,
				preset = "modern",
			},
		},

		-- Autopairs
		{
			"windwp/nvim-autopairs",
			event = "InsertEnter",
			opts = {},
		},

		-- Comment toggling
		{
			"numToStr/Comment.nvim",
			event = "VeryLazy",
			opts = {},
		},

		-- Kanagawa
		{
			"rebelot/kanagawa.nvim",
			lazy = false,
			priority = 1000,
			opts = {
				theme = "wave",
				transparent = false,
			},
			config = function(_, opts)
				require("kanagawa").setup(opts)
				vim.cmd.colorscheme("kanagawa-wave")
			end,
		},

		-- Lualine
		{
			"nvim-lualine/lualine.nvim",
			dependencies = {
				"nvim-tree/nvim-web-devicons",
			},
			event = "VeryLazy",
			opts = {
				options = {
					theme = "kanagawa",
					globalstatus = true,
					section_separators = { left = "", right = "" },
					component_separators = { left = "│", right = "│" },
					disabled_filetypes = {
						statusline = { "dashboard", "neo-tree" },
					},
				},

				sections = {
					lualine_a = {
						{
							"mode",
							fmt = function(str)
								return " " .. str .. " "
							end,
						},
					},

					lualine_b = {
						"branch",
						{
							"diff",
							symbols = {
								added = " ",
								modified = " ",
								removed = " ",
							},
						},
					},

					lualine_c = {
						{
							"filename",
							path = 1,
							symbols = {
								modified = " ●",
								readonly = " ",
								unnamed = "[No Name]",
							},
						},
					},

					lualine_x = {
						"diagnostics",
						"filetype",
					},

					lualine_y = {
						"encoding",
						"fileformat",
					},

					lualine_z = {
						"location",
						"progress",
					},
				},
			},
		},

		-- Neo-tree
		{
			"nvim-neo-tree/neo-tree.nvim",
			branch = "v3.x",
			dependencies = {
				"nvim-lua/plenary.nvim",
				"MunifTanjim/nui.nvim",
				"nvim-tree/nvim-web-devicons",
			},
			cmd = "Neotree",
			keys = {
				{ "<leader>e", "<cmd>Neotree toggle<cr>", desc = "File Explorer" },
			},
			opts = {
				close_if_last_window = true,
				popup_border_style = "rounded",
				enable_git_status = true,
				enable_diagnostics = true,

				filesystem = {
					filtered_items = {
						visible = false,
						hide_dotfiles = false,
						hide_gitignored = true,
					},
					follow_current_file = {
						enabled = true,
					},
					group_empty_dirs = true,
					use_libuv_file_watcher = true,
				},

				window = {
					width = 32,
					mappings = {
						["<space>"] = "none",
						["l"] = "open",
						["h"] = "close_node",
						["Y"] = {
							function(state)
								local node = state.tree:get_node()
								vim.fn.setreg("+", node:get_id())
							end,
							desc = "Copy path",
						},
					},
				},

				default_component_configs = {
					indent = {
						with_expanders = true,
						expander_collapsed = "",
						expander_expanded = "",
					},
					icon = {
						folder_closed = "",
						folder_open = "",
						folder_empty = "",
						default = "",
					},
					git_status = {
						symbols = {
							added = "✚",
							modified = "",
							deleted = "",
							renamed = "󰁕",
							untracked = "",
							ignored = "",
							unstaged = "",
							staged = "",
							conflict = "",
						},
					},
				},
			},
		},

		-- Telescope
		{
			"nvim-telescope/telescope.nvim",
			dependencies = {
				"nvim-lua/plenary.nvim",
				"nvim-tree/nvim-web-devicons",
			},
			cmd = "Telescope",
			keys = {
				{ "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files" },
				{ "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live Grep" },
				{ "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Find Buffers" },
				{ "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags" },
				{ "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent Files" },
			},
			opts = {
				defaults = {
					prompt_prefix = "  ",
					selection_caret = " ",
					path_display = { "smart" },
					sorting_strategy = "ascending",
					layout_config = {
						horizontal = {
							prompt_position = "top",
							preview_width = 0.55,
						},
						width = 0.87,
						height = 0.80,
					},
					mappings = {
						i = {
							["<C-j>"] = "move_selection_next",
							["<C-k>"] = "move_selection_previous",
						},
					},
				},
			},
		},

		-- Gitsigns
		{
			"lewis6991/gitsigns.nvim",
			event = { "BufReadPre", "BufNewFile" },
			opts = {},
		},

		-- Snacks Dashboard
		{
			"folke/snacks.nvim",
			priority = 1000,
			lazy = false,
			opts = {
				dashboard = {
					enabled = true,
					preset = {
						header = [[
       ██╗ █████╗ ██╗   ██╗
       ██║██╔══██╗╚██╗ ██╔╝
       ██║███████║ ╚████╔╝
  ██   ██║██╔══██║  ╚██╔╝
  ╚█████╔╝██║  ██║   ██║
   ╚════╝ ╚═╝  ╚═╝   ╚═╝
          ]],
						keys = {
							{ icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
							{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
							{ icon = " ", key = "r", desc = "Recent Files", action = ":Telescope oldfiles" },
							{ icon = " ", key = "c", desc = "Config", action = ":e ~/.config/nvim/init.lua" },
							{ icon = "󰒲 ", key = "l", desc = "Plugins", action = ":Lazy" },
							{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
						},
					},
				},
			},
		},

		-- Treesitter
		{
			"nvim-treesitter/nvim-treesitter",
			lazy = false,

			config = function()
				require("nvim-treesitter").setup()

				vim.api.nvim_create_autocmd("FileType", {
					pattern = {
						"lua",
						"python",
						"javascript",
						"typescript",
						"typescriptreact",
						"html",
						"css",
						"scss",
						"json",
						"bash",
						"fish",
						"markdown",
						"yaml",
						"toml",
						"go",
					},
					callback = function()
						pcall(vim.treesitter.start)
					end,
				})
			end,
		},

		-- Completion: blink.cmp
		{
			"saghen/blink.cmp",
			version = "1.*",
			dependencies = {
				"rafamadriz/friendly-snippets",
			},
			opts = {
				keymap = {
					preset = "default",
				},
				appearance = {
					nerd_font_variant = "mono",
				},
				completion = {
					menu = {
						border = "rounded",
					},
					documentation = {
						auto_show = true,
						auto_show_delay_ms = 500,
						window = {
							border = "rounded",
						},
					},
				},
				sources = {
					default = {
						"lsp",
						"path",
						"snippets",
						"buffer",
					},
				},
			},
		},

		-- LSP
		{
			"neovim/nvim-lspconfig",
			lazy = false,
			dependencies = {
				"saghen/blink.cmp",
			},
			config = function()
				local capabilities = require("blink.cmp").get_lsp_capabilities()

				vim.lsp.config("*", {
					capabilities = capabilities,
				})

				-- Lua
				vim.lsp.config("lua_ls", {
					settings = {
						Lua = {
							runtime = {
								version = "LuaJIT",
							},
							diagnostics = {
								globals = { "vim" },
							},
							workspace = {
								library = vim.api.nvim_get_runtime_file("", true),
								checkThirdParty = false,
							},
							telemetry = {
								enable = false,
							},
						},
					},
				})

				-- Django
				vim.lsp.config("djls", {
					cmd = { "djls", "serve" },
					filetypes = {
						"htmldjango",
						"html",
						"python",
					},
					root_markers = {
						"manage.py",
						"pyproject.toml",
						".git",
					},
				})

				vim.lsp.enable("djls")

				-- Django template detection
				vim.filetype.add({
					pattern = {
						[".*/templates/.*%.html"] = "htmldjango",
					},
				})

				-- LSP Keymaps
				vim.api.nvim_create_autocmd("LspAttach", {
					callback = function(args)
						local map = vim.keymap.set
						local opts = { buffer = args.buf }

						map("n", "K", vim.lsp.buf.hover, opts)
						map("n", "gd", vim.lsp.buf.definition, opts)
						map("n", "gD", vim.lsp.buf.declaration, opts)
						map("n", "gi", vim.lsp.buf.implementation, opts)
						map("n", "gr", vim.lsp.buf.references, opts)
						map("n", "gy", vim.lsp.buf.type_definition, opts)

						map("n", "<leader>lr", vim.lsp.buf.rename, {
							buffer = args.buf,
							desc = "Rename Symbol",
						})

						map("n", "<leader>la", vim.lsp.buf.code_action, {
							buffer = args.buf,
							desc = "Code Action",
						})

						map("n", "<leader>cf", function()
							require("conform").format({
								async = true,
								lsp_format = "never",
							})
						end, {
							buffer = args.buf,
							desc = "Format Code",
						})
					end,
				})
			end,
		},

		-- Mason
		{
			"mason-org/mason.nvim",
			lazy = false,
			opts = {},
		},

		-- Mason LSP Installer
		{
			"mason-org/mason-lspconfig.nvim",
			dependencies = {
				"mason-org/mason.nvim",
				"neovim/nvim-lspconfig",
			},
			opts = {
				ensure_installed = {
					"lua_ls",
					"pyright",
					"ts_ls",
					"html",
					"cssls",
					"jsonls",
					"gopls",
				},
			},
		},

		-- Formatter
		{
			"stevearc/conform.nvim",
			event = { "BufWritePre" },
			opts = {
				format_on_save = {
					timeout_ms = 1000,
					lsp_format = "never",
				},
				formatters_by_ft = {
					lua = { "stylua" },
					python = { "isort", "black" },
					javascript = { "prettier" },
					javascriptreact = { "prettier" },
					typescript = { "prettier" },
					typescriptreact = { "prettier" },
					html = { "prettier" },
					css = { "prettier" },
					scss = { "prettier" },
					json = { "prettier" },
					yaml = { "prettier" },
					markdown = { "prettier" },
					go = { "goimports" },
				},
			},
		},

		-- Formatter tool installer
		{
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			dependencies = {
				"mason-org/mason.nvim",
			},
			event = "VeryLazy",
			opts = {
				ensure_installed = {
					"stylua",
					"black",
					"isort",
					"prettier",
					"goimports",
				},
			},
		},
	}, -- پایان جدول پلاگین‌ها

	-- Lazy options (آرگومان دوم)
	{
		checker = {
			enabled = false,
		},
		rocks = {
			enabled = false,
		},
	}
)
