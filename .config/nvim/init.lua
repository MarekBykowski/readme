-- ~/.config/nvim/init.lua
-- Neovim + clangd (built-in LSP) + GitHub Copilot Chat

-- --- Basic options ---
vim.g.mapleader = "\\"            -- same leader as in Vim
vim.opt.number = true
vim.opt.mouse = ""                -- don't capture the mouse (terminal copy works)
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup" }

-- --- Plugin manager: lazy.nvim (bootstraps itself on first start) ---
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
		"https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	-- Copilot: login (:Copilot auth) + inline suggestions while typing
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
		event = "InsertEnter",
		opts = {
			suggestion = {
				auto_trigger = true,
				-- Accept suggestion with Alt-l (Tab stays free)
				keymap = { accept = "<M-l>", next = "<M-]>", prev = "<M-[>", dismiss = "<C-]>" },
			},
			panel = { enabled = false },
		},
	},

	-- Copilot Chat
	{
		"CopilotC-Nvim/CopilotChat.nvim",
		dependencies = {
			"zbirenbaum/copilot.lua",
			{ "nvim-lua/plenary.nvim", branch = "master" },
		},
		cmd = { "CopilotChat", "CopilotChatToggle", "CopilotChatExplain",
			"CopilotChatReview", "CopilotChatFix", "CopilotChatModels" },
		opts = {},
		keys = {
			-- Toggle chat window
			{ "<leader>cc", "<cmd>CopilotChatToggle<CR>", desc = "Copilot Chat" },
			-- Explain / review / fix the visual selection
			{ "<leader>ce", ":CopilotChatExplain<CR>", mode = "v", desc = "Explain selection" },
			{ "<leader>cr", ":CopilotChatReview<CR>",  mode = "v", desc = "Review selection" },
			{ "<leader>cf", ":CopilotChatFix<CR>",     mode = "v", desc = "Fix selection" },
		},
	},
})

-- --- clangd (built-in LSP, no plugin needed) ---
-- Use clangd-20 if installed (Ubuntu), otherwise plain clangd (CentOS/RHEL)
local clangd = vim.fn.executable("clangd-20") == 1 and "clangd-20" or "clangd"
vim.lsp.config("clangd", {
	cmd = { clangd, "--background-index" },
	filetypes = { "c", "cpp" },
	root_markers = { "compile_commands.json", ".git" },
})
vim.lsp.enable("clangd")

-- Remove Neovim's default gr* LSP maps so our 'gr' reacts immediately
for _, k in ipairs({ "grr", "grn", "gra", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", k)
	pcall(vim.keymap.del, "x", k)
end

-- Same keys as in ~/.vimrc (vim-lsp)
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local map = function(lhs, fn, desc)
			vim.keymap.set("n", lhs, fn, { buffer = ev.buf, desc = desc })
		end
		-- Navigation
		map("gd", vim.lsp.buf.definition,      "Jump to definition (back: Ctrl-T/Ctrl-O)")
		map("gD", vim.lsp.buf.declaration,     "Jump to declaration")
		map("gy", vim.lsp.buf.type_definition, "Jump to type definition")
		-- Who uses what
		map("gr", vim.lsp.buf.references,      "List references")
		map("gh", vim.lsp.buf.incoming_calls,  "Who calls this function")
		map("gH", vim.lsp.buf.outgoing_calls,  "What this function calls")
		-- Info (K = hover is a Neovim default)
		map("<leader>s", vim.lsp.buf.document_symbol,  "Symbols in this file")
		map("<leader>S", vim.lsp.buf.workspace_symbol, "Symbols in the project")
		-- Diagnostics (]d / [d are Neovim defaults)
		map("]g", function() vim.diagnostic.jump({ count = 1,  float = true }) end, "Next diagnostic")
		map("[g", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Prev diagnostic")
		map("<leader>e", vim.diagnostic.setloclist, "List diagnostics")
		-- Editing
		map("<leader>rn", vim.lsp.buf.rename,      "Rename symbol")
		map("<leader>a",  vim.lsp.buf.code_action, "Code actions")
	end,
})

-- Result lists (]q [q ]l [l are Neovim defaults)
vim.keymap.set("n", "<leader>q", "<cmd>cclose<bar>lclose<CR>", { desc = "Close quickfix/location list" })
