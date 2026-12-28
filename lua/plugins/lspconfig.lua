local api = vim.api
local highlight_method = "textDocument/documentHighlight"
local hint_method = "textDocument/inlayHint"

local function has_other_provider(event, method)
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = method })) do
		if client.id ~= event.data.client_id then
			return true
		end
	end
	return false
end

local function setup_buffer_actions()
	local group = api.nvim_create_augroup("lsp-actions", { clear = true })
	local highlights = api.nvim_create_augroup("lsp-highlights", { clear = true })

	api.nvim_create_autocmd("LspAttach", {
		group = group,
		callback = function(event)
			local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
			local function map(keys, action, desc)
				vim.keymap.set("n", keys, action, { buffer = event.buf, desc = "LSP: " .. desc })
			end

			-- Keep Neovim's built-in grn (rename) and gra (code action).
			local telescope = require("telescope.builtin")
			map("grr", telescope.lsp_references, "References")
			map("gri", telescope.lsp_implementations, "Implementation")
			map("grd", telescope.lsp_definitions, "Definition")
			map("grD", vim.lsp.buf.declaration, "Declaration")
			map("grt", telescope.lsp_type_definitions, "Type definition")
			map("gO", telescope.lsp_document_symbols, "Document symbols")
			map("gW", telescope.lsp_dynamic_workspace_symbols, "Workspace symbols")

			if client:supports_method(highlight_method, event.buf) then
				api.nvim_clear_autocmds({ group = highlights, buffer = event.buf })
				api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
					buffer = event.buf,
					group = highlights,
					callback = vim.lsp.buf.document_highlight,
				})
				api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
					buffer = event.buf,
					group = highlights,
					callback = vim.lsp.buf.clear_references,
				})
			end

			if client:supports_method(hint_method, event.buf) and not vim.b[event.buf].inlay_hint_mapped then
				local filter = { bufnr = event.buf }
				local hints = vim.lsp.inlay_hint
				hints.enable(true, filter)
				map("<leader>th", function()
					hints.enable(not hints.is_enabled(filter), filter)
				end, "Toggle inlay hints")
				vim.b[event.buf].inlay_hint_mapped = true
			end
		end,
	})

	-- LspDetach runs before the departing client leaves the buffer.
	api.nvim_create_autocmd("LspDetach", {
		group = group,
		callback = function(event)
			if not has_other_provider(event, highlight_method) then
				api.nvim_clear_autocmds({ group = highlights, buffer = event.buf })
				vim.lsp.util.buf_clear_references(event.buf)
			end
			if vim.b[event.buf].inlay_hint_mapped and not has_other_provider(event, hint_method) then
				vim.keymap.del("n", "<leader>th", { buffer = event.buf })
				vim.b[event.buf].inlay_hint_mapped = nil
			end
		end,
	})
end

return {
	"neovim/nvim-lspconfig",
	dependencies = {
		{ "mason-org/mason.nvim", opts = {} },
		"mason-org/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		{ "j-hui/fidget.nvim", opts = {} },
		-- Blink registers completion capabilities with vim.lsp.config('*').
		"saghen/blink.cmp",
	},
	config = function()
		setup_buffer_actions()
		local severity = vim.diagnostic.severity
		vim.diagnostic.config({
			severity_sort = true,
			float = { border = "rounded", source = "if_many" },
			underline = { severity = severity.ERROR },
			signs = vim.g.have_nerd_font and {
				text = {
					[severity.ERROR] = "󰅚 ",
					[severity.WARN] = "󰀪 ",
					[severity.INFO] = "󰋽 ",
					[severity.HINT] = "󰌶 ",
				},
			} or {},
			virtual_text = { source = "if_many", spacing = 2 },
		})

		local servers = {
			clangd = {
				-- Only used without compile_commands.json / compile_flags.txt.
				init_options = { fallbackFlags = { "-Wall", "-Wextra" } },
			},
			basedpyright = {
				settings = {
					basedpyright = { analysis = { typeCheckingMode = "standard" } },
				},
				before_init = function(_, config)
					config.settings.python = config.settings.python or {}
					if config.settings.python.pythonPath then
						return
					end
					-- Active virtualenv first, then the project's own, then the system Python.
					local root = config.root_dir or vim.fn.getcwd()
					local envs = { root .. "/.venv", root .. "/venv", root .. "/env" }
					if vim.env.VIRTUAL_ENV then
						table.insert(envs, 1, vim.env.VIRTUAL_ENV)
					end
					for _, env in ipairs(envs) do
						local python = env .. "/bin/python"
						if vim.fn.executable(python) == 1 then
							config.settings.python.pythonPath = python
							return
						end
					end
					local python = vim.fn.exepath("python")
					if python ~= "" then
						config.settings.python.pythonPath = python
					end
				end,
			},
			lua_ls = {
				settings = { Lua = { completion = { callSnippet = "Replace" } } },
			},
		}
		for name, config in pairs(servers) do
			vim.lsp.config(name, config)
		end

		local tools = vim.tbl_keys(servers)
		vim.list_extend(tools, { "stylua", "pylint", "ruff" })
		require("mason-tool-installer").setup({ ensure_installed = tools })
		require("mason-lspconfig").setup({
			-- Ruff is installed for Conform, not as a second Python server.
			automatic_enable = { exclude = { "ruff", "ruff_lsp" } },
		})
	end,
}
