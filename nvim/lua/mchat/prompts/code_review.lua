local code_review = require("mchat.providers.gemini")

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
	code_review.set_system_prompt("You are an expert programmer that gives constructive feedback. Review the changes in the user's git diff. The diff is provided within the <diff></diff> tags")
	return {
		provider = code_review.provider,
		builder = function(input)
				local git_diff = vim.fn.system(commands[options.command])
				---@cast git_diff string

				if not git_diff:match('^diff') then
					error('Git error:\n' .. git_diff)
				end
				code_review.add_context("user", "<diff>" .. git_diff .. "</diff>")
				return code_review.builder(input)
		end
	}
end

return M
