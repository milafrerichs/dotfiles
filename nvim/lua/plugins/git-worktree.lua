return {
	"ThePrimeagen/git-worktree.nvim",
	config = function()
		local Worktree = require("git-worktree")

		Worktree.setup()

		-- Hook to copy specific files/directories to new worktrees
		Worktree.on_tree_change(function(op, metadata)
			if op == Worktree.Operations.Create then
				local source_path = metadata.prev_path or vim.fn.getcwd()
				local dest_path = metadata.path

				-- Files and directories to copy
				local items_to_copy = {
					".claude",
					".avante",
					"Justfile",
				}

				-- Helper function to check if file/dir exists
				local function exists(path)
					local stat = vim.loop.fs_stat(path)
					return stat ~= nil
				end

				-- Helper function to copy file or directory
				local function copy_item(source, dest)
					local stat = vim.loop.fs_stat(source)
					if not stat then
						return false
					end

					if stat.type == "directory" then
						-- Copy directory recursively
						vim.fn.system(string.format("cp -r '%s' '%s'", source, dest))
					else
						-- Copy file
						vim.fn.system(string.format("cp '%s' '%s'", source, dest))
					end

					return true
				end

				-- Copy each item if it exists in the source
				for _, item in ipairs(items_to_copy) do
					local source_item = source_path .. "/" .. item
					local dest_item = dest_path .. "/" .. item

					if exists(source_item) then
						local success = copy_item(source_item, dest_path)
						if success then
							print(string.format("Copied %s to new worktree at %s", item, dest_path))
						else
							print(string.format("Failed to copy %s to new worktree", item))
						end
					end
				end
			end
		end)

		-- Optional: Set up keymaps for worktree operations
		vim.keymap.set("n", "<leader>gwc", function()
			require("telescope").extensions.git_worktree.create_git_worktree()
		end, { desc = "Create git worktree" })

		vim.keymap.set("n", "<leader>gws", function()
			require("telescope").extensions.git_worktree.git_worktrees()
		end, { desc = "Switch git worktree" })
	end,
	dependencies = {
		"nvim-telescope/telescope.nvim",
		"nvim-lua/plenary.nvim",
	},
}
