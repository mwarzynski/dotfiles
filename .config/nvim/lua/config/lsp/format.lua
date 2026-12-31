-- Format the source code on leader-f (whole buffer in normal mode, selection in visual mode)
vim.keymap.set({ "n", "v" }, "<leader>f", function()
	vim.lsp.buf.format()
end)

local null_ls = require("null-ls")

local M = {}

function M.setup(on_attach)
	null_ls.setup({
		sources = {
			-- Python
			null_ls.builtins.formatting.isort,
			null_ls.builtins.formatting.black.with({
				extra_args = function(params)
					local default_args = { "--fast" }
					local project_root =
						vim.fs.find({ "pyproject.toml", ".git" }, { upward = true, path = params.bufname })[1]
					local pyproject_toml_path = nil

					if project_root then
						pyproject_toml_path = project_root .. "/pyproject.toml"
					end

					if pyproject_toml_path and vim.fn.filereadable(pyproject_toml_path) == 1 then
						return default_args
					else
						-- No pyproject.toml found (or no project root found),
						-- so use the Neovim default line length of 120.
						return vim.list_extend(vim.deepcopy(default_args), { "-l", "120" })
					end
				end,
			}),

			-- Typescript (prettier); disabled: `prettierd` is not installed
			-- null_ls.builtins.formatting.prettierd,

			-- C / C++
			null_ls.builtins.formatting.clang_format,

			-- Lua; disabled: `stylua` is not installed
			-- null_ls.builtins.formatting.stylua,
		},
		-- The shared on_attach sets up the keymaps and the format-on-save autocmd,
		-- so nothing is registered here (a second autocmd would format twice per save).
		on_attach = on_attach,
	})
end

return M
