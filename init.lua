-- Bootstrap lazy.nvim (auto-install if missing)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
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

-- Set leader key to Space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic editor settings
vim.opt.number = true -- Show line numbers
vim.opt.relativenumber = true -- Relative line numbers
vim.opt.mouse = "" -- Disable mouse

-- Diagnostic settings
vim.diagnostic.config({
	float = {
		border = "rounded",
		source = "always", -- Show source (e.g., "rust-analyzer")
	},
})

-- Auto-show diagnostics in floating window on cursor hold
vim.api.nvim_create_autocmd("CursorHold", {
	callback = function()
		vim.diagnostic.open_float(nil, { focus = false })
	end,
})

-- Search settings
vim.opt.incsearch = true -- Incremental search
vim.opt.ignorecase = true -- Ignore case in search
vim.opt.smartcase = true -- Unless uppercase is used
vim.opt.hlsearch = true -- Highlight search results

-- Indentation
vim.opt.expandtab = true -- Use spaces instead of tabs
vim.opt.shiftwidth = 4 -- Indent by 4 spaces
vim.opt.softtabstop = 4 -- Tab key inserts 4 spaces
vim.opt.tabstop = 4 -- Tab displays as 4 spaces
vim.opt.autoindent = true -- Copy indent from current line
vim.opt.smartindent = true -- Smart autoindenting

-- Other settings
vim.opt.hidden = true -- Allow switching buffers without saving
vim.opt.updatetime = 300 -- Faster completion
vim.opt.scrolloff = 8 -- Keep 8 lines visible when scrolling
vim.opt.timeoutlen = 500 -- Wait 500ms for key sequences
vim.opt.ttimeoutlen = 10 -- Wait 10ms for key codes
vim.opt.clipboard = "unnamedplus" -- Use system clipboard

-- Visual settings
vim.opt.termguicolors = true -- Enable 24-bit colors
vim.opt.signcolumn = "yes" -- Always show sign column (for LSP)

-- Keybindings
local keymap = vim.keymap.set

-- Clear search highlighting
keymap("n", "<leader>nh", "<cmd>nohl<CR>", { desc = "Clear search highlights" })

