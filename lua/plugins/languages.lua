return {
	-- Zig
	{
		"ziglang/zig.vim",
		ft = "zig",
	},

	-- Rust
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

						-- Keybindings
						vim.keymap.set("n", "<leader>rr", function()
							vim.cmd.RustLsp("runnables")
						end, vim.tbl_extend("force", opts, { desc = "Rust runnables" }))

						vim.keymap.set("n", "<leader>rt", function()
							vim.cmd.RustLsp("testables")
						end, vim.tbl_extend("force", opts, { desc = "Rust tests" }))

						vim.keymap.set("n", "<leader>rd", function()
							vim.cmd.RustLsp("debuggables")
						end, vim.tbl_extend("force", opts, { desc = "Rust debug" }))

						-- Inlay hints
						if client.server_capabilities.inlayHintProvider then
							vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
						end

						-- Format on save
						vim.api.nvim_create_autocmd("BufWritePre", {
							buffer = bufnr,
							callback = function()
								vim.lsp.buf.format({ bufnr = bufnr })
							end,
						})
					end,
					default_settings = {
						["rust-analyzer"] = {
							check = { command = "clippy" },
							cargo = { allFeatures = true },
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
}
