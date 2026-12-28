return { -- Autoformat
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>bf",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = { "n", "x" },
			desc = "[F]ormat buffer",
		},
	},
	opts = {
		format_on_save = function(bufnr)
			local ft = vim.bo[bufnr].filetype
			if ft ~= "c" and ft ~= "cpp" and ft ~= "lua" then
				return { timeout_ms = 500, lsp_format = "fallback" }
			end
		end,
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_format" },
		},
	},
}
