return {
	"rgroli/other.nvim",
	config = function()
		require("other-nvim").setup({
			mappings = {
				"rails",
				"golang",
				"python",
				"react",
				"rust",
				{
					pattern = "([^/]+)/(.*).ts$",
					target = {
						{
							target = "/%1/%2.ts",
							context = "implementation",
						},
						{
							target = "/%1/__tests__/%2.test.ts",
							context = "test",
						},
					},
				},
				{
					pattern = "(.*)/([^/]+).ts$",
					target = "%1/__tests__/%2.test.ts",
					context = "test",
				},
				{
					pattern = "(.*)/__tests__/([^/]+).test.ts$",
					target = "%1/%2.ts",
					context = "component",
				},
			},
		})
	end,
}
