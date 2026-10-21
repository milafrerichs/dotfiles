local opts = { noremap = true, silent = true }

vim.g.mapleader = " "
vim.api.nvim_set_keymap("i", "jj", "<Esc>", { noremap = true })

vim.api.nvim_set_keymap("n", "<C-j>", "<C-w>j", { noremap = true })
vim.api.nvim_set_keymap("n", "<C-k>", "<C-w>k", { noremap = true })
vim.api.nvim_set_keymap("n", "<C-h>", "<C-w>h", { noremap = true })
vim.api.nvim_set_keymap("n", "<C-l>", "<C-w>l", { noremap = true })

vim.api.nvim_set_keymap("n", "<Leader>v", ':set paste<CR>o<esc>"*]p:set nopaste<cr>', {})

vim.api.nvim_set_keymap("n", "<silent><F2>", ":lnext<CR>", { noremap = true })
vim.api.nvim_set_keymap("i", "<silent><F2>", "<C-O>:lnext<CR>", { noremap = true })
vim.api.nvim_set_keymap("v", "<silent><F2>", ":lnext<CR>", { noremap = true })

-- vim.api.nvim_set_keymap('n', 'K', '<Cmd>Lspsaga hover_doc<CR>', opts)
vim.api.nvim_set_keymap("n", "gfi", "<Cmd>Lspsaga finder<CR>", opts)
vim.api.nvim_set_keymap("n", "gd", "<Cmd>Lspsaga goto_definition<CR>", opts)
vim.api.nvim_set_keymap("n", "gp", "<Cmd>Lspsaga peek_definition<CR>", opts)
vim.api.nvim_set_keymap("n", "gre", "<Cmd>Lspsaga rename<CR>", opts)
vim.api.nvim_set_keymap("n", "grp", "<Cmd>Lspsaga rename ++project<CR>", opts)
vim.api.nvim_set_keymap("n", "ld", "<Cmd>Lspsaga show_line_diagnostics<CR>", opts)
--vim.api.nvim_set_keymap('n', '<C-j>', '<Cmd>Lspsaga diagnostic_jump_next<CR>', opts)
--vim.api.nvim_set_keymap('i', '<C-k>', '<Cmd>Lspsaga signature_help<CR>', opts)
vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
vim.keymap.set("n", "<leader>gf", vim.lsp.buf.format, {})
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
vim.keymap.set("n", "<leader>H", vim.lsp.inlay_hint.enable(), {})

vim.api.nvim_set_keymap("n", "<Leader>tt", "<Cmd>Neotest run file<CR>", opts)
vim.api.nvim_set_keymap("n", "<Leader>ts", "<Cmd>Neotest summary<CR>", opts)

vim.api.nvim_set_keymap("n", "<Leader>p", "<Cmd>TimerStart 25m Work<CR>", opts)

vim.api.nvim_set_keymap("n", "<Leader>o", "<Cmd>Other<CR>", opts)

vim.api.nvim_set_keymap("n", "<Leader>f", "<Cmd>Fern %:h<CR>", opts)

-- GitHub-style TODO shortcuts for Markdown files
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		local opts_b = { buffer = true, silent = true }

		-- Create new TODO in normal mode
		vim.keymap.set("n", "<leader>mt", "o- [ ] <ESC>A", opts_b)

		-- Create new TODO in insert mode
		vim.keymap.set("i", "<leader>mt", "<CR>- [ ] ", opts_b)

		-- Mark TODO as done
		vim.keymap.set("n", "<leader>md", function()
			vim.cmd([[s/- \[ \]/- [x]/]])
			vim.cmd("noh")
		end, opts_b)

		-- Unmark TODO
		vim.keymap.set("n", "<leader>mu", function()
			vim.cmd([[s/- \[x\]/- [ ]/]])
			vim.cmd("noh")
		end, opts_b)

		-- Create date headline
		vim.keymap.set("n", "<leader>mh", function()
			local date = os.date("## %d.%m.%Y")
			local row, _ = unpack(vim.api.nvim_win_get_cursor(0))
			vim.api.nvim_buf_set_lines(0, row, row, false, { date })
		end, opts_b)
	end,
})
