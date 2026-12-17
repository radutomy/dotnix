return {
	-- TODO: (added 2026-12) once tmux 3.9 is out (built with images), replace markview with mddog (https://mddog.dev)
	{ "OXY2DEV/markview.nvim" },
	{ "mfussenegger/nvim-lint", opts = function(_, opts) opts.linters_by_ft.markdown = {} end },
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			current_line_blame = true,
			current_line_blame_opts = { delay = 0 },
			current_line_blame_formatter = " <author>, <author_time:%R> - <summary>",
		},
	},
}
