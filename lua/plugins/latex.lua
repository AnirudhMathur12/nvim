return {
	-- VimTeX - LaTeX plugin for Neovim
	{
		"lervag/vimtex",
		lazy = false, -- Don't lazy-load VimTeX
		-- tag = "v2.15", -- Uncomment to pin to a specific release
		init = function()
			-- VimTeX configuration goes here, e.g.
			vim.g.vimtex_view_method = "skim" -- macOS PDF viewer
			vim.g.vimtex_view_skim_activate = 0

			vim.g.vimtex_compiler_method = "latexmk"

			-- Auto-open quickfix on errors
			vim.g.vimtex_quickfix_mode = 2

			-- Disable overfull/underfull warnings in quickfix
			vim.g.vimtex_quickfix_ignore_filters = {
				"Underfull",
				"Overfull",
				"specifier changed to",
				"Token not allowed in a PDF string",
			}

			-- Enable folding
			vim.g.vimtex_fold_enabled = 1

			-- Auto-save and auto-compile
			vim.g.vimtex_compiler_latexmk = {
				aux_dir = "",
				out_dir = "",
				callback = 1,
				continuous = 1,
				executable = "latexmk",
				hooks = {},
				options = {
					"-verbose",
					"-file-line-error",
					"-synctex=1",
					"-interaction=nonstopmode",
				},
			}

			forwardSearch = {
				executable = "/Applications/Skim.app/Contents/SharedSupport/displayline",
				args = { "-b", "%l", "%p", "%f" },
			}

			-- Enable forward search with SyncTeX
			vim.g.vimtex_view_forward_search_on_start = 0

			-- Disable imaps (for faster startup)
			vim.g.vimtex_imaps_enabled = 0

			-- Configure concealment
			vim.g.vimtex_syntax_conceal_disable = 0
		end,
		config = function()
			-- Additional VimTeX configuration
			-- Set up keymaps if desired
			vim.keymap.set("n", "<leader>lc", "<cmd>VimtexCompile<CR>", { desc = "VimTeX Compile" })
			vim.keymap.set("n", "<leader>lv", "<cmd>VimtexView<CR>", { desc = "VimTeX View" })
			vim.keymap.set("n", "<leader>ls", "<cmd>VimtexStop<CR>", { desc = "VimTeX Stop" })
			vim.keymap.set("n", "<leader>lt", "<cmd>VimtexTocToggle<CR>", { desc = "VimTeX TOC" })
			vim.keymap.set("n", "<leader>le", "<cmd>VimtexErrors<CR>", { desc = "VimTeX Errors" })
			vim.keymap.set("n", "<leader>lk", "<cmd>VimtexClean<CR>", { desc = "VimTeX Clean" })
		end,
	},

	-- LSP configuration for LaTeX
	{
		"neovim/nvim-lspconfig",
		config = function()
			-- Use the new vim.lsp.config API for Neovim 0.11+
			vim.lsp.config.texlab = {
				cmd = { "texlab" },
				filetypes = { "tex", "plaintex", "bib" },
				root_markers = { ".latexmkrc", ".git" },
				settings = {
					texlab = {
						build = {
							executable = "latexmk",
							args = {
								"-pdf",
								"-interaction=nonstopmode",
								"-synctex=1",
								"%f",
							},
							onSave = true,
							forwardSearchAfter = false,
						},
						auxDirectory = ".",
						forwardSearch = {
							executable = "/Applications/Skim.app/Contents/SharedSupport/displayline",
							args = { "%l", "%p", "%f" },
						},
						chktex = {
							onOpenAndSave = true,
							onEdit = false,
						},
						diagnosticsDelay = 300,
						latexFormatter = "latexindent",
						latexindent = {
							modifyLineBreaks = false,
						},
						bibtexFormatter = "texlab",
						formatterLineLength = 80,
					},
				},
			}

			-- Enable texlab for LaTeX files
			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "tex", "plaintex", "bib" },
				callback = function()
					vim.lsp.enable("texlab")
				end,
			})
		end,
	},

	-- Enhanced snippet support for LaTeX
	{
		"L3MON4D3/LuaSnip",
		dependencies = {
			"rafamadriz/friendly-snippets",
		},
		config = function()
			require("luasnip.loaders.from_vscode").lazy_load()

			-- Add custom LaTeX snippets
			local ls = require("luasnip")
			local s = ls.snippet
			local t = ls.text_node
			local i = ls.insert_node

			ls.add_snippets("tex", {
				-- Example: Quick document template
				s("template", {
					t({
						"\\documentclass{article}",
						"\\usepackage{amsmath}",
						"\\usepackage{graphicx}",
						"",
						"\\title{",
					}),
					i(1, "Title"),
					t({
						"}",
						"\\author{",
					}),
					i(2, "Author"),
					t({
						"}",
						"\\date{\\today}",
						"",
						"\\begin{document}",
						"\\maketitle",
						"",
					}),
					i(0),
					t({
						"",
						"\\end{document}",
					}),
				}),

				-- Quick equation
				s("eq", {
					t("\\begin{equation}"),
					t({ "", "  " }),
					i(1),
					t({ "", "\\end{equation}" }),
				}),

				-- Quick figure
				s("fig", {
					t({ "\\begin{figure}[htbp]", "  \\centering", "  \\includegraphics[width=" }),
					i(1, "0.8"),
					t({ "\\textwidth]{" }),
					i(2, "path/to/image"),
					t({ "}", "  \\caption{" }),
					i(3, "Caption"),
					t({ "}", "  \\label{fig:" }),
					i(4, "label"),
					t({ "}", "\\end{figure}" }),
				}),
			})
		end,
	},

	-- Auto-completion (nvim-cmp integration)
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-omni", -- Omni completion for LaTeX
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"saadparwaiz1/cmp_luasnip",
		},
		opts = function(_, opts)
			local cmp = require("cmp")
			opts.sources = cmp.config.sources(vim.list_extend(opts.sources or {}, {
				{ name = "omni" },
				{ name = "luasnip" },
				{ name = "buffer" },
				{ name = "path" },
			}))
		end,
	},
}
