return {
	"folke/which-key.nvim",
	{ "folke/neoconf.nvim", cmd = "Neoconf" },
	"RRethy/nvim-base16",
	"mbbill/undotree",
	-- Tracks master: the tagged releases still call APIs deprecated in Neovim 0.13.
	{ "nvim-telescope/telescope.nvim", branch = "master", dependencies = { "nvim-lua/plenary.nvim" } },
	"folke/todo-comments.nvim",

	require("config.lazy.packages.p_git"),
	require("config.lazy.packages.p_lsp"),
	require("config.lazy.packages.p_ai"),
}
