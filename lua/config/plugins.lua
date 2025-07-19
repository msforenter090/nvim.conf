-- Plugins, managed by the built-in vim.pack.
--   Update all:   :packupdate   (review, then :write to apply or :quit to cancel)
--   Remove one:   delete it from the list below, then :packdel <name>
-- Installed versions are pinned in nvim-pack-lock.json (keep it in git).
local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
    gh("folke/tokyonight.nvim"),
    gh("mason-org/mason.nvim"),
})

-- Colorscheme.
require("tokyonight").setup({ style = "night" })
vim.cmd.colorscheme("tokyonight")

-- Mason: installs language servers (and later debuggers) into
-- ~/.local/share/nvim/mason, no sudo needed. Open with :Mason.
-- Its bin folder goes first on PATH inside Neovim, so these win over system copies.
require("mason").setup()

-- Installed automatically on startup if missing (names as shown in :Mason).
local ensure_installed = { "clangd" }

local registry = require("mason-registry")
registry.refresh(function()
    for _, name in ipairs(ensure_installed) do
        local ok, pkg = pcall(registry.get_package, name)
        if ok and not pkg:is_installed() and not pkg:is_installing() then
            -- An install cut short (e.g. quitting Neovim mid-download) can leave a
            -- broken link in mason/bin that blocks every retry. Remove it first.
            local link = vim.fn.stdpath("data") .. "/mason/bin/" .. name
            if vim.fn.getftype(link) == "link" and vim.fn.filereadable(link) == 0 then
                os.remove(link)
            end
            vim.notify("Mason: installing " .. name)
            pkg:install({}, function(success)
                vim.schedule(function()
                    vim.notify("Mason: " .. name .. (success and " installed (reopen the file to start it)" or " FAILED, see :Mason"),
                        success and vim.log.levels.INFO or vim.log.levels.ERROR)
                end)
            end)
        end
    end
end)
