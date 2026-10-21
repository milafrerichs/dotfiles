local default_chats = require('model.prompts.chats')

local	commands = {
	main = { 'git', 'diff', 'main...HEAD' },
	staged = { 'git', 'diff', '--staged' },
}

local default_options = {
	command = "main",
}

local M = {}

function M.chat(options)
	options = options or default_options
	local chat = vim.tbl_deep_extend('force', default_chats.gemini, {
		system = "You are an expert programmer that gives constructive feedback. Review the changes in the user's git diff. The diff is provided within the <diff></diff> tags",
		create = function(input, context)
				local git_diff = vim.fn.system(commands[options.command])
				---@cast git_diff string

				if not git_diff:match('^diff') then
					error('Git error:\n' .. git_diff)
				end
				return "<diff>" .. git_diff .. "</diff>"
		end
	})
	return chat
end

return M

