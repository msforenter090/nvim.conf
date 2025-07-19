-- Window management. No plugins, only built-in features.
local map = vim.keymap.set

-- New splits open to the right / below (instead of left / above).
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Move between windows: Ctrl + h/j/k/l.
-- (Normal mode only. In a terminal press <Esc> first.)
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Create / close splits.
map("n", "<leader>wv", "<cmd>vsplit<cr>", { desc = "Split vertical" })
map("n", "<leader>ws", "<cmd>split<cr>", { desc = "Split horizontal" })
map("n", "<leader>wc", "<cmd>close<cr>", { desc = "Close window" })
map("n", "<leader>wo", "<cmd>only<cr>", { desc = "Close all other windows" })
map("n", "<leader>w=", "<C-w>=", { desc = "Make windows equal size" })

-- Resize: Ctrl + arrow keys.
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Taller" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Shorter" })
map("n", "<C-Left>", "<cmd>vertical resize -4<cr>", { desc = "Narrower" })
map("n", "<C-Right>", "<cmd>vertical resize +4<cr>", { desc = "Wider" })

-- Zoom: toggle the current window full screen (opens it in a temporary tab).
map("n", "<leader>z", function()
    if vim.t.zoomed then
        vim.cmd.tabclose()
    else
        vim.cmd("tab split")
        vim.t.zoomed = true
    end
end, { desc = "Toggle zoom" })

-- Terminal in a split at the bottom.
map("n", "<leader>tt", "<cmd>botright 15split | terminal<cr>", { desc = "Terminal (bottom)" })
map("n", "<leader>tv", "<cmd>vsplit | terminal<cr>", { desc = "Terminal (right)" })

-- Start typing right away in a new terminal, and in one you switch to.
vim.api.nvim_create_autocmd({ "TermOpen", "BufWinEnter", "WinEnter" }, {
    pattern = "term://*",
    callback = function() vim.cmd.startinsert() end,
})

-- Keep splits even when the outer (OS) window is resized.
vim.api.nvim_create_autocmd("VimResized", {
    callback = function() vim.cmd("tabdo wincmd =") end,
})
