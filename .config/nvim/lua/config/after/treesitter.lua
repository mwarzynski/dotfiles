-- nvim-treesitter `main` branch (the rewrite): it only installs parsers and queries.
-- Highlighting itself is built into Neovim and is started per buffer below.
local languages = { "c", "cpp", "lua", "rust", "python", "typescript", "tsx", "javascript", "go" }

-- Installing parsers needs the `tree-sitter` CLI (Arch: `pacman -S tree-sitter-cli`).
-- This is a no-op for parsers that are already installed.
if vim.fn.executable("tree-sitter") == 1 then
	require("nvim-treesitter").install(languages)
else
	vim.notify_once(
		"nvim-treesitter: `tree-sitter` CLI not found, parsers cannot be installed (pacman -S tree-sitter-cli)",
		vim.log.levels.WARN
	)
end

local max_filesize = 100 * 1024 -- 100 KB

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match)
		if not lang or not vim.tbl_contains(languages, lang) then
			return
		end

		local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
		if ok and stats and stats.size > max_filesize then
			return
		end

		-- Fails quietly when the parser is not installed yet.
		pcall(vim.treesitter.start, args.buf, lang)
	end,
})
