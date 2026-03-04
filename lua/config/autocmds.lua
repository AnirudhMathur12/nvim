-- Diagnostics - let trld.nvim handle display
vim.diagnostic.config({
	virtual_text = false, -- trld handles this
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
})

-- Switch between header/source with Ctrl+e (C/C++ only)
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "cpp" },
	callback = function()
		vim.keymap.set("n", "<leader>o", "<cmd>Ouroboros<CR>", { buffer = true, desc = "Switch header/source" })
	end,
})
