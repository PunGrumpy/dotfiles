local discipline = require("pungrumpy.discipline")
local keymap = vim.keymap
local opts = { noremap = true, silent = true }

discipline.ghosty()

-- Edit without touching the unnamed register
keymap.set("n", "x", '"_x')
keymap.set({ "n", "v" }, "<Leader>p", '"0p')
keymap.set("n", "<Leader>P", '"0P')
keymap.set({ "n", "v" }, "<Leader>c", '"_c')
keymap.set({ "n", "v" }, "<Leader>C", '"_C')
keymap.set({ "n", "v" }, "<Leader>d", '"_d')
keymap.set({ "n", "v" }, "<Leader>D", '"_D')

keymap.set("n", "+", "<C-a>")
keymap.set("n", "-", "<C-x>")
keymap.set("n", "dw", 'vb"_d')
keymap.set("n", "<C-a>", "gg<S-v>G")

keymap.set("n", "<Leader>o", "o<Esc>^Da", opts)
keymap.set("n", "<Leader>O", "O<Esc>^Da", opts)

-- Terminals send Enter as <C-m>, so keep Enter working in quickfix, help and other special buffers.
keymap.set("n", "<C-m>", function()
	return vim.bo.buftype == "" and "<C-i>" or "<CR>"
end, { expr = true, silent = true, desc = "Jump forward" })

keymap.set("n", "te", ":tabedit<CR>")
keymap.set("n", "<tab>", ":tabnext<CR>", opts)
keymap.set("n", "<s-tab>", ":tabprev<CR>", opts)

keymap.set("n", "ss", ":split<CR>", opts)
keymap.set("n", "sv", ":vsplit<CR>", opts)
keymap.set("n", "sh", "<C-w>h")
keymap.set("n", "sk", "<C-w>k")
keymap.set("n", "sj", "<C-w>j")
keymap.set("n", "sl", "<C-w>l")

keymap.set("n", "<C-w><left>", "<C-w><")
keymap.set("n", "<C-w><right>", "<C-w>>")
keymap.set("n", "<C-w><up>", "<C-w>+")
keymap.set("n", "<C-w><down>", "<C-w>-")

keymap.set("n", "<leader>r", function()
	require("pungrumpy.hsl").replaceHexWithHSL()
end, { desc = "Replace hex colors on the line with HSL" })

keymap.set("n", "<leader>i", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

-- Copies `path#L<line>` for pasting into an agent prompt.
local function yank_path_with_line(modifier, label)
	return function()
		if vim.api.nvim_buf_get_name(0) == "" then
			vim.notify("Buffer has no file name", vim.log.levels.WARN)
			return
		end
		local path = vim.fn.expand(modifier):gsub("\\", "/")
		local ref = ("%s#L%d"):format(path, vim.fn.line("."))
		vim.fn.setreg("+", ref)
		vim.notify(("Yanked %s path: %s"):format(label, ref))
	end
end

keymap.set("n", "<leader>yf", yank_path_with_line("%:.", "relative"), { desc = "Yank relative path with line number" })
keymap.set("n", "<leader>yp", yank_path_with_line("%:p", "absolute"), { desc = "Yank absolute path with line number" })

local codeblock_lang = {
	typescriptreact = "tsx",
	javascriptreact = "jsx",
	typescript = "ts",
	javascript = "js",
}

-- Copies the selection as a fenced block whose info string carries the path and first line.
local function yank_codeblock()
	if vim.api.nvim_buf_get_name(0) == "" then
		vim.notify("Buffer has no file name", vim.log.levels.WARN)
		return
	end
	local first = math.min(vim.fn.line("v"), vim.fn.line("."))
	local last = math.max(vim.fn.line("v"), vim.fn.line("."))
	local path = vim.fn.expand("%:."):gsub("\\", "/")
	local lang = codeblock_lang[vim.bo.filetype] or vim.bo.filetype
	local block = { ("```%s filename=\"%s\" line=%d"):format(lang, path, first) }
	vim.list_extend(block, vim.api.nvim_buf_get_lines(0, first - 1, last, false))
	table.insert(block, "```")
	vim.fn.setreg("+", table.concat(block, "\n"))
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
	vim.notify(("Copied %d lines as codeblock"):format(last - first + 1))
end

keymap.set("x", "<leader>cc", yank_codeblock, { desc = "Copy selection as Markdown codeblock" })

-- Agents open many files in a session; this drops the ones no window shows.
keymap.set("n", "<leader>bd", function()
	local shown = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		shown[vim.api.nvim_win_get_buf(win)] = true
	end
	local deleted, modified = 0, 0
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].buflisted and not shown[buf] then
			if vim.bo[buf].modified then
				modified = modified + 1
			else
				vim.api.nvim_buf_delete(buf, {})
				deleted = deleted + 1
			end
		end
	end
	local kept = modified > 0 and (", kept %d with unsaved changes"):format(modified) or ""
	vim.notify(("Deleted %d hidden buffers%s"):format(deleted, kept))
end, { desc = "Delete hidden buffers" })
