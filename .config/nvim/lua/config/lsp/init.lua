-- ----------------------------------------------------
-- 1. LSP Diagnostics Configuration
-- ----------------------------------------------------
vim.diagnostic.config({
	virtual_text = true, -- Enables inline diagnostic messages
	signs = true, -- Shows signs in the gutter
	underline = true, -- Underlines the problematic text
	update_in_insert = true, -- Updates diagnostics while typing in insert mode
	severity_sort = true, -- Sort diagnostics by severity
})

-- ----------------------------------------------------
-- 1.1. Define Global LSP flags
-- ----------------------------------------------------
vim.g.auto_save_modifications_enabled = true

vim.api.nvim_create_user_command("LSPAutoformatEnable", function()
	vim.g.auto_save_modifications_enabled = true
	vim.notify("On-save modifications enabled.")
end, {})

vim.api.nvim_create_user_command("LSPAutoformatDisable", function()
	vim.g.auto_save_modifications_enabled = false
	vim.notify("On-save modifications disabled. Remember to :LSPAutoformatEnable later.", vim.log.levels.WARN)
end, {})

vim.api.nvim_create_user_command("LSPAutoformatToggle", function()
	if vim.g.auto_save_modifications_enabled == false then -- If it's explicitly false
		vim.cmd("LSPAutoformatEnable")
	else -- If it's true or nil (treat nil as true)
		vim.cmd("LSPAutoformatDisable")
	end
end, {})

-- ----------------------------------------------------
-- 2. Define shared 'on_attach' function
-- ----------------------------------------------------
local on_attach = function(client, bufnr)
	-- Enable completion for the buffer (if you're using built-in or cmp source for LSP)
	vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

	-- Buffer-local keymaps for common LSP actions
	local buf_set_keymap = vim.api.nvim_buf_set_keymap -- This is 'vim.api.nvim_buf_set_keymap'
	local opts = { noremap = true, silent = true }

	buf_set_keymap(bufnr, "n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", opts)
	buf_set_keymap(bufnr, "n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", opts)
	buf_set_keymap(bufnr, "n", "gi", "<cmd>lua vim.lsp.buf.implementation()<CR>", opts)
	buf_set_keymap(bufnr, "n", "gl", "<cmd>lua vim.lsp.buf.references()<CR>", opts)
	buf_set_keymap(bufnr, "n", "ga", "<cmd>lua vim.lsp.buf.code_action()<CR>", opts)
	-- nowait: fire immediately instead of waiting for Neovim's built-in gr* mappings (gra, grn, grr, ...).
	buf_set_keymap(
		bufnr,
		"n",
		"gr",
		"<cmd>lua vim.lsp.buf.rename()<CR>",
		{ noremap = true, silent = true, nowait = true }
	)

	buf_set_keymap(bufnr, "n", "<C-h>", "<cmd>lua vim.lsp.buf.hover()<CR>", opts)
	buf_set_keymap(bufnr, "n", "<C-j>", "<cmd>lua vim.diagnostic.jump({ count = 1, float = true })<CR>", opts)
	buf_set_keymap(bufnr, "n", "<C-k>", "<cmd>lua vim.diagnostic.jump({ count = -1, float = true })<CR>", opts)

	-- Auto-format on save if the client supports it
	if client:supports_method("textDocument/formatting") then
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = vim.api.nvim_create_augroup("LspFormatting." .. bufnr, {}), -- [cite: 7]
			buffer = bufnr,
			callback = function()
				-- Check the global flag before formatting
				if vim.g.auto_save_modifications_enabled ~= false then
					vim.lsp.buf.format({ bufnr = bufnr, timeout_ms = 2000 }) -- Added a timeout
				end
			end,
		})
	end
end

vim.keymap.set("n", "gs", function()
	vim.diagnostic.setloclist() -- Populate the location list with diagnostics
	vim.cmd("lopen") -- Open the location list window
end, { silent = true })

-- ----------------------------------------------------
-- 3. Define shared 'capabilities' for nvim-cmp integration
-- ----------------------------------------------------
-- This enhances Neovim's default LSP client capabilities for nvim-cmp
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- ----------------------------------------------------
-- 4. Load other LSP related configurations
-- ----------------------------------------------------
require("config.lsp.completion")
require("config.lsp.snippets")
require("config.lsp.format").setup(on_attach)
require("config.lsp.format_whitespace")

require("config.lsp.lang_python").setup(on_attach, capabilities)
require("config.lsp.lang_go").setup(on_attach, capabilities)
require("config.lsp.lang_docker").setup(on_attach, capabilities)
require("config.lsp.lang_rust").setup(on_attach, capabilities)
require("config.lsp.lang_typescript").setup(on_attach, capabilities)
require("config.lsp.lang_bash").setup(on_attach, capabilities)
require("config.lsp.lang_c_cpp").setup(on_attach, capabilities)

-- ----------------------------------------------------
-- 5. Enable the language servers
-- ----------------------------------------------------
-- Servers are installed with the system package manager (e.g. pacman), not from Neovim.
-- A server whose binary is not installed is skipped, so opening a file stays quiet.
local servers = {
	"gopls",
	"pyright",
	"bashls",
	"dockerls",
	-- Configured in lang_*.lua but not enabled yet; add the name here once the server is installed:
	-- "clangd", "rust_analyzer", "ts_ls", "eslint", "tailwindcss",
}

-- Some server definitions build their command in a function, so name their binary here.
local binaries = {
	ts_ls = "typescript-language-server",
	eslint = "vscode-eslint-language-server",
	tailwindcss = "tailwindcss-language-server",
}

local missing = {}
for _, name in ipairs(servers) do
	local cmd = vim.lsp.config[name].cmd
	local binary = binaries[name] or (type(cmd) == "table" and cmd[1]) or nil
	if binary and vim.fn.executable(binary) ~= 1 then
		table.insert(missing, name .. " (" .. binary .. ")")
	else
		vim.lsp.enable(name)
	end
end

-- :LSPMissing lists the configured servers that are not installed.
vim.api.nvim_create_user_command("LSPMissing", function()
	if #missing == 0 then
		vim.notify("All configured language servers are installed.")
	else
		vim.notify("Language servers not installed:\n  " .. table.concat(missing, "\n  "), vim.log.levels.WARN)
	end
end, {})
