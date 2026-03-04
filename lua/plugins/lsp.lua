return {
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup({
				ensure_installed = { "stylua" },
			})
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = { "clangd", "zls" },
			})

			-- LSP keybindings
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

			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- Clangd
			vim.lsp.config.clangd = {
				cmd = {
					"clangd",
					"--background-index",
					"--completion-style=detailed", -- Detailed completion
					"--function-arg-placeholders",
					"--fallback-style=llvm",
				},
				filetypes = { "c", "cpp", "objc", "objcpp" },
				root_markers = { "compile_commands.json", ".git", "CMakeLists.txt" },
				capabilities = capabilities,
			}

			-- ZLS
			vim.lsp.config.zls = {
				cmd = { "zls" },
				filetypes = { "zig", "zir" },
				root_markers = { "build.zig", ".git" },
				capabilities = capabilities,
			}

			vim.lsp.enable("clangd")
			vim.lsp.enable("zls")
		end,
	},
	{
		"p00f/clangd_extensions.nvim",
		lazy = true,
		config = function() end,
	},

	{
		"dgagn/diagflow.nvim",
		event = "LspAttach",
		opts = {},
	},
	{
		"jakemason/ouroboros",
		requires = { { "nvim-lua/plenary.nvim" } },
	},
}