-- Window navigation (Ctrl + h/j/k/l)
keymap("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
keymap("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
keymap("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
keymap("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Disable arrow keys (hardcore mode!)
keymap("n", "<Up>", "<Nop>")
keymap("n", "<Down>", "<Nop>")
keymap("n", "<Left>", "<Nop>")
keymap("n", "<Right>", "<Nop>")

-- Telescope keybindings
keymap("n", "<leader>f", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
keymap("n", "<leader>b", "<cmd>Telescope buffers<CR>", { desc = "Find buffers" })

-- Plugin setup
require("lazy").setup({
	-- Colorscheme
	{
		"rose-pine/neovim",
		name = "rose-pine",
		config = function()
			vim.cmd("colorscheme rose-pine")
		end,
	},

	-- Telescope (replaces FZF - native Lua, better UI)
	-- Telescope (replaces FZF - native Lua, better UI)
	{
		"nvim-telescope/telescope.nvim",
		tag = "0.1.8",
		dependencies = { "nvim-lua/plenary.nvim" },
	},

	-- Lualine (replaces vim-airline - native Lua)
	{
		"nvim-lualine/lualine.nvim",
		config = function()
			require("lualine").setup({
				options = {
					icons_enabled = false, -- Disable if you don't have nerd fonts
				},
			})
		end,
	},

	-- Essential editing
	{ "tpope/vim-commentary" }, -- gcc to comment
	{ "tpope/vim-surround" }, -- cs'" to change quotes
	{
		"windwp/nvim-autopairs", -- Auto close brackets (Lua version)
		event = "InsertEnter",
		config = true,
	},
	-- LSP Configuration
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup({
				ensure_installed = {
					"stylua",
				},
			})
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = { "clangd", "zls" },
			})

			-- LSP keybindings (only active when LSP is attached)
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local opts = { buffer = args.buf }

					vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
					vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
					vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, opts)
					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
					vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
				end,
			})

			-- Setup clangd using new vim.lsp.config API
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.lsp.config.clangd = {
				cmd = { "clangd" },
				filetypes = { "c", "cpp", "objc", "objcpp" },
				root_markers = { "compile_commands.json", ".git" },
				capabilities = capabilities,
			}

			vim.lsp.config.zls = {
				cmd = { "zls" },
				filetypes = { "zig", "zir" },
				root_markers = { "compile_commands.json", ".git" },
				capabilities = capabilities,
			}

			vim.lsp.enable("clangd")
			vim.lsp.enable("zls")
		end,
	},
	-- Autocompletion
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp", -- LSP completion source
			"hrsh7th/cmp-buffer", -- Buffer completion source
			"hrsh7th/cmp-path", -- Path completion source
			"L3MON4D3/LuaSnip", -- Snippet engine
			"saadparwaiz1/cmp_luasnip", -- Snippet completion source
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")

			cmp.setup({
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_next_item()
						else
							fallback()
						end
					end, { "i", "s" }),
					["<S-Tab>"] = cmp.mapping.select_prev_item(),
					["<CR>"] = cmp.mapping.confirm({ select = true }),
				}),
				sources = {
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "buffer" },
					{ name = "path" },
				},
			})
		end,
	},
	-- Treesitter (better syntax highlighting)
	{
		"nvim-treesitter/nvim-treesitter",
		tag = "v0.10.0",
		event = { "BufReadPre", "BufNewFile" },
		build = ":TSUpdate",
		config = function()
			local treesitter = require("nvim-treesitter.configs")
			treesitter.setup({
				highlight = {
					enable = true,
				},
				indent = { enable = true },
				ensure_installed = {
					"c",
					"cpp",
					"lua",
					"zig",
				},
			})
			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "c", "cpp", "lua", "zig" }, -- Added zig
				callback = function()
					vim.treesitter.start()
				end,
			})
		end,
	},
	-- Zig language support
	{
		"ziglang/zig.vim",
		ft = "zig", -- Only load for .zig files
	},
	-- Rust support
	{
		"mrcjkb/rustaceanvim",
		version = "^5",
		lazy = false,
		ft = { "rust" },
		config = function()
			vim.g.rustaceanvim = {
				server = {
					on_attach = function(client, bufnr)
						local opts = { buffer = bufnr }
						vim.keymap.set("n", "<leader>rr", function()
							vim.cmd.RustLsp("runnables")
						end, vim.tbl_extend("force", opts, { desc = "Rust runnables" }))

						vim.keymap.set("n", "<leader>rt", function()
							vim.cmd.RustLsp("testables")
						end, vim.tbl_extend("force", opts, { desc = "Rust tests" }))

						vim.keymap.set("n", "<leader>rd", function()
							vim.cmd.RustLsp("debuggables")
						end, vim.tbl_extend("force", opts, { desc = "Rust debug" }))

						vim.keymap.set("n", "<leader>ih", function()
							if client.server_capabilities.inlayHintProvider then
								vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
							end
						end)

						vim.api.nvim_create_autocmd("BufWritePre", {
							buffer = bufnr,
							callback = function()
								vim.lsp.buf.format({ bufnr = bufnr })
							end,
						})
					end,
					default_settings = {
						["rust-analyzer"] = {
							check = {
								command = "clippy", -- Changed from checkOnSave
							},
							cargo = {
								allFeatures = true,
							},
							inlayHints = {
								bindingModeHints = { enable = true },
								chainingHints = { enable = true },
								closingBraceHints = { enable = true, minLines = 10 },
								closureReturnTypeHints = { enable = "always" },
								lifetimeElisionHints = { enable = "always", useParameterNames = true },
								parameterHints = { enable = true },
								reborrowHints = { enable = "always" },
								typeHints = { enable = true },
							},
						},
					},
				},
			}
		end,
	},
	-- Add this plugin after your rustaceanvim config
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					rust = { "rustfmt" },
				},
				format_on_save = {
					timeout_ms = 500,
					lsp_fallback = true,
				},
			})

			-- Manual format keymap
			vim.keymap.set({ "n", "v" }, "<leader>mp", function()
				require("conform").format({
					lsp_fallback = true,
					async = false,
					timeout_ms = 500,
				})
			end, { desc = "Format file or range" })
		end,
	},
})
