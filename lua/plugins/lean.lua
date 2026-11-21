return {
	"lean.nvim",
	event = { "BufReadPre *.lean", "BufNewFile *.lean" },
	after = function()
		---@type lean.Config
		vim.g.lean_config = {
			mappings = true,
		}
	end,
}
