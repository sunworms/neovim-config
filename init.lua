vim.loader.enable()

-- Disable builtins
local vg = vim.g

local disabled_built_ins = {
	"netrw",
	"netrwPlugin",
	"netrwSettings",
	"netrwFileHandlers",
	"gzip",
	"zip",
	"zipPlugin",
	"tar",
	"tarPlugin",
	"getscript",
	"getscriptPlugin",
	"vimball",
	"vimballPlugin",
	"2html_plugin",
	"logipat",
	"rrhelper",
	"spellfile_plugin",
	"matchit",
	"matchparen",
	"editorconfig",
	"osc52",
	"shada",
}

for _, plugin in ipairs(disabled_built_ins) do
	vg["loaded_" .. plugin] = 1
end

-- Set the leader key to comma
vg.mapleader = ","
vg.maplocalleader = "\\"
vg.loaded_perl_provider = 0
vg.loaded_ruby_provider = 0
vg.loaded_node_provider = 0
vg.loaded_python3_provider = 0
vg.clipboard = {
	name = "wl-utils",
	copy = { ["+"] = "wl-copy", ["*"] = "wl-copy" },
	paste = { ["+"] = "wl-paste", ["*"] = "wl-paste" },
	cache_enabled = 1,
}

local opt = vim.opt

-- General
opt.mouse = "a"
opt.hidden = true
opt.swapfile = false
opt.updatetime = 500

-- UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.showmode = false

-- Indentation
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2

-- Autoindent
opt.autoindent = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true

-- Split
opt.splitbelow = true
opt.splitright = true

-- No ShaDa
opt.shadafile = "NONE"

-- Wrap Lines
opt.whichwrap:append("<,>,h,l,[,]")

local key = vim.keymap

key.set("n", "<leader>y", '"+y')
key.set("v", "<leader>y", '"+y')

key.set("n", "<leader>p", '"+p')
key.set("v", "<leader>p", '"+p')

key.set("n", "<C-S-h>", "<C-w>h")
key.set("n", "<C-S-j>", "<C-w>j")
key.set("n", "<C-S-k>", "<C-w>k")
key.set("n", "<C-S-l>", "<C-w>l")
key.set("n", "<C-v>", "<C-w>v")

key.set("n", "j", "gj", { desc = "Go down warped lines" })
key.set("n", "k", "gk", { desc = "Go up warped lines" })
key.set("n", "J", "j", { noremap = true, desc = "Go down normal lines" })
key.set("n", "K", "k", { noremap = true, desc = "Go up normal lines" })
key.set("n", "<leader>j", "J", { noremap = true, desc = "Join lines" })
key.set("n", "<leader>k", function()
	if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/hover" }) > 0 then
		vim.lsp.buf.hover()
	else
		vim.cmd("normal! K")
	end
end, { desc = "Hover documentation / man page" })
key.set("n", "<Down>", "gj")
key.set("n", "<Up>", "gk")
key.set("i", "<Down>", "<C-o>gj")
key.set("i", "<Up>", "<C-o>gk")

key.set("n", "<leader><space>", function()
	vim.cmd("nohlsearch")
	vim.fn.clearmatches()
end, { desc = "Clear search highlights and matches", silent = true })

-- Reclaim K after LSP attaches
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		vim.schedule(function()
			pcall(vim.keymap.del, "n", "K", { buffer = args.buf })
		end)
	end,
})

vim.o.winborder = "rounded"

local theme_file = vim.fn.expand("~/.cache/noctalia/colors.vim")

local function apply_theme()
	if vim.loop.fs_stat(theme_file) then
		vim.cmd.source(theme_file)
	else
		vim.cmd.colorscheme("catppuccin")
	end
end

vim.api.nvim_create_autocmd("UIEnter", {
	once = true,
	callback = apply_theme,
})

local signal = vim.uv.new_signal()
signal:start(
	"sigusr1",
	vim.schedule_wrap(function()
		require("lz.n").trigger_load("mini.statusline")
		package.loaded["mini.statusline"] = nil
		apply_theme()
		require("mini.statusline").setup()
	end)
)

vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
		if lang and vim.treesitter.language.add(lang) then
			vim.treesitter.start(args.buf, lang)
			vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
			vim.wo[0][0].foldmethod = "expr"
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})
vim.api.nvim_create_autocmd("FileType", {
	pattern = "tex",
	callback = function()
		vim.treesitter.stop()
	end,
})
opt.foldenable = false

local gh = function(repo)
	return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd(name)
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({ gh("lumen-oss/lz.n") })

vim.pack.add({
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	gh("rafamadriz/friendly-snippets"),
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	gh("stevearc/conform.nvim"),
	gh("ibhagwan/fzf-lua"),
	gh("lewis6991/gitsigns.nvim"),
	gh("echasnovski/mini.statusline"),
	gh("windwp/nvim-autopairs"),
	gh("neovim/nvim-lspconfig"),
	gh("nvim-tree/nvim-web-devicons"),
	gh("nvim-lua/plenary.nvim"),
	gh("chomosuke/typst-preview.nvim"),
	gh("lervag/vimtex"),
	gh("mikavilpas/yazi.nvim"),
	gh("Julian/lean.nvim"),
}, { load = function() end })

require("lz.n").load("plugins")
