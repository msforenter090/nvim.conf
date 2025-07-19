local M = {
    setup = function()
        -- Easier exit from terminal.
        vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], { silent = true })

        -- Buffer manipulation
    end
}
return M
