local default_chats = require('model.prompts.chats')

local providers = {
	gemini = default_chats.gemini
}

local default_options = {
	provider = "gemini",
}

local M = {}

local function read_file_content(filepath)
	if not filepath or filepath == '' then
		return nil
	end

	local bufnr = vim.fn.bufnr(filepath)
	local file_content

	if bufnr ~= -1 and vim.api.nvim_buf_is_loaded(bufnr) then
		-- File is open in a buffer, get lines directly
		file_content = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	else
		-- File is not open, read from disk
		local ok, content_lines = pcall(vim.fn.readfile, filepath)
		if ok and content_lines then
			file_content = content_lines
		else
			vim.notify(string.format("Failed to read file from disk: %s", filepath), vim.log.levels.ERROR)
			return nil
		end
	end

	return table.concat(file_content, '\n')
end

function M.chat(options)
	options = options or default_options
	local chat = {
		provider = providers[options.provider],
		system =
		"You are an expert programmer that gives constructive feedback. Review the changes in the user's git diff. The diff is provided within the <diff></diff> tags",
		run = default_chats.system_as_first_message,
		create = function(i, c)
			local other = require('other-nvim')

			-- Get the filename of the current buffer.
			-- vim.api.nvim_buf_get_name(0) is the preferred Lua way.
			local current_filename = vim.api.nvim_buf_get_name(0)

			if current_filename == '' then
				vim.notify("Current buffer has no filename. Cannot find 'other' file.", vim.log.levels.WARN)
				return nil
			end

			local context = "implementation"
			vim.notify(string.format("Searching for '%s' context for: %s", context, current_filename), vim.log.levels.INFO)

			-- Use M.findOther to find the corresponding file.
			-- The 'other.nvim' plugin determines the target based on its configured patterns.
			local found_file_info = other.findOther(current_filename, context)

			if not found_file_info or not found_file_info.filename then
				vim.notify(string.format("No '%s' file found for: %s", context, current_filename), vim.log.levels.INFO)
				return nil
			end

			local implementation_filename = found_file_info.filename
			vim.notify(string.format("Found implementation file: %s", implementation_filename), vim.log.levels.INFO)

			-- Read the content of the found file
			local content = read_file_content(implementation_filename)

			if not content then
				vim.notify(string.format("Could not retrieve content for implementation file: %s", implementation_filename),
					vim.log.levels.ERROR)
				return nil
			end

			return content
		end
	}
	return chat
end

return M
