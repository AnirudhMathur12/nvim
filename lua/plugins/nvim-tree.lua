return {
	"nvim-tree/nvim-tree.lua",
	version = "*",
	lazy = false,
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	-- Define your keybindings here
	keys = {
		-- Toggle the file explorer open and closed
		{ "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle NvimTree" },
		-- Collapse all open folders in the tree to clean up the view
		{ "<leader>c", "<cmd>NvimTreeCollapse<CR>", desc = "Collapse NvimTree" },
	},
	config = function()
		-- Disable netrw at the very beginning of your init.lua or right here
		vim.g.loaded_netrw = 1
		vim.g.loaded_netrwPlugin = 1

		require("nvim-tree").setup({
			view = {
				-- Sets a good default width for the explorer panel
				width = 30,
				-- Optional: turns on relative numbers in the tree so you can jump around files easily
				relativenumber = true,
			},
			renderer = {
				-- Keeps the tree looking clean
				group_empty = true,
			},
		})
	end,
}
