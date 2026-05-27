local dap = require("dap")
local dapui = require("dapui")
local utils = require("dap.utils")

-- Set logging levels to debug why adapters are not working
-- logs are saved in ~.cache/nvim/dap.log.
dap.set_log_level("DEBUG")

dap.adapters = {
	["pwa-node"] = {
		type = "server",
		port = "${port}",
		executable = {
			command = "js-debug-adapter",
			args = {
				"${port}",
			},
		},
	},
}

dap.adapters.python = {
	type = "server",
	host = "127.0.0.1",
	port = 5678,
}

dap.configurations.python = dap.configurations.python or {}
table.insert(dap.configurations.python, {
	type = "python",
	request = "attach",
	name = "Attach: company-analyzer",
	connect = { host = "127.0.0.1", port = 5678 },
	-- maps the running process's src/ path to your local src/
	pathMappings = {
		{
			localRoot = vim.fn.getcwd() .. "/src",
			remoteRoot = vim.fn.getcwd() .. "/src",
		},
	},
})

for _, language in ipairs({ "typescript", "javascript" }) do
	dap.configurations[language] = {
		{
			type = "pwa-node",
			request = "launch",
			name = "Launch file",
			program = "${file}",
			cwd = "${workspaceFolder}",
		},
		{
			type = "pwa-node",
			request = "attach",
			name = "Attach to process ID",
			processId = utils.pick_process,
			cwd = "${workspaceFolder}",
		},
		{
			type = "pwa-node",
			request = "attach",
			name = "Attach to Encore",
			address = "localhost",
			port = function()
				local co = coroutine.running()
				return coroutine.create(function()
					vim.ui.input({
						prompt = "Encore debug port: ",
						default = "9229",
					}, function(port)
						coroutine.resume(co, tonumber(port) or 9229)
					end)
				end)
			end,
			cwd = "${workspaceFolder}",
			localRoot = "${workspaceFolder}",
			remoteRoot = "${workspaceFolder}",
			sourceMaps = true,
			resolveSourceMapLocations = { "${workspaceFolder}/**", "!**/node_modules/**" },
		},
		{
			type = "pwa-chrome",
			request = "launch",
			name = "Launch & Debug Chrome",
			url = function()
				local co = coroutine.running()
				return coroutine.create(function()
					vim.ui.input({
						prompt = "Enter URL: ",
						default = "http://localhost:3000",
					}, function(url)
						if url == nil or url == "" then
							return
						else
							coroutine.resume(co, url)
						end
					end)
				end)
			end,
			webRoot = vim.fn.getcwd(),
			protocol = "inspector",
			sourceMaps = true,
			userDataDir = false,
		},
		{
			name = "----- ↓ launch.json configs ↓ -----",
			type = "",
			request = "launch",
		},
	}
end

dapui.setup({
	icons = { expanded = "▾", collapsed = "▸", current_frame = "*" },
	controls = {
		icons = {
			pause = "⏸",
			play = "▶",
			step_into = "⏎",
			step_over = "⏭",
			step_out = "⏮",
			step_back = "b",
			run_last = "▶▶",
			terminate = "⏹",
			disconnect = "⏏",
		},
	},
})
