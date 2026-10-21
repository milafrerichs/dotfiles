return {
  'nvim-lualine/lualine.nvim',
    config = function()
	local todo_cache = { text = "", last_read = 0 }
	local todo_path = vim.fn.expand("~/Development/equimatch/todo.md")

	local function read_next_todo()
		local now = vim.loop.now()
		if now - todo_cache.last_read < 30000 then
			return todo_cache.text
		end
		todo_cache.last_read = now
		local ok, lines = pcall(vim.fn.readfile, todo_path)
		if not ok then
			todo_cache.text = ""
			return ""
		end
		for _, line in ipairs(lines) do
			if line:match("^%s*-%s*%[ %]") then
				local item = line:gsub("^%s*-%s*%[ %]%s*", "")
				todo_cache.text = "TODO: " .. item
				return todo_cache.text
			end
		end
		todo_cache.text = "No open TODOs"
		return todo_cache.text
	end

	-- Invalidate cache when todo.md is saved
	vim.api.nvim_create_autocmd("BufWritePost", {
		pattern = "*/equimatch/todo.md",
		callback = function()
			todo_cache.last_read = 0
		end,
	})

	require('lualine').setup {
	  options = {
	    icons_enabled = true,
	    theme = 'auto',
	    component_separators = { left = '', right = ''},
	    section_separators = { left = '', right = ''},
	    disabled_filetypes = {
	      statusline = {},
	      winbar = {},
	    },
	    ignore_focus = {},
	    always_divide_middle = true,
	    globalstatus = false,
	    refresh = {
	      statusline = 1000,
	      tabline = 1000,
	      winbar = 1000,
	    }
	  },
	  sections = {
	    lualine_a = {'mode'},
	    lualine_b = {'branch', 'diff' },
	    lualine_c = {'filename', read_next_todo},
	    lualine_x = {
				function()
					local ok, pomo = pcall(require, "pomo")
					if not ok then
						return ""
					end

					local timer = pomo.get_first_to_finish()
					if timer == nil then
						return ""
					end

					return "󰄉 " .. tostring(timer)
				end,
	    { 'diagnostics', sources = { "nvim_diagnostic" }, symbols = { error = ' ', warn = ' ', info = ' ',
		hint = ' ' }},
		    'filetype'
	    },
	    lualine_y = {'progress'},
	    lualine_z = {'location'}
	  },
	  inactive_sections = {
	    lualine_a = {},
	    lualine_b = {},
	    lualine_c = {'filename'},
	    lualine_x = {'location'},
	    lualine_y = {},
	    lualine_z = {}
	  },
	  tabline = {},
	  winbar = {},
	  inactive_winbar = {},
	  extensions = { 'fugitive' }
	}
	    end,
}
