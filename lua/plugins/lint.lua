return {
	"mfussenegger/nvim-lint",
	ft = "python",
	config = function()
		local lint = require("lint")
		local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

		lint.linters_by_ft = { python = { "pylint" } }

		vim.api.nvim_create_autocmd({ "FileType", "BufWritePost", "InsertLeave" }, {
			group = lint_augroup,
			callback = function(event)
				local buf = vim.bo[event.buf]
				if buf.filetype ~= "python" or buf.buftype ~= "" or vim.api.nvim_buf_get_name(event.buf) == "" then
					return
				end
				if vim.fn.executable("pylint") == 1 then
					lint.try_lint()
				end
			end,
		})
	end,
}
