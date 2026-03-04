return {
	"nvim-treesitter/nvim-treesitter",
	tag = "v0.10.0",
	event = { "BufReadPre", "BufNewFile" },
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter.configs").setup({
			highlight = { enable = true },
			indent = { enable = true },
			ensure_installed = { "c", "cpp", "lua", "zig" },
		})

		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "c", "cpp", "lua", "zig" },
			callback = function()
				vim.treesitter.start()
			end,
		})
	end,
}
